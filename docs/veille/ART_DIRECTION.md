# Veille · Direction artistique et narration

### Mon incarnation · 3a.8b.1

Le [portrait](../../veille_visuals/incarnation_portrait.gd) reprend le personnage en pied et les appuis du combat devant une niche de pierre, une rosace et trois bougies. Conserver les poses, les mains et les accessoires de l’acteur. La pose reste fixe en effets réduits. La [fiche](../../src/incarnation_view.gd) réserve la colonne de gauche au personnage et au passif, la droite aux six valeurs et aux explications. Le contour doré marque la sélection, le liseré clair indique le focus clavier. Contrôler la fin des passifs longs et le défilement des explications.

### Arènes de combat · 3a.8a

Les [neuf compositions validées](Veille-3a8a.md#compositions-validées) déclinent la progression du cimetière à la nef, les lieux des trois boss et les variantes événementielles. Faire lire l’architecture entre les acteurs et sur les bords. Préserver le sol, la place des cinq intentions et la lisibilité des cartes. Dans la chapelle, distinguer les lueurs lointaines des trois cierges ciblables. Vérifier chaque ambiance immobile et animée.

Dans la chapelle, réserver dès l’entrée les trois places entre le héros et la Veuve. Son appui et son échelle restent fixes pendant l’allumage et le deuil. Faire partir les soins et les protections des cierges vers la Veuve au fond. Le nom complet de l’invocation reste accessible au survol de la bulle « Allumer les cierges ».

### Liaisons de l’abbaye · 3a.7b

Dans les deux rendus, les chemins se croisent sans pont, sans point de jonction et sans nouvelle icône. Une intersection de traits reste traversable uniquement dans le sens du trait suivi. Les sorties dorées et les sceaux gardent leur rôle. Vérifier en vue complète la séparation des diagonales à proximité des lieux et la lecture des liens sous la brume.

### Carte verticale · 3a.7a

Le [registre de l’abbaye](../../veille_visuals/cartography/CARTE.md) conserve la gravure, les sceaux et la palette existants. Deux nappes de brume laissent lire les embranchements lointains. Les sorties disponibles ont un double cerclage doré et un tracé continu. Le panneau de droite reste fixe pendant le défilement.

La lisière de la brume recule en 0,60 s après une salle. Avec les effets réduits, les nappes restent immobiles et la découverte est immédiate.

### Jets de combat · 3a.6c

[Composant et provenance](../../veille_visuals/D20.md) · [Six décisions](Veille-3a6c.md). Icosaèdre original en obsidienne, arêtes or, gravures ivoire. Le 6 et le 9 sont soulignés. L’aura suit la face naturelle, même si la Chance la modifie. La valeur corrigée et la conséquence restent écrites sous chaque dé. Le survol et le focus ajoutent un anneau et deux repères. Les intentions s’effacent pendant le jet. Les barres attendent la révélation du dernier résultat animé pour afficher les nouvelles valeurs.

### Incantations et cartes · 3a.6b

Les [cercles et leurs huit signes originaux](../../veille_visuals/INCANTATIONS.md) occupent la gauche de la jauge du personnage. Les glyphes restent droits pendant la rotation du pourtour. Le petit chiffre affiche le nombre de tours restants, y compris si deux sorts ont le même délai. La position, la mise en évidence du cercle et la ligne survolée permettent de les distinguer. La liste illustrée s’ouvre sous les cercles. Pendant la visée, le cercle ciblé s’éclaire et un résumé remplace la liste. Elle recouvre temporairement le corps du personnage et laisse les ennemis visibles. La ligne survolée éclaire les cibles, y compris la jauge du personnage si le sort le concerne. La défausse choisie place un grand folio sur un socle de bronze, au-dessus de la main. Les intentions qui passeraient derrière le socle sont décalées pendant le choix. La pioche, les deux piles de sortie et le mélange suivent le trajet de chaque exemplaire. Le réglage des effets réduits est commun au combat, aux cartes et aux cercles.

### Artefacts · 3a.6a

Le [support des icônes](../../veille_visuals/relics/RELIQUES.md) conserve les dix-neuf gravures déjà acceptées. Le 23 décembre 2026, le joueur valide la rangée et les six gravures du sanctuaire et des rencontres. Les dessins du Cœur de cire, de la Cloche fendue, du Fil d’argent, de l’Éclat de bronze, du Sceau des oubliés et du Serment brisé s’affichent par défaut, de l’offre à l’inventaire. La planche reste disponible dans l’atelier.

Dans le combat, la rangée d’icônes se loge sous les indications de tour et d’incantation. L’infobulle se place sous les intentions et les jauges. Les autres écrans l’ancrent à l’objet. Une arrivée dure 0,45 s. Les effets réduits suppriment le vol et les changements d’échelle. L’origine reste lisible en texte, y compris lors de l’essai après la victoire.

### Gravures de maîtrise · 3a.5c.2

Les [dix gravures originales](../../veille_visuals/relics/RELIQUES.md) sont validées en l’état le 23 décembre 2026 pour la copie de test. Les trois emblèmes distinguent les légendaires de niveau 10. Le bilan reprend les illustrations du jeu et donne le texte de l’effet sur chaque page. Le niveau, le coût ou la portée et la rareté restent lisibles sans survol. Les sept artefacts emploient les mêmes dessins dans le bilan et l’inventaire.

### Reliques · 3a.5a

[Douze gravures originales](../../veille_visuals/relics/RELIQUES.md) dessinées dans Godot, avec une silhouette et des couleurs propres à chaque objet. La rareté est lisible en toutes lettres. Le joueur valide la planche le 22 décembre après révision de la Gargouille de chevet. Le 23 décembre, il valide deux retouches. À 86 px dans l’inventaire, le Clou de cercueil doit se lire de la tête martelée à la pointe sans être masqué par du bois. Pour le Missel raturé, le dos à gauche et la tranche en bas suivent un même décalage entre les plats. Pour contrôler la silhouette de la Gargouille à 440, 128 et 64 px, lancer `godot --script veille_visuals/relics/relic_plate.gd -- --test-profile --gargoyle`.

Dans l’[inventaire](../../src/relic_inventory_view.gd), les graduations du Balancier du beffroi dépassent le carré de référence du dessin. Son cadre de 64 px, centré comme les autres gravures de 86 px, laisse une marge avant le texte. Contrôler la silhouette effectivement dessinée aux trois résolutions avec le [test en fenêtre](../../tests/special_reward_visuals.gd).

[Univers](UNIVERS.md) · [Exploration](EXPLORATION.md) · [État des intégrations](PROGRESS.md)

Ce guide donne les intentions visuelles et les critères de contrôle. Le brief historique ne commande aucune nouvelle livraison.

## Les trois finales · 3a.4

[Planches et raccords](../../veille_visuals/enemies/FINALES.md) validés le 22 décembre 2026. Le portrait, l’entrée animée, la galerie et le combat utilisent les mêmes figures. Vérifier la continuité des poignets de l’Abbé sur le livre et la plume, les mains de la Veuve à l’invocation et la lisibilité des trois cierges sous leurs intentions. Le blason bleu, la fleur verte et l’éclair orange identifient leurs rôles.

## Impacts et chute du vaincu · 3a.3b

Suivre la [direction validée](Veille-3a3b.md#lire-chaque-impact). Raccorder les effets aux gestes et aux cibles réelles des deux camps. Garder le décor et les survivants visibles derrière les dialogues. Vérifier les jauges, les mains, la chronologie et la réduction des effets. Les [dix effets](../../veille_visuals/IMPACTS.md) sont tracés dans Godot. Le panneau laisse le héros à gauche en victoire et découvre le vainqueur à droite en défaite.

## Interface de combat

Le 22 décembre 2026, le joueur valide ces quatre améliorations et leur animation commune pour [3a.2b](Veille-3a2b.md). L’éventail se déploie au survol à 125 %. Les bulles adoptent le parchemin ivoire vieilli, le trait noir irrégulier et des pictogrammes colorés. La flèche fine désigne les silhouettes cerclées de blanc.

| Souhait du joueur | Contrôle attendu |
|---|---|
| Disposer les cartes en main en arc de cercle | Le centre de l’éventail est un peu plus haut que ses extrémités. Vérifier la sélection des cartes en bordure et la lecture au survol, y compris lorsque la main dépasse dix cartes. |
| Supprimer le fond derrière la main | Laisser apparaître le décor entre les cartes. Garder les coûts, l’énergie et les piles lisibles sur les zones claires comme sur les zones sombres. |
| Entourer l’ennemi visé d’un halo blanc en glissant la flèche | Remplacer le grand rectangle visible par un halo qui suit le contour animé. Conserver la surface de ciblage, la flèche et l’aperçu des effets. Vérifier la disparition du halo à l’annulation et quand la cible meurt. |
| Montrer les intentions dans des bulles de bande dessinée | Orienter la pointe vers l’adversaire concerné. Éviter les recouvrements et garder visibles les impacts multiples, les soutiens et les changements de phase. Respecter les intentions cachées. |

Dans la [version validée](Veille-3a2b.md#journal-des-ajustements-du-22-décembre-2026), la ligne de sol passe de 431 à 463. Les jauges indiquent les PV actuels et le maximum. Le cartouche turquoise du héros s’adapte à la taille du peuple et montre le blocage dans un bouclier bleu. Les jauges adverses sont rouges. L’armure reste lisible à côté. Les piles latérales dégagent le centre de l’éventail quand une carte monte. Contrôler les cinq bulles et le halo à 1280 × 720. Refaire les essais à 1600 × 900 et 1920 × 1080, au clic et en glissant. Conserver les règles de combat et le nombre de cartes autorisé en main.

## Le Chœur · 22 décembre 2026

Le joueur accepte provisoirement les dix silhouettes pour poursuivre les essais de [3a.2](Veille-3a2.md). Les gestes lui paraissent encore un peu désarticulés. Réserver à une passe ultérieure la fluidité des coudes, du buste et des prises. Les tests d’attache mesurent la continuité des formes. Ils ne mesurent ni le poids d’un geste ni son naturel.

Les [visages](../../veille_visuals/enemies/choeur_visages.png) et [habits](../../veille_visuals/enemies/choeur_habits.png) sont deux planches originales générées à partir des dessins du projet. Les [notes de montage](../../veille_visuals/enemies/CHOEUR.md) détaillent les positions et l’animation. Les tons des manches suivent chaque costume. Le Saint sépare la main libre de la garde de l’épée. Dans la galerie, après la disparition du compagnon, le survivant se recentre avec sa seule ombre.

<details>
<summary>Consignes de génération ImageGen · sources transparentes, cinq colonnes et deux rangées</summary>

Visages, avec la référence [Cycles](../../veille_visuals/enemies/visages.png).

~~~text
Create one original transparent sprite atlas for the dark fantasy abbey of the game Veille. The supplied project artwork is a STYLE and anatomical orientation reference ONLY. New character parts for the same game, angular expressionist woodcut silhouettes, exaggerated taper, large triangular chunks of pitch-black shadows, restrained weathered solid color shapes, crisp bold black contours, elegant graphic read at tiny size, same ink and paper grain as reference. Use exactly TEN (10) disconnected individual sprites, precisely 5 columns and 2 horizontal rows, each sprite centered in its own equal cell. Strictly ordered left to right. Single part per cell. Leave clear TRANSPARENT gaps between all pieces in BOTH directions; keep all 10 pieces completely inside the image. No background, no text or labels, no frames, no floor or shadow, no haze. Three quarter view facing toward viewer's LEFT like the reference. Match the reference's amount of details. Wide horizontal, aspect 2.5 to 1. HEADS ONLY from crown to chin with short collar, no torsos or hands, all ten equally scaled. ROW 1: (1) The Weeper, long desaturated peacock teal mourning veil, ivory porcelain crying mask with two long black teardrops, amber eyes. (2) Blind copyist, bent parchment ochre hood, linen bandage across eyes, long wispy white beard, black raven feather tucked behind ear. (3) Choir knight, heavy blue-black steeled sallet with a gold vertical fleur-de-lis visor with thin amber eye slit and short crimson plume. (4) Dissonant cantor, angular wine-purple cowl, open howling mouth shaped like a golden pipe organ bell, three short gold pipes like a crown. (5) Confessor, severe chalk ivory and ink-black pointed cleric hood with black mask, riveted gold zipper for closed mouth and tiny amber eyes. ROW 2: (1) Saint, serene marble stone male statue head with broken gold halo, eyes closed, tightly curled antique hair and gold cracks, no neck or injury. (2) Matron, fierce wizened crooked female face under a russet veil crowned by small dog teeth, dark brown fur trim and golden amber eyes. (3) Devourer of Names, towering indigo shroud enclosing a void with one monstrous jagged ivory tooth-lined vertical black maw, bright ink blue highlights. (4) The Scribe, narrow emerald green hood, pale ivory sharp long-nosed mask with a small round golden monocle over one glowing eye, single white quill. (5) His twin the Eraser, same long narrow silhouette in dark red hood but mask is black with three thick red slash-like paint marks across eyes, single black quill.
~~~

Costumes, avec la référence [Cycles](../../veille_visuals/enemies/habits.png).

~~~text
Create one original transparent sprite atlas for the dark fantasy abbey of the game Veille. The supplied project artwork is a STYLE and anatomical orientation reference ONLY. New character parts for the same game, angular expressionist woodcut silhouettes, exaggerated taper, large triangular chunks of pitch-black shadows, restrained weathered solid color shapes, crisp bold black contours, elegant graphic read at tiny size, same ink and paper grain as reference. Use exactly TEN (10) disconnected individual sprites, precisely 5 columns and 2 horizontal rows, each sprite centered in its own equal cell. Strictly ordered left to right. Single part per cell. Leave clear TRANSPARENT gaps between all pieces in BOTH directions; keep all 10 pieces completely inside the image. No background, no text or labels, no frames, no floor or shadow, no haze. Three quarter view facing toward viewer's LEFT like the reference. Match the reference's amount of details. Landscape format 3:2. TEN HEADLESS ARMLESS COSTUMES ONLY for articulated puppets. Each costume is a single long full-length tall vertical unified silhouette, hunching slightly left, open neck socket near the upper left, sturdy chest at top, flowing or tattered skirt cut off at ground as in the reference. Keep the neck area black, no faces, heads, arms, hands, shoes, or weapons. Never draw arm stubs nor dangling loose sleeves. ROW ONE: 1 slim weeping mourner's desaturated peacock teal flowing veil dress with black tears embroidered, narrow golden cord. 2 hunched copyist's ochre brown shabby patched robe with parchment scrolls on the belt and ink stains. 3 imposing choir knight with midnight-blue dark plate armor cuirass, gold fleur de lis and torn deep red tabard over layered chainmail skirt. 4 sculpted wine-purple church cantor's vestment with short gold organ pipes at the shoulders. 5 austere ink-black confessor cassock with long off-white pointed scapular and tiny wax seal. ROW TWO: 1 glorious antique marble saint's cracked chalk-white and gold armor with deep gold ochre sash and tattered pale flowing skirt, no head or halo. 2 stocky matron's russet dress with dark brown fur mantle and teeth-and-chain belt. 3 towering devourer's ragged indigo void robes with a spiral of shredded dark paper and ink-blue highlights. 4 emerald-green scribe's layered angular uniform with creamy ivory stole and leather satchel belt. 5 his twin the eraser wearing nearly identical ochre-trimmed uniform in deep red, black ink smeared across the skirt and dark leather belt.
~~~

</details>

## Le sanctuaire

Depuis des siècles, la mort fonctionne mal. L’âme garde la mémoire de certaines vies. Le corps lui prête ses gestes. Le Fossoyeur présente les dépouilles et tient le sanctuaire. Quelques habitants reconnaissent l’âme sous un autre visage. L’humour noir vient de la banalité du surnaturel pour les habitants. Exemple de ton tiré du [carnet d’univers](UNIVERS.md) — « Trois corps aujourd’hui. Deux sont encore relativement frais. »

Laisser les objets et les lieux raconter ce qui s’est passé. La corde, les coups sous le puits et le nom cousu au poignet du Sonneur relient un choix à sa conséquence. Garder une issue accessible à chaque peuple, même lorsqu’une option de dialogue dépend du corps.

## Repères visuels

Fantasy gothique dessinée en 2D. Partir des silhouettes déjà retenues dans le projet, du Guetteur, du Guerrier, du Reliquaire C2 et du Déterreur B. Les références d’ambiance évoquées sont Hollow Knight, Dark Souls et Esoteric Ebb. Concevoir des personnages, costumes, icônes et décors originaux. Préférer les silhouettes franches, les ombres en aplats, les hachures regroupées et un grain discret. Éviter la brillance uniforme, les ornements répétitifs et les détails illisibles en jeu.

La carte ressemble à une note du Fossoyeur sur la garde d’un registre funéraire. Encre bleu-noir, pierre désaturée, ivoire, cire ocre et rouge sombre réservé au boss. Cloître et cimetière en bas, nef effacée en haut. Garder le centre lisible. Placer chemins, nœuds et brume sur des couches indépendantes. Le recul de la brume conserve la position des lieux. Lora pour les intitulés, textes séparés des images, icônes lisibles à 24, 32 et 48 px.

## Combat et mouvement

| Acteur | Lecture à préserver |
|---|---|
| Sonneur sans langue | Silhouette étroite. Le bassin amorce le coup et le poids du battant entraîne les épaules. |
| Sœur des cendres | Silhouette triangulaire basse. L’encensoir suit les mains avec un léger retard. Distinguer soin, purification et Faiblesse. |
| Porte-cercueil | Masse inclinée puis corps redressé. Les sangles relient les deux formes. Restaurer directement la forme libérée à la reprise. |
| Sonneur noyé | Variante lisible en gris, robe alourdie, corde et frappe en deux temps. Sa présence dépend du récit. |

Scène logique de 1280 × 720. Réserver le bas aux cartes et l’espace au-dessus des têtes aux intentions individuelles. Vérifier à un, trois et cinq ennemis. Stabiliser ligne de sol et cadres de ciblage pendant la respiration. Animer les articulations, dessiner les poses qui modifient la silhouette et vérifier la prise des accessoires. Prévoir une présentation immobile.

Les [trois acteurs de 3a.3](../../veille_visuals/enemies/RENCONTRES.md) sont intégrés sur `main`. L’onglet Événements montre le Sonneur noyé au joug de bronze, le Frère et le Fidèle. Sur le Sonneur, vérifier l’immobilisation de la cloche à l’écoute, les trois coups étouffés et la reprise silencieuse. Les sources du modèle historique restent intactes.

### Frère sans visage

**Direction validée le 22 décembre 2026 pour [3a.3](BESTIAIRE.md#frère-sans-visage).** Moine anormalement grand et maigre, légèrement courbé. Des coulures de cire ivoire marquent sa robe monastique noire. Deux creux à peine visibles suggèrent les yeux sur un visage lisse. Garder à l’Abbé sans visage la stature imposante et la mitre cérémonielle.

La respiration est presque imperceptible. Au moment du vol, la tête s’incline. Des lettres d’encre accompagnent les murmures de la confession. À la transformation, les deux mains façonnent lentement la cire du visage. Vérifier le côté de chaque pouce, la continuité des poignets avec les manches et les prises pendant tout le geste. Garder la robe reconnaissable dans chaque imitation.

| Corps actuel imité | Détail visible en combat |
|---|---|
| Guerrier | Épaulière et épée grossièrement façonnées dans la cire. |
| Reliquaire | Fissures lumineuses et éclats de cristal. |
| Pilleur de tombes | Capuche déformée et lame recourbée. |

Le [Visage de cire](BESTIAIRE.md#victoire-au-confessionnal) obtenu après le combat évoque la dernière incarnation décédée. Avant la première mort, il reste entièrement lisse.

### Dernier fidèle

**Direction validée le 22 décembre 2026 pour [3a.3](BESTIAIRE.md#dernier-fidèle).** Ancien chevalier religieux voûté, presque agenouillé. Armure de fer sous la cire blanche, visage humain émacié, longue lance cérémonielle et petite lanterne suspendue contre la poitrine. La lumière chaude vacille.

À 38 PV ou moins, il éteint sa mèche. La cire se fissure et tombe par plaques tandis qu’il se redresse. La lumière chaude disparaît. Dessiner les deux prises de lance, pouces opposés et poignets attachés aux avant-bras, puis accélérer les attaques. Contrôler les poses de transition et de retour au repos.

## Essai des adversaires de l’abbaye

**Révision du 22 décembre 2026.** Le joueur demande de partir du [Guetteur](../../veille_visuals/watch.png), conservé à l’identique avec sa lanterne. Les douze autres modèles du [bestiaire](BESTIAIRE.md) partagent un dessin commun au portrait et au combat, validé après correction des mains. Comparer la silhouette, les plis très noirs et les accents de lumière, puis la préparation, la frappe et le retour à l’appui.

Les [quatre planches des cycles](../../veille_visuals/enemies/CYCLES.md) et [la planche des quatre adversaires historiques](../../veille_visuals/enemies/office_grave.png) sont des créations pour Veille avec ImageGen d’après le dessin original du Guetteur. Garder les PNG transparents et les métadonnées d’import avec mipmaps. Les [raccords des acteurs historiques](../../veille_visuals/enemies/engraving.gd) conservent les planches de membres et d’accessoires. La main gauche présente son dos au spectateur. La main droite fermée montre ses doigts repliés et le pouce devant l’index. La découpe de paume s’arrête au poignet pour éviter de doubler l’avant-bras. Le battant des deux sonneurs reste suspendu aux deux mains. L’encensoir de la Sœur décrit un arc sous ses poignets. Le Porte-cercueil tend ses sangles avant de les lâcher. Les sources précédentes restent disponibles.

Les silhouettes doivent rester lisibles au repos, en action et dans la sélection. Le joueur demande une attention particulière aux mains. Contrôler la position du pouce selon le côté et l’orientation de la paume, la continuité du poignet avec la manche, les doigts qui se referment autour du manche et le passage de l’objet entre paume et doigts. Examiner le repos et le point de contact à grande taille, puis vérifier la silhouette en jeu. Les mains du Prieur sont liées derrière son dos. Le joueur a validé les dessins après correction des mains dupliquées et des poignets détachés des manches.

**Contrôle des mains.** Chaque bras et chaque main donnent leurs repères au moment du dessin. Le [test en fenêtre](../../tests/bestiary_motion.gd) contrôle la présence des deux côtés, la coïncidence des poignets et un chemin continu de pixels opaques du coude à la paume. Les vêtements ou les armes peuvent cacher une rupture. Examiner aussi les paires gauche et droite de `mains-repos.png` et `mains-<modèle>.png`. Vérifier en particulier le lever du battant, les griffes à la libération, l’anse de la lanterne, la chaîne et le passage de la hache devant la main libre.

## Cartes du Reliquaire

**Retour du joueur du 21 décembre 2026.** Le joueur a validé le lot et garde les illustrations actuelles pour le moment. Il trouve les cartes difficiles à distinguer par leur dessin. Si les illustrations sont retravaillées, vérifier en priorité qu’on reconnaît les cartes côte à côte à leur taille de jeu.

Le cadre B du Reliquaire associe une ogive de vitrail, un filet de laiton et un cartouche bleu-noir. Il sert en combat, dans les piles du deck et à la remise des récompenses. Les illustrations ne contiennent ni texte ni valeur de jeu. La police [Lora](../../veille_visuals/OFL.txt) est commune aux cartes et à l’abbaye.

| Famille | Visuel |
|---|---|
| Départ et peuple | [18 illustrations](../../veille_visuals/folio/depart/index.gd) pour les quatre modèles du Guerrier, les cinq du Reliquaire, les quatre du Pilleur et les cinq peuples initiaux. |
| Guerrier | [24 illustrations](../../veille_visuals/folio/guerrier/index.gd) pour les récompenses. Le heaume de secours reste hors du catalogue. |
| Reliquaire | Les 29 récompenses portent un motif de reliquaire partagé. Les cinq cartes de départ conservent leurs illustrations individuelles. |
| Souvenir noyé | Motif provisoire, distinct des cartes du Reliquaire. La croix signale une Malédiction. |

Le [bouton](../../src/card_button.gd) transmet le [résumé de la carte](../../src/card_summary.gd) au [cadre](../../veille_visuals/folio/folio.gd). La vue utilise l’identifiant du modèle pour retrouver le dessin et la projection de l’exemplaire pour son coût et ses effets. Les chiffres d’exemple du banc graphique restent hors du jeu. Comparer les mains, les offres et les détails avec le [parcours de contrôle](../../README.md#essayer-les-cartes-du-reliquaire).

Le 23 décembre 2026, le joueur confirme le nom **Reliquaire** pour la classe auparavant appelée Mage. Conserver la clé `mage`, le portrait, la palette violette et les motifs approuvés. La légendaire de maîtrise possède son propre emblème.

## Motifs du Pilleur

Pour les [37 récompenses du lot 2c.2e](PILLEUR.md#arbitrages-du-lot-2c2e), le joueur a validé six motifs provisoires le 21 décembre 2026. Choisir le motif selon la mécanique dominante de chaque carte. Conserver les illustrations de départ.

| Mécanique | Motif |
|---|---|
| Contrats | Parchemin scellé |
| Avarice | Coffre |
| Mises | Pièces d’or |
| Hasard | Dé à vingt faces |
| Cadavres | Crâne |
| Techniques | Dague |

Les [six dessins](../../veille_visuals/folio/rogue_motifs.gd) sont tracés en GDScript. Les mises et dépenses utilisent les pièces, les effets liés à la réserve d’or le coffre. Les trois Malédictions de combat reprennent le médaillon existant. Les [essais en fenêtre](../../tests/rogue_general_visuals.gd) couvrent les six dessins en main et dans les offres des graines 1, 2, 4 et 7. La lisibilité en partie attend le retour du joueur. Les illustrations définitives restent à définir.

## Passage de Design au jeu

Design prépare les scènes autonomes, sources et repères de pose dans un espace séparé. L’intégration compare les fichiers en place, préserve les changements des autres sessions et importe uniquement les ressources utiles. Garder les licences de police et contrôler les données de poses à l’export. Le moteur calcule et sauvegarde. La vue synchronise un état chargé ou présente une action déjà résolue. Interrompre une animation ne modifie aucun dégât.

La présentation de carte reçoit uniquement les informations visibles. Vérifier les sorties sélectionnables, le focus, les secrets, le zoom et le rendu de secours. Pour les détails, voir le [brief d’abbaye](archives/Veille-DA-Abbaye.md) et le [contrat de carte](Veille-2c1-bis.md). Les ressources graphiques elles-mêmes restent dans le projet local.
