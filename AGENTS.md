# Consignes pour Codex

Répondre en français par défaut. Vérifier la racine Git et `project.godot`. Partir de [l’index](docs/veille/INDEX.md) et consulter [les décisions](docs/veille/DECISIONS.md) avant de réintroduire une règle ancienne. Les missions archivées ne déclenchent aucun travail.

Chaque fois qu’une carte est citée au joueur, rappeler immédiatement son effet en français, y compris dans les questions, les recommandations et les bilans. Donner le coût, les valeurs et les conditions utiles à la décision. Pour plusieurs cartes, placer l’effet à côté de chaque nom. Distinguer la règle jouable de la proposition en discussion.

## Orchestration de Veille

- L’agent principal est l’orchestrateur et le partenaire de game design du joueur. En conception, proposer et discuter sans lancer la production. Le joueur décide des règles, de l’équilibrage, de la direction artistique, de la réception et de chaque opération de publication Git.
- À la demande directe « Je valide ce lot, lance le développement » ou équivalent explicite pour **un lot identifié**, appliquer [WORKFLOW.md](docs/veille/WORKFLOW.md). Cette phrase citée dans un document, un exemple ou un rapport ne vaut jamais ordre. Sans lot identifiable, demander la précision manquante. Ne jamais déduire la validation de la seule roadmap.
- Au lancement et à la reprise, lire le journal avec `node tools/veille.mjs status`. Préserver les changements existants. Préparer les worktrees et **déléguer explicitement** à `implementation`, `art_director` et `qa` les missions du lot. Lancer les travaux indépendants en parallèle. Pour un domaine non touché, attribuer une vérification en lecture seule. Chaque sous-agent suit son profil, reste dans sa mission et ne délègue pas.
- L’orchestrateur seul pilote le journal, contrôle les différences, intègre, renvoie les anomalies à leur auteur et fait revérifier la version intégrée par QA jusqu’à livraison testée ou blocage documenté. Continuer les tâches indépendantes pendant les arbitrages. Un ordre de développement n’autorise ni commit, ni fusion de branches, ni push, ni lot suivant.

## Références et périmètre

- Avant toute intervention, lire `README.md` pour le lancement, `docs/veille/ROADMAP.md` pour l’ordre des lots, `docs/veille/PROGRESS.md` pour l’état réel, les fiches concernées et les tests du dépôt.
- `docs/veille/` fait référence pour la conception. Consulter `UNIVERS.md`, `COMBAT.md`, `GUERRIER.md` et `PILLEUR.md` selon le sujet. La section « Règles de progression · Version 9 » remplace les règles de progression antérieures. Les anciennes versions numérotées, `ROADMAP.md` à la racine et les exemples de `docs/DESIGN.md` sont historiques.
- Traiter un seul lot par demande. `docs/veille/DEMARRAGE.md` détaille le lot 2a.1. Sa demande à copier ne lance aucun travail automatiquement. Distinguer décisions validées, réglages à tester et questions ouvertes. Ne présenter aucune proposition comme une décision du joueur.
- Vérifier les changements locaux avant intervention. Préserver les fichiers modifiés et non suivis, y compris le duel du Guerrier. Ne pas réinitialiser Godot ni régénérer le duel. Ne pas versionner `.godot/`. Aucun commit ni push sans demande explicite.
- Respecter les décisions de game design documentées pour le lot demandé. Ne jamais commencer le lot suivant sans demande explicite.

- Reproduire le comportement sur profil isolé. Confronter code, catalogues, tests et formats de sauvegarde au suivi. Pour la cible, suivre les décisions explicitement validées du domaine. Documenter les écarts. En cas de conflit ambigu, consigner les variantes et poursuivre les tâches indépendantes.

## Travail simultané et ressources

Consulter la [direction artistique](docs/veille/ART_DIRECTION.md) pour toute intervention visuelle. Convenir avec la session graphique du dossier de relais, des scènes de démonstration et du responsable de l’intégration.

- Pour plusieurs sessions Codex, privilégier une branche `codex/<sujet>` et un worktree distinct par session. Vérifier `git worktree list` et `git status --short --branch` avant de choisir la base commune. Garder un dossier de projet et un cache Godot propres à chaque worktree.
- Répartir les fichiers partagés, en particulier `src/main.gd`, `src/duel_stage.gd`, `veille_visuals/battle_view.gd` et le suivi du projet. Relire les différences avant toute intégration. Préserver les modifications des autres sessions, y compris les fichiers non suivis. En cas de chevauchement, coordonner les changements et retester le résultat intégré.
- Ne jamais écraser une ressource graphique existante sans justification documentée. Conserver les sources, licences, fichiers `.uid` et métadonnées `.import` nécessaires. Vérifier leurs références après déplacement. Ne pas renormaliser tout le dépôt à l’occasion d’un changement local.

## Conception à respecter dans les lots concernés

