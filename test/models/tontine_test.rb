require "test_helper"

class TontineTest < ActiveSupport::TestCase
  setup do
    @epargne = tontines(:epargne)
    @projet = tontines(:projet)
  end

  test "current_cycle vaut 0 pour une tontine en attente" do
    assert_equal 0, @projet.current_cycle
  end

  test "current_cycle suit la fréquence mensuelle" do
    travel_to REFERENCE_DATE do
      assert_equal 2, @epargne.current_cycle
    end
  end

  test "current_cycle est plafonné au nombre de membres" do
    travel_to Date.new(2026, 1, 1) do
      assert_equal 3, @epargne.current_cycle
    end
  end

  test "cycle_date suit la fréquence" do
    assert_equal Date.new(2025, 3, 10), @epargne.cycle_date(3)
    assert_equal Date.new(2025, 6, 15), @projet.cycle_date(3)
  end

  test "la cagnotte par cycle est le montant multiplié par le nombre de membres" do
    assert_equal 15_000, @epargne.total_expected_per_cycle
  end

  test "activate tire un ordre au sort si aucun n'est défini" do
    assert @projet.activate, @projet.errors.full_messages.to_sentence
    @projet.reload
    assert @projet.active?
    assert_equal @projet.member_ids.sort, @projet.distribution_schedules.pluck(:beneficiary_id).sort
    assert_equal Date.new(2025, 6, 8), @projet.end_date
  end

  test "activate refuse une tontine avec moins de deux membres" do
    solo = Tontine.create!(name: "Solo", contribution_amount: 1000, frequency: "weekly", start_date: Date.current, owner: users(:moussa))
    solo.tontine_memberships.create!(user: users(:moussa))

    assert_not solo.activate
    assert_match(/au moins 2 membres/, solo.errors.full_messages.to_sentence)
  end

  test "define_schedule exige chaque membre exactement une fois" do
    assert_not @projet.define_schedule([ users(:awa).id ])
    assert_not @projet.define_schedule([ users(:awa).id, users(:awa).id ])
    assert @projet.define_schedule([ users(:issa).id, users(:awa).id ])
    assert_equal [ users(:issa).id, users(:awa).id ], @projet.distribution_schedules.pluck(:beneficiary_id)
    assert_equal [ Date.new(2025, 6, 1), Date.new(2025, 6, 8) ], @projet.distribution_schedules.pluck(:scheduled_date)
  end

  test "define_schedule est interdit une fois la tontine active" do
    assert_not @epargne.define_schedule(@epargne.member_ids)
  end

  test "eligible_for_distribution? exige d'être membre, à jour et non servi" do
    travel_to REFERENCE_DATE do
      assert @epargne.eligible_for_distribution?(users(:fatou))
      assert_not @epargne.eligible_for_distribution?(users(:issa)), "contribution du cycle 2 encore en attente"
      assert_not @epargne.eligible_for_distribution?(users(:moussa))
    end
  end

  test "contribution_due_for? ne tient compte que du cycle en cours" do
    travel_to REFERENCE_DATE do
      assert_not @epargne.contribution_due_for?(users(:awa))
      assert_not @epargne.contribution_due_for?(users(:issa)), "une contribution en attente existe déjà"
    end
    travel_to Date.new(2025, 3, 20) do
      assert @epargne.contribution_due_for?(users(:awa))
    end
  end

  test "close termine une tontine active et annule une tontine en attente" do
    assert @epargne.close
    assert @epargne.completed?
    assert @projet.close
    assert @projet.cancelled?
    assert_not @projet.close
  end

  test "deletable? interdit la suppression après une contribution confirmée" do
    assert @projet.deletable?
    assert_not @epargne.deletable?
  end
end
