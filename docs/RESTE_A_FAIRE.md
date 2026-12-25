# SANTÉ+ FASO (V1) — État réel, tests à faire sur téléphone et reste à faire

Ce document fait un point honnête sur ce qui a été **exécuté et vérifié automatiquement**, ce qui **n'a pas encore été exécuté sur matériel réel**, les **limites connues** et le **protocole de test sur téléphone Android physique**.

---

## 1. Ce qui fonctionne et a été exécuté / testé automatiquement

### Application Flutter (`app/`)
- **`flutter analyze`** : **0 erreur, 0 warning, 0 info** (exécuté sur Flutter `3.50.4` / Dart `3.14.4`).
- **`flutter test`** : **77 tests passés** (unitaires, repositories, contraste, widgets, accessibilité et parcours complet). Détail dans [RAPPORT_TESTS.md](RAPPORT_TESTS.md). Les tests unitaires et repositories couvrent notamment :
  - **Code PIN (`PinService`)** : validation format 4–6 chiffres, hash PBKDF2-HMAC-SHA256 salé, vérification en temps constant, verrouillage progressif après 5 échecs (30 s, 60 s, 120 s, 300 s, 600 s), refus même du bon PIN pendant le délai.
  - **Chiffrement des photos (`PhotoCipher` & `KeyManager`)** : AES-256-GCM 256 bits, absence de texte en clair, rejet d'une image altérée.
  - **Base Drift chiffrée sur disque (`sqlite3mc`)** : écriture d'un vrai fichier chiffré via `PRAGMA hexkey`, vérification que l'en-tête n'est pas `SQLite format 3` et qu'aucun nom patient n'apparaît en clair, rejet (`SqliteException`) à l'ouverture avec une mauvaise clé, réouverture normale avec la bonne clé.
  - **Profil & conversions glycémie (`DriftProfileRepository`)** : CRUD profil + pathologies, préférences (`g/L` par défaut, `mg/dL`, `mmol/L`, thème, verrouillage auto, délai avant « Oublié »), chargement des liens officiels OMS (sans fiche rédigée de mémoire).
  - **Moteur de rappels (`ReminderCalculator` & `DriftMedicationRepository`)** : occurrences quotidiennes, certains jours de la semaine (bitmask), tous les N jours, respect `startDate`/`endDate` et médicaments arrêtés, passage automatique `pending`/`snoozed` → `missed` après délai configurable (2 h par défaut, tenant compte de `snoozedUntil`), actions `Pris`, `Reporter`, `Non pris`, synchronisation des payloads de notifications.
  - **Carnet de suivi (`HealthLogValidator` & `DriftHealthLogRepository`)** : contrôle des valeurs physiquement impossibles sans diagnostic, normalisation de la glycémie en `mg/dL`, filtres par type, suppression.
  - **Scan & consentement (`DriftPrescriptionRepository`)** : texte de consentement nommant le fournisseur actif et l'envoi à l'étranger sans promettre zéro conservation externe, sauvegarde chiffrée hors ligne, refus sans consentement, fréquence ambiguë vidant systématiquement les horaires proposés, **aucun médicament/rappel créé avant validation explicite du patient**.
  - **Carte (`HttpOverpassClient` & `DriftCareMapRepository`)** : parsing OSM pharmacies / centres de santé sans statut « de garde », cache Drift avec TTL, repli automatique sur le cache en cas d'échec réseau / mode hors ligne.
  - **Export (`PatientDataExporter`)** : génération JSON complet (sans PIN, sans clés de chiffrement) et PDF valide (`%PDF-...`).
- **Build Android Release (`flutter build apk --release`)** : **compilé avec succès** (`app/build/app/outputs/flutter-apk/app-release.apk`, 76,6 Mo fat APK multi-ABI, `minSdk 24`, `targetSdk 36`, `compileSdk 37`, avec `sqlite3mc`).

### Backend FastAPI (`backend/`)
- **`ruff check app tests`** : **0 erreur**.
- **Migration Alembic SQLite (`alembic upgrade head`)** : **exécutée avec succès** (`0001_initial`, `render_as_batch=True`).
- **`pytest -v`** : **4 suites de tests d'intégration passées** :
  - Activation effective de `PRAGMA foreign_keys=ON` et `PRAGMA journal_mode=WAL` sur SQLite (`aiosqlite`).
  - Cycle auth complet (`register`, `login`, `refresh` avec rotation + détection de réutilisation révoquant toute la famille de sessions, `logout`).
  - Consentement obligatoire (`403` sans consentement actif, `200` après accord, `403` après révocation), vérification binaire qu'aucune image ni nom de médicament n'est présent dans le fichier `.db`, et suppression totale via `DELETE /api/v1/account`.
  - Validation des images (magic bytes JPEG/PNG/WebP, MIME), erreur `502` sur sortie IA invalide (jamais de résultat deviné), timeout IA `504`, vidage forcé des horaires sur fréquence ambiguë.

