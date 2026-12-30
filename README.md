# Anthos — Application

Anthos est un lecteur de musique locale. Son cœur : la **lecture aléatoire pondérée**. Chaque titre a une fréquence, que l'utilisateur monte avec **+** et baisse avec **−**, autant de fois qu'il le veut. Un titre à +6 revient environ 4 fois plus souvent qu'un titre à 0.

L'application lit les fichiers du téléphone (Android) ou de l'ordinateur (Linux, Windows). Avec un compte [FlorAccess](https://github.com/FloRobart/FlorAccess_server), facultatif sur les appareils, elle synchronise les musiques, les playlists et les fréquences entre tous les appareils. Elle se lit aussi sur le web, directement depuis le serveur (`anthos-api`).

# Table des matières

- [Fonctionnalités](#fonctionnalités)
- [La lecture aléatoire pondérée](#la-lecture-aléatoire-pondérée)
- [Synchronisation](#synchronisation)
- [Android](#android)
- [Architecture](#architecture)
- [Configuration des environnements](#configuration-des-environnements)
- [Développement](#développement)
- [Tests et qualité](#tests-et-qualité)
- [Production](#production)
- [Auteur](#auteur)
- [Report de bug et suggestions](#report-de-bug-et-suggestions)
- [License](#license)

# Fonctionnalités

- **Lecture aléatoire pondérée**, avec la fréquence de chaque titre réglable par **+** et **−** : dans le lecteur, dans la notification, sur le widget Android et dans Android Auto.
- **Bibliothèque** : tous les titres, les albums, les artistes, avec recherche (sans tenir compte des accents) et tri (titre, artiste, album, ajout récent, plus écoutés, fréquence).
- **Playlists** et **Favoris** : les favoris sont une playlist déjà créée, remplie d'un appui sur le cœur d'un titre. Les playlists se réordonnent par glisser-déposer.
- **Sélection multiple** : un appui long sur un titre commence la sélection, un appui sur d'autres les y ajoute. La barre du bas agit sur toute la sélection : fréquence, favoris, playlist, file d'attente, masquage.
- **File d'attente** : « Lire ensuite » et « Ajouter à la file d'attente », avant les titres de la source en cours.
- **Titre précédent** : dans le lecteur, le mini-lecteur, la notification et le widget. Il remonte les 200 derniers titres écoutés, même en aléatoire et d'un lancement à l'autre ; le bouton est grisé quand il n'y a plus rien avant.
- **Lecture en arrière-plan** : notification et écran de verrouillage sur Android, contrôles média du système sur le web.
- **Fondu enchaîné** réglable de 0 à 12 secondes, **égaliseur** (Android), **minuterie de sommeil** (durée ou fin du titre), **répétition** (source ou titre).
- **Compteur d'écoutes** : un titre compte comme écouté après 30 secondes.
- **Titres masqués** : retirés de la bibliothèque et de l'aléatoire, sur tous les appareils, et réaffichables depuis les réglages.
- **Widget Android redimensionnable** : lecture/pause, précédent et suivant sans ouvrir l'application, fréquence du titre en cours entre ses boutons − et +, et selon sa taille le titre, l'artiste et la pochette. Sur une seule ligne de l'écran d'accueil (4x1, 5x1), « précédent » et « suivant » occupent les deux bords du widget, et lecture/pause est sur la pochette.
- **Android Auto** : parcourir les playlists, albums et artistes, et lancer l'aléatoire.

# La lecture aléatoire pondérée

- La fréquence d'un titre va de **−10 à +20**. Chaque **+** multiplie ses chances par 1,25, chaque **−** les divise par 1,25.
- **Aucun titre ne tombe à 0 %** : même à −10, un titre garde une chance d'être tiré.
- **Aucun titre ne dépasse 30 % des chances** : ce qu'un titre ne peut pas prendre est partagé entre les autres, selon leurs fréquences. Avec moins de 4 titres, la limite monte à une part égale (50 % pour 2 titres), pour qu'un tirage soit toujours possible.
- **Les derniers titres écoutés ne reviennent pas tout de suite** : jusqu'à 3, selon la taille de la source.
- Le titre suivant est tiré **à l'avance** et chargé pendant la lecture du titre en cours : le passage d'un titre à l'autre est immédiat.

Le panneau de fréquence affiche le niveau (« +3 »), le multiplicateur (« ×1,95 ») et la probabilité réelle du titre dans la lecture en cours (« 4,2 % »).

# Synchronisation

Sans compte, l'application fonctionne entièrement avec les fichiers de l'appareil. Avec un compte :

- les **fréquences, playlists, favoris, titres masqués et écoutes** sont synchronisés : pour chaque changement, le plus récent gagne, quel que soit l'appareil où il a été fait ;
- les **fichiers** sont envoyés sur le serveur, puis téléchargés sur les autres appareils. Un même fichier est reconnu partout par son empreinte (SHA-256 de sa taille, de ses 64 premiers et 64 derniers Kio) ;
- un titre pas encore téléchargé se lit **en streaming** depuis le serveur ;
- sur Android, les transferts attendent une connexion **Wi-Fi** par défaut (réglable) ;
- les réglages montrent l'**avancement des transferts** : le titre en cours, puis pour les envois et pour les téléchargements, combien de musiques sont faites et combien il en reste. Ils disent aussi pourquoi elles attendent (Wi-Fi, serveur injoignable ou plein) et combien n'ont pas pu être transférées. « Voir les musiques en échec » ouvre la liste de ces titres, avec la raison de chaque échec : fichier absent du serveur, reçu abîmé, trop volumineux… ;
- la synchronisation se fait au démarrage, 5 secondes après chaque changement, toutes les 10 minutes, et au retour dans l'application après plus de 5 minutes d'absence.

Depuis les réglages, l'utilisateur peut **supprimer toutes ses musiques du serveur**. Son compte FlorAccess, commun aux applications Florobart, n'est jamais supprimé par Anthos.

# Android

- **Autorisation** : l'accès aux fichiers audio (`READ_MEDIA_AUDIO` depuis Android 13, `READ_EXTERNAL_STORAGE` avant).
- **Notification** : précédent, lecture/pause, suivant, et les boutons de fréquence − et +, que le système affiche quand le lecteur a la place. Après un appui sur − ou +, le bouton s'allume et la nouvelle fréquence remplace le titre pendant 2,5 secondes.
- **Widget** : redimensionnable ; le bouton lecture lance la lecture sans ouvrir l'application, la zone du titre et de la pochette ouvre l'application (le titre et l'artiste seulement en 4x1 et 5x1, où la pochette porte le bouton lecture). Un bouton appuyé reste allumé jusqu'à ce que l'application ait répondu, même quand elle doit d'abord démarrer.
- **Android Auto** : une application installée hors du Play Store n'apparaît dans Android Auto qu'après avoir activé « Sources inconnues » dans les paramètres développeur d'Android Auto.

Sur **Linux**, la lecture utilise libmpv : le paquet `libmpv-dev` (ou `libmpv2`) doit être installé pour compiler et lancer l'application. Les dossiers de musique se choisissent dans les réglages (par défaut, le dossier « Musique » de l'utilisateur).

# Architecture

L'application suit l'architecture MVVM recommandée par Flutter :

- `lib/config` : configuration, constantes, clés de stockage ;
- `lib/domain` : modèles (titres, playlists, file de lecture, réglages), tirage pondéré (`domain/shuffle`), file de lecture (`domain/playback`) et cas d'usage ;
- `lib/data` : stockage de la bibliothèque (sembast, en mémoire puis écrit en arrière-plan), analyse des fichiers, synchronisation, transferts, clients de l'API, lecture (`data/services/audio`) ;
- `lib/ui` : écrans et view models, par fonctionnalité ;
- `lib/routing` : routes et redirections (go_router) ;
- `packages/anthos_android` : plugin Android de l'application (MediaStore, pochettes, widget, réseau mesuré).

Pour ouvrir l'application sans attente, seuls les réglages et la session sont lus avant le premier écran. La bibliothèque est chargée juste après, puis tenue en mémoire : chaque écran la lit sans attendre. La lecture des fichiers (empreintes, tags, pochettes) se fait dans des isolates, hors du fil de l'interface.

# Configuration des environnements

L'application charge la configuration dans cet ordre de priorité :

1. Fichier `.env` optionnel servi au runtime, chargé par `flutter_dotenv` (web)
2. Valeurs de compilation via `--dart-define`
3. Valeurs de fallback dans le code : les adresses de **production**

Variables supportées :

- `APP_NAME`
- `AUTH_URL` : l'API de FlorAccess
- `DATA_URL` : `anthos-api`
- `LOCALIZATION`

⚠️ Le `.env` est servi par nginx à tous les visiteurs : il ne doit jamais contenir de secret.

### Android et ordinateurs : valeurs à la compilation

Pour la production, aucune option n'est nécessaire. La CI et F-Droid construisent l'application ainsi :

```bash
flutter build apk --release
```

Pour viser d'autres adresses, par exemple celles du `.env` de développement :

```bash
flutter build apk --dart-define-from-file=.env
```

⚠️ En développement, ne pas oublier `--dart-define-from-file=.env` : sans cette option, l'application appelle les serveurs de production.

### Web : override au runtime via `.env`

Le fichier `.env` est lu au démarrage (requête sur `/assets/.env`) et permet de changer les URL sans recompiler le code Dart.

En production, le navigateur ne peut appeler, lire et afficher que les adresses listées dans `nginx.conf` (`connect-src`, `media-src` et `img-src` : `https://api.anthos.florobart.fr` et `https://api.floraccess.florobart.fr`). Une nouvelle adresse doit donc aussi y être ajoutée, puis publiée avec une nouvelle image. En local, `http://localhost` est toujours autorisé.

# Développement

1. Démarrer la base et l'API (voir les README de `anthos-database` et de `anthos-api`), ainsi que FlorAccess sur le port `26001`.
2. Créer le fichier d'environnement :

    ```bash
    cp .env.example .env
    ```

3. Générer le code (modèles freezed) :

    ```bash
    dart run build_runner build
    ```

4. Lancer l'application web sur le port attendu par le CORS de l'API :

    ```bash
    flutter run -d chrome --web-port 26009 --dart-define-from-file=.env
    ```

    Ou sur un téléphone Android branché :

    ```bash
    flutter run --dart-define-from-file=.env
    ```

    La compilation Android a besoin, dans le SDK Android, de la plateforme 37 (l'application compile contre Android 37, comme l'exige `permission_handler_android`) et des Build Tools 36.0.0 (ceux d'AGP 9.1 par défaut). Gradle les télécharge à la première compilation s'ils manquent.

Les icônes de l'application sont générées depuis `branding/icon_anthos.jpeg` par `scripts/generate_icons.py`.

# Tests et qualité

```bash
dart format --set-exit-if-changed lib test
```

```bash
flutter analyze
```

```bash
flutter test
```

La CI ([Github-ci](https://github.com/FloRobart/github-ci), type « Flutter ») lance ces trois contrôles sur chaque pull request, puis construit l'APK et l'image Docker. Elle installe Flutter **3.47.9**, la version fixée dans `pubspec.yaml` : le `pubspec.lock` doit être généré avec cette version.

# Production

L'application est déployée avec l'API, la base et Traefik. Le [docker-compose.yml](docker-compose.yml) de ce dépôt est celui de production : nginx durci (`dhi.io`, sans shell, utilisateur non-root, système de fichiers en lecture seule), aucun port publié, et le `.env` de la machine monté en lecture seule sur `/assets/.env`.

L'image n'utilise aucun CDN (`--no-web-resources-cdn`) et embarque la police Inter : la Content-Security-Policy de `nginx.conf` n'autorise que les scripts et les polices de l'application elle-même. Seule exception : `fonts.gstatic.com`, d'où Flutter télécharge les polices des emojis et des symboles absents d'Inter.

# Auteur

Anthos est un projet open-source développé uniquement par [Floris Robart](https://florobart.github.io/)

# Report de bug et suggestions

Si vous découvrez une erreur, quelle qu'elle soit, cela peut être une faute de frappe ou d'orthographe, une erreur de conception, un bug qui empêche le bon fonctionnement de l'application, ou tout autre problème, merci de me la signaler par mail à l'adresse [florobart.github@gmail.com](mailto:florobart.github@gmail.com). Toutes les erreurs, quelle que soit leur nature ou leur importance, seront traitées le plus rapidement possible.

Si vous avez une **suggestion**, une **idée**, une **amélioration**, ou une **demande de fonctionnalité**, merci de me la communiquer par mail à l'adresse [florobart.github@gmail.com](mailto:florobart.github@gmail.com). Toutes les suggestions, quelle que soit leur nature ou leur importance, seront étudiées et prises en compte dans la mesure du possible.

Pour une faille de sécurité, voir [SECURITY.md](SECURITY.md).

# License

Anthos est un projet open-source sous licence [GNU General Public License v3.0](https://opensource.org/licenses/GPL-3.0). Le texte complet de la licence est dans [COPYING.md](COPYING.md).

La police Inter est distribuée sous licence [SIL Open Font License 1.1](assets/fonts/OFL.txt).
