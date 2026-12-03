class TontineMailer < ApplicationMailer
  def invitation_email(invitation)
    @invitation = invitation
    @tontine = invitation.tontine
    @sender = invitation.sender
    @url = invitation_url(invitation.token)

    mail(to: @invitation.email, subject: "Invitation à rejoindre la tontine « #{@tontine.name} »")
  end

  def contribution_reminder(user, tontine)
    @user = user
    @tontine = tontine
    @url = new_tontine_contribution_url(tontine)

    mail(to: @user.email, subject: "Rappel : contribution du cycle #{tontine.current_cycle} pour « #{tontine.name} »")
  end

  def distribution_notification(distribution)
    @distribution = distribution
    @tontine = distribution.tontine
    @beneficiary = distribution.beneficiary
    @url = tontine_url(@tontine)

    mail(to: @tontine.members.pluck(:email), subject: "Tour #{distribution.cycle_number} versé pour « #{@tontine.name} »")
  end
end
