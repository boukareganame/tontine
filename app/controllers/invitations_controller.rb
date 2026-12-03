class InvitationsController < ApplicationController
  include TontineScoped

  before_action :set_tontine, :ensure_owner, only: %i[create destroy]
  before_action :set_invitation_by_token, only: %i[show accept]

  def create
    @invitation = @tontine.invitations.build(invitation_params.merge(sender: current_user))

    if @invitation.save
      TontineMailer.invitation_email(@invitation).deliver_later
      redirect_to members_tontine_path(@tontine), notice: "Invitation envoyée à #{@invitation.email}."
    else
      redirect_to members_tontine_path(@tontine), alert: @invitation.errors.full_messages.to_sentence
    end
  end

  def destroy
    @tontine.invitations.find(params[:id]).destroy
    redirect_to members_tontine_path(@tontine), notice: "Invitation annulée.", status: :see_other
  end

  # Page de présentation de la tontine avant acceptation explicite
  def show
    @tontine = @invitation.tontine
    @already_member = current_user.member_of?(@tontine)
  end

  def accept
    tontine = @invitation.tontine

    if current_user.member_of?(tontine)
      redirect_to tontine, notice: "Vous êtes déjà membre de cette tontine."
    elsif @invitation.accept!(current_user)
      redirect_to tontine, notice: "Bienvenue dans la tontine « #{tontine.name} » !"
    else
      redirect_to dashboard_path, alert: @invitation.errors.full_messages.to_sentence
    end
  end

  private

  def set_invitation_by_token
    @invitation = Invitation.find_by(token: params[:token])
    redirect_to dashboard_path, alert: "Cette invitation est invalide." if @invitation.nil?
  end

  def invitation_params
    params.require(:invitation).permit(:email)
  end
end
