# Atelier · Acteurs des cycles de l’abbaye

Le 22 décembre 2026, le joueur demande de retravailler les huit silhouettes et leur mouvement à partir du [Guetteur](../watch.png). Les poses polygonales du premier essai ont été remplacées pour retrouver les grands aplats d’ombre, le trait noir et les plis du modèle. Le joueur a validé cette version après la reprise des mains et des poignets. La copie `abbaye-cycles` conserve les formes précédentes.

## Sources à conserver

Les quatre planches originales sur fond transparent ont été générées pour Veille par l’orchestrateur avec ImageGen, d’après le Guetteur du projet. Conserver chacune avec sa métadonnée Godot `.import` et les scripts avec leurs `.gd.uid`. La découpe est réalisée par la vue, sans altération des sources.

- [Visages](visages.png) et [habits](habits.png) donnent les capuchons, masques et manteaux. Le Pénitent utilise un contour de découpe pour exclure une mèche de la silhouette voisine.
- [Ombres](ombres.png) fournit la cage thoracique, les membres et la queue du Chien de fosse. Le visage conserve une mandibule distincte et animée.
- [Reliques](reliques.png) fournit les têtes d’outils du Croque-mort, du Bourreau et du Grand Sonneur, avec la cloche de ce dernier. Les fissures suivent leurs pivots respectifs.
- Les manches réutilisent la [planche des membres](membres.png) du projet. Les deux mains, la flamme, les sangles, les maillons et les éclats sont dessinés en GDScript.

## Raccord

Instancier [abbey_cycles.tscn](abbey_cycles.tscn), appeler `configure(unit.model)` avant l’ajout au plateau et suivre le contrat de [Procession](procession.gd). Le tableau `CLIPS` de [l’acteur](abbey_cycles.gd) associe les identifiants aux actions. Chacun accepte aussi `hurt` et `death`.

- `place(slot, count)` ancre les pieds à 432 et le repère d’intention à 200 dans la scène logique. La respiration ne déplace aucun de ces marqueurs.
- `sync_state(unit)` restaure la pose sans rejouer l’action. La phase 2 présente directement le bronze fendu du Grand Sonneur. Pour une pose immobile, synchroniser, puis désactiver `motion` et ne pas lancer d’action.
- `play_action(key, destination, duration)` et `seek_action(elapsed)` présentent le résultat reçu. Le plateau pilote le temps comme pour les autres acteurs. Aucun calcul de combat, d’état persistant ou de tirage.

## Repères de contrôle

[Les bras](cycle_figures.gd) s’articulent à l’épaule et au coude. [Les prises](cycle_hands.gd) suivent le point de contact de leur outil. Leur orientation dépend de l’avant-bras et le poignet reste sous le revers de la manche. Les signaux `arm_drawn` et `hand_drawn` exposent ces mêmes points aux contrôles des poses. Sur les silhouettes tournées vers la gauche, le bras gauche est au premier plan. Les vues du dos de la main et de la paume ont des pouces distincts. Vérifier le retour du pouce et les quatre doigts, la continuité manche, poignet et main, ainsi que les occultations en mouvement.

| Acteur | Contrôle graphique |
|---|---|
| [Chien de fosse](cycle_enemies.gd) | Pattes au sol, côtes en relief, mâchoire mobile, anneau brisé au bout de la chaîne. |
| Pénitent | Genoux à terre et pied replié, fouet retenu à la poitrine, main droite détendue. |
| Croque-mort | La gauche tient la pelle tordue, la droite suspend la lanterne par son anse. |
| Moine aux chaînes | Deux prises, maillons de face et de chant, extrémité armée portée par le bras gauche. |
| Enfant de cire | Les mains ouvertes suivent les avant-bras, la flamme suit la mèche. |
| [Bourreau](cycle_elites.gd) | Hache traînée par la main gauche, droite libre, condamnations clouées au dos. |
| Prieur | Poignets liés derrière la taille, mains visibles au-delà du dos, parchemins devant et derrière la robe flottante. |
| [Grand Sonneur](cycle_boss.gd) | Joug aux épaules, cloche suspendue, main droite plus près de la masse du battant, gauche sous la droite. Fissures froides après transformation. |

La cadence de respiration, l’appel, le contact, l’inertie des tissus et le retour à l’appui dépendent de l’acteur et du mouvement annoncé. La réaction à l’impact et les effets de dispersion sont purement visuels. Contrôler en jeu la superposition des armes longues lors des frappes et les intentions à un, trois et cinq adversaires. Les vues de détail isolées servent à vérifier les prises, les bords de ces cadrages peuvent couper l’extrémité d’une arme.
