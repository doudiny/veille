# Veille · Direction artistique et narration

[Univers](UNIVERS.md) · [Exploration](EXPLORATION.md) · [État des intégrations](PROGRESS.md)

Ce guide donne les intentions visuelles et les critères de contrôle. Le brief historique ne commande aucune nouvelle livraison.

## Le sanctuaire

Depuis des siècles, la mort fonctionne mal. L’âme garde la mémoire de certaines vies. Le corps lui prête ses gestes. Le Fossoyeur présente les dépouilles et tient le sanctuaire. Quelques habitants reconnaissent l’âme sous un autre visage. L’humour noir vient de la banalité du surnaturel pour les habitants. Exemple de ton tiré du [carnet d’univers](UNIVERS.md) — « Trois corps aujourd’hui. Deux sont encore relativement frais. »

Laisser les objets et les lieux raconter ce qui s’est passé. La corde, les coups sous le puits et le nom cousu au poignet du Sonneur relient un choix à sa conséquence. Garder une issue accessible à chaque peuple, même lorsqu’une option de dialogue dépend du corps.

## Repères visuels

Fantasy gothique dessinée en 2D. Partir des silhouettes déjà retenues dans le projet, du Guetteur, du Guerrier, du Mage C2 et du Déterreur B. Les références d’ambiance évoquées sont Hollow Knight, Dark Souls et Esoteric Ebb. Concevoir des personnages, costumes, icônes et décors originaux. Préférer les silhouettes franches, les ombres en aplats, les hachures regroupées et un grain discret. Éviter la brillance uniforme, les ornements répétitifs et les détails illisibles en jeu.

La carte ressemble à une note du Fossoyeur sur la garde d’un registre funéraire. Encre bleu-noir, pierre désaturée, ivoire, cire ocre et rouge sombre réservé au boss. Cloître et cimetière en bas, nef effacée en haut. Garder le centre lisible. Placer chemins, nœuds et brume sur des couches indépendantes. Le recul de la brume conserve la position des lieux. Lora pour les intitulés, textes séparés des images, icônes lisibles à 24, 32 et 48 px.

## Combat et mouvement

| Acteur | Lecture à préserver |
|---|---|
| Sonneur sans langue | Silhouette étroite. Le bassin amorce le coup et le poids du battant entraîne les épaules. |
| Sœur des cendres | Silhouette triangulaire basse. L’encensoir suit les mains avec un léger retard. Distinguer soin, purification et Faiblesse. |
| Porte-cercueil | Masse inclinée puis corps redressé. Les sangles relient les deux formes. Restaurer directement la forme libérée à la reprise. |
| Sonneur noyé | Variante lisible en gris, robe alourdie, corde et frappe en deux temps. Sa présence dépend du récit. |

Scène logique de 1280 × 720. Réserver le bas aux cartes et l’espace au-dessus des têtes aux intentions individuelles. Vérifier à un, trois et cinq ennemis. Stabiliser ligne de sol et cadres de ciblage pendant la respiration. Animer les articulations, dessiner les poses qui modifient la silhouette et vérifier la prise des accessoires. Prévoir une présentation immobile.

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
| Départ et peuple | [18 illustrations](../../veille_visuals/folio/depart/index.gd) pour les quatre modèles du Guerrier, les cinq du Mage, les quatre du Pilleur et les cinq peuples initiaux. |
| Guerrier | [24 illustrations](../../veille_visuals/folio/guerrier/index.gd) pour les récompenses. Le heaume de secours reste hors du catalogue. |
| Mage | Les 29 récompenses portent un motif de reliquaire partagé. Les cinq cartes de départ conservent leurs illustrations individuelles. |
| Souvenir noyé | Motif provisoire, distinct des cartes du Mage. La croix signale une Malédiction. |

Le [bouton](../../src/card_button.gd) transmet le [résumé de la carte](../../src/card_summary.gd) au [cadre](../../veille_visuals/folio/folio.gd). La vue utilise l’identifiant du modèle pour retrouver le dessin et la projection de l’exemplaire pour son coût et ses effets. Les chiffres d’exemple du banc graphique restent hors du jeu. Comparer les mains, les offres et les détails avec le [parcours de contrôle](../../README.md#essayer-les-cartes-du-reliquaire).

Le joueur a évoqué « Le Reliquaire » comme nom possible du Mage. La classe conserve son nom et la clé `mage` en attendant une décision distincte.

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
