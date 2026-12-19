# Veille · Mage — prototype de conception

**Direction retenue** — permettre à un Mage de se développer en dehors de l’Intelligence dès le premier monde. Si la cible d’une incantation meurt avant la résolution, le joueur choisit une autre cible vivante. Les valeurs, passifs, cartes et règles détaillées ci-dessous sont proposés pour essai. Ce document ne modifie pas le lot de développement en cours.

## Progression

Garder la base actuelle du Mage et la génération du lot 2a.3. L’Intelligence porte les cartes de départ. Les récompenses du premier monde ouvrent les autres orientations, avant même la spécialisation. Les valeurs du deck ci-dessous restent à tester lors du lot Mage. Ne pas modifier le prototype pendant le lot 2a.4.

## Départ · 9 cartes fixes et la carte du peuple

| Copies | Carte | Coût | Effet | Forge proposée |
|---|---|---:|---|---|
| 4 | Projectile arcanique | 1 | 2 + 40 % de l’Intelligence en dégâts | Base 4 |
| 3 | Barrière magique | 1 | 2 + 30 % de l’Intelligence en armure | Base 4 |
| 1 | Explosion arcanique | 1 | Incantation 1. Inflige 8 + 50 % de l’Intelligence à une cible. | Base 11 |
| 1 | Méditation | 0 | Regarde les 2 premières cartes de ta pioche. Tu peux en placer une sous la pioche. | Regarde 3 cartes |

Méditation ne donne ni pioche ni énergie. Ne regarder que les cartes disponibles, sans mélanger la défausse. Arrondir à l’entier inférieur. La carte de peuple reste indépendante.

Point de test pour le lot Mage — aucune des neuf cartes fixes ne coûte 2. Le [Serment de pierre](Veille-2b4.md) du Mage nain coûte 2 et pourra déclencher Gravure runique. Pour le Mage elfe, Trait de lune coûte 1 et le passif risque de rester inactif au départ. Variante à comparer avant validation — Explosion arcanique coûte 2 et inflige 12 + 80 % de l’Intelligence après un tour. Ne pas changer les passifs pour compenser sans essai.

## Incantation et Surcharge

- Incantation X — payer la carte une fois et la placer dans un des trois emplacements proposés. Elle reste hors des piles. Décrémenter au début des tours suivants, après renouvellement de l’énergie et retrait de l’ancienne armure. Résoudre à zéro dans l’ordre de lancement avant la pioche normale. Même procédure si une accélération atteint zéro pendant le tour.
- Vérifier la cible juste avant chaque résolution. Conserver la cible si elle vit. Sinon, demander une nouvelle cible, ou sélectionner automatiquement la seule encore vivante. Sans ennemi, terminer le combat. Jusqu’au choix, suspendre les autres résolutions. Sauvegarder la file, les délais, les cibles et tout choix en attente. Ni second paiement ni nouveau déclenchement des passifs de carte jouée.
- Après résolution, défausser la carte sauf Épuisement. Une file pleine bloque le lancement avant paiement. Afficher délai, cible et valeur prévue.
- Surcharge — uniquement sur les cartes marquées. Après réductions, chaque énergie manquante coûte 3 PV. Montrer le coût avant validation. Suivre les règles de sacrifice de COMBAT.md, y compris la possibilité de mourir. Ne jamais rembourser en énergie les PV sacrifiés.
- Calculer les dégâts à la résolution. Tous les dégâts restent universels. Les noms élémentaires servent à identifier les sorts.

## 24 cartes générales · 12 communes

