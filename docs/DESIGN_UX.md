# SANTÉ+ FASO — Conception UI/UX

Document de conception de l'interface, fondé sur le cours « Interfaces utilisateurs et expérience UI/UX » (2iE, S7).

Les images viennent des vrais écrans de l'app, avec des données fictives. Elles sont générées par `flutter test tool/captures_test.dart --update-goldens` : ce ne sont pas des photos d'un téléphone.

| Clair | Plein soleil | Sombre |
|---|---|---|
| ![Aujourd'hui, thème clair](captures/aujourdhui.png) | ![Aujourd'hui, plein soleil](captures/aujourdhui_soleil.png) | ![Aujourd'hui, thème sombre](captures/aujourdhui_sombre.png) |

## 1. Contexte d'usage

L'ISO 9241-11 mesure l'utilisabilité dans un **contexte** donné. Le nôtre impose des contraintes fortes :

| Contrainte | Réponse dans l'interface |
|---|---|
| Lecture dehors, en plein soleil | Fond blanc, mode « Plein soleil » accessible en une touche depuis l'accueil |
| Connexion absente ou lente | Rappels, carnet et photo utilisables hors ligne ; état du serveur affiché avant de se connecter |
| Téléphone d'entrée de gamme, petit écran | Vérifié dès 320 dp de large ; police et dessins inclus dans l'app, rien à télécharger |
| Vue fatiguée, doigts peu précis | Texte de 17 par défaut, agrandissement à 200 %, cibles d'au moins 48 dp |
| Peu d'habitude de la lecture ou des applications | Mots courants, icône toujours accompagnée d'un texte, une seule action principale |

### Personas

> **Hypothèses de travail.** Ces profils n'ont pas été établis par des entretiens. Ils sont à confirmer avec de vrais utilisateurs (section 7).

- **Awa, 58 ans, hypertendue et diabétique**, vend au marché. Elle consulte son téléphone dehors, d'une main, sans ses lunettes. Besoin : savoir quoi prendre, tout de suite.
- **Issa, 24 ans, aidant**, gère le traitement de sa mère. Besoin : saisir une ordonnance sans se tromper et montrer un carnet clair au médecin.

### Exigences vérifiables

| Exigence | Priorité (MoSCoW) | Vérification |
|---|---|---|
| Le texte reste lisible en plein soleil : contraste ≥ 7:1 dans ce mode | Must | Test automatique ; essai dehors à faire |
| Répondre à une prise en une touche depuis l'accueil | Must | Test automatique |
| Toute réponse donnée par erreur peut être annulée | Must | Test automatique |
| Rien n'est coupé avec un texte à 200 % | Must | Test automatique, 3 formats d'écran |
| Aucune information portée par la couleur seule | Must | Revue des écrans |
| Les commandes sont annoncées par TalkBack | Should | Étiquettes testées ; essai réel à faire |

## 2. Principes appliqués

| Principe du cours | Application concrète |
|---|---|
| **Hiérarchie, une action principale par écran** | L'heure de la prochaine prise est l'élément le plus gros ; « Pris » est le seul bouton plein |
| **Fitts** | Bouton « Pris » sur toute la largeur ; « Enregistrer » en grand à la fin du formulaire |
| **Hick** | Carte de médicament : « Modifier » visible, le reste dans « Autres actions » |
| **Miller, proximité** | Formulaires et réglages découpés en groupes titrés |
| **Jakob** | Barre de 5 destinations en bas, rail latéral sur grand écran |
| **Visibilité de l'état** (Nielsen 1) | Bande du jour, « dans 12 min », étapes du scan, serveur joignable ou non |
| **Langage de l'utilisateur** (Nielsen 2) | « Le plus grand chiffre du tensiomètre » à côté de « Systolique » |
| **Contrôle et liberté** (Nielsen 3) | « Annuler » après chaque réponse ; confirmation réservée aux suppressions |
| **Prévention des erreurs** (Nielsen 5) | Forme du médicament à choisir soi-même, jours écrits « Mar », « Mer » |
| **Reconnaître plutôt que se rappeler** (Nielsen 6) | Forme du médicament choisie sur des dessins ; choix visibles sous forme de puces au lieu de menus déroulants |
| **Signaler et récupérer** (Nielsen 9) | L'erreur dit quoi faire, au plus près du champ ou du bouton |
| **Jamais la couleur seule** (WCAG 1.4.1) | Icône + texte par état, courbe pointillée à points carrés, repères de carte carré « + » et rond « H » |

## 3. Système de design

### Fondations (`app/lib/core/theme/app_theme.dart`)

Le design s'appelle **« Comme à la maison »** : l'app doit être un endroit sûr, familial et soignant. Il remplace « Lumière du jour », dont il garde le ciel qui suit l'heure du téléphone (matin, midi, soir, nuit).

- **La même famille et la même soignante** accompagnent le patient d'un écran à l'autre. Elles sont dessinées pour l'app (sources et script : `docs/maquettes/illustrations`) et embarquées : rien à télécharger.
- Les illustrations sont décoratives : ignorées par TalkBack, et retirées quand le texte est agrandi ou sur un écran très bas.
- Les encouragements ne reprochent jamais un oubli ; la consigne « ne doublez jamais la dose » reste affichée.

| Ouverture | Bienvenue | Verrouillage |
|---|---|---|
| ![Ouverture animée](captures/ouverture_4.png) | ![Pages de bienvenue](captures/premier_lancement.png) | ![Verrouillage](captures/verrouillage.png) |

**Ouverture animée** (`splash_screen.dart`, 2,8 s, au démarrage seulement) : le logo bat comme un cœur sur le vert de l'écran de lancement Android, le vert se referme en médaillon, la famille arrive. Une touche suffit pour passer. Si le téléphone demande moins d'animations, une image fixe reste 0,7 s.

| Midi | Nuit | Texte à 200 % |
|---|---|---|
| ![Aujourd'hui à midi](captures/aujourdhui.png) | ![Aujourd'hui la nuit](captures/aujourdhui_nuit.png) | ![Texte à 200 %](captures/aujourdhui_texte_200.png) |

- **Vert de soin profond** : action. **Vert feuille** : « Pris » et réussite, toujours avec une coche et un mot. **Ocre** : attention. **Rouge** : erreur, oubli, suppression.
- **Corail, soleil, menthe, lilas, ciel** : repères de rubrique, jamais seuls porteurs d'une information.
- Les pharmacies sont en vert sur la carte, par convention : la croix et la forme carrée évitent la confusion.
- Police **Outfit** (licence libre SIL OFL, incluse dans l'app). Texte de 15 minimum, 13 seulement pour la barre de navigation et les axes du graphique.
- Un dessin par forme de médicament. Il montre la forme, **jamais l'aspect réel du produit** : le nom et le dosage sont toujours écrits à côté.

Contrastes calculés (minimum exigé : 4,5 en clair et sombre, 7 en plein soleil) :

| Couple | Clair | Sombre | Plein soleil |
|---|---|---|---|
| Texte sur la page | 14,2 | 16,0 | 21,0 |
| Texte secondaire sur une carte | 6,6 | 8,9 | 21,0 |
| Bouton principal | 6,9 | 9,0 | 10,2 |
| Message d'attention | 7,7 | 9,1 | 11,5 |
| Message d'erreur | 6,3 | 8,1 | 9,5 |
| Réussite | 5,6 | 7,6 | 10,7 |
| Contour de champ (minimum 3) | 4,0 | 5,1 | 15,1 |

Texte sur le ciel : au moins 4,5 à chaque heure du jour, vérifié par le même test.

`test/theme_contraste_test.dart` échoue si une couleur passe sous le seuil.

### Mode plein soleil

Le même design (famille, ciel clair, teintes), avec un fond blanc, un texte noir, des encres foncées, des contours de 2 px, et **luminosité de l'écran au maximum**. Il s'active par l'icône soleil de l'accueil ou dans `Mon espace → Préférences → Affichage`. Le quitter rétablit le thème précédent. Il sert aussi quand Android demande un contraste élevé. Il consomme plus de batterie : il n'est donc jamais activé d'office.

### Composants (`ui_kit.dart` et `sky.dart`, dans `app/lib/core/widgets/`)

| Composant | Rôle | Règle |
|---|---|---|
| `PrimaryButton` | Action principale | Un seul par écran ou par carte ; affiche l'attente |
| `SkyHeader` | Ciel, titre, retour et action de l'écran | Défile avec la page ; le texte suit la couleur du ciel |
| `BubbleNavBar` | Cinq destinations | Une bulle par destination : celle qu'on choisit se déroule et montre son nom, la précédente s'enroule. Nom des autres : TalkBack et appui long |
| `Scene`, `Entrance` | Illustration, apparition douce | Une seule fois, sans effet si les animations sont réduites |
| `IntakeTimeline` | Prises du jour | Fil vertical : pastille d'état, puis la prise |
| `BottomActionBar` | Garde l'action sous le pouce | Premier lancement |
| `Notice` | Information, attention, erreur | Icône + texte ; les erreurs sont annoncées à TalkBack |
| `StatusBadge` | État court | Toujours une icône et un mot |
| `ChoiceTile` | Réglage | Ouvre une feuille, lisible à 200 % |
| `DayBand` | Avancement du jour | Un segment par prise : plein (pris), hachuré (oublié) ou vide, avec une phrase au-dessus |
| `confirmDestructive` | Suppression | Nomme ce qui disparaît |

## 4. Architecture de l'information

Cinq destinations, classées par fréquence d'usage : **Aujourd'hui · Médicaments · Carnet · Carte · Mon espace**.

| Médicaments | Carnet | Relecture d'ordonnance |
|---|---|---|
| ![Médicaments](captures/medicaments.png) | ![Carnet](captures/carnet.png) | ![Relecture](captures/relecture.png) |

## 5. Accord avec le serveur

| API | Dans l'interface |
|---|---|
| `GET /health` | « Serveur joignable » et nom du service d'analyse sur l'écran Compte |
| `403` sans consentement | L'accord est demandé avant l'envoi, en nommant le service |
| `needs_verification_fields` | Badge « À vérifier sur la photo » au-dessus du champ concerné |
| `frequency_ambiguous` | Aucun horaire proposé, à saisir soi-même |
| Forme du médicament absente de la réponse | Choix obligatoire : rien n'est supposé |
| Serveur injoignable, erreurs 401 à 504 | Message clair, photo conservée |

## 6. Audit heuristique, avant et après

Audit fait par l'équipe sur ses propres écrans, à compléter par une personne extérieure. Gravité de 0 (aucune) à 4 (bloquante).

| ID | Écran | Observation avant | Critère | Gravité | Correction |
|---|---|---|---|---|---|
| U1 | Relecture | Forme « Comprimé » enregistrée d'office, même pour un sirop | Prévention des erreurs | 4 | Choix obligatoire |
| U2 | Aujourd'hui | Médicament ajouté à 11 h pour 8 h : aussitôt « Oublié » | Visibilité de l'état | 3 | Seuls les vrais oublis comptent ; la prochaine prise est annoncée |
| U3 | Aujourd'hui | Réponse donnée par erreur impossible à annuler | Contrôle et liberté | 3 | « Annuler » et correction depuis la liste |
| U4 | Tous | Aucun affichage pour le plein soleil | Contexte d'usage | 3 | Mode dédié |
| U5 | Aujourd'hui | Vert pour la marque et pour « Pris » | Cohérence | 2 | Vert réservé à la réussite |
| U6 | Médicaments | Quatre actions de même poids par carte | Hick, hiérarchie | 2 | Une action visible, les autres regroupées |
| U7 | Carnet | Courbes distinguées par la couleur seule | WCAG 1.4.1 | 3 | Trait, forme et légende |
| U8 | Carnet | Filtres cachés par un défilement horizontal | Visibilité | 2 | Filtres toujours visibles |
| U9 | Médicament | Jours « M » et « M » identiques | Prévention des erreurs | 3 | « Mar », « Mer » |
| U10 | Verrouillage | PIN trop court : aucun retour | Feedback | 2 | Message sous le champ |
| U11 | Carte | Zone de carte sans nom pour TalkBack, lien trop petit | WCAG 4.1.2, 2.5.8 | 2 | Description et cible de 48 dp |
| U12 | Scan | Suppression immédiate d'une photo | Prévention des erreurs | 3 | Confirmation |

## 7. Test d'utilisabilité à réaliser

**Pas encore fait.** Protocole proposé : 5 personnes proches des profils visés, 20 minutes chacune, dont une partie dehors.

| Tâche | Réussite attendue |
|---|---|
| Dire quel médicament prendre et à quelle heure | Moins de 5 s |
| Valider la prise, puis annuler | Sans aide |
| Ajouter un médicament pris matin et soir | Moins de 2 min |
| Noter une tension 130/82 | Moins de 1 min |
| Passer en mode plein soleil, dehors | Sans aide |
| Trouver une pharmacie | Moins de 1 min |

Relever pour chaque tâche : réussite, durée, erreurs, commentaires. Terminer par le questionnaire SUS (10 questions, score sur 100, repère usuel : 68). Corriger d'abord les problèmes de gravité 3 et 4.

## 8. Limites

- La barre du bas n'écrit que le nom de l'onglet ouvert. C'est plus léger, mais moins explicite pour une personne peu habituée aux icônes : point à observer en priorité pendant le test d'utilisabilité.
- La lisibilité au soleil est **calculée**, pas encore constatée dehors sur un téléphone.
- L'essai avec TalkBack reste à faire ; seules la présence des étiquettes et la taille des cibles sont testées.
- Interface en français uniquement : pas de mooré, de dioula ni de lecture vocale intégrée.
- Le fond de carte OpenStreetMap garde ses couleurs dans tous les modes ; la liste reste la vue la plus lisible dehors.
