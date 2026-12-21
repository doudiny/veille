# Veille · 2c.2c · Premier catalogue jouable du Guerrier

## Mission pour Codex principal

Lire AGENTS.md, ROADMAP.md, PROGRESS.md, GUERRIER.md, REWARDS.md, COMBAT.md, CARD_ENGINE.md et les guides des passifs et modificateurs locaux. Préserver les changements en cours des autres sessions. Vérifier les règles déjà livrées et signaler les divergences avant de modifier un comportement partagé. Le tableau ci-dessous reprend le catalogue de conception 02 du Guerrier. Les anciennes règles de spécialisation de ce document restent hors périmètre.

### Vérification préalable des graines

Le rapport 2c.2b donne, pour la graine 2 et le Sonneur de la deuxième destination, des gains de salle différents selon la classe. Reproduire sur de nouvelles aventures avec la même version de carte, la même graine, le même artefact et le même lieu. Comparer explicitement les identifiants de monde, chemin, salle et rencontre, la troupe éligible et les clés des tirages. Isoler primes et bonus. Vérifier si le profil de classe intervient dans l’initialisation ou si la salle effective diffère. Ne pas conclure à un défaut à partir du seul rapport.

Convention de partage recommandée à vérifier avec le joueur avant de changer un résultat déjà publié. À salle et conditions identiques, conserver le même or de base, le même tirage de fragment et la même source indépendamment de la classe. Les modèles de cartes dépendent de la classe et les seuils de rareté de la Chance. Si la classe intervient dans le tirage commun, documenter la cause, le correctif proposé et la stratégie de versionnement. Ne pas recalculer une offre existante. Poursuivre le catalogue indépendamment de cette enquête.

### Périmètre

- Intégrer les 24 cartes ci-dessous aux seules récompenses générales du Guerrier. Conserver le deck initial de dix exemplaires. Coup de bouclier est une récompense. Les anciens modèles de départ cessent de servir de remplissage pour les nouvelles offres complètes du Guerrier. Conserver intégralement les récompenses déjà générées, les duels historiques et les autres classes.
- Réutiliser les identifiants réservés dans le dépôt après vérification. C01 à L04 sont des repères. Employer des identifiants qualifiés par classe, jamais le titre affiché. Dette de sang existe aussi dans le projet du Pilleur. Dernier glas peut désigner un futur fragment.
- Préserver le tirage de rareté du lot 2c.2b, trois modèles distincts, aucun biais de synergie, aucune relance. Les exemplaires déjà possédés restent éligibles. Ni spécialisation, ni carte neutre ou de peuple dans ce tirage. Ne pas ajouter à ce lot les effets des fragments, la forge ou une refonte de l’interface.
- Les valeurs de forge sont de la documentation et des données d’aperçu si le schéma local le permet. La version normale seule est distribuée ici. Coûts en énergie. Les chiffres et effets sont des valeurs de premier essai.
- Réutiliser les composants de cartes et de consultation du deck. Préserver les maquettes de Codex Design. Utiliser le rendu générique existant si une illustration manque. Ne pas affecter définitivement la première proposition artistique sans validation.

## Récompenses générales · 12 communes

