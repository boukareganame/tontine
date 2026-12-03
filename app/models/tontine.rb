class Tontine < ApplicationRecord
  FREQUENCIES = %w[daily weekly biweekly monthly].freeze
  MIN_MEMBERS = 2

  belongs_to :owner, class_name: "User", inverse_of: :owned_tontines

  has_many :tontine_memberships, dependent: :destroy
  has_many :members, through: :tontine_memberships, source: :user
  has_many :contributions, dependent: :destroy
  has_many :distribution_schedules, -> { order(:cycle_number) }, dependent: :destroy, inverse_of: :tontine
  has_many :invitations, dependent: :destroy

  enum :status, { pending: 0, active: 1, completed: 2, cancelled: 3 }

  validates :name, presence: true, length: { maximum: 100 }
  validates :description, length: { maximum: 1000 }
  validates :contribution_amount, presence: true, numericality: { greater_than: 0 }
  validates :frequency, presence: true, inclusion: { in: FREQUENCIES }
  validates :start_date, presence: true

  scope :recent, -> { order(created_at: :desc) }

  # Un tour par membre : le nombre de cycles est le nombre de membres
  def total_cycles
    members.count
  end

  # Cagnotte collectée à chaque cycle
  def total_expected_per_cycle
    members.count * contribution_amount
  end

  def cycle_period
    case frequency
    when "daily" then 1.day
    when "weekly" then 1.week
    when "biweekly" then 2.weeks
    when "monthly" then 1.month
    end
  end

  # Date (estimée) du cycle n, le cycle 1 commençant à start_date
  def cycle_date(cycle_number)
    start_date + cycle_period * (cycle_number - 1)
  end

  # Cycle en cours, calculé depuis la date de début et la fréquence (0 si la tontine n'a pas démarré)
  def current_cycle
    return 0 unless active? && Date.current >= start_date

    days = (Date.current - start_date).to_i
    cycle = case frequency
    when "daily" then days + 1
    when "weekly" then days / 7 + 1
    when "biweekly" then days / 14 + 1
    when "monthly" then (Date.current.year * 12 + Date.current.month) - (start_date.year * 12 + start_date.month) + 1
    end

    total = total_cycles
    total.positive? ? [ cycle, total ].min : cycle
  end

  def schedule_defined?
    members.count.positive? && distribution_schedules.count == members.count
  end

  # Définit l'ordre des tours : user_ids[i] est le bénéficiaire du cycle i + 1
  def define_schedule(user_ids)
    ids = Array(user_ids).map(&:to_i).reject(&:zero?)

    unless pending?
      errors.add(:base, "L'ordre des tours ne peut plus être modifié une fois la tontine activée")
      return false
    end

    unless ids.uniq.length == ids.length && ids.sort == member_ids.sort
      errors.add(:base, "L'ordre doit contenir chaque membre exactement une fois")
      return false
    end

    transaction do
      distribution_schedules.destroy_all
      ids.each_with_index do |user_id, index|
        distribution_schedules.create!(
          beneficiary_id: user_id,
          cycle_number: index + 1,
          scheduled_date: cycle_date(index + 1),
          amount: total_expected_per_cycle
        )
      end
    end
    true
  end

  def can_activate?
    pending? && members.count >= MIN_MEMBERS
  end

  # Active la tontine ; si aucun ordre n'a été défini, il est tiré au sort
  def activate
    unless pending?
      errors.add(:base, "Seule une tontine en attente peut être activée")
      return false
    end

    if members.count < MIN_MEMBERS
      errors.add(:base, "Il faut au moins #{MIN_MEMBERS} membres pour activer la tontine")
      return false
    end

    transaction do
      define_schedule(member_ids.shuffle) unless schedule_defined?
      raise ActiveRecord::Rollback if errors.any?

      update!(status: :active, end_date: cycle_date(total_cycles))
    end

    errors.empty?
  end

  # Clôture : une tontine active est terminée, une tontine en attente est annulée
  def close
    if active?
      update(status: :completed)
    elsif pending?
      update(status: :cancelled)
    else
      errors.add(:base, "Cette tontine est déjà clôturée")
      false
    end
  end

  def deletable?
    !contributions.confirmed.exists?
  end

  def eligible_for_distribution?(user)
    membership = tontine_memberships.find_by(user_id: user.id)
    membership.present? && !membership.received_fund? && membership.in_good_standing?
  end

  def members_awaiting_distribution
    tontine_memberships.where(received_fund: false).includes(:user).map(&:user)
  end

  def contribution_for(user, cycle = current_cycle)
    contributions.find_by(user_id: user.id, cycle_number: cycle)
  end

  # Aucune contribution (même en attente) n'a été enregistrée par ce membre pour le cycle en cours
  def contribution_due_for?(user)
    cycle = current_cycle
    cycle.positive? && !contributions.exists?(user_id: user.id, cycle_number: cycle)
  end

  def confirmed_count_for(cycle)
    contributions.confirmed.for_cycle(cycle).count
  end

  def confirmed_amount_for(cycle)
    contributions.confirmed.for_cycle(cycle).sum(:amount)
  end

  def cycle_complete?(cycle)
    total_cycles.positive? && confirmed_count_for(cycle) >= total_cycles
  end

  def all_distributed?
    distribution_schedules.any? && distribution_schedules.scheduled.none?
  end
end
