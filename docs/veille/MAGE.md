# Veille · Reliquaire

Le 23 décembre 2026, le joueur a renommé le Mage **Reliquaire**. Les sauvegardes et les identifiants de classe, de cartes et de passifs gardent la clé `mage`. Depuis [3a.5c.2](Veille-3a5c2.md), 23 modèles sont accessibles au niveau 1, les 29 du catalogue initial au niveau 7 et 30 avec la maîtrise au niveau 10.

**Lot 2c.2d validé et jouable sur `main`** — le départ, les cinq passifs de peuple et le duel du Guetteur restent disponibles. La première version des récompenses de l’abbaye utilise [29 modèles généraux](../../data/cards/mage_general_v1.json). Cette fiche intègre [la v3](MAGE-v3.md), [les rares](Veille-Mage-Rares.md) et les [choix du joueur du 21 décembre 2026](DECISIONS.md#catalogue-du-mage). Pour essayer Mémoire ou le marché de la stèle, voir [le parcours en graine 2](../../README.md#essayer-le-catalogue-du-reliquaire).

## Consultation en combat · 3a.6b

Depuis [3a.6b](Veille-3a6b.md), la capacité reste affichée en haut de l’écran. Le chiffre de chaque cercle près de la vie du personnage indique le nombre de tours restants. Deux sorts prévus au prochain tour affichent donc tous deux « 1 ». À zéro, le sort est prêt et peut attendre une nouvelle cible. Survoler un cercle pour repérer la cible. Pour accélérer une incantation, cliquer sur la carte puis le cercle, ou faire glisser la flèche de la carte sur le cercle. Les résultats encore aléatoires conservent leur incertitude jusqu’à la résolution. Le quatrième emplacement du Quatrième sceau reprend cet affichage.

## Départ validé

Conserver la dominante Intelligence et le générateur actuel. Avant variations et peuple, FOR 6, DEX 9, VIT 8, INT 15, CHC 11, CHA 11. CHC désigne la Chance et CHA le Charisme.

| Copies | Carte | Coût | Effet |
|---|---|---|---|
| 3 | Projectile arcanique | 1 | 4 + 30 % INT en dégâts. |
| 3 | Barrière magique | 1 | 3 + 25 % INT en armure. |
| 1 | Parole interdite | 1 | 3 + 30 % INT en dégâts. Si une incantation est en attente, gagne 3 d’armure. |
| 1 | Explosion arcanique | 1 | Incantation 1. Inflige 10 + 40 % INT à une cible. |
| 1 | Concentration | 0 | Avance une incantation de 1. Sans incantation, pioche 1 puis défausse 1 carte au choix. |
| 1 | Carte du peuple | Variable | Réutiliser la carte déjà livrée en 2b.4. |

Concentration améliorée avance une incantation de 1 et pioche 1 carte. À 15 INT, les quatre premières cartes valent respectivement 8 dégâts, 6 armure, 7 dégâts et éventuellement 3 armure et 16 dégâts différés, avant passifs et statuts.

### Références du moteur

Le [catalogue du Reliquaire](../../data/cards/prototype_v3.json) et son [deck](../../data/decks/prototype_v3.json) utilisent la révision 3 et la clé `prototype.mage`. Les modèles de départ sont `mage.projectile`, `mage.barrier`, `mage.word`, `mage.explosion` et `mage.focus`. La carte du peuple conserve son identifiant et sa définition de révision 2. Les coefficients utilisent les caractéristiques effectives et la partie entière. Les améliorations restent hors du duel.

Le [moteur](CARD_ENGINE.md) sépare les exemplaires et les définitions. Les règles de pioche, de critique et de statut du Guerrier restent communes. Le [composant de présentation](../../src/duel_stage.gd) sélectionne le Reliquaire C2 existant et présente l’impact différé après l’attaque ennemie. Voir les [essais reproductibles](../../README.md#essayer-le-reliquaire).

### Magie

Trois emplacements d’incantation, extensibles par reliques, indépendants de l’Intelligence. Les dégâts reçus n’interrompent pas la préparation. **Pour un futur lot**, Dualité pour les sorts à deux modes. Seules les cartes qui le précisent permettent de choisir entre effet immédiat et différé. Une file pleine laisse accessible le mode immédiat. Ce dernier ne crée aucune incantation. Explosion arcanique reste différée, sauf accélération.

**Surcharge prévue pour plus tard.** Dépenser automatiquement l’énergie disponible après réductions. Chaque unité manquante coûte 3 PV. Le sacrifice ignore armure et Résistance et peut tuer. Seuls des effets explicites permettront de payer volontairement en PV.

- Incantation X — payer la carte une fois et la placer dans un des emplacements disponibles. Elle reste hors des piles. Décrémenter au début des tours suivants, après renouvellement de l’énergie et retrait de l’ancienne armure. Résoudre à zéro dans l’ordre de lancement avant la pioche normale. Même procédure si une accélération atteint zéro pendant le tour.
- Vérifier la cible juste avant chaque résolution. Conserver la cible si elle vit. Sinon, demander une nouvelle cible, ou sélectionner automatiquement la seule encore vivante. Sans ennemi, terminer le combat. Jusqu’au choix, suspendre les autres résolutions. Sauvegarder la file, les délais, les cibles et tout choix en attente. Ni second paiement ni nouveau déclenchement des passifs de carte jouée.
- Après résolution, défausser la carte sauf Épuisement. Une file pleine bloque le mode différé avant paiement. Afficher délai, cible et valeur prévue.
- Surcharge — uniquement sur les cartes marquées. Après réductions, chaque énergie manquante coûte 3 PV. Montrer le coût avant validation. Suivre les règles de sacrifice de COMBAT.md, y compris la possibilité de mourir. Ne jamais rembourser en énergie les PV sacrifiés.
- Calculer les dégâts à la résolution. Tous les dégâts restent universels. Les noms élémentaires servent à identifier les sorts.

### Orientations et sorts interdits · conception future

Les récompenses du premier monde doivent permettre de jouer Force, Dextérité, Vitalité, Intelligence, Chance ou Charisme sans attendre une sous-classe. Ces stratégies sont combinables.

Le principe des sorts interdits est validé. Conserver les exemples suivants à part des 29 récompenses générales. Accès envisagé par événement. Les chiffres restent à éprouver.

- Le Soleil noir · 3 énergies. Incantation 3. Perdre 3 PV maximum pour cette incarnation dès le lancement. Infliger 60 dégâts à tous les ennemis. Épuisement.
- Le Dernier Mot · 0 énergie. Ramener ses PV à 1 et résoudre immédiatement les incantations avec +50 % de dégâts. Épuisement.
- Le Livre sans fin · 2 énergies. Pacte. Dupliquer la première incantation lancée chaque tour si une place reste libre, au prix de 2 PV. La copie ne peut pas se dupliquer elle-même.


### Critères de recette du lot 2b.5

- Charger les valeurs effectives via le système 2b.4 bis. Arrondir selon le moteur existant. À 15 INT, lancer Explosion, passer à 20 INT avant sa résolution et vérifier 16 puis 18 avant autres effets. Ne pas mémoriser les dégâts au lancement. Tester aussi la restitution après un vol.
- Avec Explosion en attente, Parole accorde 3 armure. Si Concentration résout d’abord la dernière Explosion, Parole ne donne plus d’armure. Vérifier aussi Concentration sans sort, y compris la défausse de la carte juste piochée. Aucune défausse automatique arbitraire.
- Conserver les phases des statuts et la fin immédiate du combat. Une résolution létale avant pioche ne doit ni piocher ni laisser agir l’ennemi. Tester trois emplacements occupés, annulation avant paiement, plusieurs résolutions ordonnées et remélange sans duplication.
- Activer les cinq passifs existants en suivant PASSIFS.md et le catalogue local. Humain +2 cartes à l’ouverture, Elfe −1 sur la première carte de coût ≥2, Nain +4 armure après chaque carte de coût ≥2, Orc +2 aux attaques sans armure, Gobelin −1 sur une carte de coût positif après pioche pour le tour. Tester Elfe et Nain avec une carte de test à 2. Vérifier le passif Orc à la résolution et le maintien du choix gobelin après reprise.
- Afficher les sorts, la cible, le délai, l’aperçu actualisé et le choix de Concentration. Prévoir une main humaine élargie. Sauvegarder les identifiants d’exemplaires, l’ordre, les délais et décisions en attente. Reprendre après paiement, avant résolution et pendant un choix. Tester aussi victoire, défaite, historique et revanche isolée.
- Réutiliser le duel du Guetteur et les artefacts. Le [scénario de groupe](../../README.md#essayer-les-combats-multiples) du lot 2b.7 permet aussi de perdre une cible, puis de rediriger le sort après reprise. Un remplaçant au même emplacement ne reprend pas l’identité précédente. Réserver Dualité, Surcharge et forge aux lots qui les utilisent. Ne pas créer de récompenses pour les tester.
- Préserver profils, anciens duels, révisions et références historiques. Rejouer les suites existantes et les scénarios isolés, puis vérifier à 1280 × 720, 1600 × 900 et 1920 × 1080. Documenter commandes, graines et tests non réalisés.

## Suite de la conception

**Catalogue retenu le 21 décembre 2026** — [12 communes](#12-communes), [12 rares](#12-rares) et [5 légendaires](#5-légendaires). Les [règles des rares](#règles-des-rares-du-lot-2c2d) sont précisées ci-dessous.

Geste vif et Voix du caveau conservent leurs clés historiques `mage.c03` et `mage.c11`. Réserver `mage.c01` à Éclat d’obsidienne, `mage.r05` à Présage et `mage.l03` à l’ancienne légendaire Le dernier mot. Résonance utilise `mage.c13`. Le sort interdit Le Dernier Mot a une autre fonction. `mage.r08` désignait Rituel interdit, désormais Rituel du sang. Les numéros des rares indiquent seulement l’ordre de lecture.

29 récompenses générales, 30 cartes de spécialisation, 5 modèles de départ et 3 sorts interdits donnent 67 modèles propres au Reliquaire. Les cartes de peuple et les Pactes neutres sont séparés. Ne pas réattribuer un identifiant utilisé dans une sauvegarde. Les valeurs de forge sont des cibles de test. Les intentions cachées restent suspendues.

### 12 communes

Résonance remplace Éclat d’obsidienne. Geste vif et Voix du caveau sont conservées dans leur version d’origine, reproduite d’après la fiche de la révision `0322e16`. Les variantes de Cendres protectrices et Sceau d’anticipation restent hors du catalogue.

| Carte | Coût | Effet | Forge |
|---|---:|---|---|
| Résonance · `mage.c13` | 1 | 5 dégâts +4 par incantation en attente. | À définir |
| Poing de pierre · `mage.c02` | 2 | 9 + FOR dégâts et 4 armure. | 7 armure |
| Geste vif · `mage.c03` | 1 | Gagne 2 + 40 % DEX en armure et avance une incantation de 1 si possible. | Base 5 |
| Aiguilles de verre · `mage.c04` | 1 | Trois coups de 3 sur une cible. | Trois coups de 4 |
| Offrande · `mage.c05` | 0 | Sacrifie 3 PV et gagne 1 énergie. Épuisement. | Sacrifie 1 PV |
| Mur de chair · `mage.c06` | 1 | Sacrifie 2 PV et gagne 3 + VIT armure. | Base 6 |
| Onde de choc · `mage.c07` | 2 | 11 dégâts à tous les ennemis. | 15 |
| Encre vive · `mage.c08` | 1 | Dualité. 6 dégâts maintenant ou 18 avec Incantation 1. | 8 ou 22 |
| Étincelle errante · `mage.c09` | 1 | 7 dégâts. Critique de base 25 %. | 9 |
| Orage en bouteille · `mage.c10` | 1 | Incantation 1. 8 + ⌊D20 ÷ 2⌋ dégâts. | Base 11 |
| Voix du caveau · `mage.c11` | 1 | Applique Faiblesse à la cible et gagne 50 % CHA en armure. | 70 % CHA |
| Chœur funèbre · `mage.c12` | 2 | Dualité. CHA dégâts à une cible maintenant ou 4 + CHA à tous avec Incantation 1. | +3 aux deux modes |

### 12 rares

| N° | Carte | Énergie | Effet retenu |
|---|---|---:|---|
| 01 | Armure sculptée · `mage.r01` | 1 | Gagne autant d’armure que ta Force. |
| 02 | Double geste · `mage.r02` | 1 | Réduis de 1 le délai de toutes tes incantations. |
| 03 | Dette vitale · `mage.r03` | 2 | Surcharge. Inflige 6 + Vitalité. Ajoute 6 si des PV ont été sacrifiés pour payer la carte. |
| 04 | Lecture interdite · `mage.r04` | 0 | Sacrifie 2 PV et pioche 2 cartes. Épuisement. |
| 05 | Constellation brisée · `mage.r13` | 1 | Incantation 1. Inflige 12 dégâts. Critique de base 30 %, modifié par la Chance. Sur critique, avance une autre incantation de 1 si possible. |
| 06 | Ordre du silence · `mage.r06` | 1 | Inflige 11 dégâts. Si la cible souffre de Faiblesse, lui applique ensuite Vulnérabilité. |
| 07 | Fontaine de mana · `mage.r07` | 1 | Incantation 1. Gagne 2 énergies à la résolution. Épuisement. |
| 08 | Rituel du sang · `mage.r08` | 0 | Sacrifie 4 PV pour résoudre immédiatement une incantation au choix. |
| 09 | Connaissance interdite · `mage.r09` | 1 | Pacte. Gagne 5 INT et perds 3 VIT pendant ce combat. |
| 10 | Catalyseur de malédictions · `mage.r10` | 1 | Pacte. Chaque fois que tu pioches une Malédiction, avance toutes tes incantations de 1. |
| 11 | Distorsion temporelle · `mage.r11` | 2 | Double les dégâts des incantations actuellement en attente et augmente leur délai de 1. Épuisement. |
| 12 | Mémoire fragmentée · `mage.r12` | 1 | Récupère un exemplaire de la défausse. Il coûte 0 ce tour et gagne Épuisement. Mémoire fragmentée s’épuise également. |

#### Règles des rares du lot 2c.2d

Décisions du joueur du 21 décembre 2026. Ces critères couvrent le catalogue général et sa reprise sur sauvegarde.

| Carte | Règle retenue | Cas de contrôle |
|---|---|---|
| Connaissance interdite | −3 VIT abaisse le plafond de PV. Écrêter uniquement le dépassement, sans dégât, sacrifice ni soin au retrait. | À 48/50 PV, passer à 44/44 puis 44/50. À 30/50, rester à 30 PV. |
| Distorsion temporelle | Une amplification et un allongement au maximum par incantation en attente. | Météore passe de 34 à 68. Une seconde Distorsion ne touche que les sorts encore non amplifiés. |
| Mémoire fragmentée | **Injouable si la défausse est vide.** Choisir un exemplaire de la défausse avant paiement. Il est gratuit et reçoit Épuisement ce tour. Mémoire s’épuise. | Refus ou annulation sans coût ni déplacement. Si la carte récupérée reste inutilisée, les deux effets ajoutés expirent en fin de tour. Préserver son Épuisement natif et le deck permanent. |
| Catalyseur de malédictions | Distribuer les 29 modèles. Chaque vraie pioche de Malédiction avance toutes les incantations de 1. | Une consultation, une reprise ou une relique seule ne déclenchent rien. |

À la stèle « Le nom effacé », conserver les deux choix existants et proposer à toutes les classes un troisième marché facultatif. Annoncer avant confirmation le gain de 30 PO et la Malédiction [Souvenir noyé](Veille-2b4-bis-v3.md#premier-catalogue-à-tester), conservée jusqu’à la fin de l’incarnation. Enregistrer le gain et l’exemplaire ensemble, une seule fois. À sa première pioche de chaque combat, main initiale comprise, appliquer −2 INT. La défausse ne dissipe rien et la repioche ne répète pas le malus. Payer 1 énergie pour neutraliser cet exemplaire et l’épuiser pour le combat. Retirer le malus en fin de combat. Chaque pioche réelle de la Malédiction déclenche un Catalyseur actif, même lors d’une repioche. Garder la Malédiction hors du départ, des récompenses et du Grimoire.

Le [moteur des Pactes](POWERS.md#pactes-et-réactions) permet le cumul par exemplaire ou une activation unique par modèle. Pour **Connaissance interdite** et **Catalyseur de malédictions**, comparer les deux modes avec deux copies de chaque Pacte avant de fixer l’équilibrage.

Tirer la rareté avant le modèle selon les [règles de récompense](REWARDS.md). L’ajout d’une rare ne doit pas changer la fréquence des rangs. Conserver les Pactes neutres de caractéristiques chez le marchand et dans les événements.

### 5 légendaires

Les cinq cartes ci-dessous sont retenues ensemble. Grimoire vivant appartient au catalogue général. Les valeurs de forge restent des pistes d’essai.

| Carte | Coût | Effet | Forge |
|---|---:|---|---|
| Météore · `mage.l01` | 2 | Dualité. 14 dégâts à une cible maintenant ou 34 avec Incantation 2. | 18 ou 42 |
| Cathédrale de chair · `mage.l02` | 2 | Pacte. Au premier sacrifice de PV de chaque tour, gagne 50 % de ta VIT en armure. | Coût 1 |
| Mains de l’horloger · `mage.l04` | 2 | Pacte. Avance de 1 la première incantation lancée chaque tour. | Coût 1 |
| Voix du roi mort · `mage.l05` | 2 | Surcharge. Un coup de 2 × CHA. Faiblesse 1 tour si la cible survit. | +6 dégâts |
| Grimoire vivant · `mage.l06` | 2 | Pacte. Au début de chaque tour, ajoute en main une carte générale aléatoire du Reliquaire hors Grimoire. Elle coûte 1 de moins, minimum 0, et gagne Épuisement. Elle disparaît après le combat. | Choisis parmi deux |

### Contrôles du catalogue

Les [tests de combat](../../tests/mage_general_checks.gd) et [d’aventure](../../tests/mage_reward_checks.gd) couvrent les modèles distribués. Deux conventions d’essai restent à évaluer en jeu.

- Lors du critique de Constellation brisée, le premier autre sort de la file avec un délai positif avance de 1.
- Les Pactes se cumulent par exemplaire dans la partie d’essai. À 15 INT et 10 VIT, deux Connaissances donnent 25 INT et 38 PV maximum, contre 20 INT et 44 PV avec une seule activation. À la première pioche de Souvenir noyé, deux Catalyseurs résolvent Météore de délai 2, contre un délai restant de 1 avec un seul. Le cumul définitif reste à trancher.

#### Cas de référence

- Résonance avec zéro à trois incantations en attente doit annoncer 5, 9, 13 puis 17 dégâts avant modificateurs. Au profil de base, Geste vif à 9 DEX donne 5 armure même sans sort en attente. Voix du caveau à 11 CHA donne 5 armure et applique Faiblesse.
- Tester une reprise pendant un choix d’accélération et après une Distorsion qui allonge le délai au-delà du délai initial. Garder l’aperçu sans tirage et éviter de repayer ou de résoudre deux fois.
- Contrôler les [offres provisoires](INVENTAIRE.md#sauvegardes-et-graines) en attente, prises, passées et des salles déjà quittées. Conserver les anciens modèles, rangs, gains et exemplaires. Vérifier les trois raretés dans les nouvelles offres, sans toucher au départ.

## Spécialisations

Une seule voie active jusqu’à la fin de l’incarnation. Un événement rare peut exceptionnellement permettre d’en changer. Le sort des anciennes cartes et les règles de remplacement restent à préciser avant de développer cet événement. Accès en récompense de boss de fin de monde à la place d’un autre gain, ou par événement.

Recevoir le passif et examiner les trois premières communes de la voie. Accepter ou refuser chaque carte indépendamment, de zéro à trois ajouts. Le passif reste acquis. Sauvegarder les décisions sans doubler les ajouts. Dans chaque tableau les trois premières lignes sont ces offres, la quatrième est commune, les quatre suivantes sont rares et les deux dernières légendaires.

Après une victoire offrant des cartes, proposer trois choix, avec une seule prise facultative et sans relance. Deux emplacements généraux. Pour le troisième, après spécialisation, tirer une seule fois à 50 % entre la voie active et le catalogue général. La rareté est indépendante de la taille des catalogues. Avant spécialisation, trois choix généraux. Les sept autres cartes deviennent accessibles en récompense. Hypothèse de prototype à confirmer, les trois offres initiales peuvent aussi revenir en récompense. Les doublons dans le deck restent possibles. Conserver l’offre au rechargement.

### Élémentaliste

**Résonance élémentaire** — la première incantation offensive résolue chaque tour gagne 4 dégâts par cible, une seule fois par cible. Les éléments restent visuels. Les runes s’illuminent à la résolution.

| Carte | Coût | Effet | Forge |
|---|---:|---|---|
| Pluie de braises · `mage.e01` | 1 | Incantation 1. 9 dégâts à tous. | 12 |
| Déferlante · `mage.e02` | 2 | 10 dégâts à tous +4 par incantation en attente. | Base 13 |
| Œil du cyclone · `mage.e05` | 1 | 8 armure. Si une incantation est en attente, Résistance 1 tour. | 12 armure |
| Marteau de basalte · `mage.e03` | 2 | Incantation 1. 12 + FOR dégâts et 6 armure. | Base 17 |
| Éclair fourchu · `mage.e04` | 1 | Deux coups de 6 sur deux cibles distinctes, ou sur la seule cible. Critique de base 20 % par coup. | 8 par coup |
| Avalanche | 2 | Incantation 2. 16 dégâts à tous, puis Faiblesse 1 tour aux survivants. | 21 |
| Combustion | 0 | Annule une incantation. Inflige à tous 8 dégâts par tour restant sur celle-ci. | 11 par tour |
| Tempête intérieure | 1 | Pacte. Chaque incantation résolue inflige 3 dégâts à un ennemi aléatoire. Ces dégâts ne déclenchent pas le Pacte. | 5 |
| Cataclysme | 3 | Incantation 3. Détruit l’armure des ennemis puis inflige 45 dégâts à tous. | Délai 2 |
| Colère des quatre vents | 2 | Pacte. Toutes les 3 incantations résolues, la prochaine attaque frappe tous les ennemis. Fixer ce bonus au lancement, même si différé. | Toutes les 2 |

### Nécromancien

**Dernières volontés** — débloque les cadavres et Fouiller. Une fois par tour, consommer 1 cadavre sans dépense d’énergie pour avancer une incantation de 1. Fouiller coûte 1 énergie et crée 1 cadavre une fois par tour à réserve vide, même contre un boss seul. Ressource réservée au Pilleur et au Nécromancien, perdue en fin de combat. Les invocations mortes ne fournissent aucun cadavre. Grimoire d’os et lueurs vertes.

Deux invocations simultanées au maximum. Elles ont des PV et une attaque, sans caractéristiques. Elles agissent en fin de tour du joueur, par ordre d’arrivée, contre un ennemi vivant aléatoire sauf indication. Afficher les cibles ennemies. Si une invocation ciblée disparaît avant l’action, l’ennemi choisit une nouvelle cible valide selon sa règle habituelle. Si seul le Reliquaire reste, il est visé. Actualiser l’intention dès le changement et conserver la cible après reprise. Ne pas retirer deux fois les ressources.

| Carte | Coût | Effet | Forge |
|---|---:|---|---|
| Appel du caveau · `mage.n01` | 1 | Crée 2 cadavres et gagne 4 armure. | 7 armure |
| Soldat oublié | 2 | Consomme 1 cadavre. Invoque un squelette de 10 PV qui inflige 4 dégâts. | 14 PV et 6 dégâts |
| Rempart d’ossements · `mage.n04` | 1 | 5 armure. Possibilité de consommer 1 cadavre pour ajouter sa propre VIT à l’armure. | Base 9 |
| Voix empruntées · `mage.n02` | 1 | Consomme 1 cadavre et inflige 6 + CHA dégâts. | Base 10 |
| Procession · `mage.n05` | 2 | Incantation 1. 12 dégâts à tous et crée 1 cadavre. | 16 |
| Reliquaire · `mage.n03` | 1 | Consomme 1 cadavre pour obtenir un fragment ordinaire aléatoire. Épuisement. | Coût 0 |
| Explosion macabre | 1 | Sacrifie une invocation. Inflige ses PV maximum en dégâts à tous. | 150 % des PV maximum |
| Archer sans visage | 2 | Consomme 1 cadavre. Invoque un archer de 6 PV qui inflige 7 dégâts à l’ennemi aux PV les plus bas. | 9 PV et 9 dégâts |
| Abomination | 3 | Consomme tous les cadavres, minimum 2, sans plafond. Invoque une créature avec 8 PV et 3 dégâts par cadavre. Épuisement. | 10 PV et 4 dégâts par cadavre |
| Le Roi sans tombe | 2 | Pacte. À la première mort d’une invocation alliée chaque tour, sacrifice inclus, invoque gratuitement un Soldat oublié. | Soldat amélioré |

**Soutien des invocations** — principe validé. Variantes de forge à tester en remplacement du gain d’armure supplémentaire de chaque carte, une seule amélioration par carte. Appel du caveau conserve ses 4 armure et soigne une invocation de 5 PV sans dépasser son maximum. Rempart conserve sa base de 5 et son option VIT, et accorde 6 armure à une invocation jusqu’au prochain tour du Reliquaire. Les deux restent jouables sans invocation. Ces variantes sont des propositions.

### Illusionniste

**Double de brume** — un leurre au début du combat, puis un après chaque troisième incantation lancée. Remettre le compteur à zéro même si un leurre existe déjà. Un seul leurre persistant. Il intercepte entièrement le premier coup reçu et ses malus associés avant l’armure. Aucun excédent ne touche le Reliquaire. Les coups suivants passent. Le poison périodique et les sacrifices ignorent le leurre. Montrer un double spectral qui se brise à l’impact.

| Carte | Coût | Effet | Forge |
|---|---:|---|---|
| Silhouette de cire · `mage.i01` | 1 | Crée un leurre. Si déjà présent, gagne 5 armure. | 9 armure |
| Miroir fêlé · `mage.i04` | 1 | 6 dégâts ou 14 avec un leurre. | 9 ou 18 |
| Concentration profonde | 1 | Crée un leurre et avance une incantation au choix de 1 si possible. | Avance de 2 |
| Verre brisé · `mage.i02` | 1 | Sacrifie le leurre pour infliger 10 dégâts à tous. | 15 |
| Doublure funèbre · `mage.i05` | 2 | Crée un leurre si nécessaire. Si un ennemi le détruit, il subit 15 dégâts. | 22 |
| Reflet imparfait | 1 | Copie une attaque en main. La copie coûte 0, inflige 50 % des dégâts et disparaît si inutilisée à la fin du tour. | 75 % |
| Seconde silhouette · `mage.i03` | 0 | Au prochain tour, crée un leurre ou pioche 1 carte si déjà présent. Une fois par tour. | Pioche 2 |
| Prison de verre | 2 | Incantation 2. 28 dégâts ou 42 si un coup a détruit un leurre pendant l’attente. | 35 ou 50 |
| Dédoublement | 2 | Pacte. Répète la première attaque de chaque tour à 30 % de dégâts, sans récursion. | 50 % |
| Mirage perpétuel | 2 | Pacte. Quand une attaque détruit le leurre, avance toutes les incantations de 1. | Pioche aussi 1 carte à la première destruction du tour |

### Cas de test futurs

- Détruire un leurre sur un coup de 40 laisse l’armure intacte. Sur trois coups de 4, les deux derniers atteignent les défenses. Sacrifier le leurre ne déclenche pas Mirage.
- Sacrifier l’Archer ciblé avant la phase ennemie. Vérifier le nouveau ciblage avec et sans autre allié et après reprise. Avec cinq cadavres, Abomination a 40 PV et frappe à 15 avant forge.
- Une incantation offensive de zone touche trois cibles. Résonance élémentaire ajoute 4 à chacune. Annuler un sort par Combustion ne compte pas comme une résolution.
- Tester les huit combinaisons d’acceptation des trois cartes de voie, la reprise pendant la sélection et les deux branches du tirage à 50 %. Aucune carte d’une autre voie dans les offres normales.
