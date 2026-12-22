# Effets de combat · 3a.3b

Les [tracés](impact_figures.gd) ont été dessinés directement en GDScript pour Veille. Les contours encrés, l’ivoire, le bronze et les signes de soin, d’armure et de Rage reprennent le langage des [intentions](../src/intent_icons_view.gd). L’[atelier](impact_preview.gd) utilise le [Frère sans visage](enemies/RENCONTRES.md) et la police Lora du projet. Aucune texture supplémentaire.

## Raccord au plateau

Installer [CombatImpacts](combat_impacts.gd) comme enfant de la vue de combat, dans son repère à 1280 × 720. Appeler `burst(kind, at, facing)` au contact, avec le centre du torse et la direction d’arrivée de l’attaque (+1 sur un adversaire et −1 sur le héros). Le bouclier se décale vers l’attaquant. Les signes d’état se décalent dans l’autre sens pour ménager le centre du corps.

| Clé | Geste |
|---|---|
| `slash` | Entaille ivoire et fil d’or |
| `critical` | Entaille plus large bordée de feu, éclats et secousse amortie |
| `shield` | Écu bleu translucide, losange et reflet montant |
| `block` | Étincelles sur l’écu |
| `break` | Fracture de l’écu en deux pans et fragments |
| `heal` | Croix et particules vertes ascendantes |
| `poison` | Crâne et volutes vert mousse |
| `magic` | Éclats de cristal à six branches |
| `debuff` | Œil violet descendant |
| `rage` | Flamme et pulsation rouge |

Chaque appel reconnu émet `emitted(kind, at)` immédiatement. Pour une salve, émettre un appel par impact au même point. L’animation décale les frappes de 72 ms et alterne les directions. Le décalage maximal de 240 ms laisse une fin commune aux frappes très nombreuses. Les frappes sur des cibles différentes gardent leur simultanéité. Les symboles d’armure et d’état peuvent apparaître pendant le coup.

Relier `shake(offset)` au décalage de la scène depuis sa position de repos. Le déplacement relatif au repos est amorti pendant 140 ms, puis revient à zéro. Le mode `reduced` conserve des signes plus petits, en pose fixe avec fondu, et supprime la secousse. `busy()` indique la présence d’effets. Appeler `clear()` lors d’une reprise ou d’une suspension pour effacer le dessin et restaurer le repos. Aucun effet ne modifie les tirages, les gains ou les sauvegardes.

## Atelier

Depuis la racine après import par Godot 4.8 standard, avec assertions actives et rendu en fenêtre, exécuter la commande suivante.

```sh
godot --fixed-fps 60 --disable-vsync --script veille_visuals/impact_preview.gd -- --test-profile
```

Le dossier isolé `user://tests/impacts_…` reçoit deux planches, `impacts.png` et `reduits.png`. L’atelier vérifie les dix départs, la secousse en mode normal, son absence en mode réduit, une salve de cinq impacts et l’arrêt. Le placement sur chacun des deux camps et la synchronisation avec les actions réelles se contrôlent ensuite dans le jeu intégré.
