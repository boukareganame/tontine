class InvitationsController < ApplicationController
    before_action :set_tontine, except: [:accept]
    before_action :ensure_tontine_owner, except: [:accept]
    
    def create
      @invitation = @tontine.invitations.build(invitation_params)
      @invitation.sender = current_user
      
      if @invitation.save
        # Envoyer l'email d'invitation
        TontineMailer.invitation_email(@invitation).deliver_later
        redirect_to manage_members_tontine_path(@tontine), notice: "Invitation envoyée avec succès!"
      else
        redirect_to manage_members_tontine_path(@tontine), alert: "Impossible d'envoyer l'invitation: #{@invitation.errors.full_messages.join(', ')}"
      end
    end
    
    def accept
      @invitation = Invitation.find_by(token: params[:token])
      
      if @invitation.nil?
        redirect_to root_path, alert: "Invitation invalide."
        return
      end
      
      if @invitation.expired?
        redirect_to root_path, alert: "Cette invitation a expiré."
        return
      end
      
      if @invitation.accept!(current_user)
        redirect_to tontine_path(@invitation.tontine), notice: "Vous avez rejoint la tontine avec succès!"
      else
        redirect_to root_path, alert: "Impossible de rejoindre la tontine."
      end
    end
    
    private
    
    def set_tontine
      @tontine = Tontine.find(params[:tontine_id])
    end
    
    def ensure_tontine_owner
      unless current_user.owns?(@tontine)
        redirect_to tontines_path, alert: "Vous n'êtes pas autorisé à effectuer cette action."
      end
    end
    
    def invitation_params
      params.require(:invitation).permit(:email)
    end
  end