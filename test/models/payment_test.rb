require "test_helper"

class PaymentTest < ActiveSupport::TestCase
  setup do
    travel_to Date.new(2025, 3, 20)
    @contribution = tontines(:epargne).contributions.create!(user: users(:fatou), cycle_number: 3, amount: 5000)
  end

  teardown { travel_back }

  test "un paiement mobile money est simulé et confirme la contribution" do
    payment = users(:fatou).payments.create!(amount: 5000, payment_method: :orange_money, contribution: @contribution)

    assert payment.process!
    assert payment.completed?
    assert_match(/\ASIM-/, payment.transaction_id)
    assert @contribution.reload.confirmed?
  end

  test "un virement bancaire reste en cours jusqu'à confirmation" do
    payment = users(:fatou).payments.create!(amount: 5000, payment_method: :bank_transfer, contribution: @contribution)

    assert payment.process!
    assert payment.processing?
    assert @contribution.reload.pending?
  end

  test "le moyen de paiement est obligatoire" do
    payment = users(:fatou).payments.build(amount: 5000, contribution: @contribution)
    assert_not payment.valid?
    assert payment.errors[:payment_method].any?
  end
end
