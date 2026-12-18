# Veille

Prototype de roguelike de cartes, nom provisoire. Lot 2a.3 — races, sélection, duel du Guerrier, profil permanent et historique des incarnations. Testé avec Godot 4.8 standard.

## Démarrer sous Windows

1. Extraire toute l’archive dans un dossier de travail.
2. Dans le gestionnaire de projets Godot, importer project.godot et lancer avec F5.
3. Comparer les profils. « Nouvelle graine » fait varier leurs valeurs. La graine initiale est fixée à 1 pour reproduire les essais.
4. Choisir le Guerrier, emporter un artefact puis cliquer sur « Entrer en combat ». Le Pilleur de tombes et le Mage restent consultables jusqu’au récapitulatif.

## Races et caractéristiques

Chaque classe reçoit indépendamment une race parmi Humain, Elfe, Nain, Orc et Gobelin. Plusieurs corps peuvent partager la même race. Survoler son nom affiche une courte description. Les cinq autres races du [catalogue](data/races.json) sont verrouillées. Les références aux cartes sont réservées au lot 2b.

Avant les modificateurs raciaux, le total varie de 57 à 63 et chaque caractéristique reste à deux points au plus de sa base. L’écran affiche les valeurs finales et indique les bonus et malus entre parenthèses, déjà inclus. La caractéristique principale de la classe reste en doré même si une autre la dépasse. Les PV avant artefact valent 30 + 2 × Vitalité finale. L’aperçu de Coup précis vaut 2 + plancher(0,30 × Dextérité finale) avant critique.

Le [tirage des races](src/races.gd) utilise un générateur distinct. Les identifiants de type `race.vampire` dans `profile.unlocks` étendent les choix disponibles. Seuls les tests ajoutent un tel identifiant. Aucune condition de déblocage ni aucun passif de combinaison dans ce lot.

## Jouer le duel

Le Guetteur a 38 PV et attaque en boucle pour 6, 10 puis 4 dégâts. « Perte » indique les PV que le guerrier perdrait en terminant le tour maintenant. Cliquer sur une carte la joue et la défausse.

| Carte | Exemplaires | Énergie | Effet |
| --- | ---: | ---: | --- |
| Heurt du bouclier | 4 | 1 | Dégâts de l’aperçu : 4 + plancher(Force / 3) |
| Garde | 4 | 1 | Ajoute 4 + plancher(Vitalité / 4) au blocage |
| Contre | 2 | 2 | Inflige 6 + blocage actuel sans le consommer |

« Terminer le tour » défausse le reste de la main, puis le blocage absorbe l’attaque avant les PV. À zéro PV, le duel s’arrête immédiatement. Sinon, le blocage disparaît et le guerrier repart avec 3 énergies et 5 cartes. La Cloche fendue donne une sixième carte au premier tour seulement. Si la pioche ne suffit pas, la défausse est mélangée pour compléter la main.

## Profil, reprise et historique

Le bouton **Statistiques** ouvre le bilan permanent et la liste des incarnations, de la plus récente à la plus ancienne. Consulter un profil, tirer une graine ou choisir un artefact ne crée aucune incarnation. **Entrer en combat** en crée une, même si une partie précédente utilisait la même graine.

- Chaque action valide du duel normal enregistre la main, les piles, le tour, les PV, le blocage, l’énergie et l’état du générateur de combat. Fermer le jeu ou revenir aux profils suspend le duel. **Reprendre le duel** restaure cette position. Une seule incarnation normale peut être active à la fois.
- **Abandonner** demande confirmation. **Rejouer · même graine** lance une revanche de test sans écriture, même après une mort. Si le duel normal était en cours, il reste en pause à sa dernière position.
- Les dégâts et le plus gros coup mesurent les PV effectivement retirés, sans excédent au-delà de zéro. Le blocage compte les dégâts absorbés. Le bilan inclut la partie en cours. Battre le Guetteur ajoute un duel gagné et une élimination. Les victoires complètes sont réservées à la fin de la traversée.
- La cinquième mort définitive inscrit `events.gravedigger = "pending"` dans le profil. Aucun dialogue ni souvenir ne se déclenche dans ce lot.

### Fichiers de sauvegarde

Dans Godot, ouvrir le dossier des données utilisateur du projet. Sous Windows, le chemin par défaut est `%APPDATA%\Godot\app_userdata\Veille`. Le fichier `user://profile.json` réunit trois sections distinctes, `profile`, `history` et `active`. Les identifiants d’incarnation sont séquentiels et uniques dans le profil. Les graines et états aléatoires sont conservés en texte pour préserver les entiers 64 bits.

Chaque écriture passe par un fichier temporaire dans le même dossier, vidé sur disque, relu puis renommé. La copie `profile.json.bak` est ensuite actualisée de la même façon. Au chargement, la somme de contrôle et la cohérence des données sont vérifiées. En cas de corruption, le jeu essaie la copie de secours puis le temporaire. Si aucun fichier ne convient, le jeu préserve les fichiers et signale le problème. Une version inconnue bloque l’écriture. La v1 est le premier format. Les futures migrations devront convertir chaque version en mémoire, vérifier le résultat et conserver l’original avant toute réécriture.

