# SANTÉ+ FASO — Architecture et Cadrage Technique (Phase 0)

> **Projet éducatif** — Équipe : Yassine Ouedraogo, Sadia Segda, Jordy Poda  
> **Plateformes** : Android (prioritaire V1), iOS (V1 compatible / V2)  
> **Statut** : Phase 0 — Cadrage et architecture initiale (en attente de validation avant Phase 1)  
> **Note sur le dossier de cadrage** : Lors de l'initialisation de la Phase 0, aucun dossier `docs/` ni document de cadrage préalable n'était présent dans le dépôt Git. Ce document s'appuie donc intégralement sur le cahier des charges initial de la mission et pourra être enrichi dès réception d'un éventuel dossier de cadrage complémentaire.

---

## 1. Reformulation du besoin

### 1.1 Vision et utilisateurs cibles
**SANTÉ+ FASO** est une application mobile d'accompagnement quotidien des patients vivant avec une maladie chronique ou récurrente au Burkina Faso — en priorité **diabète**, **hypertension artérielle**, **drépanocytose** et **paludisme récurrent** — ainsi que de leurs familles et aidants.

L'application répond à quatre difficultés concrètes du terrain :
1. **L'observance thérapeutique** : oublis de prises, horaires décalés par la vie quotidienne (jeûne, travaux agricoles, marché, voyages), manque de visibilité sur l'historique réel des prises.
2. **La compréhension des ordonnances** : écriture médicale difficile à lire, noms de spécialités/génériques peu familiers, besoin d'explications simples et pédagogiques en français accessible.
3. **Le suivi entre deux consultations** : carnet papier perdu ou incomplet pour la tension artérielle, la glycémie et les symptômes (crises vaso-occlusives, fièvres, hypoglycémies, etc.).
4. **L'orientation vers les soins** : localiser rapidement un centre de santé (CSPS, CMA, CHR, clinique) ou une pharmacie à proximité.

### 1.2 Contraintes terrain (Burkina Faso)
- **Matériel** : smartphones Android d'entrée de gamme (RAM limitée, stockage réduit, écrans compacts, versions Android hétérogènes).
- **Connectivité** : réseau mobile intermittent et coût de la data élevé → fonctionnement **100 % hors ligne** pour les fonctions critiques (rappels, carnet), compression forte des images, mise en cache raisonnée des cartes.
- **Écosystème OEM Android** : forte prévalence de constructeurs appliquant une gestion agressive de la batterie en arrière-plan (**Tecno, Infinix, itel, Xiaomi**), susceptible de bloquer les rappels si l'utilisateur n'est pas guidé.
- **Accessibilité & partage d'appareil** : besoin d'une interface lisible (grandes polices, contrastes élevés, textes courts en français, icônes + libellés) et d'une protection forte de la confidentialité (verrouillage biométrique/PIN, notifications discrètes sur l'écran verrouillé).

### 1.3 Périmètre du MVP (V1)
1. **Profil patient sécurisé** : création/édition locale hors ligne, protection par biométrie avec code PIN de secours.
2. **Médicaments et rappels hors ligne** : planification flexible par le patient, notifications locales fiables, suivi des prises (`pris`, `reporté`, `oublié`), guide batterie OEM.
3. **Scan d'ordonnance assisté par IA** : capture photo compressée (chiffrée hors ligne si pas de réseau), consentement explicite avant envoi, extraction et explication pédagogique via le backend, **relecture/correction obligatoire face à la photo** avant toute création de rappel.
4. **Carnet de suivi** : saisie et historique de la tension artérielle, de la glycémie et des symptômes, graphiques d'évolution, repères pédagogiques sourcés, export.
5. **Carte de proximité** : centres de santé et pharmacies via OpenStreetMap / Overpass avec cache local, respect des quotas et sans mention non vérifiée de « pharmacie de garde ».

### 1.4 Hors périmètre V1 (à ne pas coder, mais à ne pas bloquer)
L'architecture et le modèle de données préparent sans sur-ingénierie les évolutions suivantes :
- **Profil famille (multi-patients)** : toutes les tables de santé portent un `profile_id` (UUID) dès la V1.
- **Langues locales (mooré, dioula)** : tous les libellés UI sont externalisés dans des fichiers ARB (`l10n`) et les fiches de référence portent une colonne `locale`.
- **Partage avec un médecin / télé-consultation** : identifiants UUID, horodatages `updated_at` / `deleted_at` et format d'export structuré.
- **Carnet de vaccination** : domaine modulaire facilement ajoutable dans `features/vaccinations/` et lié à `profile_id`.
- **Modèle Freemium / paiement** : séparation nette entre fonctionnalités cœur gratuites/hors ligne et services backend authentifiés, sans logique de paiement en V1.

---

## 2. Règles non négociables (Safety & Privacy by Design)

