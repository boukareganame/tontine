require "test_helper"

class InvitationsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @projet = tontines(:projet)
    @invitation = invitations(:projet_fatou)
  end

  test "le gestionnaire invite un membre et un e-mail est programmé" do
    sign_in users(:awa)
    assert_enqueued_emails 1 do
      post tontine_invitations_path(@projet), params: { invitation: { email: "nouveau@example.com" } }
    end
    assert_redirected_to members_tontine_path(@projet)
    assert @projet.invitations.pending.exists?(email: "nouveau@example.com")
  end

  test "refuse une invitation en double" do
    sign_in users(:awa)
    assert_no_difference("Invitation.count") do
      post tontine_invitations_path(@projet), params: { invitation: { email: @invitation.email } }
    end
    assert_redirected_to members_tontine_path(@projet)
    assert_match(/déjà une invitation/, flash[:alert])
  end

  test "un membre non gestionnaire ne peut pas inviter" do
    sign_in users(:issa)
    assert_no_difference("Invitation.count") do
      post tontine_invitations_path(@projet), params: { invitation: { email: "x@example.com" } }
    end
    assert_redirected_to tontine_path(@projet)
  end

  test "le gestionnaire annule une invitation" do
    sign_in users(:awa)
    assert_difference("Invitation.count", -1) { delete tontine_invitation_path(@projet, @invitation) }
    assert_redirected_to members_tontine_path(@projet)
  end

  test "un visiteur non connecté est renvoyé vers la connexion" do
    get invitation_path(@invitation.token)
    assert_redirected_to new_user_session_path
  end

  test "affiche l'invitation à l'invitée connectée" do
    sign_in users(:fatou)
    get invitation_path(@invitation.token)
    assert_response :success
    assert_select "h1", /Projet moto/
    assert_select "form[action=?]", accept_invitation_path(@invitation.token)
  end

  test "une invitation inconnue redirige vers le tableau de bord" do
    sign_in users(:fatou)
    get invitation_path("inconnu")
    assert_redirected_to dashboard_path
  end

  test "accepter l'invitation ajoute le membre" do
    sign_in users(:fatou)
    assert_difference("TontineMembership.count", 1) { post accept_invitation_path(@invitation.token) }
    assert_redirected_to tontine_path(@projet)
    assert users(:fatou).member_of?(@projet)
    assert @invitation.reload.accepted?
  end

  test "une invitation expirée ne peut pas être acceptée" do
    sign_in users(:moussa)
    assert_no_difference("TontineMembership.count") { post accept_invitation_path(invitations(:projet_expired).token) }
    assert_redirected_to dashboard_path
  end

  test "un membre déjà présent est simplement redirigé" do
    sign_in users(:issa)
    assert_no_difference("TontineMembership.count") { post accept_invitation_path(@invitation.token) }
    assert_redirected_to tontine_path(@projet)
    assert @invitation.reload.pending?
  end
end