---

## 2. Ce qui n'a PAS encore été exécuté / testé

1. **Exécution interactive sur un téléphone Android physique ou émulateur** : tous les écrans, permissions système Android, biométrie matérielle, caméra/galerie, notifications OS réelles, carte interactive OSM et partage PDF/JSON n'ont pas été lancés sur un terminal physique dans cette session.
2. **Appel réseau réel vers Google Gemini (`AI_PROVIDER=gemini`)** : l'adaptateur `GeminiPrescriptionAiProvider` (SDK `google-genai`, `types.Part.from_bytes`, `response_schema`) est implémenté mais n'a pas été exécuté contre une vraie clé `AI_API_KEY`.
3. **Appel réseau réel vers Overpass API et tuiles OpenStreetMap depuis l'app**  : le client Overpass a été essayé en réel depuis le PC (173 lieux à Ouagadougou), et les tuiles s'affichent sur téléphone. L'affichage des lieux sur téléphone reste à confirmer.
4. **Build iOS (Xcode / macOS)** : `Info.plist` est préparé en français, mais le projet n'a pas été compilé sur macOS/iOS.
5. **Lisibilité en plein soleil et lecture avec TalkBack** : contrastes, étiquettes et tailles de cibles sont testés automatiquement, mais personne n'a encore essayé l'app dehors ni avec TalkBack. Le test d'utilisabilité proposé dans [DESIGN_UX.md](DESIGN_UX.md) reste à faire.
6. **Serveur `uvicorn` lancé en conditions réseau réelles avec un téléphone sur Wi-Fi local**.

---

## 3. Bugs connus et limites à connaître