Les nouvelles incarnations ajoutent deux champs facultatifs au format v1, `race_id` et `generated_stats`. Le champ `stats` contient les valeurs finales. À la reprise, la différence entre les deux ensembles restitue les modificateurs d’origine. Les anciennes incarnations affichent « Race inconnue » et conservent exactement leurs valeurs sauvegardées.

## Essais manuels

Pour tester sans modifier le profil habituel, lancer depuis la racine `godot -- --test-profile`. Vérifier la mention « PROFIL DE TEST ». Ce profil séparé persiste dans `user://sandbox/`. Les tests automatisés emploient leurs propres dossiers sous `user://tests/`. Le lancement sans fenêtre de la scène seule reste en mémoire.

À la graine 1 avec les cinq races initiales, vérifier le Pilleur gobelin (total 62, 48 PV), le Mage nain (61, 50 PV) et le Guerrier elfe (62, 58 PV). Le Pilleur affiche 16 en Dextérité et 6 dégâts. À la graine 2, le Pilleur et le Mage sont tous deux elfes. Le Pilleur affiche 13 en Dextérité et 5 dégâts. Relancer le projet pour revenir à la graine 1.

Pour une victoire rapide avec la Cloche fendue, jouer les trois Heurts au tour 1, terminer le tour, puis jouer Garde et Contre. Le Guerrier elfe commence avec 58 PV et termine avec 52. En passant tous les tours après une revanche, la défaite survient au tour 9.

1. **Victoire** — À la graine 1, choisir Guerrier et Cloche fendue. Noter l’ordre des six cartes. Jouer uniquement les Heurts disponibles tant que l’énergie suffit, puis terminer le tour. Répéter jusqu’à « Victoire » : le Guetteur ne riposte pas au coup fatal.
2. **Revanche** — Cliquer sur « Rejouer · même graine ». Comparer l’ordre des six cartes, les PV initiaux, le blocage nul, les 3 énergies et l’attaque prévue de 6. Refaire les mêmes actions doit reproduire les mêmes mains.
3. **Défaite** — Rejouer et terminer tous les tours sans jouer de carte. À 0 PV, vérifier que la fin de tour n’est plus proposée. Tester à nouveau la revanche, puis « Retour aux profils » : la graine reste inchangée.
4. **Lisibilité à contrôler en fenêtre** — Vérifier le survol et le clic sur toute la surface des six cartes, les jauges, la mise à jour de Contre après Garde et le motif « Énergie insuffisante ». Avec 13 en Vitalité face à une attaque de 10, Garde puis Contre doivent donner 7 de blocage, infliger 13 dégâts et laisser passer 3 dégâts.
5. **Sauvegarde** — Dans un nouveau duel normal à la graine 1 avec la Cloche, jouer trois Heurts, terminer le tour, jouer Garde puis fermer le jeu. Relancer avec le même profil et reprendre. Vérifier les 52 PV, 7 de blocage, 2 énergies, quatre cartes et 11 PV adverses. Jouer Contre et consulter le bilan. Cette incarnation elfe doit avoir 38 dégâts infligés, 6 reçus et un record de 11.
6. **Historique** — Une revanche perdue ne change pas ce bilan. Revenir aux profils et entrer à nouveau en combat pour enregistrer une vraie défaite. Dans une autre incarnation, annuler puis confirmer un abandon. Vérifier les deux issues distinctes après redémarrage.

## Vérifier

Depuis la racine avec Godot dans le PATH, ou en remplaçant godot par le chemin de son exécutable console.

~~~sh
godot --headless --quit
godot --headless --script tests/check.gd
~~~

Utiliser l’exécutable standard avec assertions actives. Vérifier l’absence d’erreur Godot et la ligne « OK / 1 000 graines, 9 combinaisons, duel, victoire, défaite et revanche ». Les tests couvrent le sélecteur, les boutons du duel, la conservation des dix exemplaires, les actions refusées, la pioche bonus, le remélange, les calculs et les deux issues avec redémarrage.

Vérifier également « OK / profil isolé, redémarrage, reprise, secours, seuil et revanches ». La suite lance un second processus du même Godot pour relire une partie isolée.

Le marqueur « OK / 10 races, 15 couples, 3 000 profils de base inchangés et reprise » couvre le catalogue, les modificateurs, la sélection et la reprise avec une race débloquée artificiellement. Les scénarios historiques de combat utilisent toujours les profils sans race.

## État actuel

Le [générateur](src/departure.gd) utilise des caractéristiques nommées et des tirages bornés. Les [règles du duel](src/combat.gd) utilisent un générateur aléatoire dédié et le même calcul pour l’aperçu et la résolution. Dans les [données du duel](data/duel.gd), chaque position du deck identifie un exemplaire distinct du modèle de carte. Le Fil d’argent conserve son bonus de dialogue, sans effet dans ce combat.

La partie s’arrête au duel, sans récompense ni déblocage. L’équilibrage et la présentation restent à évaluer. Voir la [feuille de route active](docs/veille/ROADMAP.md) et le [suivi des lots](docs/veille/PROGRESS.md).
