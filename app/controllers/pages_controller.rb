## Contrôleur de pages statiques - app/controllers/pages_controller.rb
class PagesController < ApplicationController
    #skip_before_action :authenticate_user!, only: [:home, :about, :contact]
    
    def home
    end
    
    def about
    end
    
    def contact
    end
    
    def dashboard
      @my_tontines = current_user.owned_tontines
      @joined_tontines = current_user.tontines
      @pending_contributions = current_user.contributions.where(status: :pending)
      @upcoming_distributions = DistributionSchedule.joins(:tontine)
                                                  .where(tontine: { id: current_user.tontines.pluck(:id) })
                                                  .where(status: :scheduled)
                                                  .where('scheduled_date > ?', Date.today)
                                                  .order(scheduled_date: :asc)
                                                  .limit(5)
    end
  end