require "test_helper"

class DistributionScheduleTest < ActiveSupport::TestCase
  test "distribute verse le tour et marque le membre comme servi" do
    travel_to REFERENCE_DATE do
      distribution = distribution_schedules(:epargne_c2)

      assert distribution.distribute, distribution.errors.full_messages.to_sentence
      assert distribution.distributed?
      assert distribution.distributed_at.present?
      assert tontine_memberships(:epargne_fatou).reload.received_fund?
      assert tontines(:epargne).reload.active?
    end
  end

  test "distribute refuse un tour dont le cycle n'est pas atteint" do
    travel_to REFERENCE_DATE do
      distribution = distribution_schedules(:epargne_c3)
      assert_not distribution.distribute
      assert_match(/cycle 3 non atteint/, distribution.errors.full_messages.to_sentence)
    end
  end

  test "distribute refuse un bénéficiaire en retard de contribution" do
    travel_to Date.new(2025, 3, 20) do
      distribution = distribution_schedules(:epargne_c3)
      assert_not distribution.distribute
      assert_match(/éligible/, distribution.errors.full_messages.to_sentence)
    end
  end

  test "la tontine est terminée quand tous les tours sont versés" do
    travel_to Date.new(2025, 3, 20) do
      tontine = tontines(:epargne)
      [ users(:awa), users(:fatou) ].each do |user|
        tontine.contributions.create!(user: user, cycle_number: 3, amount: 5000, status: :confirmed, confirmed_at: Time.current)
      end

      assert distribution_schedules(:epargne_c2).distribute
      assert distribution_schedules(:epargne_c3).distribute
      assert tontine.reload.completed?
    end
  end

  test "le bénéficiaire doit être membre" do
    distribution = tontines(:projet).distribution_schedules.build(beneficiary: users(:moussa), cycle_number: 1, scheduled_date: Date.current, amount: 20_000)
    assert_not distribution.valid?
  end
end
