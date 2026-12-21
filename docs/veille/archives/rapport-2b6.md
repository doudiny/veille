> Rapport historique. Les captures et liens locaux ont été omis. Les résultats concernent le lot indiqué.

# Lot 2b.6 — Pilleur de tombes jouable

**Le développement est terminé et les vérifications sont passées.**

Les trois classes de départ de Veille peuvent désormais affronter le Guetteur avec leurs decks respectifs, leurs cartes de peuple, leurs artefacts et leurs passifs disponibles.

Le lot 2b.6 est prêt pour ta validation en jeu.

## 1. Résultat en jeu

### Pilleur gobelin après utilisation de Feinte

On retrouve sur cette capture :

- La bourse initiale de 40 PO.
- La prime de 10 PO et 1 énergie.
- Le bonus actif de Feinte.
- Mort ou vif passé de 5 à 8 dégâts.
- Coup précis passé de 6 à 9 dégâts, avec un critique potentiel à 18.

### Contrat actif sur le Guetteur

Le Contrat apparaît sous la jauge de vie du Guetteur avec sa durée restante et son infobulle.

### Victoire avec paiement de la prime

La prime est versée avant la clôture du duel. Le bilan conserve les 50 PO du Gobelin, dont 10 PO gagnées grâce au Contrat.

**Télécharger les 36 captures aux trois résolutions**

Autres captures disponibles :

- Main initiale
- Dernier tour du Contrat
- Impact critique
- Défaite
- Revanche

### Présentation graphique provisoire

Les ressources graphiques spécifiques au Pilleur ne sont pas encore présentes dans le projet principal.

J'ai donc réutilisé temporairement la silhouette animée du Guerrier, avec ses variantes raciales et un repère explicite **« PILLEUR · visuel provisoire »**.

Cette adaptation est isolée dans `duel_stage.gd`. Elle pourra être remplacée lorsque les ressources définitives seront disponibles.

Aucun fichier de `veille_visuals/` n'a été modifié.

---

## 2. Deck initial

Les dix exemplaires respectent PILLEUR-v2.md.

| Carte           | Quantité | Énergie  | Effet                                                      |
| --------------- | -------- | -------- | ---------------------------------------------------------- |
| Coup précis     | 4        | 1        | 2 + 30 % DEX, critique de base 20 %                        |
| Dérobade        | 3        | 1        | 2 + 30 % DEX en armure                                     |
| Mort ou vif     | 1        | 1        | Applique Contrat puis inflige 5 dégâts                     |
| Feinte          | 1        | 0        | Pioche 1 et ajoute 3 dégâts à la prochaine attaque du tour |
| Carte du peuple | 1        | Variable | Modèle existant                                            |
| **Total**       | **10**   |          |                                                            |

Chaque exemplaire possède son propre identifiant.

Les caractéristiques effectives du lot 2b.4 bis sont réutilisées. Une modification de la Dextérité actualise immédiatement Coup précis et Dérobade.

L'identifiant technique **`rogue`** est conservé.

---

## 3. Feinte et critiques

### Feinte

Le bonus est désormais géré par le moteur d'effets de combat.

- La carte coûte 0 énergie.
- Elle fait piocher une carte.
- Son bonus est appliqué avant le multiplicateur critique.
- Plusieurs Feintes se cumulent.
- Une Dérobade ne consomme pas le bonus.
- Une attaque de peuple peut le consommer.
- Un survol ou une tentative refusée le conserve.
- Le reliquat disparaît en fin de tour.
- La sauvegarde conserve le bonus actif.

J'ai également empêché Feinte de se repiocher elle-même lors de son propre remélange.

### Résultats numériques vérifiés

Avec un profil de test à 14 DEX et 12 CHC :

| Situation             | Dégâts normaux | Critique | Probabilité |
| --------------------- | -------------- | -------- | ----------- |
| Coup précis           | 6              | 12       | 34 %        |
| Coup précis elfe      | 6              | 12       | 44 %        |
| Coup précis orc       | 6              | 15       | 34 %        |
| Une Feinte            | 9              | 18       | 34 %        |
| Une Feinte avec l'Orc | 9              | 22       | 34 %        |
| Deux Feintes          | 12             | 24       | 34 %        |

