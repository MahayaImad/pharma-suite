# PharmaSuite — application (Flutter)

Android en priorité, et web pour le poste de l'officine. Pensée d'abord pour
390 px de large.

## État

- Les cinq thèmes, le choix du thème dans les préférences (conservé sur
  l'appareil) et la navigation : menu latéral sur PC, barre du bas sur portable.
- **Connexion** avec un compte de l'API : écran en deux volets (photo à gauche,
  formulaire à droite ; bandeau au-dessus sur portable). La session (jeton et
  profil) est gardée sur l'appareil ; sans session, toute adresse renvoie vers
  `/connexion`. Déconnexion dans le menu et dans les préférences.
- **Stock**, présentation « à traiter d'abord » : trois tuiles (ruptures, sous
  le seuil, valeur à risque de péremption) qui filtrent la liste ; les groupes
  « À commander », « Péremption à risque » et « Surstock » avec leur action ;
  puis tout le stock (recherche, familles, tri), chaque ligne avec une jauge
  du stock par rapport au maximum et un repère au stock de sécurité. Fiche :
  conseil, jauge, projection du stock en FEFO, lots, réapprovisionnement,
  prix. « Commander » ajoute le produit à la commande du jour de son
  fournisseur (lien « Voir » vers le panier) ; retour, échange et mise en
  avant affichent encore « bientôt ».
