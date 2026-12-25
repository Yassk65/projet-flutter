# SANTÉ+ FASO : spécifications du nouveau design « Lumière du jour »

> **Remplacé le 25/12/2026** par le design « Comme à la maison » (voir [DESIGN_UX.md](../DESIGN_UX.md), section 3). Ce document reste comme trace des mesures et des décisions précédentes.

Idée : le ciel en haut de l'écran suit l'heure de la journée, un dessin montre la forme du médicament, et tout le reste est noir, blanc et calme. Les couleurs vives ne servent qu'aux états.

## 1. Statut

| Élément | Maquettes | Statut |
|---|---|---|
| Vue d'ensemble | `00_tous_les_ecrans.png` | **validé** le 25/12/2026 |
| Design system | `00_design_system_lumiere.html`, `.png` | **validé** le 25/12/2026 |
| Aujourd'hui | `01_aujourdhui_lumiere.html`, `.png`, `_themes.png`, `_moments.png`, `_etats.png` | **validé** le 25/12/2026 |
| Dessins des médicaments | `formes/*.svg` et `formes/*.png` | **validé** le 25/12/2026 |
| Prise et report | `02_prise_et_report.*` | **validé** le 25/12/2026 |
| Médicaments | `03_medicaments.*` | **validé** le 25/12/2026 |
| Médicament, nouveau et modifier | `04_medicament_formulaire.*` | **validé** le 25/12/2026 |
| Historique des prises | `05_historique.*` | **validé** le 25/12/2026 |
| Aide batterie | `06_aide_batterie.*` | **validé** le 25/12/2026 |
| Carnet de suivi | `07_carnet.*` | **validé** le 25/12/2026 |
| Nouvelle mesure | `08_nouvelle_mesure.*` | **validé** le 25/12/2026 |
| Carte | `09_carte.*` | **validé** le 25/12/2026 |
| Scanner une ordonnance | `10_scanner.*` | **validé** le 25/12/2026 |
| Relecture et validation | `11_relecture.*` | **validé** le 25/12/2026 |
| Plus (réglages) | `12_plus.*` | **validé** le 25/12/2026 |
| Compte | `13_compte.*` | **validé** le 25/12/2026 |
| Consentements | `14_consentements.*` | **validé** le 25/12/2026 |
| Profil patient | `15_profil.*` | **validé** le 25/12/2026 |
| Ressources médicales OMS | `16_ressources_oms.*` | **validé** le 25/12/2026 |
| Mentions légales | `17_mentions_legales.*` | **validé** le 25/12/2026 |
| Premier lancement | `18_premier_lancement.*` | **validé** le 25/12/2026 |
| Verrouillage et ouverture | `19_verrouillage.*` | **validé** le 25/12/2026 |
| Dessins de décor | `formes/` : `ordonnance`, `cloche`, `bouclier`, `tensiometre`, `goutte`, `thermometre`, `batterie` | **validé** le 25/12/2026 |

Ne coder que ce qui est marqué « validé ».
Pistes **abandonnées**, à ne pas coder : `01_aujourdhui.html` (jaune), `00_trois_styles.*`, `00_design_system.*` et `01_aujourdhui_pro*` (bleu pétrole).

Les planches `.html` et `.png` (70 Mo) ne sont pas dans le dépôt git : elles restent sur le PC de l'équipe. Les vrais écrans sont dans `docs/captures/`.

Pour chaque écran : `.html` (menus thème, état, texte 200 %), `.png` (écran principal), `_etats.png` (tous les états), `_themes.png` (clair, sombre, plein soleil, 200 %). « Mentions légales » n'a qu'un état, donc pas de `_etats.png`.

## 2. Couleurs

