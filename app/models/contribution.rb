class Contribution < ApplicationRecord
  belongs_to :user
  belongs_to :tontine
  has_one :payment, dependent: :destroy

  enum :status, { pending: 0, confirmed: 1, rejected: 2 }

  validates :amount, presence: true, numericality: { greater_than: 0 }
  validates :cycle_number, presence: true, numericality: { only_integer: true, greater_than: 0 }
  validates :cycle_number, uniqueness: { scope: %i[user_id tontine_id], message: "a déjà fait l'objet d'une contribution de votre part" }
  validate :user_must_be_member
  validate :tontine_must_be_active, on: :create

  scope :for_cycle, ->(cycle) { where(cycle_number: cycle) }
  scope :recent, -> { order(created_at: :desc) }

  # Confirme la contribution et clôt le paiement associé s'il est encore en cours
  def confirm!
    transaction do
      update!(status: :confirmed, confirmed_at: Time.current)
      payment.complete! if payment && !payment.completed?
    end
  end

  def reject!
    transaction do
      update!(status: :rejected)
      payment.fail!("Contribution rejetée par le gestionnaire") if payment && !payment.failed?
    end
  end

  private

  def user_must_be_member
    return if tontine.nil? || user.nil?
    return if tontine.tontine_memberships.exists?(user_id: user_id)

    errors.add(:user, "n'est pas membre de cette tontine")
  end

  def tontine_must_be_active
    return if tontine.nil? || tontine.active?

    errors.add(:base, "Les contributions ne sont possibles que pour une tontine active")
  end
end
