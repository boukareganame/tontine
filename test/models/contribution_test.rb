require "test_helper"

class ContributionTest < ActiveSupport::TestCase
  setup { @epargne = tontines(:epargne) }

  test "une seule contribution par membre et par cycle" do
    duplicate = @epargne.contributions.build(user: users(:awa), cycle_number: 1, amount: 5000)
    assert_not duplicate.valid?
    assert_includes duplicate.errors[:cycle_number].to_sentence, "déjà"
  end

  test "réservée aux membres de la tontine" do
    contribution = @epargne.contributions.build(user: users(:moussa), cycle_number: 3, amount: 5000)
    assert_not contribution.valid?
    assert contribution.errors[:user].any?
  end

  test "réservée aux tontines actives" do
    contribution = tontines(:projet).contributions.build(user: users(:awa), cycle_number: 1, amount: 10_000)
    assert_not contribution.valid?
  end

  test "confirm! complète le paiement associé" do
    contribution = contributions(:issa_c2)
    contribution.confirm!

    assert contribution.confirmed?
    assert contribution.confirmed_at.present?
    assert payments(:issa_c2_payment).reload.completed?
    assert payments(:issa_c2_payment).transaction_id.present?
  end

  test "reject! fait échouer le paiement associé" do
    contribution = contributions(:issa_c2)
    contribution.reject!

    assert contribution.rejected?
    assert payments(:issa_c2_payment).reload.failed?
  end
end