| ID | Carte | Coût | Effet | Forge |
|---|---|---:|---|---|
| mage.c01 | Éclat d’obsidienne | 1 | Inflige 3 + 50 % de la Force. Si tu as de l’armure, ajoute 3. | Bonus de 5 |
| mage.c02 | Poing de pierre | 2 | Inflige 7 + Force et gagne 4 d’armure. | 7 d’armure |
| mage.c03 | Geste vif | 1 | Gagne 2 + 40 % de Dextérité en armure et avance une incantation de 1 si possible. | Base 5 |
| mage.c04 | Aiguilles de verre | 1 | Deux coups de 2 + 20 % de Dextérité sur une cible. | Base 3 par coup |
| mage.c05 | Offrande | 0 | Sacrifie 3 PV. Inflige autant de dégâts que ta Vitalité. Épuisement. | Sacrifie 2 PV |
| mage.c06 | Mur de chair | 1 | Sacrifie 2 PV. Gagne 3 + Vitalité en armure. | Base 6 |
| mage.c07 | Onde de choc | 2 | Inflige 5 + 40 % d’Intelligence à chaque ennemi. | Base 8 |
| mage.c08 | Encre vive | 1 | Incantation 1. Inflige 6 + 80 % d’Intelligence. | Base 10 |
| mage.c09 | Étincelle errante | 1 | 7 dégâts. Critique de base à 25 % modifié par la Chance. | 9 dégâts |
| mage.c10 | Orage en bouteille | 1 | Incantation 1. Inflige 10 + D20 divisé par 2, arrondi vers le bas pour la moitié du dé. | Base 14 |
| mage.c11 | Voix du caveau | 1 | Applique Faiblesse et gagne 50 % du Charisme en armure. | 70 % du Charisme |
| mage.c12 | Chœur funèbre | 2 | Incantation 1. Inflige 4 + Charisme à chaque ennemi. | Base 7 |

## 8 rares

| ID | Carte | Coût | Effet | Forge |
|---|---|---:|---|---|
| mage.r01 | Armure sculptée | 1 | Gagne autant d’armure que ta Force. | +4 armure |
| mage.r02 | Double geste | 1 | Avance toutes tes incantations de 1. Si Dextérité ≥ 12, pioche 1 carte. | Seuil 10 |
| mage.r03 | Dette vitale | 2 | Surcharge. Inflige 6 + Vitalité. Si tu paies des PV pour cette carte, ajoute 6. | Base 10 |
| mage.r04 | Lecture interdite | 0 | Sacrifie 2 PV et pioche 2 cartes. Épuisement. | Pioche 3 |
| mage.r05 | Présage | 1 | Les deux prochaines incantations offensives de ce combat gagnent 20 % de critique de base modifié par la Chance. Aucun cumul sur une même incantation. | 30 % |
| mage.r06 | Ordre du silence | 1 | Inflige autant de dégâts que ton Charisme. Si la cible souffre de Faiblesse, lui applique aussi Vulnérabilité après les dégâts. | +4 dégâts |
| mage.r07 | Fontaine de mana | 1 | Incantation 1. Gagne 2 énergies. Épuisement. | 3 énergies |
| mage.r08 | Rituel interdit | 0 | Sacrifie 4 PV pour résoudre immédiatement une incantation au choix. | Sacrifie 2 PV |

## 4 légendaires

| ID | Carte | Coût | Effet | Forge |
|---|---|---:|---|---|
| mage.l01 | Météore | 2 | Incantation 2. Inflige 35 dégâts à tous les ennemis. | 42 dégâts |
| mage.l02 | Cathédrale de chair | 2 | Pacte. Au premier sacrifice de chaque tour, gagne 50 % de ta Vitalité en armure. | Coût 1 |
| mage.l03 | Le dernier mot | 2 | Surcharge. Inflige deux fois ton Charisme à une cible. Si elle survit, applique Faiblesse. | +6 dégâts |
| mage.l04 | Les mains de l’horloger | 2 | Pacte. La première incantation lancée chaque tour a un délai réduit de 1. | Coût 1 |

## Élémentaliste · Passif proposé — Résonance

La première incantation offensive résolue chaque tour inflige 4 dégâts supplémentaires à chaque cible touchée, une seule fois par cible. Le deck initial contient déjà Explosion arcanique.

