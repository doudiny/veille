# Consignes pour Codex

Lire README.md, ROADMAP.md et docs/DESIGN.md avant d’intervenir. Respecter le lot demandé. Le premier ticket détaillé se trouve dans ROADMAP.md. Les pistes de contenu restent modifiables. Ne présenter aucune proposition comme une décision du joueur.

- Godot 4, GDScript, interface et documentation en français. Identifiants techniques en anglais. Éviter les dépendances pour les fonctions simples.
- Placer les règles dans des scripts RefCounted indépendants de l’interface. Les scènes affichent l’état et émettent des actions. Partager les calculs entre les aperçus et les effets résolus.
- Utiliser des identifiants stables dans data/. Séparer modèle de carte et exemplaire dans un deck. Préserver les cinq attributs et l’ordre défini par Departure.STATS. Valider les données avant de généraliser les tirages à des classes personnalisées.
- Utiliser une graine reproductible et des générateurs distincts pour combat, carte du monde, récompenses et événements. Les animations ne doivent jamais modifier les résultats. À la sauvegarde, conserver la version, la graine et les états des générateurs.
- Séparer profil permanent et partie active. Limiter la logique de déblocage à la victoire finale tant que la règle proposée reste en vigueur.
- Conserver des personnages, décors, cartes et sons originaux. Préférer des formes simples pendant les essais.
- Ajouter les tests du lot et exécuter les commandes du README. Contrôler les erreurs Godot et le marqueur OK. Actualiser l’état du projet et préciser ce qui reste à tester manuellement. Ne pas versionner .godot/.
