# SANTÉ+ FASO — MVP V1

Application mobile **hors ligne d'abord** (Flutter + backend FastAPI SQLite) d'accompagnement quotidien des patients chroniques au Burkina Faso (**diabète, hypertension artérielle, drépanocytose, paludisme récurrent**), de leurs familles et de leurs aidants.

> **Projet éducatif** — Yassine Ouedraogo, Sadia Segda et Jordy Poda  
> **Sécurité médicale** : SANTÉ+ FASO explique et rappelle. Elle ne pose aucun diagnostic, ne prescrit rien et ne modifie jamais une posologie.

---

## 1. Architecture rapide

- `app/` : application Flutter (Android prioritaire, compatible iOS) en couches `core/` et `features/<nom>/{data,domain,presentation}` avec :
  - **Drift chiffré via `sqlite3mc`** (build hooks Dart, clé aléatoire 256 bits conservée dans `flutter_secure_storage`),
  - **Biométrie + code PIN** (PBKDF2-HMAC-SHA256, délai progressif après 5 échecs, réinitialisation sans porte dérobée),
  - **Rappels locaux hors ligne** (`flutter_local_notifications` + `timezone` + `ScheduledNotificationBootReceiver` + guide batterie Tecno/Infinix/itel/Xiaomi),
  - **Carnet de suivi hors ligne** (tension, glycémie `g/L` par défaut normalisée en `mg/dL`, symptômes 1–5, graphiques 7/30/90 j),
  - **Scan d'ordonnance** (photo compressée, file chiffrée AES-256-GCM hors ligne, consentement explicite nommant le fournisseur IA actif, comparaison photo zoomable + champs modifiables médicament par médicament),
  - **Carte OpenStreetMap / Overpass** (position GPS ou villes du Burkina Faso, cache local Drift, sans statut « de garde » non vérifié),
  - **Export PDF & JSON** et **suppression totale** (appareil + serveur).
- `backend/` : API **FastAPI** sur **SQLite async** (`SQLAlchemy 2 + aiosqlite + Alembic`, `PRAGMA foreign_keys=ON`, mode WAL), authentification **JWT (15 min) + refresh token tournant haché (30 j)**, mots de passe **Argon2id**, gestion du consentement (403 si absent), fournisseur IA derrière une interface (`AI_PROVIDER=fake` par défaut, adaptateur `gemini` officiel `google-genai` activable par `.env`).
- `docs/` :
  - [ARCHITECTURE.md](docs/ARCHITECTURE.md) : besoin, architecture, choix techniques, API
  - [DESIGN_UX.md](docs/DESIGN_UX.md) : conception UI/UX, mode plein soleil, accessibilité, images des écrans
  - [RAPPORT_TESTS.md](docs/RAPPORT_TESTS.md) : stratégie et résultats des tests
  - [NOTICE_DEPLOIEMENT.md](docs/NOTICE_DEPLOIEMENT.md) : installation, signature, génération des livrables
  - [RESTE_A_FAIRE.md](docs/RESTE_A_FAIRE.md) : état du projet et tests terrain

---

## 2. Prérequis

- **Flutter** stable (testé avec Flutter `3.50.4` / Dart `3.14.4`, Dart ≥ 3.14.2 exigé par `pubspec.yaml`).
- **Android SDK** avec plateformes API 36 et 37 (`minSdk 24`, `targetSdk 36`, `compileSdk 37` requis par `flutter_local_notifications 23.2.0` / `androidx.core 1.19.0`).
- **Python 3.11+** (et `uv` recommandé, ou `pip`/`venv`). Aucun Docker requis.

---

## 3. Installation et lancement du backend (FastAPI + SQLite)

```powershell
cd backend

# 1. Créer l'environnement virtuel et installer les dépendances
uv venv .venv
uv pip install --python .venv\Scripts\python.exe -e ".[dev]"

# (Alternative sans uv) :
# python -m venv .venv
# .venv\Scripts\pip.exe install -e ".[dev]"

# 2. Créer votre fichier .env à partir du modèle (ne jamais commiter .env)
Copy-Item ..\.env.example .env
# Éditez backend/.env et remplacez JWT_SECRET_KEY par une clé aléatoire >= 32 caractères :
# python -c "import secrets; print(secrets.token_urlsafe(48))"

# 3. Appliquer les migrations Alembic sur SQLite
.venv\Scripts\alembic.exe upgrade head

# 4. Lancer le serveur (accessible sur le réseau local pour votre téléphone)
.venv\Scripts\uvicorn.exe app.main:app --host 0.0.0.0 --port 8000 --reload
```

