# Données de démonstration pour le développement (idempotent).
# Comptes : awa@example.com, issa@example.com, fatou@example.com, moussa@example.com — mot de passe « password ».
return unless Rails.env.development?

PASSWORD = "password"

def seed_user(email, full_name, phone_number)
  User.find_or_create_by!(email: email) do |user|
    user.full_name = full_name
    user.phone_number = phone_number
    user.password = PASSWORD
  end
end

awa = seed_user("awa@example.com", "Awa Ouédraogo", "+226 70 00 00 01")
issa = seed_user("issa@example.com", "Issa Kaboré", "+226 70 00 00 02")
fatou = seed_user("fatou@example.com", "Fatou Sawadogo", "+226 70 00 00 03")
moussa = seed_user("moussa@example.com", "Moussa Traoré", "+226 70 00 00 04")

# Tontine active depuis deux mois : cycle 3 en cours
epargne = Tontine.find_or_create_by!(name: "Épargne du quartier", owner: awa) do |tontine|
  tontine.description = "Tontine mensuelle entre voisins pour financer les projets de chacun."
  tontine.contribution_amount = 5_000
  tontine.frequency = "monthly"
  tontine.start_date = Date.current.beginning_of_month - 2.months
end

if epargne.pending?
  [ awa, issa, fatou ].each { |user| epargne.tontine_memberships.find_or_create_by!(user: user) }
  epargne.define_schedule([ issa.id, fatou.id, awa.id ]) || raise(epargne.errors.full_messages.to_sentence)
  epargne.activate || raise(epargne.errors.full_messages.to_sentence)

  # Cycle 1 : tout le monde a payé, Issa a reçu son tour
  [ awa, issa, fatou ].each do |user|
    contribution = epargne.contributions.create!(user: user, cycle_number: 1, amount: epargne.contribution_amount)
    user.payments.create!(amount: contribution.amount, payment_method: :orange_money, contribution: contribution).process!
  end
  epargne.distribution_schedules.find_by!(cycle_number: 1).distribute || raise("distribution du cycle 1 impossible")

  # Cycle 2 : Awa et Fatou ont payé, Issa a fait un virement en attente de confirmation
  [ awa, fatou ].each do |user|
    contribution = epargne.contributions.create!(user: user, cycle_number: 2, amount: epargne.contribution_amount)
    user.payments.create!(amount: contribution.amount, payment_method: :mobile_money, contribution: contribution).process!
  end
  issa_c2 = epargne.contributions.create!(user: issa, cycle_number: 2, amount: epargne.contribution_amount)
  issa.payments.create!(amount: issa_c2.amount, payment_method: :bank_transfer, contribution: issa_c2).process!
end

# Tontine en préparation avec une invitation en attente
projet = Tontine.find_or_create_by!(name: "Projet moto", owner: awa) do |tontine|
  tontine.description = "Tontine hebdomadaire pour l'achat de motos."
  tontine.contribution_amount = 10_000
  tontine.frequency = "weekly"
  tontine.start_date = Date.current.next_week
end
[ awa, issa ].each { |user| projet.tontine_memberships.find_or_create_by!(user: user) }
projet.invitations.find_or_create_by!(email: fatou.email, status: :pending) { |invitation| invitation.sender = awa }
projet.invitations.find_or_create_by!(email: moussa.email, status: :pending) { |invitation| invitation.sender = awa }

puts "Seeds : #{User.count} utilisateurs, #{Tontine.count} tontines (mot de passe : #{PASSWORD})"
