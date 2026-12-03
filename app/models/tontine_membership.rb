class TontineMembership < ApplicationRecord
  belongs_to :user
  belongs_to :tontine

  validates :user_id, uniqueness: { scope: :tontine_id, message: "est déjà membre de cette tontine" }

  def owner?
    tontine.owner_id == user_id
  end

  # Un membre ne peut être retiré que tant que la tontine n'a pas démarré
  def removable?
    !owner? && tontine.pending?
  end

  # Nombre de contributions attendues depuis le démarrage
  def expected_contributions
    tontine.active? || tontine.completed? ? tontine.current_cycle : 0
  end

  def confirmed_contributions_count
    user.contributions.confirmed.where(tontine_id: tontine_id).count
  end

  # Le membre est en règle s'il a une contribution confirmée pour chaque cycle écoulé
  def in_good_standing?
    confirmed_contributions_count >= expected_contributions
  end

  def distribution
    tontine.distribution_schedules.find_by(beneficiary_id: user_id)
  end
end
