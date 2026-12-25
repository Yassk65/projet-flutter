# SANTÉ+ FASO — Rapport de tests

Exécution du 25/12/2026, après la refonte « Lumière du jour », branche `jordy`, Flutter 3.50.4 / Dart 3.14.4, Windows 11.

## 1. Synthèse

| Niveau | Tests | Résultat |
|---|---|---|
| Analyse statique (`flutter analyze`) | — | ✅ Aucun problème |
| Unitaires et repositories (Flutter) | 39 | ✅ 39 réussis |
| Contraste des thèmes et du ciel | 5 | ✅ 5 réussis |
| Widgets | 32 | ✅ 32 réussis |
| Parcours complet, exécuté sur PC | 1 | ✅ Réussi |
| Parcours complet sur appareil (`integration_test`) | 1 | ⏳ Écrit, à exécuter |
| Backend (`pytest`) | 4 | ✅ 4 réussis |
| Compilation APK release | — | ✅ 76,6 Mo, signature de démonstration (clé debug) |
| Tests manuels | 20 | ⏳ À exécuter |

## 2. Stratégie

- **Unitaires :** règles où une erreur a des conséquences (rappels, plausibilité des mesures, PIN, chiffrement), dépôts de données et lecture du JSON.
- **Widgets :** la vraie application est lancée avec une base en mémoire et des services simulés, pour vérifier les écrans et les cas limites.
- **Intégration :** un parcours utilisateur complet.
- **Manuels :** ce qu'un test automatique ne prouve pas ici, comme les notifications réelles, la caméra, le GPS et la batterie.

**Hors périmètre :** iOS (pas de Mac), appel réel à Gemini (pas de clé), charge du serveur.

Les tests n'utilisent jamais le réseau : l'API, Overpass, le GPS et les notifications sont simulés.

## 3. Tests automatisés

### 3.1 Unitaires et repositories

| Fichier (`app/test/`) | Tests | Ce qui est vérifié |
|---|---|---|
| `step1_security_and_profile_test.dart` | 5 | PIN et délai après 5 échecs, photos AES-256-GCM, base chiffrée sur disque, profil, conversions de glycémie |
| `step2_medications_and_reminders_test.dart` | 9 | Calcul des prises, passage à « Oublié », pas de faux oubli à la saisie, report, dépôt des médicaments |
| `step3_health_log_test.dart` | 4 | Refus des valeurs impossibles, normalisation, dépôt du carnet |
| `step4_prescriptions_and_consent_test.dart` | 2 | Consentement, aucun rappel créé avant validation humaine |
| `step5_care_map_test.dart` | 5 | Lecture du JSON Overpass, cache hors ligne, serveurs saturés, réseau coupé, réponse incomplète |
| `step6_export_and_wipe_test.dart` | 1 | Export JSON sans secret, PDF valide |
| `theme_contraste_test.dart` | 5 | Contraste d'au moins 4,5:1 (clair, sombre) et 7:1 (plein soleil) ; texte sur le ciel à chaque heure |
| `backend_api_client_test.dart` | 13 | Lecture du JSON de l'API, session, jeton expiré, erreurs 401 à 504, réseau coupé |

### 3.2 Widgets

| Fichier (`app/test/widgets/`) | Tests | Ce qui est vérifié |
|---|---|---|
| `ecrans_affichage_test.dart` | 8 | 15 écrans parcourus en entier sans débordement en 360×640, 320×568, 740×360 et 1024×768 ; navigation adaptative ; thèmes clair et sombre |
| `cas_limites_test.dart` | 9 | Mauvais PIN, tension impossible, carte hors ligne, vide, permission refusée, GPS désactivé, serveur injoignable |
| `ergonomie_test.dart` | 6 | Mode plein soleil, annulation d'une prise, forme obligatoire après un scan, délais écrits, prises simultanées, axe du graphique |
| `texte_agrandi_test.dart` | 3 | 18 écrans remplis de données, texte à 200 %, en 320×568, 360×800 et 740×360 : rien n'est coupé |
| `accessibilite_test.dart` | 6 | Mêmes écrans et verrouillage, dans les 3 thèmes et à 4 heures du jour : cibles d'au moins 48 dp, étiquettes pour TalkBack, contraste affiché (sauf sur le fond de carte ; la barre du bas est vérifiée par calcul) |

`tool/captures_test.dart` n'est pas un test : il génère les images de `docs/captures/`.

Essai réel du 24/12/2026, depuis le PC : le client de l'app a reçu 173 lieux autour de Ouagadougou (rayon de 6 km).

### 3.3 Parcours complet

`parcours_utilisateur_test.dart` : premier lancement → refus sans accord médical → PIN → profil → ajout d'un médicament → prise du jour → tension 130/82 → pharmacie dans la liste de la carte. Il vérifie aussi que des rappels sont programmés.

Le même scénario existe dans `integration_test/` pour un appareil Android. Même sur appareil, la base est en mémoire et les services sont simulés : le matériel réel est couvert par les tests manuels.

### 3.4 Backend

`backend/tests/test_api.py` : clés étrangères et mode WAL, cycle d'authentification avec détection de réutilisation d'un jeton, consentement obligatoire et révocation, validation des images et erreurs de l'IA.

## 4. Bugs trouvés et corrigés

