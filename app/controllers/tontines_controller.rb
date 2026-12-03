class TontinesController < ApplicationController
  include TontineScoped

  before_action :set_tontine, except: %i[index new create]
  before_action :ensure_member, only: :show
  before_action :ensure_owner, only: %i[edit update destroy members schedule save_schedule activate close]

  def index
    @owned_tontines = current_user.owned_tontines.recent.includes(:owner, :tontine_memberships)
    @member_tontines = current_user.tontines.where.not(owner_id: current_user.id).recent.includes(:owner, :tontine_memberships)
  end

  def show
    @membership = current_user.membership_in(@tontine)
    @memberships = @tontine.tontine_memberships.includes(:user).order(:created_at)
    @distributions = @tontine.distribution_schedules.includes(:beneficiary)
    @current_cycle = @tontine.current_cycle
    @cycle_contributions = @tontine.contributions.for_cycle(@current_cycle).index_by(&:user_id)
    @my_contribution = @cycle_contributions[current_user.id]
    @pending_contributions = @tontine.contributions.pending.includes(:user, :payment).order(:created_at) if current_user.owns?(@tontine)
  end

  def new
    @tontine = Tontine.new(frequency: "monthly", start_date: Date.current.next_week)
  end

  def create
    @tontine = current_user.owned_tontines.build(tontine_params)

    if @tontine.save
      # Le gestionnaire participe lui aussi à la tontine
      @tontine.tontine_memberships.create!(user: current_user)
      redirect_to members_tontine_path(@tontine), notice: "Tontine créée. Invitez maintenant vos membres."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @tontine.update(tontine_params)
      redirect_to @tontine, notice: "Tontine mise à jour."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @tontine.deletable?
      @tontine.destroy
      redirect_to tontines_path, notice: "Tontine supprimée.", status: :see_other
    else
      redirect_to @tontine, alert: "Impossible de supprimer une tontine ayant des contributions confirmées.", status: :see_other
    end
  end

  def members
    @memberships = @tontine.tontine_memberships.includes(:user).order(:created_at)
    @invitations = @tontine.invitations.pending.recent
    @invitation = @tontine.invitations.build
  end

  def schedule
    return redirect_to(@tontine, alert: "L'ordre des tours ne peut plus être modifié.") unless @tontine.pending?

    @ordered_members = ordered_members
  end

  def save_schedule
    if @tontine.define_schedule(params[:order])
      redirect_to @tontine, notice: "Ordre des tours enregistré."
    else
      @ordered_members = ordered_members
      flash.now[:alert] = @tontine.errors.full_messages.to_sentence
      render :schedule, status: :unprocessable_entity
    end
  end

  def activate
    if @tontine.activate
      redirect_to @tontine, notice: "La tontine est active ! Le premier cycle commence le #{I18n.l(@tontine.start_date, format: :long)}."
    else
      redirect_to @tontine, alert: @tontine.errors.full_messages.to_sentence
    end
  end

  def close
    if @tontine.close
      redirect_to @tontine, notice: "Tontine clôturée."
    else
      redirect_to @tontine, alert: @tontine.errors.full_messages.to_sentence
    end
  end

  private

  # Membres dans l'ordre des tours déjà défini, sinon par ordre d'arrivée
  def ordered_members
    scheduled = @tontine.distribution_schedules.includes(:beneficiary).map(&:beneficiary)
    return scheduled if scheduled.length == @tontine.members.count

    @tontine.tontine_memberships.includes(:user).order(:created_at).map(&:user)
  end

  # Montant, fréquence et date de début sont figés une fois la tontine démarrée
  def tontine_params
    permitted = %i[name description]
    permitted += %i[contribution_amount frequency start_date] if @tontine.nil? || @tontine.pending?
    params.require(:tontine).permit(permitted)
  end
end
