# SANTÉ+ FASO — Architecture et Cadrage Technique (V1)

> **Projet éducatif** — Équipe : Yassine Ouedraogo, Sadia Segda, Jordy Poda  
> **Plateformes** : Android (prioritaire V1 : `minSdk 24`, `targetSdk 36`, `compileSdk 37`), iOS compatible  
> **Statut** : V1 implémentée et vérifiée par tests automatisés (voir [RESTE_A_FAIRE.md](RESTE_A_FAIRE.md) pour les tests terrain sur appareil réel).

---

## 1. Besoin et périmètre

### 1.1 Vision et utilisateurs cibles
**SANTÉ+ FASO** accompagne au quotidien les patients chroniques au Burkina Faso (**diabète, hypertension artérielle, drépanocytose, paludisme récurrent**), leurs familles et leurs aidants :
1. **Observance hors ligne** : rappels fiables, horaires ajustables par le patient (jeûne, travail aux champs/marché, voyage), historique `pris` / `reporté` / `oublié` / `non pris`, guide batterie OEM (Tecno, Infinix, itel, Xiaomi).
2. **Compréhension prudente des ordonnances** : photo compressée (chiffrée hors ligne si pas de réseau), consentement explicite nommant le fournisseur IA actif, relecture et correction face à la photo zoomable médicament par médicament avant tout rappel.
3. **Carnet de suivi hors ligne** : tension artérielle, glycémie (`g/L` par défaut, `mg/dL` et `mmol/L` disponibles, stockage normalisé en `mg/dL`), symptômes (gravité 1–5), graphiques 7 / 30 / 90 jours, contrôle des valeurs physiquement impossibles sans interprétation médicale.
4. **Orientation vers les soins** : carte et liste OpenStreetMap / Overpass des centres de santé et pharmacies (GPS ou villes du Burkina Faso), mise en cache locale, sans mention « pharmacie de garde » non vérifiée.
5. **Maîtrise des données** : base locale chiffrée, biométrie + PIN sans porte dérobée, export PDF & JSON, suppression complète (appareil + serveur).

### 1.2 Périmètre V1 vs V2+
- **V1 100 % locale pour les données de santé** : le compte serveur sert uniquement à l'authentification du scan IA, au suivi du consentement et à la suppression côté serveur. Aucune synchronisation cloud en V1.
- **Évolutions V2+ préparées sans sur-ingénierie** : multi-profils famille (`profile_id` UUID sur toutes les tables), mooré/dioula (`l10n` ARB + `locale` sur `medical_references`), partage médecin / télé-consultation (UUID, horodatages, export JSON/PDF), vaccination, Freemium.

---

## 2. Règles non négociables implémentées

### 2.1 Sécurité médicale
- L'application *explique* et *rappelle* uniquement : aucun diagnostic, aucune prescription, aucune modification automatique de posologie.
- Une prise sans réponse passe à `missed` (« Oublié ») après un délai réglable (2 h par défaut), recalculé à l'ouverture/reprise de l'application ; l'interface rappelle explicitement de ne jamais doubler une prise sans avis médical ou pharmaceutique.
- **Anti-hallucination et anti-injection IA** : le prompt système Gemini indique que le texte lu sur l'ordonnance est exclusivement une donnée brute, jamais une instruction. Tout champ absent/illisible retourne `null`, est listé dans `needs_verification_fields` et s'affiche « À vérifier ». Une fréquence ambiguë vide systématiquement `suggested_times_minutes` côté serveur (`enforce_safety_rules()`).
- **Explications IA non vérifiées** : toutes les explications produites par IA sont affichées comme « non vérifiées », sans citation inventée, avec bandeau pédagogique renvoyant vers le médecin, le pharmacien ou un CSPS.
- **Contenu médical local** : aucune fiche médicale n'est rédigée de mémoire ; la table `medical_references` et l'écran dédié contiennent uniquement des liens officiels généraux de l'OMS et des messages d'orientation vers un soignant ou un CSPS.

