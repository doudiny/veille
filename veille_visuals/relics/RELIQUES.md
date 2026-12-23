# Les douze reliques · Atelier de l’abbaye

[Décisions de 3a.5a](../../docs/veille/Veille-3a5.md) · [Dessin](relic_art.gd) · [Planche](relic_plate.gd) · [Écrans de victoire](../../src/special_reward_view.gd)

## Source et usage

Les douze dessins originaux de Veille ont été tracés pour ce lot en GDScript, à partir de contours, d’aplats et de hachures. Les sources sont intégralement dans `relic_art.gd`. Aucun fichier image externe. La typographie de la planche reprend [Lora](../OFL.txt) et la police intégrée à Godot. Les captures sont des aperçus de recette et ne sont pas chargées par le jeu.

Le dessin utilise un carré transparent de 100 unités. Instancier le script avec l’identifiant de catalogue et régler la taille du Control. Le motif reste centré, ignore les événements de souris et ne lit ni règles ni profil. Le croc se distingue de la plume par sa courbure et sa monture rouge. Le signet, le sablier et le balancier utilisent des orientations différentes. Les raretés sont indiquées par du texte et des couleurs.

## Contrôles

À la racine du projet avec Godot 4.8 standard, la commande suivante ouvre une fenêtre de rendu et produit une planche de 1 600 × 1 040 dans le répertoire isolé annoncé par Godot.

~~~sh
godot --fixed-fps 60 --disable-vsync --script veille_visuals/relics/relic_plate.gd -- --test-profile
~~~

L’écran d’élite juxtapose la relique et ses deux commandes, puis les cartes et la possibilité de passer. Le boss présente trois propositions. Le retour du journal conserve la sélection dans la vue, sans changer le reçu de victoire. Le bouton de confirmation reste inactif jusqu’à ce que tous les choix nécessaires soient faits. Les effets et la bourse affichés proviennent du moteur. Vérifier le clavier, le survol, les trois résolutions et la lisibilité sur fond de bataille dans la version intégrée.

## Gravures des paliers de classe · 3a.5c.2

Les [sept artefacts](unlock_art.gd) et les [trois emblèmes de maîtrise](../folio/mastery_motifs.gd) sont des dessins originaux en GDScript pour Veille. Ils reprennent la palette et les outils de tracé des douze reliques et des motifs du Pilleur. La [planche](unlock_plate.gd) emploie Lora sous licence [OFL](../OFL.txt) et la police de Godot. Les textes y sont indépendants des dessins. Aucune image externe ni capture n’entre dans le jeu.

Le 23 décembre 2026, le joueur valide les dix gravures en l’état. La commande suivante produit une planche de 1 600 × 1 130 dans `user://tests/`, sans ouvrir de partie. Le chemin du PNG figure dans la console.

~~~sh
godot --fixed-fps 60 --disable-vsync --script veille_visuals/relics/unlock_plate.gd -- --test-profile
~~~

Le bilan reprend les mêmes gravures que la main, le deck, les offres, les dons et l’inventaire. L’épée sur les remparts distingue la maîtrise du Guerrier, la cloche sous la lune celle du Reliquaire et la bourse aux deux dagues celle du Pilleur. Les paires gardent leurs illustrations habituelles.

Le [bilan](../../src/unlock_view.gd) présente le premier déblocage enregistré à la place du portrait. Si le reçu en contient plusieurs, parcourir les pages avec les flèches. La rareté, le coût des cartes, la portée des artefacts et les effets sont lisibles même avec les effets réduits. La relecture revient à la première page. Le bouton Continuer reste disponible pendant l’animation de la jauge.
