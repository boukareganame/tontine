# Modèle de paiement (pour l'intégration avec les services de paiement) - app/models/payment.rb
class Payment < ApplicationRecord
    belongs_to :user
    belongs_to :contribution, optional: true
    
    validates :amount, presence: true, numericality: { greater_than: 0 }
    validates :payment_method, presence: true
    validates :transaction_id, uniqueness: true, allow_nil: true
    
    enum payment_method: { ligdicash: 0, orange_money: 1, mobile_money: 2, bank_transfer: 3 }
    enum status: { initiated: 0, processing: 1, completed: 2, failed: 3 }
    
    # Traiter le paiement via l'API du service de paiement
    def process_payment
      # Intégration avec l'API de paiement à implémenter
      # Cette méthode serait implémentée pour interagir avec les APIs de paiement
      # Exemple de pseudo-code:
      
      # response = PaymentGateway.process(amount, payment_method, user.phone_number)
      # if response.success?
      #   update(
      #     status: :completed,
      #     transaction_id: response.transaction_id,
      #     completed_at: Time.current
      #   )
      #   
      #   # Si ce paiement est lié à une contribution, confirmer la contribution
      #   contribution&.confirm!
      #   
      #   true
      # else
      #   update(
      #     status: :failed,
      #     error_message: response.error_message
      #   )
      #   false
      # end
      
      # Pour ce prototype, simulons un succès
      update(
        status: :completed,
        transaction_id: "TXN-#{SecureRandom.hex(10)}",
        completed_at: Time.current
      )
      
      # Si ce paiement est lié à une contribution, confirmer la contribution
      contribution&.confirm!
      
      true
    end
  end