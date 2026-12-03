class PagesController < ApplicationController
  skip_before_action :authenticate_user!, only: :home

  def home
    redirect_to dashboard_path if user_signed_in?
  end

  def dashboard
    @owned_tontines = current_user.owned_tontines.recent.includes(:owner, :tontine_memberships)
    @joined_tontines = current_user.tontines.where.not(owner_id: current_user.id).recent.includes(:owner, :tontine_memberships)
    @due_tontines = current_user.tontines_with_due_contribution

    upcoming = DistributionSchedule.scheduled.joins(:tontine).merge(Tontine.active)
    @upcoming_distributions = upcoming.where(tontine_id: current_user.tontine_ids)
                                      .includes(:tontine, :beneficiary)
                                      .order(:scheduled_date)
                                      .limit(5)
    @next_distribution = upcoming.where(beneficiary_id: current_user.id).includes(:tontine).order(:scheduled_date).first
  end
end