Le calcul de l'Orc respecte l'arrondi inférieur demandé. `9 × 2,5 = 22,5`, soit **22 dégâts**.

Les limites de Chance ont également été vérifiées.

| Chance | Probabilité de critique de Coup précis |
| ------ | -------------------------------------- |
| 5      | 15 %                                   |
| 12     | 34 %                                   |
| 22     | 100 %                                  |

Trait de lune réutilise le résultat du jet critique pour déclencher sa pioche.

---

## 4. Contrat

Contrat rejoint le catalogue générique des statuts négatifs.

Le moteur possède désormais cinq statuts.

| Statut        | Classification |
| ------------- | -------------- |
| Poison        | Négatif        |
| Faiblesse     | Négatif        |
| Vulnérabilité | Négatif        |
| Résistance    | Positif        |
| Contrat       | Négatif        |

### Durée et expiration

| Moment                  | Contrat posé au tour 1 |
| ----------------------- | ---------------------- |
| Tour 1 du joueur        | 2 tours                |
| Phase ennemie du tour 1 | Actif                  |
| Tour 2 du joueur        | 1 tour                 |
| Phase ennemie du tour 2 | Actif                  |
| Début du tour 3         | Expiré                 |

Une réapplication au tour 2 repousse son expiration au début du tour 4.

Le renouvellement ne produit aucune prime supplémentaire et ne cumule pas les durées.

### Paiement des primes

| Situation                             | Prime              |
| ------------------------------------- | ------------------ |
| Élimination sous Contrat              | 10 PO et 1 énergie |
| Élimination sous Contrat avec le Nain | 15 PO et 1 énergie |
| Élimination par Poison sous Contrat   | Prime normale      |
| Élimination après expiration          | Aucune             |
| Élimination d'une invocation          | Aucune             |
| Renouvellement du Contrat             | Aucune             |
| Deuxième traitement de la même mort   | Aucune             |

Le paiement passe par le traitement commun des décès.

Lorsque la mort survient durant la phase ennemie et qu'une autre cible reste disponible, l'énergie est conservée puis créditée après le renouvellement du tour suivant. Ce comportement a été testé avec une seconde cible simulée.

Le duel de production conserve uniquement le Guetteur.

---

## 5. Bourse et passifs

### Gestion de l'or

La bourse appartient à l'incarnation.

J'ai retenu la convention provisoire prévue par le cahier technique, avec **0 PO avant application du passif**.

Le système conserve séparément :

- Le solde actuel.
- Le montant des primes gagnées.
- L'énergie différée éventuelle.
- Le montant final dans l'historique.

L'or ne devient pas une monnaie permanente du profil joueur.

Une revanche repart du montant initial du duel.

### Passifs du Pilleur

| Peuple  | Passif               | État                           |
| ------- | -------------------- | ------------------------------ |
| Humain  | Négociateur          | 🟡 En attente du marchand      |
| Elfe    | Œil du prédateur     | ✅ +10 points de critique       |
| Nain    | Chercheur d'or       | ✅ +5 PO par Contrat honoré     |
| Orc     | Brutalité inattendue | ✅ Multiplicateur critique ×2,5 |
| Gobelin | Opportuniste         | ✅ +40 PO au départ             |

Négociateur est visible avec sa dépendance au marchand. La réduction de 15 % hors forge est documentée.

### État général des passifs de combinaison

| Classe            | Actifs | Différés |
| ----------------- | ------ | -------- |
| Guerrier          | 5      | 0        |
| Mage              | 5      | 0        |
| Pilleur de tombes | 4      | 1        |
| **Total**         | **14** | **1**    |

---

## 6. Architecture et sauvegardes

### Révisions des cartes

J'ai ajouté une quatrième révision indépendante.

| Révision | Utilisation                         |
| -------- | ----------------------------------- |
| 1        | Duels historiques du Guerrier       |
| 2        | Guerrier actuel et cartes de peuple |
| 3        | Mage                                |
| 4        | Pilleur de tombes                   |

Les cinq cartes de peuple du Pilleur réutilisent les modèles existants de révision 2.

Les révisions précédentes restent intactes.

### Sauvegarde

Le format permanent reste en **version 2**.

Les champs supplémentaires du combat du Pilleur sont les suivants.