| Rôle | Clair | Sombre | Plein soleil | `ColorScheme` / `AppTones` |
|---|---|---|---|---|
| Action | `#121316` | `#F5F5F7` | `#000000` | `primary` |
| Sur action | `#FFFFFF` | `#121316` | `#FFFFFF` | `onPrimary` |
| Fond doux | `#ECEDF0` | `#2A2C31` | `#FFFFFF` + contour 2 | `primaryContainer` |
| Page | `#F2F3F5` | `#0C0D0F` | `#FFFFFF` | `scaffoldBackgroundColor` |
| Surface | `#FFFFFF` | `#1A1B1F` | `#FFFFFF` + contour 2 | `surface` |
| Texte | `#121316` | `#F5F5F7` | `#000000` | `onSurface`, `onPrimaryContainer` |
| Texte secondaire | `#55585F` | `#BBBEC6` | `#000000` | `onSurfaceVariant` |
| Contour | `#74777F` | `#8C9099` | `#000000` | `outline` |
| Filet | `#DDDEE2` | `#33353B` | `#000000` | `outlineVariant` |
| Pris | `#0A6B3B` | `#7FDCA4` | `#003D1C` | `success` |
| Fond pris | `#DFF3E6` | `#123A25` | `#FFFFFF` | `successContainer` |
| Oublié, erreur | `#B3191F` | `#FFB4AB` | `#7A0008` | `error` |
| Fond erreur | `#FDE5E4` | `#4E1A1B` | `#FFFFFF` | `errorContainer` |
| Attention, reporté | `#7A4300` | `#FFD08A` | `#4A2600` | `secondary` |
| Fond attention | `#FFEFD6` | `#402D10` | `#FFFFFF` | `secondaryContainer` |
| Barre du bas | `#121316` | `#26282D` | `#000000` | nouveau : `navBar` |
| Barre, inactif | `#C9CBD1` | `#C9CBD1` | `#FFFFFF` | nouveau : `onNavBarMuted` |
| Bouton rond du ciel | `#FFFFFF` | `#26282D` | `#FFFFFF` + contour 2 | nouveau : `skyButton` |

### Le ciel

Dégradé vertical, selon l'heure du téléphone (thème clair seulement) :

| Moment | Heures | Haut | Bas | Texte |
|---|---|---|---|---|
| Matin | 05:00 à 10:59 | `#F9A98B` | `#FBD9C4` | `#121316` |
| Midi | 11:00 à 16:59 | `#6FB4F2` | `#B9DCFA` | `#121316` |
| Soir | 17:00 à 19:59 | `#E99A6C` | `#E9C3CF` | `#121316` |
| Nuit | 20:00 à 04:59 | `#14264A` | `#3A5484` | `#FFFFFF` |

- Sombre : toujours `#17324F` vers `#12202F`, texte `#F5F5F7`. Plein soleil : fond blanc, aucun dégradé, aucun halo, aucune ombre.
- Halo : dégradé radial blanc centré à 78 % de la largeur et 34 % de la hauteur, transparent à 46 % ; opacité 0,75 (nuit 0,075 ; sombre 0,09).
- Avec une prochaine prise : le ciel descend 170 sous le haut du panneau, en se fondant dans la couleur de page sur ces 170.
- Sans prochaine prise : le ciel s'arrête 28 sous le message, coins bas de 32, sans fondu. **Sa hauteur suit toujours le contenu**, jamais une valeur fixe : sinon du texte sombre peut tomber sur le ciel de nuit.

### Contrastes calculés

| Couple | Clair | Sombre | Plein soleil |
|---|---|---|---|
| Texte sur page | 16,7 | 17,9 | 21,0 |
| Texte secondaire sur page | 6,4 | 10,5 | 21,0 |
| Bouton principal | 18,6 | 17,1 | 21,0 |
| Texte sur fond doux | 15,9 | 12,8 | 21,0 |
| Pris sur son fond | 5,7 | 7,6 | 12,5 |
| Oublié sur son fond | 5,7 | 8,3 | 11,5 |
| Attention sur son fond | 7,1 | 9,1 | 13,4 |
| Contour sur page (minimum 3) | 4,0 | 6,1 | 21,0 |
| Barre du bas, inactif | 11,5 | 9,1 | 21,0 |

