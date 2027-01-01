# Kenz – Transformez la découverte de la Tunisie en aventure

![CI](https://github.com/momo568/appmobile/actions/workflows/ci.yml/badge.svg)

Application mobile Flutter de chasse au trésor touristique en Tunisie.

Projet de TP du module **Développement mobile Flutter (ING2 / S7)**.

## Binôme

| Membre | Rôle |
| --- | --- |
| Mahmoud Chouikha | Base du projet et CI, Wikipédia et météo, jeu GPS (boussole, vibrations), défis boussole et visuels, indices et score, test d'intégration et APK |
| Oumaima Kammoun | Aventures (API et mode hors connexion), souvenirs et carte, profil, défis (quiz, QR, texte, voix, son, photo), trésor et certificat, accessibilité et responsive |

> Sujet proposé par le binôme, en dehors des quatre sujets, et accepté par l'enseignant. Il respecte le même socle technique commun et suit la même structure que les sujets A à D.

## Sommaire

1. [Cahier des charges](#cahier-des-charges)
2. [Captures d'écran](#captures-décran)
3. [Architecture des dossiers](#architecture-des-dossiers)
4. [Lancer l'application et les tests](#lancer-lapplication-et-les-tests)
5. [APK de release](#apk-de-release)
6. [Annexes](#annexes)

---

# Cahier des charges

## Contexte

Les touristes et les étudiants visitent la médina de Tunis, Carthage ou Sidi Bou Saïd sans guide, en lisant quelques panneaux. La visite reste passive et on oublie vite ce qu'on a vu. Le club culturel de l'université veut une application qui transforme la découverte du patrimoine tunisien en jeu.

## Objectif

Lancer une aventure en deux touches, se laisser guider de lieu en lieu par le téléphone (GPS, boussole, vibrations), résoudre les énigmes de chaque étape et garder une carte personnelle de ses souvenirs.

## Utilisateur

Un touriste ou un étudiant qui visite un lieu, sans compte serveur : progression, scores, badges et souvenirs sont enregistrés sur le téléphone.

## Source de données

- **API Wikipédia**, gratuite et sans clé : présentation d'un lieu (résumé, photo, coordonnées) avec `https://fr.wikipedia.org/api/rest_v1/page/summary/<titre>`, par exemple `.../page/summary/Dar_Lasram`. Les requêtes envoient un en-tête User-Agent qui identifie l'application.
- **JSON des aventures**, hébergé par le binôme sur GitHub Pages : `https://momo568.github.io/kenz-data/adventures.json` (aventures, étapes avec latitude, longitude et type de validation, énigmes et leurs traductions, sons des quiz).
- **Cartes OpenStreetMap**, sans clé, affichées avec `flutter_map`.

Les textes Wikipédia sont sous licence CC BY-SA : l'application cite la source sous chaque présentation.

## Écrans

L'application a trois onglets : Aventures, Carte et Profil.

1. **Aventures :** liste des aventures avec image, ville, durée et difficulté.
2. **Détail d'une aventure :** description, étapes, carte du parcours, bouton Commencer.
3. **Jeu :** énigme en cours, distance, boussole, indices, validation (GPS, QR, quiz, photo ou son).
4. **Trésor et certificat :** coffre qui s'ouvre, score, temps, partage, certificat en PDF au nom du joueur.
5. **Carte :** souvenirs et étapes réussies sur la carte de Tunisie.
6. **Ajouter un souvenir :** photo, note, audio, position.
7. **Profil :** badges, meilleurs scores, historique.
8. **Réglages :** langue, thème clair ou sombre, sons, vibrations.

## Besoins fonctionnels

1. Afficher la liste des aventures (chargée depuis l'API) avec filtres par ville et difficulté.
2. Consulter le détail d'une aventure : description, étapes, carte du parcours et présentation de chaque lieu (photo et résumé Wikipédia).
3. Jouer une aventure : débloquer chaque étape par GPS, QR code, quiz, photo ou défi sonore.
4. Guider le joueur avec une boussole, la distance restante et des vibrations.
5. Obtenir un indice en secouant le téléphone.
6. Terminer l'aventure : trésor, score, temps, certificat partageable.
7. Créer une carte personnelle de souvenirs avec photo, note et audio.
8. Gagner des badges et consulter ses meilleurs scores.
9. Conserver progression, souvenirs et scores après fermeture de l'application, même hors connexion.

## Règles de gestion

- Une étape GPS se débloque seulement à moins de 30 m du lieu ; une position imprécise (plus de 30 m d'erreur) est ignorée.
- Les étapes se font dans l'ordre : l'étape suivante reste verrouillée tant que la précédente n'est pas validée.
- Score : 100 points par étape, moins 20 points par indice utilisé, 3 indices au maximum par étape.
- Après une mauvaise réponse, le joueur attend 30 secondes avant de réessayer.
- Un défi sonore n'est validé que si l'enregistrement dure au moins 10 secondes.
- Si un lieu est fermé ou inaccessible, une question remplace la validation GPS ou QR.
- Une aventure commencée est sauvegardée et reprise après fermeture de l'application.
- Quitter une aventure en cours demande une confirmation, y compris avec le bouton retour du téléphone.
- Le certificat n'est délivré que si toutes les étapes sont validées.
- Un souvenir doit avoir au moins une photo, une note ou un audio.
- La présentation Wikipédia d'un lieu est gardée en cache 7 jours, pour rester lisible hors connexion.

## Application des chapitres au sujet

| Chapitre | Attendu dans Kenz |
| --- | --- |
| 0 · Introduction | Projet créé avec `flutter create`, `flutter analyze` sans erreur ni avertissement ; StatelessWidget et StatefulWidget utilisés à bon escient |
| 1 · Interfaces avancées | Material 3 avec `ColorScheme.fromSeed`, thème clair et sombre ; Hero sur l'image de l'aventure vers le détail ; animation implicite de la barre de progression des étapes ; animation explicite du coffre qui s'ouvre et de la boussole (`AnimationController`) ; NavigationBar sur téléphone, NavigationRail sur tablette avec carte et énigme côte à côte ; Semantics : « Prochaine étape à 120 mètres, au nord », cibles tactiles d'au moins 48 dp |
| 2 · Architecture et Dart | Clean Architecture (domain, data, presentation) et MVVM ; entités `Adventure`, `Step`, `Progress`, `Memory` ; contrats `AdventureRepository`, `PlaceRepository` et `MemoryRepository` ; deux sources REST (JSON des aventures et API Wikipédia) avec `dio` et `fromJson`, plus un cache local ; sealed class `StepState` (Locked, Nearby, Unlocked, Solved) ; enum amélioré `StepType` (gps, qr, quiz, photo, sound) ; records Dart pour les coordonnées ; GPS et capteurs derrière des interfaces (`LocationService`, `CompassService`) |
| 3 · État et navigation | `AdventuresCubit`, `GameCubit`, `MemoriesCubit`, `SettingsCubit` ; GoRouter avec `/adventures`, `/adventure/:id`, `/play/:id`, `/map`, `/memory/:id`, `/profile`, `/settings` ; onglets Aventures, Carte, Profil avec `StatefulShellRoute` |
| 4 · Tests, CI/CD | Tests unitaires : calcul de distance, score, déblocage d'une étape, attente de 30 secondes ; tests de widget : carte d'aventure, carte d'énigme ; test d'intégration : aventure complète avec un faux GPS ; GitHub Actions (analyze + test) au vert ; APK de release |

## Bonus

Publication sur Google Play en test interne · aventures en arabe et en anglais · notification quand une étape est à moins de 50 m · mode nuit avec lampe torche.

Réalisés : l'application et les énigmes en français, arabe, tunisien et anglais ([annexe 7](#annexe-7--langues-et-certificat-pdf)), la notification à 50 m et la lampe torche. La publication sur Google Play reste à faire.

## Maquette

Trois croquis (dossier `docs/maquettes/`) :

1. **Liste des aventures :** cartes avec image, nom, ville, durée et difficulté ; barre de navigation Aventures, Carte, Profil.
2. **Écran de jeu :** énigme en haut, boussole et distance au centre, boutons Indice et Valider en bas, barre de progression des étapes.
3. **Carte des souvenirs :** carte de la Tunisie avec des épingles ; un appui ouvre la photo, la note et l'audio du souvenir.

| Liste des aventures | Écran de jeu | Carte des souvenirs |
| --- | --- | --- |
| ![Liste](docs/maquettes/liste-aventures.png) | ![Jeu](docs/maquettes/ecran-jeu.png) | ![Carte](docs/maquettes/carte-souvenirs.png) |

---

# Captures d'écran

Captures prises sur un vrai téléphone Android, en mode démo et en thème sombre.

| Aventures | Jeu | Trésor | Carte |
| --- | --- | --- | --- |
| ![Aventures](docs/screenshots/aventures.png) | ![Jeu](docs/screenshots/jeu.png) | ![Trésor](docs/screenshots/tresor.png) | ![Carte](docs/screenshots/carte.png) |

---

# Architecture des dossiers

Clean Architecture en trois couches par fonctionnalité, avec MVVM (les Cubits jouent le rôle de ViewModel).

```
kenz/
├── lib/
│   ├── main.dart
│   ├── app/
│   │   ├── router.dart            # GoRouter + StatefulShellRoute
│   │   └── theme.dart             # Material 3, thèmes clair et sombre
│   ├── core/
│   │   ├── l10n/                  # textes en français, arabe, tunisien et anglais
│   │   ├── services/              # LocationService, CompassService, AudioService…
│   │   ├── network/               # client dio
│   │   └── utils/                 # calcul de distance, score
│   └── features/
│       ├── adventures/
│       │   ├── domain/            # entités, contrats de repository
│       │   ├── data/              # sources distantes (JSON, Wikipédia), modèles fromJson, cache
│       │   └── presentation/      # cubits, écrans, widgets
│       ├── game/                  # déroulement d'une aventure, étapes, trésor
│       ├── memories/              # carte des souvenirs
│       └── settings/              # thème, sons, vibrations
├── test/                          # tests unitaires et tests de widget
├── integration_test/              # test d'intégration (faux GPS)
├── docs/
│   ├── maquettes/
│   └── screenshots/
└── .github/workflows/ci.yml       # flutter analyze + flutter test
```

---

# Lancer l'application et les tests

Prérequis : Flutter (version stable) et un téléphone Android ou un émulateur.

```bash
# Installer les dépendances
flutter pub get

# Lancer l'application
flutter run

# Vérifier le code
flutter analyze

# Tests unitaires et tests de widget
flutter test

# Test d'intégration (téléphone ou émulateur connecté)
flutter test integration_test

# Générer l'APK de release
flutter build apk --release
```

Le GPS, la boussole et le scan QR fonctionnent mal sur émulateur : ils sont testés sur un vrai téléphone. Sur l'émulateur Android, un trajet GPS peut être simulé dans *Extended controls > Location*.

---

# APK de release

L'APK est joint à la [dernière release GitHub](https://github.com/momo568/appmobile/releases/latest).

Il est publié automatiquement : quand on pousse un tag de version (par exemple `v1.0.0`), GitHub Actions lance les tests, construit l'APK, puis crée la release.

---

# Annexes

## Annexe 1 · Les aventures

### Le secret de Sufetula (Sbeitla)

L'aventure compte 14 étapes sur le site archéologique de Sbeitla. Huit étapes donnent une lettre : ensemble, elles forment le code du trésor.

| Étape | Lieu | Défi | Lettre |
| --- | --- | --- | --- |
| 1 | Musée de Sbeitla | QR code |  |
| 2 | Arc de Dioclétien | Boussole | S |
| 3 | Les huileries | Photo |  |
| 4 | Les grands thermes | Puzzle | U |
| 5 | La rue pavée | Anagramme |  |
| 6 | Arc d'Antonin le Pieux | Quiz | F |
| 7 | Le forum | Voix | E |
| 8 | Les trois temples du Capitole | Toucher l'image | T |
| 9 | Basilique de Bellator | Remettre dans l'ordre | U |
| 10 | Église de Vitalis | Photo |  |
| 11 | Les fortins byzantins | Réponse écrite | L |
| 12 | Le théâtre | Son |  |
| 13 | Le pont-aqueduc | Vrai ou faux | A |
| 14 | Le trésor de Sufetula | Code secret |  |

Si un lieu est fermé, une question remplace l'arrivée GPS (et le scan du QR code). Les QR codes ne seront installés sur place qu'avec l'autorisation des responsables du site.

### Le secret de Taparura (médina de Sfax)

Neuf étapes faciles dans la médina de Sfax, sur environ 2,3 km. Les huit premières donnent une lettre du code : Taparura, la ville antique qui existait avant la médina.

| Étape | Lieu | Défi | Lettre |
| --- | --- | --- | --- |
| 1 | Bab Diwan | Boussole | T |
| 2 | Borj Ennar | Quiz | A |
| 3 | La Kasbah | Réponse écrite | P |
| 4 | La Grande Mosquée | Vrai ou faux | A |
| 5 | Dar Jellouli | Puzzle | R |
| 6 | Fondouk El Haddadine | Voix | U |
| 7 | Bab Jebli | Remettre dans l'ordre | R |
| 8 | Les remparts | Anagramme | A |
| 9 | Le trésor de Taparura | Code secret |  |

Cette aventure a été ajoutée dans le fichier JSON, avec ses photos, sans nouvel écran : elle utilise les mêmes défis que Sbeitla. Les positions GPS viennent de Wikidata et restent à vérifier sur place. Les faits historiques viennent de Wikipédia et de la [liste indicative de l'UNESCO](https://whc.unesco.org/fr/listesindicatives/5689).

## Annexe 2 · Évolutions possibles

D'autres aventures (médina de Tunis, Carthage, Djerba) pourront être ajoutées de la même façon si elles utilisent les mêmes types de défis.

## Annexe 3 · Carte des souvenirs et défis sonores

### Carte des souvenirs

Chaque utilisateur construit sa carte personnelle de la Tunisie. À chaque endroit visité, il peut enregistrer un souvenir lié à sa position GPS :

- une ou plusieurs photos ;
- un titre et une note ;
- un enregistrement audio ;
- la date, ajoutée automatiquement.

Les souvenirs apparaissent comme des épingles sur la carte. Un appui ouvre le détail. Les étapes réussies des aventures s'ajoutent aussi à la carte, avec un drapeau.

La carte s'ouvre sur la ville de la dernière aventure jouée. Dès que deux aventures sont commencées, des pastilles (Toutes, Sbeitla, Sfax) permettent de changer de ville.

### Défis sonores

| Défi | Ce que fait le joueur | Validation |
| --- | --- | --- |
| Enregistrer un lieu | Enregistrer le bruit d'un marché traditionnel ou d'un souk | Au moins 10 secondes et un niveau sonore suffisant (micro) |
| Reconnaître un son | Écouter un son (darbouka, mezoued, chant d'oiseau) et choisir la bonne réponse parmi 4 | Bonne réponse au quiz |
| Trouver le son | Écouter un son d'indice et retrouver l'endroit où on l'entend | Arrivée au bon lieu (GPS) |

La reconnaissance automatique d'un chant d'oiseau par intelligence artificielle n'est pas prévue : elle demanderait un modèle spécialisé, trop long à intégrer pour ce projet. Le chant d'oiseau devient donc un quiz d'écoute.

## Annexe 4 · Fonctions du téléphone utilisées

| Fonction | Utilisation dans Kenz | Package Flutter |
| --- | --- | --- |
| GPS | Débloquer une étape à moins de 30 m, placer les souvenirs | `geolocator` |
| Carte | Afficher les aventures, les étapes et les souvenirs | `flutter_map` (OpenStreetMap) |
| Boussole | Flèche vers la prochaine étape | `flutter_compass` |
| Vibration | Vibre de plus en plus fort en approchant d'une étape | `HapticFeedback`, `vibration` |
| Accéléromètre | Secouer le téléphone pour obtenir un indice | `sensors_plus` |
| Caméra | Photo de preuve, photos des souvenirs | `image_picker` |
| Scan QR | Valider une étape sur place | `mobile_scanner` |
| Micro | Défis sonores, souvenirs audio, niveau sonore | `record`, `noise_meter` |
| Haut-parleur | Écouter les sons des quiz et les indices vocaux | `audioplayers` |
| Notifications locales | « Étape à 50 m » | `flutter_local_notifications` |
| Lampe torche | Aventures de nuit | `torch_light` |
| Partage | Partager le certificat et les souvenirs | `share_plus` |
| Fichier PDF | Certificat A4 à imprimer | `pdf` |
| Stockage local | Progression, souvenirs, scores, hors connexion | `hive` |

## Annexe 5 · Technologies

| Technologie | Utilisation |
| --- | --- |
| Flutter (Dart) | Application mobile |
| API REST : JSON des aventures (GitHub Pages) et API Wikipédia | Aventures, étapes, énigmes, sons et présentation des lieux, lus avec `dio` |
| Hive | Stockage local : progression, souvenirs, scores |
| OpenStreetMap (`flutter_map`) | Cartes, sans clé d'API |
| `flutter_bloc` et `go_router` | Gestion d'état et navigation |
| GitHub et GitHub Actions | Dépôt, commits des deux membres, CI (analyze + test) |

Pas de serveur pour cette version : les aventures sont en lecture seule et tout le reste est stocké sur le téléphone. Un backend (par exemple Django REST et PostgreSQL) pourra s'ajouter après la soutenance pour le classement en ligne et la création d'aventures par des guides.

## Annexe 6 · Démonstration en soutenance

1. Ouvrir la liste des aventures et le détail (animation Hero).
2. Activer le mode démo dans les réglages : le bouton « Avancer de 40 m » simule la marche.
3. Arriver au musée et scanner le QR code `KENZ-SBEITLA-01`.
4. Reprendre une partie déjà avancée, entrer le code et ouvrir le trésor.
5. Écrire son nom sur le certificat et l'enregistrer en PDF, puis ajouter un souvenir et l'afficher sur la carte.
6. Passer l'application en arabe dans les réglages : les énigmes changent aussi, et l'écran se lit de droite à gauche.

## Annexe 7 · Langues et certificat PDF

### Langues

| Langue | Code | Sens de lecture |
| --- | --- | --- |
| Français | `fr` | gauche → droite |
| Arabe | `ar` | droite → gauche |
| Tunisien (en lettres arabes) | `tn` | droite → gauche |
| Anglais | `en` | gauche → droite |

- **Interface :** `context.tr('Réglages')` cherche le texte français dans `lib/core/l10n/strings_*.dart`. Un texte sans traduction reste en français.
- **Énigmes :** chaque aventure du JSON a un champ `translations`, qui contient seulement des textes. Les positions GPS, les lettres et les types de défis sont écrits une seule fois.
- **Réponses :** les réponses de la langue choisie s'ajoutent aux réponses françaises.
- **Wikipédia :** la présentation de la ville et les sites à proximité viennent de Wikipédia dans la langue choisie (en arabe pour le tunisien). Si elle ne connaît aucun site autour du joueur, l'application essaie les autres langues.

### Certificat PDF

Une aventure terminée donne un diplôme A4 en paysage : nom du joueur, aventure, code du trésor, score, temps, date et numéro. Flutter dessine le certificat, l'image est placée dans un PDF (`pdf`), puis le menu du téléphone permet de l'enregistrer, de l'imprimer ou de l'envoyer. C'est un certificat de jeu, sans valeur officielle.
