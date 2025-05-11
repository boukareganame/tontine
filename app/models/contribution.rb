## Modèle de contribution - app/models/contribution.rb
class Contribution < ApplicationRecord
    belongs_to :user
    belongs_to :tontine
    
    validates :amount, presence: true, numericality: { greater_than: 0 }
    validates :cycle_number, presence: true, numericality: { only_integer: true, greater_than: 0 }
    
    # Scope pour obtenir toutes les contributions d'un cycle spécifique
    scope :for_cycle, ->(cycle) { where(cycle_number: cycle) }
    
    # Statut de paiement
    enum status: { pending: 0, confirmed: 1, rejected: 2 }
    
    # Marquer une contribution comme confirmée
    def confirm!
      update(status: :confirmed, confirmed_at: Time.current)
    end
  end