| Champ                     | Fonction                   |
| ------------------------- | -------------------------- |
| `gold`                    | Solde de l'incarnation     |
| `bounty_gold`             | Primes cumulées            |
| `energy_credit`           | Énergie différée           |
| `next_attack`             | Bonus de Feinte            |
| `enemy_statuses.contract` | Durée et source du Contrat |

Les états des générateurs de pioche et de critique continuent d'être enregistrés par le système existant.

Les anciennes incarnations ne reçoivent aucun solde fictif.

### Vérification d'une véritable fermeture du jeu

J'ai exécuté deux processus Godot successifs avec le même profil de test isolé.

| État                             | Avant fermeture | Après relance |
| -------------------------------- | --------------- | ------------- |
| Graine                           | 9               | 9             |
| Bourse                           | 40 PO           | 40 PO         |
| PV du Guetteur                   | 30              | 30            |
| Énergie                          | 2               | 2             |
| Contrat                          | 2 tours         | 2 tours       |
| PV après le prochain Coup précis | 24 attendus     | 24 obtenus    |

La reprise conserve également l'état de Feinte lorsqu'elle intervient avant sa consommation.

---

## 7. Résultats des tests

Les vérifications ont été réalisées avec **Godot 4.8 stable**, en utilisant exclusivement des profils isolés.

### Suite automatisée

| Vérification                                 | Résultat |
| -------------------------------------------- | -------- |
| Import et démarrage Godot                    | ✅        |
| 1 000 duels historiques                      | ✅        |
| 30 traces détaillées                         | ✅        |
| Catalogue et migrations                      | ✅        |
| Cinq statuts                                 | ✅        |
| Critiques, Pactes et Épuisement              | ✅        |
| 100 départs du Guerrier                      | ✅        |
| Caractéristiques dynamiques                  | ✅        |
| 100 départs du Mage                          | ✅        |
| **300 départs du Pilleur**                   | ✅        |
| Cinq peuples du Pilleur                      | ✅        |
| Trois artefacts                              | ✅        |
| Déterminisme et indépendance des exemplaires | ✅        |
| Feinte et critiques                          | ✅        |
| Contrats, renouvellement et expiration       | ✅        |
| Poison létal et énergie différée             | ✅        |
| Invocations simulées                         | ✅        |
| Bourse et historique                         | ✅        |
| Victoire, défaite et abandon                 | ✅        |
| Suspension, reprise et revanche              | ✅        |
| 3 000 profils de base inchangés              | ✅        |
| Compatibilité des sauvegardes historiques    | ✅        |
| Export du pack Windows                       | ✅        |

Les **13 groupes de la suite principale** sont passés.

Les catalogues de révision 4, les passifs et les statuts ont également été retrouvés dans le pack Windows exporté.

### Contrôles en fenêtre

| Résolution  | Guerrier | Mage | Pilleur |
| ----------- | -------- | ---- | ------- |
| 1280 × 720  | ✅        | ✅    | ✅       |
| 1600 × 900  | ✅        | ✅    | ✅       |
| 1920 × 1080 | ✅        | ✅    | ✅       |

Les contrôles du Pilleur couvrent notamment les cinq peuples, les survols, les clics, les infobulles, Feinte, le Contrat, les critiques, les reprises et les bilans.

Les scénarios existants ont également été relancés.

| Scénario             | Résultat |
| -------------------- | -------- |
| `--statuses`         | ✅        |
| `--powers`           | ✅        |
| `--modifiers`        | ✅        |
| Présentation Mage C2 | ✅        |

Tous les processus de vérification finale ont retourné un code de sortie 0. Aucune erreur Godot ou GDScript relevée.

Les références historiques des tests n'ont pas été régénérées.

---

## 8. Comment tester manuellement

### Lancement

Tu peux utiliser F5 depuis Godot.

Pour préserver tes statistiques personnelles pendant les essais, je recommande le profil de test.

Depuis PowerShell, à la racine du projet :

```
$g = "$HOME\Downloads\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64_console.exe"

& $g -- --test-profile
```

Choisis le Pilleur et utilise la **Cloche fendue** pour les parcours suivants.

### Essai 1 — Graine 9, Gobelin

**C'est le parcours que je te recommande en premier.**

