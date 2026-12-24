# Veille · Architecture et contrôles

### Mon incarnation · 3a.8b.1

[La commande de consultation](../../src/incarnation_access.gd) suit la durée de vie de sa page. Elle vérifie qu’une aventure est active et qu’aucune résolution n’est en cours. Elle suspend les commandes de la scène et garde le focus. [La vue](../../src/incarnation_view.gd) reçoit un [instantané de lecture](../../src/incarnation_sheet.gd) à chaque ouverture. Les navigateurs du deck et de l’inventaire se referment sur la même fiche.

Utiliser le combat de l’aventure uniquement pendant le mode combat. À la récompense, lire l’état d’exploration, y compris après reprise et avant toute confirmation. La fiche ne reconstruit aucune offre. Aucun champ supplémentaire à enregistrer. Voir les [tests de consultation](../../tests/incarnation_checks.gd) et [parcours en fenêtre](../../tests/incarnation_visuals.gd).

### Arènes · 3a.8a

[CombatArena](../../src/combat_arena.gd) prend la salle et le groupe rencontré, sans dépendre des survivants. Les finales et les rencontres événementielles priment sur la zone. Les autres combats suivent le rang, y compris les élites. Dans le bestiaire sans salle, le groupe indique son lieu d’origine. Un duel sans lieu conserve le quai.

[Main](../../src/main.gd) utilise la visite de la salle pour retrouver le groupe jusque dans le dialogue de récompense, qui peut revenir sans combat chargé. Pour les duels, la formation fournit l’identité du groupe. Aucune de ces informations visuelles n’est ajoutée au profil.

[GroupView](../../src/group_view.gd) conserve ses zones de ciblage et ses ombres. [ArenaView](../../veille_visuals/arenas/arena_view.gd) cadre chaque arrière-plan par rapport aux dalles. Le temps local et la position de la souris n’agissent que sur l’affichage. Le réglage de réduction des effets fixe ces deux entrées. Si une illustration manque, la scène historique reste utilisable.

Dans la chapelle, `GroupView.placement` réserve quatre colonnes dès l’entrée. Les acteurs, les ombres, la [visée](../../src/targeting.gd), les [intentions](../../src/intent_view.gd) et les [impacts](../../src/impact_bridge.gd) suivent ce même placement. Les numéros et l’ordre des actions dépendent toujours de `unit.slot`. Les places libres ne créent aucune unité dans la sauvegarde.

### Chemins · 3a.7b

[Abbey.generate](../../src/abbey.gd) construit la carte v8 pour obtenir les lieux, leurs identifiants et leur contenu. Pour une nouvelle partie v9, [AbbeyPaths](../../src/abbey_paths.gd) recalcule uniquement les listes de sorties. Sa graine locale `routes_v9` est indépendante des tirages de contenu. Les sept colonnes et les positions de la projection sont conservées. [AbbeyRoutes](../../src/abbey_routes.gd) autorise les croisements pour la v9. Un croisement est dépourvu d’identité de salle et de cible.

La version de l’aventure appartient au monde et à l’historique. Le format du profil, le catalogue de rencontres et la version de combat restent indépendants. Les [essais de reprise](../../tests/path_replays.gd) vérifient les cartes antérieures et le refus d’un changement de tracé à la lecture.

### Carte verticale · 3a.7a

[AbbeyProjection](../../src/abbey_projection.gd) filtre les lieux, libellés et indices avant affichage. Le quatrième déplacement donne la catégorie seule. Le boss est public. Un secret non découvert ne produit ni nœud, ni arête, ni entrée de légende. La portée de quatre est propre à la projection. La génération de l’abbaye et les tirages restent inchangés.

[RouteCamera](../../src/route_camera.gd) calcule les positions et les butées. [RouteChart](../../src/route_chart.gd) partage le cadrage, les cibles et la navigation entre les deux rendus. [RoutePanel](../../src/route_panel.gd) garde les commandes fixes. Un déplacement supérieur à 8 pixels logiques annule le candidat au voyage jusqu’au prochain appui. Au relâchement sur le même lieu, [AbbeyView](../../src/abbey_view.gd) revérifie la sortie et le mode de jeu. Le clavier utilise le même signal de demande de trajet.