| ID | Carte | Coût | Effet | Forge |
|---|---|---:|---|---|
| mage.e01 | Pluie de braises | 1 | Incantation 1. Inflige 9 dégâts à chaque ennemi. | 12 dégâts |
| mage.e02 | Déferlante | 2 | Inflige 10 dégâts à tous, plus 4 par incantation en attente. | Base 13 |
| mage.e03 | Marteau de basalte | 2 | Incantation 1. Inflige 12 + Force et gagne 6 d’armure. | Base 17 |
| mage.e04 | Éclair fourchu | 1 | 6 dégâts à deux cibles distinctes si possible. Critique de base à 20 % par cible. | Base 8 |
| mage.e05 | Œil du cyclone | 1 | Gagne 8 d’armure. Si une incantation est en attente, gagne Résistance. | 12 d’armure |

## Nécromancien · Passif proposé — Dernières volontés

Débloque les cadavres et Fouiller pour le Mage. Une fois par tour, consomme un cadavre pour réduire de 1 le délai d’une incantation. Permet d’utiliser la voie avant la première récompense exclusive. Fouiller coûte 1 énergie, une fois par tour à réserve vide, même face à un boss solitaire.

| ID | Carte | Coût | Effet | Forge |
|---|---|---:|---|---|
| mage.n01 | Appel du caveau | 1 | Crée 2 cadavres et gagne 4 d’armure. | 7 d’armure |
| mage.n02 | Voix empruntées | 1 | Consomme 1 cadavre. Inflige 6 + Charisme à une cible. | Base 10 |
| mage.n03 | Reliquaire | 1 | Consomme 1 cadavre pour obtenir un fragment ordinaire aléatoire. Épuisement. | Coût 0 |
| mage.n04 | Rempart d’ossements | 1 | Gagne 5 d’armure. Tu peux consommer 1 cadavre pour ajouter ta Vitalité. | Base 9 |
| mage.n05 | Procession | 2 | Incantation 1. Inflige 12 dégâts à chaque ennemi et crée 1 cadavre. | 16 dégâts |

## Illusionniste · Double de brume

Commence chaque combat avec un leurre. Il absorbe jusqu’à 6 dégâts du prochain coup avant l’armure, puis disparaît. Un seul leurre à la fois. Il persiste entre les tours. Seul le premier coup d’une attaque multiple est concerné. Le poison ne le déclenche pas.

| ID | Carte | Coût | Effet | Forge |
|---|---|---:|---|---|
| mage.i01 | Silhouette de cire | 1 | Crée un leurre. S’il existe déjà, gagne 5 d’armure. | 9 d’armure |
| mage.i02 | Verre brisé | 1 | Sacrifie le leurre pour infliger 8 dégâts à tous les ennemis. | 12 dégâts |
| mage.i03 | Seconde silhouette | 0 | Au prochain tour, crée un leurre ou pioche 1 carte s’il existe déjà. Une fois par tour. | Pioche 2 si présent |
| mage.i04 | Miroir fêlé | 1 | Inflige 6 dégâts, ou 12 si un leurre est actif. | 8 ou 16 dégâts |
| mage.i05 | Doublure funèbre | 2 | Crée un leurre si nécessaire. Sa destruction par un coup inflige 12 dégâts à son attaquant. Non cumulable. Un sacrifice annule la riposte. | 18 dégâts |

## Essais avant équilibrage

- À 15 en Intelligence, vérifier 8 dégâts, 6 d’armure et 15 dégâts différés. Comparer la variante à 2 énergies, soit 24 dégâts différés.
- Tester les premières récompenses en Force, Dextérité, Vitalité, Chance et Charisme sur les profils existants. Vérifier que chaque orientation permet de changer de stratégie sans attendre un seuil élevé.
- Vérifier qu’un délai réduit à zéro déclenche une seule résolution, que deux sorts visant le même ennemi peuvent être réorientés séparément et qu’une reprise pendant le choix ne rejoue aucun effet.
- Tester la survie du Mage de sang sur plusieurs salles. Le coût en PV reste mortel. Vérifier les effets de Pacte avec les doublons avant validation.