1. Vérifier les 40 PO de départ.
2. Vérifier que Coup précis affiche 6 dégâts, 55 % de critique et 12 dégâts critiques.
3. Jouer Feinte.
4. Vérifier que Coup précis passe à 9 ou 18 dégâts.
5. Jouer Mort ou vif.
6. Vérifier les 30 PV du Guetteur et les deux tours de Contrat.
7. Fermer le jeu.
8. Relancer avec `--test-profile` et reprendre le duel.
9. Jouer deux Coups précis.
10. Terminer le tour.

Le Guetteur doit conserver **18 PV et un tour de Contrat**.

Jouer ensuite deux Coups précis.

Résultat attendu :

- Victoire au tour 2.
- 42 PV restants pour le Pilleur.
- 50 PO dans la bourse.
- 10 PO de prime.
- Une élimination.

Cliquer ensuite sur « Rejouer · même graine ». La bourse doit revenir à 40 PO et l'historique doit conserver le bilan précédent.

### Essai 2 — Graine 3, Nain

1. Jouer Feinte.
2. Jouer les trois Coups précis disponibles après la pioche.
3. Terminer le tour.
4. Vérifier que le Guetteur conserve 17 PV.
5. Jouer Mort ou vif.
6. Jouer deux Coups précis.

**Résultat attendu — victoire avec 15 PO.**

Cet essai vérifie Chercheur d'or.

### Essai 3 — Graine 19, Humain

1. Jouer Feinte.
2. Jouer Mort ou vif.
3. Jouer deux Coups précis.
4. Terminer le tour.
5. Jouer à nouveau Mort ou vif.
6. Vérifier le renouvellement du Contrat.
7. Jouer deux Coups précis.

**Résultat attendu — une seule prime de 10 PO.**

### Essai 4 — Graine 15, Humain

1. Jouer Mort ou vif.
2. Terminer le tour.
3. Vérifier qu'il reste un tour de Contrat.
4. Terminer de nouveau le tour.

Le Contrat doit disparaître avant le début du troisième tour. La bourse doit rester à zéro.

### Autres graines intéressantes

| Graine | Peuple  | Vérification                                          |
| ------ | ------- | ----------------------------------------------------- |
| 1      | Gobelin | Opportuniste et Mort ou vif disponibles immédiatement |
| 3      | Nain    | Prime de 15 PO au deuxième tour                       |
| 8      | Elfe    | Coup précis et Trait de lune à 37 % de critique       |
| 9      | Gobelin | Feinte, Contrat, sauvegarde et victoire               |
| 10     | Orc     | Coup précis à 5 ou 12 dégâts, critique à 27 %         |
| 15     | Humain  | Expiration et dépendance au marchand                  |
| 19     | Humain  | Renouvellement du Contrat                             |
| 70     | Nain    | Feinte et Mort ou vif dès la première main            |

---

## 9. Commandes de vérification automatisée

Avec la variable $g définie précédemment.

### Suite principale

```
& $g --headless --import

& $g --headless --quit

& $g --headless --script tests/check.gd
```

Nouveau marqueur attendu :

```
OK / Pilleur, 300 départs, critiques, Feinte, Contrat, Poison, bourse, reprise et revanche
```

### Contrôles graphiques du Pilleur

```
& $g --fixed-fps 60 --script tests/rogue_visuals.gd -- --test-profile
```

Cette commande rejoue automatiquement les contrôles aux trois résolutions et produit les captures.

### Fermeture et reprise entre deux processus

```
$idTest = [DateTime]::UtcNow.Ticks

& $g --fixed-fps 60 --script tests/rogue_visuals.gd -- --test-profile "--restart-id=$idTest" --pause-rogue

& $g --fixed-fps 60 --script tests/rogue_visuals.gd -- --test-profile "--restart-id=$idTest" --resume-rogue
```

### Vérifications des autres classes

```
& $g --script tests/render_passives.gd -- --test-profile

& $g --fixed-fps 60 --script tests/duel_visuals.gd -- --test-profile

& $g --fixed-fps 60 --script tests/mage_visuals.gd -- --test-profile
```

---

## 10. Fichiers modifiés

### Nouveaux fichiers du lot

| Fichier                                                                             | Fonction                            |
| ----------------------------------------------------------------------------------- | ----------------------------------- |
| data/cards/prototype_v4.json | Quatre modèles de cartes            |
| data/decks/prototype_v4.json | Composition du deck                 |
| tests/rogue_checks.gd               | Tests métier                        |
| tests/rogue_visuals.gd             | Contrôles graphiques et redémarrage |

