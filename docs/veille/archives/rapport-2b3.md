> Rapport historique. Les captures et liens locaux ont été omis. Les résultats concernent le lot indiqué.

# Veille — Lot 2b.3 terminé ✅

Les critiques, l’Épuisement et les Pactes sont implémentés. Un nouveau scénario jouable permet de tester leurs interactions avec les statuts et les passifs existants.

**Les 1 000 combats comparatifs, les 30 traces historiques et les 3 000 profils de personnages restent identiques.**

Le deck et les données de production sont intacts.

## 1. Fonctionnalités implémentées

### Coups critiques

- Éligibilité explicitement déclarée dans le JSON.
- Formule de Chance validée.
- Probabilité bornée entre 0 et 100 %.
- Multiplicateur configurable, dont ×2,5.
- Générateur aléatoire déterministe indépendant de la pioche.
- Aucun tirage pendant les aperçus, les actions refusées ou les critiques à 0 et 100 %.
- Sauvegarde et restauration du prochain résultat aléatoire.
- Affichage des dégâts normaux, critiques et de leur probabilité.

Les multiplicateurs de statut sont appliqués après le critique, avec un seul arrondi inférieur.

### Épuisement

Chaque exemplaire épuisé rejoint une quatrième pile, consultable depuis le combat.

Il est exclu des remélanges et restauré lors d’un nouveau combat. Si le nombre de cartes disponibles devient inférieur à la taille de la main, la pioche s’arrête proprement.

### Pactes

Trois pouvoirs permettent actuellement de tester les deux modes de cumul.

| Pacte     | Effet                       | Cumul     |
| --------- | --------------------------- | --------- |
| Rempart   | +3 armures au début du tour | Cumulable |
| Prédateur | +4 armures par critique     | Cumulable |
| Vétéran   | +2 dégâts par attaque       | Unique    |

Le second exemplaire d’un Pacte unique déjà actif devient injouable, avec une indication explicative.

Les Pactes conservent leur provenance et disparaissent à la fin du combat.

---

## 2. Rendu en jeu

Voici une capture réelle du scénario avec quatre exemplaires épuisés et trois types de Pactes actifs.

L’interface affiche notamment :

- Deux Pactes du rempart actifs.
- Un Pacte du prédateur.
- Un Pacte du vétéran.
- Le deuxième Vétéran désactivé.
- Le compteur de cartes épuisées.
- Exécution parfaite avec son critique garanti à 24 dégâts.

### Après le critique

Le Guetteur passe de 38 à 14 PV. Le blocage du Guerrier passe de 6 à 10 grâce au Pacte du prédateur.

La refonte graphique reste réservée au prochain lot.

---

## 3. Comment tester le nouveau scénario

Depuis PowerShell, à la racine du projet :

```
& "$HOME\Downloads\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64.exe" -- --test-profile --powers
```

Vérifie les mentions **POUVOIRS** et **PROFIL DE TEST**.

Ce scénario possède son propre dossier de sauvegarde.

| Lancement                   | Profil utilisé                |
| --------------------------- | ----------------------------- |
| F5 classique                | Profil normal                 |
| `--test-profile`            | Profil de test historique     |
| `--test-profile --statuses` | Scénario des statuts          |
| `--test-profile --powers`   | Nouveau scénario des pouvoirs |

Les quatre environnements restent indépendants.

### Cartes disponibles

Le deck de test contient douze exemplaires.

| Carte              | Copies | Coût |
| ------------------ | ------ | ---- |
| Frappe précise     | 2      | 1    |
| Exécution parfaite | 1      | 2    |
| Dernier effort     | 2      | 0    |
| Pacte du rempart   | 2      | 1    |
| Pacte du prédateur | 2      | 1    |
| Pacte du vétéran   | 2      | 1    |
| Brèche             | 1      | 0    |

---

## 4. Parcours de test manuel recommandé

### Test A — Critiques et statuts

1. Conserve la graine 4 proposée automatiquement.
2. Choisis le Guerrier gobelin.
3. Sélectionne la Cloche fendue.
4. Entre en combat.
5. Observe Frappe précise.
6. Joue Brèche.

| Valeur           | Avant Brèche | Après Brèche |
| ---------------- | ------------ | ------------ |
| Dégâts normaux   | 8            | 16           |
| Dégâts critiques | 16           | 33           |
| Probabilité      | 20 %         | 20 %         |

Le résultat après Brèche combine les effets du Gobelin et de la Vulnérabilité.

- Dégâts normaux — ⌊(8 + 3) × 1,5⌋ = **16**
- Dégâts critiques — (8 + 3) × 2 × 1,5 = **33**

### Test B — Cumul des Pactes

Sans jouer Frappe précise :

1. Joue les deux Pactes du rempart.
2. Joue le Pacte du prédateur.
3. Joue Dernier effort.
4. Clique sur **Épuisées**.

Tu dois retrouver quatre exemplaires dans la pile et posséder 12 de blocage.

Termine le tour.

Les deux Remparts doivent automatiquement donner **6 de blocage** au début du tour suivant.

### Test C — Pacte unique et critique garanti

1. Joue un Pacte du vétéran.
2. Vérifie que le second est désactivé.
3. Observe Exécution parfaite.
4. Joue cette carte.

Résultats attendus :

