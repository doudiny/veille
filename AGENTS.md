# Consignes pour Codex

## Références et périmètre

- Avant toute intervention, lire `README.md` pour le lancement, `docs/veille/ROADMAP.md` pour l’ordre des lots, `docs/veille/PROGRESS.md` pour l’état réel, les fiches concernées et les tests du dépôt.
- `docs/veille/` fait référence pour la conception. Consulter `UNIVERS.md`, `COMBAT.md`, `GUERRIER.md` et `PILLEUR.md` selon le sujet. La section « Règles de progression · Version 9 » remplace les règles de progression antérieures. Les anciennes versions numérotées, `ROADMAP.md` à la racine et les exemples de `docs/DESIGN.md` sont historiques.
- Traiter un seul lot par demande. `docs/veille/DEMARRAGE.md` détaille le lot 2a.1. Sa demande à copier ne lance aucun travail automatiquement. Distinguer décisions validées, réglages à tester et questions ouvertes. Ne présenter aucune proposition comme une décision du joueur.
- Vérifier les changements locaux avant intervention. Préserver les fichiers modifiés et non suivis, y compris le duel du Guerrier. Ne pas réinitialiser Godot ni régénérer le duel. Ne pas versionner `.godot/`. Aucun commit ni push sans demande explicite.

## Conception à respecter dans les lots concernés

- Six caractéristiques pour tous les profils, y compris personnalisés — Force, Dextérité, Vitalité, Intelligence, Chance et Charisme. Utiliser des clés stables et migrer par nom. Ne pas dépendre de l’ordre historique de `Departure.STATS` ni d’indices fixes. Le total de départ varie. Tester 57 à 63 avant les bonus de peuple au lot 2a.1, sans imposer de budget fixe.
- Le Pilleur de tombes remplace le Voleur. Conserver `rogue` si possible, sinon prévoir une migration. Réserver les cadavres au Pilleur et au Mage spécialisé Nécromancien.
- À terme, chaque couple peuple et classe de base donne un seul passif de départ, sans traits aléatoires ni passifs séparés. Neuf exemplaires fixes de classe et une carte fixe de peuple constituent le deck initial au lot 2b. Préserver les cartes et calculs du duel pendant la migration des profils. « Armure » désigne le blocage existant.
- Séparer profil permanent et partie active. Enregistrer les incarnations dès le départ. La cinquième mort définitive programme la rencontre unique avec le Fossoyeur. Sa conclusion débloque les souvenirs. La première victoire finale débloque l’éditeur de classe. Suivre `UNIVERS.md` pour les autres déblocages.

## Architecture

- Godot 4, GDScript, interface et documentation en français. Identifiants techniques en anglais. Éviter les dépendances pour les fonctions simples.
- Placer les règles dans des scripts `RefCounted` indépendants de l’interface. Les scènes affichent l’état et émettent des actions. Partager les calculs entre aperçus, résolution et tests. Vérifier les résultats sur des cas de référence. Les aperçus ne consomment aucun tirage.
- Utiliser des identifiants stables dans `data/`. Pour les nouveaux modèles de classe, reprendre les identifiants qualifiés des catalogues (`warrior.c01`, `rogue.c01`). Conserver `bash`, `guard` et `counter` pour le duel existant. Séparer modèle de carte et exemplaire dans un deck. Valider les données avant de généraliser les tirages à des classes personnalisées.
- Utiliser une graine reproductible et des générateurs distincts pour combat, carte du monde, récompenses et événements. Les animations ne doivent jamais modifier les résultats. À la sauvegarde, conserver la version, la graine et les états des générateurs.
- Conserver des personnages, décors, cartes et sons originaux. Préférer des formes simples pendant les essais.

## Vérification et suivi

Avant et après les changements, exécuter depuis la racine les commandes du README avec Godot 4 standard et assertions actives. Sous Windows, utiliser au besoin le chemin de l’exécutable console.

```sh
godot --headless --quit
godot --headless --script tests/check.gd
```

Ajouter les tests du lot. Vérifier les codes de sortie, l’absence d’erreurs Godot et de script et le marqueur `OK` attendu dans le README. Actualiser `docs/veille/PROGRESS.md`. Indiquer les fichiers modifiés, les résultats observés et les vérifications manuelles restantes. Ne jamais annoncer un test non exécuté.
