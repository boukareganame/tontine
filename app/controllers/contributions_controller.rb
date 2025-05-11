## Contrôleur de contributions - app/controllers/contributions_controller.rb
class ContributionsController < ApplicationController
    before_action :set_tontine
    before_action :set_contribution, only: [:show, :confirm]
    
    def new
      @contribution = @tontine.contributions.build(user: current_user, cycle_number: @tontine.current_cycle)
      @payment = Payment.new
    end
    
    def create
      @contribution = @tontine.contributions.build(contribution_params)
      @contribution.user = current_user
      
      if @contribution.save
        # Créer un paiement associé à cette contribution
        @payment = current_user.payments.create(
          amount: @contribution.amount,
          payment_method: params[:payment_method],
          contribution: @contribution,
          status: :initiated
        )
        
        # Traiter le paiement (dans un environnement réel, cela impliquerait une redirection vers un service de paiement)
        if @payment.process_payment
          redirect_to tontine_path(@tontine), notice: "Contribution enregistrée et paiement traité avec succès!"
        else
          redirect_to tontine_path(@tontine), alert: "Contribution enregistrée mais problème avec le paiement: #{@payment.error_message}"
        end
      else
        @payment = Payment.new
        render :new
      end
    end
    
    def show
    end
    
    # Action pour confirmer manuellement une contribution (pour les administrateurs)
    def confirm
      if current_user.owns?(@tontine) && @contribution.pending?
        @contribution.confirm!
        redirect_to tontine_path(@tontine), notice: "Contribution confirmée avec succès!"
      else
        redirect_to tontine_path(@tontine), alert: "Impossible de confirmer cette contribution."
      end
    end
    
    private
    
    def set_tontine
      @tontine = Tontine.find(params[:tontine_id])
    end
    
    def set_contribution
      @contribution = @tontine.contributions.find(params[:id])
    end
    
    def contribution_params
      params.require(:contribution).permit(:amount, :cycle_number)
    end
  end