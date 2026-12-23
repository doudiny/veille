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

## Artefacts de départ et de rencontre · 3a.6a

**Le 23 décembre 2026, le joueur valide les six gravures, la barre et le lot jouable 3a.6a.** Les [six gravures](starter_art.gd) sont dessinées pour Veille en GDScript sur le même repère que les dix-neuf précédentes. La cire coule sur un cœur allumé. La fissure coupe la lèvre de la cloche. Le fil d’argent se déroule autour de sa bobine. Un morceau de bronze porte les vagues du puits, une chevalière conserve un visage vide et une épée rompue garde son ruban. Le [support commun](relic_art.gd) affiche désormais les 25 gravures par défaut, dans le jeu comme sur la planche. Les dix-neuf gravures précédentes restent inchangées. Sources complètes dans les scripts et leurs fichiers `.uid`. Aucun apport d’image externe. La planche utilise [Lora sous OFL](../OFL.txt) et la police intégrée à Godot.

### Aperçus sur profil isolé

Avec Godot 4.8 standard, après import, lancer la [planche autonome](artifact_plate.gd). Elle affiche les six objets et la rangée des 25 gravures à 44 px. Le chemin de la capture sous `user://tests/` figure dans la console.

~~~sh
godot --fixed-fps 60 --disable-vsync --script veille_visuals/relics/artifact_plate.gd -- --test-profile
~~~

Ajouter `--details` après `--test-profile` pour observer le vol, la pulsation, l’usage consommé, le compteur et le détail au focus. Ajouter à la place `--inventory` pour voir neuf tuiles à 1 280 × 720. Ces deux maquettes utilisent des états et des provenances d’exemple, sans partie ni tirage.

### Raccord

- La [barre](../../src/artifact_bar_view.gd) reçoit les identifiants déjà ordonnés, les provenances, les états et le rappel sans argument d’ouverture de l’inventaire. `setup` et `update_states` affichent un état immobile. Dans chaque état, `spent` assombrit l’icône et une valeur de `count` inférieure à zéro masque le compteur. Tout l’espace à droite des objets laisse passer les clics.
- Prévoir 44 px de haut. La largeur disponible réduit d’abord les intervalles de 6 à 0 px puis les icônes. Pour 25 objets, 600 px donnent 24 px par icône et 800 px en donnent 32. Les graduations du Balancier dépassent son dessin de référence, ce qui justifie son cadrage plus petit dans la barre et dans l’inventaire.
- Appeler `arrive(id, global_source)` après le gain, sur une barre déjà en scène et sans parent qui découpe ses enfants. La [copie volante](../../src/artifact_flight_view.gd) rejoint sa case en 0,45 seconde depuis le centre de l’objet en coordonnées globales du canevas. L’écran hôte attend la fin du vol avant de passer à la carte. Une activation réelle appelle `pulse(id)`. Les effets réduits gardent uniquement un éclairage bref. La reprise se limite à afficher l’état fourni.
- Le survol et le focus ouvrent la même [infobulle](../../src/artifact_tip_view.gd). En combat uniquement, régler `bar.combat_layout = true` pour la centrer sous les jauges et les intentions. Sur les autres écrans, elle suit l’icône. L’[inventaire](../../src/relic_inventory_view.gd) accepte les provenances comme quatrième argument facultatif. Le raccourci reste disponible sur la carte même quand la barre est absente.
