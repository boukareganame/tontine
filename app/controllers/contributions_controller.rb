class ContributionsController < ApplicationController
  include TontineScoped

  before_action :set_tontine, :ensure_member
  before_action :set_contribution, only: %i[show confirm reject]
  before_action :ensure_owner, only: %i[confirm reject]

  def index
    @contributions = @tontine.contributions.includes(:user, :payment).order(cycle_number: :desc, created_at: :desc)
  end

  def new
    unless @tontine.active? && @tontine.current_cycle.positive?
      return redirect_to(@tontine, alert: "Les contributions ne sont possibles que pour une tontine active.")
    end

    existing = @tontine.contribution_for(current_user)
    return redirect_to(tontine_contribution_path(@tontine, existing), notice: "Vous avez déjà une contribution pour ce cycle.") if existing

    @contribution = build_contribution
    @payment = Payment.new(payment_method: :orange_money)
  end

  # Le montant et le cycle sont imposés par la tontine ; le membre ne choisit que le moyen de paiement
  def create
    @contribution = build_contribution
    @payment = current_user.payments.build(amount: @contribution.amount, payment_method: payment_method_param)

    Contribution.transaction do
      @contribution.save!
      @payment.contribution = @contribution
      @payment.save!
      @payment.process!
    end

    notice = if @contribution.confirmed?
      "Contribution enregistrée et confirmée. Merci !"
    else
      "Contribution enregistrée. Elle sera confirmée par le gestionnaire à réception du virement."
    end
    redirect_to tontine_contribution_path(@tontine, @contribution), notice: notice
  rescue ActiveRecord::RecordInvalid
    flash.now[:alert] = (@contribution.errors.full_messages + @payment.errors.full_messages).uniq.to_sentence
    render :new, status: :unprocessable_entity
  end

  def show
    @payment = @contribution.payment
  end

  def confirm
    if @contribution.pending?
      @contribution.confirm!
      redirect_back_or_to @tontine, notice: "Contribution de #{@contribution.user.full_name} confirmée."
    else
      redirect_back_or_to @tontine, alert: "Cette contribution n'est pas en attente."
    end
  end

  def reject
    if @contribution.pending?
      @contribution.reject!
      redirect_back_or_to @tontine, notice: "Contribution de #{@contribution.user.full_name} rejetée."
    else
      redirect_back_or_to @tontine, alert: "Cette contribution n'est pas en attente."
    end
  end

  private

  def set_contribution
    @contribution = @tontine.contributions.find(params[:id])
  end

  def build_contribution
    @tontine.contributions.build(user: current_user, cycle_number: @tontine.current_cycle, amount: @tontine.contribution_amount)
  end

  def payment_method_param
    method = params.dig(:payment, :payment_method).to_s
    Payment.payment_methods.key?(method) ? method : nil
  end
end