| ID | Orientation | Carte | Coût | Effet | Forge |
|---|---|---|---:|---|---|
| C01 | Forteresse | Coup de bouclier | 1 | Inflige autant de dégâts que ton armure actuelle sans la consommer. | +4 dégâts |
| C02 | Forteresse | Tenir la porte | 2 | Gagne 12 d’armure et pioche 1 carte. | 16 d’armure |
| C03 | Sacrifice | Prix du fer | 0 | Sacrifie 3 PV et gagne 1 énergie. Épuisement. | Sacrifie 2 PV |
| C04 | Sacrifice | Lame dentelée | 1 | Sacrifie 2 PV et inflige 14 dégâts. | 18 dégâts |
| C05 | Enchaînement | Revers | 1 | Inflige 7 dégâts. Si tu as déjà joué une attaque ce tour, pioche 1 carte. | 10 dégâts |
| C06 | Enchaînement | Pommeau | 0 | Inflige 3 dégâts. Si tu as déjà joué une attaque ce tour, inflige 6 à la place. | 5 ou 8 dégâts |
| C07 | Puissance brute | Fendoir | 2 | Inflige 9 + 60 % de Force en dégâts. | 12 + 70 % de Force |
| C08 | Puissance brute | Grand balayage | 2 | Inflige 10 dégâts à chaque ennemi. | 14 dégâts |
| C09 | Riposte | Garde épineuse | 1 | Gagne 5 d’armure. Riposte à la prochaine attaque pour 5 dégâts. | 7 d’armure et 7 dégâts |
| C10 | Riposte | À découvert | 0 | Riposte à la prochaine attaque pour 8 dégâts si elle te retire des PV. | 12 dégâts |
| C11 | Commandement | Mise en joue | 1 | Inflige 50 % du Charisme en dégâts puis applique Vulnérabilité à la cible. | 90 % du Charisme |
| C12 | Commandement | Ralliement | 1 | Gagne 2 + 50 % du Charisme en armure. Pioche 1 carte si un ennemi souffre de Faiblesse. | 4 + 60 % du Charisme |

## Récompenses générales · 8 rares

| ID | Orientation | Carte | Coût | Effet | Forge |
|---|---|---|---:|---|---|
| R01 | Forteresse | Herse | 1 | Double ton armure actuelle, avec un gain maximal de 12. | Plafond de 18 |
| R02 | Sacrifice | Dette de sang | 1 | Inflige 8 dégâts, plus 3 par PV volontairement sacrifié ce tour, jusqu’à 15 supplémentaires. | Bonus maximal de 24 |
| R03 | Enchaînement | Danse du fer | 1 | Inflige 5 dégâts plus 4 par attaque déjà jouée ce tour, jusqu’à trois attaques. | 6 par attaque précédente |
| R04 | Puissance brute | Dernier glas | 3 | Inflige 16 + 100 % de Force en dégâts. Si la cible meurt, récupère 1 énergie. | 22 + 100 % de Force |
| R05 | Riposte | Cercle de lames | 2 | Gagne 8 d’armure. Riposte pour 7 dégâts à chaque attaque ennemie. | 11 d’armure et 9 dégâts |
| R06 | Commandement | Sentence | 1 | Inflige autant de dégâts que ton Charisme. Double la valeur de base si la cible souffre de Faiblesse. | Ajoute 3 avant doublement |
| R07 | Forteresse et Riposte | Pied ferme | 1 | Gagne Résistance. Après la première attaque entièrement bloquée, pioche 2 cartes au début du prochain tour. | Coût 0 |
| R08 | Sacrifice et Enchaînement | Second souffle | 0 | Sacrifie 2 PV. Pioche 2 cartes, ou 3 si tu as déjà joué deux attaques. Épuisement. | Sacrifie 1 PV |

## Récompenses générales · 4 légendaires

| ID | Orientation | Carte | Coût | Effet | Forge |
|---|---|---|---:|---|---|
| L01 | Forteresse et Riposte | La cloche assiégée | 2 | Gagne 15 d’armure. Après chaque attaque ennemie, renvoie à son auteur les dégâts absorbés par l’armure pendant cette attaque. | 21 d’armure |
| L02 | Sacrifice et Puissance brute | Dîme du bourreau | 2 | Sacrifie 5 PV. Inflige 25 dégâts à chaque ennemi. Épuisement. | Sacrifie 3 PV |
| L03 | Enchaînement | Les trois serments | 1 | Tes trois prochaines cartes d’attaque ce tour gagnent chacune 5 dégâts sur leur premier coup à chaque cible. Pioche 1 carte. | Pioche 2 cartes |
| L04 | Commandement | Le roi sans voix | 2 | Applique Faiblesse à tous les ennemis puis inflige à chacun 150 % du Charisme en dégâts. | Coût 1 |

## Règles d’exécution

