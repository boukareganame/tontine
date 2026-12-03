require "test_helper"

class TontineMailerTest < ActionMailer::TestCase
  test "invitation_email contient le lien d'acceptation" do
    invitation = invitations(:projet_fatou)
    mail = TontineMailer.invitation_email(invitation)

    assert_equal [ "fatou@example.com" ], mail.to
    assert_match "Projet moto", mail.subject
    assert_match "/invitations/#{invitation.token}", mail.text_part.body.to_s
    assert_match "/invitations/#{invitation.token}", mail.html_part.body.to_s
  end

  test "distribution_notification est envoyée à tous les membres" do
    mail = TontineMailer.distribution_notification(distribution_schedules(:epargne_c1))

    assert_equal %w[awa@example.com issa@example.com fatou@example.com].sort, mail.to.sort
    assert_match "Issa Kaboré", mail.html_part.body.to_s
  end

  test "contribution_reminder pointe vers le formulaire de paiement" do
    tontine = tontines(:epargne)
    mail = TontineMailer.contribution_reminder(users(:fatou), tontine)

    assert_equal [ "fatou@example.com" ], mail.to
    assert_match "/tontines/#{tontine.id}/contributions/new", mail.text_part.body.to_s
  end
end
