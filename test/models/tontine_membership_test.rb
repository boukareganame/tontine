require "test_helper"

class TontineMembershipTest < ActiveSupport::TestCase
  test "in_good_standing? compare les contributions confirmées aux cycles écoulés" do
    travel_to REFERENCE_DATE do
      assert tontine_memberships(:epargne_awa).in_good_standing?
      assert_not tontine_memberships(:epargne_issa).in_good_standing?
    end
  end

  test "aucune contribution n'est attendue avant le démarrage" do
    assert_equal 0, tontine_memberships(:projet_issa).expected_contributions
    assert tontine_memberships(:projet_issa).in_good_standing?
  end

  test "removable? seulement pour un non-gestionnaire d'une tontine en attente" do
    assert tontine_memberships(:projet_issa).removable?
    assert_not tontine_memberships(:projet_awa).removable?
    assert_not tontine_memberships(:epargne_fatou).removable?
  end

  test "un utilisateur ne peut adhérer qu'une fois" do
    duplicate = tontines(:projet).tontine_memberships.build(user: users(:issa))
    assert_not duplicate.valid?
  end
end