- Utiliser les caractéristiques effectives et les arrondis du moteur. Résoudre les effets de gauche à droite. Respecter le moment d’application des statuts et le calcul existant des passifs. Ne jamais ajouter de critique implicite. Une attaque de zone compte pour une attaque jouée. « Déjà » exclut la carte en cours. Aucun survol ou essai annulé ne consomme de bonus.
- Sacrifice sur les PV réels, avant les bénéfices, même si le coût est mortel. Ignorer armure, Résistance et PV temporaires. Seuls les PV volontairement sacrifiés ce tour alimentent Dette de sang. L’Épuisement affecte l’instance jouée. Les compteurs de tour se réinitialisent une seule fois.
- Une riposte frappe son attaquant après son action complète si le Guerrier survit. Une rafale de trois coups compte pour une action. Une attaque entièrement bloquée peut provoquer une riposte. À découvert exige une perte de PV. Ni Poison ni action purement défensive ne consomment la prochaine riposte. Une riposte ne déclenche ni autre riposte ni attaque jouée. L’effet expire au prochain début de tour du joueur. La cloche assiégée additionne uniquement les dégâts absorbés par l’armure pendant chaque action et les rend à son auteur. Terminer immédiatement la rencontre si le dernier ennemi naturel tombe.
- Conventions de test à documenter pour les cas encore ouverts. Une même attaque peut consommer plusieurs ripostes préparées, dans l’ordre de pose. À découvert vérifie la première attaque même si elle est bloquée. Une perte de PV temporaires seuls ne valide pas la perte de PV réels. Pied ferme exige un blocage intégral par armure et ne programme sa pioche qu’une fois par exemplaire. Appliquer Faiblesse, Vulnérabilité ou Résistance pendant un tour si la définition locale ne donne pas de durée.
- Conserver les effets en attente, leurs compteurs et leurs cibles à la reprise entre deux acteurs. Les aperçus doivent annoncer correctement les conséquences d’une riposte susceptible de retirer un acteur. Respecter la résolution de gauche à droite. Aucune animation ne déclenche un second effet.

## Recette minimale

| Situation isolée, sans bonus annexes | Résultat attendu |
|---|---|
| 16 armure, Herse puis Coup de bouclier | 28 armure, 28 dégâts de base, armure conservée |
| Prix du fer puis Lame dentelée puis Dette de sang | 5 PV sacrifiés, Dette de sang à 23 avant modificateurs |
| Prix du fer avec 3 PV et une réserve temporaire | Mort avant le gain d’énergie |
| Grand balayage contre trois cibles puis Danse du fer | Une attaque précédente, 9 dégâts de base |
| 10 CHA, Sentence contre une cible faible | 20 dégâts de base |
| Garde épineuse puis trois coups de 3 avec 5 armure | 4 PV perdus, une riposte de 5 |
| Cercle de lames contre deux attaquants dont un à trois impacts | Deux ripostes de 7 si le joueur survit |
| La cloche assiégée seule puis attaques de 6 et 12 | Renvois de 6 et 9, perte de 3 PV |
| Les trois serments puis une attaque de zone et trois attaques simples | +5 au premier impact sur chaque cible de la zone puis sur les deux attaques suivantes uniquement |
| 10 CHA, Le roi sans voix | Faiblesse avant les 15 dégâts de base par cible. Vérifier séparément Combat déloyal |
| Sauvegarde au milieu de la phase ennemie | Aucun double renvoi, même main au tour suivant et même bilan |

Couvrir chaque modèle, y compris les conditions négatives et les cinq passifs du Guerrier. Tester les 24 modèles avec des données déterministes, les doublons indépendants et les combinaisons des types de rareté. Vérifier zéro substitution sur les nouvelles offres ordinaires du Guerrier dans les trois mondes simulés, y compris trois légendaires distinctes. Comparer les taux observés après sélection avec les taux attendus. Préserver les anciennes offres et les tests du Mage et du Pilleur.

Effectuer au moins un parcours de quinze étapes avec acquisition et utilisation des nouvelles cartes. Tester les récompenses, le deck, les piles et les textes longs aux trois résolutions usuelles. Relancer les suites de régression, documenter les commandes et graines réellement vérifiées, les limites et arbitrages. Actualiser les guides et le suivi. Aucun commit ni push. Ne pas commencer 2c.2d.
