# Veille · Lot 3a.2b · Interface de combat

22 décembre 2026 · Conception validée et développement demandé par le joueur après réception de 3a.2 sur `e3f62e4`.

[Arbitrages](DECISIONS.md#interface-de-combat--3a2b) · [Direction artistique](ART_DIRECTION.md#interface-de-combat-à-étudier) · [Combat](COMBAT.md) · [Suivi](PROGRESS.md)

## Les cinq décisions du joueur

1. **Main en éventail.** Arc léger avec le centre surélevé et une rotation progressive aux extrémités. Les cartes se recouvrent légèrement quand la main se remplit. Au survol, la carte se redresse, monte et grandit de 25 %. Ses voisines s’écartent. Montrer toutes les cartes jusqu’à dix puis permettre un défilement horizontal. Aucune limite de main dans les règles.
2. **Décor visible.** Supprimer le bandeau sombre derrière la main. Chaque carte projette une ombre légère. Les compteurs d’énergie, de pioche et de défausse ont leurs propres supports. Conserver les commandes du bas et l’accès aux autres piles.
3. **Ciblage.** Remplacer le grand rectangle visible par un halo blanc qui épouse la silhouette animée. Éclairer la cible unique, tous les ennemis concernés en zone ou le personnage pour une action personnelle. Conserver de grandes surfaces de sélection, la prévision des effets et la flèche courbe, affinée. Aucune lueur sur une cible invalide. Retirer la lueur dès l’annulation ou la mort.
4. **Intentions.** Bulles de bande dessinée sur parchemin ivoire vieilli, bord noir irrégulier et pointe vers leur auteur. Pictogrammes colorés et valeurs immédiatement lisibles. Donner le détail au survol. Séparer nom, PV, armure et statuts de la bulle. Conserver les impacts multiples, la cible d’un soutien et les informations cachées. Adapter le placement aux formations jusqu’à cinq adversaires.
5. **Mouvement.** Harmoniser pioche, défausse, déplacement, survol et ciblage. Les animations de combat des personnages et la reprise de leurs articulations feront l’objet d’une autre passe.

## Réalisation et vérification

Le développement couvre les combats de l’aventure, de la galerie et du duel. Les données, le pilote, l’équilibrage, les illustrations existantes et les sauvegardes sont conservés. Les animations ne font avancer aucun générateur de jeu. Un survol, un changement de cible ou une annulation ne consomme ni carte ni énergie.

- **Développement** — disposition, transitions de main, déplacement et choix de cible.
- **Direction artistique** — bulles, pictogrammes, ombres, compteurs et cohérence graphique.
- **QA** — essais automatisés, clic et glisser-déposer, reprise, profils isolés et captures.
- **Intégration** — scène, halo, raccord des vues, relecture, suivi et recette avec le joueur.

Comparer le duel et les groupes de un, trois et cinq ennemis à 1280 × 720, 1600 × 900 et 1920 × 1080. Exercer les mains de une à dix cartes puis les grandes mains. Contrôler les bords de l’éventail, la stabilité du survol, l’accès aux piles, le choix obligatoire, la redirection et la disparition d’une cible. Vérifier les textes et les gestes sur le décor. Utiliser exclusivement les profils isolés du [README](../../README.md).
