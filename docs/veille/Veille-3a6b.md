# Veille · Incantations et manipulation des cartes · 3a.6b

Le 23 décembre 2026, le joueur valide les six recommandations et demande le lancement du lot avec les trois agents. [Feuille de route](ROADMAP.md#3a6b--incantations-et-manipulation-des-cartes) · [Combat](COMBAT.md) · [Reliquaire](MAGE.md)

## 1. Un cercle par incantation

Chaque incantation en attente possède un cercle lumineux près du personnage. Les cercles se placent dans l’ordre de lancement, jusqu’à trois ou quatre avec le Quatrième sceau. Le petit chiffre de chaque cercle indique son délai restant. Pour deux sorts qui se résoudront au prochain tour, on lit « 1 » et « 1 ». Si un sort arrivé à zéro attend une redirection, sa ligne indique « Prêt ». On peut ainsi sélectionner séparément deux exemplaires du même sort. Rotation lente, pulsation à chaque diminution du délai, puis éclat avant résolution. Chaque cercle disparaît à la résolution de son sort. Préserver les pactes, l’information de capacité, les jauges, les intentions et la barre des artefacts.

## 2. Lire les sorts et leurs cibles

Le survol d’un cercle ouvre une liste illustrée dans l’ordre de lancement. Pour chaque sort, indiquer son nom, l’effet actualisé, sa cible et le délai restant. Le survol d’une ligne souligne la cible correspondante. Distinguer le personnage, une cible, la zone et une cible à rediriger. Préserver les règles de redirection. Montrer une plage ou une incertitude quand le résultat dépend encore d’un tirage. La consultation ne consomme ni énergie ni hasard.

Pour avancer ou résoudre un sort, cliquer sur la carte puis sur son cercle, ou faire glisser directement la flèche de la carte jusqu’au cercle. Pendant la visée, le résumé en haut du champ de bataille précise l’effet, le délai et la cible. Un dépôt hors des cercles n’engage rien. Un choix déjà ouvert reste disponible après reprise. On peut alors utiliser les flèches et Entrée ou renoncer avec le bouton d’annulation, le clic droit ou Échap.

## 3. Corriger avant de défausser

Pour un choix de défausse, atténuer le fond et placer un socle vide au centre, sans bloquer la main. La carte cliquée rejoint le socle en grand. Choisir une autre carte remplace la sélection. Cliquer sur la carte du socle la rend à la main. Garder **Confirmer la défausse** désactivé tant que le socle est vide. Seule la confirmation valide un exemplaire éligible et le déplace effectivement. Aucune confirmation pour une défausse automatique.

## 4. Conserver les règles d’annulation

- **Concentration** coûte 0 énergie. Avance une incantation de 1 tour ou, sans incantation, pioche 1 carte puis en défausse 1 au choix. La pioche déjà effectuée reste acquise. La défausse est obligatoire, y compris si le joueur change de sélection. La carte juste piochée est éligible.
- **Oubli** coûte 0 énergie. Cette Malédiction temporaire défausse une autre carte au choix et s’épuise. Injouable seule, elle disparaît en fin de combat. Son utilisation peut encore être annulée avant confirmation.

La sauvegarde conserve le choix en attente du moteur. La présélection est visuelle. Après une interruption, retrouver le choix sans refaire la pioche ni imposer une carte non confirmée.

## 5. Trajets et rythme

| Mouvement | Présentation | Durée cible |
| --- | --- | --- |
| Pioche | Pile de gauche, retournement, insertion dans l’éventail | 0,25 s par carte, départs espacés de 0,05 s |
| Défausse | Réduction progressive vers la pile de droite, depuis le socle si choix confirmé | 0,22 s |
| Épuisement | Désintégration en particules dorées vers la pile dédiée | 0,35 s |
| Incantation | La carte devient un symbole et rejoint son cercle. Elle reste hors des piles jusqu’à résolution. | 0,35 s |
| Mélange | Retour groupé de la défausse à la pioche | 0,40 s |

## 6. Réactivité et effets réduits

Permettre de jouer dès la disponibilité des cartes. Défausser simultanément les cartes de fin de tour avant la pioche suivante. La carte en main reste invisible pendant son trajet, même sous le pointeur. Une sélection volontaire termine son arrivée. Respecter les destinations réelles, même en cas de réutilisation d’un exemplaire au même tour. Ne rejouer aucun mouvement lors d’une reprise, d’une consultation ou d’une simple reconstruction de l’écran. Le mode réduit garde des transitions brèves sans rotation ni particules. Aucun changement d’équilibrage ni de générateur de jeu. L’animation du D20 appartient à 3a.6c.

## Vérifications

Contrôler en fenêtre à 1 280 × 720, 1 600 × 900 et 1 920 × 1 080, en duel et en groupe. Vérifier jusqu’à quatre sorts, les cibles et redirections, le remplacement, le retrait et la confirmation, les deux règles d’annulation, les reprises, les grandes mains et les mouvements avec et sans effets réduits. Comparer les états de jeu et tirages avant et après les consultations. Utiliser des profils isolés et conserver les références historiques.

## Réception du 23 décembre 2026

Le [parcours du bestiaire](../../README.md#incantations-et-cartes--3a6b) permet de retrouver les deux gestes dès les deux premiers tours. La liste s’ouvre sous les cercles pour laisser les adversaires et leurs intentions visibles. Les icônes restent accessibles à la souris et au clavier. Hors visée, depuis un cercle, utiliser Entrée ou la flèche bas pour parcourir les lignes et Échap pour refermer la liste. Le socle déplace temporairement les intentions qui le chevaucheraient.

| Contrôle | Scénarios |
| --- | --- |
| [Logique](../../tests/casting_ui_checks.gd) | 32 graines sur les trois classes, revanches, délais, choix, conservation des générateurs |
| [Mouvements](../../tests/card_motion_visuals.gd) | Pioche, carte jouée sans attendre, départs simultanés, mélange, épuisement, effets réduits |
| [Socle](../../tests/discard_visuals.gd) | Sélection, remplacement, retrait, annulation, confirmation, reprise, main de 14 cartes et emprise des intentions |
| [Cercles](../../tests/casting_ui_visuals.gd) | Délais identiques ou différents, ordre de quatre sorts, choix de deux exemplaires identiques par clic ou flèche, annulation, clavier, effets recalculés, valeurs incertaines, cibles, passage direct au cercle après reprise d’une redirection, pulsation et éclat |

Le [suivi](PROGRESS.md) distingue les contrôles techniques et la réception du joueur.
