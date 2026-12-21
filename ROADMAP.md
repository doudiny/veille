# Veille · Feuille de route

> Archive du premier prototype. Pour planifier un lot, utiliser la [feuille de route active](docs/veille/ROADMAP.md). Les tickets ci-dessous sont historiques.

Nom de travail • jeu solo de cartes au tour par tour • prototype PC en français

**Question du premier test** — Un même voleur joue-t-il différemment s’il a beaucoup de charisme ou de chance ? Le joueur doit pouvoir expliquer son choix en regardant ses cartes, puis vérifier son intuition au premier combat.

## Contrat de jeu

À chaque départ, trois profils sont proposés. Au lancement du jeu, ce sont le voleur, le mage et le guerrier. Chacun dispose de son propre ensemble de cartes. Cinq caractéristiques modifient leurs valeurs ou leurs effets. On choisit ensuite un artefact parmi trois. Une spécialisation peut être acquise pendant la partie.

Chaque traversée compte exactement trois mondes. Le premier garde son identité. Après chacun des deux premiers boss, le joueur choisit entre deux destinations distinctes. Le troisième boss conclut la partie. Des événements aléatoires peuvent se poursuivre dans un monde ultérieur. Terminer une première partie débloque la création de classe.

**Hypothèses à tester** — Les trois profils de base changent par leurs valeurs. Une victoire complète débloque l’éditeur. Les salles du premier monde peuvent varier. Les chiffres, contenus, noms et emplacements des choix ci-dessous sont des propositions.

## Ordre de réalisation

| Lot | Livrable jouable | Critère de passage |
| --- | --- | --- |
| 0 · Inclus | Choix du profil et de l’objet, aperçu de carte, récapitulatif | Les neuf combinaisons fonctionnent. La même graine reproduit le tirage. |
| 1 · Duel implémenté | Un guerrier contre un guetteur, intentions visibles, pioche et défausse | Victoire, défaite, revanche et calculs testés automatiquement. Lisibilité et prise en main à vérifier en jeu. |
| 2 · Trois styles | Trois decks de dix cartes, quatre modèles par classe, un ennemi supplémentaire | Tester les trois classes sur les cinq mêmes graines. Chaque classe doit permettre une décision tactique propre dès le deuxième tour. |
| 3 · Premier monde | Deux combats, un embranchement repos ou rencontre, un boss. Après un combat ordinaire, prendre une carte parmi trois ou passer. | Les PV et le deck persistent. Les effets temporaires expirent. Reprendre après fermeture entre deux salles. |
| 4 · Spécialisation | Après le premier boss, deux sous-classes par classe. Chacune apporte un passif et deux cartes au pool. | Le choix modifie le combat suivant et ne peut être acquis deux fois. Prévoir une salle de test après le boss. |
| 5 · Traversée | Monde fixe A puis deux choix successifs parmi B, C et D. Une règle de terrain et un boss par destination. | Tester les six parcours ordonnés admissibles sur plusieurs graines. Aucun monde répété, aucune quatrième étape. |
| 6 · Récits | Trois événements courts et une chaîne en trois temps. Tests de caractéristiques et conséquences persistantes. | Une promesse peut être tenue ou rompue quel que soit l’itinéraire. Recharger ne rejoue aucun gain. |
| 7 · Héritage | Victoire finale, profil persistant et éditeur de classe | Avant la victoire, l’éditeur est verrouillé. Après redémarrage, la classe créée peut terminer une traversée. |
| 8 · Démo | Direction artistique originale, sons, transitions, réglages, export PC | Faire jouer trois personnes sans explication. Relever les incompréhensions, vérifier les sauvegardes et les textes à plusieurs résolutions. |

Livrer un lot à la fois. Après le lot 2, vérifier le plaisir du combat avant de produire davantage de cartes. Après le lot 5, mesurer durée et difficulté par itinéraire avant de multiplier les mondes.

## Premier ticket pour Codex · Lot 1

1. Conserver le sélecteur. Sur le récapitulatif du guerrier, ajouter « Entrer en combat ». Les deux autres profils restent consultables jusqu’au lot 2.
2. Créer une logique de combat indépendante de la scène. Elle reçoit le départ et une graine. Elle expose les actions jouer une carte, terminer le tour et recommencer. Une action invalide laisse l’état intact.
3. Deck initial de dix cartes. Quatre Heurts du bouclier (1 énergie, formule du sélecteur), quatre Gardes (1, blocage de 4 + plancher(Vitalité / 4)), deux Contres (2, 6 dégâts + blocage actuel, sans le consommer). Guetteur à 38 PV, cycle d’attaques 6, 10, 4.
4. À chaque tour, retirer l’ancien blocage du joueur, rendre 3 énergies et piocher 5 cartes. Utiliser first_hand au tour 1. Défausser chaque carte jouée puis le reste de la main en fin de tour. Quand la pioche est vide, mélanger la défausse si nécessaire. Le blocage absorbe l’attaque avant les PV. À zéro PV, arrêter la résolution immédiatement.
5. Afficher les deux jauges, le blocage, l’intention, la main avec coûts et effets actualisés, l’énergie, les tailles des piles et la fin du tour. Montrer pourquoi une carte est indisponible. Rejouer avec la même graine ou revenir aux profils.
6. Tester la conservation des dix cartes, l’énergie insuffisante, la pioche bonus, le remélange, les dégâts excédentaires et les deux fins de combat. Avec 13 en vitalité, une Garde donne 7 de blocage. Un Contre joué ensuite inflige 13. Une attaque de 10 enlève alors 3 PV.

## À décider ensemble

- Le premier monde conserve-t-il aussi son tracé et ses rencontres ?
- Veut-on une sous-classe garantie ou l’occasion de la sacrifier contre une autre récompense ?
- Une défaite au troisième boss compte-t-elle comme une première partie terminée ?
- Quel marché le joueur devrait-il pouvoir regretter deux mondes plus tard ?