### 2.1 Sécurité médicale
- **Périmètre strict** : l'application *explique* et *rappelle*. Elle ne pose aucun diagnostic, ne prescrit rien et ne propose jamais de modifier, décaler ou doubler une posologie.
- **Anti-hallucination IA** : le prompt système et le schéma de sortie JSON imposent de ne jamais inventer un médicament, dosage, fréquence ou durée absents ou illisibles. Tout champ incertain retourne `null` accompagné d'un marqueur dans `needs_verification_fields` et s'affiche « À vérifier » côté UI.
- **Validation humaine obligatoire** : écran de comparaison côte à côte (ou volet photo zoomable + formulaire éditable) permettant au patient de corriger chaque ligne. Aucun rappel n'est créé tant que l'utilisateur n'a pas explicitement validé chaque médicament et ses horaires.
- **Mention pédagogique permanente** : chaque fiche ou explication IA affiche un bandeau fixe indiquant qu'il s'agit d'une information pédagogique ne remplaçant pas un avis médical, avec renvoi vers un médecin, un pharmacien ou un centre de santé.
- **Sources ouvertes citées** : les fiches médicaments et signes d'alerte ne sont jamais générées de mémoire sans source. Elles s'appuient sur des références publiques datées et citées (ex. guides OMS / WHO PEN, Liste modèle OMS des médicaments essentiels, directives publiques du Ministère de la Santé du Burkina Faso, guides ouest-africains sur la drépanocytose).

### 2.2 Protection des données personnelles
- **Consentement explicite et tracé** : avant tout envoi d'une photo d'ordonnance vers le backend, un écran dédié présente clairement quelles données partent, vers qui, dans quel but, et la durée de conservation. Le consentement est horodaté et révocable.
- **Zéro secret IA dans l'app mobile** : toutes les clés API IA résident exclusivement côté backend FastAPI via variables d'environnement (`.env` exclu de Git).
- **Zéro donnée de santé dans les logs et sur l'écran verrouillé** :
  - Les logs applicatifs (mobile et backend) ne contiennent jamais de nom de médicament, mesure de glycémie/tension, symptôme, image ou texte d'ordonnance.
  - Les notifications locales affichent par défaut un libellé générique sur l'écran verrouillé (ex. *« SANTÉ+ FASO — Il est l'heure de votre prise prévue »*), sans exposer la pathologie ni le nom du traitement (`NotificationVisibility.private` sur Android).
- **Portabilité et droit à l'effacement** : export des données (PDF lisible pour le médecin + JSON/CSV) et suppression complète et irréversible (base locale chiffrée, photos chiffrées, clés sécurisées, rappels OS, et compte/journaux côté backend si connecté).

### 2.3 Hors ligne et résilience
- **Autonomie totale dès le premier lancement** : aucun compte n'est requis pour créer un profil, planifier des rappels ou tenir le carnet de suivi.
- **File d'attente chiffrée pour le scan** : hors réseau, la photo compressée est chiffrée localement (AES-256-GCM) et placée en statut `pending_offline`. Dès le retour du réseau (ou sur action manuelle), l'app propose d'envoyer la photo après vérification du consentement.

### 2.4 Fiabilité des rappels (fonction critique)
- **Gestion fine des permissions Android** :
  - Android 13+ (API 33+) : demande explicite de `POST_NOTIFICATIONS`.
  - Android 12+ (API 31+) / Android 14+ (API 34+) : vérification de `SCHEDULE_EXACT_ALARM` (`canScheduleExactNotifications()`) avec parcours pédagogique vers les paramètres système si refusé, et repli transparent (mode inexact + avertissement clair) sans crash.
- **Survie aux redémarrages et changements d'heure** :
  - Déclaration de `ScheduledNotificationBootReceiver` dans `AndroidManifest.xml` pour `BOOT_COMPLETED`, `MY_PACKAGE_REPLACED`, `QUICKBOOT_POWERON`, `TIME_SET` et `TIMEZONE_CHANGED`.
  - Réconciliation complète des rappels au lancement de l'application (fenêtre glissante des prochains jours, par ex. 14 jours, pour contourner les limites OS sur le nombre d'alarmes simultanées).
- **Guide batterie OEM** : écran d'aide dédié détectant le fabricant (`Build.MANUFACTURER`) et guidant pas à pas les utilisateurs Tecno / Infinix / itel (HiOS / XOS), Xiaomi (MIUI / HyperOS), Samsung et Android stock pour désactiver l'optimisation batterie sur SANTÉ+ FASO.
- **Horaires maîtrisés par le patient** : le patient ajuste librement ses heures (jeûne, travail aux champs/marché, voyage) ; l'application rappelle de demander l'avis du médecin ou du pharmacien en cas de doute et ne recalcule jamais automatiquement une dose.

