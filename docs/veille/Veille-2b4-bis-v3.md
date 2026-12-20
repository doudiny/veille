# Veille · Lot 2b.4 bis · Caractéristiques dynamiques

## Mission de Codex principal

À réaliser après le lot 2b.4. Lire les consignes et le suivi du dépôt, puis vérifier les conventions du moteur, du catalogue, des piles et des sauvegardes. Préserver les travaux locaux et les scénarios de référence. Développer les règles validées ci-dessous et les vérifier avec des données de test isolées. Documenter les dépendances futures. Les annexes sont des décisions de conception pour plus tard. Ne pas les développer dans le présent lot. Ne pas créer de marchand, de nouveaux ennemis de production ou de contenu narratif pour ce lot.

## Continuité du lot 2b.4

Conserver la révision 2 du catalogue distincte du format de sauvegarde. Préserver les decks, reprises et revanches des deux révisions. Ne pas modifier la composition du nouveau deck de départ. Ajouter des fixtures isolées pour les nouveaux effets. Ne pas réécrire les références historiques. Contrôler les scénarios --statuses et --powers ainsi que les cartes de peuple des graines 3, 5, 10, 11, 16 et 90. Vérifier que les aperçus de Trait de lune ne consomment aucun jet et qu’un critique ne pioche qu’une fois. Le rapport du lot précédent fait état de 1 000 duels historiques, 30 traces, 3 000 profils et 100 nouveaux départs. Comparer avec les scripts réellement présents.

## Règles validées

- Six caractéristiques du joueur, minimum effectif 0. Pas de plafond de cumul des Pactes fixes ou progressifs. Les limites propres aux effets restent valables, notamment les 100 % de critique. CHC désigne la Chance et CHA le Charisme.
- Durées possibles des modificateurs du joueur, selon leur source : prochaine carte éligible, tour, combat ou incarnation. Les malus de plusieurs combats obtenus hors combat prennent la forme de cartes Malédiction. Aucun niveau de personnage.
- Une carte d’attaque ne devient jamais éligible au critique par sa seule Chance. Reprendre la formule du moteur. Recalculer immédiatement les cartes et les valeurs des intentions visibles. La dissimulation d’intentions reste en discussion. Ne pas introduire de seuil de révélation dans ce lot. Préserver les comportements déjà présents.
- Les ennemis n’ont aucune caractéristique de personnage. Un vol retire des points au joueur et peut alimenter un effet propre à la capacité ennemie. Ne pas créer une fiche de six attributs pour les ennemis. Le joueur ne vole pas de caractéristiques.
- Restituer immédiatement les points à la mort du voleur. Libérer tous les vols restants à la fin du combat. Certains ennemis rares pourront également permuter temporairement deux caractéristiques du joueur.
- Les bonus temporaires de Vitalité donnent 2 PV temporaires par point, sans augmenter les vrais PV. Les dégâts passent par les multiplicateurs, l’armure, les PV temporaires puis les PV réels. Les sacrifices ignorent ces protections et conservent leurs règles de létalité.
- Vol de Vitalité, option B. Baisser le maximum de 2 PV par point effectivement volé selon la formule actuelle. Ramener les PV réels au nouveau maximum si nécessaire. À la restitution, rétablir le maximum sans rendre les PV perdus. Aucun stockage de PV confisqués. Exemple vérifiable : 48/50 → vol de 3 VIT → 44/44 → restitution → 44/50. Avec 10 dégâts réels entre les deux, résultat 34/50. À 30/50, le même vol donne 30/44 puis 30/50.

## Six Pactes neutres

Chaque Pacte coûte 1 énergie, épuise son exemplaire et applique une seule fois son bonus pour le combat. Les exemplaires distincts se cumulent. Hors decks initiaux et butins de combat. Sources futures exclusivement chez le marchand et lors d’événements.

| Carte | Attribut | Base | Forge |
|---|---|---:|---:|
| Force du colosse | FOR | +3 | +4 |
| Grâce spectrale | DEX | +3 | +4 |
| Cœur de pierre | VIT | +3 | +4 |
| Esprit éveillé | INT | +2 | +3 |
| Faveur du destin | CHC | +2 | +3 |
| Voix souveraine | CHA | +3 | +4 |

Les exemples de Pactes progressifs précédents ne constituent pas un catalogue définitif. Vérifier le cumul avec une fixture progressive isolée. Aucun effet de Pacte ne persiste après le combat.

## Contrat de mise en œuvre proposé

Conserver séparément la base, les modificateurs raciaux déjà appliqués, les sources de l’incarnation et les effets actifs. Calculer la valeur effective à partir de ces données. Éviter les mutations inverses du type ajouter la valeur demandée à l’expiration. Afficher le détail signé des sources et les durées restantes. Un aperçu ou une action refusée ne dépense ni charge ni tirage.

