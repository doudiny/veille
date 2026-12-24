# Veille

[Index documentaire](docs/veille/INDEX.md) · [État local](docs/veille/PROGRESS.md) · [Inventaire des décisions et de leur mise en jeu](docs/veille/INVENTAIRE.md) · [Décisions et arbitrages](docs/veille/DECISIONS.md)

Pour coordonner un lot, consulter le [workflow multi-agents](docs/veille/WORKFLOW.md). Depuis la racine, `node tools/veille.mjs status` affiche le travail actif. Node.js 20.10 ou supérieur sert au pilotage uniquement. Le jeu se lance toujours avec Godot.

Prototype de roguelike de cartes, nom provisoire. L’[interface de combat 3a.2b](docs/veille/Veille-3a2b.md) est intégrée sur `main`. L’abbaye propose quinze adversaires ordinaires, [trois rencontres événementielles](docs/veille/Veille-3a3.md), trois élites parmi cinq par aventure et [un boss parmi trois](docs/veille/Veille-3a4.md). Selon le niveau, les offres de l’abbaye puisent dans 31 à 38 modèles pour le Pilleur de tombes, 23 à 30 pour le Reliquaire et 18 à 25 pour le Guerrier. Le Guerrier, le Reliquaire et le Pilleur de tombes sont jouables contre le Guetteur ou dans les groupes d’essai. Testé avec Godot 4.8 standard.

## Démarrer sous Windows

1. Extraire toute l’archive dans un dossier de travail.
2. Dans le gestionnaire de projets Godot, importer project.godot et lancer avec F5.
3. Comparer les profils. « Nouvelle graine » fait varier leurs valeurs. Avec F5 sans arguments, l’éditeur ouvre l’Abbaye sur le profil de test avec la graine 2.
4. Choisir un des trois corps, emporter un artefact puis cliquer sur « Entrer dans l’abbaye ». Si une aventure est en pause, choisir « Reprendre l’aventure ».

## Mon incarnation · 3a.8b.1

Dans l’éditeur, **F5 sans arguments → Reprendre l’aventure** ou **Choisir → artefact → Entrer dans l’abbaye**. Ouvrir **Personnage** ou appuyer sur **P** une fois sur la carte. Sélectionner une caractéristique pour en comprendre le total. Essayer **Deck** et **Artefacts**, puis **Échap** pour revenir à la fiche. **P**, **Échap** ou la croix referment la fiche.

Refaire l’essai pendant un événement, une décision de combat ou une récompense. Attendre la fin d’une résolution avant d’ouvrir la fiche. Vérifier le retour au choix en cours et la position de la carte. La [fiche](docs/veille/Veille-3a8b1.md) ne s’ouvre que dans une aventure active de l’abbaye.

Sur une copie importée, attendre `OK / Mon incarnation 3a.8b.1` pour le contrôle de logique puis pour chaque résolution en fenêtre.

```sh
godot --headless --script tests/incarnation_checks.gd
godot --fixed-fps 60 --disable-vsync --script tests/incarnation_visuals.gd -- --test-profile
```

## Arènes de combat · 3a.8a

Sur `main`, lancer **F5 → Bestiaire → Boss → Veuve aux cent cierges → Choisir mon personnage**. Choisir un corps et un artefact, puis **Entrer en combat**. Terminer le premier tour. La Veuve reste au fond de la chapelle et les trois cierges apparaissent entre elle et le joueur. Vérifier la visée et essayer **Effets réduits**. Un duel déjà commencé peut aussi être repris.

