## Modèle d'adhésion à une tontine - app/models/tontine_membership.rb
class TontineMembership < ApplicationRecord
    belongs_to :user
    belongs_to :tontine
    
    validates :user_id, uniqueness: { scope: :tontine_id, message: "est déjà membre de cette tontine" }
    
    # Vérifier si le membre est en règle (a payé toutes ses contributions)
    def is_in_good_standing?
      # Compter les contributions attendues jusqu'à maintenant
      expected_contributions = calculate_expected_contributions
      
      # Compter les contributions réellement effectuées
      actual_contributions = user.contributions.where(tontine: tontine).count
      
      actual_contributions >= expected_contributions
    end
    
    # Calculer le nombre de contributions attendues
    def calculate_expected_contributions
      return 0 if tontine.pending?
      
      current_cycle = tontine.current_cycle
      [current_cycle, tontine.distribution_schedules.count].min
    end
  end
  