class MembershipsController < ApplicationController
  include TontineScoped

  before_action :set_tontine, :ensure_owner

  def destroy
    membership = @tontine.tontine_memberships.find(params[:id])

    if membership.removable?
      membership.destroy
      redirect_to members_tontine_path(@tontine), notice: "#{membership.user.full_name} a été retiré(e) de la tontine.", status: :see_other
    else
      redirect_to members_tontine_path(@tontine), alert: "Ce membre ne peut pas être retiré.", status: :see_other
    end
  end
end
