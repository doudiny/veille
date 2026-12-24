# Veille · Suivi des lots

État local au 24 décembre 2026 · Godot 4.8 stable

## 24 décembre 2026 · Mon incarnation · 3a.8b.1 sur main

Base documentaire `78031c9` sur `main`. Le joueur valide la fiche et demande son intégration sur `main`. La consigne de sélection, l’origine du total et le rôle des effets en attente sont explicités à sa demande. [Parcours F5 et commandes](../../README.md#mon-incarnation--3a8b1). La sélection des corps et les nouveaux événements restent pour les lots suivants.

- **Livraison des trois agents.** Calcul des [valeurs et effets en attente](../../src/incarnation_sheet.gd), [fiche](../../src/incarnation_view.gd) avec silhouette de combat, contrôles des sources et des interactions. Le [raccord](../../src/incarnation_access.gd) suspend la scène au lieu de la quitter. Un appui pendant une résolution reste sans effet jusqu’au retour des commandes.
- **Référence et logique.** Sur profils isolés, `godot --headless --quit` puis `godot --headless --script tests/check.gd` réussis sur la base, 55 marqueurs. Après intégration, import et démarrage réussis après typage explicite du raccourci. `godot --headless --script tests/incarnation_checks.gd` réussi. Valeurs, dialogue, seuils d’or, vols, inversions, effets consommés, historiques, reprises et générateurs contrôlés.
- **Fenêtre.** `godot --fixed-fps 60 --disable-vsync --script tests/incarnation_visuals.gd -- --test-profile` réussi à 1280 × 720, 1600 × 900 et 1920 × 1080. Graines 2 pour les trois classes, 7 pour le Pilleur humain, 3 pour l’événement, 1 pour la visée et 13 pour l’offre d’élite. Le premier examen des captures a révélé une fin de passif masquée. Régler le retour à la ligne avant de renseigner le texte a corrigé le défaut. La seconde passe contrôle l’emprise et les lignes visibles. 33 nouvelles captures. Aucune écriture de profil à la consultation, aucune perte du défilement ni du choix en cours.
- **Contrôle complémentaire hors dépôt.** Les quinze couples peuple et classe tiennent dans la colonne de gauche à 1280 × 720 sur les graines 1, 2, 3, 4, 6, 7, 11 et 16. Essai de défilement sur des listes longues préparées en mémoire. Retour aux offres ordinaires et finales aux trois formats, graines 2 et 19. Le cumul de Dextérité des paiements et des contrats du Pilleur reste présenté ensemble car le combat conserve une seule valeur.
- **Régression finale.** Le journal `node tools/veille.mjs status` associe le résultat de `node tools/veille.mjs test` à l’empreinte de la copie relue. La première livraison compte 56 marqueurs OK. Le joueur a demandé ensuite le lancement de 3a.8b.2.

## 24 décembre 2026 · Conception de 3a.8b

Sur la base `cc14796`, le joueur valide les [six orientations](Veille-3a8b.md#six-décisions-validées) et les [trois événements du Cimetière des oubliés](Veille-3a8b.md#cimetière-des-oubliés--rangs-1-à-5). Il ajoute à la Fosse un combat facultatif immédiat sans quête. Le manteau, le sacrifice du graveur et les deux autres issues de la Fosse conservent leurs valeurs. Le joueur a aussi demandé une [présentation des corps et des caractéristiques](UNIVERS.md#présentation-du-personnage) et proposé une [chaîne entre les mondes](ROADMAP.md#la-clé-et-le-coffre). Le calendrier de ces travaux reste à confirmer. Le code, les données et les sauvegardes restent inchangés.

**Contrôle documentaire.** Sous Godot 4.8 sur profils isolés, `godot --headless --quit` puis `godot --headless --script tests/check.gd` ont réussi avant et après la mise à jour, avec 55 marqueurs OK à chaque passage. Les tests portent sur le jeu existant. Les événements proposés et les interfaces à venir restent à développer et à tester.

**Arbitrages suivants du 24 décembre.** Le joueur valide le duo Croque-mort et Pénitent, le Poumon d’argile et les [trois événements du Cloître des silencieux](Veille-3a8b.md#cloître-des-silencieux--rangs-6-à-10). Le Miroir tire deux caractéristiques distinctes parmi les six. Six des neuf nouveaux événements ont désormais des règles validées.

**Fin de conception des neuf événements.** Le joueur valide les [trois événements de la Nef des dernières vêpres](Veille-3a8b.md#nef-des-dernières-vêpres--rangs-11-à-14) avec la variante B de la Rosace. Si le jet de Force échoue, perdre 1 énergie au tour 1 du prochain combat. La Force reste inchangée. Les neuf scènes et les dix-huit illustrations restent à réaliser.

**Validation du 24 décembre.** Le joueur valide [la fiche et la sélection des corps](UNIVERS.md#présentation-du-personnage) et l’ordre des quatre étapes. Il demande le commit de conception et le lancement de [3a.8b.1](Veille-3a8b1.md) avec les trois agents. Le sanctuaire, les rencontres et leurs illustrations attendent leurs lancements respectifs.

## 24 décembre 2026 · Intégration de 3a.8a sur `main`

Le joueur a validé les [arènes de l’abbaye](Veille-3a8a.md) et demandé le transfert avec un commit local. Le journal de `3a8a-arenes` a confirmé la version testée avant clôture. Les 45 fichiers ont été vérifiés par empreinte SHA-256 au transfert sur la base `3fd0cd4`. La copie d’essai est conservée.

**Correctif demandé à la réception.** Dans la chapelle, la première place passait du centre à l’avant à l’arrivée des cierges. La [vue du groupe](../../src/group_view.gd) réserve désormais trois places devant la Veuve dès le premier tour. Les acteurs, intentions, zones de visée, soins, protections, absorptions et impacts suivent les mêmes colonnes. Le nom de l’invocation reste complet au survol. Les règles, l’ordre des actions et les sauvegardes sont inchangés.

**Contrôles en fenêtre sur profils isolés.** Les [commandes du README](../../README.md#arènes-de-combat--3a8a) ont réussi sous Godot 4.8. La sélection et les reprises couvrent les neuf lieux. Sur les graines 1, 2, 10 et 49, les [arènes](../../tests/arena_visuals.gd) produisent 54 captures. Les [finales](../../tests/finale_visuals.gd) en produisent 66. Trois marqueurs OK par parcours à 1280 × 720, 1600 × 900 et 1920 × 1080. Les contrôles portent notamment sur la position et l’échelle de la Veuve pendant l’invocation, la visée des quatre cibles, la reprise, la perte d’un cierge et le passage en phase II. Le premier contrôle visuel a révélé le nom tronqué de l’invocation. Après raccourcissement dans la bulle, seules les six captures d’ouverture du combat de la Veuve diffèrent entre les deux passages sur `main`.

**Régressions sur `main`.** Sur profils isolés, `godot --headless --quit` et `godot --headless --script tests/check.gd` réussissent avant transfert avec 54 marqueurs OK. Après `godot --headless --import` et correction, les mêmes commandes réussissent avec 55 marqueurs OK, dont les arènes et les 1 000 graines sur neuf combinaisons. Tous les contrôles se terminent avec le code 0, sans erreur ni avertissement Godot.

**Prochaine discussion.** [3a.8b · Événements indépendants](ROADMAP.md#3a8b--événements-indépendants). Définir le nombre de scènes, leur répartition, les conséquences défavorables, les réponses possibles et les illustrations. Aucune production lancée.

## 24 décembre 2026 · 3a.8a en copie d’intégration

Le joueur a validé les [neuf illustrations](../../veille_visuals/arenas/ARENES.md) et demandé leur intégration pour essai avec les trois agents. La copie `3a8a-arenes/integration` sur la base `3fd0cd4` contient les neuf PNG de 1 672 × 941, leurs imports et leur guide de provenance. Les 19 fichiers sont identiques par empreinte à ceux de l’atelier. La réception du lot jouable reste distincte.

- **Raccord.** [Sélecteur](../../src/combat_arena.gd), [Main](../../src/main.gd) et [GroupView](../../src/group_view.gd) utilisent la visite enregistrée ou la formation du duel. [Cadrage](../../veille_visuals/arenas/arena_view.gd), [mouvement](../../veille_visuals/arenas/arena_motion.gd) et [lumière](../../veille_visuals/arenas/arena_light.gd) restent dans la vue. Le quai historique sert de secours. Aucun changement au profil, aux tirages, aux récompenses ou aux règles de combat.
- **Avant intégration des PNG.** Sur profils isolés, base `2409925` à 54 marqueurs OK, puis 55 après ajout des [tests des arènes](../../tests/arena_checks.gd). Les bancs `mouv8.gd` et `secours8a.gd` du dossier de contrôle ont vérifié les effets et la reprise avec le fond historique.
- **Avec les neuf illustrations.** Sous Godot 4.8, import puis [parcours en fenêtre](../../README.md#arènes-de-combat--3a8a) réussis, trois marqueurs OK et 54 captures, sans erreur ni avertissement. Graines 1, 2, 10 et 49, douze reprises par résolution, un, trois et cinq adversaires. Contrôles de la visée sur les trois invocations de la Veuve et sur le groupe de cinq, de la réouverture de l’offre du confessionnal, du bestiaire et du retour en aventure. Les illustrations validées, les dossiers de test et les captures restent séparés des profils du joueur.
- **Revue visuelle.** Les 54 captures ont été relues par la direction artistique. Les intentions peuvent couvrir une partie de deux lanternes dans le cloître à trois adversaires. Aucun obstacle à la lecture des commandes ou au ciblage observé. La suite compare les pixels de brume du cimetière avec et sans réduction des effets. Le banc complémentaire `controles/controleFinalAmbiances8.gd` a vérifié l’arrêt et le mouvement des neuf lieux et des trois ambiances d’élite aux trois tailles.
- **Régression de la copie assemblée.** Le journal de `node tools/veille.mjs test` associe le résultat de l’import, du démarrage et de `tests/check.gd` à l’empreinte des fichiers. Consulter le dernier contrôle avec `node tools/veille.mjs status` depuis la racine principale.

**Prochaine action.** Essai du joueur via le [bestiaire](../../README.md#arènes-de-combat--3a8a) dans l’éditeur d’intégration. Vérifier notamment la fluidité et le confort de lecture en jeu avant réception.

## 24 décembre 2026 · Lancement de 3a.8a

Sur la base `2409925`, le joueur valide les [six orientations des arènes](Veille-3a8a.md), demande le commit documentaire et lance le lot avec les trois agents. Le jeu utilise encore le même décor pour tous les combats. Première validation artistique attendue pour le cimetière, le cloître et la nef. Les règles de combat et les récompenses restent inchangées.

## 24 décembre 2026 · Intégration de 3a.7b sur `main`

Le joueur a validé les [chemins de l’abbaye](Veille-3a7b.md) avec croisements sans pont et demandé leur intégration avec un commit local. Le journal de `3a7b-chemins` a confirmé les empreintes testées avant clôture. Les 39 fichiers de la livraison ont été comparés par SHA-256 lors du transfert depuis la copie d’intégration sur la base `eab802e`. Seuls les documents ont ensuite été actualisés. Les copies de travail sont conservées.

**Contrôles sur `main` avec Godot 4.8 et profils isolés.** Avant transfert, `godot --headless --quit` et `godot --headless --script tests/check.gd` ont réussi avec 53 marqueurs OK. Après `godot --headless --import`, les mêmes commandes ont réussi avec 54 marqueurs OK, dont les reprises v1 à v9 et les 1 000 graines sur neuf combinaisons.

Les [commandes de comparaison et de navigation](../../README.md#chemins-de-labbaye--3a7b) ont reproduit à l’identique le rapport de `tests/path_stats.gd` sur les graines 1 à 1 000 et les 78 captures de `tests/path_visuals.gd` sur la graine 2. Les essais couvrent la gravure et le rendu de secours à 1280 × 720, 1600 × 900 et 1920 × 1080, dont le croisement sans jonction entre les étapes 6 et 7. Tous les codes de sortie valent 0. Aucune erreur ni avertissement Godot.

**Prochaine discussion.** [3a.8a · Arènes](ROADMAP.md#3a8a--arènes). Définir les décors des zones, les variantes des rencontres particulières et les compositions à faire valider. Développement non lancé.

## 24 décembre 2026 · Recette de 3a.7b avant transfert

Sur la base documentaire `eab802e`, la copie `3a7b-chemins/integration` rassemble les chemins v9. Le joueur a précisé en cours de lot que les croisements restent visibles sans dessin de pont. Le premier essai graphique a été retiré. Le registre, les positions, la visibilité et les commandes de 3a.7a sont conservés.

- **Livraison.** [Générateur](../../src/abbey_paths.gd) et [formes locales](../../src/abbey_path_patterns.gd), raccords du monde et des sauvegardes, [tests de reprise](../../tests/path_checks.gd), de comparaison et de navigation. Aucune modification du contenu des salles, du catalogue 7, des règles de combat v8 ou du pilote.
- **Point de départ.** Sur `ef7cbfa`, `godot --headless --quit` et `godot --headless --script tests/check.gd` ont réussi avec 53 marqueurs OK.
- **Godot 4.8 en intégration.** Import, démarrage et [commandes de recette](../../README.md#chemins-de-labbaye--3a7b) sur profils isolés. Douze graines ciblées, reprises des versions 1 à 9, quêtes, récompenses et revanche. La première comparaison a détecté un accès manquant sur la graine 306. Après correction, les parties 306 et 323 atteignent les Trois cierges après sauvegarde et reprise chez le colporteur.
- **Mesures.** [Comparaison v8 et v9 sur les graines 1 à 1 000](EXPLORATION.md#chemins-de-la-v9) réussie. La sonde indépendante du développeur a construit 10 000 cartes supplémentaires, graines 1 001 à 11 000, sans échec observé. La recherche est bornée et cet échantillon ne couvre pas toutes les graines possibles.
- **Fenêtres.** Six résultats OK, 78 captures avec gravure et secours en 1280 × 720, 1600 × 900 et 1920 × 1080. Vérification du croisement sans voyage, du départ à la finale et du retour à la carte. Un parcours complémentaire passe aux trois tailles depuis la création d’un profil isolé jusqu’au puits après reprise, graine 2. Les contrôles ciblés finaux ont renvoyé le code 0 sans erreur ni avertissement.

**Régression en intégration.** Après correction des tests de rejet des versions futures, `node tools/veille.mjs test` a confirmé le démarrage et la régression avec 54 marqueurs OK. La QA a vérifié 31 sauvegardes et relu le journal final. En vue complète à 1280 × 720, les pointillés des diagonales peuvent se superposer. La commande « Agrandir » permet de suivre chaque branche.

## 24 décembre 2026 · Lancement de 3a.7b

Sur la base `ef7cbfa`, le joueur valide les [six décisions pour les chemins](Veille-3a7b.md) et demande le commit documentaire puis le développement avec les trois agents. Le générateur intégré sur `main` est la v8. Le lot vise uniquement les liaisons des nouvelles cartes en v9. Comparer les deux versions sur les graines 1 à 1 000 avant réception de la copie jouable.

## 24 décembre 2026 · Intégration de 3a.7a sur `main`

Le joueur a validé la [carte verticale](Veille-3a7a.md) et demandé un commit local. Le journal de `3a7a-carte` a confirmé la recette sur `b9fef09` avant clôture. Les 35 fichiers transférés ont été vérifiés par empreinte. Seuls les documents ont ensuite été actualisés. Les copies de travail sont conservées.

**Contrôles sur `main` avec Godot 4.8 et profils isolés.** Avant transfert, `godot --headless --quit` et `godot --headless --script tests/check.gd` ont réussi avec 52 marqueurs OK. Après `godot --headless --import`, les mêmes commandes ont réussi avec 53 marqueurs OK, dont les reprises de carte v1 à v8 et les 1 000 graines sur neuf combinaisons.

Sur la graine 2, `godot --fixed-fps 60 --disable-vsync --script tests/vertical_map_visuals.gd -- --test-profile` puis la variante avec `--fallback-map` ont réussi à 1280 × 720, 1600 × 900 et 1920 × 1080. Les 48 captures sont identiques par empreinte à celles de la copie validée. Tous les codes de sortie valent 0. Aucun avertissement ni erreur Godot.

**Prochaine discussion.** [3a.7b · Chemins](ROADMAP.md#3a7b--chemins). Les [mesures sur 1 000 cartes v8](EXPLORATION.md#tracés-de-référence-en-v8) décrivent les tracés actuels. Les changements de liaisons restent à décider. Développement non lancé.

## 24 décembre 2026 · Recette de 3a.7a avant transfert

Sur la base documentaire `b9fef09`, les trois agents et l’orchestrateur ont préparé la [carte verticale](Veille-3a7a.md) dans la copie d’intégration de `3a7a-carte`.

- **Moteur et interface.** [Projection publique](../../src/abbey_projection.gd) à quatre étapes, [cadrage](../../src/route_camera.gd) et [gestes communs](../../src/route_chart.gd) aux deux rendus. Panneau fixe, retour au personnage après une salle et conservation du cadrage en consultant le Journal. Génération, équilibrage, stratégie du pilote et format des sauvegardes inchangés.
- **Avant intervention.** Démarrage et `godot --headless --script tests/check.gd` sur `50a5781` avec Godot 4.8 standard, codes 0 et 52 marqueurs OK.
- **Reprises.** `godot --headless --script tests/vertical_map_checks.gd` passe sur les versions 1 à 8, graines 1, 2 et 5. Après lecture du JSON, l’ordre des clés peut changer. Le contrôle corrigé compare les lieux par identifiant en conservant l’ordre des sorties. Les références historiques sont intactes.
- **Fenêtres.** [Commandes d’essai](../../README.md#carte-verticale--3a7a) sur profils isolés à 1280 × 720, 1600 × 900 et 1920 × 1080. Six résultats OK pour la carte verticale, graine 2, avec et sans gravure. Les deux rendus passent aussi les parcours historiques de `map_visuals.gd` avec les trois classes. En gravure, `abbey_world_visuals.gd` et `finale_visuals.gd` passent aux trois résolutions. Un contrôle complémentaire vérifie les touches de défilement, le retour du Journal, le deck ouvert et la sauvegarde sur disque.
- **Relecture.** L’agent artistique a contrôlé sept captures. Après le signalement QA, le rappel du trajet définitif a été rétabli hors offre du beffroi. Les six essais de la carte et la relecture des captures de départ confirment sa lisibilité. Le journal local de `node tools/veille.mjs test` conserve la régression complète de la copie assemblée.

## 24 décembre 2026 · Lancement de 3a.7a

Sur la base `50a5781`, le joueur valide [six décisions pour la carte verticale](Veille-3a7a.md) et demande un commit documentaire puis le lancement avec les trois agents. La carte en place affiche trois étapes de catégories et s’ouvre en vue complète. Le lot doit préserver les voyages en un clic et les anciennes sauvegardes. Recette en copie isolée, réception du lot jouable à venir.

## 23 décembre 2026 · Intégration de 3a.6c sur `main`

Le joueur a validé les [jets de D20 en combat](Veille-3a6c.md) et demandé leur intégration avec un commit local. Le journal du lot `3a6c-d20` a confirmé la recette à jour sur la base `e8703d5` avant clôture. Les 39 fichiers de la livraison ont été copiés à l’identique. Seuls les documents de réception ont ensuite été actualisés. Les copies de travail et les résultats de recette sont conservés.

**Contrôles sur `main` avec Godot 4.8 et profils isolés.** Avant transfert, le démarrage et la régression ont donné 51 marqueurs OK. Après `godot --headless --import`, `godot --headless --quit` et `godot --headless --script tests/check.gd` ont réussi avec 52 marqueurs OK, dont la nouvelle suite D20 et les 1 000 graines sur neuf combinaisons. Les codes de sortie valent 0.

La commande `godot --fixed-fps 60 --disable-vsync --script tests/dice_visuals.gd -- --test-profile` a produit 78 captures sur `main` aux trois résolutions, de 1280 × 720 à 1920 × 1080. Les choix, les seuils, les reprises, les séries, le changement de cible et le dernier jet avant la victoire passent sur les graines 15 et 16. Aucun avertissement ni erreur Godot dans ces contrôles.

**Prochaine discussion.** [3a.7a · Carte verticale et brume](ROADMAP.md#3a7a--carte-verticale). Les quatre étapes de visibilité sont déjà validées. La modification des chemins est réservée à 3a.7b. Aucun de ces lots n’est lancé.

## 23 décembre 2026 · 3a.6c en copie de test

Le commit documentaire `e8703d5` sur `main` fixe les [six décisions](Veille-3a6c.md). Le code, le rendu, les tests et le suivi de recette restent dans `3a6c-d20/integration`, sur cette base. [Essai depuis F5](../../README.md#jets-de-d20--3a6c). La réception jouable et les opérations Git sur le code attendent une demande du joueur.

- **Moteur**. `combat.gd`, `rogue_actions.gd`, `rogue_plan.gd` et `dice_log.gd` relèvent les jets existants. La paire en attente est relue depuis le choix déjà sauvegardé. Aucun nouveau tirage, changement de règle ou champ de sauvegarde.
- **Présentation**. `main.gd`, `rogue_view.gd`, `dice_overlay.gd`, `die_panel.gd` et `die_face_view.gd` relient le [D20 original](../../veille_visuals/D20.md) au combat. Le clic qui accélère n’engage pas de choix. Les jets suivants de la même série utilisent 0,22 s puis 0,24 s, réglage à apprécier en jeu. Après revue, le contour et la description accessible attendent la pose avant de révéler les extrêmes.
- **Démonstrations**. `dice_trial.gd` donne accès à deux duels en mémoire sur profil isolé. À la graine 2, le Pilleur obtient 18 et 3. Les deux jets du Reliquaire donnent 12 puis 13 dégâts. Un parcours de contrôle externe a repris une aventure après ces essais en vérifiant l’identité du document en mémoire et sur disque. Dix-huit captures aux trois tailles.
- **Automatisation**. Sur `85d3156`, démarrage et `tests/check.gd` réussis, 51 marqueurs OK. La nouvelle suite `tests/dice_checks.gd` est incluse dans `tests/check.gd` et passe séparément. Le journal du lot conserve le résultat et l’empreinte de la régression finale via `node tools/veille.mjs test` avec import, `godot --headless --quit` et `godot --headless --script tests/check.gd`.
- **Fenêtres**. Godot 4.8 avec assertions, `--fixed-fps 60 --disable-vsync --script tests/<suite>.gd -- --test-profile`, profils sous `user://tests/`. Les suites `dice_visuals` et son auxiliaire `dice_ui_checks` couvrent notamment les graines 15 et 16, les deux modes d’effets, les paires égales, le clavier, les sauvegardes et la victoire. 78 captures en 1280 × 720, 1600 × 900 et 1920 × 1080. L’essai de redirection en groupe enregistre désormais les actions dans la chronique avant relecture. `feedback_visuals` (graine 5), `progression_visuals` et `rogue_general_visuals` (graine 2, offres 1, 2, 4 et 7) terminent les trois tailles. Le dernier scénario dispose de 180 secondes au lieu du délai de 60 secondes hérité du duel, atteint en 1920 × 1080. Aucun contrôle retiré.

Prochaine étape proposée au joueur, évaluer le mouvement et le temps de lecture des séries. Les D6 d’événements, les critiques et les relances des spécialisations restent hors de ce lot.

## 23 décembre 2026 · Lancement de 3a.6c

Depuis `85d3156`, le joueur valide les [six décisions sur les jets de D20](Veille-3a6c.md) et demande un commit documentaire puis le développement avec les trois agents. Le lot doit conserver le combat, les sauvegardes et les générateurs à résultats identiques. La livraison jouable sera contrôlée dans la copie d’intégration avant réception. Aucun transfert de code sur `main` ni publication demandé.

## 23 décembre 2026 · Intégration de 3a.6b sur `main`

Le joueur a validé [le lot et ses corrections](Veille-3a6b.md) et demandé un dernier ajustement. Le chiffre du cercle et de la vignette indique les tours restants. Le survol et la flèche désignent toujours l’exemplaire choisi. Un sort prêt dont la cible a disparu affiche « 0 » et sa ligne précise « Prêt » et « À rediriger ». Aucun changement du coût, du délai réel, des tirages ou du format de sauvegarde.

**Transfert depuis `4c8600f`.** Le pilote a validé l’empreinte de la recette avant clôture. Les 50 fichiers ont été copiés à l’identique. Le suivi, l’index, le README, la feuille de route et l’inventaire ont ensuite été actualisés. Le [contrôle des finales](../../tests/finale_visuals.gd), conservé à part lors de la première recette, a rejoint la livraison. Il vérifie la reprise puis la présélection sans dépense avant confirmation de la défausse. La copie de recette et les traces du journal sont conservées.

**Vérifications sur profils isolés.** Godot 4.8 standard, assertions actives. Avant transfert sur `main`, `godot --headless --quit` et `godot --headless --script tests/check.gd` ont donné 50 marqueurs OK. La recette (`node tools/veille.mjs test`) puis `main` après `godot --headless --import` en ont donné chacun 51, dont 1 000 graines et neuf combinaisons. Codes 0. Contrôles en fenêtre avec `--fixed-fps 60 --disable-vsync --script <suite> -- --test-profile` à 1 280 × 720, 1 600 × 900 et 1 920 × 1 080.

- En intégration, la [suite des incantations](../../tests/casting_ui_visuals.gd) a produit 105 captures contrôlées par QA. Quatre délais identiques, passage de 2 et 2 à 1 et 2, délai nul après reprise sur la graine 4.
- Sur les deux copies, scénario complémentaire de la graine 16, deux exemplaires à 1 tour sur deux Guetteurs distincts. Après accélération du deuxième sort, le deuxième Guetteur passe de 38 à 22 PV. Le premier reste à 38 PV et son sort conserve son délai d’un tour. Douze captures par copie.
- Sur `main`, les trois finales passent à chaque résolution, y compris le registre de l’Abbé, le socle et les cierges.

**Prochaine discussion.** [3a.6c · Jets visibles](ROADMAP.md#3a6c--jets-visibles). Le lancement de son développement reste soumis à une nouvelle demande du joueur.

## 23 décembre 2026 · Retour d’essai 3a.6b · cercles individuels et pioche

Sur la copie de test issue de `4c8600f`, le joueur a demandé un cercle par incantation et signalé la réapparition de la main après la défausse. Les trois agents ont repris leur domaine. La [visée](../../src/targeting.gd) utilise les [cercles numérotés](../../src/casting_ring_view.gd) pour le clic et la flèche. Un dépôt hors cible ne joue pas la carte. La sélection conserve l’identifiant du sort, y compris avec deux exemplaires identiques. Après lecture des premières images, le résumé a été placé sous la barre des artefacts pour ne plus croiser la flèche.

**Reproduction sur la graine 2.** Guetteur, Reliquaire et Cloche fendue, sans jouer de carte au premier tour. Sur les 110 premières images du deuxième tour à 60 images par seconde, le contrôle a relevé 117 affichages prématurés de cartes, dont 40 avec la même face visible en vol et à sa place en main. Les [trajets](../../src/card_transitions.gd) séparent désormais la défausse de la pioche et la main attend le retrait de la copie animée. Même contrôle après correction, aucune apparition prématurée, aucun doublon et cinq cartes à l’arrivée. Les traces `main-avant-6br.log` et `main-apres-6br.log` sont conservées avec le journal extérieur.

**Contrôles sur profils isolés.** La régression avant correction donne 51 marqueurs de succès. Après correction, la [logique](../../tests/casting_ui_checks.gd) passe. Sur le [parcours de deux tours](../../README.md#incantations-et-cartes--3a6b), le clic après reprise et le glisser direct amènent tous deux le Guetteur de 38 à 21 PV avec 2 énergies restantes. La [suite graphique](../../tests/casting_ui_visuals.gd) a produit 105 captures sur trois résolutions, avec trois marqueurs de succès et sans erreur. Elle vérifie aussi le renouvellement de la main à chaque image en mode normal et réduit, les annulations et le choix au clavier. Les fenêtres de recette automatisée isolent le pointeur du bureau sous `--test-profile`. F5 garde les gestes du joueur. Voir les résultats des commandes du README et de `node tools/veille.mjs test` dans le journal de cette révision.

**Revue du raccord.** En fenêtre, les deux gestes, deux exemplaires identiques et le choix entre quatre sorts ont été contrôlés aux trois résolutions. La revue graphique a confirmé la lisibilité du résumé déplacé. QA a reproduit une annulation au clavier en redonnant le focus au bouton avant le déplacement aux flèches. Le scénario de clavier vérifie désormais qu’Entrée suit le cercle désigné. Face à l’Abbé, la largeur du résumé tient compte du registre. Sur le scénario isolé, le résumé s’arrête à x = 762 et le registre commence à x = 770 en coordonnées de référence. Les deux gestes aboutissent.

**Suite.** Nouvel essai du joueur dans `integration`, sans modification d’équilibrage, de format de sauvegarde ni de branche principale.

## 23 décembre 2026 · Copie de test de 3a.6b

Depuis le commit documentaire `4c8600f`, l’orchestrateur a réuni les trois livraisons dans `3a6b-incantations/integration`. Le détail des gestes, des règles conservées et des durées figure dans la [fiche du lot](Veille-3a6b.md). Le [parcours F5](../../README.md#incantations-et-cartes--3a6b) se joue en deux tours sur la graine 2 du bestiaire. Le profil du joueur et les références de sauvegarde restent intacts.

- `implementation` a raccordé le journal temporaire des déplacements et les animations aux piles réelles. Après un saut de plusieurs tours, les cartes réapparaissent directement à leur place. Chaque trajet possède sa propre fin, y compris si le même exemplaire est pioché plusieurs fois.
- `art_director` a créé huit symboles, le cercle, la liste illustrée et le socle. Après un conflit de survol avec les intentions, la liste s’ouvre sous le cercle et couvre temporairement le corps du personnage. La jauge reste visible et s’éclaire si le sort vise le joueur.
- `qa` a ajouté les contrôles du journal, des choix, des piles et des reprises. Les clics de la sélection, le pointage des cibles et les transitions normales ou réduites sont vérifiés en fenêtre. Les vues ne consomment aucun tirage de jeu.

**Contrôles sur profils isolés.** Avant développement, Godot 4.8 a démarré puis exécuté `--headless --script tests/check.gd` sur `90a55bb` avec 50 marqueurs de succès. Sur la copie intégrée, `--headless --quit --script tests/casting_ui_checks.gd` passe avec 96 ouvertures et leurs revanches (graines 1 à 32, trois classes), état des générateurs, choix après sauvegarde et redirections. Les suites `mage_visuals`, `unlock_visuals` et `artifact_visuals` passent aux trois formats. Pour la rangée complète de 25 objets avec quatre sorts, lancer `artifact_visuals`. Exécuter directement son parent `artifact_bar_visuals` ne lance que les déblocages hérités. Le premier passage complet de `casting_ui_visuals` a produit 27 captures par format, dont la zone, la cible unique, le personnage, la reprise du reciblage, le délai, le mélange et les mains de 14 cartes. Après lecture des images, le socle central dégage aussi les intentions. Le duel les décale à droite et les groupes répartissent les panneaux concernés autour du socle pendant le choix. Les tests relèvent désormais les emprises des contrôles et le retour aux positions initiales. La suite de combat après correction du socle passe sur les trois formats avec 117 captures spécifiques et les scénarios complémentaires en groupe.

Les trois finales passent à 1 280 × 720, 1 600 × 900 et 1 920 × 1 080 sur le projet intégré, avec le scénario de contrôle séparé indiqué ci-dessous.

**Revue séparée de la finale.** Le plan initial a réservé le nom erroné `tests/boss_visuals.gd`. Le scénario historique se trouve dans `tests/finale_visuals.gd` et son ancienne assertion suppose encore une défausse au premier clic. Le correctif `ajustement-finale-3a6b.patch` est conservé avec le journal extérieur du lot. Il vérifie le choix en attente et le clic de confirmation avant toutes les assertions historiques. Au transfert autorisé, appliquer ce correctif au scénario, rejouer les finales puis le joindre au lot. Les tests de la défausse de l’Abbé font aussi partie de la [suite intégrée](../../tests/discard_visuals.gd).

**Revue de la visée.** Après le dégagement des intentions, Godot a produit 81 captures d’incantations et 51 marqueurs `OK` sur `tests/check.gd`, dont 1 000 graines et neuf combinaisons. Un essai complémentaire de la graine 4 a reproduit un halo résiduel après un passage direct de l’ennemi au cercle lors d’une redirection. Le ciblage relâche le curseur à l’entrée du panneau. La reproduction ciblée passe et le scénario de reprise inclut désormais ce trajet. Le pilote consigne la régression finale sur les fichiers livrés avec `node tools/veille.mjs test`.

**Reproduction.** Lancer les [commandes de contrôle](../../README.md#incantations-et-cartes--3a6b) avec les assertions actives. Le premier passage direct a enregistré des mouvements parasites du pointeur du bureau. Pour lever cette interférence, les lanceurs de contrôle locaux `controle-finale/gestes.gd` et `gestes-combat.gd` héritent des suites sans réécrire les scénarios. Ils désactivent les entrées physiques uniquement dans leur fenêtre de test. Les clics et déplacements passent par le même `Viewport`. Le jeu lancé avec F5 conserve toutes les entrées physiques. Le journal extérieur du lot relie les traces finales aux empreintes de l’intégration.

**Suite.** Attendre la réception du joueur. Le développement reste dans la copie de test. Aucun transfert ni publication demandé. Le D20 animé reste en attente du lancement de 3a.6c.

## 23 décembre 2026 · Lancement de 3a.6b

Depuis `90a55bb`, le joueur approuve les [six recommandations](Veille-3a6b.md), demande un commit documentaire, le développement en copies isolées avec les trois agents et la préparation de Godot 4.8 pour son essai. Le transfert du développement sur `main` reste distinct.

## 23 décembre 2026 · Intégration de 3a.6a sur `main`

À la demande du joueur, les 58 fichiers du [lot des artefacts](Veille-3a6a.md) ont été transférés sur `main` depuis la base commune `e3ba7c2`. L’empreinte de la livraison correspond à celle de la régression de clôture. Seuls le README, l’index, l’inventaire, la feuille de route et ce suivi ont été actualisés après copie. La copie de recette est conservée.

**Vérification sur `main`.** Godot 4.8 standard, profils isolés. Les commandes `godot --headless --quit` et `godot --headless --script tests/check.gd` donnent 49 lignes OK avant transfert, puis 50 après `godot --headless --import`, dont le contrôle des 25 artefacts. Tous les codes de sortie sont nuls. Le parcours `godot --fixed-fps 60 --disable-vsync --quit-after 4500 --script tests/artifact_visuals.gd -- --test-profile` sur les graines 2 et 13 réussit aux trois résolutions. Les 63 captures et les 18 sauvegardes sont identiques à celles de la version validée.

**Suite.** Discuter de [3a.6b](ROADMAP.md#3a6b--incantations-et-manipulation-des-cartes) avec le joueur. Le développement de ce lot reste à lancer.

## 23 décembre 2026 · Réception des artefacts 3a.6a

Le commit documentaire `e3ba7c2` sur `main` ouvre le lot `3a6a-artefacts`. Les trois agents ont remis leurs changements dans leurs copies isolées. Le joueur valide la livraison dans `integration`, y compris la barre et les six illustrations. Aucune modification d’équilibrage ni publication du développement.

**Fonctionnement.** [Le sanctuaire](Veille-3a6a.md) propose trois objets et conserve le choix initial dans l’historique. La collection unifiée couvre 25 modèles. Les anciennes traversées gardent leurs offres, leur bonus de départ et leur format. Le gain est enregistré avant le mouvement vers la barre. La carte conserve seulement le raccourci d’inventaire. Les six [gravures validées](ART_DIRECTION.md#artefacts--3a6a) remplacent par défaut les symboles provisoires. La planche autonome reste disponible.

**Régression et profils isolés.** Avant intervention, Godot 4.8 standard, `--headless --quit` et `--headless --script tests/check.gd` sur `c86bcc7`, codes 0 et 49 lignes OK. Sur la livraison, `--headless --quit --script tests/artifact_checks.gd` a réussi, code 0. Les [scénarios](Veille-3a6a.md#repères-de-recette-du-23-décembre) comparent les graines 1 à 64 sur 34 profils, les onze départs possibles, les gains, les refus, les dialogues et les reprises. Le journal de `node tools/veille.mjs test` conserve séparément l’import, le démarrage et la régression sur l’empreinte finale. L’empreinte a été vérifiée à la clôture puis avant le transfert.

**Contrôles en fenêtre.** Les quatre scripts `tests/artifact_visuals.gd`, `tests/progression_visuals.gd`, `tests/special_reward_visuals.gd` et `tests/unlock_visuals.gd` ont réussi sous `--fixed-fps 60 --disable-vsync --quit-after 8800 --script <script> -- --test-profile`, codes 0, 15 lignes OK et aucune erreur. Contrôles à 1 280 × 720, 1 600 × 900 et 1 920 × 1 080. Le parcours des artefacts produit 21 captures par format. Sur la graine 13, prendre le Cœur de cire en 6f donne 51/60 PV contre 43/52 au refus. Dans les deux cas, 64 PO. Les effets réduits conservent la même sauvegarde.

**Corrections vérifiées.** L’écran de confirmation tient dans la fenêtre. L’infobulle en combat laisse visibles les jauges. Les soins d’entrée sont signalés uniquement si des PV ont été rendus. La provenance des objets reste disponible pendant l’essai du don et à la revanche. Les tests de charge avec 25 icônes et quatre incantations ne représentent pas une composition accessible à une classe.

**Contrôle après validation.** Le 23 décembre 2026, après activation des six gravures par défaut, nouvelle exécution de `tests/artifact_visuals.gd` sur profil isolé, sans option d’aperçu. Code 0, trois formats réussis. Les 63 captures PNG et les 18 fichiers de profil sont identiques octet pour octet à ceux de l’aperçu validé. Les journaux `reception-6a-visuels.log` et `atelier-propositions03.log` indiquent les dossiers de preuve.

Le journal du lot a été clôturé sur l’empreinte testée. La copie d’intégration et les preuves de recette sont conservées.

## 23 décembre 2026 · Lancement de 3a.6a

À partir de `c86bcc7`, le joueur valide les [six décisions sur les artefacts](Veille-3a6a.md) et demande le développement avec les trois agents. La barre doit disparaître sur la carte du monde. Préserver la consultation de l’inventaire. La réception de la version jouable reste distincte du commit documentaire.

## 23 décembre 2026 · Réception de 3a.5c.2 et renommage du Mage

Le joueur valide [les déblocages des trois classes](Veille-3a5c2.md). Journal du lot `3a5c2-deblocages` clos sur régression à jour. Les 70 fichiers de la livraison sur `35c0168` ont été transférés sur `main` et contrôlés par empreinte avant les changements de nom. Les copies de travail sont conservées.

La classe s’appelle désormais **Reliquaire** dans les données de départ, les écrans, les cartes, les événements et le bilan. Les identifiants et les fichiers historiques restent inchangés. Les tests vérifient le nom au départ et à la reprise avec la clé `mage`. Les archives et les bilans antérieurs conservent la terminologie de leur date.

**Contrôles sur main, Godot 4.8 standard, profils isolés.** Avant transfert, `godot --headless --quit` puis `godot --headless --script tests/check.gd` ont donné 48 marqueurs de réussite. Après intégration et renommage, `godot --headless --import` puis les deux mêmes commandes ont réussi, avec 49 marqueurs dont les déblocages et les 1 000 graines. Codes 0, aucune erreur ni alerte Godot.

Les scripts `tests/unlock_visuals.gd`, `tests/progression_visuals.gd` et `tests/mage_visuals.gd` ont été exécutés avec `--fixed-fps 60 --disable-vsync --quit-after 4500 --script <script> -- --test-profile`. Chacun a réussi en 1 280 × 720, 1 600 × 900 et 1 920 × 1 080. Contrôle de captures du sanctuaire, du bilan, de la file de quatre incantations et du combat, notamment aux graines 2 et 16. Les trois suites sont automatisées. Aucun nouvel essai individuel du joueur n’est présumé.

La [barre horizontale permanente et le mouvement à l’acquisition](ROADMAP.md#3a6a--artefacts) sont demandés pour 3a.6a. Prochaine étape, trancher les règles de distribution et la présentation avant tout lancement. Aucun réglage d’équilibrage engagé.

## 23 décembre 2026 · Recette locale de 3a.5c.2

[Contenus par niveau](Veille-3a5c2.md) sur la base `35c0168`. Copie jouable dans `../Veille-worktrees/3a5c2-deblocages/integration`. Les trois agents ont livré le moteur, les vues et les tests dans leurs copies respectives. Les paliers, les trois légendaires et les sept artefacts sont actifs dès le départ suivant. Les dix gravures sont validées en l’état. La réception du lot jouable et sa publication restent séparées.

- **Automatisation sur profils isolés** · [Commandes](../../README.md#contenus-par-niveau--3a5c2) sous Godot 4.8 standard. Les suites ciblées de progression et de butin historiques puis `tests/unlock_checks.gd` passent. Comparaison de 2 880 offres sur les trois classes, les dix niveaux, les graines 1 à 32 et les trois types de salle à Chance 10. Ancienne offre de la graine 2 conservée. Acquisition de maîtrise en 1c et reprise en 2c pour les graines 104, 60 et 4, dans l’ordre Guerrier, Mage et Pilleur.
- **Reprise** · Le premier essai de la graine 60 a révélé une remise du Mage gobelin conservée sur une carte défaussée. La remise expire désormais à la fin du tour. Vérifications réussies sur une ancienne transition reconstituée et sur les sauvegardes actuelles, avec rejet des états incohérents.
- **Interface** · `tests/progression_visuals.gd` et `tests/unlock_visuals.gd` passent aux formats 1 280 × 720, 1 600 × 900 et 1 920 × 1 080. Navigation entre les deux cartes d’un palier, reprise du bilan, 28 illustrations, offre de maîtrise, inventaire, file de quatre incantations et fouille à zéro énergie. Vérification visuelle sur une sélection des 45 captures de la seconde suite. Les duels préparés de la graine 16 utilisent une main contrôlée. Les libellés de la file ont été raccourcis pour conserver le montant et son unité.
- **Reprise du travail** · Lire `node tools/veille.mjs status` pour l’empreinte de la régression complète et le journal Godot. Les essais ne mesurent pas le rythme de progression sur des parties réelles. Le pilote d’équilibrage reste en pause et ne tient pas encore compte de la gratuité de la fouille. Aucun essai manuel du joueur n’est présumé. Le nom « Le Reliquaire » reste à confirmer pour la classe. Attendre la réception avant transfert sur main.

## 23 décembre 2026 · Réception de 3a.5c.1 sur main

Après validation explicite du joueur, les 28 fichiers contrôlés sur la base `e3858ff` ont été transférés et comparés avant mise à jour du suivi. Le joueur valide aussi [les déblocages des trois classes](Veille-3a5c1.md#déblocages-des-trois-classes--3a5c2) et demande de lancer 3a.5c.2 avec les trois agents. Aucun essai manuel du joueur n’est présumé.

## 23 décembre 2026 · Conception des déblocages de 3a.5c.2

Sur la base documentaire `e3858ff`, le joueur valide les cartes du Guerrier et délègue la [première répartition des trois classes](Veille-3a5c1.md#déblocages-des-trois-classes--3a5c2). La fiche rapproche les coûts et effets des catalogues actuels des paliers envisagés. Seule la documentation change. La validation et la demande de développement sont intervenues ensuite.

## 23 décembre 2026 · Recette de 3a.5c.1

Commit documentaire `e3858ff`. Copie de test dans `../Veille-worktrees/3a5c1-progression/integration`. [Fiche du lot et parcours](Veille-3a5c1.md#version-de-recette-du-23-décembre-2026). La réception est consignée ci-dessus.

- Moteur et profil dans `class_progression.gd`, `departure.gd`, `races.gd`, `chronicle.gd`, `journey.gd` et `profile_store.gd`. Les statistiques en graine personnalisée ont leur propre affichage. Les compteurs historiques du format v2 restent compatibles.
- Interface dans `main.gd`, `profile_selector.gd` et `progression_view.gd`. Ruban de classes, bilan animé avec effets réduits, relecture, création d’essais séparés et abandon depuis la pause. Aucun changement des illustrations, catalogues ou règles de combat.
- Avant développement sur `c9bbdd2`, démarrage Godot 4.8 puis `godot --headless --script tests/check.gd` réussis, 47 marqueurs. Le contrôle de progression a été ajouté à la suite principale. Sur la copie intégrée, `node tools/veille.mjs test` a validé l’import, le démarrage et les 48 marqueurs de régression, codes 0. Le journal local conserve la version vérifiée à chaque nouvelle passe.
- [Commandes de recette](../../README.md#essayer-la-progression-de-classe--3a5c1) exécutées sur profils isolés. Vérifications ciblées réussies sur les graines 1 à 100 pour les corps et la graine 2 pour les parcours. Contrôle des interactions et des captures en 1280 × 720, 1600 × 900 et 1920 × 1080. La graine 2 imposée n’ajoute aucune XP ni découverte du Sonneur, tandis que la partie ordinaire au même rang 8 donne 40 XP. Après contrôle indépendant, l’en-tête de l’historique ne rappelle plus la graine de lancement. Aucun réglage du pilote ni simulation d’équilibrage.
- Parcours de vérification — essayer **F5 → Profils de test → Nouvel essai**, vérifier les conditions d’accès, puis le bilan d’abandon après un rang. La conception de 3a.5c.2 se poursuit séparément.

## 23 décembre 2026 · Validation et lancement de 3a.5c.1

Sur la base `c9bbdd2`, le joueur valide les [dix niveaux et le déblocage rapide](Veille-3a5c1.md), avec conservation de toute l’XP à l’abandon. Il demande un commit documentaire et le développement avec les trois agents. Seuls le profil, le choix des corps, les déblocages de classes et le bilan sont concernés. Aucun changement des catalogues ni des règles de combat.

## 23 décembre 2026 · Calendrier validé jusqu’à 3d

Sur `main` à `c9bbdd2`, le diagnostic avec la QA est terminé. Les essais de réglage sont en pause. Le joueur valide [la suite de la feuille de route](ROADMAP.md#ordre-de-réalisation), notamment les haltes et soins en 3a.9 puis la deuxième passe d’équilibrage en 3d après la forge et le marchand.

La [fiche de conception de 3a.5c.1](Veille-3a5c1.md) présente le plafond de niveau, le calcul de l’XP, les paliers et les récompenses proposés. La décision sur ces propositions figure dans l’entrée suivante par ordre chronologique.

## 23 décembre 2026 · 3a.5b.2b validé et intégré sur `main`

Base documentaire `29a2be1`. Après validation du joueur, les 48 fichiers de `../Veille-worktrees/3a5b2b-finales/integration` ont été transférés et comparés avant actualisation du suivi. Le journal local conserve les trois missions et les preuves de recette.

- [Règles et arbitrages](Veille-3a5b2b.md). Carte v8, catalogue 7. Nouvelles règles pour l’Abbé, le Dévoreur, les Jumeaux et la Matrone. Reprises et revanches v7 conservées. Les classes, récompenses et déplacements restent inchangés.
- [Pilote et comparaisons](RESULTATS-3a5b2b.md). Les deux dernières fréquences sont validées pour l’essai. Graines 1 à 600, trois classes intermédiaires, Cloche fendue, comparaison croisée v7/v8 et `classic`/`modern`. En v8 avec le pilote d’essai, 263 victoires pour le Pilleur, 374 pour le Mage et 405 pour le Guerrier sur 600 départs chacun. Contrôle sur les graines 601 à 700 pour les neuf groupes et rejeu de 1 340 combats des graines 1 à 300. Les résultats ne remplacent pas les retours de joueurs.
- Godot 4.8 standard sur profils isolés. Avant travaux, `godot --headless --quit` et `godot --headless --script tests/check.gd` réussis. Après intégration, `godot --headless --script tests/balance_checks.gd` et la suite complète passent avec 47 marqueurs OK dans cette dernière. Vérification de `tests/behavior_sim.gd` sur 10 graines par classe avec les paramètres `10 1 intermediate all summary 7 special classic` et `10 1 intermediate all summary 8 special modern`. Le journal de `node tools/veille.mjs test` fait foi pour l’import, le démarrage et la régression de la copie finale.
- Visuel en fenêtre avec `godot --fixed-fps 60 --disable-vsync --script tests/balance_visuals.gd -- --test-profile`. Fiches et intentions, registre et déchirure, survol des Jumeaux et visée, sauvegarde et reprise. Contrôle aux formats 1280 × 720, 1600 × 900 et 1920 × 1080. Les infobulles des Jumeaux ont reçu un fond opaque et un format plus compact après contrôle à 1280. Graines 1, 2, 4 et 10. Le contrôle visuel automatisé passe aux trois tailles. L’aperçu du second vol après poison a été reproduit puis corrigé et testé sur la graine 16.
- Le joueur demande un diagnostic avec la QA, d’abord pour le Guerrier puis pour le Mage. Distinguer l’effet du pilote, des ressources à l’entrée du boss et des décisions pendant la finale. Aucun ajustement d’équilibrage supplémentaire validé.

## 23 décembre 2026 · Validation de la conception de 3a.5b.2b

Sur la base `7789dde`, le joueur valide les [cinq décisions du Pilleur](PILLEUR-COMBATS.md#cinq-décisions-validées) et demande le lancement du [lot 3a.5b.2b](Veille-3a5b2b.md) avec les trois agents après le commit documentaire. Conserver la v7 comme référence. La réception du jeu et sa publication restent distinctes.

## 23 décembre 2026 · Matrone validée et diagnostic du Pilleur avec QA

Base `main` à `7789dde`. [Matrone](ELITES-DECISIONS.md#décisions-validées-pour-la-matrone), points 1 à 4 et 6 validés. Rafale à 24 après les deux chiens et essai distinct des priorités 50/35/15 à développer. Point 5 écarté pour que le joueur découvre les réactions de la Matrone et s’en souvienne sans explication au survol.

[Combats longs du Pilleur](PILLEUR-COMBATS.md). Sur 1 800 départs intermédiaires v7, trois classes et graines 1 à 600, le Pilleur gagne 251 mondes sur 600. QA confirme les 600 témoins du Pilleur entre les deux relevés et les 542 finales. L’essai de détection de deux attaques gagne neuf combats. Changer les priorités face à la Veuve a l’effet le plus marqué. Les variantes sont isolées en mémoire. Prochaine décision, discuter les priorités du pilote avant de toucher à la classe. Aucun changement du moteur, des données ou de l’interface. Aucun essai humain.

Godot 4.8 standard, profils isolés. Avant et après édition, `godot --headless --quit` et `godot --headless --script tests/check.gd` réussis avec 46 marqueurs OK à chaque passage, sans erreur ni avertissement. Les commandes et les exemples des graines 14 et 96 figurent dans le diagnostic.

## 23 décembre 2026 · Jumeaux et visibilité validés en conception

Base `main` à `7789dde`. Le joueur valide les [cinq décisions des Jumeaux](ELITES-DECISIONS.md#cinq-décisions-validées-pour-les-jumeaux). La Sentence du Scribe survivant passe de 12 à 14 dégâts avec la Rage dans l’essai prévu. Le survol des deux frères et la priorité au Raturier à 50 % chez le pilote intermédiaire restent à développer.

Une élite peut s’imposer sur un trajet. La [visibilité à quatre étapes](ROADMAP.md#3a7a--carte-verticale) permettra d’anticiper les services, sans avertissement spécial ni garantie d’évitement. La carte en montre toujours trois. Prochain arbitrage de conception, la Matrone des fosses. Documentation seule, sans modification du jeu, nouvelle simulation ni essai graphique.

Avant et après édition sur profils isolés, `godot --headless --quit` et `godot --headless --script tests/check.gd` réussis sous Godot 4.8 standard. Les deux passages comptent chacun 46 marqueurs OK, sans erreur ni avertissement. Les 105 liens documentaires contrôlés sont résolus.

## 23 décembre 2026 · Prieur confirmé, Jumeaux et chemins d’élite

Base `main` à `7789dde`. Les [cinq décisions du Prieur](ELITES-DECISIONS.md#cinq-décisions-validées-pour-le-prieur) conservent ses règles et prévoient un essai de priorité au blocage pour le pilote intermédiaire. Seule la documentation change.

- [Jumeaux du dernier office](ELITES-DECISIONS.md#jumeaux-du-dernier-office). Sur 1 800 départs intermédiaires en v7, trois classes, Cloche fendue, graines 1 à 600, priorité au Raturier sur les 147 arrivées. Les victoires du combat passent de 132 à 137 et celles du monde de 56 à 74. Exemple avec `godot --headless --script tests/behavior_sim.gd -- 1 29 intermediate mage trace 7 special`.
- [Risque des élites](ELITES-DECISIONS.md#risque-et-récompense-des-élites). Comparaisons de parcours sur profils isolés. Sur 707 combats, 102 engagements indirects. L’icône est visible au dernier choix utile dans les 102 cas. [Arbitrage sur la visibilité et les élites imposées](ELITES-DECISIONS.md#trois-ou-quatre-étapes-visibles). Aucun changement du jeu, aucune intervention graphique ni essai humain.
- Godot 4.8 standard, profils isolés. Avant et après édition, `godot --headless --quit` et `godot --headless --script tests/check.gd` réussis, 46 marqueurs OK à chaque passage, sans erreur ni avertissement. Contrôle des itinéraires sur les 600 cartes et des liens du diagnostic.

## 23 décembre 2026 · Bourreau confirmé et analyse du Prieur

Base `main` à `7789dde`. Le joueur confirme les [cinq décisions pour le Bourreau](ELITES-DECISIONS.md#cinq-décisions-validées-pour-le-bourreau). Les règles actuelles sont conservées. Le futur essai de reconnaissance occasionnelle des interruptions reste à développer.

- [Prieur aux mains liées](ELITES-DECISIONS.md#prieur-aux-mains-liées). Rejeu sur profils isolés des 212 rencontres des graines 1 à 300, carte v7, Cloche fendue, dix stratégies. Pour reproduire le témoin de la graine 78, utiliser `godot --headless --script tests/behavior_sim.gd -- 1 78 intermediate warrior trace 7 special`.
- Le pilote intermédiaire gagne 71 combats sur 73. Lever la pénalité de dernière énergie sur les défenses en cas de menace conserve ces victoires et réduit le coût de 9,80 à 8,10 PV. Sur 900 nouveaux départs des graines 301 à 600, les 55 mêmes victoires sur 56 rencontres coûtent 7,20 PV contre 9,62. Ces résultats restent exploratoires. Prochaine décision, discuter le cycle du Prieur et la priorité au blocage.
- Godot 4.8 standard sur profils isolés. Avant et après édition, `godot --headless --quit` et `godot --headless --script tests/check.gd` réussis, 46 marqueurs OK à chaque passage, sans erreur ni avertissement. Aucune modification du jeu, de l’interface ou du pilote. Aucun essai humain ou graphique dans cette analyse.

## 23 décembre 2026 · Dévoreur validé en conception et analyse du Bourreau

Base `main` à `7789dde`. Le joueur valide les [cinq décisions pour le Dévoreur](BESTIAIRE.md#dévoreur-de-noms--restitution-validée). Compter les PV retirés uniquement sous vol actif et remettre le compteur à zéro dès la dernière restitution. Comparer ce seul réglage à la v7. Développement et essai du nouveau compteur restent à lancer.

- [Bourreau du cimetière](ELITES-DECISIONS.md#bourreau-du-cimetière), carte v7, graines 1 à 300, Cloche fendue. Relecture des 212 parcours concernés avec instrumentation temporaire hors dépôt. Concordance avec le diagnostic précédent. Pour reproduire le témoin du rang 5, utiliser `godot --headless --script tests/behavior_sim.gd -- 1 21 intermediate rogue trace 7 special`.
- Sur les 72 arrivées intermédiaires, 13 victoires avant l’action du tour 3, 12 interruptions résolues et 47 Exécutions. Donner priorité au coup qui interrompt évite sept frappes, sans changer les 71 victoires. Prochaine décision, discuter le rôle de cette élite précoce et le comportement des profils. Les réglages restent ouverts.
- Godot 4.8 standard sur profils isolés. Avant et après édition, `godot --headless --quit` et `godot --headless --script tests/check.gd` réussis avec 46 marqueurs OK à chaque passage, sans erreur ni avertissement. Aucune modification du jeu, de l’interface ou du pilote. Aucun essai humain ou contrôle graphique pour cette analyse.

## 23 décembre 2026 · Grand Sonneur confirmé et diagnostic des cinq élites

Base `main` à `7789dde`, carte v7. Les [six décisions pour le Grand Sonneur](SONNEUR-DECISIONS.md#six-décisions-validées) conservent le boss. Les évolutions du pilote sont validées pour plus tard. Une analyse du Pilleur sur les combats longs est prévue après les élites.

- [Analyse avec QA](ELITES-DECISIONS.md) de la campagne `godot --headless --script tests/behavior_sim.gd -- 300 1 all all runs 7 special`, graines 1 à 300. Rejeu des 2 700 parcours et des 1 025 rencontres d’élite. Les 5 308 essais principaux sont terminés sans arrêt. Détail des 188 Dévoreurs et contrôle des baisses de plafond du Mage aux graines 204 et 276.
- L’intermédiaire gagne les 60 combats contre le Dévoreur, avec 7,05 PV nets perdus en moyenne. Aucun cumul dans ces combats. Chez les Jumeaux et la Matrone, le choix de la cible modifie nettement le coût de la victoire. Prochaine décision proposée, examiner le rythme des vols et de la restitution avant tout réglage.
- Godot 4.8 standard sur profils isolés. Avant et après édition, `godot --headless --quit` et `godot --headless --script tests/check.gd` réussis avec 46 marqueurs OK à chaque passage, sans erreur ni avertissement. Aucun changement de code, de sauvegarde ou d’interface. Aucun test humain ou graphique réalisé dans ce diagnostic.

## 23 décembre 2026 · Veuve confirmée et diagnostic du Grand Sonneur

Base `main` à `7789dde`. Les [cinq décisions pour la Veuve](VEUVE-DECISIONS.md#cinq-décisions-validées) maintiennent son équilibrage. La variation des priorités du pilote selon l’expérience et la vérification de la lisibilité restent à réaliser.

- [Analyse du Grand Sonneur avec QA](SONNEUR-DECISIONS.md), carte v7, graines 1 à 300. Rejeu isolé des 907 arrivées issues de `godot --headless --script tests/behavior_sim.gd -- 300 1 all all runs 7 special`. Les 10 884 essais principaux sont terminés. Les 907 témoins concordent avec le relevé v7. Vérification complémentaire des exceptions sur 309 arrivées intermédiaires et des choix aux graines 5, 13 et 256.
- L’intermédiaire gagne 172 combats sur 309. En autorisant le franchissement du seuil de phase et en levant la consigne de passer lorsque l’aperçu reste fatal, il en gagne 180. Ces essais restent hors du projet. Prochaine décision proposée, conserver les règles du Sonneur et confronter ces choix à d’autres graines et aux parties humaines avant d’intervenir.
- Godot 4.8 standard sur profils isolés. Avant et après édition, `godot --headless --quit` et `godot --headless --script tests/check.gd` réussis, 46 marqueurs OK à chaque passage sans erreur ni avertissement. Aucun changement de code, de sauvegarde ou d’interface. Aucune partie humaine ou vérification graphique réalisée pour ce diagnostic.

## 23 décembre 2026 · Abbé validé en conception et diagnostic de la Veuve

Base `main` à `7789dde`, carte v7. [Le savoir volé](BESTIAIRE.md#registre-de-labbé--réglage-validé) est le réglage retenu pour le registre de l’Abbé. Le développement reste à lancer. Les règles, catalogues, sauvegardes et profils du pilote sont inchangés.

- [Étude avec QA](VEUVE-DECISIONS.md) sur les graines 1 à 300 de la campagne `godot --headless --script tests/behavior_sim.gd -- 300 1 all all runs 7 special`. Rejeu isolé des 797 arrivées, huit stratégies par combat. QA a repéré 40 arrivées omises lors du premier relevé et vérifié la série complète après relance. Un essai alternatif débutant arrêté à 50 tours, aucun arrêt sur les témoins ou les essais intermédiaires.
- Le pilote intermédiaire gagne 111 combats sur 276 et détruit les trois cierges 273 fois. Sur les mêmes arrivées, la priorité à la Veuve donne 204 victoires, l’Enfant puis la Veuve 202. Prochaine décision proposée, confronter le ciblage et la compréhension de la Rage aux parties humaines avant tout réglage.
- Godot 4.8 standard sur profils isolés. Avant et après la mise à jour documentaire, `godot --headless --quit` puis `godot --headless --script tests/check.gd` réussis avec 46 marqueurs OK à chaque passage, sans erreur ni avertissement. Aucune modification graphique ou vérification manuelle en fenêtre.

## 23 décembre 2026 · 3a.5b.2a validé et intégré sur `main`

Le joueur a validé la carte v7. Les 24 fichiers de `3a5b2a-progression/integration` issus de `a56bb10` ont été transférés sur la branche principale après vérification des empreintes. Les [sept décisions](DECISIONS.md#difficulté-progressive-3a5b2a--23-décembre-2026) portent sur la composition des rencontres ordinaires. Les rangs 1 à 3, les chemins, les événements, les soins, les élites, les boss et les règles de récompense sont conservés. Le profil et les cartes antérieures restent lisibles.

- Godot 4.8 standard, profil isolé. `godot --headless --quit`, `godot --headless --script tests/abbey_progression_checks.gd` puis `godot --headless --script tests/behavior_checks.gd` réussis. Le premier essai de distribution supposait à tort une salle ordinaire au rang 14. Après correction, 1 000 graines avec reprise sur la graine 10 et comparaison des deux cartes. Les rangs 6 et 14 ne reçoivent aucun combat ordinaire. Les contrôles de progression font partie de `tests/check.gd`.
- [Comparaison de 2 700 paires](COURBE-3a5b2a.md) sur les graines 1 à 300. Le témoin v6 est identique à la série de référence. Les répétitions dès le rang 4 passent de 676 à zéro. Le profil intermédiaire passe de 51 à 16 défaites au rang 11 et de 453 à 472 victoires sur 900 départs.
- Revue statique des aperçus et du bestiaire, aucune modification graphique. La copie d’intégration a passé la régression complète de `node tools/veille.mjs test`. Sur `main`, `godot --headless --quit` puis `godot --headless --script tests/check.gd` ont réussi avant et après transfert, 45 puis 46 marqueurs, codes 0 et aucun avertissement ou erreur.
- Suite en conception. Étudier d’abord [les résultats de l’Abbé](COURBE-3a5b2a.md#élites-et-boss-en-v7). La [progression permanente par classe](ROADMAP.md#xp-de-classe-entre-les-traversées) est demandée. Le calendrier reste une proposition. Aucune modification des adversaires ni attribution d’XP dans ce lot.

## 23 décembre 2026 · 3a.5b.1 validé et intégré sur `main`

Le joueur a validé le diagnostic, l’option B et les [sept décisions de 3a.5b.2a](DECISIONS.md#difficulté-progressive-3a5b2a--23-décembre-2026). Les 17 fichiers du diagnostic ont été transférés à partir d’une copie testée et du même HEAD. Sur `main`, Godot 4.8 standard sur profil isolé, démarrage sans fenêtre et `tests/check.gd` avant puis après transfert. 44 puis 45 marqueurs, codes 0. Prochaine étape, développer et mesurer la [courbe des rencontres](EXPLORATION.md#courbe-des-rencontres-3a5b2a) dans une nouvelle copie. La distribution de `main` reste celle de la v6.

## 23 décembre 2026 · Recette initiale de 3a.5b.1

Le [diagnostic](DIAGNOSTIC-3a5b1.md) est disponible dans la copie d’intégration `3a5b1-diagnostic` issue du commit documentaire `4cc9711`. Le harnais conserve le témoin et active sur demande les récompenses de 3a.5a. L’observateur suit les contributions des douze artefacts. Aucun changement des valeurs, de la politique du pilote, de l’interface ou du format de sauvegarde.

- Contrôles Godot 4.8 sur profil isolé. Sur la base, démarrage et `tests/check.gd` réussis avec 44 marqueurs. Sur la copie du lot, `godot --headless --script tests/behavior_checks.gd` puis `node tools/veille.mjs test` réussis. Import, démarrage et régressions de `tests/check.gd` avec codes 0, 45 marqueurs dont le diagnostic et les 1 000 graines. Aucun avertissement ni erreur de script.
- [Campagnes v6](SIMULATION.md#campagnes-appariées-3a5b1) avec Cloche fendue, graines 1 à 300, trois classes et trois profils. 2 700 paires complètes sans arrêt technique. Relecture des témoins historiques, comparaison avec les parcours sans compteurs et vérification indépendante par QA. Le comparateur rejette aussi les séries courtes ou du même régime.
- Profil intermédiaire, victoires sur 300 départs chacune. Pilleur 104 → 110, Mage 151 → 163, Guerrier 178 → 180. Le rang 11 concentre 51 des 87 défaites avant le sommet. La [revue des informations visibles](DIAGNOSTIC-3a5b1.md#comment-vérifier-les-mesures) distingue les limites du pilote des décisions humaines. Aucune vue modifiée, aucun essai graphique requis pour ce lot.

La recette du diagnostic précède les sept décisions de distribution. Le [recueil humain](SIMULATION.md#grille-anonyme-pour-les-parties-humaines) reste ouvert.

## 23 décembre 2026 · Diagnostic 3a.5b.1 validé pour développement

La base jouable `c0574a6` contient les douze artefacts et les choix d’élite et de boss. La régression après transfert comporte 44 marqueurs de réussite et les contrôles du Balancier passent aux trois résolutions. Le simulateur historique lancé en v6 ne demande pas les nouvelles récompenses. Le [protocole validé](Veille-3a5.md#6-3a5b--mesurer-avant-de-régler) prévoit un témoin et une série avec les nouveaux gains, sans réglage. Les évolutions de l’[interface et de l’abbaye](ROADMAP.md#améliorations-de-labbaye) restent planifiées à part.

## 23 décembre 2026 · 3a.5a validé et intégré sur `main`

Le joueur valide le [lot des récompenses spéciales](Veille-3a5.md) issu de `2770913`, avec correction du chevauchement du Balancier du beffroi. La vignette de l’inventaire est recentrée dans un cadre de 64 px. Les autres écrans, les douze gravures et les effets sont conservés.

- **Régression visuelle.** Avec Godot 4.8 standard sur profil isolé, `godot --script tests/special_reward_visuals.gd -- --test-profile` mesure la position du dessin en comparant le rendu avec et sans icône. Avant correction, en graine 3 à 1280 × 720, le test échoue avec un débordement de 8 px sur la zone du texte. Après correction, les marges avant le texte sont respectivement de 6, 8 et 9 px à 1280 × 720, 1600 × 900 et 1920 × 1080. Les trois parcours couvrent aussi les choix, la reprise et la revanche en graine 1.
- **Référence.** Sur `main` avant transfert, `godot --headless --quit` et `godot --headless --script tests/check.gd` passent avec 42 marqueurs de succès. La suite du lot ajoute les contrôles des reliques passives et du butin.
- **Suite à discuter.** [3a.5b](Veille-3a5.md#6-3a5b--mesurer-avant-de-régler) reste en attente. Le simulateur historique en v6 conserve les anciennes récompenses. Les résultats de 3a.4 servent de référence. Le branchement des nouveaux choix et le comportement du pilote restent à préciser avant la prochaine campagne.

## 23 décembre 2026 · Deux retouches de 3a.5a dans `integration`

Sur la base `2770913`, le joueur valide [le Clou de cercueil et le Missel raturé](DECISIONS.md#clou-de-cercueil-et-missel-raturé--23-décembre-2026) après comparaison à 121, 86 et 64 px. Seuls les tracés `nail()` et `book()` de [relic_art.gd](../../veille_visuals/relics/relic_art.gd) changent dans le jeu. Les dix autres dessins, les règles et la sauvegarde sont inchangés.

- **Contrôle ciblé sur profil isolé.** Le scénario local `verification-clou-missel.gd` du dossier de recette reprend des offres d’élite en graine 1, salle `8d` pour le Clou et `10f` pour le Missel. Prendre la relique, passer les cartes, confirmer, ouvrir puis fermer l’inventaire. Parcours effectué à 1280 × 720, 1600 × 900 et 1920 × 1080.
- **Référence.** Avant les retouches, `godot --headless --quit` et `godot --headless --script tests/check.gd` passent avec 44 marqueurs de succès. Le [pilote](WORKFLOW.md) conserve les résultats de la régression après intégration. La réception du lot jouable reste ouverte.

## 22 décembre 2026 · 3a.5a en recette dans `integration`

Base `2770913` sur `main` après le commit documentaire demandé. Développement local coordonné avec les trois agents. Le joueur a validé la [planche de douze illustrations](../../veille_visuals/relics/RELIQUES.md) après la révision de la Gargouille de chevet. La réception du lot jouable reste ouverte.

- **Moteur.** [Douze reliques passives](../../data/relics.json), [gains d’élite et de boss](REWARDS.md), inventaire sur la carte et en combat, reprise des offres et combat libre après le boss. Les aventures antérieures à 3a.5a gardent leurs règles et leurs offres. Aucun plafond de collection. Le cas de réserve intégralement vide n’est provoqué que dans les tests.
- **Régression.** Sur profils isolés, `godot --headless --quit` et `godot --headless --script tests/check.gd` passent sur la base (42 marqueurs) puis avec `node tools/veille.mjs test` sur la copie intégrée (import et deux commandes, 44 marqueurs, codes 0). Contrôle des 1 000 graines et des neuf combinaisons. [Déclenchements](../../tests/relic_combat_checks.gd) et [reprises](../../tests/special_reward_checks.gd) vérifiés, notamment le Balancier sur six tours, l’Obole en graine 3 et le Trésor en graine 38.
- **Distributions.** `godot --headless --script tests/special_reward_stats.gd` sur les graines 1 à 20 000, Guerrier du premier monde, CHC 10, sans possession. Pour les élites, 12 997 reliques communes, 6 633 rares, 370 légendaires et 9 862 fragments. Sur 60 000 emplacements de cartes, 27 192 communes, 29 777 rares et 3 031 légendaires. Pour le boss, sur 60 000 emplacements, 26 730 bonus de +2, 3 060 de +3, 9 116 communes, 20 530 rares et 564 légendaires. Aucun réglage de difficulté.
- **Fenêtres.** `godot --script tests/special_reward_visuals.gd -- --test-profile` passe aux formats 1280 × 720, 1600 × 900 et 1920 × 1080. Graine 3, deux décisions d’élite, consultation du deck et du journal, 4 PO versées une seule fois et inventaire. Graine 1, choix du boss, aperçu de Dextérité raccourci après contrôle des captures, essai et revanche sans modification de l’historique. Vérification locale supplémentaire en 1280 × 720 avec combats abrégés, animation avant les deux dialogues, vue des douze reliques et essai de la Gargouille.
- **Suite.** Les validations et l’intégration sont consignées le 23 décembre. La mesure des parcours en 3a.5b et les voies au lot 4 restent hors de cette livraison.

## 22 décembre 2026 · Dévoreur corrigé sur `main` et conception de 3a.5

À partir de `cb7a98f`, transfert à l’identique du [dessin du Dévoreur](../../veille_visuals/enemies/choir_elites.gd) validé par le joueur. Les cinq parchemins passent derrière la silhouette sur l’arc supérieur et devant sur l’arc inférieur. Le mouvement, les effets de combat et les sauvegardes restent inchangés.

- **Régression sur profils isolés.** Sous Godot 4.8 standard, `godot --headless --quit` et `godot --headless --script tests/check.gd` passent avant et après transfert, avec 42 marqueurs de succès et le contrôle des 1 000 graines. Import après transfert avec `godot --headless --import`. Codes de sortie 0.
- **Profondeur en fenêtre.** Le [test du Dévoreur](../../tests/devourer_visuals.gd) échoue comme attendu sur la version précédente, avec zéro parchemin derrière la robe. Après correction, `godot --fixed-fps 60 --disable-vsync --script tests/devourer_visuals.gd -- --test-profile` passe à 1280 × 720, 1600 × 900 et 1920 × 1080. Cinq dessins par pose sur 144 poses, répartition avant et arrière vérifiée au repos. Contrôle visuel des captures de repos, vol et restitution. Horloge imposée, aucun tirage de jeu.

**Suite validée le 22 décembre 2026.** Après les douze reliques, le joueur tranche les [six derniers points de 3a.5a](Veille-3a5.md). Il demande le commit des décisions puis la mise en chantier des récompenses spéciales avec les trois agents. Base de conception `345bd8e`. Le développement et sa recette se font sur les copies isolées du lot.

## 22 décembre 2026 · Lot 3a.4 validé et intégré sur `main`

Le joueur valide les corrections de 3a.3b. Le transfert sur `main` aboutit au commit `2da9dd0`, avec 38 marqueurs de succès sur la suite générale et sans envoi distant. Le joueur demande ensuite [les trois finales et le déplacement en un clic](Veille-3a4.md) avec les trois agents. Les copies de `3a4-finales` partent de cette même révision. La nouvelle aventure utilise la carte v6 et le catalogue 5. Les cartes v1 à v5 restent jouables selon leurs versions.

- Moteur dans `src/`, dont `abbey.gd`, `combat.gd`, `boss_register.gd`, `finale_ai.gd`, `journey.gd` et `profile_store.gd`. Les catalogues ajoutés sont [les finales](../../data/bestiary_v4.json) et [la Malédiction temporaire](../../data/cards/oblivion_v1.json).
- Graphisme sous [veille_visuals/enemies](../../veille_visuals/enemies/FINALES.md), carte et raccords dans `abbey_view.gd`, `abbey_map.gd`, `boss_view.gd`, `boss_register_view.gd`, `group_view.gd`, `bestiary_view.gd` et `main.gd`. Contrôle graphique de 341 poses par l’atelier. La galerie propose 28 essais.
- Contrôle indépendant sous `tests/`. `godot --headless --script tests/finale_checks.gd` a vérifié les trois reconnaissances, les reprises du registre et des cierges, les gains et la compatibilité. Sur les graines 1 à 1 000, 331 Grands Sonneurs, 353 Abbés et 316 Veuves pour un tiers attendu chacun. Les salles jusqu’au rang 14 sont identiques à la v5 pour chaque graine.

### Simulation intermédiaire

Godot 4.8 standard, `--headless --script tests/behavior_sim.gd -- 300 1 intermediate all summary 6`. Cloche fendue, mêmes graines 1 à 300 pour chaque classe. Aucune limite atteinte, aucune partie invalide. Les trois dernières colonnes mesurent les victoires parmi les arrivées devant chaque boss.

| Classe | Victoires sur 300 départs | Grand Sonneur | Abbé sans visage | Veuve aux cent cierges |
| --- | --- | --- | --- | --- |
| Pilleur de tombes | 104 · 34,7 % | 30/98 | 49/80 | 25/86 |
| Mage | 151 · 50,3 % | 55/98 | 52/80 | 44/88 |
| Guerrier | 178 · 59,3 % | 63/108 | 72/85 | 43/94 |
| Ensemble | 433/900 · 48,1 % | 148/304 | 173/245 | 112/268 |

Le taux de victoire dépasse la cible indicative de 40 % avec une dizaine de parties d’expérience. La v5 donnait 397/900 sur ces graines. Les graines de chaque boss et les états d’arrivée diffèrent. Les écarts observés appellent un essai humain avant tout réglage. Les tests n’ont donné lieu à aucun changement d’équilibrage.

### Recette de l’interface

Le 22 décembre, en fenêtre sur profil isolé à 1280 × 720, 1600 × 900 et 1920 × 1080, les deux rendus de `tests/finale_visuals.gd` passent sur les graines 1, 2 et 10. Le survol et la consultation du deck préservent la position. Un clic engage un seul trajet. Un double clic ne choisit aucune option sur la scène suivante. Les reprises restituent l’intention du boss, les exemplaires effacés, le choix de défausse en cours et les cierges en vie. La vérification a conduit à corriger le retour à la ligne de la réplique du Grand Sonneur, le changement rapide d’aperçu, la lisibilité sur le fond de lune et l’annonce de l’absorption.

QA a également contrôlé `tests/behavior_checks.gd`, `tests/deck_visuals.gd` et `tests/event_visuals.gd` (graines 1, 2, 3 et 14 pour les événements). `tests/abbey_world_visuals.gd` couvre les v3 et v4 aux trois résolutions après extension à 120 s du délai global des trois parcours réunis. Les délais par action sont conservés. La galerie des trois boss passe également dans les trois tailles. Contrôles complémentaires sans fenêtre de `map_visuals.gd`, `reward_visuals.gd` et `general_visuals.gd`, dont les quinze étapes de la v2 sur trois classes et un détour. Les commandes des finales sont dans le [guide](Veille-3a4.md#reproduire-les-contrôles). Le journal du pilote conserve l’empreinte et le résultat de la régression générale.

**Réception.** Le joueur valide 3a.4 le 22 décembre 2026. La régression de la livraison comporte 42 marqueurs de succès. Les 86 fichiers transférés ont été vérifiés à l’identique avant actualisation des mentions de réception. Le signalement sur les parchemins du Dévoreur de noms a été traité séparément après cette réception.

**À la réception de 3a.4** — Arbitrer les offres spéciales et le protocole d’équilibrage de 3a.5. Les valeurs des trois finales et la durée de Vulnérabilité restent inchangées à la réception.

## 22 décembre 2026 · Lot 3a.3b validé et intégré sur `main`

Base documentaire `30b101c`. Les trois agents ont livré les reliques d’événement, les effets de contact et les contrôles. Le [guide d’essai](Veille-3a3b.md#essai-du-22-décembre-2026) détaille les parcours, les scripts et les précisions de règle à apprécier en jeu. Le résultat est enregistré avant l’animation. Le dialogue laisse le vainqueur visible et la reprise retrouve le choix enregistré.

Les contrôles ciblés sur profils isolés couvrent les anciennes parties, les trois acquisitions, les choix pacifiques, les impacts, la défaite et l’interruption. Contrôles en fenêtre à 1280 × 720, 1600 × 900 et 1920 × 1080. La simulation intermédiaire donne 397 victoires sur 900 comme en 3a.3. Le Pilleur descend de 77 à 70 victoires sur 300, sans ajustement d’équilibrage. Le journal du pilote fait foi pour la régression générale et l’empreinte testée.

Le joueur valide les reliques, les impacts et les dialogues. Lors de sa réception, il demande un choix visible sur deux cartes après ciblage et une explication du D20 automatique. Le [correctif du Mage](Veille-3a3b.md#vérifier-le-choix-du-mage) conserve les effets et les sauvegardes. Les 24 scénarios passent à trois résolutions. Le joueur valide aussi ces corrections et demande le transfert sur `main`. La copie validée a passé les 38 contrôles de la suite générale.

## 22 décembre 2026 · Lancement de 3a.3b

Le joueur valide la [fiche des combats facultatifs et de la dernière action](Veille-3a3b.md) et demande le lancement avec les trois agents. À la base `a02cf4f`, les récompenses restent celles de 3a.3 et le passage à l’écran suivant peut masquer le dernier geste. Godot 4.8 standard sur profil isolé, `--headless --quit` et `--headless --script tests/check.gd` réussis, codes 0, 37 marqueurs OK. Les [décisions de 3a.4](BESTIAIRE.md#arbitrages-des-finales--3a4) sont consignées pour la suite.

## 22 décembre 2026 · Lot 3a.3 validé et intégré sur `main`

Le [guide de recette](Veille-3a3.md) regroupe les changements, les commandes et les graines sur la base documentaire `9ab7662`. Les trois agents ont livré les rencontres, leurs animations et les contrôles. La carte v5 garde les anciennes aventures dans leur version. Le bestiaire donne accès aux trois duels par **Événements**. Les fragments sont conservés pour 3b.

Les quatre suites ciblées passent sur la copie intégrée. Les contrôles portent sur 1 000 cartes, les reprises, 406 poses et les interactions aux trois tailles. Les 900 parcours intermédiaires donnent 397 victoires, sans retouche d’équilibrage. Le journal du pilote consigne la régression générale et l’empreinte testée.

Le joueur valide le lot et demande son intégration sur `main`. Les 67 fichiers de la livraison ont été comparés à la copie de travail avant l’actualisation du suivi. Le pilotage local est clos et les quatre copies sont conservées. Avec Godot 4.8 stable, `--headless --quit` puis `--headless --script tests/check.gd` passent sur la base (34 marqueurs OK), puis après transfert et `--headless --import` (37 marqueurs OK). Codes 0, aucun avertissement ni erreur. Les [scénarios et graines de QA](Veille-3a3.md) correspondent à la recette de la copie d’intégration.

**Suite à discuter.** Le [retour du joueur](DECISIONS.md#réception-de-la-carte-v5--3a3) porte sur le gain exclusif des combats évitables, les impacts et le dernier geste. En aventure, [la sauvegarde et le changement de vue](../../src/main.gd) peuvent masquer la scène avant la présentation de l’action finale. Distinguer la validation immédiate du résultat et le moment où le dialogue apparaît. La conception des [finales de 3a.4](BESTIAIRE.md#boss-du-monde-1) reste à préciser. Aucun nouveau lot lancé.

## 22 décembre 2026 · Conception du Frère sans visage pour 3a.3

Le joueur valide [le Frère sans visage](BESTIAIRE.md#frère-sans-visage), sa [direction artistique](ART_DIRECTION.md#frère-sans-visage) et [l’option A du fragment Souvenir](DECISIONS.md#frère-sans-visage--3a3), qui rend une carte de la défausse à la main à son coût normal. Les [deux tests du confessionnal](BESTIAIRE.md#le-confessionnal) sont validés. L’Intelligence détermine l’ampleur du vol initial. Seule une réussite en Charisme accorde la purification et le soin. Le [passeur](EXPLORATION.md#la-corde-des-absents) utilise déjà un D6 sauvegardé. Le confessionnal et le Frère restent à développer.

**Lancement de 3a.3.** Le 22 décembre 2026, le joueur valide [les neuf arbitrages du Dernier fidèle](DECISIONS.md#dernier-fidèle--3a3) et demande le développement des trois rencontres avec les trois agents. Sur `main` à la révision `8d7bff5`, seul le prototype du puits est jouable parmi ces trois adversaires. Le colporteur garde ses deux choix. Les pouvoirs des fragments attendent 3b.

## 22 décembre 2026 · Conception du Sonneur noyé pour 3a.3

Le joueur a validé [le combat à 58 PV, le secret et les récompenses](BESTIAIRE.md#sonneur-noyé). Les [arbitrages](DECISIONS.md#sonneur-noyé--3a3) portent sur la conception. Sur `main` à la révision `8d7bff5`, le prototype à 28 PV reste jouable. Le développement de 3a.3 attend une demande distincte.

## 22 décembre 2026 · Interface de combat 3a.2b validée sur main

Le joueur a validé les [cinq décisions](Veille-3a2b.md) et demandé le développement avec les trois agents. Le commit documentaire `ddb872f` suit `e3f62e4`. Le joueur a validé la livraison de `3a2b-combat/integration`. L’éventail, les transitions, les bulles et le halo sont désormais sur `main`. Les [ajustements demandés pendant les essais](Veille-3a2b.md#journal-des-ajustements-du-22-décembre-2026) abaissent le plateau, rapprochent la vie et le blocage des combattants et placent les piles sur les côtés. Les catalogues, les règles et les sauvegardes sont conservés.

**Vérification.** Godot 4.8 standard. Sur `main`, les 34 contrôles de régression passent avant et après le transfert. La suite de combat rejouée sur `main` aux trois résolutions produit 138 captures. Les commandes se terminent avec le code 0, sans erreur ni avertissement. La QA a contrôlé les dimensions, les valeurs après un coup et le dégagement des piles. La double connexion du dessin de l’énergie et le calcul du contour en mode sans fenêtre ont été corrigés. [Commandes, graines, vérifications et limites](Veille-3a2b.md#contrôles-reproductibles).

## 22 décembre 2026 · Bestiaire 3a.2 validé sur main

Le joueur a validé le lot issu du commit documentaire `39783e2` et demandé son intégration locale sur `main`. Les [six arbitrages](BESTIAIRE.md#lot-3a2) sont appliqués. Les trois agents ont porté le bestiaire à quinze adversaires ordinaires et cinq élites, dont trois par nouvelle carte. La galerie réunit 23 combats. Les sauvegardes v1 à v3 conservent leurs rencontres. Voir le [rapport, les commandes et les graines](Veille-3a2.md).

Sur `main`, Godot 4.8 a validé 31 contrôles avant transfert puis 34 après import, démarrage et exécution de `tests/check.gd` sur profil isolé. Toutes les commandes ont renvoyé le code 0. La copie d’intégration conserve les sources et les preuves de recette.

Les 2 700 parcours v4 des graines 1 à 300 aboutissent sans arrêt technique. Le profil intermédiaire gagne 422 fois sur 900, soit 46,9 %. Le Pilleur est à 26 %, le Mage à 52 % et le Guerrier à 62,7 %. Les paramètres du pilote et les caractéristiques des adversaires existants restent inchangés. La difficulté sera revue avec le joueur après recueil de parties humaines.

Les contrôles de la galerie et des deux vues de carte passent aux trois résolutions. L’accord sur les silhouettes est provisoire. Les coudes et certaines prises restent à travailler. Le joueur a aussi demandé de [noter quatre pistes d’interface](ART_DIRECTION.md#interface-de-combat) pour une passe à planifier. La validation ultérieure est consignée dans la fiche de 3a.2b. Pour revoir les adversaires sur profil isolé, utiliser **F5 → Bestiaire → Chœur**.

## 22 décembre 2026 · Simulation de l’Abbaye 3a.1b validée sur main

[Objectifs validés](Veille-3a1b.md) · [Relecture des choix et grille anonyme](SIMULATION.md)

Le chantier part du commit documentaire `be918c3`. Le joueur a validé les deux lots le 22 décembre 2026. Le lot 3a.1 a été intégré séparément sur main dans 2b7e332. Le simulateur et son protocole suivent dans un deuxième commit. La suite de régression intégrée compte 31 marqueurs OK. Les 24 fichiers de code, données et tests repris de 3a.1 ont été vérifiés par empreinte ou, pour le lanceur de tests, par comparaison en excluant le seul nouvel appel. Le pilote n’est appelé que dans les tests. Aucune modification du jeu ni de la difficulté.

### Mesures exploratoires du premier monde

Godot 4.8 standard, `godot --headless --script tests/behavior_sim.gd -- 300 1 all all runs`. Chaque ligne regroupe 300 départs sur les graines 1 à 300 avec la Cloche fendue. Le rang 8 et le boss comptent les entrées. Les intervalles de Wilson à 95 % portent sur les victoires par départ. Les cellules partagent les mêmes graines.

| Expérience | Classe | Rang 8 | Boss | Victoires | Par départ | Parmi les arrivées | Intervalle indicatif |
|---|---|---:|---:|---:|---:|---:|---:|
| Débutant | Pilleur de tombes | 299 | 224 | 11 | 3,7 % | 4,9 % | 2,1 à 6,4 % |
| Débutant | Mage | 300 | 269 | 96 | 32,0 % | 35,7 % | 27 à 37,5 % |
| Débutant | Guerrier | 300 | 273 | 126 | 42,0 % | 46,2 % | 36,6 à 47,7 % |
| Intermédiaire | Pilleur de tombes | 300 | 271 | 110 | 36,7 % | 40,6 % | 31,4 à 42,3 % |
| Intermédiaire | Mage | 300 | 273 | 182 | 60,7 % | 66,7 % | 55 à 66 % |
| Intermédiaire | Guerrier | 300 | 288 | 193 | 64,3 % | 67,0 % | 58,8 à 69,5 % |
| Expérimenté | Pilleur de tombes | 300 | 276 | 136 | 45,3 % | 49,3 % | 39,8 à 51 % |
| Expérimenté | Mage | 300 | 281 | 207 | 69,0 % | 73,7 % | 63,6 à 74 % |
| Expérimenté | Guerrier | 300 | 293 | 231 | 77,0 % | 78,8 % | 71,9 à 81,4 % |

Les 900 aventures intermédiaires atteignent toutes le huitième rang. Le Grand Sonneur reçoit 832 visites (92,4 %) et le pilote gagne 485 parties (53,9 % des départs). Les repères correspondants sont 810, 675 et 360. Les victoires parmi les arrivées représentent 58,3 %. Ce regroupement donne le même poids à chaque classe. Il ne suffit pas à établir que la difficulté convient à chacune.

### Contrôles et limites

- Le premier relevé de 2 700 aventures donnait systématiquement la priorité au chemin de gauche en cas d’égalité. Les 900 départs intermédiaires empruntaient la salle 1c. Le pilote départage désormais les destinations de même intérêt avec un tirage indépendant par rang. Les scores et les règles de jeu sont identiques. Les départs intermédiaires se répartissent désormais entre 441 passages par 1c et 459 par 1e. La campagne du tableau remplace la première pour la copie intégrée.
- Les contrôles de `tests/behavior_checks.gd` portent sur les informations masquées, le départage, les profils, la restauration et le décompte des interruptions. Deux exécutions de `godot --headless --script tests/behavior_sim.gd -- 1 64 intermediate rogue trace` ont produit des traces identiques à l’octet. Les 45 résultats du contrôle sur les graines 1 à 5 concordent avec la campagne complète. Aucun arrêt technique.
- L’agent artistique a contrôlé les informations affichées par les vues de 3a.1 en lecture seule. Aucune vue modifiée et aucun nouvel essai graphique pour 3a.1b. Les poids et les indicateurs de risque restent des hypothèses. Ils ne mesurent ni le nombre d’erreurs ni le niveau d’un joueur réel.
- Le profil intermédiaire refuse 12 offres sur 6 652, choisit systématiquement un combat au départ et signale 8 790 risques sur 135 846 décisions. Examiner ces préférences en premier avec les joueurs. Seul le Pilleur se situe dans la plage de 35 à 45 % visée pour le niveau intermédiaire. Le résultat du débutant avec cette classe mérite également une comparaison spécifique.
- Lot 3a.1b accepté. Il reste à confronter les décisions aux parties de joueurs ayant déjà effectué environ dix essais, avant de discuter de la difficulté par classe.

## 22 décembre 2026 · Lancement du lot 3a.1b

Le joueur valide la [simulation comportementale](Veille-3a1b.md) et la référence intermédiaire après environ dix parties. Les résultats préalables proviennent de la copie d’intégration de 3a.1 issue de `be71b58`. Sa réception était encore ouverte au lancement. Le lot 3a.1b avait son propre suivi dans la copie `3a1b-pilote`. Le commit documentaire précède le développement. Prochaine étape, éprouver les trois profils sans modifier la difficulté.

## 22 décembre 2026 · Lot 3a.1 validé sur main

[Chantier validé](Veille-3a1.md) après le commit documentaire `be71b58`. Les trois agents ont livré dans des copies séparées. La copie `3a1-abbaye/integration` réunit la [carte v3](EXPLORATION.md#nouvelle-aventure--v3), les deux vues et les contrôles de régression. Le joueur a validé ce lot et demandé son intégration locale sur main. Les réglages restent soumis à sa décision.

- **Nouvelles aventures.** Neuf adversaires ordinaires, deux élites sur des branches distinctes et le Grand Sonneur au sommet. Le beffroi ordinaire associe le Sonneur sans langue et l’Enfant de cire. La réponse au puits maintient le Sonneur noyé. Les groupes de cinq ont un poids d’essai de 1 sur 101 dans la Nef. Aucun changement des valeurs d’attaque ou de vie. Les offres spéciales attendent 3a.5.
- **Génération.** [Contrôle de la v3](../../tests/abbey_world_checks.gd), graines 1 à 1 000, deux élites sur chaque carte, 14 954 745 itinéraires comptés sur les graphes avec accès conditionnel à la sacristie. Chaque carte permet d’éviter les deux élites. 10 566 279 itinéraires sans élite. Sur 6 988 salles ordinaires de fin, 79 groupes de cinq.
- **Compatibilité.** Deux séries de 1 000 graphes v1 et v2 identiques avant et après intégration, comparées par empreinte. Sonde locale de relecture des sauvegardes du Guerrier créées sur `be71b58`, graine 2, deux parcours du sanctuaire à la finale avec la sacristie et une ancienne salle de mini-boss en v1. Comparaison des états, des intentions et des fichiers après lecture. Les tests du dépôt contrôlent aussi les anciens paiements et les trois anciennes finales sur les graines 1, 2 et 5.
- **Interface.** `godot --fixed-fps 60 --disable-vsync --script tests/abbey_world_visuals.gd -- --test-profile` avec et sans `--fallback-map`, à 1280 × 720, 1600 × 900 et 1920 × 1080. Légende, brouillard, zoom, survol et offre figée. Dernière cible en 12a, graine 3. Bourreau 8d et Prieur 12f, graine 1. Grand Sonneur et reprise de transformation, graine 2. Les seuils sont préparés dans ces tests visuels. Vérification des captures, des 14 duels isolés et du raccord des acteurs. Sonde distincte sur deux groupes préparés de cinq acteurs pendant trois tours, avec armure de protection pour voir les gestes tardifs.

- **Recette indépendante.** QA a vérifié les deux vues v3, les deux [parcours en fenêtre v2](../../tests/map_visuals.gd) et les [offres historiques](../../tests/reward_visuals.gd). Cinq exécutions sous Godot 4.8, 39 marqueurs OK, sorties 0 et aucun avertissement. Le scénario v2 reprend désormais une sauvegarde isolée de cette version.
- **Conclusion du parcours.** Sonde locale en fenêtre sur les trois formats avec le Guerrier et la stratégie de soins décrite ci-dessous. Après quatorze étapes jouées par le pilote, rechargement depuis le disque, entrée par le sceau du boss puis résolution sans dégâts préparés. Graine 1, victoire avec 19 PV et 62 PO. Graine 2, défaite. État de fin relu sur disque, retour aux profils sans aventure active ni victoire permanente.

La recette de 3a.1 a été validée le 22 décembre 2026. Les régressions de la copie d’intégration ont donné 30 marqueurs OK. Le journal de cette livraison est clos et ses copies sont conservées.

### Parcours des trois classes

[Simulation](../../tests/abbey_world_sim.gd) avec `godot --headless --script tests/abbey_world_sim.gd -- 100 1`. Chaque case du tableau part de 100 incarnations, graines 1 à 100, Cloche fendue, première salle 1c. Le pilote privilégie soit les soins et services, soit les élites et les combats. Il choisit l’offre la plus rare, à gauche en cas d’égalité, et vise la cible la moins protégée en comptant PV et armure. Il ne consulte pas les tirages futurs. Les combats sont joués avec le moteur normal. Aucun des 600 parcours ne s’est arrêté sur les limites de 50 tours ou 600 actions par combat.

| Priorité | Classe | Arrivées au boss | Victoires | PV moyens à l’entrée | Taille moyenne du deck à l’entrée |
|---|---|---:|---:|---:|---:|
| Soins | Pilleur | 78 | 4 | 45,63 | 14,36 |
| Soins | Mage | 93 | 46 | 45,53 | 14,44 |
| Soins | Guerrier | 97 | 47 | 55,19 | 14,42 |
| Combats | Pilleur | 44 | 4 | 43,48 | 17,64 |
| Combats | Mage | 67 | 29 | 43,37 | 18,00 |
| Combats | Guerrier | 74 | 30 | 51,11 | 18,00 |

Le Pilleur gagne 8 fois en 122 arrivées. L’écart subsiste même en privilégiant les soins. L’heuristique valorise les dégâts et la protection immédiats, choisit selon la rareté et exploite peu les synergies du Pilleur. Ces essais ne suffisent pas à attribuer l’écart à la Résonance ou à fixer un taux de victoire humain. Comparer les décisions de jeu et les decks avant tout rééquilibrage.

## 22 décembre 2026 · Lancement du lot 3a.1

Sur `3e6368e`, le joueur valide [l’abbaye et le Grand Sonneur](Veille-3a1.md) avec une catégorie unique d’élites. Contrôle préalable sur profils isolés avec Godot 4.8, `--headless --quit` et `--headless --script tests/check.gd`, sorties 0 et 28 marqueurs OK. Le commit documentaire précède la préparation des copies. Les travaux de développement restent à réceptionner.

## 22 décembre 2026 · Pilleur et bestiaire intégrés sur `main`

Le joueur a validé les deux livraisons. Sur la base `6efdd20`, le premier commit `112d189` apporte les 37 récompenses du Pilleur et les corrections des mises et des copies. Le second intègre les [quatorze duels du bestiaire](BESTIAIRE.md) et leur rendu. Les copies de travail sont conservées. Aucun envoi distant.

- **Raccord des deux lots.** Une perte de PV que l’ennemi s’inflige ne gonfle ni les dégâts ni les éliminations du joueur. La rencontre détermine toujours le nombre de corps. Quand le Prieur perd ses 6 derniers PV en fin de tour, le plateau affiche désormais la victoire sans attendre une action ennemie. Défaut reproduit sur la graine 2 puis couvert dans [le contrôle en fenêtre](../../tests/bestiary_visuals.gd).
- **Régressions.** Sur profils isolés avec Godot 4.8, `godot --headless --quit` et `godot --headless --script tests/check.gd` sur la base, après le Pilleur puis avec le bestiaire. Respectivement 24, 26 et 28 marqueurs OK, sorties 0. Avec `godot --headless --script`, [économie du Pilleur](../../tests/rogue_stats.gd) sur 1 000 graines et [reprise en 11b](../../tests/rogue_route.gd) sur la graine 19. Rejeu refusé au troisième tour.
- **Fenêtres.** `godot --fixed-fps 60 --disable-vsync --script <script> -- --test-profile` sur le résultat intégré. [Galerie](../../tests/bestiary_visuals.gd), [rencontres](../../tests/encounter_visuals.gd) et [Pilleur](../../tests/rogue_general_visuals.gd) à 1280 × 720, 1600 × 900 et 1920 × 1080. [Acteurs](../../tests/art_enemies/integration.gd) et [mouvements](../../tests/bestiary_motion.gd) vérifiés, 75 animations et 973 poses de onze bipèdes. Sorties 0. Relecture de captures du Prieur, du Grand Sonneur et du Porte-cercueil.
- **Contrôle croisé.** Sonde QA locale aux trois résolutions sur les graines 9 et 19. Reprise du duel contre la meute, prime unique de 10 PO, un cadavre et Rage 1 pour le survivant. Le choix de copie de l’aventure reste en attente. Les sauvegardes du duel et de l’aventure sont indépendantes.
- **Simulation.** `godot --headless --script tests/bestiary_sim.gd` sur les graines 1 à 100. Les 4 200 combats des quatorze compositions se terminent sans dépasser la limite de 50 tours. Les résultats du Grand Sonneur reproduisent [la mesure précédente](#simulation-des-cycles) avec les decks initiaux. La difficulté après quinze étapes reste à mesurer.

Lors de cette intégration, les huit nouveaux modèles étaient encore en essai isolé. Le lot 3a.1 décrit plus haut les introduit en aventure.

## 22 décembre 2026 · Révision graphique du bestiaire

Le joueur souhaite retrouver les ennemis rencontrés en aventure et prendre le Guetteur pour référence des dessins et des animations. La copie de réception est `gravure-worktrees/abbaye-gravure/integration`, base `6efdd20`, avec report vérifié des sources de `abbaye-cycles`. La version précédente et le Pilleur gardent leurs copies. Le journal de cette révision se lit depuis le dossier pilote `gravure` avec `node tools/veille.mjs status`.

- [Galerie et essai](../../README.md#essayer-le-bestiaire) · Aventure ouvre les cinq modèles historiques en solo, Cycles conserve les neuf combats d’essai, dont la meute. Les [identifiants de duels](../../src/encounters.gd) gardent chacun leur sauvegarde de test. Aucune nouvelle apparition sur la carte, aucun changement d’équilibrage.
- [Rendu](ART_DIRECTION.md) · Guetteur inchangé, douze silhouettes retravaillées à partir de cinq nouvelles planches. Prises, position des coudes, armes, appuis et cadrage revus à plusieurs instants. Le [sélecteur](../../src/bestiary_view.gd) joue les gestes sur place sans créer de combat. Le [plateau](../../src/group_view.gd) laisse 0,72 s aux actions de soutien et 0,96 s aux transformations, avec une marge avant l’action suivante.
- Contrôles automatiques sur profils isolés · Godot 4.8 standard, `--headless --import`, `--headless --quit` et `--headless --script tests/check.gd` avant reprise et sur la version intégrée. Sorties 0 et marqueurs OK pour les 1 000 graines, les cinq anciens modèles, les huit cycles, les reprises et les rejets d’états incohérents.
- Contrôles en fenêtre · `godot --fixed-fps 60 --script tests/bestiary_visuals.gd -- --test-profile` sur la graine 2. Pour chacune des trois tailles, 1280 × 720, 1600 × 900 et 1920 × 1080, quatorze fiches, aperçus et duels, cinq reprises historiques, reprise du boss, réaction du Prieur et aventure identique octet par octet. Même commande avec [les rencontres](../../tests/encounter_visuals.gd), graines 2, 4, 5 et 9, et [le contrôle des acteurs](../../tests/art_enemies/integration.gd). Clic, glissement, seuil et reprise après transformation vérifiés. Avec [le parcours de carte](../../tests/map_visuals.gd) sur la graine 2, les trois classes vont au bout des quinze étapes et le détour passe à chaque résolution.
- Revue graphique · [Planches de mouvement](../../tests/bestiary_motion.gd) pour 75 animations à cinq instants, positions immobiles et ancrages à un, trois et cinq emplacements. Le Guetteur est contrôlé dans la galerie. Examen de captures au repos et au contact aux trois formats. Les appuis de la meute, les valeurs de base et le nom du geste en cours ont été repris après la première passe, puis contrôlés en fenêtre.
- Retour graphique du 22 décembre · le joueur aime les dessins et relève deux mains identiques et des poignets flottants. Les cinq planches sont conservées. Les [quatre acteurs historiques](../../veille_visuals/enemies/engraving.gd) et les [sept bipèdes à cycles](../../veille_visuals/enemies/cycle_hands.gd) distinguent désormais les faces des mains et partagent le point du poignet avec la manche. Le battant pivote sous les prises. Les griffes du Porte-cercueil s’ouvrent sur leurs poignets respectifs et restent libérées si la pose est interrompue. Guetteur et Chien de fosse inchangés.
- Nouveau contrôle · `godot --fixed-fps 60 --script tests/bestiary_motion.gd -- --test-profile` sur l’intégration. Onze bipèdes, 973 poses au repos et en mouvement, treize instants par action, dont quatre reprises en phase II. Raccords et continuité des pixels vérifiés, ainsi que la transformation interrompue à 14 %. Les 75 animations gardent leurs planches à cinq instants. Examen visuel complémentaire des pouces, mains et objets en gros plan. Essais d’atelier distincts sur 1 460 poses historiques et 1 071 poses à cycles.
- Réception du 22 décembre · le joueur a validé les gestes et les prises corrigées. Les adversaires qui existent uniquement sur fiche, les récompenses et la distribution définitive restent hors de cette révision.

## 22 décembre 2026 · Pilleur de tombes 2c.2e · Épuisement et mises

Le joueur a validé [deux corrections](DECISIONS.md#catalogue-du-pilleur) dans la copie `2c2e-pilleur/integration`, base `6efdd20`. Le [catalogue](../../data/cards/rogue_general_v1.json) conserve ses 37 modèles, leur ordre, leurs clés et la révision 4. L’exemplaire qui crée une copie s’épuise dès la résolution, même gratuit. La cible reste en main et la copie s’épuise à son utilisation. Le [plan de paiement](../../src/rogue_plan.gd) transmet le même montant à l’aperçu et à la résolution. Un sacrifice initial empêche tout remboursement de cette mise. [Compatibilité des sauvegardes](CARD_ENGINE.md#pilleur-et-paiements--2c2e).

- Régression Godot 4.8 sur profils isolés · `--headless --quit` et `--headless --script tests/check.gd` avant et après les corrections. 1 000 graines, reprises, offres historiques et 27 ordres de raretés. Les [cas de paiement](../../tests/rogue_economy_checks.gd) couvrent 16 combinaisons avec sacrifice, avec ou sans créance antérieure, au tour suivant et à la victoire, ainsi que la gratuité et le risque mortel.
- [Rejeu de la graine 19](../../tests/rogue_route.gd) et [simulation sur 1 000 graines](../../tests/rogue_stats.gd) avec `godot --headless --script`. Le premier parcours de contrôle attendait une offre en 7c. La salle verse seulement le butin. Après correction du test, le second usage est refusé au tour 3 de la salle 11b, même après reprise. Une seule copie dans les essais bornés, contre 100 avec la gratuité avant correction. Le témoin à deux exemplaires permanents de la pioche gratuite reste distinct. Voir les [résultats détaillés](PILLEUR.md#observations-du-lot-2c2e).
- [Interface du Pilleur](../../tests/rogue_general_visuals.gd) et [cadres des cartes](../../tests/folio_visuals.gd) · `godot --fixed-fps 60 --script <script> -- --test-profile`. Offres des graines 1, 2, 4 et 7. Coût mixte, absence de remboursement, alerte mortelle, annulation et reprise contrôlés à 1280 × 720, 1600 × 900 et 1920 × 1080. Le bandeau explique l’Épuisement de la copie, qui garde son visuel habituel en main. Un essai automatisé local a couvert les soldes de 0 à 15 PO sur sept formats et la restitution unique d’une ancienne créance simulée.
- Réception du 22 décembre · le joueur valide le lot 2c.2e corrigé et demande son intégration sur `main` dans un commit propre au Pilleur. La livraison du bestiaire fait l’objet d’un second commit.

## 21 décembre 2026 · Pilleur de tombes 2c.2e en essai

Le lot `2c2e-pilleur` est jouable dans sa copie d’intégration, sur la base documentaire `6efdd20`. Les corrections et la réception du 22 décembre sont décrites plus haut. [Parcours d’essai](../../README.md#essayer-les-récompenses-du-pilleur) et [observations d’équilibrage](PILLEUR.md#observations-du-lot-2c2e).

- **Développement** — [37 modèles](../../data/cards/rogue_general_v1.json) dont 16 communes, 16 rares et 5 légendaires. Contrats, dépenses, mises, sacrifices, cadavres, Fouiller, D20, copies et trois Malédictions temporaires. Le départ et les identifiants historiques sont conservés. Les nouvelles offres portent `pool_version = 1`. La reprise préserve les offres provisoires, les décisions en attente et les tirages.
- **Atelier** — [Six motifs provisoires](ART_DIRECTION.md#motifs-du-pilleur), médaillon des Malédictions et indication des cartes injouables. Le joueur doit encore apprécier la lisibilité. Les illustrations de départ restent en place.
- **Régression** — Godot 4.8 standard, profils isolés. Démarrage sans fenêtre et [suite générale](../../tests/check.gd) réussis avant et après raccord. Marqueurs des 1 000 graines, des 37 modèles et des 27 ordres de raretés. Un type de test a été précisé après un premier échec de compilation. Un essai du Guerrier a signalé une réduction de coût indue dans les offres. L’aperçu hors combat a été corrigé et retesté.
- **Fenêtres** — Les neuf suites du duel, du départ du Pilleur, des rencontres, du deck, des récompenses, des trois catalogues généraux et du Reliquaire ont réussi en 1280 × 720, 1600 × 900 et 1920 × 1080. Les [choix du Pilleur](../../tests/rogue_general_visuals.gd) utilisent des mains préparées et des offres tirées en aventure. Le [Reliquaire](../../tests/folio_visuals.gd) couvre 112 modèles sur sept formats et le duel historique.
- **Mesures** — Les 37 modèles sont apparus dans chacun des trois mondes simulés sur [900 000 emplacements](REWARDS.md), sans substitution. [Économie](../../tests/rogue_stats.gd) sur 1 000 graines et essais bornés sur les copies. Une sonde locale a confirmé sur la graine 19 une boucle de pioche à coût nul, +300 avant modificateurs en 100 répétitions. Une seconde sonde a vérifié le défilement et les clics nécessaires avec 11 cartes en main. Les sondes et leurs traces restent dans le dossier local du lot.
- **Décisions du 22 décembre** — Les deux questions soulevées par les essais du 21 décembre sont [tranchées](DECISIONS.md#catalogue-du-pilleur). Les hypothèses et le parcours de reproduction figurent dans la [fiche du Pilleur](PILLEUR.md#observations-du-lot-2c2e). Les spécialisations, la forge et les reliques restent hors du lot.
## 21 décembre 2026 · Bestiaire de l’abbaye en essai

Le joueur a demandé de poursuivre les adversaires qu’il avait déjà conçus. La copie `abbaye-cycles` repose sur `6efdd20`. Le Pilleur 2c.2e garde sa propre copie d’intégration, ses réservations et ses contrôles en attente de réception. Les deux livraisons ne sont pas cumulées. Aucune modification à la carte d’aventure, aux sauvegardes personnelles ou aux valeurs d’équilibrage.

- **Conception retrouvée** — [Chapitres 19 et 20](BESTIAIRE.md), 15 ordinaires, 3 événementiels, 5 élites et 3 boss. Distinction entre les valeurs d’essai et la progression actuelle. Les variantes, les mini-boss et les gains définitifs restent hors de cette première série.
- **Jouable** — [F5 puis Bestiaire](../../README.md#essayer-le-bestiaire) sur le profil de test. Les cinq nouveaux ordinaires, le Bourreau, le Prieur et le Grand Sonneur donnent neuf compositions avec la meute. [Catalogue](../../data/bestiary_v1.json) séparé de la carte, [décisions et seuils](../../src/enemy_cycles.gd), [sélecteur et intentions](../../src/bestiary_view.gd). Chaque composition conserve son duel. Retour possible à l’aventure en cours.
- **Contrôles métier** — Godot 4.8 standard, démarrage et suite générale sur la base puis en intégration. [Cycles et réactions](../../tests/bestiary_checks.gd), [états persistants et données invalides](../../tests/bestiary_save_checks.gd), témoins des groupes, 1 000 graines. Le prochain glas tient compte de l’expiration des statuts, vérifiée sur huit combinaisons. Sur la graine 4, la résolution automatique de l’incantation du Mage n’ajoute aucune charge après sa mise en jeu.
- **Fenêtres** — 1280 × 720, 1600 × 900 et 1920 × 1080. [Neuf fiches et neuf entrées en combat](../../tests/bestiary_visuals.gd) par taille, reprise du boss, énergie du Prieur et sauvegarde d’aventure identique octet par octet. Essais des [rencontres historiques](../../tests/encounter_visuals.gd) et [quatre parcours par résolution](../../tests/map_visuals.gd), dont le détour. Sondes locales aux seuils du Bourreau (19 puis 20 PV), à la transformation du Grand Sonneur et à la reprise en phase II. Les sondes de seuil utilisent des dégâts préparés.
- **Atelier** — [Huit silhouettes vectorielles originales et animées](../../veille_visuals/enemies/CYCLES.md), 49 animations échantillonnées à 21 instants. Reprises des doigts sur les manches, de la main libre du Bourreau et des gestes du Moine, du Pénitent et du Croque-mort après inspection croisée. Les poses rapprochées et les armes longues ont été revues sur le plateau. La révision du 22 décembre remplace ces premières propositions.

### Simulation des cycles

[Simulation](../../tests/bestiary_sim.gd) sur les graines 1 à 100, trois classes, neuf groupes. Le pilote utilise les intentions et les cartes visibles avec une heuristique de protection et d’attaque, à pleine vie, avec la Cloche fendue et les dix cartes de départ. Aucun combat n’a atteint la limite de 50 tours. Les 2 400 combats contre les huit groupes hors boss se sont soldés par une victoire. Résultats face au Grand Sonneur sur 100 combats par classe.

| Classe | Victoires | Défaites | Tours moyens | PV moyens sur les victoires |
|---|---:|---:|---:|---:|
| Pilleur | 4 | 96 | 12,85 | 4,25 |
| Mage | 63 | 37 | 10,48 | 11,56 |
| Guerrier | 53 | 47 | 12,15 | 11,40 |

Ces mesures isolent la rencontre. L’état du personnage à l’entrée d’un boss, les récompenses acquises et la stratégie réelle du joueur peuvent changer le résultat. Tester les decks construits et le coût du trajet avant de régler la difficulté. La copie testée ne contient pas les nouvelles récompenses du Pilleur.

## 21 décembre 2026 · Conception du Pilleur validée

Le joueur a validé les [arbitrages du lot 2c.2e](PILLEUR.md#arbitrages-du-lot-2c2e), les 37 récompenses générales et [six motifs provisoires](ART_DIRECTION.md#motifs-du-pilleur). La règle de copie reste celle de la v2, sans exclusions supplémentaires. L’équilibrage reste à tester.

Sur la base `48f5ac4`, le développement de ce lot n’a pas commencé. Le départ est jouable et les offres utilisent encore ses modèles. Aucun changement des données, des sauvegardes ou de l’interface.

## 21 décembre 2026 · Cartes du Reliquaire validées

**Le joueur a validé le lot après essai dans Godot.** Il trouve les illustrations difficiles à distinguer et souhaite les conserver en l’état pour le moment. Les trois rôles ont travaillé à partir du commit Mage `aafb8c7`. À sa demande, les 113 fichiers du lot `reliquaire-cartes` ont été transférés sur `main` après vérification des empreintes de la livraison validée. Les copies de travail sont conservées. La [version jouable](../../README.md#essayer-les-cartes-du-reliquaire) se lance désormais depuis le projet habituel.

- **Images** — [42 illustrations](../../veille_visuals/folio/README.md) identifiées dans le relais, 18 cartes de départ et de peuple et 24 récompenses du Guerrier. Les empreintes des images et du heaume de secours concordent avec les sources. Imports Godot avec mipmaps. Les 29 récompenses du Mage partagent une châsse violette, Souvenir noyé porte un médaillon immergé provisoire.
- **Interface** — Même cadre en main, sur les offres, dans les piles et dans la fiche d’un exemplaire. Les [résumés](../../src/card_summary.gd) lisent les valeurs projetées par le moteur. Les infobulles conservent les précisions. La relecture en fenêtre a conduit à préciser notamment Mémoire fragmentée, les accélérations, la Surcharge et la neutralisation. La classe conserve le nom Mage.
- **Régression** — Godot 4.8 standard sur profils isolés, lancement sans fenêtre et `tests/check.gd` réussis avant et après intégration, codes 0 et marqueur des 1 000 graines. Le [contrôle de catalogue](../../tests/folio_checks.gd) inclut les 72 modèles actuels et les trois cartes de révision 1.
- **Fenêtres** — [Reliquaire](../../tests/folio_visuals.gd) aux sept formats et essais des duels, des groupes, du deck, des récompenses du Guerrier et des choix du Mage en 1280 × 720, 1600 × 900 et 1920 × 1080. Contrôles de recherche, clavier, clic, glissement, reprise et revanche. La main de dix cartes vérifie la réduction de coût avant la Surcharge à 3 PV. Les mains composées servent aux essais de lisibilité et de neutralisation.
- **Périmètre** — Les données de jeu, les règles de combat, les sauvegardes et le relais artistique restent intacts. Le bandeau de combat emploie encore « blocage ». La refonte des jauges et des autres contrôles reste à planifier.

## 21 décembre 2026 · Lot 2c.2d du Mage validé

**Réception du joueur le 21 décembre 2026.** Après les contrôles des trois rôles sur la base documentaire `ea9c9f0`, le lot `2c2d-mage` a été clôturé. La livraison a été transférée sur `main` et les copies de travail ont été conservées. [Parcours de test](../../README.md#essayer-le-catalogue-du-reliquaire).

- **Mage** — [29 modèles distribués](../../data/cards/mage_general_v1.json), dont 12 communes, 12 rares et 5 légendaires. Dualité, Surcharge, D20, accélérations et Pactes. Distorsion amplifie chaque incantation une fois. Mémoire exige une défausse non vide. Son bonus suit l’exemplaire même après défausse et remélange dans le tour. Le Grimoire laisse le deck permanent intact.
- **Abbaye** — Les trois classes peuvent recevoir 30 PO et [Souvenir noyé](../../data/cards/curses_v1.json) à la stèle. Première pioche de chaque combat, −2 INT. Neutralisation pour 1 énergie. Le Catalyseur avance les sorts à chaque pioche effective. Les anciennes visites, les offres provisoires déjà payées et les trois départs sont conservés.
- **Corrections** — Les essais de revanche emploient la même graine pour l’incarnation et le combat. La reprise accepte un exemplaire de Mémoire défaussé par Concentration, sans seconde attribution du bonus. [Tests de combat](../../tests/mage_general_checks.gd) et [d’aventure](../../tests/mage_reward_checks.gd).
- **Régression** — Godot 4.8 standard, assertions actives et profils isolés. Lancement sans fenêtre et `tests/check.gd` avant développement et après intégration, code 0 et marqueur final des 1 000 graines. Les 27 combinaisons ordonnées de raretés et la reprise de la stèle pour les trois classes sont couvertes.
- **Distribution** — [100 000 offres par monde et par catalogue](REWARDS.md#résultats-statistiques), salle 1c, Chance 10. Les 29 modèles apparaissent dans chaque monde, aucune substitution sur 900 000 emplacements du Mage. Les mondes 2 et 3 sont simulés.
- **Traversées complémentaires** — Combats joués par les actions de [map_checks](../../tests/map_checks.gd) sur 15 étapes, avec reprises. Graine 1, les trois raretés jouées, 27 PV et 100 PO à la fin. Graine 2 par 1a, marché en 9a, neutralisation en 11a et 15a avec retour de 17 à 19 INT, 29 PV et 123 PO à la fin.
- **Fenêtres** — `mage_general_visuals`, `mage_visuals`, `reward_visuals`, `deck_visuals` et `map_visuals` en 1280 × 720, 1600 × 900 et 1920 × 1080. Codes 0. Les [choix et annulations](../../tests/mage_general_visuals.gd), les piles, les offres, le journal et les reprises ont été exercés. Le parcours de la carte confirme douze marqueurs sur sa relance.
- **Équilibrage à suivre** — Évaluer les [deux modes de cumul](MAGE.md#contrôles-du-catalogue), la priorité de Constellation brisée et le prix du marché. À la réception du Mage, les cartes utilisaient encore les pictogrammes de combat. Le raccord du Reliquaire fait l’objet du lot graphique ci-dessus. Certains libellés conservent « blocage » pour l’armure. Les voies, la forge, les sorts interdits et le catalogue du Pilleur restent hors du lot.

## 21 décembre 2026 · Lancement du lot 2c.2d

Le joueur a [validé le catalogue du Mage](DECISIONS.md#catalogue-du-mage), ses 29 récompenses générales et les [règles des quatre rares](MAGE.md#règles-des-rares-du-lot-2c2d). Prévoir le marché optionnel de Souvenir noyé à la stèle pour toutes les classes. Le lot 2c.2d est demandé. Les voies, les sorts interdits, la forge et le catalogue du Pilleur restent hors périmètre.

Au moment du commit documentaire sur la base `4a85a42`, le Mage conservait son départ et ses offres provisoires. Vérification documentaire des 29 noms distincts, de la sélection des huit cartes et des clés historiques. Contrôles Godot 4.8 sur profils isolés avant et après rédaction, lancement sans fenêtre et régression terminés avec le code 0 et le marqueur attendu. Ces contrôles portent sur le jeu existant. Aucun changement d’interface ni nouvel essai en fenêtre.

## 21 décembre 2026 · Inventaire de conception

L’[inventaire des décisions et de leur mise en jeu](INVENTAIRE.md) rapproche les fiches métier des données, des scripts et des tests de la révision `ce8cad4`. Au moment de cet inventaire, le dernier lot de jeu était 2c.2c.

- Les 24 récompenses du Guerrier sont distribuées. Les offres du Mage et du Pilleur utilisaient alors les modèles de départ. Le remplacement exigeait de couvrir la reprise des [reçus provisoires déjà payés](INVENTAIRE.md#sauvegardes-et-graines).
- Le tirage du fragment laisse une trace sans pouvoir utilisable. La cinquième mort en duel programme la rencontre du Fossoyeur. La carte d’essai enregistre les décès sans programmer cette rencontre. Les [souvenirs](INVENTAIRE.md#incarnations-et-déblocages) restent à développer.
- Contrôles sur profils isolés selon le [README](../../README.md#vérifier). Avant et après rédaction, lancement sans fenêtre et suite de régression terminés avec le code 0, marqueurs attendus présents, aucune erreur Godot ou GDScript. Correspondances contrôlées pour les identifiants, noms et coûts des 24 cartes du Guerrier, les noms des 29 lignes du Mage et des 37 du Pilleur, les 15 passifs et les volumes des huit voies documentées. Aucun changement d’interface ni nouvel essai en fenêtre.

## 21 décembre 2026 · Organisation multi-agents

**Dernier lot de jeu livré — 2c.2c.** La base `49eb4c5` inclut le travail du Guerrier, les ajustements d’interface et la fusion documentaire. Le [workflow](WORKFLOW.md) est installé localement sur cette base. Vérifier le statut Git et `node tools/veille.mjs status` avant de poursuivre. Aucun lot de jeu lancé par cette installation.

- Trois profils Codex propres au projet, un seul orchestrateur, arbitrages et publications réservés au joueur. Le pilote crée les espaces isolés à la demande. Les journaux locaux restent en dehors du dépôt.
- Qualification sous Windows avec Node 20.20.2 et Codex CLI 0.179.0. Délégation réelle aux trois profils et reprise CLI par identifiant vérifiées avec `tools/Check-Agents.ps1`. Le mode éphémère a rencontré une erreur d’héritage du contexte. Utiliser des missions autonomes et une session persistante. Un sous-agent de l’application a généré et restitué une image témoin hors projet.
- `node tools/veille.test.mjs --godot` réussi dans un clone jetable. Quatre worktrees détachés, protection des références, refus des collisions, journal altéré, copie binaire, interruption, correction et clôture vérifiés. Les livraisons de l’exercice utilisent des fichiers synthétiques. Le premier lot réel devra vérifier les accès des agents aux worktrees voisins et les contrôles métier propres au lot.
- Contrôles Godot 4.8 sur profils isolés. La qualification du workflow ne constitue pas une validation artistique ou d’équilibrage. Aucune modification d’interface à contrôler en fenêtre.

## Historique · Reprise après fusion documentaire

Lors de la fusion, `main` partait de `a6b5316`, sept commits devant la référence locale `origin/main`. Le catalogue Guerrier, sa fiche, les tests généraux et le parcours figuraient encore parmi les travaux locaux. Les commits `4281dc1`, `d454a10` et `49eb4c5` ont ensuite permis de publier l’ensemble. Le repère Mage `fcf5a31` et le prototype distant à deux scripts cités dans la transmission ne sont pas des bases de restauration.

Le dernier rapport joint concerne 2c.1 bis. Les entrées suivantes et les suites [consultation](../../tests/deck_checks.gd), [récompenses](../../tests/reward_checks.gd) et [catalogue](../../tests/general_checks.gd) établissent la suite locale. Le seuil de cinq décès est enregistré. Le dialogue et les souvenirs restent futurs.

**Contrôles de fusion** — Protocole du [README](../../README.md#vérifier) sur profils isolés, sans changement de jeu ni d’interface. Avant et après fusion, `godot --headless --quit` et `godot --headless --script tests/check.gd` terminés avec le code 0, marqueurs de régression présents et aucune erreur Godot ou GDScript. Les essais en fenêtre mentionnés dans les lots précédents restent des résultats historiques.

**Proposition de reprise lors de la fusion** — Après essai du Guerrier et de la lisibilité de la carte, préparer le Mage en 2c.2d. Le [volume a depuis été confirmé](DECISIONS.md#catalogue-du-mage). L’ordre Mage puis Pilleur est une recommandation dans la plage 2c.2d–e. Aucun lot lancé pendant cette fusion.

**État à la fusion documentaire du lot 2c.2c.** Première tranche du 2b.3 bis intégrée, décor et personnages du duel. La refonte de l’interface et des cartes reste à faire.

## 20 décembre 2026 · Lot 2c.2c

- **Guerrier** — [24 modèles généraux](GUERRIER.md), dix cartes au départ. Ripostes après action, armure absorbée, sacrifice réel, compteurs, pioche différée et bonus de zone. Les valeurs de forge restent dans la fiche de conception.
- **Reproductibilité** — [Enquête graine 2](REWARDS.md). Nouveau reçu v2, 14 PO sans fragment pour les trois classes en 1c. Les offres v1 et celles sans reçu restent lisibles.
- **Contrôles** — Cinq passifs, reprise entre deux acteurs, 27 combinaisons ordonnées de raretés, 900 000 emplacements du Guerrier sans substitution, 15 étapes avec les trois raretés jouées. Fenêtres 1280 × 720, 1600 × 900 et 1920 × 1080. [Commandes et itinéraire](../../README.md#essayer-le-catalogue-du-guerrier).
- **À évaluer en jeu** — Prix des sacrifices sur la durée, cumul des ripostes et intérêt du Charisme. Rendu générique conservé. Les deux autres catalogues restent à faire.

## 20 décembre 2026 · Lot 2c.2b (historique des tirages v1)

- **Récompenses** — Or de salle distinct des primes, trois cartes facultatives sans relance ni compensation, un tirage de fragment à 30 %. [Mesures et conventions](REWARDS.md).
- **Contrôles** — 100 000 offres par monde et par catalogue à 10 de Chance. Trois classes aux trois résolutions, consultation, prise, passage, six processus de reprise, offres anciennes sur les deux graphes. Graines 12 et 17 du Pilleur gobelin, paiement de 62 PO au total après une prime de 10 et un gain de 12. [Essai manuel](../../README.md#tester-les-récompenses).
- **À confirmer** — Source uniforme parmi les ennemis initiaux vaincus. Fragments enregistrés sans consommation. Rareté commune de transition pour les cartes de départ. Aucun catalogue de classe supplémentaire.

## 20 décembre 2026 · Lot 2c.2a

- **Consultation** — Bouton permanent en aventure et en combat, six vues, recherche, filtre, tri, grille défilante et fiche détaillée. [Procédure de vérification](../../README.md#consulter-ses-cartes).
- **Contrôles** — Trois classes, révisions historiques et scénarios, doublons, transformation, amélioration individuelle, carte temporaire simulée, piles vides, incantations et Pactes. Contrôle de 200 exemplaires en mémoire et de 100 en fenêtre. Après 1 000 consultations, le profil, les piles, les tirages de pioche, de critique et de cible sont inchangés.
- **Limites** — Aucun nouveau catalogue ni nouvelle rareté. Les futurs aperçus d’amélioration nécessitent des définitions de cartes. Aucun changement de format de sauvegarde.

## 20 décembre 2026 · Acteurs de l’abbaye

Les quatre scènes V2 de `veille_visuals/enemies/` sont raccordées dans `src/group_view.gd` et `src/duel_stage.gd`. Le Guetteur et les groupes historiques gardent leur dessin. Le compteur d’actions résolues pilote aussi les gestes sans dégâts. La reprise restaure le battant et la phase du porteur sans rejouer le geste. Aucun changement de règles ou de sauvegarde.

Tests sur copie isolée avec Godot 4.8 · `tests/art_enemies/integration.gd` et `tests/encounter_visuals.gd` (trois classes, ciblage, seuil et seconde forme aux trois résolutions). Le parcours de quête complet du Noyé reste à essayer en partie.

## Avancement

Suivre l’[ordre de réalisation](ROADMAP.md#ordre-de-réalisation). À chaque intervention, dater le bilan, déplacer les fonctionnalités entre les colonnes et noter les contrôles effectués. Un tiret indique qu’aucun travail n’est recensé dans la colonne. Une fiche de conception seule ne vaut pas implémentation.

| Lot | Implémenté | En cours | Reste à faire ou à vérifier |
| --- | --- | --- | --- |
| 0 · Sélection | Trois profils, trois artefacts, aperçu, récapitulatif, retour et nouvelle graine. Neuf combinaisons retestées. | — | — |
| 1 · Duel | Guerrier, Mage ou Pilleur contre Guetteur, intention et perte prévue, énergie, pioche, défausse, remélange, blocage, victoire, défaite et revanche. Duel rejoué en fenêtre. | — | — |
| 2a.1 · Profils | Six caractéristiques, total affiché, Pilleur de tombes et aperçu de Coup précis. Sept totaux observés pour chaque classe sur 1 000 graines. | — | Évaluer la lisibilité sur d’autres écrans. |
| 2a.2 · Historique | Profil JSON v1, statistiques, historique, reprise du duel, abandons confirmés, revanches isolées et événement en attente après cinq morts. | — | Évaluer le défilement avec un historique long et la lisibilité à plusieurs résolutions. |
| 2a.3 · Races | Dix définitions, cinq disponibles, tirage indépendant, valeurs finales et modificateurs signés, PV, récapitulatif et historique. Compatibilité avec les anciens duels. | — | Vérifier le survol des noms et le parcours complet sur l’écran du joueur. |
| 2a.4 · Passifs de combinaison | 15 couples vérifiés, quatorze effets actifs depuis 2b.6, un différé, affichage et sauvegarde compatibles avec les anciens duels. | — | Évaluer en jeu les effets avec les [graines de référence](../../README.md#vérifier-les-passifs). |
| 2b.1 · Moteur de cartes | Catalogue, deck, exemplaires, aperçu, résolution, migration v2 et références 2a.4. | — | Vérification manuelle des infobulles et de la reprise sur le poste du joueur. |
| 2b.2 · Statuts | Quatre statuts, opération apply_status, provenance, Combat déloyal, interface, sauvegarde v2 et scénario isolé. | — | Évaluer les infobulles et le confort de lecture en jeu. |
| 2b.3 · Critiques, Épuisement et Pactes | Flux indépendant, aperçus, pile consultable, trois pouvoirs, deux modes de cumul, reprise v2 et scénario isolé. | — | Essai manuel des infobulles et du rythme de jeu. |
| 2b.3 bis · Présentation du combat | Décor animé, cinq variantes du Guerrier, Guetteur, attaque, garde, blocage, blessure, critiques et fins de duel. | — | Deuxième tranche à réaliser après essai de la première. Interface, cartes et lisibilité des nombreux effets. |
| 2b.4 · Guerrier et peuples | Neuf exemplaires de classe, une carte de peuple, pioche conditionnelle et sauvegarde des copies. | — | Évaluer l’intérêt de Frappe lourde face à deux Coups d’épée. |
| 2b.4 bis · Caractéristiques dynamiques | [Sources, durées, Pactes, vols, échange et PV temporaires](MODIFIERS.md). Scénario isolé et reprise v2. | — | Évaluer les commandes et infobulles en jeu. Préciser les interactions de Vitalité et les échanges multiples. |
| 2b.5 · Mage jouable | [Dix cartes, trois emplacements, Concentration](MAGE.md), cinq passifs, prévisions, animations, reprise et revanche. | — | Essayer les [graines du Mage](../../README.md#essayer-le-reliquaire). |
| 2b.6 · Pilleur de tombes | [Deck, critiques, Feinte, Contrat, bourse et quatre passifs](PILLEUR.md), reprise, historique et revanche. | — | Essayer les [graines du Pilleur](../../README.md#essayer-le-pilleur-de-tombes). Déterreur B intégré. Négociateur en attente du marchand. |
| 2b.7 · Combats multiples | [Un à cinq ennemis](Veille-2b7.md), intentions, visée, reprise par acteur, primes et redirection. | — | Évaluer le [confort du ciblage](../../README.md#essayer-les-combats-multiples) et confirmer Feinte sur une zone. |
| 2b.8 · Comportements et rencontres | [Trois prototypes, cinq compositions](Veille-2b8.md), intentions engagées, soins, Rage, transformation et reprise. | — | [Essais en jeu](../../README.md#essayer-les-rencontres), illustration des trois acteurs, réglages et limites d’apparition. |
| 2c.1 · Exploration | [Première aventure](EXPLORATION.md), carte, 15 étapes, quête, récompenses de test, continuité et reprise. | — | Essai joueur des [graines 1, 2 et 5](../../README.md#essayer-labbaye). Évaluer rythme, difficulté, lisibilité et choix. |
| 2c.1 bis · Carte étendue | [Quatre voies, brume et icônes](EXPLORATION.md#mesures-comparées), zoom, reprise v1 et v2. | — | Évaluer les convergences locales, la visibilité et les décisions sur une nouvelle aventure. |
| 2c.2a · Consultation | [Deck et piles de combat](CARD_ENGINE.md), détails par exemplaire et projections sans tirage. | — | Essai joueur des filtres et de la lisibilité des calculs. |
| 2c.2b · Récompenses | [Or et offres figées](REWARDS.md), fragments de test et compatibilité des anciennes offres. | — | Confirmer la source du fragment dans les groupes. |
| 2b.9 · Équilibrage | — | — | Simulations automatiques et essais comparatifs des trois classes. Comparer les décisions tactiques au deuxième tour sur cinq graines communes et évaluer le plaisir de jeu. |
| 2c.2c · Guerrier | [12 communes, 8 rares et 4 légendaires](GUERRIER.md). | — | Valider les conventions de riposte et l’équilibrage en jeu. |
| 2c.2d · Mage | — | 29 modèles, Malédiction de la stèle et reprise des anciennes offres. | Vérifier le catalogue, le combat, la sauvegarde et les trois résolutions. |
| 2c.2e · Pilleur | — | — | Lot distinct. |
| 3 · Premier monde | — | — | Deux combats, repos ou mini-boss, puis boss. Ajouter or et offres persistantes, dont une carte facultative sur trois en combat ordinaire. Reprendre entre salles avec PV et deck conservés, effets temporaires expirés. |
| 3b · Fragments | — | — | Inventaire et pouvoirs ennemis, fragment garanti de chaque boss. Tester trois activations puis une carte, l’annulation, l’inventaire plein et le double clic. |
| 3c · Forge et marchand | — | — | Forge sur la carte, améliorations par exemplaire, tarif croissant par visite et une destruction maximum. Vérifier la reprise et réserver les cartes neutres au marchand et aux événements. |
| 4 · Spécialisation | — | — | Trois voies par classe. Choix facultatif et définitif par événement ou en échange de la récompense de fin de monde. Vérifier le passif au combat suivant et les offres propres à chaque classe selon la roadmap. |
| 5 · Traversée | — | — | Monde A puis deux choix successifs parmi B, C et D, avec règles et boss locaux. Tester les six parcours sans répétition sur plusieurs graines. Mesurer durée et difficulté. |
| 6 · Récits | — | — | Flambeur, deux événements courts, chaîne en trois temps et tests de caractéristiques. Vérifier les conséquences sur tous les itinéraires et l’absence de gain répété après reprise. |
| 6b · Souvenirs | — | — | Programmer la rencontre unique du Fossoyeur à la cinquième mort définitive. Vérifier la reprise avant et après dialogue, l’origine des souvenirs et leur consommation définitive. |
| 7 · Héritage | — | — | Victoire finale et éditeur lié au profil permanent. Tester le verrouillage avant la victoire puis une traversée avec une classe créée après redémarrage. |
| 8 · Démo | — | — | Illustrations et sons originaux, transitions, réglages et export PC. Tester sauvegardes et textes à plusieurs résolutions, puis observer trois personnes sans explication. |

## État technique et limites du lot

- **Profils.** Les [données](../../data/start.json) définissent les bases, les dominantes et les formules d’aperçu. Le [générateur](../../src/departure.gd) utilise six tirages binaires pour faire varier le budget de 57 à 63, puis quatre transferts bornés à total constant. Écart maximal de deux points par valeur, dominante préservée à égalité près. Une même graine reproduit les nouveaux profils. Les tirages ont changé depuis le lot 1.
- **Races.** Le [catalogue](../../data/races.json) et le [tirage indépendant](../../src/races.gd) interviennent après la génération de base. La dominante et les contraintes de budget et de variation s’appliquent avant les bonus. Les calculs utilisent les valeurs finales. Les cinq cartes initiales utilisent les références du catalogue. Les peuples verrouillés restent inchangés.
- **Compatibilité.** Les champs facultatifs `race_id` et `generated_stats` complètent les valeurs finales `stats` en v1. Une reprise conserve la race et les valeurs enregistrées, indépendamment des déblocages actuels. Les anciennes incarnations restent sans race, affichées « Race inconnue ».
- **Duel.** Le [deck en révision 2](../../data/decks/prototype_v2.json) s’applique au Guerrier. Le Mage utilise la [révision 3](../../data/decks/prototype_v3.json) et le Pilleur la [révision 4](../../data/decks/prototype_v4.json). Les anciens duels et leurs revanches conservent la [révision 1](../../data/decks/prototype_v1.json). L’interface affiche « blocage » pour l’armure.
- **Progression.** [La chronique](../../src/chronicle.gd) ouvre une incarnation à l’entrée en combat et distingue victoire du duel, victoire finale, défaite définitive et abandon. Les revanches de test laissent le bilan et la partie normale intacts. La cinquième mort marque la rencontre du Fossoyeur en attente. Le dialogue et les souvenirs restent au lot 6b.
- **Sauvegarde.** [Le stockage](../../src/profile_store.gd) rassemble profil, historique et duel actif dans un document versionné sous `user://`. Chaque action valide du duel normal enregistre les compteurs et la position complète. La v2 introduit les exemplaires et archive le profil v1 avant réécriture. Une version incompatible est préservée. Voir le [README](../../README.md) pour la récupération et les tests isolés.

## Points ouverts

Le [catalogue validé pour les essais](PASSIFS.md) distingue les effets suivants.

| Classe | Actifs | Différés et dépendances |
| --- | --- | --- |
| Guerrier | Vétéran, Discipline martiale, Forteresse vivante, Soif de bataille, Combat déloyal | — |
| Pilleur de tombes | Œil du prédateur, Chercheur d’or, Brutalité inattendue, Opportuniste | Négociateur attend le marchand. |
| Mage | Érudit, Maîtrise arcanique, Gravure runique, Magie brutale et Magie instable | Le départ elfe ne déclenche pas sa remise. Test avec une carte isolée à 2 énergies. |

Une combinaison verrouillée simulée sans définition reste consultable. Les anciens duels sans identifiant gardent leurs règles. Les nouvelles incarnations enregistrent le passif et la position active conserve la remise consommée ou la série en cours. Aucun changement du générateur ni des conditions de déblocage.

Le barème des critiques est intégré. Fouiller et les prix de forge restent des propositions.

## Vérifications du 18 décembre 2026

Les [tests](../../tests/check.gd) vérifient les bases par nom, les six valeurs, les limites, la dominante, les aperçus et la reproductibilité des 3 000 profils des graines 0 à 999. Les neuf parcours de sélection et le duel sont couverts.

Les [tests de sauvegarde](../../tests/save_checks.gd) couvrent création, lecture par un second processus, reprise déterministe, interruption, corruption, refus d’une version inconnue, abandon et seuil de cinq décès sans doublon. Les deux commandes du [README](../../README.md) ont réussi avant et après le lot avec Godot 4.8 standard. Démarrage sans fenêtre et suite de tests terminés avec le code 0, sans erreur Godot ni erreur de script.

```text
OK / profil isolé, redémarrage, reprise, secours, seuil et revanches
OK / 15 passifs, 5 effets actifs, reprise et anciens duels
OK / 10 races, 15 couples, 3 000 profils de base inchangés et reprise
OK / 1 000 graines, 9 combinaisons, duel, victoire, défaite et revanche
```

**Lot 2a.2 en fenêtre à 896 × 504** — Profil de test séparé. Fermeture après Garde au tour 2 puis reprise avec 54 PV, 7 de blocage, 2 énergies et les quatre mêmes cartes. Après Contre puis une revanche de test, le bilan affiche une incarnation, un duel gagné, aucune victoire complète, une élimination, 38 dégâts infligés, 6 reçus et un record de 11 PV retirés.

**Lot 2a.3** — Rendus de sélection vérifiés en fenêtre à 1280 × 720, 1600 × 900 et 1920 × 1080. À la graine 1, le nouveau Guerrier elfe a 14 en Vitalité et 58 PV avant artefact. L’empreinte des 3 000 tirages avant bonus correspond au lot 2a.2. Les [tests des races](../../tests/race_checks.gd) couvrent aussi le déblocage artificiel du Vampire, deux rechargements et la conservation des modificateurs.

**Lot 2a.4** — [Tests des passifs](../../tests/passive_checks.gd) sur profil isolé. Les trois Heurts de l’Orc infligent 6 dégâts de plus que la même séquence sans passif. La graine 1 conserve le scénario à 52 PV après les trois Heurts et Garde. Sélection contrôlée aux trois résolutions, récapitulatif, duel et historique du Gobelin à 1280 × 720. La comparaison du Mage gobelin reste différée avec son combat.


## Contrôles du lot 2b.1

- Avant migration, capture sous Godot 4.8 des [références 2a.4](../../tests/fixtures/) et de trois profils v1. Le générateur et les valeurs du duel sont conservés.
- Après migration, 1 000 empreintes identiques, 30 traces détaillées identiques, 15 combinaisons passif et artefact. Aucune mutation après 1 000 consultations de main pour chacun des profils Humain et Orc. Carte fictive limitée aux tests, 3 puis 8 de blocage et 10 dégâts.
- Profils isolés, reprise avec ou sans passif, secours, second processus et protection des références indisponibles vérifiés. Les six groupes de tests passent.
- Sélection contrôlée en fenêtre à 1280 × 720, 1600 × 900 et 1920 × 1080. Récapitulatif, duel, historique et Contre après Garde à 1280 × 720. À la graine 7, les deux Contres affichent 13 pour 7 de blocage.
- **Correctif de reprise.** L’ancien profil v1 vierge sans somme de contrôle et sa copie identique bloquaient « Entrer en combat ». La récupération archive ce format exact après recherche d’une copie vérifiée. Une progression sans somme reste protégée.


## Contrôles du lot 2b.2

- Les 1 000 empreintes et les 30 traces historiques concordent. Les huit groupes de tests passent sous Godot 4.8. Les anciens profils sans statut restent compatibles.
- Le [scénario isolé](STATUSES.md) vérifie le cumul, les durées, la provenance, le poison mortel, les deux ordres d’effets, les aperçus répétés, le refus des références inconnues et la reprise avant et après un déclenchement.
- Lancement avec les deux arguments de test. Affichage simultané des quatre statuts contrôlé en fenêtre à 1280 × 720, 1600 × 900 et 1920 × 1080. Lame à 12, intention à 3, puis 2 charges restantes après reprise et passage du tour avec une seule Lame.


## Contrôles du lot 2b.3

- Godot 4.8 standard, neuf groupes de tests réussis. Les 1 000 comparaisons, 30 traces détaillées et 3 000 profils historiques concordent.
- [Tests des pouvoirs](../../tests/power_checks.gd) sur profil isolé. Contrôles du taux, des tirages par coup, du multiplicateur 5/2 avec statuts, des piles, des cumuls et de la reprise. Récupération depuis la copie de secours après altération du mode de cumul.
- Scénarios `--powers` et `--statuses` lancés avec `--test-profile`. Contrôles en fenêtre de l’ouverture, de Brèche, des Pactes et du critique à 1280 × 720, 1600 × 900 et 1920 × 1080. Ouverture de la pile épuisée contrôlée.


## 19 décembre 2026 · Première tranche du 2b.3 bis

- Le [composant du relais](../../veille_visuals/battle_view.tscn) est instancié une seule fois derrière la page. Son traitement est suspendu hors combat. Les profils historiques gardent la mention « Race inconnue » avec une apparence humaine de secours. Le jeu n’enregistre aucune substitution.
- [DuelStage](../../src/duel_stage.gd) présente les actions après résolution et sauvegarde. L’impact ennemi est conservé temporairement à part pour distinguer une attaque bloquée d’une perte de PV due au poison. Aucun état visuel n’est sauvegardé. Une animation secondaire de garde ou de disparition peut être interrompue par l’action suivante. Une mort du Guetteur par poison avant sa phase d’attaque lance directement sa disparition.
- Les critiques sont signalés par un nombre doré de 35 pixels et « ! » contre 27 pixels pour un coup normal. La garde reflète le blocage final, y compris la conservation du Nain et les effets des Pactes du rempart et du prédateur.
- Godot 4.8, neuf groupes historiques réussis avant et après intégration, 1 000 duels, 30 traces et 3 000 profils conservés. Scénarios `--statuses` et `--powers` relancés en profil isolé. Le [parcours supplémentaire](../../tests/duel_visuals.gd) vérifie les cinq apparences, la reprise en garde, les clics rapides, le blocage, les blessures, les deux issues, le poison, la revanche et le retour aux profils.
- Contrôles en fenêtre à 1280 × 720, 1600 × 900 et 1920 × 1080. Survol des quatre statuts et des Pactes, contrôle des intentions et aperçus, refus du Vétéran en double et ouverture de la pile épuisée. Le bandeau compact corrige un débordement lors d’un critique avec les trois Pactes. Export du paquet vérifié avec poses et licence.
- Prochaine tranche uniquement après validation visuelle. Revoir la hiérarchie du bandeau, les textes longs, la place des statuts et des Pactes, les indicateurs de pile et les illustrations des cartes. La disposition actuelle dégage le quai avec les contrôles existants. Aucun visuel de carte ni règle de la démonstration n’est utilisé.


## 19 décembre 2026 · Lot 2b.4

- [Spécification](Veille-2b4.md) et [catalogue partagé](../../data/cards/prototype_v2.json). La sélection présente Coup d’épée et la composition au survol. Les définitions historiques, les profils, les tirages de caractéristiques et les passifs restent inchangés.
- **Simulations** — [100 départs et 15 profils](../../tests/warrior_checks.gd), remélange, seuil d’armure, ordre des statuts, Pactes, critique sans second jet, reprise et revanche. Deux copies testées avec amélioration, changement de modèle et suppression indépendants. Les 1 000 empreintes et 30 traces historiques restent identiques.
- **En fenêtre** — [Parcours automatisé](../../tests/duel_visuals.gd) à 1280 × 720, 1600 × 900 et 1920 × 1080. Six cartes, textes, survols, clics, animations, cinq peuples, Trait de lune avec et sans critique, reprise et revanche. Duel historique, statuts et pouvoirs conservés. [Graines et résultats à reproduire](../../README.md#vérifier-les-passifs).
- **Limites** — Œil du prédateur du Pilleur elfe, Gravure runique du Mage nain et Magie brutale du Mage orc sont simulés par activation locale des définitions dans les tests. Leur activation réelle attend les combats des classes correspondantes. Aucune source de duplication, forge, transformation ou suppression jouable. Les valeurs de forge restent des propositions.

### Présentation du duel · Mage C2 et Guetteur

- [Mage C2](../../veille_visuals/mage/mage.gd) intégré à la vue du duel pour les cinq peuples. La classe est transmise à l’entrée, à la reprise et en revanche. Le livre reste devant le col et disparaît avec la main pendant la chute. La main droite du Guetteur et sa crosse passent derrière la robe.
- À cette étape graphique, le duel était réservé au Guerrier. Aucun changement de règles, de cartes ou de sauvegardes. Le [test de présentation du Mage](../../tests/test_mage.gd) sélectionne directement la classe dans la vue.
- Godot 4.8, profil isolé. Démarrage et tests/check.gd réussis avant et après intégration. Tests du Mage réussis. Parcours tests/duel_visuals.gd du Guerrier réussi sans fenêtre et avec rendu à 1280 × 720, 1600 × 900 et 1920 × 1080.


## 19 décembre 2026 · Lot 2b.4 bis

- [Spécification v3](Veille-2b4-bis-v3.md) appliquée. Les révisions 1 et 2 et les traces de référence sont intactes. La sauvegarde v2 conserve les sources, les prélèvements réels et les réserves restantes sans rejouer l’acquisition.
- **Référence** — Godot 4.8 standard sur profils isolés. Démarrage et suite de tests réussis avant et après modification. Les 1 000 duels, 30 traces détaillées, 3 000 profils et 100 départs restent conformes.
- **Simulations** — [Vérifications des modificateurs](../../tests/modifier_checks.gd). Deux voleurs du même modèle dans les deux ordres de restitution avec sauvegarde intermédiaire. VIT, trois cas de plafonnement et restitution sans soin. Armure, reliquats, sacrifice mortel, cumul des six Pactes, double progression, échange, refus de carte et expiration des quatre durées. Deux Faveurs du destin font passer le critique de 34 % à 48 % puis 62 %. Les aperçus conservent le flux aléatoire et Trait de lune utilise un seul jet.
- **Fenêtres automatisées** — Parcours à 1280 × 720, 1600 × 900 et 1920 × 1080. Nouvel essai, reprise en cours d’échange, intentions visibles, survols et clics, réserve et revanche. Duel historique et cartes de peuple aux graines 3, 5, 10, 11, 16 et 90. Lancements directs de `--statuses`, `--powers` et `--modifiers` sous `--test-profile`, code 0.
- **À vérifier manuellement** — [Parcours de la graine 5](../../README.md#essayer-les-caractéristiques-dynamiques), lisibilité et confort de la rangée de commandes. Vol et bonus temporaire de VIT à essayer séparément. L’échange de VIT et les permutations simultanées restent hors périmètre. Le jeu conserve un seul ennemi. Aucun contenu des annexes ni combat du Mage.

## Lot 2b.5 · 19 décembre 2026

- **Combat** — [Incantations](../../src/incantations.gd) payées au lancement et résolues dans l’ordre avant la pioche, ou immédiatement par accélération. Les prévisions utilisent les caractéristiques courantes. Parole interdite observe la file et Magie brutale le blocage à l’impact.
- **Reprise** — Le profil reste en v2. La position conserve les exemplaires hors piles, délais, cibles, choix et remise du Gobelin. Les anciennes révisions restent disponibles en revanche.
- **Godot 4.8** — Import, démarrage, douze groupes de tests, Mage C2 et export du pack Windows réussis sur profil isolé. Les [tests du Mage](../../tests/mage_checks.gd) couvrent 100 départs, les cinq passifs, les coûts de 2, les cibles simulées, la saturation, les changements de caractéristiques et la reprise.
- **Fenêtre** — [Parcours du Mage](../../tests/mage_visuals.gd) et du Guerrier réussis à 1280 × 720, 1600 × 900 et 1920 × 1080. Onze captures du Mage par taille, dont défausse, trois exemplaires distincts, accélération, victoire et défaite. Sélection des 15 couples contrôlée. Lancements séparés des scénarios `--statuses`, `--powers` et `--modifiers` réussis.
- **Limites** — Un seul Guetteur et une Explosion dans le départ normal. Les copies supplémentaires et les cibles multiples sont des simulations de test. Aucun développement des spécialisations ni des systèmes futurs de la fiche Mage.

## Maintenance avant le lot 2b.6 · 20 décembre 2026

Les [exclusions Git](../../.gitignore) protègent les caches, exports, copies de profil et fichiers privés. Les [attributs](../../.gitattributes) précisent les fins de ligne et les ressources binaires sans renormalisation du dépôt. Les [conventions Codex](../../AGENTS.md) précisent le travail simultané et les contrôles sur profils isolés. L’indépendance des six générateurs et les règles des graines personnalisées sont documentées pour les futurs lots. Aucun changement de gameplay.

## Lot 2b.6 · 20 décembre 2026

- **Duel** — Le Pilleur de tombes (`rogue`) utilise la révision 4 avec dix exemplaires, les cinq cartes de peuple partagées et les trois artefacts. Feinte se cumule avant le critique et expire en fin de tour. Mort ou vif applique Contrat avant les dégâts. La marque couvre deux phases ennemies et rapporte une seule prime. Voir [la conception fusionnée](PILLEUR.md) et [le périmètre](Veille-2b6.md).
- **Bourse** — 0 PO avant passif à titre provisoire. La sauvegarde v2 conserve les choix historiques et ajoute au Pilleur solde, primes, Feinte et énergie différée. La graine 9 avec Cloche fendue passe de 40 à 50 PO au tour 2, puis revient à 40 en revanche. Le bilan reste à 50. À la graine 3, le Nain termine à 15 PO.
- **Tests isolés** — Godot 4.8, import et lancement réussis, treize groupes de tests dont [300 départs du Pilleur](../../tests/rogue_checks.gd), 1 000 duels historiques, 30 traces et 3 000 profils. Critique orc à 22 après Feinte, renouvellement, expiration, arrêt sur Poison létal, reprise, abandon et revanche contrôlés. La seconde cible et l’invocation sont simulées. Aucun Poison ajouté au deck.
- **Fenêtre** — Guerrier, Mage et [Pilleur](../../tests/rogue_visuals.gd) contrôlés à 1280 × 720, 1600 × 900 et 1920 × 1080. Douze captures du Pilleur par taille. Fermeture et relance de Godot à la graine 9 avec Contrat actif, 30 PV adverses, 2 énergies et 40 PO. Le coup suivant ramène le Guetteur à 24 PV. Scénarios `--statuses`, `--powers` et `--modifiers` relancés. Pack Windows vérifié.
- **À revoir** — Négociateur attend le marchand. Définir la portée de Feinte sur les attaques multiples avant leur introduction et confirmer la bourse de base avant l’économie complète.

### 20 décembre 2026 · Déterreur B

Le [Pilleur animé](../../veille_visuals/rogue/rogue.gd) remplace le Guerrier et son étiquette provisoire pour les cinq peuples. Le portrait elfe conserve la taille corrigée. Les huit gestes suivent les événements du duel sans modifier le jeu ni les sauvegardes.

Godot 4.8, profils isolés. Démarrage et treize groupes de tests réussis avant et après intégration. Le [contrôle du Déterreur](../../tests/test_rogue_actor.gd) vérifie les appuis, la prise du manche, la frappe, la disparition, la reprise et les changements de classe. Test du Mage et parcours en fenêtre des trois classes réussis à 1280 × 720, 1600 × 900 et 1920 × 1080.

## Lot 2b.7 · 20 décembre 2026

- **Scénarios** — Le duel reste accessible comme auparavant. Les [groupes de test](../../README.md#essayer-les-combats-multiples) utilisent les trois classes, les modèles existants et un profil distinct par taille. Chaque instance garde ses états, son intention et une identité indépendante de sa place. La phase ennemie est sauvegardée après chaque acteur.
- **Présentation** — Le [calque de visée](../../src/targeting.gd) gère clic, glissement et annulation. Les intentions sont individuelles. Le [rendu du groupe](../../src/group_view.gd) conserve le décor et les acteurs de la session Design, dont le Déterreur B des cinq peuples. Les silhouettes ennemies réutilisent le Guetteur.
- **Vérifications** — Godot 4.8, profils isolés. Import, démarrage, 14 groupes de tests, sélection, Mage C2, Déterreur B et export du pack Windows réussis. Les [tests métier](../../tests/multi_checks.gd) couvrent les emplacements réutilisés, vols, Contrats, Poison, éliminations simultanées, invocations, vagues, séries, tirages et sorts interrompus au choix. Les 13 groupes historiques et les trois scénarios du Guerrier sont conservés.
- **Fenêtres** — Guerrier, Mage, Pilleur et [groupes](../../tests/multi_visuals.gd) vérifiés à 1280 × 720, 1600 × 900 et 1920 × 1080. Neuf captures par taille pour les groupes. Deux processus distincts ont vérifié la reprise au troisième acteur après fermeture au deuxième. À la graine 9, 19 PV perdus, même position et mêmes compteurs que sans interruption. À la graine 4, le Mage redirige Explosion sur le Guetteur à 22 PV après impact.
- **Limites** — Les variantes du Guetteur sont des modèles de laboratoire. Les séries de cartes, zones, attaques aléatoires, vols et invocations sont exercés par les tests sans ajout de carte ni de rencontre de production. Confirmer Feinte sur la première vague par cible avant d’introduire des zones dans les decks. Les choix de comportement retenus figurent dans le lot suivant.

### 20 décembre 2026 · Cloche fendue

Le [rendu de la cloche](../../veille_visuals/bell_motion.gd) sépare le fond, le battant et la face avant dans le décor commun au duel et aux groupes. Texture originale conservée. Le battant agrandi de 27 % pivote près du sommet avec 0,92 s de retard. La désactivation du mouvement le laisse vertical.

Sous Godot 4.8, [test du pivot](../../tests/test_bell.gd), démarrage et suite générale réussis sur profil isolé. Parcours du duel et des groupes vérifiés en fenêtre à 1280 × 720, 1600 × 900 et 1920 × 1080.

**Raccord du battant** — Tige allongée de 34 pixels source, soit 8,6 pixels en 1280 × 720. La découpe de la face avant laisse voir la tige derrière la fêlure. Contrôle de continuité ajouté à tests/test_bell.gd. Boucle de 143 images capturée à la résolution logique, démarrage et suite générale réussis.

## Lot 2b.8 · 20 décembre 2026

- **Périmètre** — Le [laboratoire de rencontres](../../README.md#essayer-les-rencontres) propose les cinq groupes du monde 1. Aucun changement de deck, de génération de héros ou de dessin. Les silhouettes du Guetteur, provisoires, sont identifiées par nom, numéro et couleur. La phase II est indiquée sur le panneau.
- **Moteur** — [Catalogue et filtrage](../../src/encounters.gd), [décision et résolution](../../src/enemy_behavior.gd), projection copiée, sauvegarde par acteur, Rage sur les deux camps et signal de corps libérés. Le filtre teste les restrictions des membres et du groupe, y compris une condition narrative fictive. Les réactions à trois attaques et à une mort alliée utilisent des données de test.
- **Vérifications** — Les 15 groupes de `tests/check.gd` passent. Sur 1 000 graines, 375 Marches, 361 couvertures et 264 Heurts au premier tirage, puis 437 Griffes, 291 Acharnements et 272 Hurlements dans l’essai de phase II. Contrôle des cycles, replis, soins, Poison, cibles perdues, primes, réactions, seuils et reprises. Références historiques intactes.
- **Fenêtre** — Guerrier 5, Mage 4 et Pilleur 9 avec la Cloche fendue dans La dernière procession, clic et glissement à 1280 × 720, 1600 × 900 et 1920 × 1080. Guerrier 2 dans Le fardeau, reprise à 24 PV puis après Enfin libre, 12 PV perdus après le second passage sans défense. Vérification du paquet Windows et des scénarios antérieurs.
- **À confirmer** — PV du Sonneur et de la Sœur, limites de progression et poids des compositions. Le commutateur `--known` simule la connaissance sans registre. Les corps ne sont pas utilisables. Carte, événements, cartes de récompense, autres passifs et boss restent à développer ultérieurement.

## Lot 2c.1 · 20 décembre 2026

- **Référence** — [Veille-2c1-v2.md](Veille-2c1-v2.md) remplace la première fiche. [Générateur](../../src/abbey.gd), [incarnation](../../src/journey.gd), [interface](../../src/abbey_view.gd), [données du monde](../../data/abbey.json). Profil de test séparé. Aucun progrès permanent.
- **Vérifications** — 16 groupes dans la suite principale, dont les 15 historiques. 1 000 graines générées deux fois, 793 tracés, 3 à 7 événements par trajet, moyenne 4,95 selon la pondération du [guide](EXPLORATION.md). Comparaison des offres après variation de durée, de critiques et de chemin. Trois réponses, puits évité, détour, sacristie et cinq morts sans événement permanent.
- **Reprise** — Six processus successifs sur la même aventure, avec fermeture sur la carte, en phase ennemie, à la récompense et au puits. Une incarnation, 11 exemplaires et 5 PO après le choix puis la corde. Les sauvegardes des anciens scénarios restent compatibles.
- **Parcours** — Les trois classes terminent les 15 étapes sur la graine 2 aux trois résolutions. Les graines 1 et 5 ont aussi été terminées par le Guerrier en test sans fenêtre. Les trois finales réutilisent des groupes existants. Les essais en fenêtre pilotent les décisions de combat par le moteur et les déplacements par l’interface.
- **Limites** — Valeurs et scènes provisoires. Forge réservée, marchand limité au baume, aucune spécialisation, aucun monde supplémentaire, aucune fin narrative ou progression du Registre. La DA de la carte et les vrais boss restent à concevoir.

### Correction du lot 2c.1 · Découverte des conséquences

Confirmation de déplacement uniforme. La perte du dernier accès au beffroi change uniquement l’état interne. Journal et rappel sur la carte se limitent aux découvertes, y compris lors de la reprise d’une ancienne partie. Les tests couvrent le détour par 8B, les anciens textes et le maintien du chemin secret.

## Lot 2c.1 bis · 20 décembre 2026

- **Génération** — Quatre départs et quatre voies indépendantes, sept colonnes, bifurcations locales et secret conditionnel. Graphe v1 conservé à la reprise. Sur 1 000 graines, aucun repli et 10,60 décisions en moyenne. Voir les [mesures et leurs limites](EXPLORATION.md#mesures-comparées).
- **Présentation** — Instantané filtré commun à la scène de cartographie fournie par Design et au secours autonome. Géographie complète, catégories à trois pas, finale publique, survol, zoom et confirmation neutre. Le journal se limite aux découvertes.
- **Régression** — Suite principale, reprise v1 en six processus, graines 1, 2 et 5, trois classes sur la graine 2, trois choix au puits, évitement et détour. Contrôles de la sacristie, de la reprise et du brouillard. La pertinence des choix et le rythme restent à apprécier en jouant.
- **Fenêtres** — Pour chacun des deux rendus, neuf traversées complètes et trois détours sans révélation à 1280 × 720, 1600 × 900 et 1920 × 1080. Vérification du zoom, du retour à la vue complète, des zones de clic et de la reprise en combat et à la récompense.
