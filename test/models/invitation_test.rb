require "test_helper"

class InvitationTest < ActiveSupport::TestCase
  test "génère un jeton et une date d'expiration à la création" do
    invitation = tontines(:projet).invitations.create!(email: "Nouveau@Example.com", sender: users(:awa))

    assert_equal "nouveau@example.com", invitation.email
    assert_equal 40, invitation.token.length
    assert_in_delta 7.days.from_now, invitation.expires_at, 5.seconds
    assert invitation.acceptable?
  end

  test "accept! ajoute le membre et marque l'invitation acceptée" do
    invitation = invitations(:projet_fatou)

    assert invitation.accept!(users(:fatou))
    assert invitation.accepted?
    assert users(:fatou).member_of?(tontines(:projet))
  end

  test "une invitation expirée n'est pas acceptable" do
    invitation = invitations(:projet_expired)

    assert invitation.expired?
    assert_not invitation.accept!(users(:moussa))
    assert_not users(:moussa).member_of?(tontines(:projet))
    assert_equal "Cette invitation a expiré.", invitation.rejection_reason
  end

  test "une invitation acceptée ne peut pas être réutilisée" do
    invitation = invitations(:projet_fatou)
    invitation.accept!(users(:fatou))

    assert_not invitation.accept!(users(:moussa))
  end

  test "refuse une seconde invitation en attente pour le même e-mail" do
    invitation = tontines(:projet).invitations.build(email: "FATOU@example.com", sender: users(:awa))
    assert_not invitation.valid?
    assert_match(/déjà une invitation/, invitation.errors[:email].to_sentence)
  end

  test "refuse d'inviter un membre existant" do
    invitation = tontines(:projet).invitations.build(email: "issa@example.com", sender: users(:awa))
    assert_not invitation.valid?
    assert_match(/déjà présent/, invitation.errors[:email].to_sentence)
  end

  test "refuse d'inviter sur une tontine démarrée" do
    invitation = tontines(:epargne).invitations.build(email: "moussa@example.com", sender: users(:awa))
    assert_not invitation.valid?
  end
end
