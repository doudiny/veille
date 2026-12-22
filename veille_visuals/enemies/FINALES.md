# Atelier · Raccord visuel

## Les finales de l’abbaye · 3a.4

Rendu du lot 3a.4 validé par le joueur le 22 décembre 2026. Le portrait du sanctuaire, le bestiaire et le combat partagent [le même acteur](abbey_cycles.tscn). Les figures et les effets suivent le résultat fourni par la vue. Ils n’ouvrent aucun profil et n’utilisent aucun tirage.

### Sources et provenance

- [L’Abbé](finale_abbot.gd) porte le registre de la droite et tient la plume de la gauche. L’or de la mitre encadre une ouverture vide. À la déchirure, un cahier s’arrache, le feuillet déchiré reste dans sa main et la plume se noircit.
- [La Veuve](finale_widow.gd) relève les bras pour allumer les cierges. Les silhouettes restent dans les plis. Les flammes de la couronne virent au bleu lors du dernier deuil. Le coude gauche décrit un arc extérieur quand les mains montent.
- [Les cierges](finale_candles.gd) sont des veilleuses sans bras. Le Père porte un écu bleu, la Mère une fleur verte et l’Enfant un éclair orange. Leurs grandes flammes abritent trois visages distincts.
- Les dessins originaux de ce lot sont tracés en GDScript. Ils réutilisent les bases de robe du Confesseur et de la Pleureuse dans la [planche des habits du Chœur](choeur_habits.png), les [bras des rencontres](event_figures.gd) et les [prises des cycles](cycle_hands.gd). Le [Grand Sonneur](cycle_boss.gd) conserve [ses sources](CYCLES.md). Les planches préexistantes produites pour Veille avec ImageGen, leurs imports et leurs licences restent inchangés. Aucune ressource tierce ajoutée.

### Contrat de présentation

Appeler `configure(model)` puis `sync_state(unit)`. Pour la pose fixe, régler `motion = false` sans lancer de geste. À la reprise, `unit.ai.phase` restaure la phase directement. Les pieds restent à l’origine. Au repos, le registre est centré vers (−85, −133) par rapport aux pieds avant mise à l’échelle.

[CLIPS](abbey_cycles.gd) énumère les actions du catalogue. Les gestes suivants passent eux aussi par `play_action(key, destination, duration)`. L’appel `seek_action(duration)` termine un geste, y compris une entrée passée. La destination est exprimée dans le repère du parent.

| Acteur | Geste | Présentation |
|---|---|---|
| Tous | `hurt`, `death` | Recul, chute ou extinction. La mort masque l’acteur à la fin. |
| Trois boss | `entrance` | Entrée de deux secondes si la vue fournit cette durée. |
| Abbé, Veuve | `missing_page`, `last_grief` | Phase II à la fin du geste ou avant le geste suivant en cas d’interruption. |
| Veuve | `loss` | Brève réaction interruptible à la perte d’un cierge. |
| Cierges | `appear`, `absorb` | La flamme se forme ou rejoint le cœur de la Veuve. L’absorption masque le socle à la fin. |
| Père, Mère, Enfant | `shield`, `mend`, `strike` | Viser le cœur de la Veuve pour les deux premiers, le héros pour le troisième. |

### Vérification autonome

Depuis la copie importée sous Godot 4.8 standard, assertions actives.

~~~sh
godot --fixed-fps 60 --disable-vsync --script veille_visuals/enemies/finale_preview.gd -- --test-profile
~~~

Le [script de planches](finale_preview.gd) indique le chemin sous `user://tests/atelier_3a4_…/`. Comparer `portraits.png` aux deux phases, `cierges.png` et les gestes des boss. Les vues `*_mains.png` montrent cinq instants par geste, main gauche puis droite. Les mesures comparent les coordonnées des poignets et vérifient les deux côtés. Apprécier séparément la continuité du tracé, le poids des gestes et la lisibilité à trois résolutions dans la scène intégrée.