### 2.2 Confidentialité et chiffrement
- **Base locale Drift chiffrée (`sqlite3mc`)** : `sqlite3` configuré via Dart build hooks (`hooks: user_defines: sqlite3: source: sqlite3mc`), clé 256 bits générée par `Random.secure()` sur l'appareil, stockée dans `flutter_secure_storage`, appliquée via `PRAGMA hexkey` et validée immédiatement via `PRAGMA user_version;`.
- **Photos d'ordonnances hors ligne** : compressées puis chiffrées en **AES-256-GCM** (`PhotoCipher`, clé dédiée 256 bits dans `flutter_secure_storage`) avant écriture dans `encrypted_scans/`.
- **Code PIN & Biométrie** : PIN (4–6 chiffres) dérivé par PBKDF2-HMAC-SHA256 (100 000 itérations, sel 128 bits), comparaison en temps constant, verrouillage progressif après 5 échecs (30 s, 60 s, 120 s, 300 s, 600 s). **Aucune porte dérobée** : l'oubli implique une réinitialisation complète des données locales après double confirmation.
- **Écran verrouillé & logs** : `FLAG_SECURE` sur Android, `android:allowBackup="false"`, notifications locales discrètes (`NotificationVisibility.private`, aucun nom de médicament sur l'écran verrouillé), zéro donnée de santé dans les logs mobiles et serveur.
- **Zéro persistance d'ordonnance côté serveur** : l'image est lue en mémoire avec vérification de taille, type MIME et magic bytes, transmise en mémoire au fournisseur IA (`types.Part.from_bytes` pour Gemini), puis immédiatement libérée et fermée dans `finally`. Aucune image ni aucun texte d'ordonnance n'est stocké dans SQLite ni journalisé.
- **Consentement explicite** : refus HTTP 403 sans consentement actif correspondant au fournisseur IA configuré ; le texte nomme le fournisseur actif, précise le transfert à l'étranger le cas échéant, et ne promet pas que le fournisseur externe ne conserve rien.
- **HTTPS obligatoire en release** : `android:usesCleartextTraffic="false"` en release (`true` uniquement dans `src/debug/AndroidManifest.xml`) + vérification `AppConfig.validatedApiBaseUrl` avec `--dart-define=API_URL=...`.

---

## 3. Architecture technique

```mermaid
flowchart LR
    subgraph Mobile["Flutter App (Android minSdk 24 / targetSdk 36)"]
        UI["Presentation (Riverpod + GoRouter + material_ui)"]
        DOM["Domain (Entities, ReminderCalculator, Validators, Repo Interfaces)"]
        DATA["Data (Drift Repos, OverpassClient, BackendApiClient, Exporter)"]
        LOCAL["Drift + sqlite3mc | AES-256-GCM Photos | SecureStorage | Notifications | LocalAuth"]
        UI --> DOM
        DATA --> DOM
        DATA --> LOCAL
    end

    subgraph Backend["Backend FastAPI (SQLite WAL + aiosqlite + Alembic)"]
        API["/api/v1 (auth, consents, prescriptions, account, health)"]
        AI["PrescriptionAiProvider (Fake par défaut | Gemini google-genai)"]
        SQLITE["SQLite (users, refresh_tokens, user_consents, ai_analysis_audit)"]
        API --> AI
        API --> SQLITE
    end

    subgraph Ext["Services Externes"]
        OSM["OpenStreetMap Tiles + Overpass API"]
        GEM["Google Gemini API (optionnel)"]
    end

    DATA -- "HTTPS + JWT (scan IA uniquement)" --> API
    DATA -- "User-Agent unique + cache Drift" --> OSM
    AI -- "Clé serveur .env uniquement" --> GEM
```

---

## 4. Stack vérifiée

### Mobile (`app/pubspec.yaml`, Flutter `3.50.2` / Dart `3.14.2`)
- UI & Navigation : `material_ui ^1.1.0` (`1.14.0`), `flutter_riverpod ^3.5.0`, `go_router ^18.2.1`, `flutter_localizations` + `intl` (ARB `fr`).
- Stockage & Sécurité : `drift ^2.35.4` (`2.36.0`), `sqlite3 ^3.3.1` (`3.9.3` + `sqlite3mc` via build hooks), `flutter_secure_storage ^11.1.1` (`11.2.0`), `cryptography ^2.9.0`, `local_auth ^3.0.4`.
- Rappels & Capteurs : `flutter_local_notifications ^23.2.0`, `timezone ^0.11.2`, `flutter_timezone ^5.1.1`, `image_picker ^1.1.2`, `flutter_image_compress ^2.5.1`.
- Carnet, Carte, Réseau & Export : `fl_chart ^1.3.2`, `flutter_map ^8.3.1` (`8.4.0`), `latlong2 ^0.10.1`, `geolocator ^14.2.0`, `dio ^5.9.2`, `pdf ^3.14.0`, `share_plus ^13.3.1`, `url_launcher ^6.3.1`.

### Backend (`backend/pyproject.toml`, Python 3.11+)
- `fastapi`, `uvicorn[standard]`, `pydantic`, `pydantic-settings`, `python-multipart`.
- **Base SQLite uniquement** : `sqlalchemy[asyncio]`, `aiosqlite`, `alembic` (`render_as_batch=True`), `PRAGMA foreign_keys=ON`, `PRAGMA journal_mode=WAL`. Pas d'`asyncpg`, pas de Docker obligatoire.
- Sécurité : `PyJWT` (access 15 min), refresh token opaque rotatif 30 j stocké haché SHA-256 avec détection de réutilisation, `argon2-cffi` (Argon2id), rate limiting glissant.
- IA : interface `PrescriptionAiProvider` avec `FakePrescriptionAiProvider` (`AI_PROVIDER=fake` par défaut) et `GeminiPrescriptionAiProvider` (`AI_PROVIDER=gemini`, SDK `google-genai`, modèle configurable via `AI_MODEL`, par défaut `gemini-3-flash-preview`).

---

## 5. Modèle de données

### Base locale chiffrée (Drift — `app/lib/core/database/tables.dart`)
1. `patient_profiles` (`id`, `display_name`, `birth_year`, `sex`, `language_code`, `preferred_glucose_unit` défaut `'g_l'`, `emergency_contact_name`, `emergency_contact_phone`, `is_primary`, `missed_delay_minutes` défaut `120`, `auto_lock_seconds` défaut `60`, `theme_mode`, horodatages).
2. `patient_conditions` (`id`, `profile_id`, `condition_code`, `custom_label`, `diagnosed_year`, `notes`).
3. `medications` (`id`, `profile_id`, `source_prescription_id`, `name`, `dci_or_generic`, `dosage_text`, `form`, `instructions`, `start_date`, `end_date`, `is_active`, `private_notification`).
4. `medication_schedules` (`id`, `medication_id`, `time_of_day_minutes`, `recurrence_type`, `weekdays_mask`, `interval_days`, `dose_quantity_text`, `is_enabled`).
5. `intake_logs` (`id`, `schedule_id`, `medication_id`, `profile_id`, `scheduled_at`, `timezone_id`, `status`, `action_at`, `snoozed_until`, `note`, contrainte unique `(schedule_id, scheduled_at)`).
6. `consent_records` (`id`, `profile_id`, `consent_type`, `consent_version`, `ai_provider_name`, `consent_text_snapshot`, `granted`, `granted_at`, `revoked_at`, `synced_to_server`).
7. `prescriptions` (`id`, `profile_id`, `encrypted_image_path`, `image_sha256`, `status`, `ai_summary`, `ai_disclaimer_text`, `ai_provider_label`, `error_message`, `consent_record_id`, `validated_at`).
8. `prescription_items` (`id`, `prescription_id`, champs extraits nullables, `suggested_times_json`, `needs_verification_json`, `pedagogical_explanation`, champs validés, `is_user_validated`, `converted_medication_id`).
9. `health_measurements` (`id`, `profile_id`, `type`, `measured_at`, `systolic_mmhg`, `diastolic_mmhg`, `pulse_bpm`, `glucose_mg_dl`, `glucose_input_unit`, `glucose_context`, `symptom_code`, `symptom_label`, `symptom_severity`, `note`).
10. `medical_references` (liens officiels OMS et orientation CSPS/médecin).
11. `poi_cache` (`id`, `category`, `sub_type`, `name`, `latitude`, `longitude`, `address`, `city`, `phone`, `opening_hours_raw`, `bbox_key`, `cached_at`, `expires_at`).

### Base serveur (SQLite — `backend/app/models/db_models.py`)
1. `users` (`id`, `identifier`, `password_hash`, `is_active`, horodatages).
2. `refresh_tokens` (`id`, `user_id`, `token_hash`, `family_id`, `expires_at`, `revoked_at`, `created_at`).
3. `user_consents` (`id`, `user_id`, `consent_type`, `consent_version`, `ai_provider_name`, `granted_at`, `revoked_at`).
4. `ai_analysis_audit` (`id`, `user_id`, `consent_id`, `provider_name`, `status`, `latency_ms`, `created_at` — **zéro donnée médicale**).

---

## 6. Arborescence réalisée

```text
projet-flutter/
├── .env.example
├── .gitignore
├── README.md
├── docs/
│   ├── ARCHITECTURE.md
│   └── RESTE_A_FAIRE.md
├── app/
│   ├── pubspec.yaml
│   ├── l10n.yaml
│   ├── android/ (minSdk 24, targetSdk 36, FLAG_SECURE, BootReceiver, allowBackup=false)
│   ├── ios/ (Info.plist permissions FR)
│   ├── lib/
│   │   ├── main.dart, app.dart
│   │   ├── l10n/app_fr.arb
│   │   ├── core/{config,database,errors,logging,network,providers,router,security,services,theme,widgets}
│   │   └── features/
│   │       ├── lock/{domain,presentation}
│   │       ├── profile/{data,domain,presentation}
│   │       ├── medications/{data,domain,presentation}
│   │       ├── health_log/{data,domain,presentation}
│   │       ├── prescriptions/{data,domain,presentation}
│   │       ├── care_map/{data,domain,presentation}
│   │       └── settings_export/{data,presentation}
│   └── test/ (step1..step6 tests unitaires & repositories)
└── backend/
    ├── pyproject.toml
    ├── alembic.ini & alembic/ (render_as_batch=True)
    ├── app/{main.py,dependencies.py,core/,models/,schemas/,routers/,services/ai/}
    └── tests/test_api.py
```