| Élément                               | Résultat |
| ------------------------------------- | -------- |
| Dégâts normaux annoncés               | 12       |
| Critique garanti                      | 24       |
| PV restants du Guetteur               | 14       |
| Blocage après activation du Prédateur | 10       |

### Test D — Sauvegarde et reprise

Ferme le jeu après avoir activé plusieurs Pactes.

Relance avec la même commande et reprends le duel.

Vérifie que :

- Les Pactes sont toujours présents.
- Leurs bonus ne sont pas doublés.
- Les cartes épuisées restent épuisées.
- Le second Vétéran reste bloqué.
- Les cartes en main sont conservées.

### Test E — Revanche

Clique sur **Rejouer · même graine**.

Les Pactes doivent disparaître, la pile d’épuisement doit être vide et les douze exemplaires doivent retrouver leur disponibilité initiale.

---

## 5. Résultats des tests automatisés

Les neuf groupes de tests passent sous Godot 4.8.

| Vérification                                        | Résultat     |
| --------------------------------------------------- | ------------ |
| Compilation et lancement                            | ✅            |
| 1 000 combats historiques                           | ✅ Identiques |
| 30 traces détaillées                                | ✅ Identiques |
| 3 000 profils de personnages                        | ✅ Inchangés  |
| Cartes non éligibles aux critiques                  | ✅            |
| Probabilités de 0 et 100 %                          | ✅            |
| Modificateurs de Chance positifs et négatifs        | ✅            |
| Multiplicateur ×2,5                                 | ✅            |
| Combinaison des critiques et statuts                | ✅            |
| Indépendance des générateurs aléatoires             | ✅            |
| Aperçus répétés sans mutation                       | ✅            |
| Conservation du prochain critique après reprise     | ✅            |
| Épuisement individuel et remélange                  | ✅            |
| Conservation des exemplaires                        | ✅            |
| Cumul des Pactes                                    | ✅            |
| Refus des Pactes uniques                            | ✅            |
| Absence de double activation                        | ✅            |
| Disparition des pouvoirs en fin de combat           | ✅            |
| Compatibilité des sauvegardes                       | ✅            |
| Récupération après altération d’un Pacte sauvegardé | ✅            |

Les contrôles en fenêtre passent également aux trois résolutions demandées.

| Résolution  | Main initiale | Brèche | Pactes | Critique |
| ----------- | ------------- | ------ | ------ | -------- |
| 1280 × 720  | ✅             | ✅      | ✅      | ✅        |
| 1600 × 900  | ✅             | ✅      | ✅      | ✅        |
| 1920 × 1080 | ✅             | ✅      | ✅      | ✅        |

Les commandes finales se terminent avec un code de sortie 0, sans erreur Godot ni erreur de script.

Les références historiques n’ont pas été régénérées.

---

## 6. Architecture et sauvegardes

Le moteur existant a été conservé.

Les Pactes réutilisent `combat_effects.gd` avec deux événements et un modificateur continu.

| Identifiant    | Fonction                          |
| -------------- | --------------------------------- |
| `turn_started` | Réaction au début du tour         |
| `critical_hit` | Réaction à un critique réalisé    |
| `attack_bonus` | Modification des dégâts d’attaque |

Les réactions sont résolues dans l’ordre d’activation et ne rejouent jamais artificiellement une carte.

### Sauvegarde

La version 2 reste suffisante. Trois champs supplémentaires sont pris en charge dans les combats concernés.

- `crit_rng_state`
- `exhausted`
- `pacts`

Les anciennes parties restent compatibles. Les contrôles d’intégrité vérifient également la correspondance entre les pouvoirs sauvegardés, leurs exemplaires et les définitions du catalogue.

---

## 7. Fichiers et documentation

### Nouveaux fichiers

- POWERS.md — documentation technique complète.
- powers_scenario.json — catalogue et deck de test.
- power_checks.gd — tests automatisés.

### Principaux composants adaptés

- `card_catalog.gd`
- `card_resolver.gd`
- `combat.gd`
- `combat_effects.gd`
- `statuses.gd`
- `chronicle.gd`
- `profile_store.gd`
- `main.gd`
- `card_button.gd`

### Documentation actualisée

- README.md
- CARD_ENGINE.md
- COMBAT.md
- ROADMAP.md
- PROGRESS.md

## 8. Limites et prochaine étape

Le moteur prend actuellement en charge les trois comportements de Pacte nécessaires aux essais. Les autres déclencheurs seront ajoutés lorsque des cartes concrètes en auront besoin.

Les critiques conditionnels disposent d’un point d’extension technique. Aucune mécanique de classe supplémentaire n’a été introduite.

La feuille de route contient désormais :

| Lot                                             | État                                        |
| ----------------------------------------------- | ------------------------------------------- |
| 2b.1 — Moteur générique                         | Validé                                      |
| 2b.2 — Statuts                                  | Validé                                      |
| **2b.3 — Critiques, Épuisement et Pactes**      | **Implémenté, en attente de ta validation** |
| 2b.3 bis — Première refonte graphique du combat | À venir                                     |
| 2b.4 — Guerrier et cartes de peuple             | À venir                                     |

**Le lot 2b.3 est prêt pour tes essais.**

Le lot graphique n’a pas commencé. Aucun commit ni push.
