# SANTÉ+ FASO — Notice de déploiement

Les commandes sont données pour Windows (PowerShell). Sauf indication contraire, elles partent de la racine du dépôt.

## 1. Prérequis

| Outil | Version | Remarque |
|---|---|---|
| Flutter / Dart | 3.50.4 / 3.14.4 | Dart ≥ 3.14.2 obligatoire. Vérifier avec `flutter --version`. |
| Android Studio | Récent | Plugins Flutter et Dart installés |
| Android SDK | API 36 et 37 | `minSdk 24`, `targetSdk 36`, `compileSdk 37` |
| JDK | 17 ou plus | Fourni avec Android Studio |
| Python | 3.11 ou plus | Pour le backend ; `uv` recommandé |
| Xcode (macOS) | Récent | Uniquement pour iOS |

Contrôle général : `flutter doctor` ne doit signaler aucun problème pour Android.

## 2. Configuration

### 2.1 Backend : `backend/.env`

```powershell
Copy-Item .env.example backend\.env
```

| Variable | Rôle | Valeur conseillée |
|---|---|---|
| `APP_ENV` | Environnement | `development` ou `production` |
| `DATABASE_URL` | Base SQLite | `sqlite+aiosqlite:///./sante_faso.db` |
| `JWT_SECRET_KEY` | Signature des jetons | **À générer**, 32 caractères au minimum |
| `AI_PROVIDER` | Fournisseur d'IA | `fake` (démo, aucune clé) ou `gemini` |
| `AI_API_KEY` | Clé Gemini | Seulement si `AI_PROVIDER=gemini` |
| `AI_MODEL` | Modèle Gemini | `gemini-3-flash-preview` |
| `MAX_UPLOAD_IMAGE_BYTES` | Taille maximale d'une photo | `5242880` (5 Mo) |

Générer la clé JWT :

```powershell
python -c "import secrets; print(secrets.token_urlsafe(48))"
```

`backend/.env` est exclu de Git et ne doit jamais être publié.

### 2.2 Application : adresse de l'API

L'adresse est fixée à la compilation avec `--dart-define=API_URL=...`. Aucune clé n'est stockée dans l'application.

| Cas | Valeur |
|---|---|
| Émulateur Android (debug) | Rien à indiquer : `http://10.0.2.2:8000` par défaut |
| Téléphone sur le même Wi-Fi (debug) | `http://<IP du PC>:8000` |
| Version release | `https://...` obligatoire, HTTP est refusé |

La carte utilise des API publiques sans clé.

## 3. Déploiement du backend

### 3.1 En local

```powershell
cd backend
uv venv .venv
uv pip install --python .venv\Scripts\python.exe -e ".[dev]"
.venv\Scripts\alembic.exe upgrade head
.venv\Scripts\uvicorn.exe app.main:app --port 8000
```

Pour un téléphone réel, ajouter `--host 0.0.0.0` et autoriser le port 8000 dans le pare-feu, sur un réseau de confiance uniquement.

Contrôles :

- `http://127.0.0.1:8000/api/v1/health` renvoie `"status": "ok"` ;
- `http://127.0.0.1:8000/docs` affiche la documentation de l'API.

### 3.2 Sur un serveur

1. Copier `backend/` sur le serveur et créer `.env` avec `APP_ENV=production` et une clé JWT neuve.
2. Installer les dépendances, puis lancer `alembic upgrade head`.
3. Lancer uvicorn avec **un seul processus** (la limitation de débit est gardée en mémoire), en écoute sur `127.0.0.1`.
4. Placer devant un serveur web (Caddy, Nginx) qui fournit le **HTTPS**.
5. Sauvegarder régulièrement `sante_faso.db`.

Cette partie n'a pas été exécutée pendant le projet : la démonstration utilise le backend local.

## 4. Génération des livrables

Toutes les commandes de cette partie se lancent depuis `app/`, après `flutter pub get`.