Pour un vol, limiter le prélèvement aux points disponibles. Enregistrer le montant réellement retiré, la caractéristique, l’instance ennemie propriétaire et l’effet concerné. Deux ennemis du même modèle doivent être distingués. Une capacité peut consulter son propre total de points volés. Exemple de test : une attaque inflige 5 + le total de FOR encore détenu par ce voleur. Les points ne constituent pas une statistique de l’ennemi. Ne pas imposer ce bonus aux autres vols.

Pour les échanges, proposition de test : fixer les deux attributs au déclenchement et permuter leurs valeurs sans altérer les sources sous-jacentes. À l’expiration, conserver tout gain ou malus intervenu entre-temps. Les interactions d’une permutation avec la Vitalité, les échanges simultanés et le vol de points temporaires de Vitalité demandent encore une décision. Tester d’abord FOR et INT, et le vol de VIT sans bonus temporaire concomitant.

Pour les PV temporaires, conserver le reliquat par source. Ne pas recréditer des PV consommés lors d’un simple recalcul, d’une reprise ou d’une expiration. Afficher séparément le reliquat et les PV réels. Conserver les sauvegardes antérieures sans réappliquer les bonus de race, de Pacte ou de relique.

## Tests d’acceptation

1. FOR 5, vol de 4 par A puis demande de 4 par B. B obtient 1, le joueur reste à 0. Mort de A, le joueur repasse à 4 et B conserve 1. Mort de B, retour à 5. Refaire avec l’ordre inverse et avec sauvegarde intermédiaire.
2. VIT temporaire +3 à 30/50. Ajouter 6 PV temporaires. Avec 3 armure et 11 dégâts après multiplicateurs, résultat 28/50, armure et réserve à 0. Un sacrifice de 3 sur une réserve intacte à 30/50 donne 27/50 et laisse les 6 PV temporaires.
3. Vérifier les trois exemples de vol de VIT. Ne pas déclencher automatiquement les réactions de sacrifice lors du plafonnement des PV.
4. Deux Faveurs du destin à partir de 12 CHC donnent 16 CHC. Une carte à 20 % de base passe de 34 % à 48 % puis 62 % selon le barème actuel. Une attaque ordinaire reste sans critique. Après reprise, aucun bonus doublé. Au combat suivant, retour à 12.
5. Vérifier que les intentions visibles reflètent les dégâts effectifs après modification. Échanger temporairement FOR et INT et vérifier les aperçus, la restitution et la sauvegarde. Contrôler chaque durée, les refus de carte, les revanches et la fin du combat.
6. Si le moteur actuel reste limité au duel, simuler les sources A et B dans des tests unitaires sans étendre le périmètre à une rencontre multiple. Exécuter les suites historiques sur profils isolés et documenter les limites. Ne pas régénérer les références pour masquer une régression.

## Annexe de conception 5.6 · Malédictions et reliques maudites

Cette annexe remplace la discussion sur les malédictions de la première fiche. Elle prépare les lots de contenu ultérieurs. Le périmètre technique du lot 2b.4 bis reste celui défini au début du document.

### Origine et accès

Toutes les classes peuvent obtenir, exploiter et retirer des cartes Malédiction. Le Damné reste une idée de classe éventuelle, sans réservation de mécanique.

Un événement peut proposer un marché, un jet risqué, un passage dangereux ou la profanation explicite d’une tombe. Le résultat s’applique dans la rencontre en cours. Ni Fouiller, ni la consommation de cadavres, ni le jeu normal du Pilleur de tombes ne donnent de malédiction. Aucun événement antérieur ne peut faire apparaître une nouvelle malédiction à retardement.

Lorsqu’un événement accorde une relique légendaire en échange d’une carte Malédiction, l’acquisition est le déclencheur unique. L’utilisation de la relique ne crée aucune copie. Proposition d’interface : présenter la carte, sa durée et son retrait avant acceptation. Enregistrer le marché en une seule opération, sans double attribution au rechargement.

### Cartes Malédiction

Deux formulations retenues selon la carte. A déclenche le malus à la première pioche de l’exemplaire dans le combat. C fait de même et offre une action payante qui neutralise son propre malus et épuise la carte pour ce combat. Aucun déclenchement automatique à l’ouverture du combat. Une carte présente dans la main de départ a bien été piochée.

Défausser la carte ne dissipe pas l’effet. Repiocher le même exemplaire ne répète pas le malus. Un second exemplaire a son propre état. Une neutralisation ne restitue ni les PV perdus par plafonnement de la Vitalité ni les ressources déjà dépensées. À la sortie du combat, retirer les modificateurs encore actifs de cette rencontre.

| Durée | Expiration |
|---|---|
| Passagère | 1 combat |
| Temporaire | 2 à 5 combats |
| Persistante | Fin du monde courant |
| Permanente | Fin de l’incarnation |
| Liée | Condition indiquée sur la carte |

Une carte liée est remise immédiatement lors de l’événement d’origine. Un objectif ultérieur peut retirer une carte déjà présente. Proposition de compteur : décompter chaque combat normal terminé même sans pioche, une seule fois. Ignorer les revanches de test et les reprises.

### Premier catalogue à tester