La mémoire de vue dans [Main](../../src/main.gd) conserve la légende, le zoom et le défilement pendant la consultation du Journal. L’étape détermine le recadrage. Une reprise reconstruit la vue sur le personnage. Aucun de ces réglages ne fait partie de la sauvegarde.

### Jets de combat · 3a.6c

Le [journal de présentation des dés](../../src/dice_log.gd) appartient au combat. Il reçoit le jet simple juste avant la dépense du Pilleur ou à la résolution effective du sort sur cible valide. Pour une paire, `Combat.pending_dice()` relit les faces engagées et le calcul des deux options. Le choix reste identifié par son indice. L’effet annoncé est la valeur prévue par le plan de carte, avant absorption par l’armure et autres réactions.

La [présentation](../../src/dice_overlay.gd) lit une copie des jets depuis le dernier numéro affiché. La rotation n’avance aucun générateur. Le journal est borné et absent des sauvegardes. Une restauration le vide et présente uniquement la paire encore en attente en pose fixe. En cas de victoire, le combat est enregistré avant la présentation. Le dernier résultat déclenche l’impact avant la chute et le bilan.

Les [duels D20](../../src/dice_trial.gd) utilisent le mode d’essai en mémoire du jeu sur profil isolé. Le deck et la revanche emploient les cinq exemplaires de l’essai. L’aventure en pause conserve son propre deck.

### Incantations et cartes · 3a.6b

Le [combat](../../src/combat.gd) et les [incantations](../../src/incantations.gd) alimentent un [journal borné](../../src/card_motion_log.gd) hors sauvegarde. Les événements indiquent la source, la destination et l’exemplaire. Les deux lecteurs avancent indépendamment. La restauration vide les événements et une reconstruction ne les rejoue pas. Les [trajets](../../src/card_transitions.gd) ordonnent les mouvements d’un même exemplaire, notamment quand une fin de tour entraîne un mélange puis une nouvelle pioche. Pour chaque arrivée, le bouton reste invisible jusqu’au retrait de la copie animée. Un survol passif ne termine jamais le trajet.

[Le contrôleur de combat](../../src/casting_display.gd) prépare les lignes à partir de `spell_preview`. La [visée](../../src/targeting.gd) et `play` interrogent `needs_spell_target`. Les cercles et les trajets utilisent l’identifiant de l’exemplaire, indépendamment de sa position dans la file. Le badge lit le délai `remaining` transmis par la vue. Deux exemplaires au même délai restent deux cibles distinctes. Le clic reprend le choix du moteur. Un dépôt valide engage les deux étapes à la suite. Le survol utilise les identifiants de cible du combat et n’appelle jamais sa résolution. La présélection locale du socle ne déplace aucun exemplaire. Le bouton de confirmation appelle `choose_card` avec l’identifiant vérifié. Une reprise reconstruit le choix du moteur avec un socle vide.

### Artefacts et historique · 3a.6a

[Le sanctuaire](../../src/artifact_rules.gd) dispose d’un tirage local déterministe par version, graine et classe. Les niveaux figés déterminent les communs éligibles. [Le départ](../../src/departure.gd) vérifie que le choix appartient à l’offre et [l’aventure](../../src/journey.gd) conserve ses trois identifiants dans `artifact_offers`. La révision `artifact_version = 1` associe la même liste ordonnée `relics` au départ et aux acquisitions ultérieures. Conserver `artifact_id` comme origine et les identifiants techniques des catalogues. Les anciennes parties sans cette révision gardent leur vivier et leur objet de départ à part.

À la reprise, relire la collection dans l’ordre du chemin pour contrôler chaque offre et chaque jet de dialogue. Reconstruire les bonus depuis les possessions sans rejouer le soin. Le champ facultatif `entry_heals` du combat mémorise uniquement les soins réellement reçus à l’ouverture. Il distingue l’usage du Pain et du Calice d’une simple possession et n’applique jamais de soin. Les signaux de [combat](../../src/combat_relics.gd) sont éphémères et vidés à la restauration. [La présentation](../../src/artifact_display.gd) lit les compteurs, traite les signaux après résolution et maintient l’écran d’origine pendant le trajet après écriture du profil. La carte n’instancie aucune barre.

