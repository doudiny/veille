# Veille

Prototype de roguelike de cartes, nom provisoire. Lots 0, 1 et 2a.1 — sélection à six caractéristiques et premier duel. Testé avec Godot 4.8 standard.

## Démarrer sous Windows

1. Extraire toute l’archive dans un dossier de travail.
2. Dans le gestionnaire de projets Godot, importer project.godot et lancer avec F5.
3. Comparer les profils. « Nouvelle graine » fait varier leurs valeurs. La graine initiale est fixée à 1 pour reproduire les essais.
4. Choisir le Guerrier, emporter un artefact puis cliquer sur « Entrer en combat ». Le Pilleur de tombes et le Mage restent consultables jusqu’au récapitulatif.

Chaque profil affiche Force, Dextérité, Vitalité, Intelligence, Chance et Charisme. La caractéristique dominante apparaît en doré. Le total varie de 57 à 63 et chaque valeur reste à deux points au plus de sa base. Les PV valent 30 + 2 × Vitalité avant artefact. L’aperçu de Coup précis vaut 2 + plancher(0,30 × Dextérité) avant critique.

## Jouer le duel

Le Guetteur a 38 PV et attaque en boucle pour 6, 10 puis 4 dégâts. « Perte » indique les PV que le guerrier perdrait en terminant le tour maintenant. Cliquer sur une carte la joue et la défausse.

| Carte | Exemplaires | Énergie | Effet |
| --- | ---: | ---: | --- |
| Heurt du bouclier | 4 | 1 | Dégâts de l’aperçu : 4 + plancher(Force / 3) |
| Garde | 4 | 1 | Ajoute 4 + plancher(Vitalité / 4) au blocage |
| Contre | 2 | 2 | Inflige 6 + blocage actuel sans le consommer |

« Terminer le tour » défausse le reste de la main, puis le blocage absorbe l’attaque avant les PV. À zéro PV, le duel s’arrête immédiatement. Sinon, le blocage disparaît et le guerrier repart avec 3 énergies et 5 cartes. La Cloche fendue donne une sixième carte au premier tour seulement. Si la pioche ne suffit pas, la défausse est mélangée pour compléter la main.

## Essais manuels

À la graine 1, vérifier les totaux de 61 pour le Pilleur, 60 pour le Mage et 61 pour le Guerrier. Le Pilleur affiche 16 en Dextérité et 6 dégâts. À la graine 2, il affiche 13 et 5 dégâts. Relancer le projet pour revenir à la graine 1.

Pour une victoire rapide avec la Cloche fendue, jouer les trois Heurts au tour 1, terminer le tour, puis jouer Garde et Contre. Le Guerrier commence avec 60 PV et termine avec 54. En passant tous les tours après une revanche, la défaite survient au tour 9.

1. **Victoire** — À la graine 1, choisir Guerrier et Cloche fendue. Noter l’ordre des six cartes. Jouer uniquement les Heurts disponibles tant que l’énergie suffit, puis terminer le tour. Répéter jusqu’à « Victoire » : le Guetteur ne riposte pas au coup fatal.
2. **Revanche** — Cliquer sur « Rejouer · même graine ». Comparer l’ordre des six cartes, les PV initiaux, le blocage nul, les 3 énergies et l’attaque prévue de 6. Refaire les mêmes actions doit reproduire les mêmes mains.
3. **Défaite** — Rejouer et terminer tous les tours sans jouer de carte. À 0 PV, vérifier que la fin de tour n’est plus proposée. Tester à nouveau la revanche, puis « Retour aux profils » : la graine reste inchangée.
4. **Lisibilité à contrôler en fenêtre** — Vérifier le survol et le clic sur toute la surface des six cartes, les jauges, la mise à jour de Contre après Garde et le motif « Énergie insuffisante ». Avec 13 en Vitalité face à une attaque de 10, Garde puis Contre doivent donner 7 de blocage, infliger 13 dégâts et laisser passer 3 dégâts.

## Vérifier

Depuis la racine avec Godot dans le PATH, ou en remplaçant godot par le chemin de son exécutable console.

~~~sh
godot --headless --quit
godot --headless --script tests/check.gd
~~~

Utiliser l’exécutable standard avec assertions actives. Vérifier l’absence d’erreur Godot et la ligne « OK / 1 000 graines, 9 combinaisons, duel, victoire, défaite et revanche ». Les tests couvrent le sélecteur, les boutons du duel, la conservation des dix exemplaires, les actions refusées, la pioche bonus, le remélange, les calculs et les deux issues avec redémarrage.

## État actuel

Le [générateur](src/departure.gd) utilise des caractéristiques nommées et des tirages bornés. Les [règles du duel](src/combat.gd) utilisent un générateur aléatoire dédié et le même calcul pour l’aperçu et la résolution. Dans les [données du duel](data/duel.gd), chaque position du deck identifie un exemplaire distinct du modèle de carte. Le Fil d’argent conserve son bonus de dialogue, sans effet dans ce combat.

La partie s’arrête au duel, sans récompense, sauvegarde ni déblocage. L’équilibrage et la présentation restent à évaluer. Voir la [feuille de route active](docs/veille/ROADMAP.md) et le [suivi des lots](docs/veille/PROGRESS.md).
