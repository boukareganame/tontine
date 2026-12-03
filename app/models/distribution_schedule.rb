class DistributionSchedule < ApplicationRecord
  belongs_to :tontine, inverse_of: :distribution_schedules
  belongs_to :beneficiary, class_name: "User"

  enum :status, { scheduled: 0, distributed: 1, cancelled: 2 }

  validates :cycle_number, presence: true, numericality: { only_integer: true, greater_than: 0 }
  validates :cycle_number, uniqueness: { scope: :tontine_id }
  validates :scheduled_date, presence: true
  validates :amount, presence: true, numericality: { greater_than: 0 }
  validates :beneficiary_id, uniqueness: { scope: :tontine_id, message: "a déjà été désigné comme bénéficiaire" }
  validate :beneficiary_must_be_member

  # Le tour peut être versé dès que son cycle est atteint
  def due?
    scheduled? && tontine.active? && tontine.current_cycle >= cycle_number
  end

  # Verse le tour au bénéficiaire ; termine la tontine quand tous les tours ont été versés
  def distribute
    unless due?
      errors.add(:base, "Ce tour ne peut pas encore être versé (cycle #{cycle_number} non atteint)")
      return false
    end

    unless tontine.eligible_for_distribution?(beneficiary)
      errors.add(:base, "Le bénéficiaire n'est pas éligible : il doit être à jour de ses contributions et ne pas avoir déjà reçu de fonds")
      return false
    end

    transaction do
      update!(status: :distributed, distributed_at: Time.current)
      tontine.tontine_memberships.find_by(user_id: beneficiary_id)&.update!(received_fund: true)
      tontine.update!(status: :completed) if tontine.all_distributed?
    end
    true
  end

  private

  def beneficiary_must_be_member
    return if tontine.nil? || beneficiary_id.nil?
    return if tontine.tontine_memberships.exists?(user_id: beneficiary_id)

    errors.add(:beneficiary, "n'est pas membre de cette tontine")
  end
end