Les deux nouveaux scripts possèdent également leurs fichiers `.uid`.

### Moteur et données

- `data/passives.json`
- `data/statuses.json`
- `src/card_catalog.gd`
- `src/card_resolver.gd`
- `src/combat.gd`
- `src/combat_effects.gd`
- `src/statuses.gd`

### Sauvegardes et historique

- `src/chronicle.gd`
- `src/profile_store.gd`

### Interface

- `src/main.gd`
- `src/card_button.gd`
- `src/duel_stage.gd`

### Tests existants adaptés

- `tests/check.gd`
- `tests/passive_checks.gd`
- `tests/status_checks.gd`
- `tests/warrior_checks.gd`

### Documentation actualisée

- PILLEUR.md
- ROADMAP.md
- PROGRESS.md
- COMBAT.md
- CARD_ENGINE.md
- PASSIFS.md
- STATUSES.md
- README.md

La fusion de PILLEUR-v2.md dans PILLEUR.md conserve les **39 identifiants historiques** des anciennes propositions de cartes et les notes techniques pertinentes.

Les deux documents sources que tu as ajoutés sont conservés intacts.

---

## 11. État Git

Au début de l'intervention, les quatre fichiers de maintenance étaient déjà enregistrés dans le commit local `ce4f299 — git maintenance`.

La branche `main` possédait donc déjà un commit d'avance sur la référence distante locale.

| Contrôle                                 | Résultat   |
| ---------------------------------------- | ---------- |
| `.gitignore`                             | Inchangé   |
| `.gitattributes`                         | Inchangé   |
| `AGENTS.md`                              | Inchangé   |
| Entrée de maintenance dans `PROGRESS.md` | Préservée  |
| Ressources graphiques existantes         | Inchangées |
| Générateur des personnages               | Inchangé   |
| Fixtures historiques                     | Inchangées |
| Révisions 1 à 3                          | Inchangées |
| `git diff --check`                       | ✅          |
| Fichiers indexés                         | Aucun      |

Le lot représente 24 fichiers suivis modifiés et 6 nouveaux fichiers, en comptant les deux `.uid`. Les deux documents sources non suivis étaient déjà présents avant mon intervention.

---

## 12. Décisions restant ouvertes

### Apparence du Pilleur

Remplacer la silhouette provisoire lorsque la session de direction artistique aura fourni les ressources définitives.

### Feinte et attaques multiples

Les cartes actuelles respectent le comportement demandé. Il faudra décider ultérieurement si une attaque composée de plusieurs coups bénéficie du bonus sur son premier impact ou selon une autre règle.

### Économie initiale

La bourse commence actuellement à 0 PO avant passif. Cette valeur reste provisoire jusqu'à la conception complète de l'économie.

### Négociateur

Le passif humain attend l'implémentation du marchand. Sa réduction de 15 % et l'exclusion de la forge sont déjà documentées.

### Ennemis multiples

La logique des primes différées et des invocations est couverte par des simulations. Son intégration avec plusieurs véritables adversaires restera à vérifier lors du lot correspondant.

---

## Bilan

Veille dispose désormais de ses **trois classes de base jouables**.

| Fonctionnalité              | Guerrier | Mage | Pilleur    |
| --------------------------- | -------- | ---- | ---------- |
| Deck initial de dix cartes  | ✅        | ✅    | ✅          |
| Cinq peuples                | ✅        | ✅    | ✅          |
| Trois artefacts             | ✅        | ✅    | ✅          |
| Caractéristiques dynamiques | ✅        | ✅    | ✅          |
| Passifs actifs              | 5/5      | 5/5  | 4/5        |
| Sauvegarde et reprise       | ✅        | ✅    | ✅          |
| Historique et revanche      | ✅        | ✅    | ✅          |
| Personnage graphique dédié  | ✅        | ✅    | Provisoire |

**Le lot 2b.6 est terminé et prêt pour ta validation.**

Les spécialisations, les cadavres, les mises, les D20, les marchands, les récompenses ordinaires et les combats à plusieurs ennemis restent hors périmètre.

Aucun commit ni push effectué. Aucun lot suivant commencé.