| Carte | Première pioche | Neutralisation pour le combat |
|---|---|---|
| Souvenir noyé | −2 INT | 1 énergie |
| Membres engourdis | −2 DEX | 1 énergie |
| Force dérobée | −3 FOR | 1 énergie |
| Mauvais présage | −2 CHC | 1 énergie |
| Voix étouffée | −3 CHA | 1 énergie |
| Sang impur | −2 VIT | 1 énergie |
| Insomnie | Piocher une carte de moins au prochain tour | Injouable |
| Tremblements | −50 % de dégâts sur la prochaine attaque | 1 énergie avant cette attaque |
| Peur irrationnelle | Faiblesse pendant 1 tour | Injouable |
| Cupidité maladive | Perdre 5 PO | Injouable |

### Retrait et présentation

Le marchand peut retirer une carte Malédiction via son service de retrait de carte. L’Exorciste est retenu comme spécialiste. Il apparaît comme événement rare. Ses tarifs restent à équilibrer. La règle existante de la forge permet de détruire un exemplaire par visite. Son application aux malédictions reste à préciser, tout comme l’exception éventuelle des cartes liées. Avant de confirmer un retrait, afficher l’exemplaire, le coût, la durée restante et les éventuelles conditions.

Cadre noir fissuré, illustration désaturée, caractères rouge sombre sur fond contrasté, papillon mort ou aux ailes brisées, compteur ou condition visible, fumée discrète à la pioche. Afficher aussi le type et l’état par du texte.

### Reliques maudites · sept modèles retenus

Le bénéfice et son prix sont attachés au même objet. Les marchés qui ajoutent une malédiction au deck de l’incarnation ne la donnent qu’à l’acquisition. La Couronne sans roi constitue un cas distinct. Sa contrepartie est une carte temporaire de combat. Les chiffres restent à équilibrer.

| Relique | Effet proposé |
|---|---|
| Soif de sang | +4 FOR en combat. À la fin de chaque tour du joueur sans élimination, perdre 2 PV. |
| Le Prix du savoir | +5 INT en combat. Perdre 1 PV par incantation résolue, quel que soit le nombre de cibles. |
| La Pièce maudite | Au début de chaque combat, lancer un D20 une seule fois. 1 à 10, perdre 10 PO. 11 à 20, gagner 12 PO. |
| Le Sixième Doigt | +3 DEX et −4 CHA tant que la relique est portée. |
| Le Cœur pétrifié | +5 VIT tant que la relique est portée. Soins reçus réduits de 50 %. |
| La Couronne sans roi | +1 énergie par tour. Créer une Malédiction temporaire au début de chaque combat. Elle disparaît à sa fin. |
| Les Chaînes du bourreau | +6 dégâts sur la première attaque du tour. Piocher une carte de moins par tour. |

### Reliques de synergie · premières pistes retenues

- Chapelet brisé, commune. Première neutralisation jouable du combat gratuite.
- Encens noir, rare. Gagner 4 armure à chaque pioche d’une Malédiction. Vérifier les boucles de pioche.
- Évangile interdit, rare. +1 INT au début du combat par carte Malédiction dans le deck.
- Couronne du damné, légendaire. +1 FOR et +1 CHC au début du combat par carte Malédiction dans le deck.
- Reliquaire des pécheurs, légendaire. Empêcher le malus de la première Malédiction piochée du combat, l’épuiser puis piocher une carte.

Convention proposée : le décompte initial se fait sur le deck complet avant distribution. Seules les cartes sont comptées. Tester aussi la reprise avant et après un tirage de la Pièce, le retrait chez le marchand, la fin d’un monde et la neutralisation d’un exemplaire sur deux.


## Annexe 5.8 · Le Reliquaire des condamnés

Une procession de statues agenouillées entoure un autel. Chacune tient un objet différent. Toutes ont le visage tourné vers toi.

> Ils ont tous accepté.

Conserver le choix du Cœur pétrifié, de la Pièce maudite, du marché donnant une légendaire aléatoire et deux cartes Malédiction permanentes, ou du départ sans effet. Le Pilleur peut fouiller les dépouilles pour 25 à 60 PO puis partir, sans toucher à l’autel. Le marché de la légendaire est indépendant de la relique nommée Couronne sans roi.

**Variante soumise à validation.** Avant de prendre un objet, choisir au plus une tentative. Déchiffrer les inscriptions avec INT ou soulever la dalle avec FOR pour dégager le mécanisme. Difficulté 15 dans les deux cas, avec le moteur de jets hors combat. La réussite réduit le prix du marché légendaire à une seule carte Malédiction de cinq combats. L’échec conserve les offres initiales et clôt les deux jets. Enregistrer le résultat pour éviter une nouvelle tentative à la reprise.

## Annexe 5.9 · Exorciste

Rencontre rare. Le marchand conserve le retrait de carte, y compris les malédictions. La purification d’une relique maudite reste une piste à équilibrer au cas par cas. Ne pas généraliser la suppression gratuite de la contrepartie.
