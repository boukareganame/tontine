# Paiement d'une contribution. Aucune passerelle n'est branchée : les moyens
# « instantanés » (mobile money) sont simulés et confirment la contribution
# immédiatement ; le virement bancaire attend la confirmation du gestionnaire.
class Payment < ApplicationRecord
  INSTANT_METHODS = %w[ligdicash orange_money mobile_money].freeze

  belongs_to :user
  belongs_to :contribution, optional: true

  enum :payment_method, { ligdicash: 0, orange_money: 1, mobile_money: 2, bank_transfer: 3 }
  enum :status, { initiated: 0, processing: 1, completed: 2, failed: 3 }

  validates :amount, presence: true, numericality: { greater_than: 0 }
  validates :payment_method, presence: true
  validates :transaction_id, uniqueness: true, allow_nil: true

  def instant?
    INSTANT_METHODS.include?(payment_method)
  end

  # Traite le paiement (simulation) et met à jour la contribution associée
  def process!
    if instant?
      update!(status: :completed, transaction_id: generate_transaction_id("SIM"), completed_at: Time.current)
      contribution&.confirm!
    else
      update!(status: :processing)
    end
    true
  end

  def complete!
    update!(status: :completed, completed_at: Time.current, transaction_id: transaction_id || generate_transaction_id("MAN"))
  end

  def fail!(message)
    update!(status: :failed, error_message: message)
  end

  private

  def generate_transaction_id(prefix)
    "#{prefix}-#{SecureRandom.hex(6).upcase}"
  end
end
