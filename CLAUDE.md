# Pharma-Suite

Gestion RH, pointage, paie variable et commandes pour une pharmacie d'officine
en Algérie. Coexiste avec **EASYPHARM** (stock/trésorerie, HyperFileSQL sur PC
Windows) et **Chifa Officine** (CNAS).

---

## ⚠️ Comment lire ce fichier

Il est en deux parties, et la distinction est importante :

- **Partie 1 — État actuel** : ce qui existe réellement dans le dépôt
  aujourd'hui. C'est la vérité terrain. Les conventions décrites ici sont
  celles du code existant : les respecter quand on modifie l'existant.
- **Partie 2 — Cible** : ce qui est prévu mais **n'existe pas encore**. Ne
  jamais supposer qu'un fichier, dossier ou commande de cette partie est
  disponible. Vérifier avant d'utiliser.

En cas de contradiction entre les deux, **l'état actuel gagne** pour le code
existant, la cible gagne pour le code nouveau.

---

# PARTIE 1 — ÉTAT ACTUEL

## Ce que contient le dépôt

Un seul composant : `backend/` — une API FastAPI, ~98 fichiers Python.

```
backend/
├── Dockerfile
├── requirements.txt          # + requirements-dev.txt pour les tests
├── pytest.ini
├── alembic.ini
├── alembic/versions/
│   ├── 001_baseline.py       # migration de référence unique
│   └── baseline/             # schema.sql + seeds.sql
├── tests/paie/               # pytest, sans base : session simulée
└── app/
    ├── main.py               # app FastAPI, logging loguru, scheduler APScheduler
    ├── core/                 # config.py, database.py, security.py
    ├── api/v1/               # 18 routers (~10 800 lignes)
    ├── models/               # 16 modules SQLAlchemy (~1 240 lignes)
    ├── schemas/              # auth.py, sync.py uniquement (38 lignes)
    └── services/             # sms_queue, stock_segmentation, prevision/ (calcul des commandes)

docs/
├── 02-sync-contrat.md        # contrat de l'agent EASYPHARM, reconstitué depuis le code
├── 04-paie-regles.md         # paie : présence, part fixe, part variable, traçabilité
├── 05-stock-guide.md         # indicateurs du stock, méthode de prévision
└── 06-commandes.md           # module Commandes : cycle, mini / maxi, génériques, tensions
```

Le produit s'appelle **PharmaSuite**. Le nom « synergo » est mort : il ne doit
plus apparaître nulle part, sauf dans `SMS_GATEWAY_TOKEN`, dont la valeur est
un contrat avec le boîtier SMS.

Second composant : `agent-easypharm/` — l'agent de synchronisation qui tourne
sur le PC Windows de l'officine. Lit EASYPHARM par le connecteur **OLE DB
HFSQL** (`PCSOFT.HFSQL`, via ADO piloté par `win32com`) — pas ODBC : le mot de passe des
fichiers passe en `Extended Properties="Password=*:…"` — et
pousse vers `POST /sync/{table}`. Flux à sens unique, l'agent n'écrit jamais
dans EASYPHARM. Curseur de reprise gardé côté serveur, pas en local. Ses tests
tournent sans provider OLE DB ni réseau (`cd agent-easypharm && pytest`).

