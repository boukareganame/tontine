## Contrôleur de tontines - app/controllers/tontines_controller.rb
class TontinesController < ApplicationController
    before_action :set_tontine, except: [:index, :new, :create]
    before_action :ensure_owner, only: [:edit, :update, :destroy, :manage_members, :schedule_distribution]
    
    def index
      @owned_tontines = current_user.owned_tontines
      @member_tontines = current_user.tontines - @owned_tontines
    end
    
    def show
      @members = @tontine.members
      @contribution_cycles = @tontine.contributions.select(:cycle_number).distinct.order(:cycle_number)
      @distributions = @tontine.distribution_schedules.order(:cycle_number)
      @current_cycle = @tontine.current_cycle
      
      # Vérifier si l'utilisateur a une contribution en attente pour le cycle actuel
      @pending_contribution = current_user.contributions.find_by(tontine: @tontine, cycle_number: @current_cycle, status: :pending)
    end
    
    def new
      @tontine = Tontine.new
    end
    
    def create
      @tontine = current_user.owned_tontines.build(tontine_params)
      
      if @tontine.save
        # Ajouter automatiquement le créateur comme membre
        @tontine.tontine_memberships.create(user: current_user)
        redirect_to @tontine, notice: "Tontine créée avec succès!"
      else
        render :new
      end
    end
    
    def edit
    end
    
    def update
      if @tontine.update(tontine_params)
        redirect_to @tontine, notice: "Tontine mise à jour avec succès!"
      else
        render :edit
      end
    end
    
    def destroy
      if @tontine.contributions.confirmed.exists?
        redirect_to tontines_path, alert: "Impossible de supprimer une tontine avec des contributions confirmées"
      else
        @tontine.destroy
        redirect_to tontines_path, notice: "Tontine supprimée avec succès!"
      end
    end
    
    def manage_members
      @memberships = @tontine.tontine_memberships.includes(:user)
      @invitation = Invitation.new(tontine: @tontine)
    end
    
    def activate
      if @tontine.pending? && @tontine.members.count >= 2
        @tontine.update(status: :active)
        redirect_to @tontine, notice: "La tontine est maintenant active!"
      else
        redirect_to @tontine, alert: "Impossible d'activer la tontine. Assurez-vous d'avoir au moins 2 membres."
      end
    end
    
    def schedule_distribution
      @distribution = @tontine.distribution_schedules.build
      @eligible_members = @tontine.members_awaiting_distribution
    end
    
    def create_distribution
      @distribution = @tontine.distribution_schedules.build(distribution_params)
      
      if @distribution.save
        redirect_to @tontine, notice: "Distribution programmée avec succès!"
      else
        @eligible_members = @tontine.members_awaiting_distribution
        render :schedule_distribution
      end
    end
    
    private
    
    def set_tontine
      @tontine = Tontine.find(params[:id])
    end
    
    def ensure_owner
      unless current_user.owns?(@tontine)
        redirect_to tontines_path, alert: "Vous n'êtes pas autorisé à effectuer cette action."
      end
    end
    
    def tontine_params
      params.require(:tontine).permit(:name, :description, :contribution_amount, :frequency, :start_date, :end_date)
    end
    
    def distribution_params
      params.require(:distribution_schedule).permit(:beneficiary_id, :cycle_number, :scheduled_date, :amount)
    end
  end