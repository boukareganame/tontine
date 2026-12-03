require "test_helper"

class MembershipsControllerTest < ActionDispatch::IntegrationTest
  test "le gestionnaire retire un membre d'une tontine en attente" do
    sign_in users(:awa)
    assert_difference("TontineMembership.count", -1) do
      delete tontine_membership_path(tontines(:projet), tontine_memberships(:projet_issa))
    end
    assert_redirected_to members_tontine_path(tontines(:projet))
  end

  test "impossible de retirer un membre d'une tontine active" do
    sign_in users(:awa)
    assert_no_difference("TontineMembership.count") do
      delete tontine_membership_path(tontines(:epargne), tontine_memberships(:epargne_issa))
    end
  end

  test "le gestionnaire ne peut pas se retirer lui-même" do
    sign_in users(:awa)
    assert_no_difference("TontineMembership.count") do
      delete tontine_membership_path(tontines(:projet), tontine_memberships(:projet_awa))
    end
  end

  test "un membre ne peut pas retirer d'autres membres" do
    sign_in users(:issa)
    assert_no_difference("TontineMembership.count") do
      delete tontine_membership_path(tontines(:projet), tontine_memberships(:projet_awa))
    end
    assert_redirected_to tontine_path(tontines(:projet))
  end
end