### Déblocages au départ · 3a.5c.2

[ClassUnlocks](../../src/class_unlocks.gd) partage les seuils avec [ClassProgression](../../src/class_progression.gd). `Journey.start` copie dans `content` la version des accès, la classe et les deux niveaux utiles au tirage. Le niveau du Guerrier ouvre les deux artefacts universels. La sauvegarde conserve cet état dans la traversée et l’historique. Le lecteur le compare au cumul des clôtures **antérieures** pour éviter qu’un gain de fin de partie modifie la partie d’origine.

`apply_to` dérive une liste générale par aventure sans modifier les dictionnaires partagés. Les tirages des salles et les créations du Reliquaire utilisent cette liste. Le modèle de maîtrise n’entre dans les cartes résolubles qu’au niveau 10. Les [artefacts](../../src/relic_catalog.gd) ont un index commun pour la consultation et une liste filtrée par rareté pour le tirage. La lecture des offres valide les références sans refaire les jets.

Les anciennes traversées sans `content` conservent leurs catalogues entiers d’origine. Lors de la clôture d’une ancienne traversée déjà éligible à l’XP, `unlock_version` permet de présenter les nouveaux gains. Les reçus clos avant le lot restent inchangés. Voir la [fiche de compatibilité](Veille-3a5c2.md).

### Expérience du profil · 3a.5c.1

[ClassProgression](../../src/class_progression.gd) expose les seuils, les accès, le calcul du gain et la vérification du cumul à partir des clôtures enregistrées. [Departure](../../src/departure.gd) conserve la génération historique des duels. Pour l’abbaye de test, `generate_progression` remplit les trois places avec les classes accessibles et attribue les peuples sans remise. Le [sélecteur](../../src/profile_selector.gd) sépare chaque essai du profil habituel.

[Journey](../../src/journey.gd) fige `progression` et `custom_seed` au départ. Une ancienne aventure en cours garde son offre et se termine sans gain rétroactif. [Chronicle](../../src/chronicle.gd) attribue les gains à la clôture et enregistre ensemble le résultat, le bilan `experience` et les cumuls `class_xp`. Le [lecteur v2](../../src/profile_store.gd) contrôle les bilans, les rangs et les cumuls. Un ancien profil ayant commencé au moins une incarnation garde l’accès aux trois classes. Le profil reçoit les nouvelles clés au prochain départ.

[ProgressionView](../../src/progression_view.gd) lit les gains enregistrés. Le bouton de relecture et les animations ne déclenchent ni tirage ni versement. Le rang maximal masque la jauge. Le mode effets réduits présente directement le résultat.

### Récompenses spéciales · 3a.5a

Le démarrage d’une nouvelle aventure de test active `special` dans le parcours et l’historique. Les nouvelles cartes sont en v9 avec le catalogue 7 et les règles de combat v8. La distribution des salles reste identique à la v7. Une reprise v7 conserve le catalogue 6. Les combats v8 portent `encounter_version` dans la formation pour retrouver le même réglage après sauvegarde ou revanche. Les combats historiques conservent leur représentation. Une reprise v6 conserve le catalogue 5. Les parcours dépourvus de ce champ gardent leurs distributions et leur fin de partie. [Journey](../../src/journey.gd) conserve l’offre dans la visite, valide les actions et enregistre un seul choix définitif. Les sélections avant confirmation restent locales à l’écran. [SpecialRewards](../../src/special_rewards.gd) sépare les tirages par lieu, emplacement et usage, sans état de combat partagé.

[CombatRelics](../../src/combat_relics.gd) sépare prévision et consommation. La reprise vérifie les cibles déjà touchées, les usages uniques et le nombre de cartes jouées pour le Missel. Le Trésor dépend de l’or courant. [Les tests de reprise](../../tests/special_reward_checks.gd) couvrent aussi l’historique de fin de partie et l’essai sans progression.

[Index](INDEX.md) · [Moteur de cartes](CARD_ENGINE.md) · [Commandes](../../README.md) · [Rapports historiques](archives/rapport-2b1.md)