Texte sur le ciel, au point le moins favorable : matin 9,8 ; midi 8,4 ; soir 8,2 ; nuit 6,2 ; sombre 9,2.

## 3. Typographie

**Outfit**, licence SIL OFL, graisses 400 et 700 (55 Ko chacune), à embarquer avec le texte de la licence. Fichiers : `app/assets/fonts/`.

| Style | Taille | Graisse | Interligne | Espacement | Usage |
|---|---|---|---|---|---|
| `displayLarge` | 82 | 700 | 0,95 | -3,7 | Heure de la prochaine prise |
| `headlineMedium` | 28 | 700 | 1,15 | -0,4 | Médicament, message du ciel |
| `titleLarge` | 22 | 700 | 1,2 | -0,2 | Bonjour, délai, sections, heure d'une tuile |
| `labelLarge` | 17 | 700 | 1,2 | 0 | Boutons (23 pour « Pris ») |
| `bodyLarge`, `bodyMedium` | 17 | 400 ou 700 | 1,4 | 0 | Texte |
| `bodySmall` | 15 | 400 | 1,35 | 0 | Dosage, quantité ; 700 pour l'étiquette d'état |
| Barre du bas | 13 | 400, 700 si actif | 1,4 | 0 | Navigation |

À 200 %, l'heure est plafonnée à 132 (104 sous 360 de large) et les titres d'écran à 44 (36 sous 360), pour ne jamais couper un mot. Les vignettes de forme s'arrêtent à 29. Le reste double.

## 4. Espaces et formes

- Grille de 4. Bord des panneaux et tuiles : 12. Bord du texte posé sur la page ou le ciel : 20. Écart entre tuiles : 12. Entre sections : 28.
- Rayons : panneau 32, tuile 28, message 24, champ 20, étiquette 16 ; boutons et puces en pilule.
- Hauteurs : « Pris » 66, bouton 58, champ 62, bouton rond 48, puce 48, barre du bas 76. Cible tactile : 48 au minimum.
- Ombre, thème clair, panneau de la prochaine prise seulement : décalage 18, flou 40, retrait 12, `#183254` à 28 %.
- Icônes Material au trait de Flutter : 24 ; 25 pour l'en-tête et la barre ; 28 dans « Pris » et « Scanner ».

## 5. Dessins des médicaments

Un dessin original par `MedicationForm` : `tablet`, `capsule`, `syrup`, `injection`, `drops`, `other`. Images PNG de 600 x 600 à fond transparent, à embarquer telles quelles (les SVG sont les sources ; les afficher demanderait un paquet de plus).

- Ils montrent la **forme**, jamais l'aspect réel du produit : ne pas s'en servir pour identifier un médicament. Le nom et le dosage sont toujours écrits à côté.
- Purement décoratifs pour TalkBack : `ExcludeSemantics`.
- `IntakeLogEntity` n'a pas la forme : la retrouver avec `medicationId`. Médicament introuvable : `other`.
- Tailles : 158 dans le ciel, 72 dans une tuile, 68 dans un panneau.
- En plein soleil, la maquette retire l'ombre portée du dessin ; avec les PNG, qui la contiennent, elle reste visible. C'est acceptable.

## 6. Composants

| Composant | Description |
|---|---|
| `PrimaryButton` | Pilule, fond action. Un seul par panneau |
| Bouton secondaire | Pilule, fond doux ; en plein soleil, contour 2 |
| Bouton destructeur | Pilule, fond erreur, texte surface |
| Bouton en attente | Fond doux, texte secondaire ; en plein soleil, contour 2 pointillé |
| Bouton texte | Icône 24 et texte gras, hauteur 48 |
| Champ | Fond surface, contour 1,5 ; actif 3 (action) ; erreur 2 avec icône et consigne en gras dessous |
| Puce | Contour 1,5 ; choisie : fond action, coche, gras |
| `Notice` | Icône 24, titre gras, texte ; marge 16. Tons : information, réussite, attention, erreur. En plein soleil, contour 2 noir |
| Avancement (`DayBand`) | Segments de 10, écart 5. Pris : plein vert. Oublié : hachures erreur. Autres : contour gris. Texte « 1 prise sur 4 validée » au-dessus |
| Barre du bas | Flottante, à 12 des côtés et 14 du bas, rayon 38. Cinq destinations inchangées. Active : pastille blanche derrière l'icône, texte gras |