- Documentation interactive OpenAPI / Swagger : `http://127.0.0.1:8000/docs`
- Vérification santé : `http://127.0.0.1:8000/api/v1/health`
- Lancer les tests backend :

```powershell
cd backend
.venv\Scripts\python.exe -m pytest -v
```

### Activer l'adaptateur Gemini (facultatif)

Dans `backend/.env` :

```env
AI_PROVIDER=gemini
AI_API_KEY=votre_cle_api_gemini
AI_MODEL=gemini-3-flash-preview
```

L'écran de consentement de l'application mobile lit `/api/v1/health`, affiche automatiquement le nom du fournisseur actif et informe le patient de l'envoi de l'image à ce fournisseur (y compris à l'étranger).

---

## 4. Installation, tests et lancement de l'application Flutter

```powershell
cd app
flutter pub get
flutter analyze
flutter test
```

Test d'intégration, sur un émulateur ou un téléphone branché (il **efface les données locales de l'app** sur cet appareil) :

```powershell
flutter test integration_test -d emulator-5554
```

### Lancer sur émulateur Android (debug)

L'URL par défaut en debug pointe sur `http://10.0.2.2:8000` (hôte local depuis l'émulateur Android) :

```powershell
cd app
flutter run
```

### Tester sur un téléphone Android réel (USB ou Wi-Fi local)

1. Activez le **débogage USB** sur votre téléphone Android et branchez-le.
2. Vérifiez qu'il est détecté : `flutter devices`.
3. Récupérez l'adresse IP locale de votre PC (ex. `192.168.1.25` via `ipconfig`) et lancez le backend avec `--host 0.0.0.0 --port 8000`.
4. Lancez l'application en mode debug en pointant vers votre PC :

```powershell
cd app
flutter run --dart-define=API_URL=http://192.168.1.25:8000
```

> **Note importante** : les rappels, le profil et le carnet de suivi fonctionnent **entièrement hors ligne et sans backend**. Seul le scan d'ordonnance assisté par IA nécessite le backend.

---

## 5. Génération de l'APK de démonstration

En mode **release**, l'application exige strictement une URL backend en **`https://`** (refusée à la fois par `AndroidManifest.xml` et par `AppConfig.validatedApiBaseUrl`).

```powershell
cd app
flutter build apk --release --dart-define=API_URL=https://votre-backend-https.exemple.bf
```

L'APK généré se trouve dans :
`app/build/app/outputs/flutter-apk/app-release.apk`

Pour réduire la taille sur des téléphones d'entrée de gamme (un APK par architecture CPU) :

```powershell
cd app
flutter build apk --release --split-per-abi --dart-define=API_URL=https://votre-backend-https.exemple.bf
```

Pour un APK de test pointant vers un serveur local HTTP sur Wi-Fi (développement uniquement) :

```powershell
cd app
flutter build apk --debug --dart-define=API_URL=http://192.168.1.25:8000
```

---

## 6. Vérifications et tests terrain

Consultez [docs/RESTE_A_FAIRE.md](docs/RESTE_A_FAIRE.md) pour la liste exhaustive de ce qui a été vérifié automatiquement, des limites connues et du protocole de tests à exécuter sur un téléphone Android réel (redémarrage, mode avion, écran verrouillé, économie de batterie).

---

## 7. Organisation Git

- `main` : version stable, remise à l'enseignant.
- Une branche par membre (ex. `jordy`), fusionnée dans `main` par pull request relue par un autre membre.
- Messages au format [Conventional Commits](https://www.conventionalcommits.org/fr/) : `feat`, `fix`, `test`, `docs`, `build`.

## 8. Usage de l'IA générative

Conformément à la fiche de projet, l'équipe déclare avoir utilisé **Claude Code (Anthropic)** sur la branche `jordy` pour l'audit de conformité, des corrections de bugs, l'écriture de tests et la rédaction de la documentation. Les commits concernés portent la mention `Co-Authored-By: Claude`.
