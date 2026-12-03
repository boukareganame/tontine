# Tontine Faso

Application Rails 8 de gestion de tontines (épargne rotative) : un gestionnaire crée une tontine, invite des membres par e-mail, chaque membre contribue à chaque cycle et la cagnotte est versée à tour de rôle.

## Prérequis

- Ruby 3.2.11 (voir `.ruby-version`)
- PostgreSQL
- Aucun outil Node : les assets passent par Propshaft, importmap et le binaire Tailwind embarqué dans la gem.

## Démarrage

```bash
bin/setup --skip-server   # dépendances + base de données
bin/rails db:seed         # données de démonstration (développement)
bin/dev                   # serveur sur http://localhost:3000
```

La base locale est configurée dans `config/database.yml` (rôle Postgres du bloc `default`) ; vous pouvez aussi fournir `DATABASE_URL`.

Comptes de démonstration (mot de passe `password`) : `awa@example.com` (gestionnaire), `issa@example.com`, `fatou@example.com`, `moussa@example.com`.

En développement, les e-mails ne sont pas envoyés : ils sont écrits dans `tmp/mails/`. Le lien d'invitation est aussi affiché sur la page « Membres » de la tontine pour être copié.

## Avec Docker (sans Ruby sur le poste)

```bash
docker compose up -d       # première fois : construction de l'image et installation des gems (plusieurs minutes)
docker compose logs -f web # attendre « Listening on http://0.0.0.0:3000 »
```

Puis http://localhost:3000. La base et les données de démonstration sont créées automatiquement. Ensuite, la pile « tontine » se démarre et s'arrête depuis Docker Desktop (onglet Containers).

```bash
docker compose exec web ruby bin/rails test     # tests
docker compose exec web ruby bin/rails console  # console
docker compose down                             # arrêt (ajouter -v pour tout effacer)
```

## Fonctionnement

1. **Création** : nom, montant de la contribution, fréquence (quotidienne, hebdomadaire, bimensuelle, mensuelle), date du premier cycle. Le gestionnaire est le premier membre.
2. **Membres** : invitations par e-mail (valables 7 jours). L'invité crée un compte ou se connecte, puis accepte l'invitation.
3. **Ordre des tours** : le gestionnaire ordonne les bénéficiaires (ou laisse le tirage au sort à l'activation). Un tour par membre, une date par cycle.
4. **Activation** : à partir de 2 membres. Membres et ordre sont alors figés.
5. **Contributions** : à chaque cycle, chaque membre paie le montant fixé. Les paiements mobile money sont simulés et confirmés immédiatement ; un virement bancaire reste en attente jusqu'à confirmation par le gestionnaire.
6. **Versements** : quand le cycle est atteint et que le bénéficiaire est à jour, le gestionnaire marque le tour comme versé. La tontine se termine automatiquement après le dernier tour.

Aucune passerelle de paiement n'est branchée : `Payment#process!` simule le succès.

## Tests et qualité

```bash
bin/rails test        # Minitest (modèles, contrôleurs, mailers)
bin/rubocop           # style rails-omakase
bin/brakeman -q       # analyse de sécurité
```
