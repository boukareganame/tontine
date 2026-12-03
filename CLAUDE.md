# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Projet

« Tontine Faso » : application Rails 8 de gestion de tontines (épargne rotative). Un gestionnaire crée une tontine, invite des membres par e-mail, chacun contribue à chaque cycle, et la cagnotte est versée à tour de rôle (un tour par membre). Contexte Burkina Faso : montants en FCFA, moyens de paiement mobile money. Code, commentaires, messages flash et interface sont en français : rester en français.

## Stack

- Ruby 3.2.11 (`.ruby-version`), Rails 8.0.2, PostgreSQL.
- Front : Propshaft + importmap-rails (pas de Node/npm), Hotwire (Turbo + Stimulus), Tailwind CSS v4 via `tailwindcss-rails`. Source Tailwind : `app/assets/tailwind/application.css` (contient aussi les classes composants `.btn`, `.card`, `.input`, `.badge`, `.table`…) ; CSS compilé dans `app/assets/builds/` (ignoré par git).
- Auth : Devise 4.9 (modèle `User` avec `full_name` et `phone_number`, autorisés via `configure_permitted_parameters` dans `ApplicationController`). Toutes les pages exigent une connexion sauf l'accueil.
- Locale par défaut `fr` (`config/locales/fr.yml`, `devise.fr.yml`) avec repli sur `en`. Les libellés d'enums sont sous `enums.<modèle>.<attribut>.<valeur>` et servis par les helpers `status_badge`, `frequency_label`, `payment_method_label`.
- Solid Queue / Solid Cache / Solid Cable en production seulement. En dev, Active Job utilise `async` et les e-mails sont écrits dans `tmp/mails/` (delivery_method `:file`).
- Tests : Minitest + fixtures (`fixtures :all`), parallélisés ; `Devise::Test::IntegrationHelpers` disponible dans les tests d'intégration.
- Lint/sécu : RuboCop `rails-omakase`, Brakeman, `importmap audit`. Déploiement : Docker + Kamal + Thruster (`config/deploy.yml` contient encore les valeurs d'exemple).

## Commandes

```bash
bin/setup --skip-server      # bundle install + db:prepare, sans lancer le serveur
bin/dev                      # foreman : Puma + tailwindcss:watch (port $PORT, défaut 3000)
bin/rails tailwindcss:build  # compiler le CSS une fois (si on ne passe pas par bin/dev)
bin/rails db:prepare         # créer / migrer la base
bin/rails db:seed            # données de démo (dev uniquement) : awa@example.com, issa@…, fatou@…, moussa@… / « password »

bin/rails test                                   # tests unitaires et d'intégration
bin/rails test test/models/tontine_test.rb       # un fichier
bin/rails test test/models/tontine_test.rb:12    # un test, par numéro de ligne
bin/rails test -n /current_cycle/                # un test, par nom (regex)
bin/rails test:system                            # tests système (aucun pour l'instant)

bin/rubocop                  # lint (bin/rubocop -a pour autocorriger)
bin/brakeman --no-pager      # analyse de sécurité
bin/importmap audit          # vulnérabilités des dépendances JS
```

La CI (`.github/workflows/ci.yml`) lance brakeman, importmap audit, rubocop, puis `bin/rails db:test:prepare test test:system` avec `DATABASE_URL` vers un Postgres de service. En local, `config/database.yml` définit un rôle Postgres fixe (`user` / `password` codés en dur dans le bloc `default`) et les bases `tontine_development` / `tontine_test` : adapter ce rôle ou fournir `DATABASE_URL`.

### Sans Ruby local : Docker

`compose.yaml` + `Dockerfile.dev` définissent la pile de développement (`db` Postgres 16, `web` Ruby 3.2.11 avec le dépôt monté dans `/app` et les gems dans le volume `tontine_bundle`). Le service `web` fait `bundle install` si besoin, `db:prepare`, `db:seed`, compile Tailwind, lance `tailwindcss:watch` puis Puma sur le port 3000. Les fichiers du dépôt sont en CRLF sous Windows : dans un conteneur Linux, appeler `ruby bin/rails …` (et non `bin/rails`) pour contourner le shebang ; `bin/dev` ne fonctionne pas dans le conteneur.

```bash
docker compose up -d            # première fois : build + bundle install (plusieurs minutes), puis http://localhost:3000
docker compose logs -f web      # suivre le démarrage (« Listening on http://0.0.0.0:3000 »)
docker compose exec web ruby bin/rails test       # suite de tests (RAILS_ENV=test ruby bin/rails db:prepare la première fois)
docker compose exec web ruby bin/rubocop
docker compose exec web ruby bin/rails console
docker compose down              # arrêt ; ajouter -v pour supprimer base et gems
```

Une fois la pile créée, Docker Desktop la liste sous « tontine » dans l'onglet Containers : boutons démarrer/arrêter, logs, et lien vers le port 3000.

## Architecture du domaine

Tout tourne autour de `Tontine` (`app/models/tontine.rb`) ; les règles métier sont dans les modèles, les contrôleurs restent minces.

Le module de l'application est `TontineFaso` (`config/application.rb`) : il ne doit pas s'appeler `Tontine`, sinon il masque le modèle du même nom et Zeitwerk ne charge plus `app/models/tontine.rb`.

- **Cycle de vie** : `pending` (préparation : membres et ordre modifiables) → `active` (`Tontine#activate` : ≥ 2 membres, tire l'ordre au sort si `define_schedule` n'a pas été appelé, fixe `end_date = cycle_date(total_cycles)`) → `completed` (automatique quand tous les tours sont versés, ou `close`) ; `close` sur une tontine `pending` donne `cancelled`.
- **Cycles** : `frequency` est une chaîne (`daily|weekly|biweekly|monthly`, `Tontine::FREQUENCIES`). `current_cycle` est calculé depuis `start_date` et plafonné au nombre de membres (`total_cycles`) ; `cycle_date(n)` donne la date du cycle n. Il y a autant de cycles que de membres.
- **Membres** : `TontineMembership` (unique par user/tontine). Le gestionnaire est ajouté comme membre à la création. `removable?` = non gestionnaire et tontine `pending`. `in_good_standing?` = nb de contributions confirmées ≥ `current_cycle`.
- **Invitations** : `Invitation` avec jeton (`SecureRandom.hex(20)`, 7 jours). Une seule invitation `pending` par e-mail et par tontine (validation + index partiel), interdite si l'e-mail est déjà membre ou si la tontine a démarré. Flux : `GET /invitations/:token` (page de présentation, exige d'être connecté ; Devise renvoie sur la page après connexion/inscription) puis `POST /invitations/:token/accept` → `Invitation#accept!`. Le lien est aussi affiché sur la page Membres pour être copié.
- **Contributions** : `Contribution` unique par (user, tontine, cycle). Le montant et le cycle sont imposés par le serveur (`ContributionsController#build_contribution`) ; le membre choisit seulement le moyen de paiement. `Payment#process!` est une **simulation** : `Payment::INSTANT_METHODS` (mobile money) → paiement `completed` + `Contribution#confirm!` immédiat ; `bank_transfer` → paiement `processing`, contribution `pending` jusqu'à `confirm`/`reject` par le gestionnaire.
- **Tours** : `DistributionSchedule` (un bénéficiaire par cycle, un tour par bénéficiaire). `distribute` exige `due?` (cycle atteint) et `Tontine#eligible_for_distribution?` (membre, pas encore servi, à jour), marque `received_fund` et termine la tontine au dernier tour.
- **Autorisation** : concern `TontineScoped` (`set_tontine`, `ensure_member`, `ensure_owner`) inclus par les contrôleurs imbriqués sous `/tontines/:tontine_id`. Pas de rôles : propriétaire (`User#owns?`) ou membre.
- **Mailer** : `TontineMailer` (invitation, rappel de contribution, notification de versement), envoyé en `deliver_later` ; vues texte + HTML dans `app/views/tontine_mailer/`.
- **Front** : vues ERB utilisant les classes composants Tailwind ; actions non-GET avec `button_to` (+ `data: { turbo_confirm: }`), jamais `link_to method:`. Deux contrôleurs Stimulus : `order` (réordonner les tours, page `tontines/schedule`) et `clipboard` (copier le lien d'invitation).

## Fixtures de test

Les fixtures décrivent un scénario cohérent (voir `test/fixtures/*.yml`) : la tontine `epargne` (mensuelle, démarrée le 10/01/2025, membres Awa/Issa/Fatou, Awa gestionnaire) est au cycle 2 à `REFERENCE_DATE` (20/02/2025, défini dans `test_helper.rb`) ; Issa a reçu le tour 1, son virement du cycle 2 est en attente. La tontine `projet` est en préparation (Awa, Issa) avec une invitation en attente pour Fatou et une invitation expirée. Utiliser `travel_to` pour tout test dépendant du cycle courant.