Les scripts sans chemin se trouvent dans `src/`. La version de référence est Godot 4.8, avec scripts GDScript et catalogues JSON.

## Finales et trajet · 3a.4

La [distribution v7](EXPLORATION.md#courbe-des-rencontres-3a5b2a) modifie uniquement les combats ordinaires non réservés à partir du rang 4. `Encounters.choose_progression` utilise le flux local de la salle et conserve les poids relatifs. La salle enregistre `base` et `alternate`. `Journey._encounter_on_path` lit la dernière rencontre ordinaire réellement jouée avant cette salle, en ignorant élites et rencontres événementielles. Un doublon sélectionne la variante. La validation de la sauvegarde recalcule le graphe puis contrôle chaque visite avec la même règle. Aucun tirage d’interface ni nouvel état de profil.

`abbey.gd` sépare la v6 du catalogue de monde 5 et de la [ressource du bestiaire](../../data/bestiary_v4.json). Le tirage local du boss initialise le sommet et le modèle de carte. L’affichage lit cette identité sans tirage. [La vue de carte](../../src/abbey_view.gd) distingue la consultation de l’activation. Le trajet repasse par les sorties autorisées et `Journey.travel`. L’introduction est un état d’affichage à l’entrée, indépendant du combat déjà sauvegardé.

[FinaleAI](../../src/finale_ai.gd) traite les invocations et les contrôles d’état. [BossRegister](../../src/boss_register.gd) déplace les identifiants d’exemplaire entre les piles et le registre. Les données de reprise comprennent les compteurs d’effacement, les choix en cours et la phase ennemie par acteur. Les aperçus restent hors des flux du jeu. Voir les [scénarios de recette](Veille-3a4.md).

## Où chercher

| Besoin | Points d’entrée à contrôler |
|---|---|
| Démarrage et modes d’essai | `project.godot`, `src/main.gd`, `src/departure.gd`, README et paramètres utilisateur |
| Personnages | `data/races.json`, `data/passives.json`, catalogues locaux de classes et cartes |
| Combat et effets | `src/combat.gd`, `card_resolver.gd`, `combat_effects.gd`, `statuses.gd`, `incantations.gd`, `data/statuses.json` |
| Rencontres | `data/enemies.json` et `data/bestiary_v1.json` pour les modèles. `data/encounters.json` pour les groupes historiques, `data/abbey_encounters.json` pour la carte v3. Résoudre les identifiants via `Encounters.group()` |
| Monde | `abbey.gd` pour le contenu, `abbey_routes.gd` pour les itinéraires, `journey.gd` pour la progression |
| [Simulation de comportement](SIMULATION.md) | `behavior_pilot.gd` est réservé aux tests. Seuls les scripts de simulation le chargent. Le jeu reste indépendant des profils de décision et des mesures de victoire. En [3a.5b.1](DIAGNOSTIC-3a5b1.md), seul le harnais instancie `behavior_artifacts.gd`. L’observateur facultatif suit les gains à leur résolution, hors état sauvegardé et hors flux aléatoires. |
| Visibilité | `abbey_projection.gd` filtre les données avant `abbey_view.gd`. `route_map.gd` assure le rendu de secours. |
| Profil | `profile_store.gd` pour les versions et la reprise, `chronicle.gd` pour l’historique |
| Dessin | `veille_visuals/` et scènes de présentation. Voir le [contrat graphique](ART_DIRECTION.md). |

## Identité et sauvegarde

- Un modèle possède une clé qualifiée par classe. Chaque copie possède son identifiant d’instance, ses propres modifications et sa pile. Une orientation de conception ou un titre traduit ne sert jamais de clé. Les repères C01–L04 doivent être rapprochés du catalogue avant attribution.
- Un ennemi conserve son identité même si son emplacement change. Remplir une place libérée ne transfère ni Contrat ni cible verrouillée au nouvel occupant. Séparer fiche, apparition, état et composition.
- Distinguer version du fichier de sauvegarde, révision des modèles, version du graphe et versions des tirages. La v2 des sauvegardes de 2b.1, la révision 2 des cartes et la carte V2 ont des responsabilités différentes. Au lot 2c.2c, `profile_store.gd` écrit la version 2. Les départs Guerrier, Reliquaire et Pilleur utilisent les révisions 2, 3 et 4. Les catalogues généraux complètent chaque révision sans changer les identifiants du départ. La version du tirage distingue les nouvelles offres du Reliquaire et du Pilleur des anciens reçus provisoires. Voir [Récompenses](REWARDS.md). La carte V2 et les reçus v2 évoluent indépendamment. Garder les anciennes aventures sur leur graphe, les anciennes offres sur leurs conditions et les revanches sur leurs modèles.
- Pour le Pilleur, [le calcul des coûts](../../src/rogue_plan.gd) alimente l’aperçu et l’action. [L’état du combat](../../src/rogue_state.gd) conserve les choix en attente, les ressources, les exemplaires temporaires et les tirages. [Les tests de reprise](../../tests/rogue_save_checks.gd) couvrent la persistance des choix. Les décisions du joueur passent par [les actions](../../src/rogue_actions.gd), sans dépendre de l’affichage.
- Conserver ensemble les coûts, résultats et indicateurs de paiement. Restaurer une décision en attente à son point exact, y compris après fermeture. Vérifier les états intermédiaires et les doubles clics.

## Une transition de tour reproductible

1. Défausser la main et figer l’ordre des ennemis de gauche à droite. Une invocation apparue pendant cette phase attend la suivante.
2. Résoudre statuts et action de chaque acteur vivant. Un décès par Poison annule son action. Sauvegarder le curseur après chaque acteur. Arrêter dès la fin effective du combat.
3. Faire expirer les Contrats arrivés à terme, traiter la transition du joueur et renouveler l’énergie avec les crédits différés.
4. Résoudre les incantations avant de piocher. Restaurer la file, la sélection de remplacement et la pioche restante en cas d’interruption.
5. Présenter les résultats déjà calculés. Pour les prévisions, simuler sur une copie. Si une première action applique Vulnérabilité, l’attaque suivante à 6 affiche 9. Retirer l’auteur avant son action ramène l’annonce à 6.

## Hasard et offres

Isoler pioche, critiques, décisions de chaque apparition, génération du monde et récompenses. Un aperçu ou une action refusée ne consomme rien. Les critiques certains et impossibles ne tirent pas de dé. Conserver le prochain résultat à la reprise.

Depuis la correction 2c.2c, distinguer deux usages de l’identité. L’incarnation et la salle identifient un versement unique. La graine commune, les versions, le monde, le lieu stable et la fonction du tirage déterminent l’aléatoire partagé. Séparer l’or, le fragment et chacun des trois emplacements. Rejouer le [cas du Sonneur](REWARDS.md) avec les [tests de récompenses](../../tests/reward_checks.gd) avant toute modification de ces clés. Comparer à trajet et artefact identiques, en séparant solde initial, primes, gain de salle et provenance du fragment.

## Recette à adapter au dépôt

| Périmètre | Contrôle |
|---|---|
| Historique | Retrouver les suites des 1 000 duels, 30 traces et 3 000 profils. Comparer aux références du lot concerné. |
| Combat | Vérifier les modes historiques `--statuses`, `--powers`, `--multi`, `--encounters` avec `--test-profile` après lecture des options disponibles. |
| Carte | Le rapport bis cite `godot --headless --script tests/route_stats.gd`. Confirmer l’isolation du script. Comparer V1/V2, graphe sans impasse, secrets et reprise. |
| Récompenses | Tester Passer, prise, double clic, fermeture avant et après paiement, offre ancienne, trois modèles distincts, objet déjà possédé et cas de substitution. |
| Guerrier | Vérifier les 24 cartes, cinq passifs, sauvegarde entre acteurs et un parcours complet de 15 étapes. Voir la [matrice chiffrée](Veille-2c2c.md). |
| Affichage | Contrôler 1280 × 720, 1600 × 900 et 1920 × 1080, avec secours graphique, focus clavier, textes longs et changement de vue. |

À la fin, vérifier `git diff --check`, examiner les fichiers suivis et non suivis, puis consigner ce qui a réellement été exécuté. Les chiffres historiques servent à retrouver les tests. Ils ne certifient pas la version ouverte.
