## Mailer pour les tontines - app/mailers/tontine_mailer.rb
class TontineMailer < ApplicationMailer
    def invitation_email(invitation)
      @invitation = invitation
      @tontine = invitation.tontine
      @url = accept_invitation_url(token: invitation.token)
      
      mail(to: @invitation.email, subject: "Vous êtes invité à rejoindre une tontine: #{@tontine.name}")
    end
    
    def contribution_reminder(user, tontine)
      @user = user
      @tontine = tontine
      @url = new_tontine_contribution_url(@tontine)
      
      mail(to: @user.email, subject: "Rappel: Contribution à la tontine #{@tontine.name}")
    end
    
    def distribution_notification(distribution)
      @distribution = distribution
      @tontine = distribution.tontine
      @beneficiary = distribution.beneficiary
      
      mail(to: @tontine.members.pluck(:email), subject: "Distribution de fonds pour la tontine #{@tontine.name}")
    end