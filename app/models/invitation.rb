class Invitation < ApplicationRecord
  VALIDITY = 7.days

  belongs_to :tontine
  belongs_to :sender, class_name: "User", inverse_of: :sent_invitations

  enum :status, { pending: 0, accepted: 1, declined: 2, expired: 3 }

  before_validation :normalize_email
  before_validation :generate_token, on: :create

  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :email, uniqueness: { scope: :tontine_id, conditions: -> { pending }, message: "a déjà une invitation en attente" }
  validates :token, presence: true, uniqueness: true
  validate :email_not_already_member, on: :create
  validate :tontine_must_be_pending, on: :create

  scope :recent, -> { order(created_at: :desc) }

  def expired?
    expires_at.present? && expires_at < Time.current
  end

  def acceptable?
    pending? && !expired? && tontine.pending?
  end

  # Ajoute l'utilisateur à la tontine et marque l'invitation acceptée
  def accept!(user)
    unless acceptable?
      errors.add(:base, rejection_reason)
      return false
    end

    transaction do
      tontine.tontine_memberships.find_or_create_by!(user: user)
      update!(status: :accepted, accepted_at: Time.current)
    end
    true
  end

  def rejection_reason
    if accepted?
      "Cette invitation a déjà été utilisée."
    elsif expired? || status == "expired"
      "Cette invitation a expiré."
    elsif declined?
      "Cette invitation a été refusée."
    elsif !tontine.pending?
      "Cette tontine n'accepte plus de nouveaux membres."
    end
  end

  private

  def normalize_email
    self.email = email.to_s.strip.downcase
  end

  def generate_token
    self.token ||= SecureRandom.hex(20)
    self.expires_at ||= VALIDITY.from_now
  end

  def email_not_already_member
    return if tontine.nil? || email.blank?
    return unless tontine.members.exists?(email: email)

    errors.add(:email, "correspond à un membre déjà présent dans la tontine")
  end

  def tontine_must_be_pending
    return if tontine.nil? || tontine.pending?

    errors.add(:base, "Impossible d'inviter de nouveaux membres une fois la tontine démarrée")
  end
end