**Tuile de prise** (`IntakeTile`) : grille de 2 colonnes ; si le nombre est impair, la dernière prend toute la largeur, dessin à gauche. Contenu : dessin, heure (22), nom (gras), dosage, « quantité : n », étiquette d'état. Le nom passe à la ligne, il n'est jamais coupé. Toute la tuile est touchable et ouvre la feuille existante.

| État | Icône | Mot | Couleurs de l'étiquette |
|---|---|---|---|
| Pris | `check` | Pris | pris sur fond pris |
| Oublié | `priority_high` | Oublié | erreur sur fond erreur |
| Reporté | `snooze` | Reporté | attention sur fond attention |
| Non pris | `close` | Non pris | texte sur fond doux |
| À prendre | `schedule` | À prendre | texte sur fond doux |

## 7. Écran « Aujourd'hui »

De haut en bas, le tout défile ensemble, la barre du bas reste fixe :

1. Ciel : « Bonjour {prénom} », la date ; à droite, plein soleil (`light_mode_outlined`, ou `light_mode` sur rond noir s'il est actif) et actualiser (`refresh`).
2. « Prochaine prise », ou « À prendre » si l'heure est passée ; l'heure ; le délai (« Dans 12 min », « Il y a 20 min »). Dessin du médicament à droite.
3. Panneau : nom, « 500 mg, quantité : 1 », « Reporté, prévu à 12:30 » s'il y a lieu, puis « Pris », puis « Non pris » et « Reporter ».
4. Alerte des rappels bloqués s'il y a lieu, avec « Autoriser » et « Aide batterie ».
5. « Prises du jour » et « Historique », avancement, message d'oubli s'il y a lieu, tuiles des autres prises.
6. « Scanner une ordonnance ».

Plusieurs médicaments à la même heure : un panneau chacun, écart 12, dessin de 68 dans le panneau et aucun dans le ciel.

| État sans prochaine prise | Icône (44) | Texte |
|---|---|---|
| Journée terminée | `check` | « Rien d'autre à prendre aujourd'hui », phrase de la prochaine prise ou « Toutes les prises du jour sont passées ou ont une réponse. » |
| Rien ce jour | `check` | « Rien à prendre aujourd'hui », phrase de la prochaine prise |
| Aucun médicament | `medication_outlined` | « Aucune prise prévue aujourd'hui », « Ajoutez un médicament pour recevoir un rappel à chaque prise, même sans internet. », bouton « Ajouter un médicament » |
| Chargement | `schedule` | « Calcul des prises du jour… » |
| Erreur | `error_outline` | « Impossible de charger les prises du jour. », bouton « Réessayer » |

**Interactions** : inchangées (Pris, Non pris, Reporter à 10 min, 30 min ou 1 heure, message « Annuler » de 8 s, tirer pour actualiser). Aucune animation du ciel : il change quand l'écran se reconstruit.

**Largeurs** : sous 360, pas de dessin dans le ciel, barre du bas à 6 des côtés avec textes de 12. Au-delà, contenu limité à 680 et centré ; le rail latéral actuel reste sur grand écran.

**Texte à 200 %** : dessin du ciel masqué, boutons empilés, tuiles sur une colonne.

**TalkBack** : ordre de lecture de haut en bas. Boutons ronds nommés « Mode plein soleil » et « Actualiser les rappels ». Une tuile se lit en une fois : « 06:30, Amlodipine, 5 mg, quantité 1, oublié ». L'avancement est exclu, son texte suffit. Ciel exclu.

Fonctions, données et textes de l'app sont conservés. Seule la forme « 500 mg, quantité : 1 » remplace « 500 mg · Quantité : 1 » : adapter les tests qui cherchent l'ancien texte.

## 8. Composants des autres écrans

| Composant | Description |
|---|---|
| En-tête ciel (`SkyHeader`) | Ciel de l'heure (section 2), coins bas 32, sans fondu. Bouton rond Retour 48, titre 28, phrase facultative, action ronde à droite, dessin facultatif de 128 à droite du titre. Hauteur selon le contenu. En plein soleil : fond blanc, coins droits, filet noir de 2 en bas. Il défile avec la page |
| Ciel fondu | Seulement quand un panneau suit le grand chiffre : Aujourd'hui et Carnet |
| Section | Titre 22, à 20 du bord, 28 au-dessus, 10 dessous |
| Liste groupée | Surface, rayon 28. Ligne de 64 au moins : icône 24, titre gras, détail 15, chevron ou commande. Filet entre les lignes, aligné sur le texte |
| Choix unique | Ligne avec `radio_button_checked` ou `radio_button_unchecked`, 56 au moins, toute la ligne est touchable |
| Interrupteur | 56 x 32. Activé : fond action, rond à droite. Coupé : contour 2, petit rond à gauche |
| Case à cocher | Carte de rayon 28, icône 30 et texte gras, toute la carte est touchable |
| Vignette de forme | Grille de 3 (1 colonne à 200 % sous 360 et dans la relecture), dessin et mot. Choisie : contour 3, coche en haut à droite, mot en gras |
| Jour | Grille de 4, hauteur 56. Choisi : fond action et coche |
| Feuille du bas | Surface, rayon haut 32, poignée, titre 22. Voile noir à 56 % (62 % en plein soleil) |
| Dialogue | Centré, à 20 des bords, rayon 32. Annuler à gauche, action à droite : noire si elle est réversible ou intermédiaire, rouge pour la suppression finale. À 200 %, boutons empilés |
| Message bref | Pilule noire de 64, à 12 au-dessus de la barre du bas, « Annuler » souligné |
| Étiquette d'état | Icône 18 et mot en gras 15, rayon 16 |
| Attente | Icône `schedule` et texte ; barre de 10 quand la durée se voit (lecture d'ordonnance, ouverture) |
| Vide, erreur | Icône 44, titre 28, phrase, bouton principal ; aligné à gauche |

Le bouton principal fait 66 de haut et prend la largeur. Pendant un envoi, il passe en « bouton en attente » avec son texte d'attente et ne répond plus.

Aucun dessin de cadenas, à la demande de l'utilisateur. Le seul cadenas gardé est la petite icône du bouton « Verrouiller maintenant » de Plus.

Les dessins de décor sont exclus de TalkBack et masqués à 200 %, sauf les trois médicaments du premier lancement, réduits.

## 9. Les autres écrans

Tous les textes viennent de l'app. Les maquettes les montrent en entier ; en cas de doute, **le texte du code fait foi**.

| Écran | Composition, de haut en bas | Dessin |
|---|---|---|
| Prise et report | Feuille : dessin 56 et nom, « 20:00 · 500 mg · Quantité : 1 », puis Pris, Reporter, Non pris selon l'état. Prise oubliée : pas de report. Prise validée : « Annuler cette réponse ». Reporter : trois durées | forme |
| Médicaments | En-tête avec « Ajouter un médicament » et l'historique ; une carte par médicament : dessin, nom, horaires et jours, consigne, dates, « Rappels en pause » s'il y a lieu, Modifier, Autres actions | forme |
| Médicament | Nom, dosage, forme, un panneau par horaire (heure, quantité, jours), ajout d'horaire, message de prudence, dates, consignes, bouton final | forme choisie |
| Historique | Une section par jour, lignes avec heure 22, nom, détail, étiquette | aucun |
| Aide batterie | Explication, choix de la marque, étapes numérotées, « Ouvrir les paramètres batterie », notification test | `batterie` |
| Carnet | Filtres, dernière mesure en 82, panneau avec graphique, période et « Ajouter une mesure », message de prudence, historique | aucun |
| Nouvelle mesure | Type dans l'en-tête, champs, moment ou gravité, date et note, bouton | `tensiometre`, `goutte` ou `thermometre` |
| Carte | En-tête : ville, Près de moi, filtres, Liste ; carte jusqu'en bas, sous la barre ; nombre de lieux, « Rechercher ici », crédit OpenStreetMap | aucun |
| Scanner | Photo et galerie dans l'en-tête ; ordonnances avec étiquette, action selon l'état, Supprimer | `ordonnance` |
| Relecture | Photo, « Agrandir la photo », prudence, résumé, une carte à vérifier par médicament | `ordonnance` |
| Plus | Profil dans l'en-tête, export PDF, préférences, scan, aide, données | aucun |
| Compte | Compte facultatif, état du serveur, choix, deux champs, bouton | aucun |
| Consentements | Règle, donner ou retirer l'accord, historique | aucun |
| Profil | Nom, année, maladies, contact d'urgence, Enregistrer | aucun |
| Ressources OMS | Prudence, six fiches avec source et lien | aucun |
| Mentions légales | Prudence, quatre blocs, version | aucun |
| Premier lancement | Avancement en 6 segments, titre, contenu, Retour et Continuer en bas | trois médicaments, `bouclier`, `cloche` |
| Verrouillage, ouverture | Ciel sur tout l'écran, titre à gauche, panneau du code PIN, « Code PIN oublié ? » | aucun |

### Points précis

- **Graphiques** : systolique en trait plein à ronds (texte), diastolique en pointillé à carrés (texte secondaire), filets, dates du début, du milieu et de la fin. Aucune zone de couleur, aucun jugement sur les valeurs.
- **Carte** : le fond dessiné est une illustration, l'app garde ses tuiles OpenStreetMap, claires dans tous les thèmes. Repères : rond noir « H » pour un centre de santé, carré vert `#0A6B3B` à croix pour une pharmacie, contour blanc de 3, cible 48. Lieux et numéros inventés.
- **Date et heure** : sélecteurs de Flutter, colorés par le thème.
- **Champs du code PIN** : gardent leur masquage, leur clavier et leurs règles actuels.
- **Mentions légales** : la maquette écrit « [noms de l'équipe, comme dans l'app] » ; garder les vrais noms du code.
- **TalkBack** : titre de l'écran en premier, puis l'ordre visuel. Chaque bouton rond a un nom (« Retour », « Actualiser cette zone », « Verrouiller maintenant »). Une ligne de liste se lit en une fois. Le graphique a un résumé en texte. Les erreurs sont annoncées.

### Différences voulues avec l'app actuelle

1. « Ajouter un médicament » et « Ajouter une mesure » quittent le bouton flottant pour une place fixe, visible sans chercher.
2. La période du carnet passe sous le graphique.
3. La forme du médicament se choisit sur des dessins au lieu d'une liste.
4. La glycémie s'écrit avec une virgule (« 1,08 g/L ») ; l'app affiche un point (`formatFromMgDl`).
5. Les cadenas des écrans de verrouillage, de premier lancement et d'accès refusé sont retirés ou remplacés (`verified_user_outlined`, `location_off_outlined`, `camera_alt_outlined`).

Adapter les tests qui cherchent l'ancien bouton, l'ancienne liste ou le point.

## 10. Vérifié et limites

- Mesuré sur toutes les maquettes 02 à 19, à 390 et 320 de large, texte normal et 200 % : aucune cible sous 48, aucun texte qui déborde.
- Contrastes calculés, pas encore constatés dehors sur un téléphone.
- TalkBack, tablette et vrai téléphone : pas vérifiés, à contrôler dans l'app.
- Les en-têtes sont dessinés avec le ciel de midi ; les autres moments suivent la section 2.
- Données fictives.
