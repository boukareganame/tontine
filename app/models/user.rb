class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable
  
  has_many :tontine_memberships
  has_many :tontines, through: :tontine_memberships
  has_many :owned_tontines, class_name: 'Tontine', foreign_key: 'owner_id'
  has_many :contributions
  has_many :payments
  
  validates :full_name, presence: true
  validates :phone_number, presence: true
  
  # Méthode pour vérifier si l'utilisateur est le propriétaire d'une tontine
  def owns?(tontine)
    tontine.owner_id == id
  end
  
  # Méthode pour vérifier si l'utilisateur est membre d'une tontine
  def member_of?(tontine)
    tontines.include?(tontine)
  end
end