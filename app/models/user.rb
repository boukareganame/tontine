class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_many :tontine_memberships, dependent: :destroy
  has_many :tontines, through: :tontine_memberships
  has_many :owned_tontines, class_name: "Tontine", foreign_key: :owner_id, inverse_of: :owner, dependent: :destroy
  has_many :contributions, dependent: :destroy
  has_many :payments, dependent: :destroy
  has_many :sent_invitations, class_name: "Invitation", foreign_key: :sender_id, inverse_of: :sender, dependent: :destroy

  validates :full_name, presence: true, length: { maximum: 100 }
  validates :phone_number, presence: true, length: { maximum: 30 }

  def owns?(tontine)
    tontine.owner_id == id
  end

  def member_of?(tontine)
    tontine_memberships.exists?(tontine_id: tontine.id)
  end

  def membership_in(tontine)
    tontine_memberships.find_by(tontine_id: tontine.id)
  end

  def first_name
    full_name.to_s.split.first
  end

  def initials
    full_name.to_s.split.first(2).map { |word| word[0] }.join.upcase
  end

  # Tontines actives pour lesquelles aucune contribution n'a encore été enregistrée au cycle en cours
  def tontines_with_due_contribution
    tontines.active.includes(:tontine_memberships).select { |tontine| tontine.contribution_due_for?(self) }
  end
end
