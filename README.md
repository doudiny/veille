# Veille

Prototype de sélection pour un roguelike de cartes. Nom provisoire. Testé en mode sans fenêtre avec Godot 4.8 standard.

## Démarrer sous Windows

1. Extraire toute l’archive dans un dossier de travail.
2. Dans le gestionnaire de projets Godot, importer project.godot et lancer avec F5.
3. Comparer les profils. « Nouvelle graine » fait varier leurs valeurs. Choisir une classe puis un artefact. Le récapitulatif termine le prototype. La première graine est volontairement fixe pour reproduire les essais.
4. Ouvrir le dossier qui contient AGENTS.md dans VS Code avec Codex. Si souhaité, lancer « git init » dans ce dossier pour commencer l’historique.

## Premier message à copier dans Codex

> Lis AGENTS.md, README.md, ROADMAP.md et docs/DESIGN.md. Implémente le lot 1 uniquement, en suivant le ticket détaillé de ROADMAP.md. Conserve le sélecteur existant et réutilise ses calculs. Ajoute les tests du combat, exécute les vérifications et mets à jour le README. Donne-moi ensuite les étapes pour tester manuellement une victoire, une défaite et une revanche avec la même graine. Indique les choix de conception qui restent ouverts.

## Vérifier

Depuis la racine avec Godot dans le PATH, ou en remplaçant godot par le chemin de son exécutable console.

~~~sh
godot --headless --quit
godot --headless --script tests/check.gd
~~~

Attendre la ligne OK et vérifier l’absence d’erreur de script. Le test contrôle 1 000 graines, la sélection des neuf duos classe et objet et le redémarrage.

## État actuel

Le lot 0 calcule les profils, les dégâts d’aperçu, les PV, la taille de la première main et le bonus de dialogue. Les styles de jeu sont descriptifs. Combat, exploration, sauvegarde, événements et éditeur sont à développer. La présentation utilise une interface provisoire. Les thèmes et noms de docs/DESIGN.md sont des exemples à discuter.