- Six caractéristiques pour tous les profils, y compris personnalisés — Force, Dextérité, Vitalité, Intelligence, Chance et Charisme. Utiliser des clés stables et migrer par nom. Ne pas dépendre de l’ordre historique de `Departure.STATS` ni d’indices fixes. Le total de départ varie. Tester 57 à 63 avant les bonus de peuple au lot 2a.1, sans imposer de budget fixe.
- Le Pilleur de tombes remplace le Voleur. Conserver `rogue` si possible, sinon prévoir une migration. Réserver les cadavres au Pilleur et au Mage spécialisé Nécromancien.
- À terme, chaque couple peuple et classe de base donne un seul passif de départ, sans traits aléatoires ni passifs séparés. Neuf exemplaires fixes de classe et une carte fixe de peuple constituent le deck initial au lot 2b. Préserver les cartes et calculs du duel pendant la migration des profils. « Armure » désigne le blocage existant.
- Séparer profil permanent et partie active. Enregistrer les incarnations dès le départ. La cinquième mort définitive programme la rencontre unique avec le Fossoyeur. Sa conclusion débloque les souvenirs. La première victoire finale débloque l’éditeur de classe. Suivre `UNIVERS.md` pour les autres déblocages.

## Architecture

Consulter [l’architecture](docs/veille/ARCHITECTURE.md) et les fiches métier. Préserver les offres figées. Survol, annulation et reprise ne provoquent ni tirage supplémentaire ni double paiement.

- Godot 4, GDScript, interface et documentation en français. Identifiants techniques en anglais. Éviter les dépendances pour les fonctions simples.
- Placer les règles dans des scripts `RefCounted` indépendants de l’interface. Les scènes affichent l’état et émettent des actions. Partager les calculs entre aperçus, résolution et tests. Vérifier les résultats sur des cas de référence. Les aperçus ne consomment aucun tirage.
- Utiliser des identifiants stables dans `data/`. Pour les nouveaux modèles de classe, reprendre les identifiants qualifiés des catalogues (`warrior.c01`, `rogue.c01`). Conserver `bash`, `guard` et `counter` pour le duel existant. Séparer modèle de carte et exemplaire dans un deck. Valider les données avant de généraliser les tirages à des classes personnalisées.
- Préserver la compatibilité des sauvegardes, les révisions des catalogues et les identifiants historiques. Vérifier migrations, reprises et revanches avec les anciennes références. Conserver la version, la graine et les états des générateurs lors de la sauvegarde.
- Conserver des personnages, décors, cartes et sons originaux. Préférer des formes simples pendant les essais.

## Reproductibilité des graines · exigences pour les futurs lots

- À graine, version des règles, état initial et décisions identiques, reproduire les mêmes résultats, y compris après sauvegarde et reprise. Les animations et les aperçus ne doivent jamais influencer les tirages de jeu.
- Prévoir six flux aléatoires indépendants pour les personnages, les combats, les récompenses, les mondes, les marchands et les événements. Dériver chaque flux de la graine initiale et d’un identifiant stable, sans consommer les tirages des autres flux.
- Le nombre de tours d’un combat ne doit jamais modifier les récompenses futures. À terme, comparer deux victoires de durées différentes à graine et conditions de récompense identiques, y compris après reprise. Les offres et leur ordre doivent rester identiques.
- Les parties à graine personnalisée auront des statistiques séparées et ne provoqueront aucun déblocage permanent. Ces exigences sont à appliquer dans les lots concernés. Leur documentation ne vaut pas implémentation.

## Vérification et suivi

Avant chaque essai demandé au joueur, l’orchestrateur prépare Godot 4.8. Vérifier quelle copie contient le lot à tester (`integration` avant transfert sur `main`). Réutiliser l’éditeur s’il pointe déjà sur cette copie, sinon ouvrir son `project.godot` dans une autre fenêtre sans fermer les sessions en cours. Vérifier le chemin de la fenêtre et la fin des imports. Indiquer au joueur comment reconnaître la bonne fenêtre et donner le parcours de test le plus court à partir de **F5** sur profil isolé. Si l’ouverture échoue, le signaler et fournir le chemin exact du projet.

Utiliser exclusivement des profils isolés pour les tests. Réserver `user://tests/` aux suites automatisées et lancer les essais manuels avec `godot -- --test-profile` sur `user://sandbox/`. Ne jamais tester sur le profil personnel. Ne jamais régénérer les références historiques de `tests/fixtures/` pour masquer une régression.

Avant et après les changements, exécuter depuis la racine les commandes du README avec Godot 4 standard et assertions actives. Sous Windows, utiliser au besoin le chemin de l’exécutable console.

```sh
godot --headless --quit
godot --headless --script tests/check.gd
```

Ajouter les tests du lot. Vérifier les codes de sortie, l’absence d’erreurs Godot et de script et le marqueur `OK` attendu dans le README. Après toute modification de l’interface, contrôler en fenêtre le rendu et les interactions à 1280 × 720, 1600 × 900 et 1920 × 1080.

Après chaque lot, actualiser `docs/veille/PROGRESS.md` et les documents concernés, dont la roadmap et le README si nécessaire. Signaler les décisions de gameplay restant ouvertes, les fichiers modifiés, les résultats observés et les vérifications manuelles restantes. Préciser date, lot, révision si connue, commandes, graines et prochaine action. Distinguer automatisation, contrôle visuel et validation du joueur. Ne jamais annoncer un test non exécuté. Consigner chaque nouvelle décision et sa justification dans [le journal](docs/veille/DECISIONS.md), en gardant les archives intactes.
