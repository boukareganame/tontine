## Modèle de planification de distribution - app/models/distribution_schedule.rb
class DistributionSchedule < ApplicationRecord
    belongs_to :tontine
    belongs_to :beneficiary, class_name: 'User'
    
    validates :cycle_number, presence: true, numericality: { only_integer: true, greater_than: 0 }
    validates :scheduled_date, presence: true
    validates :amount, presence: true, numericality: { greater_than: 0 }
    
    # Éviter les doublons pour un même cycle
    validates :cycle_number, uniqueness: { scope: :tontine_id }
    
    # Éviter qu'un bénéficiaire reçoive plusieurs distributions dans la même tontine
    validates :beneficiary_id, uniqueness: { scope: :tontine_id, message: "a déjà été désigné comme bénéficiaire" }
    
    enum status: { scheduled: 0, distributed: 1, cancelled: 2 }
    
    # Effectuer la distribution
    def distribute!
      if tontine.eligible_for_distribution?(beneficiary)
        update(status: :distributed, distributed_at: Time.current)
        
        # Marquer le membre comme ayant reçu sa distribution
        membership = tontine.tontine_memberships.find_by(user: beneficiary)
        membership.update(received_fund: true) if membership
        
        true
      else
        errors.add(:base, "Le bénéficiaire n'est pas éligible pour recevoir la distribution")
        false
      end
    end
  end