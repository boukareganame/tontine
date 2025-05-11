## Modèle de tontine - app/models/tontine.rb
class Tontine < ApplicationRecord
    belongs_to :owner, class_name: 'User'
    
    has_many :tontine_memberships, dependent: :destroy
    has_many :members, through: :tontine_memberships, source: :user
    has_many :contributions, dependent: :destroy
    has_many :distribution_schedules, dependent: :destroy
    has_many :invitations, dependent: :destroy
    
    validates :name, presence: true
    validates :contribution_amount, presence: true, numericality: { greater_than: 0 }
    validates :frequency, presence: true, inclusion: { in: %w[daily weekly biweekly monthly] }
    validates :start_date, presence: true
    validates :end_date, presence: true
    
    enum status: { pending: 0, active: 1, completed: 2, cancelled: 3 }
    
    # Calcul du montant total attendu par cycle
    def total_expected_per_cycle
      members.count * contribution_amount
    end
    
    # Vérifier si un utilisateur est éligible pour recevoir des fonds
    def eligible_for_distribution?(user)
      membership = tontine_memberships.find_by(user: user)
      membership && !membership.received_fund && membership.is_in_good_standing?
    end
    
    # Obtenir la liste des membres qui n'ont pas encore reçu de distribution
    def members_awaiting_distribution
      tontine_memberships.where(received_fund: false).map(&:user)
    end
    
    # Calcul du cycle actuel basé sur la date de début et la fréquence
    def current_cycle
      return 0 if !active? || Date.today < start_date
      
      days_since_start = (Date.today - start_date).to_i
      
      case frequency
      when 'daily'
        days_since_start + 1
      when 'weekly'
        (days_since_start / 7) + 1
      when 'biweekly'
        (days_since_start / 14) + 1
      when 'monthly'
        months = (Date.today.year * 12 + Date.today.month) - (start_date.year * 12 + start_date.month)
        months + 1
      end
    end
    
    # Vérifier si la tontine est à jour dans ses distributions
    def up_to_date?
      distribution_schedules.count >= current_cycle
    end
  end