Troisième composant : `mobile/` — l'application Flutter (Android et web),
démarrée le 2026-11-11. **Socle seulement** : cinq thèmes (bleu médical par
défaut, sombre, vert, turquoise, indigo) choisis dans les préférences et
conservés sur l'appareil, navigation adaptative (menu latéral sur PC, barre
du bas sur portable), section Accueil en état « Bientôt disponible ». **Connexion
réelle** : écran `/connexion` (deux volets), `POST /auth/login` puis
`GET /auth/me`, session (jeton + profil) gardée dans shared_preferences,
redirection go_router tant qu'on n'est pas connecté, déconnexion dans le menu
et les préférences. **Écran Stock réel** (`/stock`, `/stock/:id`), présentation
« à traiter d'abord » : tuiles ruptures / sous le seuil / valeur à risque,
groupes à commander, péremption à risque, surstock (`GET /stock/a-traiter`),
puis tout le stock (familles, laboratoire, tri, liste paginée avec jauge stock / maximum /
sécurité) ; fiche produit avec conseil, jauge, projection du stock en FEFO,
lots à risque, réapprovisionnement (CMM, CMJ, délai, SS, max), prix et case
« consommable » (titulaire) ; liste et fiche côte à
côte sur PC. **Calendrier et réglages** (`/preferences/reglages`) : gardes
(saisie, confirmation des gardes détectées), Ramadan et Aïd, jours fériés,
constantes du calcul des commandes et budget mensuel ; **Commandes**
(`/commandes`, `/commandes/:fournisseur`) : budget du mois, une carte par
grossiste, panier avec quantités modifiables, validation et bon WhatsApp ;
**Consommables**
(`/preferences/consommables`) : proposés à confirmer ou refuser, puis
confirmés ; modification réservée au titulaire (rôle `admin`). Les
Préférences ne gardent que le thème, ces deux entrées et « Se déconnecter »
(seul accès à la déconnexion sur portable). Interface en français (`flutter_localizations`). Riverpod, go_router, shared_preferences, Dio (client authentifié :
jeton ajouté, déconnexion sur 401) et freezed (+ json_serializable, fichiers
générés committés) sont en place ; **Drift et le hors-ligne n'existent pas
encore**. Deux applications Android à partir du même code (flavors Gradle) : `pharmasuite`
(`lib/main.dart`) et `choufly` (`lib/main_choufly.dart`, `dz.synapse.choufly`,
« Choufly by Synapse startup » : connexion puis l'écran Choufly seul, adresse
publique de l'API par défaut) ; `flutter build apk` exige donc `--flavor`. Clé de
signature dans `android/key.properties` + `android/app/synapse-release.jks`,
jamais committés. La version web route par `#/` (ex. `/#/stock/5`). La photo de l'écran de connexion
(`assets/images/connexion.webp`) est une image Envato filigranée, provisoire :
licence à acheter avant la production. Voir `mobile/README.md`.
La version web se construit avec `--no-web-resources-cdn` et embarque ses
polices (Roboto, Sora) : elle ne doit rien télécharger depuis Internet.

**N'existe pas** (ne pas y faire référence, ne pas supposer que ça marche) :
`Makefile` · `ml/` · aucune CI.

## Commandes réelles

```bash
cd docker                          # le seul compose du dépôt
cp .env.example .env               # puis renseigner les secrets
docker compose build api
docker compose run --rm api alembic upgrade head   # schéma (001 baseline, 002…)
docker compose up -d               # api + postgres + redis + pgadmin
docker compose logs -f api

cd backend
pip install -r requirements-dev.txt
pytest                             # tests, sans postgres
```

`docker/docker-compose.yml` est le seul fichier compose : l'API (port 8000)
y tourne à côté de l'application web (service `web`, port 8090 : Flutter
compilé dans l'image puis servi par nginx, qui relaie `/api/` vers l'API),
de postgres (5439 sur l'hôte), redis et pgadmin (8085). Les
secrets viennent de `docker/.env`, jamais committé. `API_DB_NAME` donne à
l'API sa propre base dans ce postgres. Les migrations ne se lancent pas au
démarrage du conteneur : c'est une étape volontaire.

L'API expose `/api/v1/docs` (Swagger) et `/health`.
Il n'y a **pas** de `make dev` / `make test` / `make api-client`.

## Stack réelle

- FastAPI 0.115 · SQLAlchemy 2.0.35 (async, `asyncpg`) · Alembic 1.13 · Pydantic v2
- PostgreSQL 16 (pas de TimescaleDB installé aujourd'hui)
- Auth : JWT `python-jose`, mots de passe `passlib[bcrypt]`
- Logs : `loguru`, avec pont depuis `logging` stdlib
- Scheduler : `apscheduler`, timezone `Africa/Algiers` (segmentation ABC/XYZ mensuelle)
- Calcul : `numpy`, `pandas` (prévision des commandes, `services/prevision/`)
- `anthropic` (SDK 2.x) — utilisé par Choufly (texte→SQL en lecture seule)

## Conventions du code existant

Ces conventions ne sont pas idéales, mais elles sont cohérentes sur les
18 routers. **Les suivre quand on modifie l'existant**, ne pas réécrire un
router au passage.

- **Un domaine = un fichier** dans `app/api/v1/<domaine>.py`, monté dans
  `app/api/v1/router.py`. Il n'y a pas de couche `service`/`repository` : les
  routers contiennent la logique métier et l'accès base.
- **SQL brut assumé.** Une grande partie des lectures passe par
  `await db.execute(text("""..."""))` avec paramètres nommés, pas par l'ORM.
  Les modèles SQLAlchemy servent surtout au sync et aux écritures.
  **Toujours** passer les valeurs en paramètres liés (`:param`), jamais en
  f-string.
- **Tout est `async def`.** Session via `Depends(get_db)`, auth via
  `Depends(get_current_user)`.
- **Réponses** : dict ou modèle Pydantic renvoyé nu. Il n'y a **pas**
  d'enveloppe `{data, error}` ; les erreurs sont des `HTTPException`.
- **Argent** :
  - tables miroir d'EASYPHARM (`sorties`, `entrees`, `achats`, `caisse`…) →
    `Numeric(15, 4)`, imposé par le format source, ne pas changer ;
  - tables propres au projet (`performance_mensuelle`, `objectifs_mensuels`) →
    `Numeric(14, 2)`.
- **Horodatages** : `DateTime(timezone=True)` + `server_default=func.now()`
  côté modèles ; `datetime.now(timezone.utc)` côté Python. Stockage UTC,
  affichage `Africa/Algiers`.
- **Migrations écrites à la main**, numérotées séquentiellement à partir de la
  baseline (`002_...py`, `revision = "002"`, `down_revision = "001"`). Les ops
  Alembic (`op.create_table`, `op.add_column`) comme le SQL brut via
  `conn.execute(sa.text(...))` sont acceptés. Autogenerate reste inutilisable :
  `alembic/env.py` n'importe que 10 des 16 modules de modèles, donc son
  `target_metadata` est incomplet.
- **`001_baseline.py` ne se rejoue jamais sur une base existante.** Elle fige
  le schéma issu des 39 migrations historiques. Base déjà en service :
  `alembic stamp 001`.
- **Langue** : docstrings, commentaires et noms de colonnes en français ;
  messages de commit en anglais.

## Modules métier existants

| Router | Rôle |
|---|---|
| `auth` | JWT, utilisateurs |
| `sync` | upsert batch générique depuis l'agent EASYPHARM (`POST /sync/{table}`) |
| `dashboard`, `kpis`, `finance` | agrégats CA, marge, trésorerie |
| `stock`, `ventes`, `achats` | miroir des données EASYPHARM |
| `clients`, `crm` | fichier client, relances SMS |
| `chifa` | bordereaux, factures, rejets CNAS |
| `caisse` | opérations, dépenses, comptes |
| `performance` | KPIs employés, enveloppe et primes de rendement |
| `grh_employes` | fiches employés, demandes de congé |
| `grh_presence` | présence mensuelle auto-détectée + overrides manuels |
| `tasks` | tâches assignées aux employés |
| `sms` | passerelle SMS avec file d'attente |
| `modules/calendrier` | gardes, Ramadan et Aïd, jours fériés — **premier module au format cible** (`app/modules/calendrier/` : router, service, repository, schemas ; réponses `{data, error}`) |
| `modules/alertes` | `GET /alertes` : ce qui demande une action, par urgence (aujourd'hui, cette semaine, à surveiller), recalculé à chaque lecture depuis le Stock, le suivi des livraisons, les tensions et les propositions à confirmer ; rien n'est stocké. Chaque alerte porte une action (commander, ouvrir un écran, confirmer une tension). Écran mobile `/alertes` (design « par priorité » : filtres par famille, « En bref » à droite sur PC). |
| `modules/inventaire` | Inventaire tournant (migration 018) : liste du jour figée (`inventaire_liste`, 20 produits par défaut) — suspects d'abord (à 0 dans EASYPHARM mais vendus dans les 30 jours), puis les produits dont le dernier comptage dépasse la fréquence de leur classe (A 30, B 90, C 180 jours, réglages `inventaire_*`) ; comptages (`inventaire_comptages`, un par produit et par jour, stock EASYPHARM figé, écart valorisé, cause) ; « à corriger dans EASYPHARM » jusqu'à ce qu'on coche (PharmaSuite n'écrit jamais dans EASYPHARM) ; exactitude du mois. Écran mobile `/inventaire` (design « liste du jour » : − / + ou saisie, ✓, cause de l'écart, « Compter un autre produit »). |
| `modules/paie` | Salaire **brut** du mois (titulaire seulement) : part fixe (`services/paie/part_fixe.py`, règle 7 : base et ancienneté au prorata, transport et panier par jour de présence effective, heures sup saisies, retenue d'absence) + prime de rendement (`performance_mensuelle`). `GET /paie/{a}/{m}`, `PUT /paie/{a}/{m}/heures-sup/{id}`, `POST /paie/{a}/{m}/valider` (bulletin versionné, `paie_bulletins`), `PUT /paie/employes/{id}` (poste, entrée, sortie, heure de début, dans la paie), `POST /paie/employes/importer` (fiches depuis les utilisateurs d'EASYPHARM, `groupware` ; une fiche existante garde poste et dates). Migration 021. Règles : `docs/04-paie-regles.md`. Écran mobile `/paie`, `/paie/:id` (titulaire : menu latéral sur PC, Préférences sur portable ; design « liste + bulletin avec radar » : part fixe ligne par ligne, plancher et mérite, radar des critères face à la moyenne de l'équipe (100), tableau des critères, heures sup, recalcul des primes, validation). |
| `modules/categories` | Catégories de prime (titulaire, migration 023) : `GET /categories/{a}/{m}` (enveloppe, CA et montant par catégorie, « sans catégorie » au taux princeps, dernier classement), `…/laboratoires` (triés par CA du mois, `PUT /categories/laboratoires/{id}` marque générique), `…/produits` (vendus sans catégorie ou classés à la main), `PUT /categories/produits/{id}` (choix à la main, `nomenclature.categorie_manuelle`, jamais écrasé ; null rend à l'automatique), `POST /categories/classer` (générique++ si marge moyenne des lots > seuil `categories_seuil_generique_plus`, générique si laboratoire générique, princeps sinon ; tracé dans `categories_classements`). Écran mobile `/preferences/categories` (design « tout sur une page »). |
| `modules/choufly` | **Choufly**, questions en français sur les données (titulaire seulement, migration 024) : Claude (`ia.py`, `claude-opus-5-5`, sortie structurée) traduit la question en une requête SQL et dit comment la présenter (titre, colonnes typées, graphique) ; la requête est contrôlée (`securite.py` : une seule instruction SELECT/WITH, ni mot-clé d'écriture ni fonction système), encapsulée (`LIMIT` 501), exécutée sur une connexion à part en transaction `READ ONLY`, `SET LOCAL ROLE choufly_lecture`, `statement_timeout` 5 s, toujours annulée. Une erreur ou un refus du contrôle : un seul essai de correction. Résultat mis en forme ici (chiffres clés, tableau, graphique), **jamais envoyé à l'API**. **Anonymisation** (`anonymisation.py`) de tout ce qui part vers Claude (question, question et requête précédentes, messages d'erreur) : chaque mot d'un nom de malade connu (`clients`, `instance_produits`, `ordonnancier`, `sorties` des deux dernières années) devient `NOM_1`, `NOM_2`…, un numéro de 8 chiffres ou plus perd ses quatre derniers (`12345678****`) ; produits, laboratoires, employés, colonnes et vocabulaire courant ne sont jamais masqués ; les vraies valeurs sont remises dans les chaînes de la requête (apostrophes doublées) après le contrôle, avant l'exécution. **Un résultat ne montre jamais de nom de malade ni de numéro d'assurance** (règle 28 du prompt : Claude ne les sélectionne pas, il numérote les malades ; garde-fou local `pseudonymiser_resultat` : colonne de malade, numéro de 8 chiffres ou plus, ou cellule faite d'un nom de malade connu → « Malade n », avant l'écran et le CSV). Malades chroniques : `patients_chifa` (prochaine visite estimée, montants cumulés), décrits au prompt (règle 26), malades d’une maladie chronique servis un jour donné (règle 27, par `classe_maladie`). Prompt : colonnes réelles lues dans la base + notes et règles métier (`contexte.py`). Journal `choufly_journal` (question, SQL, nombre de lignes, erreur, gardée), jamais les résultats. `GET /choufly/etat`, `POST /choufly/questions` (`precedente_id` pour une question de suite), `GET /choufly/questions` (historique), `GET /choufly/questions/{id}` (relance sans IA), `PUT …/{id}/garde`. Écran mobile `/choufly` (bouton ↺ « nouvelle question » qui vide la page et coupe la question de suite ; design « carnet de questions » : « Mes questions » à gauche sur PC, en volet sur portable ; chiffres clés, tableau, graphique, SQL, « ce que Choufly a compris », CSV ; menu latéral sur PC, Préférences sur portable). |
| `modules/commandes` | proposition du soir par fournisseur (méthode du rejeu, `services/prevision/`), brouillons, validation (titulaire ou employé désigné), bon WhatsApp, budget du mois — format cible. Tables `commandes`, `commandes_lignes`, `fournisseurs_commande`, `commandes_valideurs` (migration 012). Écran mobile `/commandes` (design « épuré, deux volets » : grossistes en lignes compactes à gauche, panier à droite avec filtres, ⇄ changer de générique, glisser une ligne sur un autre grossiste sur PC, volet d'actions sur portable ; barre fixe du bas). Préférences › Fournisseurs et validation : tous les fournisseurs (inactif par défaut sans commande depuis 30 jours), type, WhatsApp, employés valideurs. Génériques par code DCI (`services/prevision/generiques.py`, migration 013) : classe chronique (`classe_maladie`) → toutes les marques, sinon les plus vendues ; section « Génériques » de la fiche produit. Stratégie **mini / maxi** (`proposition.decider_minmax`, migration 014) : taille d'ordonnance, lot habituel minimal, couverture par classe ABC, DCI interchangeables calculées ensemble ; produits en tension détectés puis confirmés (`produits_tension`, Préférences › Produits en tension). « Pourquoi cette quantité ? » (`GET /commandes/calcul/{id}`, `scripts.expliquer_quantite`). Suivi des livraisons (`rapprochement.py`, `GET /commandes/suivi`) : réceptions EASYPHARM rapprochées des lignes envoyées (attendue, livrée, partielle, manquante), « en cours » et budget engagé réduits au reste à recevoir, taux de service par grossiste ; écran `/commandes/livraisons` (onglet « Livraisons », vue « par produit » avec bouton « Autre grossiste ») et `/commandes/livraisons/commandes[/:id]` (vue « par commande », deux volets, « Recommander chez un autre grossiste »). Grossiste préféré par produit (`produits_fournisseur_prefere`, migration 016, `PUT /commandes/preferes/{id}`) : proposé après un changement de grossiste, il remplace le fournisseur du dernier achat. Écran Stock aligné sur ce mini / maxi quand le calcul est prêt (`service.seuils_si_prets`, non bloquant ; bloc `commande` de `/stock/{id}/indicateurs`, `aligne_commandes` de `/stock/a-traiter`), seuils simples sinon. « Commander » (écran Stock, fiche) : `POST /commandes/ajouter`, ajoute au brouillon du jour du fournisseur principal (son panier proposé est préparé au besoin). |

## Pièges connus (ne pas se faire avoir)

- **`crm_clients` et `tasks` n'existent dans aucune migration ni aucun
  modèle**, alors que `crm.py` et `tasks.py` les interrogent. Sur une base
  reconstruite depuis la baseline, ces deux modules échouent. Les tables de
  production ont dû être créées à la main. À reprendre.
- **Sept tables n'ont aucun modèle SQLAlchemy** et ne vivent que par la
  baseline : `demandes_conge`, `historique_stock_jour`, `holidays`,
  `presences_overrides`, `sms_logs`, `task_assignments`, `task_templates`.
  Ne jamais supposer que les modèles décrivent le schéma en entier.
- **CORS fermé par défaut** (`CORS_ORIGINS`, liste séparée par des virgules,
  vide en production) : l'application web passe par nginx sur la même
  origine. En développement Flutter web, y mettre l'origine du navigateur.
- **Aucun secret n'a de valeur par défaut** dans `app/core/config.py`
  (corrigé le 2026-11-17). L'API refuse de démarrer sans `DB_PASSWORD`,
  `SECRET_KEY` (32 caractères au moins) et `SYNC_AGENT_PASSWORD` ;
  `ANTHROPIC_API_KEY` vide désactive Choufly. **La clé Anthropic committée
  dans le commit initial reste dans l'historique Git : elle doit être
  révoquée dans la console Anthropic.**
- **Paie en `Decimal` de bout en bout** (corrigé le 2026-11-18) : enveloppe
  (`_calc_enveloppe_prime`) et répartition (`app/services/paie/repartition.py`).
  Les montants ne passent en `float` qu'au bord, dans la réponse JSON.
- **Retard déduit de la première vente** (migration 022, en attendant une
  pointeuse) : première vente plus de 45 minutes après l'heure de début
  (`employes.heure_debut`, sinon les réglages `paie_heure_debut` et
  `paie_heure_debut_ramadan`). Les jours fériés de la grille viennent aussi
  de `holidays` (saisis dans le Calendrier) et des Aïd d'`evenements_calendrier`.
- **La présence est déduite des ventes** (`sorties.utilisateur`). Pour un poste
  qui ne vend pas au comptoir (`postes_travail.vend_au_comptoir = false`,
  préparateur), un jour sans vente est « à confirmer », pas « absent » : la
  paie le compte présent à l'heure (bénéfice du doute) et le signale.
- **Deux tables « postes »** : `postes` est le miroir des postes de caisse
  d'EASYPHARM (ordinateurs) ; les postes de travail (salaire de base, poids
  des KPIs) sont dans `postes_travail` (migration 019).
- **Le score de prime est *distributif*, pas absolu.** `performance.py` calcule
  `score_kpi = (valeur_employé / total_équipe) × poids`, puis
  `part = score / Σ scores`. Trois conséquences contre-intuitives :
  1. `score_global` n'est **pas** une note sur 100 — malgré le commentaire du
     modèle — mais un cumul de parts d'équipe, borné par Σ des poids ;
  2. la somme des poids **n'a pas besoin de faire 100** : le facteur d'échelle
     s'annule à la normalisation (aujourd'hui les 8 KPIs actifs totalisent 95) ;
  3. l'enveloppe est **toujours distribuée en entier**, même si toute l'équipe
     sous-performe. Il n'y a pas de mécanisme d'enveloppe non consommée
     (l'enveloppe suit déjà le CA du mois).
  Depuis le 2026-11-18, chaque employé est noté avec les poids de **son poste**
  (`kpi_poids_poste`, sinon `kpi_definitions.poids`), et les KPIs de volume
  (`kpi_definitions.volume`) sont **ramenés aux jours de présence** puis
  étendus aux jours comptés comme travaillés (congé, maladie, férié) avant le
  score.
- **Docstring fausse dans `_calc_enveloppe_prime`** : elle annonce
  `'gentype:generique_remb' → generique = 1 AND remb_cvm = 1`, alors que le SQL
  filtre sur `nomenclature.categorie = 'generique++'`.
- **Choufly ne doit jamais envoyer de résultat à l'API Anthropic** (règle 6) :
  seulement la question, la structure de la base et la requête SQL, **anonymisées** (noms de malades en `NOM_n`, numéros d'assurance sans leurs quatre derniers chiffres). Un malade qui porte le nom d'un employé n'est pas masqué (le nom de l'employé est gardé pour que « ventes de Sara » marche). Le contrôle ignore le contenu des chaînes `'…'` (un nom remis dans la requête n'est pas un mot-clé) ; `E'…'` et `/* */` sont refusés. L'ancien
  `chatbot.py`, qui envoyait jusqu'à 50 lignes de résultats, a été supprimé le
  2026-12-10. La lecture seule tient à trois barrières : contrôle de la requête
  (`modules/choufly/securite.py`), transaction `READ ONLY` sous le rôle
  `choufly_lecture` (sans `users` ni `groupware`), délai de 5 s. Une table créée
  plus tard est lisible par ce rôle (privilèges par défaut) : si elle contient
  un secret, lui retirer le droit (`REVOKE SELECT … FROM choufly_lecture`).

---

# PARTIE 2 — CIBLE (n'existe pas encore)

Tout ce qui suit est une intention d'architecture. **Aucun de ces chemins
n'existe aujourd'hui.** Les créer au fur et à mesure, pas d'un coup.

## Backend cible

- Un module = `backend/app/modules/<nom>/` avec `router.py`, `service.py`,
  `models.py`, `schemas.py`, `repository.py`.
- Les routers n'appellent que `service.py` ; toute écriture passe par
  `repository.py`, aucune session SQLAlchemy dans un router.
- Enveloppe de réponse `{ "data": ..., "error": null }`.
- Le backend n'importe jamais torch/tensorflow : il appelle `ml/` en HTTP.

**Migration depuis l'existant** : appliquer ce découpage aux **nouveaux**
modules uniquement. Ne pas convertir `stock.py` (1 620 lignes) ou
`dashboard.py` (1 294 lignes) sans demande explicite — ce sont des chantiers à
part entière, pas des effets de bord.

## Front Flutter cible

- Flutter 3.x, Android prioritaire, Flutter Web pour l'admin.
- Riverpod (état) · go_router (navigation) · Drift (local) · Dio (réseau).
- Une feature = `mobile/lib/features/<nom>/` avec `presentation/` et
  `application/` (providers Riverpod), rien d'autre.
- `mobile/lib/domain/` n'importe jamais `package:flutter` : logique métier
  pure, testable.
- Un widget n'appelle jamais Dio ni Drift directement, toujours via un provider.
- Modèles : `freezed` + `json_serializable`, jamais de classe écrite à la main.
- Chaque écran a un état vide, un état chargement et un état erreur —
  `AsyncValue.when` systématiquement.
- UI mobile-first : concevoir d'abord pour 390 px de large.
- Générés, ne jamais éditer : `mobile/lib/data/api/generated/`,
  `**/*.g.dart`, `**/*.freezed.dart`.

## Offline-first cible — non négociable une fois le front démarré

- L'app reste utilisable sans réseau en lecture **et** en écriture.
- Toute mutation est écrite d'abord dans Drift, puis empilée dans `pending_ops`
  (pattern outbox), puis synchronisée par un worker.
- Chaque mutation porte un `client_uuid` pour l'idempotence côté serveur.
- Ne jamais bloquer l'UI sur un appel réseau.

## ML cible

- Service séparé `ml/`, appelé en HTTP par le backend.
- Modèles TFLite embarqués dans `mobile/assets/models/`.
- Aujourd'hui le calcul prédictif vit dans `app/services/prevision/`
  (numpy/pandas), en process. L'ancien moteur (`assistant_achat`,
  `purchase_engine/`, tables `parametres_stock` et `previsions_demande`) a
  été retiré le 2026-11-16 (migration 017).

## Outillage cible

- `Makefile` : `make dev`, `make test`, `make api-client`.
- `backend/tests/` avec pytest, dont `backend/tests/paie/`.
- `docs/` : `00-domaine.md`, `01-schema-db.md`, `03-chifa-integration.md`
  (`04-paie-regles.md` existe depuis le 2026-11-18). Le numéro **02** est pris par `02-sync-contrat.md`, qui
  existe déjà (Partie 1) — l'intégration Chifa et les règles de paie sont
  décalées d'un cran. Tant que ces quatre fichiers n'existent pas, la référence
  métier est la Partie 3 de ce fichier.

---

# PARTIE 3 — RÈGLES NON NÉGOCIABLES

Valables dans les deux parties, sans exception.

- **Confidentialité patient.** Aucune donnée patient ou d'ordonnance ne sort du
  réseau local vers une API tierce. Pour tout traitement d'ordonnance, proposer
  une solution locale (OCR on-premise). Choufly la respecte : ses résultats
  restent sur place (Partie 4, règle 6).
- **Secrets.** Ne jamais committer de `.env`, de dump SQL, de données réelles
  d'employés, ni de clé API en dur dans le code.
- **Argent.** Toujours `Numeric`, jamais `float`, ni en base ni dans les
  calculs intermédiaires. Précision : `Numeric(15, 4)` pour les tables miroir
  EASYPHARM, `Numeric(14, 2)` pour les tables propres au projet.
- **Temps.** Stockage UTC, affichage `Africa/Algiers`.
- **Paie.** Ne jamais modifier un calcul de paie ou de prime sans test de
  non-régression. Tant que `backend/tests/paie/` n'existe pas, le créer avec
  la première modification — pas après. La paie est la partie la plus sensible
  du projet.
- **Schéma.** Toute modification de schéma passe par une migration Alembic
  versionnée, jamais par `create_all` seul.
- **Code existant.** Le code de `backend/app/` encode la connaissance du
  schéma EASYPHARM/Chifa. En préserver le maximum : corriger et étendre plutôt
  que réécrire.

---

# PARTIE 4 — DOMAINE : PAIE ET POINTAGE

## Ce qui est déjà implémenté

**Part variable** (`app/api/v1/performance.py`, `app/models/performance.py`) :

- `prime_taux_config` : enveloppe = Σ (CA de la catégorie × `taux_pct`).
  Catégories seedées par la migration 038 :
  Princeps **0,5 %** · Générique **1 %** · Générique++ **3 %**.
  Un produit sans catégorie (`nomenclature.categorie` vide) compte au taux
  princeps (arbitrage du 2026-11-18).
  Configurable via `GET/POST/PATCH/DELETE /performance/prime-config`.
- `objectifs_mensuels` : mode `yoy` ou `fixe`, `pct_enveloppe_prime`.
- `kpi_definitions` : les critères et leurs poids (`poids`, en % du score)
  vivent **en base**, pas en dur dans le code. Le total doit faire 100 %.
- `performance_mensuelle` : `kpis` (JSONB), `score_global` /100, `pct_prime`,
  `prime_calculee`, plus `valide` / `valide_par` / `valide_le`.
- `employes.eligible_prime` exclut les comptes non nominatifs.

**Pointage** (`app/api/v1/grh_presence.py`) :

- Présence auto-détectée depuis `sorties.utilisateur` (les lignes de vente font
  foi en cas d'oubli de badge), corrigeable par override manuel horodaté et
  attribué. Statuts : `present`, `absent`, `conge`, `retard`, `maladie`.
- Jours fériés fixes algériens en dur : 1/1, 1/5, 19/6, 5/7, 1/11 ; plus ceux
  saisis dans le Calendrier (`holidays`) et les Aïd (`evenements_calendrier`).
- Retard détecté d'après la première vente (migration 022).

**Fiches employés** (`app/api/v1/grh_employes.py`) : poste, `date_entree`,
ancienneté calculée, demandes de congé avec workflow d'approbation.

## Règles métier convenues

- **Salaires de base par poste** : pharmacien assistant 42 000 · caissier
  40 000 · préparateur 35 000 (DA/mois).
- **Primes forfaitaires** : transport 300 DA/jour travaillé, panier
  600 DA/jour travaillé.
- **Tolérance de retard** avant sanction : 45 minutes.
- **Arrondi des heures** : au quart d'heure.
- **Heures supplémentaires** : majorées de 50 %.
- **Prorata** : employé arrivé ou parti en cours de mois → au prorata des jours.
- **Congé annuel, maladie, jour férié** : comptés comme travaillés pour le
  calcul de la part variable.
- **Plancher** : tout employé éligible et présent reçoit au minimum **50 % de
  la part égalitaire** (`enveloppe ÷ nombre d'éligibles`). Le solde de
  l'enveloppe est distribué au mérite.
- **Plafond** : la part variable peut dépasser une cible, il n'y a pas de
  plafond dur.
- **Contestation** : l'historique des recalculs doit être conservé. Seule la
  validation est tracée aujourd'hui (`valide_par`, `valide_le`) ;
  `performance_mensuelle` est unique par (employé, année, mois) et écrase le
  calcul précédent ; chaque calcul est aussi gardé dans `primes_calculs`
  (migration 020).

## ✅ Règles arbitrées (2026-08-19)

Les sept points laissés ouverts sont tranchés. Ce qui suit fait foi ; en cas de
contradiction avec une note antérieure, **c'est ce fichier qui gagne**.

### 1. Prime d'ancienneté — **1 000 DA par année, plafond 15 000 DA**

Le « 1000 % » était une coquille. Plafond atteint à 15 ans d'ancienneté.
Ancienneté calculée depuis `employes.date_entree`, en années révolues.

### 2. Taux de prime par catégorie — **la base fait foi : 0,5 / 1 / 3 %**

`prime_taux_config` (migration 038) l'emporte sur la note « 2 / 1 / 0,5 % »,
pour deux raisons : c'est la source la plus récente, et c'est la seule
cohérente sur le plan économique — récompenser le générique plus que le
princeps va dans le sens de la substitution générique encouragée par la CNAS.
La note inversait l'incitation.

Le troisième taux, **Générique++ à 3 %**, correspond à la catégorie
`nomenclature.categorie = 'generique++'`, renommée depuis `'promotion'` par la
migration 017 : les génériques aux meilleures conditions commerciales.

Ces taux restent configurables à chaud via `/performance/prime-config` — le
code ne doit jamais les coder en dur.

### 3. Poids des critères — **ajouter tâches et ponctualité, rééquilibrer à 100**

La note (CA 50 / tâches 30 / ponctualité 10 / autre 10) n'était pas
applicable : aucun KPI `tâches` ni `ponctualité` n'existe dans
`kpi_definitions`, alors que les modules `tasks` et `grh_presence` ont les
données. On crée les deux KPIs manquants et on réduit les 8 existants au
prorata :

| Code | Poids | Source |
|---|---|---|
| `ca_realise` | 20 | existant |
| `taches_completees` | 20 | **à créer** — `tasks`, terminées dans les délais |
| `nb_ventes` | 12 | existant |
| `ponctualite` | 10 | **à créer** — `grh_presence`, tolérance 45 min |
| `panier_moyen` | 7 | existant |
| `ca_complement_alim` | 7 | existant |
| `ventes_peremption_3` | 7 | existant |
| `nouveaux_clients` | 7 | existant |
| `clients_recuperes` | 7 | existant |
| `taux_recouvrement` | 3 | existant |
| **Total** | **100** | |

Le total à 100 est une **convention de lisibilité, pas une contrainte du
code** : le scoring étant distributif, le facteur d'échelle s'annule (voir
« Pièges connus »). Les deux nouveaux KPIs doivent être « plus haut = mieux »
et positifs, comme tous les autres, sinon le calcul relatif est faussé.

### 4. Plancher de la part variable — **50 % de la part égalitaire**

```
part_egalitaire = enveloppe / nb_eligibles_presents
plancher_i      = part_egalitaire * 0.5
reste           = enveloppe - Σ plancher_i
prime_i         = plancher_i + (score_i / Σ scores) * reste
```

Le plancher n'est dû qu'aux employés **éligibles et présents** sur le mois. Il
divise mécaniquement par deux l'écart de mérite : c'est le prix à payer pour
la garantie, et c'est assumé.

### 5. Absence non justifiée — **retenue de 1/30ᵉ du salaire de base par jour**

Sur la **part fixe uniquement**, et sur le seul salaire de base. Ni transport
ni panier ne sont retenus : ils sont déjà calculés par jour travaillé, donc
une absence les annule d'elle-même. La part variable n'est pas pénalisée non
plus : un jour d'absence fait mécaniquement baisser les KPIs. Retenir sur les
trois reviendrait à sanctionner trois fois le même jour.

### 6. Chatbot et données patient — **la règle de confidentialité s'applique**

Elle n'est pas assouplie. `chatbot.py` doit cesser d'envoyer à l'API Anthropic
toute donnée nominative : noms de clients, `id_client`, et le contenu de
`instance_produits` (patients en attente d'ordonnance).

Le schéma de la base et le SQL généré peuvent continuer à sortir — ce sont des
métadonnées, pas des données patient. Ce sont **les résultats** qui doivent
être filtrés avant l'étape 3 de formatage. Deux pistes, à arbitrer au moment
de l'implémentation : liste blanche de colonnes autorisées, ou formatage local
des résultats sans troisième appel au modèle.

**Fait le 2026-12-10** : `chatbot.py` est remplacé par le module
`modules/choufly`, qui retient la seconde piste — les résultats sont mis en
forme localement, rien n'est renvoyé au modèle.

### 7. Part fixe — **débloquée, reste à implémenter**

Ce n'était pas un arbitrage mais un chantier, désormais spécifié en entier :

```
part_fixe = salaire_base_poste
          + prime_anciennete            (règle 1)
          + 300 * jours_travailles      (transport)
          + 600 * jours_travailles      (panier)
          - (salaire_base / 30) * jours_absence_injustifiee   (règle 5)
```

Au prorata des jours si l'employé arrive ou part en cours de mois. Congé,
maladie et jour férié comptent comme travaillés pour la part variable — mais
**pas** comme jours ouvrant droit à transport et panier, qui rémunèrent une
présence effective.

Implémenté le 2026-11-18 : `app/services/paie/part_fixe.py` et le module
`app/modules/paie/` (voir `docs/04-paie-regles.md`).

---

## Arbitrages du 2026-11-18

- **Brut seulement** : PharmaSuite calcule le salaire brut ; cotisations CNAS
  et IRG restent au comptable.
- **Heures supplémentaires saisies à la main** par le titulaire (rien ne
  mesure les heures).
- **Retard de plus de 45 minutes** : un jour de ponctualité en moins, aucune
  retenue en argent (pas de double sanction).
- **Poids des KPIs par poste** (`kpi_poids_poste`, migration 019). Comptoir
  (pharmacien assistant, caissier) : poids de la règle 3, recouvrement compté
  en montant encaissé (`encaissements_mois`, 3) au lieu du taux — un
  pourcentage ne s'additionne pas entre employés. Préparateur : tâches 40,
  ponctualité 25, produits comptés à l'inventaire 35.
- **KPIs de volume ramenés aux jours de présence** : valeur ÷ jours de
  présence effective × jours comptés comme travaillés.

## Travaux induits par ces arbitrages

Dans l'ordre de dépendance :

1. ~~Créer `backend/tests/paie/`~~ — fait.
2. ~~`Decimal` de bout en bout~~ — fait le 2026-11-18 (enveloppe et répartition).
3. ~~KPIs `taches_completees` et `ponctualite`, nouveaux poids~~ — fait
   (migration 019, avec `comptages_inventaire` et les poids par poste).
4. ~~Plancher (règle 4)~~ — fait le 2026-11-18.
5. ~~Historiser les recalculs~~ — fait le 2026-11-18 (migration 020 :
   `primes_calculs` et `primes_calculs_lignes`, `GET /performance/primes/{a}/{m}/historique`).
6. ~~Assainir `chatbot.py` (règle 6)~~ — fait le 2026-12-10 (Choufly).
7. ~~Part fixe (règle 7)~~ — fait le 2026-11-18 (module `paie`, migration 021).
8. ~~Écran Paie~~ — fait le 2026-11-18 (`mobile/lib/features/paie/`).

## Étiquette Git

- Branches : `feat/<module>-<sujet>`, `fix/<module>-<sujet>`
- Commits conventionnels (`feat:`, `fix:`, `chore:`), rédigés en anglais.
- Un commit = un changement logique.
