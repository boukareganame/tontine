class DistributionsController < ApplicationController
  include TontineScoped

  before_action :set_tontine, :ensure_owner

  def distribute
    distribution = @tontine.distribution_schedules.find(params[:id])

    if distribution.distribute
      TontineMailer.distribution_notification(distribution).deliver_later
      redirect_to @tontine, notice: "Tour #{distribution.cycle_number} versé à #{distribution.beneficiary.full_name}."
    else
      redirect_to @tontine, alert: distribution.errors.full_messages.to_sentence
    end
  end
end