- **Calendrier et réglages** (Préférences) : gardes à venir et passées (les
  gardes retrouvées dans les ventes se confirment d'un geste), Ramadan et
  Aïd par année (« à vérifier » jusqu'à validation), jours fériés, et les
  constantes du calcul des commandes, dont le budget mensuel. Lecture pour
  tous, modification par le titulaire.
- **Livraisons** (`/commandes/livraisons`, onglet de l'écran Commandes) :
  réceptions d'EASYPHARM rapprochées des commandes envoyées ; tuiles, liste
  par produit (non livrés, partiels, attendus, livrés), taux de service par
  grossiste, « Autre grossiste » pour recommander ailleurs.
  Seconde vue « Par commande » (`/commandes/livraisons/commandes`) : liste des
  commandes envoyées et détail de chacune, ce qui manque d'abord.
- **Commandes** (`/commandes`, `/commandes/:fournisseur`), design « épuré,
  deux volets » : ⇄ change une ligne de générique (même DCI) ; sur PC, la
  poignée ⋮⋮ glisse une ligne sur un autre grossiste ; sur portable, un appui
  sur la ligne ouvre changer de générique / de grossiste / retirer. Le budget du mois
  (dépensé, proposé ce soir, reste après), « Préparer toutes les commandes »,
  puis une carte par grossiste, pharmaceutiques puis parapharmaceutiques
  (montant, lignes, étape, ruptures) ; psychotropes et produits sans
  fournisseur actif signalés à part. Panier d'un grossiste : chaque ligne dit
  pourquoi cette quantité (« 3,1/j × 2 j + sécurité 2 − stock 0 »), avec une
  jauge et − / + en brouillon ; ajout d'un produit à la main ; barre fixe en
  bas avec le total et l'action de l'étape : Préparer, Valider (titulaire ou
  employé désigné), Envoyer par WhatsApp (bon prérempli, à copier sinon).
  Panier à côté des cartes sur PC.
- **Alertes** (`/alertes`) : une liste par urgence (aujourd'hui, cette semaine,
  à surveiller), filtres par famille, une action par alerte (commander, voir la
  livraison, confirmer une tension), chiffres clés « En bref ».
- **Inventaire** (`/inventaire`) : liste du jour (suspects puis produits à
  recompter selon leur classe), saisie de la quantité (− / + ou clavier), cause
  de l'écart, « Compter un autre produit », exactitude du mois et écarts à
  reporter dans EASYPHARM.
- **Paie** (`/paie`, `/paie/:id`, titulaire seulement : menu latéral sur PC,
  Préférences sur portable) : mois, masse salariale brute, employés avec leur
  état (prête, jours à confirmer, à compléter) ; bulletin : part fixe ligne par
  ligne, heures supplémentaires, prime (plancher, mérite), radar des critères
  face à la moyenne de l'équipe et tableau des critères ; recalcul des primes et
  validation du mois.
- Accueil affiche encore « Bientôt disponible ».

Adresse de l'API : `--dart-define=API_URL=…` si fourni ; sinon, en web,
`<origine de la page>/api/v1` (nginx relaie vers l'API) ; sinon
`http://192.168.100.33:8000/api/v1`.

Modèles en `freezed` : après modification de `lib/domain/`, relancer
`dart run build_runner build --delete-conflicting-outputs` (les fichiers
`*.freezed.dart` et `*.g.dart` sont committés, ne pas les éditer).

Les appels authentifiés passent par `dioProvider` (jeton ajouté, session
fermée sur 401). Pas encore là : base locale et hors-ligne (Drift), lecture du
code-barres par l'appareil photo.

**Photo de connexion** : `assets/images/connexion.webp` est une image Envato
filigranée, provisoire. Acheter la licence (ou la remplacer) avant la mise en
production. Polices embarquées : Roboto et Sora (licence OFL).

## Commandes

```bash
cd mobile
flutter pub get
flutter analyze
flutter test
flutter run -d chrome                                   # développement
flutter build web --release --no-web-resources-cdn      # version web
flutter build apk --release --flavor pharmasuite       # Android : PharmaSuite
flutter build apk --release --flavor choufly -t lib/main_choufly.dart   # Android : Choufly seul
```

### Deux applications Android

Le même code donne deux applications, installables côte à côte (flavors
Gradle, `android/app/build.gradle.kts`) :

| Flavor | Point d'entrée | Application | Nom |
|---|---|---|---|
| `pharmasuite` | `lib/main.dart` | `dz.pharmasuite.pharmasuite` | PharmaSuite |
| `choufly` | `lib/main_choufly.dart` | `dz.synapse.choufly` | Choufly, *by Synapse startup* |

**Choufly seul** : connexion (compte PharmaSuite), puis l'écran Choufly, avec un
menu « À propos » et « Se déconnecter ». Réservé au titulaire, comme dans
PharmaSuite. Icône et écran de démarrage : `android/app/src/choufly/res/`. Il
joint l'API à l'adresse publique `https://mahaya.ddns.me/pharma-suite/api/v1`
par défaut ; une autre se fixe à la compilation :
`--dart-define=API_URL=https://<serveur>/pharma-suite/api/v1`.

**Signature** : `android/key.properties` et `android/app/synapse-release.jks`
(jamais committés). Sans eux, la release est signée avec la clé de debug du
poste, et Android refusera la mise à jour d'une application installée avec
l'autre clé : les garder en lieu sûr et signer toujours avec eux.

### Sans installer Flutter : par Docker

Sur le serveur, Docker compile l'application et la sert :

```bash
cd docker
docker compose build web
docker compose up -d web
```

Puis ouvrir `http://<serveur>:8090` depuis un PC ou un téléphone du réseau
(port réglable par `WEB_PORT` dans `docker/.env`). Les appels `/api/` sont
relayés vers l'API : une seule adresse à connaître. Après un `git pull`,
relancer ces deux commandes.

`--no-web-resources-cdn` est obligatoire pour la version web : sans lui,
Flutter télécharge son moteur de rendu depuis Internet à chaque ouverture.
Avec lui et la police embarquée (`assets/fonts/`), l'application ne contacte
que le serveur de l'officine.

## Organisation

```
lib/
├── main.dart              # lit les préférences, puis lance l'application
├── app.dart               # MaterialApp, thème courant, routeur
├── core/
│   ├── theme/themes.dart  # les cinq thèmes, couleurs d'état
│   ├── router/            # go_router
│   └── widgets/           # coquille (navigation), pastille d'état, état vide
└── features/
    └── preferences/
        ├── application/   # providers Riverpod
        └── presentation/  # écrans
```

Une fonctionnalité = `features/<nom>/` avec `application/` et
`presentation/`. Un widget ne lit ni le réseau ni le stockage directement :
il passe par un provider.

## Thèmes

`ThemeId` : `bleu` (par défaut), `sombre`, `vert`, `turquoise`, `indigo`.
Seules quelques couleurs changent d'un thème à l'autre ; les couleurs d'état
(rupture, seuil, bon) sont les mêmes dans tous les thèmes clairs et
s'emploient toujours avec une icône et un libellé (`PastilleEtat`).

Ajouter un thème : une valeur dans `ThemeId`, une entrée dans `_palettes`.
Les tests vérifient le contraste du texte sur chaque thème.
