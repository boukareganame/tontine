## Modèle d'invitation - app/models/invitation.rb
class Invitation < ApplicationRecord
    belongs_to :tontine
    belongs_to :sender, class_name: 'User'
    
    validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
    validates :token, presence: true, uniqueness: true
    
    before_validation :generate_token, on: :create
    
    # Statut de l'invitation
    enum status: { pending: 0, accepted: 1, declined: 2, expired: 3 }
    
    # Accepter l'invitation
    def accept!(user)
      if pending? && !expired?
        transaction do
          update(status: :accepted, accepted_at: Time.current)
          tontine.tontine_memberships.create!(user: user)
        end
        true
      else
        false
      end
    end
    
    # Vérifier si l'invitation a expiré
    def expired?
      expires_at.present? && expires_at < Time.current
    end
    
    private
    
    # Générer un token unique pour l'invitation
    def generate_token
      self.token ||= SecureRandom.hex(20)
      self.expires_at ||= 7.days.from_now
    end
  end