Le bestiaire permet de visiter les [neuf lieux](docs/veille/Veille-3a8a.md#compositions-validées) sans abandonner l’aventure. Le Guetteur ouvre le cimetière, la Sœur des cendres le cloître et le Chevalier du chœur la nef. L’onglet **Événements** rassemble les trois rencontres facultatives. Le Grand Sonneur est aussi accessible depuis **Cycles**. En aventure, une élite prend le décor de la zone traversée.

Exécuter les contrôles séparément sur une copie importée. Attendre `OK / Arènes 3a.8a` une fois pour la sélection et les reprises, puis une fois par résolution pour les combats en fenêtre. Le dernier parcours vérifie aussi le placement de la Veuve pendant le deuil et en seconde phase avec un marqueur `OK / Finales 3a.4` par résolution.

```sh
godot --headless --script tests/arena_checks.gd
godot --fixed-fps 60 --disable-vsync --script tests/arena_visuals.gd -- --test-profile
godot --fixed-fps 60 --disable-vsync --script tests/finale_visuals.gd -- --test-profile
```

## Chemins de l’abbaye · 3a.7b

**F5** sans argument ouvre le profil de test. Pour conserver une partie en pause, choisir **Profils de test → Nouvel essai**. Avec la graine 2, choisir un corps, emporter un artefact et entrer dans l’abbaye.

1. Ouvrir « Vue complète » pour suivre les nouvelles routes jusqu’au sommet.
2. Choisir « Recentrer sur moi » et repérer une diagonale. Deux traits peuvent se croiser sans créer de destination. Suivre le trait doré jusqu’au sceau.
3. Un clic engage le trajet. Revenir aux profils puis reprendre la même aventure pour retrouver les mêmes sorties.

La [carte v9](docs/veille/Veille-3a7b.md) conserve les salles, le catalogue 7 et les règles de combat v8. Une ancienne aventure conserve ses propres liaisons. Exécuter séparément la comparaison de 1 000 graines et les deux parcours en fenêtre. Attendre `OK / Chemins 3a.7b` pour chaque commande, une fois par résolution en fenêtre.

```sh
godot --headless --script tests/path_checks.gd
godot --headless --script tests/path_stats.gd
godot --fixed-fps 60 --disable-vsync --script tests/path_visuals.gd -- --test-profile
godot --fixed-fps 60 --disable-vsync --script tests/path_visuals.gd -- --test-profile --fallback-map
```

## Carte verticale · 3a.7a

Lancer **F5** sans arguments pour utiliser le profil de test. Si une partie est en pause, « Profils de test » puis « Nouvel essai » permettent de la conserver. Sur la graine 2, choisir un corps, emporter un artefact et entrer dans l’abbaye.

- Faire tourner la molette vers le haut ou tirer la carte vers le bas pour voir le clocher. Page précédente et Page suivante déplacent la vue de quatre rangs.
- Essayer « Vue complète », « Agrandir » et « Recentrer sur moi ». La carte se recadre après chaque salle. Ouvrir le Journal puis le fermer conserve le point de vue.
- Un clic sur un sceau doré engage le trajet. Glisser de plus de 8 pixels dans la vue du jeu annule ce clic, même si le pointeur revient sur le sceau avant le relâchement.
- Suivre les chemins jusqu’au quatrième rang pour en voir les catégories. La brume couvre la suite. Le boss reste annoncé. L’option d’effets réduits fige la brume.

Vérifier la [carte verticale](docs/veille/Veille-3a7a.md) avec Godot 4.8 standard. Attendre le marqueur `OK / Carte verticale 3a.7a` une fois en mode sans fenêtre, puis une fois par résolution pour chaque rendu.

```sh
godot --headless --script tests/vertical_map_checks.gd
godot --fixed-fps 60 --disable-vsync --script tests/vertical_map_visuals.gd -- --test-profile
godot --fixed-fps 60 --disable-vsync --script tests/vertical_map_visuals.gd -- --test-profile --fallback-map
```

## Jets de D20 · 3a.6c

Les [jets de combat](docs/veille/Veille-3a6c.md) sont intégrés sur `main`. Avec **F5** sans argument et la graine 2, vérifier la mention **PROFIL DE TEST**, puis ouvrir **Profils de test**. Les deux boutons en bas lancent des duels en mémoire contre le Guetteur, y compris si une aventure est en pause. « Retour aux profils » quitte l’essai.

- **D20 · Pilleur**. Jouer **Le dé du destin** (2 énergies, Pacte unique qui impose de choisir entre deux D20 à chaque jet de combat, aucun jet à la pose), puis **Jet de fortune** (1 énergie, inflige à la cible le résultat ajusté du D20 en dégâts). Les faces 18 et 3 apparaissent ensemble. Cliquer sur un dé, ou le sélectionner avec ← ou → et valider avec Entrée.
- **D20 · Reliquaire**. Jouer deux fois **Orage en bouteille** (1 énergie par exemplaire, après 1 tour inflige à une cible 8 + la moitié du D20 ajusté arrondie à l’inférieur, soit 8 à 18 dégâts de base). Terminer le tour. Le 7 et le 9 deviennent 8 et 10 grâce à la Chance, pour 12 puis 13 dégâts.

Un clic pendant la rotation pose le dé. Pour choisir dans une paire, cliquer ensuite sur le dé voulu. **Effets réduits** montre les résultats sans rotation. Un 20 naturel s’illumine en or et un 1 naturel en rouge. La mention « max. » ou « min. » indique que la correction dépasse une borne.

```sh
godot --headless --script tests/dice_checks.gd
godot --fixed-fps 60 --disable-vsync --script tests/dice_visuals.gd -- --test-profile
```

Vérifier la ligne `OK / D20 3a.6c` pour la logique, les trois tailles de fenêtre et les 78 captures. Les tests utilisent uniquement `user://tests/`.

## Incantations et cartes · 3a.6b

Pour essayer le [lot 3a.6b](docs/veille/Veille-3a6b.md) sur `main`, utiliser **F5** sans argument, graine 2, puis **Bestiaire → Guetteur → Choisir mon personnage → Reliquaire → Cloche fendue → Entrer en combat**. Le bestiaire isole le duel de l’aventure. La Cloche fendue ajoute une carte à la première main.

1. Jouer **Concentration** (0 énergie, avance une incantation de 1 tour ou, sans sort en attente, pioche 1 carte puis en défausse 1 au choix). Cliquer sur une carte, la remplacer, la retirer en cliquant sur le socle, puis sélectionner la dernière carte piochée. Confirmer et terminer le tour. Vérifier que les cartes de la nouvelle main apparaissent à leur arrivée, une seule fois.
2. Jouer **Explosion arcanique** (1 énergie, inflige à un ennemi 10 + 40 % de l’Intelligence arrondis à l’inférieur après 1 tour, soit 17 dégâts annoncés dans cet essai). Survoler le cercle puis la ligne du sort. Le petit chiffre indique le nombre de tours restants, même pour deux sorts de même durée. Faire glisser **Concentration** (0 énergie, avance une incantation de 1 tour ou, sans sort, pioche 1 carte puis en défausse 1 au choix) sur le cercle. Pour essayer le clic à la place, relâcher d’abord hors du cercle, puis cliquer sur la carte et sur le cercle. Le Guetteur passe de 38 à 21 PV et il reste 2 énergies.

Les commandes suivantes doivent afficher `OK / Incantations 3a.6b` une fois pour la logique, puis pour chaque taille de fenêtre.

```sh
godot --headless --quit --script tests/casting_ui_checks.gd
godot --fixed-fps 60 --disable-vsync --script tests/casting_ui_visuals.gd -- --test-profile
```

## Artefacts · 3a.6a

Sur `main`, **F5 → Choisir → Emporter → Entrer dans l’abbaye**. Les nouvelles aventures proposent trois objets selon la classe et les accès du profil. Revenir au choix conserve la même offre. Le premier gain est enregistré avant le départ du mouvement. Sur la carte, ouvrir **Artefacts** pour consulter l’inventaire. En combat, pendant un événement ou sur une récompense, survoler la rangée en haut puis cliquer sur une icône pour ouvrir les détails.

Les 25 artefacts ont leur propre gravure. Pour revoir la planche des six nouveaux dessins et la rangée complète, utiliser `godot --fixed-fps 60 --disable-vsync --script veille_visuals/relics/artifact_plate.gd -- --test-profile`.

Après import, exécuter les [contrôles ciblés](docs/veille/Veille-3a6a.md) sur profils isolés avec les assertions actives. Chercher une ligne `OK / Artefacts 3a.6a` pour le moteur et une par format en fenêtre.

```sh
godot --headless --quit --script tests/artifact_checks.gd
godot --fixed-fps 60 --disable-vsync --script tests/artifact_visuals.gd -- --test-profile
```

## Contenus par niveau · 3a.5c.2

Dans un **profil de test** de l’abbaye, consulter **Dernier bilan** après avoir franchi un palier. À 200 XP dans une classe, une commune et une rare entrent dans les offres possibles de la prochaine aventure. Le deck de départ reste identique. Les [paliers et effets détaillés](docs/veille/Veille-3a5c1.md#déblocages-des-trois-classes--3a5c2) précisent la répartition complète.

Pour contrôler les dix niveaux sans faire monter un profil à la main, lancer après import les deux scripts depuis la racine, un à la fois.

```sh
godot --headless --quit --script tests/unlock_checks.gd
godot --fixed-fps 60 --disable-vsync --script tests/unlock_visuals.gd -- --test-profile
```

[État du lot et limites](docs/veille/Veille-3a5c2.md)

## Essayer la progression de classe · 3a.5c.1

Dans l’éditeur, lancer **F5 sans arguments → Profils de test → Nouvel essai**. Trois Guerriers de peuples différents sont proposés. Les profils qui avaient déjà commencé à jouer gardent les trois classes. Chaque essai dispose de son propre dossier dans `user://sandbox/map/essais/`. À la prochaine ouverture, retrouver l’essai par son numéro dans **Profils de test**. Le lancement par défaut utilise le profil habituel de la carte.

**Choisir → Emporter → Entrer dans l’abbaye**. Avancer d’un rang, puis **Abandonner → Confirmer l’abandon**. Le bilan donne 5 XP et le compteur des morts reste inchangé. On peut aussi abandonner une aventure en pause depuis le sanctuaire. **Dernier bilan** relit les gains enregistrés. [Les dix niveaux](docs/veille/Veille-3a5c1.md) sont indépendants pour chaque classe. À 100 XP, le Guerrier débloque le Reliquaire et le Reliquaire débloque le Pilleur de tombes. Les essais du bestiaire gardent les trois classes et ne donnent aucune XP.

Après import, lancer les vérifications ciblées dans le dossier du projet, la seconde en fenêtre.

```sh
godot --headless --quit --script tests/progression_checks.gd
godot --fixed-fps 60 --disable-vsync --script tests/progression_visuals.gd -- --test-profile
```

## Essayer le lot 3a.5b.2b

Lancer **F5 → Bestiaire → Chœur → Jumeaux du dernier office → Choisir mon personnage**. Choisir un personnage et un artefact, puis survoler chaque frère avant de viser. Pour l’Abbé, consulter les trois emplacements après sa première Rature. Les nouvelles aventures et les essais du bestiaire utilisent les règles de combat v8. Une reprise ou une revanche conserve les règles de sa version.

Les [résultats de simulation](docs/veille/RESULTATS-3a5b2b.md) distinguent le comportement du pilote et les réglages des ennemis. Contrôles depuis la racine après import avec Godot 4.8 standard sur profil isolé.

```sh
godot --headless --script tests/balance_checks.gd
godot --fixed-fps 60 --disable-vsync --script tests/balance_visuals.gd -- --test-profile
godot --headless --script tests/behavior_sim.gd -- 10 1 intermediate all summary 8 special modern
```

## Essayer le lot 3a.5a

**F5 → nouvelle aventure → élite** ouvre le butin après la victoire. Choisir ou passer une carte, prendre ou laisser l’artefact puis confirmer. Consulter l’inventaire sur la carte ou en combat. Une aventure créée avant ce lot conserve ses règles jusqu’à sa fin.

Au sommet, choisir un seul des trois dons après la victoire. **Essayer le gain** ouvre un combat libre contre le Guetteur. Une revanche y conserve le gain sans modifier la partie terminée. La Spécialisation est prévue au lot 4.

Pour reproduire les [choix et les reprises](docs/veille/Veille-3a5.md) sans terminer une aventure à la main, les tests suivants emploient des profils isolés. Le dernier parcourt les écrans en fenêtre à trois résolutions.

```sh
godot --headless --script tests/special_reward_checks.gd
godot --headless --script tests/special_reward_stats.gd
godot --script tests/special_reward_visuals.gd -- --test-profile
```

## Essayer le lot 3a.4

Sur `main`, **F5 → Bestiaire → Boss** donne accès aux finales. Essayer l’Abbé sans visage et terminer deux tours pour consulter son registre. Contre la Veuve aux cent cierges, terminer le premier tour pour faire apparaître les trois cibles. À l’entrée, « Passer » ou Échap abrège la présentation.

En **nouvelle aventure**, repérer le portrait, le nom et l’indice du boss dès le sanctuaire. Survoler un lieu pour le lire. **Un clic sur une destination accessible engage le déplacement**. La reprise conserve le boss de la sauvegarde. Voir le [guide des finales](docs/veille/Veille-3a4.md).

## Essayer le lot 3a.3b

Avec F5 sur le profil de test, ouvrir **Bestiaire → Événements**, choisir un adversaire puis **Choisir mon personnage**. En combat, **Effets réduits** désactive les secousses et allège les éclats pour la session. À la fin, le champ de bataille reste derrière le dialogue. Les duels sont indépendants de l’aventure.

Pour les artefacts de rencontre, lancer une aventure v9 ou reprendre une v5 à v8. Avec la graine 2, répondre par trois coups au puits 2a, rejoindre le beffroi 8a et vaincre le Sonneur noyé. L’offre de cartes et l’artefact sont déjà sauvegardés pendant la chute. Consulter le Journal ou survoler l’icône au combat suivant pour relire les effets. [Règles, commandes et contrôles](docs/veille/Veille-3a3b.md).

Le [parcours du Reliquaire](docs/veille/Veille-3a3b.md#vérifier-le-choix-du-mage) permet de tester les deux grandes cartes de Dualité dès la graine 3 et le D20 automatique à la graine 5.

## Essayer les rencontres du lot 3a.3

**F5 → Bestiaire → Événements** donne accès aux trois nouveaux duels sur profil de test. Choisir un adversaire, puis **Voir le geste** pour les animations ou **Choisir mon personnage** pour le combat. Le Sonneur noyé de l’onglet Aventure conserve ses 28 PV pour les essais historiques. Celui d’Événements a 58 PV.

Pour les choix narratifs, commencer une aventure v9 ou reprendre une v5 à v8. Les sauvegardes v1 à v4 continuent sur leur carte initiale. Le [guide de la recette](docs/veille/Veille-3a3.md) donne les graines et les parcours de test.

## Essayer l’interface de combat 3a.2b

**F5 → Bestiaire → Chœur → Matrone des fosses → Choisir mon personnage** mène à un combat de trois adversaires. Choisir un personnage et un artefact, puis entrer en combat. Les essais du bestiaire sont séparés de l’aventure. Pour comparer la densité à cinq adversaires, lancer `godot -- --test-profile --multi --enemies=5` depuis la racine du projet.

- Survoler une carte pour la redresser et l’agrandir à 125 %. Au-delà de dix cartes, déplacer la fenêtre avec la molette ou la barre. Les flèches permettent de poursuivre depuis une carte qui a le focus.
- Glisser vers une cible valide. Le blanc suit le personnage, la cible ou le groupe visé. Le clic droit et Échap annulent la sélection. Un choix obligatoire reste à résoudre.
- Lire les PV dans les jauges et le blocage près du héros. Survoler une intention pour lire son détail. L’énergie, le Deck et la pioche sont à gauche de la main. Défausse et cartes épuisées sont à droite.

La [recette de combat](tests/combat_ui_visuals.gd) demande une fenêtre et les assertions de Godot 4.8. Exécuter `godot --fixed-fps 60 --disable-vsync --script tests/combat_ui_visuals.gd -- --test-profile` après import. Chercher la ligne `OK / Combat 3a.2b · trois résolutions` et vérifier l’absence d’erreurs. Les images sont sous `user://tests/`. [Détail et limites](docs/veille/Veille-3a2b.md).

## Essayer les cartes du Reliquaire

Dans Godot 4.8, attendre la fin de l’import des textures, puis lancer avec F5. Ouvrir **Deck** pour voir les illustrations de départ et sélectionner une carte pour lire son détail. Les coûts et valeurs en combat tiennent compte des effets actifs.

- **Reliquaire, graine 2, Cloche fendue, salle 1c** — comparer les cinq illustrations de classe aux récompenses proposées après la victoire. Les 29 récompenses initiales du Reliquaire partagent un motif de châsse. La légendaire de maîtrise a son propre emblème.
- **Guerrier, graine 84, salle 1c** — examiner les récompenses et choisir la légendaire du milieu. Vérifier son cadre dans le deck.
- **Souvenir noyé** — suivre le [parcours de la stèle](#essayer-le-catalogue-du-reliquaire). La Malédiction porte un dessin provisoire.

Sur une copie neuve, lancer `godot --headless --import` avant les tests. Le [contrôle en fenêtre](tests/folio_visuals.gd) s’exécute avec `godot --fixed-fps 60 --script tests/folio_visuals.gd -- --test-profile`. Voir aussi la [direction artistique](docs/veille/ART_DIRECTION.md#cartes-du-reliquaire).

## Simuler les décisions dans le premier monde

Les trois profils de [3a.1b](docs/veille/Veille-3a1b.md) jouent dans le moteur de l’Abbaye v4. Pour reproduire le témoin v3, ajouter `3` après le mode de sortie. Pour suivre une aventure du Pilleur avec le profil intermédiaire, puis obtenir les neuf groupes par classe et niveau d’expérience, utiliser les commandes suivantes.

~~~sh
godot --headless --script tests/behavior_sim.gd -- 1 64 intermediate rogue trace
godot --headless --script tests/behavior_sim.gd -- 100 1 all all summary
~~~

Pour reproduire le [diagnostic 3a.5b.1](docs/veille/DIAGNOSTIC-3a5b1.md), utiliser la carte v6 avec les arguments `6 legacy` puis `6 special`. Les [commandes complètes](docs/veille/SIMULATION.md#campagnes-appariées-3a5b1) comparent les deux séries en mémoire, sans écrire dans la partie du joueur.

Voir [le protocole et la grille anonyme](docs/veille/SIMULATION.md) et [les résultats](docs/veille/PROGRESS.md). La cible de 40 % concerne les victoires par départ après environ dix parties. Le pilote n’utilise pas ce taux pour décider.

## Essayer l’abbaye

Depuis la racine, avec Godot 4.8 dans le PATH ou en utilisant son chemin complet sous Windows.

~~~powershell
godot -- --test-profile --map --seed=2
~~~

F5 sans arguments utilisateur suffit dans Godot. Pour obtenir de l’XP en ligne de commande, utiliser `--test-profile --map`. Toute graine imposée par `--seed=N`, même `--seed=2`, exclut les nouvelles parties de cette session du gain d’XP. La reprise garde la règle enregistrée au départ. Ouvrir **Statistiques → Graines personnalisées** pour consulter ces essais séparément. Vérifier « ABBAYE » et « PROFIL DE TEST ». Choisir une classe, la Cloche fendue puis « Entrer dans l’abbaye ». Le jeu exporté garde son duel. Pour retrouver le Guetteur dans l’éditeur sur profil isolé, utiliser `--test-profile` seul. Une seule aventure est active dans `user://sandbox/map/`. Reprendre avec le même mode, même si la graine de lancement a changé.

La [distribution v7](docs/veille/EXPLORATION.md#courbe-des-rencontres-3a5b2a) reste en vigueur en v8 et v9. Dès le rang 4, si la composition tirée répète le dernier combat ordinaire, une autre formation de la même catégorie prend sa place. Les sauvegardes v6 gardent leurs rencontres. [Commandes du comparatif](docs/veille/SIMULATION.md#progression-des-rencontres-3a5b2a).

Une nouvelle aventure v9 propose quatre départs et annonce le boss tiré pour le monde dès le sanctuaire. La carte conserve les quinze étapes. Trois des cinq élites apparaissent à des étapes non consécutives. Selon le chemin, une rencontre peut être imposée. Une sauvegarde v3 conserve le Bourreau et le Prieur. Leur sceau indique « Élite » sans dévoiler leur identité. Il n’y a plus de mini-boss. Une sauvegarde v1 ou v2 conserve son tracé, ses anciennes catégories et sa finale. Les icônes révèlent les catégories des quatre prochains déplacements accessibles. Au quatrième, le survol indique uniquement la catégorie. « Vue complète » montre les quinze étapes. « Recentrer sur moi » rouvre la vue rapprochée sur le personnage. Ajouter `--fallback-map` pour tester le rendu de secours. Cliquer sur une destination éclairée pour avancer définitivement. Le journal garde la trace des découvertes du personnage. Après un combat ordinaire, prendre une carte ou passer. En nouvelle aventure, les élites rapportent 20 à 30 PO et proposent séparément une carte et une relique. Après le boss, choisir un don termine cette aventure de test. Une partie éligible verse alors l’XP de classe, sans déblocage narratif. Consulter le Journal sur la carte ou pendant sa main. « Retour aux profils » conserve la partie. Confirmer l’abandon la clôt.

**Parcours court sur une nouvelle partie.** Graine 2, prendre le troisième départ depuis la gauche (1e) pour rencontrer le Croque-mort. Le deuxième départ (1c) garde le Sonneur sans langue. Pour les deux variantes du beffroi, partir à gauche, passer par le puits en 2a et rejoindre 8a. Le choix au puits décide entre le Sonneur noyé et le duo du Sonneur sans langue avec l’Enfant de cire.

[Distribution et compatibilité](docs/veille/EXPLORATION.md) · [Bestiaire et mesures de 3a.2](docs/veille/Veille-3a2.md). Les trois lignes ci-dessous décrivent uniquement les anciennes sauvegardes et les contrôles de référence v1 et v2.

| Graine | Finale historique | Essai |
| --- | --- | --- |
| 2 | Les fidèles | Les trois classes. Prendre le sanctuaire puis le puits. Couper la corde, rester à gauche au rang 3 puis choisir la seconde destination en partant de la gauche au rang 4 pour rejoindre la sacristie à l’étape 5 ou répondre pour affronter le Sonneur noyé au beffroi à l’étape 8. |
| 1 | La dernière procession | Guerrier, corde coupée, sacristie et beffroi. Conserver des PV pour les trois adversaires. |
| 5 | Cortège silencieux | Guerrier, répondre au puits et rejoindre le beffroi. Vérifier le groupe final à deux adversaires. |

[Guide de l’exploration, règles et limites](docs/veille/EXPLORATION.md). Pour rejouer les tests du lot, depuis PowerShell avec Godot console et les assertions actives.

~~~powershell
godot --headless --script tests/choir_checks.gd
godot --headless --script tests/abbey_v4_checks.gd
godot --headless --script tests/abbey_world_checks.gd
godot --headless --script tests/abbey_world_sim.gd -- 100 1
godot --fixed-fps 60 --disable-vsync --script tests/abbey_world_visuals.gd -- --test-profile
godot --fixed-fps 60 --disable-vsync --script tests/abbey_world_visuals.gd -- --test-profile --fallback-map
godot --headless --script tests/map_checks.gd
godot --headless --script tests/route_stats.gd
godot --fixed-fps 60 --script tests/map_visuals.gd -- --test-profile
godot --fixed-fps 60 --script tests/map_visuals.gd -- --test-profile --fallback-map
$idTest = [DateTime]::UtcNow.Ticks
foreach ($phase in 0..5) {
    godot --headless --script tests/map_checks.gd -- "$idTest" "$phase"
}
~~~

Pour la v4, vérifier « OK / Bestiaire 3a.2 » et « OK / Abbaye 3a.2 » pour les 1 000 cartes et les reprises. Le contrôle en fenêtre commun aux v3 et v4 affiche « OK / Abbaye 3a.2 » aux trois résolutions de chaque vue. Le témoin v3 conserve « OK / Abbaye 3a.1 » pour ses 1 000 cartes, ses reprises et les 600 parcours historiques. Pour les parcours historiques, vérifier « OK / Carte et reprise », neuf lignes « OK / Abbaye » et trois lignes « OK / Détour » en fenêtre et six lignes « OK / Processus » pour la reprise après fermeture. Les tests utilisent `user://tests/`.

## Tester les récompenses

Avec F5, commencer une nouvelle aventure sur la graine 2, choisir la Cloche fendue puis la deuxième destination depuis la gauche (1c). Vaincre le Sonneur sans langue. Les primes de Contrat s’ajoutent aux montants de salle ci-dessous.

| Classe | Or de salle | Fragment enregistré | Cartes dans l’ordre |
| --- | ---: | --- | --- |
| Pilleur de tombes | 14 PO | Aucun | Mort ou vif, Coup précis, Feinte |
| Reliquaire | 14 PO | Aucun | Geste vif, Mémoire fragmentée, Aiguilles de verre |
| Guerrier | 14 PO | Aucun | Mise en joue, Sentence, Pommeau |

Ouvrir le deck, fermer avec Échap, revenir aux profils puis reprendre l’aventure. Comparer les trois propositions et la bourse. Cliquer sur une carte pour passer de 10 à 11 exemplaires, ou sur **Passer** pour rester à 10. L’or et le fragment restent acquis. Les fragments ne sont pas utilisables à ce stade. Les trois classes reçoivent maintenant leurs modèles généraux. Les offres sauvegardées avant cette évolution restent identiques. Voir les [règles et mesures](docs/veille/REWARDS.md).

~~~powershell
godot --headless --script tests/check.gd
godot --headless --script tests/reward_stats.gd
godot --headless --script tests/warrior_route.gd
godot --fixed-fps 60 --script tests/general_visuals.gd -- --test-profile
godot --fixed-fps 60 --script tests/reward_visuals.gd -- --test-profile
godot --fixed-fps 60 --script tests/deck_visuals.gd -- --test-profile
godot --fixed-fps 60 --script tests/map_visuals.gd -- --test-profile
~~~

## Essayer le catalogue du Guerrier

Sur la graine 2, choisir le Guerrier et la Cloche fendue. Prendre la deuxième destination initiale (1c), puis toujours la première sortie accessible depuis la gauche et le premier choix des scènes. Prendre **Sentence** en 1c, **Mise en joue** en 2b, **Tenir la porte** en 3a et **Dîme du bourreau** en 4a. Essayer Provocation avant Sentence. Dîme coûte 5 PV réels et frappe tous les ennemis. Vérifier la pile Épuisées. Poursuivre avec Ralliement en 8a et un deuxième exemplaire de Sentence en 11a. Le [parcours automatique historique en v2](tests/warrior_route.gd) termine les 15 étapes avec 43 PV et 120 PO. Les décisions en combat changent le bilan.

Pour changer de graine, terminer ou abandonner l’aventure de test en cours. Exemple pour les ripostes dans PowerShell.

~~~powershell
godot -- --test-profile --map --seed=84
~~~

Cet essai de riposte en graine 84 concerne les reprises v2. La nouvelle carte propose le Croque-mort en 1c et un Chien de fosse en 2b. Sur la carte historique, avec la Cloche fendue, vaincre le Sonneur en 1c puis prendre **La cloche assiégée**. Entrer en 2b, passer le premier tour et jouer la carte au deuxième. Vérifier les 15 points d’armure et le renvoi annoncé de 12. [Autres graines et synergies](docs/veille/GUERRIER.md#essais-du-lot-2c2c).

## Consulter ses cartes

Avec F5 et la graine 2, choisir une classe et la Cloche fendue. Sur la carte, le bouton **Deck · 10** se trouve en bas à droite. Pendant les événements et les récompenses, le chercher en haut à droite. En combat, il se trouve dans la barre des actions. Pioche, Défausse et Épuisées sont aussi des raccourcis directs.

1. Survoler une destination sans cliquer. Ouvrir le deck, chercher un nom ou saisir `#0` pour le premier exemplaire. Filtrer par coût, type ou origine, inverser le tri et cliquer sur une carte pour lire sa fiche. La grille et la fiche défilent séparément.
2. Fermer avec Échap ou **Fermer**. Le personnage doit être au même endroit. Passer par le sanctuaire de gauche puis le puits pour vérifier la consultation en plein événement.
3. En combat, inspecter les six onglets. La pioche est classée par nom à l’ouverture. Vérifier qu’un choix de cible, de défausse ou d’accélération reste disponible après fermeture. Avec le Reliquaire, jouer Explosion arcanique puis consulter Incantations avant la résolution.
4. Ouvrir le deck devant une récompense. Le total augmente uniquement après avoir pris une carte. Passer conserve le total.
5. Pour les Pactes, lancer `godot -- --test-profile --powers` et suivre le scénario de la graine 4 décrit plus bas. Les deux Remparts ont chacun un numéro. Leurs sources apparaissent dans Pactes et leurs cartes dans Épuisées.

La suite principale inclut les [contrôles de consultation](tests/deck_checks.gd). Le parcours en fenêtre affiche « OK / Consultation » aux trois résolutions.

~~~powershell
godot --headless --script tests/check.gd
godot --fixed-fps 60 --script tests/deck_visuals.gd -- --test-profile
godot --fixed-fps 60 --script tests/multi_visuals.gd -- --test-profile
~~~

## Essayer le bestiaire

Depuis le projet ouvert dans Godot 4.8, appuyer sur **F5**, vérifier le bandeau **PROFIL DE TEST** puis choisir **Bestiaire** en bas de l’écran des profils. Une aventure déjà en pause conserve sa sauvegarde. Pour afficher directement le sélecteur depuis la racine du projet, utiliser la commande suivante.

```sh
godot -- --test-profile --bestiary --seed=2
```

L’onglet **Aventure** s’ouvre sur le Guetteur. Il réunit les cinq adversaires déjà rencontrés sur la carte. **Cycles** regroupe les huit autres modèles et la meute. **Chœur** donne accès aux six nouveaux adversaires ordinaires et aux trois nouvelles élites. Pour vérifier les transformations, essayer le Saint décapité ou les Jumeaux du dernier office. **Événements** donne accès aux trois duels facultatifs. **Boss** ouvre les deux nouveaux duels et un raccourci vers le Grand Sonneur.

1. Sélectionner un adversaire à gauche. Cliquer plusieurs fois sur **Voir le geste** pour faire défiler ses mouvements, y compris les transformations. Puis cliquer sur **Choisir mon personnage**. Sélectionner la classe et l’objet, puis **Entrer en combat**. Chaque groupe conserve sa sauvegarde dans `user://sandbox/bestiary/`.
2. Pour une première vérification rapide, essayer le Prieur. Terminer un tour avec au moins 1 énergie lui coûte 6 PV, même sous armure. Contre le Bourreau, retirer 20 PV pendant son Exécution la transforme en tour perdu.
3. Contre le Grand Sonneur, jouer des cartes et observer l’augmentation du prochain glas. Passer sans en jouer dissipe les charges. À 95 PV ou moins, observer la transformation et le second cycle.
4. **Retour aux profils** permet de reprendre ce duel ou de revenir au **Bestiaire** pour en essayer un autre. Dans le sélecteur, **Retour à l’aventure** restaure le profil de la carte. Les vingt-huit duels utilisent les decks de départ. Leurs sauvegardes restent séparées de la carte, même lorsqu’un adversaire se rencontre aussi en aventure.

Pour examiner les mains sans lancer de combat, sélectionner **Sonneur sans langue** puis **Voir le geste** deux fois pour le lever et le glas. Essayer ensuite le **Porte-cercueil** jusqu’à sa libération et le **Grand Sonneur** dans **Cycles**. La commande `godot --fixed-fps 60 --script tests/bestiary_motion.gd -- --test-profile` produit aussi les gros plans gauche et droite dans le dossier de test annoncé par Godot.

Pour contrôler le passage des cinq parchemins derrière le Dévoreur de noms, lancer `godot --fixed-fps 60 --disable-vsync --script tests/devourer_visuals.gd -- --test-profile`. Le test ouvre une fenêtre aux trois résolutions et enregistre les captures dans le dossier isolé annoncé par Godot. Le résultat attendu est `OK / Dévoreur · deux plans de dessin, cinq parchemins, 144 poses`.

[Modèles et règles](docs/veille/BESTIAIRE.md) · [Tests des cycles](tests/bestiary_checks.gd) · [Contrôle des fiches](tests/bestiary_visuals.gd) · [Planches des animations](tests/bestiary_motion.gd) · [Sauvegardes](tests/bestiary_save_checks.gd) · [Simulation séparée](tests/bestiary_sim.gd)

## Essayer les rencontres

Avec Godot 4.8 depuis la racine, utiliser un profil de test. Le mode `--multi` conserve ses combats. Chaque identifiant ci-dessous possède son dossier `user://sandbox/encounters/<id>/`. Pour reprendre, relancer avec la même rencontre et choisir « Reprendre le duel ».

~~~sh
godot -- --test-profile --encounters
godot -- --test-profile --encounters --encounter=dernier_office
godot -- --test-profile --encounters --encounter=le_fardeau
godot -- --test-profile --encounters --encounter=le_fardeau --known
godot -- --test-profile --encounters --encounter=les_fideles
godot -- --test-profile --encounters --encounter=cortege_silencieux
~~~

Sans identifiant, la rencontre est `derniere_procession`. Ces essais choisissent directement la composition. Le [filtre de progression](docs/veille/COMBAT.md#rencontres--2b8) est testé séparément. Le Sonneur sans langue, la Sœur des cendres et le Porte-cercueil ont leurs propres animations. Le Sonneur noyé apparaît dans sa rencontre de quête. Pour vérifier le raccord des quatre acteurs, lancer `godot --headless --script tests/art_enemies/integration.gd`. Les noms et couleurs au-dessus de leurs têtes identifient les rôles. Survoler les panneaux pour lire les détails.

- **Le dernier office** · Guerrier, graine 5, Cloche fendue. Passer six tours. Le Sonneur gagne 5 armure, frappe à 12, se repose et recommence.
- **Le fardeau** · Guerrier humain, graine 2, Cloche fendue. Jouer exactement trois Coups d’épée. À 24 PV, « ??? » remplace Marche funèbre. Fermer et reprendre avec `--known` pour simuler la connaissance d’Enfin libre. Terminer le tour. Le porteur passe en phase II sans toucher au joueur. Vérifier Rage 2 et Acharnement à 3 × 4. Fermer et reprendre encore. Sans défense, passer donne une perte de 12 PV.
- **La dernière procession** · Cloche fendue. Au premier tour, lire Armure +5, Faiblesse 1 et Attaque 6. Viser le troisième ennemi avec Projectile arcanique (Reliquaire 4), Mort ou vif (Pilleur 9) ou Coup d’épée (Guerrier 5). Tester au clic puis par glissement après une revanche.

~~~sh
godot --headless --script tests/encounter_checks.gd
godot --fixed-fps 60 --script tests/encounter_visuals.gd -- --test-profile
~~~

La suite `tests/check.gd` inclut « OK / Rencontres, 1 000 graines ». Le parcours en fenêtre enregistre quatre captures par résolution dans le dossier `user://tests/` affiché. Pour contrôler deux interruptions réelles, exécuter dans PowerShell avec une clé neuve.

~~~powershell
$idTest = [DateTime]::UtcNow.Ticks
foreach ($phase in "--before", "--after", "--resume") {
    godot --fixed-fps 60 --script tests/encounter_visuals.gd -- --test-profile "--restart-id=$idTest" $phase
}
~~~

## Essayer les combats multiples

Le lancement avec `--test-profile` seul conserve le duel du Guetteur. Pour les groupes, lancer depuis la racine avec les arguments utilisateur après le séparateur `--`.

```sh
godot -- --test-profile --multi
godot -- --test-profile --multi --enemies=5
```

Dans Godot, ces mêmes arguments peuvent être renseignés dans les paramètres d’exécution du projet. Vérifier la mention « GROUPE » et « PROFIL DE TEST ». Chaque taille de 1 à 5 utilise son propre dossier `user://sandbox/multi_N/`. Sans `--test-profile`, le scénario est inactif. Relancer avec la même taille pour reprendre.

| Taille | Adversaires de gauche à droite |
|---|---|
| 1 | Guetteur historique dans le mode groupe |
| 2 | Affaibli, Guetteur |
| 3 par défaut | Affaibli (18 PV, attaque 4), Guetteur (38 PV, cycle 6/10/4), Auxiliaire (15 PV, attaque 3) |
| 4 | Marqueur, Guetteur, Sentinelle, Auxiliaire |
| 5 | Affaibli, Marqueur, Guetteur, Sentinelle, Affaibli |

Les silhouettes partagent le dessin du Guetteur. Le numéro au-dessus de chaque acteur identifie sa place. Survoler le panneau pour lire l’effet et, pour une attaque, la perte prévue après les protections déjà sollicitées par les acteurs précédents.

- Cliquer sur une carte puis sur sa cible ou maintenir le bouton gauche et glisser vers elle. La pointe et le cadre changent au survol d’une cible valide. Un clic suffit s’il ne reste qu’une cible.
- Cliquer sur une carte personnelle ou la déposer sur le héros. Concentration conserve son choix d’incantation ou de défausse.
- Annuler la visée par Échap, clic droit, sortie de la fenêtre ou dépôt dans le vide. Un choix de remplacement de sort déjà engagé reste obligatoire.
- Terminer le tour laisse agir les ennemis de gauche à droite. Les commandes reviennent après la transition. Une fermeture conserve les actions déjà résolues.

### Parcours à cinq adversaires avec la Cloche fendue

1. **Pilleur gobelin, graine 9.** Jouer Feinte. Viser le cinquième avec Mort ou vif et annuler. Le bonus et les trois énergies restent disponibles. Confirmer le geste. Le cinquième passe à 10 PV avec Contrat 2 tours, le premier garde 18 PV. Terminer le tour sans autre carte. Le Marqueur applique Vulnérabilité au joueur. L’attaque du Guetteur passe de 6 à 9. La perte du tour est de 19 PV. La Sentinelle gagne 5 armure puis annonce trois coups de 4.
2. **Reliquaire nain, graine 4.** Cibler le Marqueur n°2 avec Explosion arcanique, Parole interdite puis Projectile arcanique. Sa disparition ramène l’attaque prévue du Guetteur à 6. Terminer le tour et fermer au choix de remplacement. Reprendre, choisir le Guetteur n°3. Il reste à 22 PV et la main est renouvelée sans second paiement.
3. **Reliquaire humain, graine 16.** Vérifier les huit cartes et la lisibilité des cinq intentions. Pour le Guerrier, essayer la graine 5 à trois adversaires et viser le Guetteur central avec Coup d’épée.

### Tests du lot 2b.7

```sh
godot --headless --script tests/check.gd
godot --fixed-fps 60 --script tests/multi_visuals.gd -- --test-profile
```

Vérifier « OK / Groupes 1–5 » et une ligne « OK / Groupe » par taille de fenêtre. Les captures sont enregistrées sous `user://tests/`. Pour interrompre après deux acteurs et comparer la reprise à une partie continue, utiliser deux processus avec une même clé neuve.

```powershell
$idTest = [DateTime]::UtcNow.Ticks
godot --fixed-fps 60 --script tests/multi_visuals.gd -- --test-profile "--restart-id=$idTest" --pause-multi
godot --fixed-fps 60 --script tests/multi_visuals.gd -- --test-profile "--restart-id=$idTest" --resume-multi
```

Les attaques de zone et aléatoires, les invocations et les arrivées en cours de phase sont des cas de tests métier. Les decks jouables restent inchangés. Voir [COMBAT.md](docs/veille/COMBAT.md) et [le cahier du lot](docs/veille/Veille-2b7.md).

## Décor et personnages du duel

À la première ouverture, laisser Godot terminer l’import des textures et de la police. En ligne de commande sur une copie neuve, exécuter `godot --headless --import` avant les tests.

La [vue du groupe](src/group_view.gd) étend [le dessin animé du relais](veille_visuals/battle_view.gd) à l’échelle logique 1280 × 720. [DuelStage](src/duel_stage.gd) affiche la race et le blocage enregistrés, puis les résultats calculés par le moteur. Les coups critiques portent un nombre doré plus grand et un point d’exclamation. Les dégâts flottants indiquent les PV réellement perdus. Une reprise ne rejoue aucun impact. Les clics rapides interrompent les animations sans attendre leur fin.

Avec la Cloche fendue, comparer les graines 2 (Humain), 1 (Elfe), 6 (Nain), 7 (Orc) et 4 (Gobelin). À la graine 6, jouer deux Gardes et terminer le tour. Le Nain reste en garde avec 4 de blocage. Dans le scénario des pouvoirs, vérifier aussi la garde obtenue par les Remparts et le Prédateur. Dans celui des statuts, une élimination par le poison au début du tour du Guetteur annule son attaque.

## Races et caractéristiques

Chaque classe reçoit indépendamment une race parmi Humain, Elfe, Nain, Orc et Gobelin. Plusieurs corps peuvent partager la même race. Survoler son nom affiche une courte description. Les cinq autres races du [catalogue](data/races.json) sont verrouillées. Chaque peuple initial fournit une carte partagée entre les classes. Survoler la ligne « Coup d’épée » à la sélection pour consulter le deck du Guerrier.

Avant les modificateurs raciaux, le total varie de 57 à 63 et chaque caractéristique reste à deux points au plus de sa base. L’écran affiche les valeurs finales et indique les bonus et malus entre parenthèses, déjà inclus. La caractéristique principale de la classe reste en doré même si une autre la dépasse. Les PV avant artefact valent 30 + 2 × Vitalité finale. L’aperçu de Coup précis vaut 2 + plancher(0,30 × Dextérité finale) avant critique.

Le [tirage des races](src/races.gd) utilise un générateur distinct. Les identifiants de type `race.vampire` dans `profile.unlocks` étendent les choix disponibles. Seuls les tests ajoutent un tel identifiant. Une race verrouillée ajoutée en test reste consultable sans passif.

## Passifs de combinaison

Chacun des quinze couples initiaux a un passif fixe. Son nom, son effet et sa disponibilité figurent sur la sélection, le récapitulatif et dans l’historique des nouvelles incarnations. « Prévu » indique la mécanique attendue. Quatorze passifs sont actifs. Seul Négociateur du Pilleur humain attend le marchand. Combat déloyal du Gobelin exige une cible avec un statut négatif, notamment après Provocation ou dès le coup de Poussière aux yeux.

Le [catalogue](data/passives.json) associe un identifiant `classe.race` à un effet, à ses valeurs et à un texte paramétré. [Passives](src/passives.gd) vérifie les références et les couples. [CombatEffects](src/combat_effects.gd) ajuste les aperçus, enregistre les cartes réellement jouées et applique les transitions de tour. Garde et Provocation interrompent une série d’attaques.

## Essayer les récompenses du Pilleur

Dans Godot 4.8, lancer **F5** depuis la racine du projet. Vérifier « PROFIL DE TEST ». Le départ reste identique. Les nouvelles cartes arrivent en récompense de combat. S’il y a déjà une aventure en pause, la reprendre pour préserver sa progression.

1. Graine 2, choisir le Pilleur, la Cloche fendue puis l’abbaye. Entrer en 1c, deuxième destination depuis la gauche. Après la victoire, vérifier les trois propositions. À gauche, **Mise à prix** coûte 0 énergie et pose Contrat pour deux tours. Au centre, **Intérêts composés** coûte 2 énergies, mémorise 5 % de l’or à l’activation et verse cette somme à la victoire. À droite, **Pied-de-biche** coûte 2 énergies, détruit 5 armure et inflige 10 + FOR dégâts.
2. Sur une nouvelle aventure, essayer aussi la graine 1 avec `godot -- --test-profile --map --seed=1`. Même trajet. À gauche, **Derniers préparatifs** coûte 1 énergie et donne 4 armure et une pioche par cadavre choisi, de 1 à 3. Au combat suivant, **Fouiller** crée un cadavre pour 1 énergie si la réserve est vide, une fois par tour. Annuler un choix ne consomme rien.
3. Graine 4, même trajet. À gauche, **Le dé du destin** coûte 2 énergies et permet de choisir entre deux jets pour chaque D20 de combat. Le choix engagé survit au retour aux profils. Il faut aussi une carte qui lance un D20 pour observer cet effet.

**Contrôles du 22 décembre.** Après une copie, la carte qui l’a créée doit être épuisée et la cible doit rester en main. Jouer la copie l’épuise à son tour. Une mise de 15 PO complétée en PV donne toujours 12 armure si le joueur survit, sans restitution d’or. Le [scénario de la graine 19](docs/veille/PILLEUR.md#observations-du-lot-2c2e) décrit la boucle de la première version.

[Catalogue et règles](docs/veille/PILLEUR.md#récompenses-générales) · [Résultats et limites](docs/veille/PROGRESS.md). Les scénarios ci-dessous utilisent des profils isolés. Les essais en fenêtre associent des mains préparées et des offres issues de vraies victoires.

~~~sh
godot --headless --script tests/rogue_route.gd
godot --headless --script tests/rogue_stats.gd
godot --headless --script tests/reward_stats.gd
godot --fixed-fps 60 --script tests/rogue_general_visuals.gd -- --test-profile
godot --fixed-fps 60 --script tests/folio_visuals.gd -- --test-profile
~~~

## Essayer le Pilleur de tombes

Depuis la racine, lancer `godot -- --test-profile`. Vérifier la mention « PROFIL DE TEST ». Utiliser « Nouvelle graine » avec les cinq peuples initiaux, choisir le Pilleur puis la **Cloche fendue**. Les scénarios de statuts, pouvoirs et modificateurs restent réservés au Guerrier. Le Déterreur porte une pelle sur l’épaule, une dague et une cape vert mousse. La graine 8 permet de vérifier le profil de l’Elfe.

| Graine | Peuple | Parcours vérifié |
|---|---|---|
| 3 | Nain | Feinte puis trois Coups précis. Le Guetteur garde 17 PV. Au tour 2, Mort ou vif puis deux Coups précis donnent la victoire et 15 PO. |
| 8 | Elfe | Coup précis et Trait de lune affichent 37 % de critique. Mort ou vif n’en propose aucun. |
| 9 | Gobelin | Départ à 40 PO. Feinte porte Mort ou vif à 8 et Coup précis à 9 ou 18 (55 %). Jouer Mort ou vif, fermer, relancer avec le même argument puis reprendre. Le Guetteur a 30 PV et Contrat 2 tours. Deux Coups précis le laissent à 18 PV. Passer puis jouer deux Coups précis pour gagner à 50 PO. Rejouer redonne 40 PO et le bilan initial reste à 50 PO. |
| 10 | Orc | Coup précis affiche 5 ou 12 dégâts à 27 %. Le multiplicateur critique vaut 2,5. |
| 15 | Humain | Négociateur indique « Prévu · Marchand ». Jouer Mort ou vif puis passer deux fois. Le Contrat disparaît sans paiement. |
| 19 | Humain | Feinte, Mort ou vif, deux Coups précis. Au tour 2, renouveler Mort ou vif puis jouer les deux Coups précis. Une seule prime de 10 PO. |

Les règles et les limites sont décrites dans [PILLEUR.md](docs/veille/PILLEUR.md). La prime est suivie par incarnation. Elle ne devient pas une monnaie du profil.

```sh
godot --headless --script tests/check.gd
godot --headless --script tests/test_rogue_actor.gd
godot --fixed-fps 60 --script tests/rogue_visuals.gd -- --test-profile
```

Pour vérifier la reprise entre deux processus sous PowerShell, utiliser une clé de test neuve et identique pour les deux lancements.

```powershell
$idTest = [DateTime]::UtcNow.Ticks
godot --fixed-fps 60 --script tests/rogue_visuals.gd -- --test-profile "--restart-id=$idTest" --pause-rogue
godot --fixed-fps 60 --script tests/rogue_visuals.gd -- --test-profile "--restart-id=$idTest" --resume-rogue
```

Les captures et profils de ces scripts restent dans le dossier `user://tests/` annoncé par Godot. Vérifier « OK / Pilleur, 300 départs », une ligne de rendu par taille puis « OK / Relance Godot ».

## Essayer le catalogue du Reliquaire

Dans une nouvelle aventure de test, utiliser F5 ou `godot -- --test-profile --map --seed=2`. Choisir le Reliquaire et la Cloche fendue.

1. Prendre la destination **1c** et vaincre le Sonneur. Choisir **Mémoire fragmentée**. Dans un combat ultérieur, vérifier qu’elle reste injouable avec une défausse vide. Dès qu’une carte est défaussée, ouvrir le choix, annuler puis recommencer. Après confirmation, l’exemplaire récupéré est gratuit et s’épuise s’il est joué ce tour.
2. Dans une autre aventure de même graine, suivre la branche **1a à 9a**. Au puits, choisir « Écouter puis repartir ». À l’étape 9, la stèle « Le nom effacé » propose trois choix. Le troisième choix annonce +30 PO et **Souvenir noyé**. Après reprise, comparer le deck et l’or. À la première pioche de la Malédiction, vérifier le malus de 2 INT puis dépenser 1 énergie pour le retirer jusqu’au prochain combat.
3. Pour vérifier Dualité, la reprise d’un choix et la stèle en fenêtre, lancer le premier script ci-dessous. Le second mesure la distribution sur 100 000 graines par monde.

~~~powershell
godot --fixed-fps 60 --script tests/mage_general_visuals.gd -- --test-profile
godot --headless --script tests/reward_stats.gd
~~~

Pour essayer les trois raretés dans la même aventure, choisir la graine **1**, la Cloche fendue, **1c**, puis **2b** et la branche **3a à 15a**. À chaque scène, prendre le premier choix. Les six offres permettent de recruter dans l’ordre Ordre du silence, Encre vive, Cathédrale de chair, Mémoire fragmentée, Voix du roi mort et Connaissance interdite. Les PV restants dépendent des décisions de combat.

Voir les [règles du Reliquaire](docs/veille/MAGE.md#contrôles-du-catalogue) et les [contrôles des anciennes offres](tests/mage_reward_checks.gd).

## Essayer le Reliquaire

Lancer `godot -- --test-profile`, choisir le Reliquaire et la **Cloche fendue**. Utiliser « Nouvelle graine » pour atteindre la graine souhaitée avec les cinq peuples initiaux. Les scénarios spéciaux du Guerrier ne sont pas nécessaires.

- **4 · Nain** — Jouer Explosion arcanique, Parole interdite puis Projectile arcanique. Parole ajoute 3 de blocage. Terminer le tour. L’Explosion se résout avant la pioche, le Guetteur conserve 7 PV. Achever le duel et rejouer avec la même graine.
- **19 · Gobelin** — Parole coûte 0 ce tour. Lancer Explosion puis Concentration. Fermer et relancer avec le même argument, reprendre et sélectionner Explosion n°7. Le Guetteur passe de 38 à 22 PV immédiatement. Parole n’accorde plus de blocage.
- **16 · Humain** — Sur les huit cartes initiales, jouer Concentration sans incantation. Après la pioche, cliquer sur la carte à défausser, y compris la dernière piochée. La reprise pendant le choix ne fait pas repiocher.
- **10 · Nain** — Serment de pierre donne 15 de blocage, dont 4 de Gravure runique.
- **15 · Orc** — Comparer Explosion accélérée avec et sans Barrière préalable. Le bonus de 2 dépend du blocage à l’impact.
- **9 · Elfe** — Essayer Explosion puis Concentration. Maîtrise arcanique est active mais le deck elfe ne contient aucune carte à 2 énergies. Les tests isolés vérifient sa réduction.

Les trois emplacements indiquent les exemplaires, délais, cibles et prévisions actuelles. Le [deck de départ](docs/veille/MAGE.md) contient une seule Explosion. Le test en fenêtre ajoute deux copies dans un duel isolé pour contrôler les trois choix.

```sh
godot --headless --script tests/check.gd
godot --headless --script tests/test_mage.gd
godot --fixed-fps 60 --script tests/mage_visuals.gd -- --test-profile
```

Vérifier « OK / Reliquaire, 100 départs » puis « OK Reliquaire C2 » et une ligne « OK / Reliquaire » par résolution. Les captures sont dans le dossier indiqué par le script.

## Jouer le duel du Guerrier

Le Guetteur a 38 PV et attaque en boucle pour 6, 10 puis 4 dégâts. « Perte » indique les PV que le guerrier perdrait en terminant le tour maintenant. Cliquer sur une carte la joue et la défausse.

| Carte | Exemplaires | Énergie | Effet |
| --- | ---: | ---: | --- |
| Coup d’épée | 4 | 1 | 3 + 40 % de la Force en dégâts |
| Garde | 3 | 1 | 3 + 30 % de la Vitalité en armure |
| Frappe lourde | 1 | 2 | 6 + 70 % de la Force en dégâts |
| Provocation | 1 | 1 | Faiblesse pendant 1 tour, puis 20 % du Charisme en armure |
| [Carte du peuple](docs/veille/Veille-2b4.md) | 1 | 1 ou 2 | Selon le peuple, voir les essais ci-dessous |

Les valeurs de base sont arrondies vers le bas. Un duel déjà enregistré garde ses exemplaires et sa révision, y compris en revanche. Si tu retrouves Heurt du bouclier et Contre, termine ce duel ou démarre un profil de test séparé pour essayer le nouveau départ.

« Terminer le tour » défausse le reste de la main, puis le blocage absorbe l’attaque avant les PV. À zéro PV, le duel s’arrête immédiatement. Sinon, le Guerrier repart avec 3 énergies et 5 cartes de base. Le blocage restant expire sauf conservation par Forteresse vivante. La Cloche fendue donne une sixième carte au premier tour seulement. Si la pioche ne suffit pas, la défausse est mélangée pour compléter la main.

## Profil, reprise et historique

Le bouton **Statistiques** ouvre le bilan permanent et la liste des incarnations, de la plus récente à la plus ancienne. Consulter un profil, tirer une graine ou choisir un artefact ne crée aucune incarnation. **Entrer en combat** en crée une, même si une partie précédente utilisait la même graine.

- Chaque action valide du duel normal enregistre la main, les piles, le tour, les PV, le blocage, l’énergie et l’état du générateur de combat. Fermer le jeu ou revenir aux profils suspend le duel. **Reprendre le duel** restaure cette position. Une seule incarnation normale peut être active à la fois.
- **Abandonner** demande confirmation. **Rejouer · même graine** lance une revanche de test sans écriture, même après une mort. Si le duel normal était en cours, il reste en pause à sa dernière position.
- Les dégâts et le plus gros coup mesurent les PV effectivement retirés, sans excédent au-delà de zéro. Le blocage compte les dégâts absorbés. Le bilan inclut la partie en cours. Battre le Guetteur ajoute un duel gagné et une élimination. Les victoires complètes sont réservées à la fin de la traversée.
- La cinquième mort définitive inscrit `events.gravedigger = "pending"` dans le profil. Aucun dialogue ni souvenir ne se déclenche dans ce lot.

### Fichiers de sauvegarde

Dans Godot, ouvrir le dossier des données utilisateur du projet. Sous Windows, le chemin par défaut est `%APPDATA%\Godot\app_userdata\Veille`. Le fichier `user://profile.json` réunit trois sections distinctes, `profile`, `history` et `active`. Les identifiants d’incarnation sont séquentiels et uniques dans le profil. Les graines et états aléatoires sont conservés en texte pour préserver les entiers 64 bits.

Chaque écriture passe par un fichier temporaire dans le même dossier, vidé sur disque, relu puis renommé. La copie `profile.json.bak` est ensuite actualisée de la même façon. Au chargement, la somme de contrôle et la cohérence des données sont vérifiées. En cas de corruption, le jeu essaie la copie de secours puis le temporaire. Si aucun fichier ne convient, le jeu préserve les fichiers et signale le problème. Une version inconnue bloque l’écriture. La v1 est le premier format. La v2 conserve le deck actif, sa révision et ses exemplaires. Une migration vérifie les données et archive le fichier v1 dans `profile.json.v1` avant réécriture. Une référence inconnue bloque l’écriture. Conserver les fichiers et restaurer les données de la révision requise.

Les incarnations conservent deux champs facultatifs introduits en v1, `race_id` et `generated_stats`. Le champ `stats` contient les valeurs finales. À la reprise, la différence entre les deux ensembles restitue les modificateurs d’origine. Les anciennes incarnations affichent « Race inconnue » et conservent exactement leurs valeurs sauvegardées.

Le lot 2a.4 ajoute `passive_id` à l’incarnation pour les couples définis et `passive_state` à leur combat actif. La réduction consommée et la série d’attaques sont restaurées. La main et le blocage contiennent déjà les gains du début de tour. Une ancienne incarnation sans identifiant reste sans passif, même si sa race est connue. Les revanches de test réinitialisent les effets du duel sans toucher à la position normale.

## Essayer les caractéristiques dynamiques

Depuis la racine du projet dans PowerShell avec Godot 4.8 installé dans Téléchargements, lancer cette commande.

~~~powershell
& "$HOME\Downloads\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64.exe" -- --test-profile --modifiers
~~~

Avec Godot dans le PATH, utiliser `godot -- --test-profile --modifiers`. Vérifier « MODIFICATEURS » et « PROFIL DE TEST ». Les fichiers de cet essai sont dans `user://sandbox/modifiers/`. Le scénario exige le profil de test.

Choisir **graine 5, Guerrier gobelin, Cloche fendue**. Le scénario ajoute 2 en Chance pour cette incarnation aux 10 points du profil. Survoler les six valeurs en haut pour lire les sources, leurs durées et les numéros d’exemplaire. CHC signifie Chance et CHA Charisme. Les boutons d’essai à droite d’Épuisées ne dépensent pas d’énergie. Chaque action acceptée en partie normale de ce scénario est sauvegardée. Une revanche reste en mémoire uniquement.

1. **Critique** — Jouer une Faveur du destin. Sur Trait de lune, la probabilité passe de 34 à 48 %. Revenir aux profils, reprendre et jouer la seconde pour atteindre 62 %. Coup d’épée reste sans critique.
2. **Vol et restitution** — Cliquer sur « Vol FOR ». Le Guetteur passe de 5 à 9 dégâts et Coup d’épée de 9 à 7. Échanger FOR et INT, puis quitter et reprendre. Les valeurs sont 5 et 11. « Restituer » annule les effets du Guetteur et rétablit son attaque à 5.
3. **Vitalité** — À pleine vie, essayer « Vol VIT » puis « Restituer » avant de jouer Cœur de pierre. Les PV passent de 58/58 à 52/52 puis 52/58. Jouer Cœur de pierre pour obtenir 6 PV temporaires. « Sacrifice » retire 3 vrais PV. Passer le tour laisse 49/58 et 1 PV temporaire. Un sacrifice peut tuer.
4. **Progression** — Jouer Élan croissant au deuxième tour. La Force augmente de 1 immédiatement puis à chaque nouveau tour. Le cumul disparaît à la revanche.
5. **Durées** — En revanche, tester « +5 FOR » puis « −4 FOR ». Le premier bonus attend une carte utilisant la Force, le second expire au prochain tour. Une carte refusée ne consomme rien.

Essayer séparément le vol de Vitalité et les bonus temporaires de Vitalité. Leur interaction reste à décider. [Règles et limites](docs/veille/MODIFIERS.md).

## Essayer les critiques, l’Épuisement et les Pactes

Lancer `godot -- --test-profile --powers` depuis la racine. Ce scénario utilise `user://sandbox/powers/` et son propre deck de douze exemplaires. Vérifier les mentions « POUVOIRS » et « PROFIL DE TEST ». F5 utilise le deck normal.

À la graine 4, choisir le Guerrier gobelin et la Cloche fendue. Jouer Brèche pour passer de 8 et 16 dégâts à 16 et 33 sur Frappe précise. Garder la Frappe en main, jouer les deux Remparts, le Prédateur et Dernier effort. Ouvrir « Épuisées » pour retrouver quatre exemplaires. Au tour suivant, jouer un Vétéran puis Exécution parfaite. Vérifier le second Vétéran bloqué, le critique à 24 et l’armure à 10. Voir [POWERS.md](docs/veille/POWERS.md) pour les règles et la reprise.

Le contrôle « OK / critiques déterministes, épuisement, pactes et reprise » complète les suites historiques. Le script de rendu contrôle aussi la main, Brèche, les Pactes et le critique aux trois résolutions.

## Essayer les quatre statuts

Depuis la racine, utiliser `godot -- --test-profile --statuses`. Les mentions « STATUTS » et « PROFIL DE TEST » doivent apparaître. Ce scénario possède son propre dossier `user://sandbox/statuses/`. F5 utilise le deck normal.

À la graine 4 proposée, choisir Guerrier gobelin et Cloche fendue. Jouer Intimidation, Brèche puis Posture défensive. Les Lames toxiques annoncent 12 dégâts et le Guetteur 3. Jouer les deux Lames puis terminer le tour. Le Guetteur conserve 5 PV et 5 charges de poison. Passer le tour suivant donne la victoire avant sa riposte. Voir [STATUSES.md](docs/veille/STATUSES.md) pour les durées, la reprise et les autres essais.

## Essais manuels

Pour tester sans modifier le profil habituel, lancer depuis la racine `godot -- --test-profile`. Vérifier la mention « PROFIL DE TEST ». Ce profil séparé persiste dans `user://sandbox/`. Les tests automatisés emploient leurs propres dossiers sous `user://tests/`. Le lancement sans fenêtre de la scène seule reste en mémoire.

À la graine 1 avec les cinq races initiales, vérifier le Pilleur gobelin (total 62, 48 PV), le Reliquaire nain (61, 50 PV) et le Guerrier elfe (62, 58 PV). Le Pilleur affiche 16 en Dextérité et 6 dégâts. À la graine 2, le Pilleur et le Reliquaire sont tous deux elfes. Le Pilleur affiche 13 en Dextérité et 5 dégâts. Relancer le projet pour revenir à la graine 1.

### Vérifier les passifs

Avec les cinq races initiales, choisir le Guerrier puis la Cloche fendue. Terminer ou abandonner le duel normal avant de changer d’incarnation. Les graines ci-dessous donnent les cartes nécessaires dès le premier tour.

| Graine | Passif | Vérification |
| --- | --- | --- |
| 1 · Elfe | Discipline martiale | Jouer Garde et terminer le tour. Les 6 dégâts sont absorbés et la nouvelle main contient 6 cartes. Sans Garde, elle en contient 5. |
| 3 · Orc | Soif de bataille | Fureur ancestrale annonce 13 dégâts sans armure et 9 après Garde. En revanche, jouer Coup d’épée sans se protéger donne 15 sur Fureur. |
| 5 · Gobelin | Combat déloyal | Poussière aux yeux inflige 7 dégâts et réduit l’intention de 6 à 4. Ajouter Provocation ne double pas le bonus. |
| 6 · Nain | Forteresse vivante | Jouer deux Gardes et terminer le tour. Le nouveau tour commence avec 4 points de blocage. |
| 10 · Elfe | Discipline martiale | Trait de lune inflige 6 dégâts sans critique. Il reste cinq cartes en main. |
| 11 · Nain | Forteresse vivante | Serment de pierre donne 12 de blocage et Résistance. Le Guetteur annonce 4 dégâts. |
| 16 · Humain | Vétéran | Instinct de survie ajoute 5 de blocage et pioche une carte. Le premier Coup d’épée reste gratuit. |
| 90 · Elfe | Discipline martiale | Jouer Trait de lune en premier. Le critique à 12 apparaît en doré et la pioche ramène la main à six cartes. |

### Vérifier le duel et la reprise

1. **Victoire** — À la graine 1 avec la Cloche fendue, jouer trois Coups d’épée puis terminer le tour. Continuer avec les attaques disponibles jusqu’à la victoire. Le Guetteur ne riposte pas au coup fatal.
2. **Revanche** — Cliquer sur « Rejouer · même graine ». Comparer l’ordre des six cartes, les PV initiaux, le blocage nul, les 3 énergies et l’attaque prévue de 6. Refaire les mêmes actions doit reproduire les mêmes mains.
3. **Défaite** — Rejouer et terminer tous les tours sans jouer de carte. À 0 PV, vérifier que la fin de tour n’est plus proposée. Tester à nouveau la revanche, puis « Retour aux profils » : la graine reste inchangée.
4. **Lisibilité** — Vérifier le survol et le clic sur les six cartes, les jauges, les aperçus et le motif « Énergie insuffisante ».
5. **Sauvegarde** — À la graine 5 avec la Cloche, jouer Poussière aux yeux puis fermer le jeu. Relancer avec le même profil et reprendre. Vérifier les 31 PV adverses, la Faiblesse, les deux énergies et la main de cinq cartes.
6. **Historique** — Une revanche perdue ne change pas le bilan permanent. Revenir aux profils et entrer à nouveau en combat pour enregistrer une vraie défaite. Dans une autre incarnation, annuler puis confirmer un abandon. Vérifier les deux issues distinctes après redémarrage.

## Vérifier

Depuis la racine avec Godot dans le PATH, ou en remplaçant godot par le chemin de son exécutable console.

~~~sh
godot --headless --quit
godot --headless --script tests/check.gd
~~~

Utiliser l’exécutable standard avec assertions actives. Vérifier l’absence d’erreur Godot et la ligne « OK / 1 000 graines, 9 combinaisons, duel, victoire, défaite et revanche ». Les tests couvrent le sélecteur, les boutons du duel, la conservation des dix exemplaires, les actions refusées, la pioche bonus, le remélange, les calculs et les deux issues avec redémarrage.

Vérifier également « OK / profil isolé, redémarrage, reprise, secours, seuil et revanches ». La suite lance un second processus du même Godot pour relire une partie isolée.

Le marqueur « OK / 10 races, 15 couples, 3 000 profils de base inchangés et reprise » couvre le catalogue, les modificateurs, la sélection et la reprise avec une race débloquée artificiellement. Les essais antérieurs aux peuples conservent leurs profils sans race. Les duels de référence du lot 2a.4 conservent leurs peuples et passifs.

Vérifier « OK / 15 passifs, 14 effets actifs, reprise et anciens duels ». Pour régénérer les captures en fenêtre, exécuter `godot --script tests/render_passives.gd`. Le script affiche le dossier de test utilisé et les graines de référence.

Le marqueur « OK / 6 statuts » couvre le [scénario de test](tests/fixtures/status_scenario.json), les phases, l’armure, les morts, l’ordre des opérations et la reprise sans double déclenchement. Le script de rendu contrôle également les deux porteurs et les valeurs après une reprise.

Les deux contrôles du [moteur de cartes](docs/veille/CARD_ENGINE.md) commencent par « OK / 1 000 duels » et « OK / catalogue ». La suite lit les références du lot 2a.4 sans les régénérer. Elle compare les actions, les aperçus et les piles, contrôle les effets successifs et migre trois profils v1 isolés.

Dans le contrôle automatisé du duel historique en révision 1, à la graine 7 avec la Cloche, jouer Garde avant toute attaque. Les deux Contres passent de 6 à 13 dégâts. Fermer puis reprendre sur le même profil de test et vérifier les 7 de blocage et les 2 énergies. Le contrôle en fenêtre inclut cet aperçu après Garde.

Vérifier « OK / caractéristiques, six Pactes, durées, vols, échange, PV temporaires et reprise ». Le parcours visuel ajoute le marqueur « modificateurs, vol, restitution, échange, Pactes et réserve » aux trois résolutions.

Le marqueur « OK / 100 départs Guerrier » couvre le lot 2b.4. Le test en fenêtre exerce les cinq cartes de peuple et les deux issues du jet de Trait de lune.

### Contrôles du décor et des acteurs

~~~sh
godot --headless --fixed-fps 60 --script tests/duel_visuals.gd
godot --fixed-fps 60 --script tests/duel_visuals.gd -- --test-profile
~~~

Le [parcours visuel](tests/duel_visuals.gd) utilise des profils privés dans `user://tests/`. Le second lancement produit des captures dans le dossier annoncé par Godot. Il contrôle les clics et les survols, les états de combat et la disposition des contrôles à 1280 × 720, 1600 × 900 et 1920 × 1080. Vérifier « OK / décor, cinq races, profil historique, interruption et revanche » et l’absence d’erreurs.

Le [préréglage Windows](export_presets.cfg) inclut les JSON lus directement, dont `veille_visuals/poses.json`, et la [licence OFL de Lora](veille_visuals/OFL.txt). Vérification du contenu avec `godot --headless --export-pack "Windows Desktop" .godot/visual-export.zip`. L’atlas des cartes du relais reste inutilisé et exclu du paquet.

## État actuel

Le [générateur](src/departure.gd) utilise des caractéristiques nommées et des tirages bornés. Les [règles du duel](src/combat.gd) utilisent un générateur aléatoire dédié et le même calcul pour l’aperçu et la résolution. Le [catalogue](data/cards/prototype_v2.json) définit les modèles et le [deck](data/decks/prototype_v2.json) définit leur ordre initial. Chaque exemplaire garde son identifiant en changeant de pile. Le [guide technique](docs/veille/CARD_ENGINE.md) décrit l’ajout de cartes en JSON et le versionnement. Le Fil d’argent conserve son bonus de dialogue, sans effet dans ce combat.

Le mode duel se termine après le Guetteur. Dans [l’abbaye](docs/veille/EXPLORATION.md), l’aventure de test dure 15 étapes. Les primes de Contrat sont distinctes des [récompenses ordinaires](docs/veille/REWARDS.md). Le Guerrier dispose de 24 modèles généraux, le Reliquaire de 29 et le Pilleur de 37. Les pouvoirs de fragments et les déblocages narratifs restent à développer. L’équilibrage et la présentation restent à évaluer. Voir la [feuille de route active](docs/veille/ROADMAP.md) et le [suivi des lots](docs/veille/PROGRESS.md).