| N° | Problème | Correction | Test de non-régression |
|---|---|---|---|
| B1 | Débordement de 13 px dans le Carnet en paysage pendant le chargement | Vue de chargement défilante | Affichage 740×360 |
| B2 | Exception « multiple heroes » : deux boutons flottants de même identifiant | `heroTag` distincts | Affichage, tous formats |
| B3 | « Position GPS indisponible » affiché à tort si le GPS est utilisé pendant le premier chargement de la carte | Recentrage ignoré tant que la carte n'est pas affichée | Oui, dédié |
| B4 | Erreur 422 du serveur : exception de type au lieu d'un message | Lecture sûre du champ `detail` | Oui, dédié |
| B5 | Langue française non déclarée pour les composants Cupertino | Délégués de langue complets | Tous les tests de widgets |
| B6 | Lignes de titre rigides, susceptibles de déborder avec une grande taille de texte | Passage à la ligne automatique | Affichage |
| B7 | Forme « Comprimé » enregistrée pour tout médicament scanné | Choix obligatoire à la validation | Oui, dédié |
| B8 | Un horaire déjà passé au moment de la saisie comptait comme « Oublié » | Prise ignorée si le rappel n'existait pas encore ; prochaine prise annoncée | Oui, dédié |
| B9 | PIN de moins de 4 chiffres ignoré sans message | Message sous le champ | Non |
| B10 | Aucun lieu sur la carte quand le serveur Overpass est saturé (constaté sur téléphone) | Trois serveurs essayés à tour de rôle, avec pauses, et bouton « Réessayer » | Oui, dédié |
| B11 | Liste limitée à 120 lieux : 53 sur 173 manquaient à Ouagadougou | Limite portée à 600 | Essai réel |
| B12 | « 0 lieu (enregistrés) » et « Aucun lieu trouvé » affichés après un échec réseau | « Lieux non chargés » | Oui, dédié |
| B13 | Glycémie écrite avec un point (« 1.15 g/L ») | Virgule partout, export compris | Oui, dédié |

Les tests dédiés à B3 et B4 échouent sur l'ancienne version et réussissent après correction.

## 5. Tests manuels

**À remplir par la personne qui exécute le test. Ne rien cocher sans l'avoir fait.**

Testeur : ____________  Date : ____________  Appareil et version Android : ____________

| N° | Scénario | Résultat attendu | Résultat obtenu | Statut |
|---|---|---|---|---|
| M1 | Premier lancement : mention médicale, PIN, profil | Arrivée sur « Aujourd'hui » | | ⏳ |
| M2 | Prise prévue 2 min plus tard, mode avion, écran verrouillé | Notification reçue, sans nom de médicament | | ⏳ |
| M3 | « Reporter » de 10 min | Nouveau rappel 10 min plus tard | | ⏳ |
| M4 | Redémarrer le téléphone avant une prise | Le rappel arrive sans ouvrir l'app | | ⏳ |
| M5 | Refuser les notifications | Bandeau d'alerte et bouton « Autoriser » | | ⏳ |
| M6 | 5 PIN erronés | Attente de 30 s imposée | | ⏳ |
| M7 | Déverrouillage par empreinte | Ouverture de l'app | | ⏳ |
| M8 | Tension 130/82, puis 70/120 | Première acceptée, seconde refusée | | ⏳ |
| M9 | Carte avec réseau, GPS autorisé | Lieux proches affichés | | ⏳ |
| M10 | Refuser la localisation | Explication et choix d'une ville | | ⏳ |
| M11 | Carte déjà chargée, puis mode avion | Lieux en cache et message hors ligne | | ⏳ |
| M12 | Photo d'une ordonnance fictive, sans réseau | Photo gardée « En attente » | | ⏳ |
| M13 | Backend démarré : compte, consentement, analyse, validation | Rappel créé seulement après validation | | ⏳ |
| M14 | Arrêter le backend, relancer une analyse | Message d'erreur clair, photo conservée | | ⏳ |
| M15 | Export PDF | PDF lisible, accents corrects | | ⏳ |
| M16 | Supprimer toutes les données | Retour au premier lancement | | ⏳ |
| M17 | Dehors, au soleil : toucher l'icône soleil de l'accueil | Écran au maximum de luminosité, prochaine prise lisible à bout de bras | | ⏳ |
| M18 | Réglages Android : police et affichage au maximum | Tout reste lisible, rien n'est coupé | | ⏳ |
| M19 | TalkBack activé : valider une prise | Chaque bouton est annoncé, la prise est validée | | ⏳ |
| M20 | Toucher « Pris », puis « Annuler » | La prise redevient à prendre | | ⏳ |

## 6. Appareils et versions d'OS

| Appareil | Android | Type | Résultat |
|---|---|---|---|
| `sdk gphone64 x86_64` (Medium Phone) | API 36.1 | Émulateur | Application compilée et installée ; tests manuels à faire |
| À compléter | | Téléphone réel | ⏳ |
| À compléter | | Autre version d'Android | ⏳ |

## 7. Reproduire les tests

Depuis `app/` :

```powershell
flutter analyze
flutter test
```

Sur appareil (**efface les données locales de l'app** sur cet appareil) :

```powershell
flutter test integration_test -d emulator-5554
```

Depuis `backend/` :

```powershell
.venv\Scripts\python.exe -m pytest -v
```
