# Chargement d'une tontine et contrôles d'accès partagés par les contrôleurs imbriqués
module TontineScoped
  extend ActiveSupport::Concern

  private

  def set_tontine
    @tontine = Tontine.find(params[:tontine_id] || params[:id])
  end

  def ensure_member
    return if current_user.member_of?(@tontine)

    redirect_to tontines_path, alert: "Vous n'êtes pas membre de cette tontine."
  end

  def ensure_owner
    return if current_user.owns?(@tontine)

    if current_user.member_of?(@tontine)
      redirect_to tontine_path(@tontine), alert: "Seul le gestionnaire de la tontine peut effectuer cette action."
    else
      redirect_to tontines_path, alert: "Vous n'êtes pas membre de cette tontine."
    end
  end
end
