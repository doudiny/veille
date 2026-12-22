# Les rencontres de l’abbaye · 3a.3

Les trois adversaires utilisent [l’acteur de la galerie](abbey_cycles.gd), les phases et les intentions déjà calculées par le jeu. Les silhouettes de survol copient la pose visible, y compris la classe imitée et l’écoute. La reprise appelle `sync_state` et restaure la posture sans rejouer le son.

## Sources

- [Sonneur noyé](event_ringer.gd) · Le visage et l’habit sont repris de la quatrième colonne de [la gravure historique](office_grave.png). Le joug, la cloche de bronze et son battant articulé sont dessinés dans le script. L’écoute immobilise la cloche. Les trois coups étouffés sont synthétisés en mémoire par l’acteur au début de l’écoute en combat. Le modèle historique de la quête reste séparé.
- [Frère sans visage](event_brother.gd) · L’habit utilise la robe du Confesseur, dernière colonne de la première ligne de la [planche du Chœur](choeur_habits.png). Le masque de cire, les métamorphoses, la capuche et la serpe sont des tracés originaux. L’épée reprend [la géométrie du Chœur](choir_figures.gd). En phase II, le portrait au repos reprend la classe fournie par le combat.
- [Dernier fidèle](event_knight.gd) · Le fond de l’armure utilise la troisième tenue de la même ligne. Les couches de cire, les plaques, le visage, la lanterne et la lance sont dessinés pour cet acteur. L’extinction de la mèche précède la seconde prise de lance. La main arrière et la main avant partagent alors le repère du manche.
- Les deux planches de Veille ont été produites antérieurement avec ImageGen. Leurs fichiers et leurs imports restent intacts. Les autres éléments sont tracés en GDScript pour ce lot sans dépendance graphique ou sonore externe.

## Contrôle

Les [bras](event_figures.gd) et les [mains](cycle_hands.gd) partagent un point au poignet. L’arme se dessine entre la manche et les doigts. Vérifier des deux côtés la continuité, le pouce, la prise et les changements de pose. Contrôler notamment le contact des deux mains au visage et le passage de la lanterne au manche de la lance.

Pour exporter quinze poses fixes sur le profil de test, exécuter depuis la racine du projet importé dans Godot 4.8 standard.

~~~sh
godot --fixed-fps 60 --disable-vsync --script veille_visuals/enemies/event_actors.gd -- --test-profile
~~~

La console indique le dossier isolé sous `user://tests/`. La planche `gestes.png` montre dans l’ordre le Sonneur, le Frère et ses imitations, puis les deux phases du Fidèle. Les contrôles d’attache et les vues en jeu restent séparés de cet aperçu d’atelier.