### 2.5 Interface, accessibilité et performance
- Français simple, phrases courtes, typographie lisible (prise en charge du `textScaler` système jusqu'à 200 % sans débordement).
- Contrastes élevés (WCAG AA minimum, AAA visé sur les textes critiques), cibles tactiles ≥ 48×48 dp, boutons larges, chaque icône accompagnée d'un libellé texte.
- Thèmes clair et sombre, mise en page adaptative (petits écrans 320–360 dp jusqu'aux tablettes).
- **Cinq états systématiques sur chaque écran** : `chargement`, `vide`, `erreur`, `hors ligne`, `permission refusée`.
- Compression des photos d'ordonnance avant chiffrement/envoi (ex. largeur max 1600 px, JPEG qualité ~75–80 %, visée < 400 Ko) pour économiser data et RAM.

### 2.6 Carte OpenStreetMap responsable
- Respect de la [Tile Usage Policy OSM](https://operations.osmfoundation.org/policies/tiles/) : `userAgentPackageName` unique (jamais `com.example.*`), attribution OSM visible, pas de téléchargement massif de tuiles, cache local modéré respectant les en-têtes HTTP.
- Requêtes Overpass API : bounding box restreinte autour de l'utilisateur, debounce/action explicite (*« Rechercher dans cette zone »*), TTL de cache local (ex. 24 h à 7 jours pour les POI fixes), gestion propre des HTTP 429/504 avec repli sur le cache local.
- **Aucune mention « Pharmacie de garde »** tant qu'une source officielle, fiable et datée n'est pas intégrée.

---

## 3. Architecture globale

### 3.1 Vue d'ensemble système

```mermaid
flowchart LR
    subgraph Mobile["Application Mobile Flutter (Offline-First)"]
        UI["Presentation (Widgets, Screens, Riverpod Controllers)"]
        DOM["Domain (Entities, UseCases, Repository Interfaces)"]
        DATA["Data (Repositories Impl, Mappers, Local/Remote Datasources)"]

        subgraph Local["Stockage & Services Appareil"]
            DB["Drift + sqlite3mc (SQLite chiffré)"]
            FS["Photos chiffrées AES-256-GCM"]
            KS["flutter_secure_storage (Keystore / Keychain)"]
            NOTIF["flutter_local_notifications + timezone"]
            BIO["local_auth + PIN (Argon2/PBKDF2)"]
            MAP["flutter_map + Cache Tuiles/POI"]
        end

        UI --> DOM
        DATA --> DOM
        DATA --> DB
        DATA --> FS
        DATA --> KS
        DATA --> NOTIF
        DATA --> BIO
        DATA --> MAP
    end

    subgraph External["Services Externes"]
        OSM["Tuiles OSM + Overpass API"]
        AI["Fournisseur IA Multimodal (interchangeable)"]
    end

    subgraph Backend["Backend FastAPI (Optionnel hors scan IA)"]
        API["REST API v1 + OpenAPI/Swagger"]
        AUTH["JWT Access + Refresh Rotation"]
        AISVC["PrescriptionAiProvider Interface"]
        PG["PostgreSQL"]

        API --> AUTH
        API --> AISVC
        API --> PG
    end

    DATA -- "HTTPS + JWT (scan & compte uniquement)" --> API
    DATA -- "HTTPS + User-Agent unique (throttlé + cache)" --> OSM
    AISVC -- "Clé API serveur uniquement" --> AI
```

### 3.2 Architecture en couches (Flutter)
Chaque fonctionnalité dans `app/lib/features/<nom>/` suit strictement trois couches :
- **`domain/`** : entités Dart immuables, enums métier, règles pures (ex. calcul de la prochaine occurrence de rappel, validation d'une mesure), interfaces de repositories (`abstract interface class`). Aucune dépendance à Flutter UI, Drift ou Dio.
- **`data/`** : implémentations des repositories, sources de données locales (DAO Drift) et distantes (clients Dio), mappers DTO/Table ↔ Entité domaine.
- **`presentation/`** : écrans, widgets réutilisables, providers/notifiers Riverpod. **La présentation n'importe jamais Drift, Dio ni `flutter_secure_storage` directement** : elle passe uniquement par des repositories/use cases exposés via Riverpod.

### 3.3 Stratégie de chiffrement local (Drift + fichiers + verrouillage)

#### Base de données locale chiffrée avec Drift
Après vérification de la documentation actuelle de Drift (`drift.simonbinder.eu`, v2.32+ / 2.35+), la méthode officiellement recommandée n'est plus `sqlcipher_flutter_libs` (obsolète), mais **`package:sqlite3` (^3.x) configuré avec `SQLite3MultipleCiphers` (`sqlite3mc`) via les Dart build hooks** :

```yaml
# app/pubspec.yaml
hooks:
  user_defines:
    sqlite3:
      source: sqlite3mc
```

- **Prérequis SDK** : Dart ≥ 3.10 (support des build hooks natifs). *(À vérifier sur l'environnement local avant démarrage de la Phase 1 ; en cas de SDK plus ancien, une mise à jour vers Flutter stable récent sera prioritaire.)*
- **Génération et stockage de la clé** :
  1. Au premier lancement, génération d'une clé aléatoire cryptographiquement sûre de 256 bits (32 octets via `Random.secure()`), encodée en hexadécimal (64 caractères).
  2. Stockage de cette clé dans `flutter_secure_storage` (Android Keystore / EncryptedSharedPreferences ou chiffrement natif `AndroidOptions` courant selon version `flutter_secure_storage` ^11.x, et iOS Keychain).
  3. À l'ouverture de `NativeDatabase.createInBackground`, exécution dans `setup`:
     - `PRAGMA hexkey = '<clé_hex_64_chars>';`
     - `PRAGMA user_version;` immédiatement après afin de valider la clé avant toute requête métier (capture explicite de l'erreur SQLite code `26` si clé invalide ou base corrompue).
     - `PRAGMA foreign_keys = ON;`

#### Chiffrement des photos d'ordonnances hors ligne
- Une seconde clé symétrique 256 bits (`photo_encryption_key`) est conservée dans `flutter_secure_storage`.
- Toute photo capturée est compressée en mémoire, puis chiffrée en **AES-256-GCM** (nonce aléatoire 96 bits unique par fichier + tag d'authentification) via `package:cryptography` avant écriture dans le répertoire privé de l'application (`getApplicationSupportDirectory()/encrypted_scans/<uuid>.enc`).
- Le fichier temporaire brut issu de la caméra/galerie est supprimé immédiatement après chiffrement.

#### Verrouillage biométrique et PIN de secours
- Biométrie via `local_auth` (`biometricOnly: true` ou fallback contrôlé par l'app afin que notre écran PIN interne reste disponible même sans verrouillage OS configuré).
- PIN de secours (4 à 6 chiffres) : jamais stocké en clair. Dérivé avec un sel aléatoire de 16 octets via **PBKDF2-HMAC-SHA256** (≥ 100 000 itérations, ou Argon2id) et vérifié en temps constant.
- Protection contre la force brute : délai exponentiel progressif après 5 échecs consécutifs (30 s, 2 min, 5 min…).
- Auto-verrouillage configurable lors du passage en arrière-plan (`AppLifecycleState.paused`) + `FLAG_SECURE` sur Android pour empêcher les captures d'écran et aperçus dans le sélecteur d'applications récentes sur les écrans sensibles.

### 3.4 Stratégie Backend FastAPI (Phase 4)
- **Framework** : FastAPI + Pydantic v2 + SQLAlchemy 2 (async) + Alembic + PostgreSQL.
- **Authentification** :
  - `POST /api/v1/auth/register` / `POST /api/v1/auth/login` → retourne `access_token` JWT (durée courte, ex. 15 min) + `refresh_token` opaque haute entropie (durée 30 jours, hashé SHA-256 en base).
  - `POST /api/v1/auth/refresh` → rotation systématique du refresh token ; la réutilisation d'un token déjà tourné révoque la famille de sessions.
  - `POST /api/v1/auth/logout` et `DELETE /api/v1/account` (suppression complète côté serveur).
- **Consentement** :
  - `POST /api/v1/consents` / `GET /api/v1/consents` / `DELETE /api/v1/consents/{type}`.
  - Le endpoint d'analyse d'ordonnance refuse (`HTTP 403`) toute requête sans consentement actif vérifié côté serveur.
- **Scan & explication IA derrière une interface** :
  - `POST /api/v1/prescriptions/analyze` (multipart image compressée + métadonnées non identifiantes de langue).
  - Interface abstraite `PrescriptionAiProvider` (`analyze_prescription(image_bytes: bytes, mime_type: str, locale: str) -> PrescriptionAnalysisResult`).
  - Implémentation `FakePrescriptionAiProvider` déterministe (inclut un cas lisible et un cas partiellement illisible avec champs « à vérifier ») pour le développement local, les tests automatisés et la démo sans frais API.
  - Validation stricte de la sortie IA par schéma Pydantic : chaque médicament extrait possède des champs optionnels (`nullable`) et un tableau `fields_requiring_verification`, plus un `disclaimer` obligatoire injecté côté code serveur (ne dépendant jamais uniquement du LLM).
- **Documentation** : OpenAPI/Swagger (`/docs`, `/redoc`) générée automatiquement.

---

## 4. Stack technique vérifiée

### 4.1 Flutter / Dart (versions vérifiées sur pub.dev)

| Domaine | Package | Version vérifiée | Rôle & vigilance |
| :--- | :--- | :--- | :--- |
| État & DI | `flutter_riverpod` | `^3.5.0` | Gestion d'état réactive et injection des repositories |
| Navigation | `go_router` | `^18.2.1` | Navigation déclarative, garde de verrouillage (lock guard) |
| Base locale | `drift` / `drift_dev` | `^2.35.4` / `^2.36.0` | ORM SQLite typé, streams réactifs, migrations |
| SQLite chiffré | `sqlite3` | `^3.3.1` | Bundling natif `sqlite3mc` via Dart build hooks (Dart ≥ 3.10) |
| Stockage clés | `flutter_secure_storage` | `^11.1.1` | Clé DB, clé photos, hash PIN, tokens JWT |
| Cryptographie | `cryptography` | `^2.9.0` | AES-256-GCM pour photos hors ligne, PBKDF2 pour PIN |
| Biométrie | `local_auth` | `^3.0.4` | Empreinte digitale / reconnaissance faciale |
| Notifications | `flutter_local_notifications` | `^23.2.0` | Rappels locaux Android/iOS, boot receiver, canaux |
| Fuseaux horaires | `timezone` / `flutter_timezone` | `^0.11.2` / `^5.1.1` | Calcul exact des horaires locaux et changements de fuseau |
| Caméra / Photos | `image_picker` | `^1.1.2` | Capture photo ordonnance / import galerie |
| Compression | `flutter_image_compress` | `^2.5.1` | Réduction taille/RAM avant chiffrement et upload |
| Réseau | `dio` | `^5.9.2` | Client HTTP backend + Overpass, intercepteur JWT refresh |
| Graphiques | `fl_chart` | `^1.3.2` | Courbes tension artérielle et glycémie |
| Carte | `flutter_map` + `latlong2` | `^8.3.1` / `^0.10.1` | Affichage tuiles OSM + marqueurs + cache local |
| Géolocalisation | `geolocator` | `^14.2.0` | Position utilisateur (avec gestion fine des permissions) |
| Export | `pdf` + `share_plus` | `^3.14.0` / `^13.3.1` | Export PDF carnet de suivi + partage/sauvegarde locale |
| i18n | `flutter_localizations` + `intl` | SDK / stable | Externalisation ARB (`fr` en V1, prêt pour `mos`, `dyu`) |

> *Note* : Chaque version exacte sera validée avec `flutter pub get` lors de la phase où le package est introduit, afin d'éviter toute dépendance inutile prématurée.

### 4.2 Backend Python (Phase 4)
- **Runtime** : Python 3.12+ (environnement détecté localement : Python 3.14.6, `uv` 0.13.9).
- **Web & Validation** : `fastapi`, `uvicorn[standard]`, `pydantic`, `pydantic-settings`, `python-multipart`.
- **Base de données** : `sqlalchemy[asyncio]`, `asyncpg`, `alembic`, PostgreSQL 16+.
- **Sécurité** : `PyJWT`, `pwdlib[argon2]` (ou `argon2-cffi`).
- **Tests & Qualité** : `pytest`, `pytest-asyncio`, `httpx`, `ruff`.

---

## 5. Modèle de données

### 5.1 Schéma relationnel local (Drift / SQLite chiffré)

```mermaid
erDiagram
    patient_profiles ||--o{ patient_conditions : "déclare"
    patient_profiles ||--o{ medications : "suit"
    patient_profiles ||--o{ prescriptions : "scanne"
    patient_profiles ||--o{ health_measurements : "enregistre"
    patient_profiles ||--o{ consent_records : "accorde"

    prescriptions ||--o{ prescription_items : "contient"
    prescriptions }o--o| consent_records : "autorisée_par"
    prescriptions ||--o{ medications : "génère_après_validation"

    medications ||--o{ medication_schedules : "planifie"
    medication_schedules ||--o{ intake_logs : "trace"
    medications ||--o{ intake_logs : "historise"
```

### 5.2 Détail des tables locales (Drift chiffré)

| Table | Colonnes principales | Règles & extensibilité |
| :--- | :--- | :--- |
| `patient_profiles` | `id` (UUID PK), `display_name`, `birth_year` (nullable), `sex` (nullable), `language_code` (def. `'fr'`), `preferred_glucose_unit` (`g_l`, `mg_dl`, `mmol_l`), `emergency_contact_name`, `emergency_contact_phone`, `is_primary` (bool), `created_at`, `updated_at`, `deleted_at` | `is_primary` + `id` UUID préparent le multi-profils famille V2. |
| `patient_conditions` | `id` (UUID PK), `profile_id` (FK), `condition_code` (`diabetes`, `hypertension`, `sickle_cell`, `recurrent_malaria`, `other`), `custom_label`, `diagnosed_year`, `notes`, `created_at`, `updated_at` | Permet plusieurs pathologies chroniques par patient. |
| `medications` | `id` (UUID PK), `profile_id` (FK), `source_prescription_id` (FK nullable), `name`, `dci_or_generic`, `dosage_text`, `form` (`tablet`, `capsule`, `syrup`, `injection`, `drops`, `other`), `instructions`, `start_date`, `end_date` (nullable), `is_active` (bool), `private_notification` (bool def. `true`), `created_at`, `updated_at`, `deleted_at` | `private_notification` garantit un texte neutre sur écran verrouillé. |
| `medication_schedules` | `id` (UUID PK), `medication_id` (FK), `time_of_day_minutes` (int `0..1439`), `recurrence_type` (`daily`, `specific_weekdays`, `interval_days`), `weekdays_mask` (int bitmask), `interval_days` (int nullable), `dose_quantity_text`, `is_enabled` (bool), `created_at`, `updated_at` | Heure stockée en minutes locales (`0..1439`) → insensible aux décalages UTC, facilement ajustable par le patient. |
| `intake_logs` | `id` (UUID PK), `schedule_id` (FK), `medication_id` (FK), `profile_id` (FK), `scheduled_at` (ISO + timezone), `status` (`pending`, `taken`, `snoozed`, `missed`, `skipped`), `action_at` (nullable), `snoozed_until` (nullable), `note` (nullable), `created_at`, `updated_at` | Index sur `(profile_id, scheduled_at)` et unicité sur `(schedule_id, scheduled_at)`. |
| `prescriptions` | `id` (UUID PK), `profile_id` (FK), `encrypted_image_path` (nullable), `image_sha256`, `status` (`pending_offline`, `analyzing`, `extracted_pending_review`, `validated`, `failed`), `ai_summary` (nullable), `ai_disclaimer_text` (nullable), `ai_provider_label` (nullable), `consent_record_id` (FK nullable), `validated_at` (nullable), `created_at`, `updated_at`, `deleted_at` | Jamais convertie en rappels tant que `validated_at` est `NULL`. |
| `prescription_items` | `id` (UUID PK), `prescription_id` (FK), `extracted_name` (nullable), `extracted_dosage` (nullable), `extracted_frequency` (nullable), `extracted_duration` (nullable), `extracted_instructions` (nullable), `needs_verification_json` (liste des champs illisibles), `pedagogical_explanation` (nullable), `citations_json`, `validated_name` (nullable), `validated_dosage` (nullable), `validated_frequency` (nullable), `is_user_validated` (bool def. `false`), `converted_medication_id` (FK nullable) | Séparation stricte entre texte extrait par l'IA et valeurs corrigées/validées par le patient. |
| `health_measurements` | `id` (UUID PK), `profile_id` (FK), `type` (`blood_pressure`, `blood_glucose`, `symptom`), `measured_at`, `systolic_mmhg`, `diastolic_mmhg`, `pulse_bpm`, `glucose_value`, `glucose_unit` (`g_l`, `mg_dl`, `mmol_l`), `glucose_context` (`fasting`, `post_meal`, `random`), `symptom_code`, `symptom_label`, `symptom_severity` (`1..5`), `note`, `created_at`, `updated_at`, `deleted_at` | Index sur `(profile_id, type, measured_at DESC)` pour graphiques fluides sur téléphones d'entrée de gamme. |
| `consent_records` | `id` (UUID PK), `profile_id` (FK), `consent_type` (`prescription_ai_upload`), `consent_version`, `granted` (bool), `granted_at`, `revoked_at` (nullable), `synced_to_server` (bool) | Preuve locale traçable avant tout envoi d'ordonnance. |
| `medical_references` | `id` (PK), `category` (`alert_sign`, `medication_sheet`, `condition_guide`), `topic_code`, `locale` (def. `'fr'`), `title`, `body_markdown`, `source_name`, `source_url`, `source_date`, `content_version` | Contenu pédagogique strictement sourcé, embarqué en local pour usage hors ligne. |
| `poi_cache` | `id` (PK = `osm_type:osm_id`), `category` (`pharmacy`, `hospital`, `clinic`, `csps`, `health_center`), `name`, `latitude`, `longitude`, `address`, `phone`, `opening_hours_raw`, `bbox_key`, `cached_at`, `expires_at` | Aucun champ « de garde » actif en V1 sans source officielle datée. |

### 5.3 Stockage sécurisé hors base SQLite (`flutter_secure_storage`)
Uniquement des secrets et métadonnées de sécurité (jamais dans SQLite ni dans `SharedPreferences`) :
- `db_encryption_key_hex` (256 bits)
- `photo_encryption_key_b64` (256 bits)
- `pin_hash` + `pin_salt` + `pin_failed_attempts` + `pin_locked_until`
- `biometrics_enabled`
- `auth_access_token` + `auth_refresh_token` (uniquement si compte backend connecté)

### 5.4 Tables serveur (PostgreSQL — Backend FastAPI)
Principe de **minimisation stricte** : le serveur ne stocke par défaut que le nécessaire à l'authentification, au consentement et au suivi technique anonymisé des appels IA.

| Table PostgreSQL | Colonnes principales | Politique de confidentialité |
| :--- | :--- | :--- |
| `users` | `id` (UUID PK), `identifier` (email ou téléphone normalisé, unique), `password_hash` (Argon2id), `is_active`, `created_at`, `updated_at` | Compte optionnel (requis uniquement pour le scan IA). |
| `refresh_tokens` | `id` (UUID PK), `user_id` (FK), `token_hash` (SHA-256 unique), `family_id` (UUID), `expires_at`, `revoked_at`, `created_at` | Rotation + détection de réutilisation. |
| `user_consents` | `id` (UUID PK), `user_id` (FK), `consent_type`, `consent_version`, `granted_at`, `revoked_at` | Preuve serveur obligatoire avant appel IA. |
| `ai_analysis_audit` | `id` (UUID PK), `user_id` (FK), `consent_id` (FK), `provider_name`, `status` (`success`, `failed`), `latency_ms`, `created_at` | **Zéro image, zéro texte d'ordonnance, zéro donnée médicale stockée** (sauf décision explicite contraire en Question Ouverte n°2). |

---

## 6. Arborescence cible du projet

```text
projet-flutter/
├── docs/
│   ├── ARCHITECTURE.md                  # Ce document
│   └── decisions/                       # ADR au fil des phases (si décisions majeures)
├── app/                                 # Application Flutter (créée en Phase 1)
│   ├── pubspec.yaml
│   ├── l10n.yaml
│   ├── lib/
│   │   ├── main.dart
│   │   ├── app.dart
│   │   ├── l10n/
│   │   │   └── app_fr.arb               # Textes externalisés (prêt pour mos, dyu)
│   │   ├── core/
│   │   │   ├── config/                  # Env / constantes non secrètes
│   │   │   ├── database/                # AppDatabase Drift + setup sqlite3mc + DAOs
│   │   │   ├── errors/                  # Failures / Exceptions typées
│   │   │   ├── network/                 # Client Dio + intercepteur JWT + connectivité
│   │   │   ├── router/                  # GoRouter + garde verrouillage biométrique/PIN
│   │   │   ├── security/                # KeyManager, PinService, BiometricService, PhotoCipher
│   │   │   ├── services/                # NotificationsService, TimezoneService, OemBatteryHelper
│   │   │   ├── theme/                   # Thèmes clair/sombre, contrastes, typographie accessible
│   │   │   └── widgets/                 # États standard (loading/empty/error/offline/permission), boutons larges
│   │   └── features/
│   │       ├── lock/                    # Verrouillage biométrique + PIN de secours
│   │       │   ├── data/
│   │       │   ├── domain/
│   │       │   └── presentation/
│   │       ├── profile/                 # Profil patient & pathologies chroniques
│   │       │   ├── data/
│   │       │   ├── domain/
│   │       │   └── presentation/
│   │       ├── medications/             # Médicaments, rappels hors ligne, historique, guide batterie
│   │       │   ├── data/
│   │       │   ├── domain/
│   │       │   └── presentation/
│   │       ├── prescriptions/           # Scan, consentement, file hors ligne, relecture/correction, IA
│   │       │   ├── data/
│   │       │   ├── domain/
│   │       │   └── presentation/
│   │       ├── health_log/              # Tension, glycémie, symptômes, graphiques, repères sourcés
│   │       │   ├── data/
│   │       │   ├── domain/
│   │       │   └── presentation/
│   │       ├── care_map/                # Carte OSM, géolocalisation, cache POI Overpass
│   │       │   ├── data/
│   │       │   ├── domain/
│   │       │   └── presentation/
│   │       └── settings_export/         # Compte backend optionnel, export PDF/JSON, suppression totale
│   │           ├── data/
│   │           ├── domain/
│   │           └── presentation/
│   └── test/                            # Tests unitaires (calcul rappels, repositories, crypto, widgets)
└── backend/                             # API FastAPI (créée en Phase 4)
    ├── pyproject.toml
    ├── .env.example
    ├── alembic.ini
    ├── alembic/
    ├── app/
    │   ├── main.py
    │   ├── core/                        # Config, sécurité JWT/Argon2, DB session, logging sans PHI
    │   ├── models/                      # Modèles SQLAlchemy
    │   ├── schemas/                     # Schémas Pydantic v2
    │   ├── routers/                     # auth, consents, prescriptions, account, health
    │   └── services/
    │       └── ai/
    │           ├── interface.py         # PrescriptionAiProvider (ABC/Protocol)
    │           ├── fake_provider.py     # Faux service déterministe pour tests & démo
    │           └── remote_provider.py   # Adaptateur fournisseur IA configuré par .env
    └── tests/                           # Tests pytest (auth, consentement, analyse, suppression)
```

---

## 7. Analyse des risques et mesures d'atténuation

| ID | Catégorie | Risque | Gravité | Mesures d'atténuation |
| :--- | :--- | :--- | :--- | :--- |
| **R1** | Médical | **Hallucination ou erreur OCR de l'IA** sur une ordonnance manuscrite ou floue menant à une mauvaise prise. | Critique | Schéma IA imposant `null` + flag « À vérifier » dès incertitude ; relecture/correction obligatoire face à la photo ; aucun rappel créé automatiquement ; bandeau pédagogique + renvoi médecin/pharmacien. |
| **R2** | Médical | **Contenu médical non validé** (signes d'alerte ou fiches médicaments rédigés de mémoire). | Critique | Corpus strictement issu de sources publiques citées (OMS, LNME, guides Ministère de la Santé BF) avec auteur, lien et date dans `medical_references`. |
| **R3** | Rappels | **Rappels tués par l'économie de batterie OEM** (Tecno, Infinix, itel, Xiaomi) ou perdus après redémarrage/changement d'heure. | Critique | `ScheduledNotificationBootReceiver` + filtres `BOOT_COMPLETED`/`TIME_SET`/`TIMEZONE_CHANGED` ; gestion `SCHEDULE_EXACT_ALARM` + `POST_NOTIFICATIONS` ; réconciliation à chaque ouverture ; guide visuel pas à pas par marque ; tests obligatoires sur téléphones réels. |
| **R4** | Confidentialité | **Fuite de données de santé** via écran verrouillé, captures d'écran ou logs applicatifs. | Élevée | Notifications génériques par défaut (`NotificationVisibility.private`) ; `FLAG_SECURE` sur Android ; logger filtré interdisant tout champ santé côté mobile et backend ; chiffrement SQLite (`sqlite3mc`) + photos (AES-256-GCM). |
| **R5** | Chiffrement | **Perte définitive d'accès aux données** en cas d'oubli du PIN ou d'invalidation du Keystore Android (changement biométrie/restauration backup). | Élevée | Désactivation de `android:allowBackup` pour éviter la restauration d'une DB sans sa clé ; politique claire de réinitialisation en cas de PIN oublié (cf. Question Ouverte n°1) ; encouragement à l'export périodique. |
| **R6** | Technique | **Compatibilité des build hooks `sqlite3mc`** avec la version locale de Flutter/Dart ou l'ABI des Android anciens (32 bits `armeabi-v7a`). | Moyenne | Vérifier la version Flutter/Dart locale avant Phase 1 (Dart ≥ 3.10 requis) et tester le build APK sur architecture `armeabi-v7a` et `arm64-v8a` dès la Phase 1. |
| **R7** | Carte / Data | **Blocage OSM / Overpass (HTTP 429)** ou données cartographiques incomplètes hors Ouagadougou/Bobo-Dioulasso. | Moyenne | `User-Agent` unique, cache local POI + tuiles, recherche manuelle par zone (pas d'appel à chaque déplacement), message transparent si peu de résultats OSM, jamais d'étiquette « de garde » sans source fiable datée. |
| **R8** | Performance | **Lenteurs ou crashs mémoire (OOM)** sur smartphones Android d'entrée de gamme (2–3 Go RAM) lors du scan photo ou des graphiques. | Moyenne | Compression et redimensionnement immédiats des images (< 1600 px), pagination/fenêtrage des requêtes Drift pour les graphiques et historiques, tests sur appareil modeste. |
| **R9** | Données | **Envoi d'ordonnance sans consentement valide** ou non-suppression complète lors de la clôture du compte. | Élevée | Double garde (client + serveur) vérifiant le consentement avant analyse ; suppression transactionnelle côté PostgreSQL + purge complète (DB, fichiers `.enc`, clés Keystore, alarmes OS) côté mobile. |

---

## 8. Choix simples retenus par défaut (hors ambiguïtés santé/données)

Conformément à la méthode de travail, les choix techniques suivants (sans impact ambigu sur la sécurité médicale ni sur la gouvernance des données) sont retenus pour garder la V1 simple, fiable et testable :
1. **Identifiant technique Android / OSM User-Agent** : `bf.santefaso.app` (modifiable facilement en Phase 1 si vous préférez un autre identifiant).
2. **Version Android minimale (`minSdk`)** : API 24 (Android 7.0) et `targetSdk` 35 (Android 15), offrant un bon compromis entre compatibilité téléphones d'entrée de gamme au Burkina Faso et exigences modernes de sécurité (`flutter_secure_storage`, Keystore matériel, TLS 1.2+).
3. **Architecture de planification des rappels** : fenêtre glissante de **14 jours** recalculée à chaque ajout/édition/suppression de traitement, au lancement de l'app et après reboot/changement d'heure, avec un algorithme pur et déterministe couvert par tests unitaires.
4. **Unité de glycémie** : support natif de `g/L` (couramment utilisée au Burkina Faso / espace francophone), `mg/dL` et `mmol/L` (stockage normalisé en `mg/dL` en base + préférence d'affichage configurable, par défaut `g/L` ou `mg/dL` selon préférence).
5. **Format d'export V1** : génération d'un **PDF récapitulatif** (lisible par un soignant lors d'une consultation) + **JSON structuré** (portabilité complète des données).
6. **Backend PostgreSQL en développement** : configuration Docker Compose simple pour PostgreSQL + `.env.example` documenté, et tests backend exécutables en isolation.

---

## 9. Questions ouvertes (à valider avant la Phase 1)

Les points suivants touchent directement à la **santé**, aux **données personnelles** ou au **cadrage du projet** et nécessitent votre décision avant de coder :

1. **Oubli du code PIN (données locales chiffrées)** : En mode hors ligne sans compte, la clé de chiffrement vit uniquement sur l'appareil. Si le patient oublie son PIN et ne peut plus utiliser la biométrie, confirmez-vous le comportement le plus sûr : **aucune porte dérobée, seule une réinitialisation complète des données locales** (avec avertissement explicite lors de la création du PIN) ?
2. **Stockage des ordonnances côté serveur** : Après analyse IA d'une photo d'ordonnance par le backend, confirmez-vous la politique **zéro stockage serveur de la photo et du texte médical** (traitement en mémoire uniquement, puis suppression immédiate après retour HTTP vers le téléphone ; seul l'historique technique anonymisé + la preuve de consentement restent dans PostgreSQL) ?
3. **Synchronisation vs 100 % local en V1** : Confirmez-vous qu'en V1 le compte backend (JWT) sert uniquement à **l'authentification pour le scan/explication IA** et la gestion du consentement/suppression serveur, tandis que le profil, les rappels et le carnet restent **100 % locaux et chiffrés** sur le téléphone (sauvegarde/partage par export manuel en V1, synchronisation cloud réservée à la V2) ?
4. **Fournisseur d'IA cible (Phase 4)** : Quel fournisseur envisagez-vous derrière l'interface `PrescriptionAiProvider` pour la démo réelle (ex. Gemini API, OpenAI, Mistral, ou modèle auto-hébergé) ? Cette information détermine le texte exact du **consentement explicite** présenté au patient (pays/prestataire destinataire de l'image).
5. **Corpus médical sourcé & unités au Burkina Faso** :
   - Pour les fiches médicaments et signes d'alerte, préférez-vous que nous préparions en V1 un **petit jeu de fiches pédagogiques sourcées OMS / Ministère de la Santé BF** (avec mention explicite de la source et de la date, à faire relire par votre équipe/encadrant), ou limiter la V1 à des **liens/repères généraux OMS + orientation vers le médecin/CSPS** ?
   - Pour la glycémie dans le carnet, souhaitez-vous afficher par défaut en **`g/L`** (usage courant dans les laboratoires francophones au Burkina Faso), en **`mg/dL`**, ou en **`mmol/L`** (avec possibilité de changer dans les paramètres) ?
6. **Environnement local & dossier de cadrage** : Disposez-vous d'un dossier de cadrage existant à ajouter dans `docs/`, et quelle version de Flutter/Dart est installée sur votre poste (`flutter --version`) afin de confirmer dès maintenant la compatibilité Dart ≥ 3.10 pour `sqlite3mc` ?

---

## 10. Feuille de route des phases suivantes

| Phase | Contenu principal | Critères de validation |
| :--- | :--- | :--- |
| **Phase 1** | Squelette `app/`, thèmes clair/sombre accessibles, i18n ARB (`fr`), `go_router`, base Drift chiffrée (`sqlite3mc` + `flutter_secure_storage`), verrouillage biométrie + PIN, profil patient local. | `flutter analyze` à 0 erreur, tests repositories/crypto/PIN passants, test sur Android réel (verrouillage + persistance chiffrée). |
| **Phase 2** | Médicaments, plannings modifiables, moteur de rappels hors ligne (permissions Android, reboot/heure/fuseau, notifications discrètes), historique (`pris`/`reporté`/`oublié`), guide batterie OEM. | Tests unitaires du calcul des rappels et transitions d'état, tests sur Android réel (écran verrouillé, redémarrage, mode avion). |
| **Phase 3** | Carnet de suivi (tension, glycémie, symptômes), historique filtrable, graphiques, repères pédagogiques sourcés. | Tests repositories & validations métier, test sur Android réel hors ligne. |
| **Phase 4** | Backend `backend/` (FastAPI, PostgreSQL, JWT + refresh, OpenAPI, consentement, `PrescriptionAiProvider` + `FakePrescriptionAiProvider`), flux mobile scan/compression/file chiffrée hors ligne/consentement/comparaison photo vs texte/validation obligatoire. | `pytest` + `flutter test` + `flutter analyze`, test end-to-end avec faux service IA puis adaptateur réel. |
| **Phase 5** | Carte `flutter_map` + OSM, géolocalisation, requêtes Overpass throttlées et mises en cache, recherche CSPS/hôpitaux/pharmacies sans faux statut « de garde ». | Tests cache/parser POI, test sur Android réel (permission accordée/refusée, hors ligne). |
| **Phase 6** | Export PDF/JSON, suppression totale (appareil + serveur), audit accessibilité (grandes polices, contrastes, TalkBack), finitions, build APK de démonstration. | Tests complets, `flutter analyze`, vérification APK sur Android réel d'entrée de gamme. |