1. **Accents dans le PDF exporté (`dart_pdf`)** : la police standard `Helvetica` intégrée à `pdf` émet un avertissement `Helvetica has no Unicode support` sur certains caractères accentués (`é, è, ê, à, ï`). Le PDF se génère et s'ouvre correctement, mais embarquer une police TTF légère (ex. `NotoSans-Regular.ttf` / `NotoSans-Bold.ttf` en asset) garantira un rendu typographique parfait des accents français (et plus tard du mooré/dioula).
2. **Taille de l'APK universel (76,6 Mo)** : l'APK release universel embarque les binaires natifs de toutes les architectures (`arm64-v8a`, `armeabi-v7a`, `x86_64`). Utiliser `flutter build apk --release --split-per-abi` pour distribuer des APK beaucoup plus légers sur des téléphones d'entrée de gamme.
3. **Signature de l'APK** : sans fichier `app/android/key.properties`, l'APK release est signé avec la clé `debug`. Un keystore dédié est obligatoire avant toute distribution (voir [NOTICE_DEPLOIEMENT.md](NOTICE_DEPLOIEMENT.md)).
4. **Avertissement Gradle sur `flutter_image_compress_common`** : le plugin applique encore le Kotlin Gradle Plugin classique (warning Flutter 3.50, sans blocage aujourd'hui ; à surveiller lors des mises à jour du plugin).
5. **Rate limiter backend en mémoire** : le limiteur de requêtes (`SlidingWindowRateLimiter`) convient à un déploiement mono-processus SQLite ; si plusieurs workers uvicorn sont lancés, un stockage partagé serait nécessaire.
6. **Bouton « Lire et donner mon accord » hors ligne sur Consentements** : l'octroi d'un consentement depuis `Mon espace → Consentements` requiert de joindre `/api/v1/health` pour lire le nom exact du fournisseur IA actif (choix de sécurité volontaire pour ne jamais consentir à l'aveugle).
7. **Couverture OpenStreetMap au Burkina Faso** : hors Ouagadougou et Bobo-Dioulasso, certaines pharmacies ou CSPS peuvent manquer dans OSM ; l'interface affiche un message explicite en cas de zone vide.
8. **Changement de code PIN depuis `Mon espace`** : en V1, le PIN est créé au premier lancement (et réinitialisable uniquement via effacement total en cas d'oubli). Un écran dédié « Changer mon code PIN (en connaissant l'ancien) » peut être ajouté en amélioration V1.1.

---

## 4. Liste des tests obligatoires à faire sur un téléphone Android réel

### A. Installation, sécurité et verrouillage
- [ ] Installer l'APK sur un téléphone Android physique (idéalement entrée de gamme, Android 10–15).
- [ ] Parcourir le premier lancement : mention légale obligatoire, création du PIN (vérifier l'avertissement sans porte dérobée), biométrie, profil, explication notifications.
- [ ] Sur l'APK **release**, vérifier que les captures d'écran et vidéo **fonctionnent** (`FLAG_SECURE` retiré ; décider s'il faut le remettre avant une diffusion publique).
- [ ] Mettre l'app en arrière-plan au-delà du délai choisi (`Verrouillage automatique`) puis revenir : vérifier que l'écran de verrouillage s'affiche.
- [ ] Saisir 5 fois un mauvais PIN : vérifier l'apparition du compte à rebours de 30 secondes et le blocage pendant le délai.
- [ ] Tester « Code PIN oublié ? » : vérifier la **double confirmation** puis la suppression complète et le retour au premier lancement.

### B. Rappels hors ligne (CRITIQUE — à tester en conditions réelles)
- [ ] **Mode avion complet** (Wi-Fi et data coupés) : créer un médicament avec une prise dans 2 minutes, verrouiller le téléphone.
- [ ] **Écran verrouillé** : vérifier à la réception de la notification qu'**aucun nom de médicament, aucun dosage ni aucune pathologie n'apparaît** sur l'écran verrouillé (texte générique uniquement).
- [ ] **Reporter (10 / 30 / 60 min)** : reporter une prise de 10 min et vérifier qu'une nouvelle notification discrète arrive à l'heure reportée.
- [ ] **Passage automatique à « Oublié »** : régler le délai avant « Oublié » sur `1 h`, laisser passer une prise sans répondre, fermer puis rouvrir l'application → vérifier le statut « Oublié » et la présence du message rappelant de ne jamais doubler la dose.
- [ ] **Redémarrage complet du téléphone** : programmer une prise dans 10 minutes, éteindre et rallumer le téléphone, ne pas ouvrir l'app → vérifier que le rappel sonne bien grâce à `ScheduledNotificationBootReceiver`.
- [ ] **Changement manuel d'heure / fuseau horaire** : modifier le fuseau dans les paramètres Android, rouvrir l'application → vérifier le recalcul cohérent des horaires.
- [ ] **Économie de batterie OEM** : tester en particulier sur **Tecno, Infinix, itel (HiOS / XOS)** ou **Xiaomi (MIUI / HyperOS)** : vérifier le déclenchement après 30+ min d'écran éteint, puis suivre l'écran `Aide batterie` et tester le bouton `Notification test`.

### C. Carnet de suivi (hors ligne)
- [ ] En mode avion, saisir tension (ex. `130/82`, pouls `74`), glycémie en `g/L` (ex. `1.10`) et symptôme gravité `3/5`.
- [ ] Vérifier le rejet d'une tension impossible (ex. systolique `70` / diastolique `120`) et d'une glycémie impossible (`50 g/L`).
- [ ] Changer l'unité dans `Mon espace → Préférences` (`g/L` → `mg/dL` → `mmol/L`) et vérifier la conversion immédiate de l'historique et du graphique (`1.10 g/L` = `110 mg/dL` ≈ `6.1 mmol/L`).

### D. Backend + Scan d'ordonnance
- [ ] Démarrer le backend (`AI_PROVIDER=fake`), lancer l'app en debug avec `--dart-define=API_URL=http://<IP_PC>:8000`.
- [ ] **Scan hors ligne** : couper le réseau, prendre une photo d'ordonnance → vérifier qu'elle apparaît « En attente hors ligne ».
- [ ] Rétablir le réseau, créer un compte dans `Mon espace → Compte`, lancer l'analyse :
  - Vérifier l'affichage du **dialogue de consentement** nommant le fournisseur actif.
  - Refuser d'abord → vérifier qu'aucun envoi n'a lieu.
  - Accepter → vérifier l'écran de relecture avec **photo zoomable**, badge **« IA — Non vérifiée »**, champs illisibles marqués **« À vérifier »**, et **horaires vides** sur le médicament ambigu.
  - Vérifier qu'aucun rappel n'est apparu dans `Aujourd'hui` avant d'appuyer sur « J'ai vérifié — Créer le rappel ».
- [ ] Optionnel : tester avec `AI_PROVIDER=gemini` et une vraie clé `AI_API_KEY` sur une ordonnance manuscrite de test (fictive, sans vraies données patient) et vérifier que le texte de consentement mentionne Google Gemini et le transfert à l'étranger.

### E. Carte, export et suppression totale
- [ ] **Carte** : refuser la permission GPS → vérifier l'écran d'explication + la recherche par ville (ex. Ouagadougou, Bobo-Dioulasso). Accorder ensuite la permission → tester `Ma position`, les filtres, le basculement Carte/Liste, `Appeler` et `Itinéraire`, puis passer en mode avion et vérifier l'affichage du cache local. Vérifier qu'aucune mention « de garde » n'apparaît.
- [ ] **Export PDF & JSON** : générer et partager les deux fichiers ; ouvrir le PDF et vérifier la lisibilité.
- [ ] **Suppression totale** : connecté au backend, lancer `Supprimer toutes mes données (appareil + serveur)` → vérifier la double confirmation, la suppression du compte côté backend (tentative de login échoue) et le retour complet au premier lancement.