### 4.1 Signature (keystore)

Créer la clé une seule fois, hors du dépôt :

```powershell
keytool -genkeypair -v -keystore C:\cles\sante-faso.jks -keyalg RSA -keysize 2048 -validity 10000 -alias sante-faso
```

Si `keytool` est introuvable, il se trouve dans `C:\Program Files\Android\Android Studio\jbr\bin`.

Créer ensuite `app/android/key.properties` (exclu de Git) :

```properties
storeFile=C:/cles/sante-faso.jks
storePassword=<mot de passe du keystore>
keyAlias=sante-faso
keyPassword=<mot de passe de la clé>
```

Gradle utilise ce fichier s'il existe. Sinon, l'APK release est signé avec la clé debug : suffisant pour une démonstration, refusé par Google Play.

**Conserver le keystore et ses mots de passe :** sans eux, l'application publiée ne pourra plus être mise à jour.

### 4.2 Commandes

| Livrable | Commande | Fichier produit (dans `app/`) |
|---|---|---|
| APK de test | `flutter build apk --debug` | `build/app/outputs/flutter-apk/app-debug.apk` |
| APK release | `flutter build apk --release --dart-define=API_URL=https://...` | `build/app/outputs/flutter-apk/app-release.apk` |
| APK allégés par processeur | ajouter `--split-per-abi` à la commande précédente | `app-arm64-v8a-release.apk`, etc. |
| App Bundle (Google Play) | `flutter build appbundle --release --dart-define=API_URL=https://...` | `build/app/outputs/bundle/release/app-release.aab` |
| iOS (macOS uniquement) | `flutter build ios --release --dart-define=API_URL=https://...` | À signer et exporter dans Xcode |

Avant chaque nouvelle version, augmenter `version: 1.0.0+1` dans `pubspec.yaml` (nom de version + numéro de build).

## 5. Installation

- **Émulateur :** le démarrer depuis Device Manager, puis `flutter run`.
- **Téléphone en USB :** activer les options développeur et le débogage USB, vérifier avec `flutter devices`, puis `flutter run`.
- **À partir d'un APK :** le copier sur le téléphone, l'ouvrir et autoriser l'installation depuis cette source, ou utiliser `adb install -r app-release.apk`.
- **Distribution :** test interne Google Play avec l'App Bundle signé.

## 6. Problèmes courants

| Symptôme | Cause | Solution |
|---|---|---|
| `requires SDK version ^3.14.2` | Flutter trop ancien | `flutter upgrade` |
| `Your flutter checkout has local changes` | Fichiers du SDK modifiés | `flutter upgrade --force` (annule ces modifications) |
| Plateforme `android-37` manquante | SDK incomplet | SDK Manager → SDK Platforms → API 37 |
| `INSTALL_FAILED_INSUFFICIENT_STORAGE` | Émulateur plein | Désinstaller une application inutile ou agrandir le stockage |
| « Impossible de joindre le serveur » | Backend arrêté ou mauvaise adresse | Tester `/api/v1/health`, vérifier `API_URL` et le pare-feu |
| « HTTPS est obligatoire » | APK release avec une adresse HTTP | Recompiler avec une adresse `https://` |
| `table users already exists` (Alembic) | Serveur lancé avant la migration, tables déjà créées | `alembic stamp head`, ou repartir d'une base vide en développement |
| Aucun lieu sur la carte | Serveur Overpass saturé ou hors ligne | Réessayer plus tard ; les lieux déjà chargés restent en cache |
| Rappels en retard | Économie de batterie du fabricant | Écran « Aide batterie » et alarmes exactes autorisées |
| Capture d'écran noire | Protection `FLAG_SECURE` des données de santé | Comportement voulu en release ; la version debug autorise les captures |
| Avertissement `Kotlin Gradle Plugin` | Plugin `flutter_image_compress` | Sans effet avec Flutter 3.50 |
