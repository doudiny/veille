# Incantations et défausse · 3a.6b

[Décisions du joueur](../docs/veille/Veille-3a6b.md) · [Direction artistique](../docs/veille/ART_DIRECTION.md)

## Cercles du Reliquaire

À la demande du joueur, chaque exemplaire en attente possède son propre cercle. Le [composant CastingRing](../src/casting_ring_view.gd) occupe 140 × 144 unités logiques à gauche de la jauge, à partir de (10, 102). Ses disques de 64 px se lisent de gauche à droite, puis de haut en bas dans l’ordre de lancement. Chaque pourtour tourne indépendamment du signe central.

La pastille du cercle et celle de la vignette indiquent le nombre de tours restants. Deux exemplaires à un tour affichent chacun **1**. Quand un sort attend une redirection à zéro tour, les pastilles portent **0** et la ligne indique **Prêt**. La position et le surlignage permettent de distinguer les exemplaires de même délai.

Le survol d’un cercle ouvre la [liste](../src/casting_list_view.gd) et souligne la ligne correspondante. Elle se situe sous les jauges, à gauche des intentions, entre x = 10 et 424 et entre y = 268 et 466. Un couloir permet de rejoindre les lignes sans bloquer les contrôles sous le pointeur. Le focus sur le groupe ouvre la première ligne. Utiliser les flèches gauche et droite pour parcourir les exemplaires, puis Entrée ou la flèche vers le bas pour atteindre la ligne choisie. Échap ferme la liste. La ligne transmet à la vue de combat la projection de la cible reçue et un dictionnaire vide à la sortie. La consultation ne lit ni le profil ni les générateurs.

Le raccord utilise `slot_center(instance_id)` pour le centre global d’un disque et `spell_at(point)` pour l’exemplaire sous le pointeur en coordonnées globales. Ce dernier retourne −1 hors des disques, y compris dans les intervalles. Pendant la visée, `set_targeting(true, hovered)` ferme la liste et éclaire le disque ciblé d’un liseré blanc. La pastille reste le seul compteur du cercle. Le contrôleur de combat reste seul responsable des clics, du glissement, du clavier et de l’annulation. `set_targeting(false)` rétablit la consultation.

Le combat fournit pour chaque sort `instance_id`, `id`, `name`, `effect`, `target` et `delay`. Les champs `rarity` et `detail` précisent la vignette et l’infobulle. Le raccord traite les identifiants de cibles transmis dans `targets`. Le texte de l’effet et son éventuelle incertitude viennent du calcul partagé. `CastGlyph_<instance_id>` et `CastRow_<instance_id>` dessinent leur pastille avec `badge_text`, la chaîne `str(delay)`. Ils partagent le même libellé accessible, qui précise le délai en tours ou indique **Prêt**.

Utiliser `setup` seul pour reprendre une file. Après une action résolue, `animate(previous)` compare les délais par exemplaire et signale les sorties. L’éclat dure 0,34 s avant disparition du cercle résolu. Le mode réduit limite le signal à un changement de lumière de 0,14 s, sans rotation ni rayons.

## Défausse choisie

Le [socle](../src/discard_socket_view.gd) s’aligne sur le canevas logique de 1 280 × 720. La main conserve les exemplaires jusqu’à la confirmation. La sélection reçoit le modèle déjà présenté par le folio de la main et le centre global de départ. `select_card` agrandit la copie en 0,18 s et renvoie l’ancienne en 0,16 s lors d’un remplacement. `clear_selection` vide le socle. En effets réduits, la transition devient un fondu de moins de 0,1 s. Le retour et la confirmation sont les deux seules commandes locales. Le raccord peut lire `card_rect()` avant de présenter la défausse confirmée.

## Provenance et recette

Proposition visuelle du 23 décembre 2026. Les [huit signes](spell_glyphs.gd), les cercles et les marches de bronze sont des dessins originaux en GDScript. Les illustrations des lignes et de la copie proviennent du [folio existant](folio/folio.gd). Typographie [Lora sous OFL](OFL.txt) et police intégrée de Godot. Aucune nouvelle source raster.

Contrôler sur la copie intégrée la visée de deux exemplaires identiques, les pastilles à un et deux tours, le zéro à la reprise d’une redirection, les espaces entre les disques, les traversées du pointeur vers les quatre lignes, les cibles, le dernier éclat, les remplacements rapides, l’annulation permise et la reprise sans présélection. Vérifier la lisibilité à 1 280 × 720, 1 600 × 900 et 1 920 × 1 080 sur profil isolé.
