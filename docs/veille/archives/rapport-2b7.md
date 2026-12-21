> Rapport historique. Les captures et liens locaux ont été omis. Les résultats concernent le lot indiqué.

# Lot 2b.7 — Combats contre plusieurs ennemis

**Le développement est terminé. Les 14 groupes de tests automatisés et les contrôles en fenêtre sont passés.**

Les trois classes peuvent désormais affronter jusqu'à cinq ennemis simultanément, avec des intentions individuelles, une sélection des cibles au clic ou par glisser-déposer et une sauvegarde entre les actions ennemies.

Le duel historique du Guetteur reste accessible. Le Pilleur utilise également son nouveau personnage graphique.

## 1. Résultat en jeu

### Pilleur de tombes — Glisser-déposer contre cinq ennemis

Cette capture montre notamment :

- Le nouveau Pilleur gobelin avec sa pelle et sa dague.
- Les cinq intentions individuelles.
- La flèche ancrée sur Mort ou vif.
- La mise en évidence du cinquième ennemi.
- Les 8 dégâts prévisionnels grâce à Feinte.
- La bourse et la prime du Contrat.

### Guerrier — Scénario principal à trois ennemis

### Mage humain — Huit cartes et cinq ennemis

### Mage nain — Redirection d'une incantation

L'emplacement du deuxième ennemi est vide après sa mort. Explosion arcanique attend la désignation d'une nouvelle cible avant de poursuivre la résolution.

### Captures disponibles

**Télécharger les 27 captures aux trois résolutions — ZIP**

Captures complémentaires :

- Cinq intentions simultanées
- Glissement d'une carte personnelle
- Contrat sur le cinquième ennemi
- Deuxième tour et nouvelles intentions
- Résolution de l'incantation redirigée

---

## 2. Comment lancer les combats multiples

Le scénario est accessible sur un **profil de test isolé**.

Depuis PowerShell, à la racine du projet :

```
$g = "$HOME\Downloads\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64_console.exe"
```

### Scénario principal — Trois ennemis

```
& $g -- --test-profile --multi
```

### Scénario complet — Cinq ennemis

```
& $g -- --test-profile --multi --enemies=5
```

**Je te recommande de commencer directement par le scénario à cinq ennemis, avec la graine 9 et le Pilleur gobelin.** Il permet de découvrir simultanément le nouveau personnage, la visée, les Contrats et les intentions interdépendantes.

### Toutes les configurations disponibles

| Argument      | Composition                                        |
| ------------- | -------------------------------------------------- |
| `--enemies=1` | Guetteur                                           |
| `--enemies=2` | Affaibli, Guetteur                                 |
| `--enemies=3` | Affaibli, Guetteur, Auxiliaire                     |
| `--enemies=4` | Marqueur, Guetteur, Sentinelle, Auxiliaire         |
| `--enemies=5` | Affaibli, Marqueur, Guetteur, Sentinelle, Affaibli |

Chaque configuration possède son propre profil de test persistant.

```
user://sandbox/
├── multi_1/
├── multi_2/
├── multi_3/
├── multi_4/
└── multi_5/
```

Tu peux donc interrompre une partie à cinq ennemis, essayer celle à trois, puis revenir à la première.

### Duel historique

Le lancement habituel avec **F5** conserve le duel classique.

Tu peux également le lancer sur le profil de test habituel.

```
& $g -- --test-profile
```

---

## 3. Nouveau système de ciblage

Les deux modes de sélection utilisent la même validation métier.

| Action                                   | Résultat                                             |
| ---------------------------------------- | ---------------------------------------------------- |
| Clic sur une attaque                     | Sélection de la carte et mise en évidence des cibles |
| Clic sur un ennemi                       | Validation et résolution                             |
| Clic avec un seul ennemi vivant          | Résolution directe                                   |
| Glissement d'une attaque                 | Apparition de la flèche de ciblage                   |
| Survol d'une cible                       | Mise en évidence et aperçu des dégâts                |
| Relâchement sur la cible                 | Résolution unique                                    |
| Relâchement dans le vide                 | Annulation                                           |
| Retour sur la main pendant le glissement | Annulation                                           |
| Clic droit                               | Annulation                                           |
| Échap                                    | Annulation                                           |
| Sortie de la fenêtre                     | Annulation                                           |
| Glissement d'une défense                 | Mise en évidence du personnage                       |

La flèche est dessinée sur une couche indépendante qui ne capture pas les événements de souris.

Les zones de sélection restent fixes pendant les animations des personnages.

Les annulations ont été contrôlées avec comparaison de l'état complet du combat. Elles conservent notamment l'énergie, la main, les effets temporaires, les états aléatoires et les PV.

---

## 4. Architecture des combats multiples

### Instances indépendantes

Le nouveau composant formation.gd sépare les modèles d'ennemis de leurs instances.

Chaque adversaire possède les informations suivantes.

| Donnée        | Utilisation                         |
| ------------- | ----------------------------------- |
| `id`          | Identité unique de l'apparition     |
| `model`       | Modèle de référence                 |
| `slot`        | Emplacement visuel                  |
| `hp`          | PV actuels                          |
| `block`       | Armure individuelle                 |
| `statuses`    | Statuts propres                     |
| `action`      | Position dans son cycle d'actions   |
| `summoned_by` | Origine éventuelle d'une invocation |

Deux ennemis identiques peuvent ainsi avoir des PV, du Poison, un Contrat ou des effets de vol complètement différents.

La sixième apparition simultanée est refusée. Lorsqu'une place se libère, une nouvelle instance peut l'utiliser avec un nouvel identifiant.

Les ennemis restent dépourvus de caractéristiques de personnage.

### Ordre des actions

Le fonctionnement du tour devient le suivant.

1. Le joueur termine son tour.
2. La main restante est défaussée.
3. Le moteur établit la liste des acteurs de gauche à droite.
4. Chaque acteur résout ses statuts et son action.
5. La position est sauvegardée après chaque acteur.
6. Les Contrats arrivés à échéance expirent.
7. Les effets de transition du joueur sont résolus.
8. L'énergie est renouvelée avec les éventuels crédits.
9. Les incantations sont résolues.
10. La nouvelle main est piochée.

Une arrivée en cours de phase attend la phase ennemie suivante.

La mort du joueur interrompt immédiatement les actions restantes.

### Intentions individuelles

Les intentions sont calculées en projetant les actions successives sur une copie de l'état.

Exemple vérifié dans le scénario à cinq ennemis :

| Position | Ennemi     | Intention initiale           |
| -------- | ---------- | ---------------------------- |
| 1        | Affaibli   | 4 dégâts                     |
| 2        | Marqueur   | Vulnérabilité pendant 1 tour |
| 3        | Guetteur   | 9 dégâts                     |
| 4        | Sentinelle | 5 armure                     |
| 5        | Affaibli   | 6 dégâts                     |

Le Guetteur possède une attaque de base à 6. La Vulnérabilité annoncée par le Marqueur porte sa prévision à 9.

Si le joueur élimine le Marqueur avant sa résolution, l'attaque annoncée du Guetteur revient immédiatement à 6. Celle du cinquième ennemi revient à 4.

L'armure et les PV temporaires disponibles sont consommés progressivement dans la prévision. Une même protection ne peut pas absorber plusieurs fois les mêmes points de dégâts.

Aucun total global de dégâts n'est affiché dans le combat multiple.

---

## 5. Interactions avec les trois classes

### Guerrier

- Attaques ciblées individuellement.
- Application des statuts à la cible sélectionnée.
- Bonus du Guerrier gobelin calculé selon les statuts de cette cible.
- Conservation des protections et passifs existants.

### Mage

Les incantations conservent l'identifiant de leur cible initiale.

| Situation à la résolution             | Comportement                             |
| ------------------------------------- | ---------------------------------------- |
| Cible toujours vivante                | Résolution normale                       |
| Cible morte et un seul survivant      | Redirection automatique                  |
| Cible morte et plusieurs survivants   | Choix manuel                             |
| Aucun ennemi naturel vivant           | Victoire immédiate                       |
| Nouvelle instance au même emplacement | Nouvelle identité, sans héritage du sort |

La sauvegarde pendant un choix de remplacement conserve la file d'incantations et la pioche restant à effectuer.

Une vérification supplémentaire avec deux Explosions simultanées confirme la conservation de leur ordre et l'absence de second paiement.

### Pilleur de tombes

Chaque ennemi possède son propre Contrat.

Le moteur vérifie désormais les interactions suivantes.

- Les Contrats expirent après la phase complète.
- Une mort par Poison peut honorer un Contrat.
- Le crédit d'énergie est conservé jusqu'au renouvellement.
- Plusieurs victimes d'une même vague peuvent verser plusieurs primes.
- Une invocation ne verse aucune prime.
- La disparition des invocations à la victoire ne produit aucune élimination supplémentaire.

### Attaques multiples et Feinte

Les fondations ont été testées avec des cartes de laboratoire.

| Cas                                        | Résultat obtenu                     |
| ------------------------------------------ | ----------------------------------- |
| Trois coups de 5 avec Feinte               | 8, 5, 5                             |
| Même série contre une cible à 7 PV         | 7 PV retirés, coups restants perdus |
| Deux cibles marquées à 5 PV                | 20 PO                               |
| Même situation avec le Nain                | 30 PO                               |
| Première vague sur deux cibles avec Feinte | 8 dégâts sur chacune                |
| Vagues suivantes                           | 5 dégâts sur chacune                |

Les attaques aléatoires disposent également d'un flux de ciblage déterministe indépendant.

Aucune nouvelle carte n'a été ajoutée aux decks de production.

---

## 6. Intégration artistique du Pilleur

La session Design avait déjà intégré le **Déterreur B** dans le projet avant mon intervention.

J'ai retrouvé les ressources suivantes.

- rogue.gd
- deterreur.png
- Les métadonnées `.import` et `.uid`.
- Le test dédié du personnage.

J'ai conservé cette intégration et raccordé la présentation des combats multiples à la vue existante.

Le personnage provisoire et son étiquette avaient déjà été retirés par Design.

### Contrôles réalisés

| Élément                        | Résultat |
| ------------------------------ | -------- |
| Cinq variantes raciales        | ✅        |
| Position des pieds             | ✅        |
| Prise de la pelle              | ✅        |
| Frappe à la dague              | ✅        |
| Disparition                    | ✅        |
| Changement de classe           | ✅        |
| Combat multiple et visée       | ✅        |
| Présence dans l'export Windows | ✅        |

Les sources graphiques de la session Design ont été préservées.

Les adversaires de laboratoire réutilisent volontairement la silhouette du Guetteur. Aucun nouveau personnage ennemi définitif n'a été créé.

---

## 7. Sauvegarde et reprise

Le format permanent du profil reste en **version 2**.

Les combats multiples utilisent une extension facultative dans la position active, identifiée par `formation`.

Elle conserve notamment :

- La composition initiale de la rencontre.
- Les identifiants et les emplacements.
- Les PV, armures et statuts individuels.
- La progression des actions.
- L'ordre des acteurs restant à résoudre.
- Les états aléatoires de ciblage.
- Les informations nécessaires au renouvellement du tour.

Les gestes de souris non confirmés restent transitoires.

### Vérification réelle entre deux processus Godot

J'ai effectué une fermeture complète après le deuxième acteur sur cinq, suivie d'une relance.

| Vérification                        | Résultat  |
| ----------------------------------- | --------- |
| Acteurs déjà résolus                | 1 et 2    |
| PV perdus avant fermeture           | 4         |
| Vulnérabilité active                | Oui       |
| Premier acteur après reprise        | 3         |
| PV perdus après la phase complète   | 19        |
| Nombre d'incarnations               | 1         |
| Comparaison avec la partie continue | Identique |

Le moteur ne rejoue ni les deux premières actions ni leurs effets.

Les quatre révisions historiques des catalogues restent disponibles.

---

## 8. Tests manuels recommandés

Utilise la **Cloche fendue** pour les parcours suivants.

### Test A — Visée et indépendance des ennemis

**Graine 9 · Pilleur gobelin · Cinq ennemis**

1. Lancer la partie avec `--test-profile --multi --enemies=5`.
2. Choisir le Pilleur.
3. Jouer Feinte.
4. Glisser Mort ou vif vers le cinquième ennemi.
5. Observer la flèche et les 8 dégâts annoncés.
6. Annuler avec Échap.
7. Vérifier que les trois énergies et Feinte sont conservées.
8. Recommencer et confirmer sur le cinquième ennemi.

Résultat attendu :

| Élément              | Valeur  |
| -------------------- | ------- |
| Premier Affaibli     | 18 PV   |
| Cinquième Affaibli   | 10 PV   |
| Contrat du premier   | Aucun   |
| Contrat du cinquième | 2 tours |
| Bourse               | 40 PO   |
| Énergie restante     | 2       |

Terminer ensuite le tour sans jouer d'autre carte. Le Pilleur doit perdre 19 PV.

### Test B — Redirection du Mage

**Graine 4 · Mage nain · Cinq ennemis**

1. Lancer Explosion arcanique sur le Marqueur, en deuxième position.
2. Jouer Parole interdite sur le même ennemi.
3. Jouer Projectile arcanique sur ce même ennemi.
4. Vérifier sa disparition.
5. Observer l'intention du Guetteur revenir de 9 à 6.
6. Terminer le tour.
7. Fermer le jeu lorsque le choix de remplacement apparaît.
8. Relancer avec les mêmes arguments.
9. Reprendre le combat.
10. Cliquer sur le Guetteur en troisième position.

Résultat attendu :

- Explosion inflige 16 dégâts.
- Le Guetteur conserve 22 PV.
- Le Mage dispose de ses 3 énergies.
- La nouvelle main contient 5 cartes.
- Aucun deuxième paiement de l'Explosion.

### Test C — Lisibilité maximale

**Graine 16 · Mage humain · Cinq ennemis**

Vérifier les huit cartes de départ, les cinq intentions, les survols et la fluidité des glissements.

C'est le scénario le plus chargé visuellement.

### Test D — Guerrier contre trois ennemis

**Graine 5 · Guerrier gobelin · Trois ennemis**

```
& $g -- --test-profile --multi
```

1. Jouer Coup d'épée sur le Guetteur central.
2. Vérifier que les deux autres adversaires restent intacts.
3. Essayer une attaque au clic puis par glissement.
4. Jouer une défense en la déposant sur le Guerrier.
5. Observer la résolution successive des trois adversaires.

### Test E — Reprise pendant la phase ennemie

**Graine 9 · Pilleur gobelin · Cinq ennemis**

Jouer Mort ou vif sur le cinquième adversaire, puis terminer le tour. Fermer le jeu après l'action du Marqueur.

À la reprise, le Guetteur doit être le prochain acteur.

---

## 9. Résultats des tests automatisés

### Suite métier

| Vérification                          | Résultat |
| ------------------------------------- | -------- |
| Import et démarrage Godot 4.8         | ✅        |
| 1 000 duels historiques               | ✅        |
| 30 traces détaillées                  | ✅        |
| 3 000 profils de base                 | ✅        |
| Catalogues et migrations              | ✅        |
| Cinq statuts                          | ✅        |
| Critiques, Pactes et Épuisement       | ✅        |
| Caractéristiques dynamiques           | ✅        |
| 100 départs Guerrier                  | ✅        |
| 100 départs Mage                      | ✅        |
| 300 départs Pilleur                   | ✅        |
| Groupes de un à cinq ennemis          | ✅        |
| Refus d'une sixième instance          | ✅        |
| Réutilisation d'un emplacement        | ✅        |
| Intentions interdépendantes           | ✅        |
| Statuts et vols indépendants          | ✅        |
| Impacts multiples et aléatoires       | ✅        |
| Primes simultanées                    | ✅        |
| Mort par Poison et crédit différé     | ✅        |
| Invocations et conditions de victoire | ✅        |
| Redirection des incantations          | ✅        |
| Reprise entre deux acteurs            | ✅        |
| Revanches et historique               | ✅        |
| Export du pack Windows                | ✅        |

Les 13 groupes historiques sont conservés. Un quatorzième groupe couvre les combats multiples.

### Contrôles en fenêtre

| Parcours              | 1280 × 720 | 1600 × 900 | 1920 × 1080 |
| --------------------- | ---------- | ---------- | ----------- |
| Sélection et passifs  | ✅          | ✅          | ✅           |
| Guerrier              | ✅          | ✅          | ✅           |
| Mage                  | ✅          | ✅          | ✅           |
| Pilleur               | ✅          | ✅          | ✅           |
| Combats multiples     | ✅          | ✅          | ✅           |
| Glisser-déposer       | ✅          | ✅          | ✅           |
| Annulations           | ✅          | ✅          | ✅           |
| Redirection des sorts | ✅          | ✅          | ✅           |

Les anciens scénarios `--statuses`, `--powers` et `--modifiers` ont également été relancés avec succès.

Les vérifications finales ont retourné un code de sortie 0, sans erreur Godot ni GDScript relevée.

---

## 10. Commandes pour reproduire les vérifications

### Suite principale

```
& $g --headless --quit

& $g --headless --script tests/check.gd
```

Le nouveau marqueur attendu est :

```
OK / Groupes 1–5, trois classes, intentions, vagues,
crédits, reprise par acteur et reciblage
```

### Contrôles graphiques du lot

```
& $g --fixed-fps 60 --script tests/multi_visuals.gd -- --test-profile
```

Cette commande joue automatiquement les parcours aux trois résolutions et produit les captures.

### Fermeture et reprise entre deux acteurs

```
$idTest = [DateTime]::UtcNow.Ticks

& $g --fixed-fps 60 --script tests/multi_visuals.gd -- --test-profile "--restart-id=$idTest" --pause-multi

& $g --fixed-fps 60 --script tests/multi_visuals.gd -- --test-profile "--restart-id=$idTest" --resume-multi
```

### Vérifications graphiques historiques

```
& $g --headless --script tests/test_rogue_actor.gd

& $g --headless --script tests/test_mage.gd

& $g --fixed-fps 60 --script tests/duel_visuals.gd -- --test-profile

& $g --fixed-fps 60 --script tests/mage_visuals.gd -- --test-profile

& $g --fixed-fps 60 --script tests/rogue_visuals.gd -- --test-profile
```

---

## 11. Fichiers et organisation technique

### Nouveaux composants

| Fichier                                                           | Responsabilité                                                    |
| ----------------------------------------------------------------- | ----------------------------------------------------------------- |
| formation.gd           | Instances, ordre, intentions et état sauvegardé                   |
| targeting.gd           | Gestes de ciblage, flèche et surbrillances                        |
| group_view\.gd       | Présentation de plusieurs adversaires à partir du dessin existant |
| intentions.gd         | Panneaux individuels, PV, statuts et infobulles                   |
| multi_checks.gd   | Tests métier du lot                                               |
| multi_visuals.gd | Tests graphiques, gestes et redémarrage                           |

Les six scripts possèdent leurs fichiers `.uid`.

### Composants existants adaptés

- `src/combat.gd`
- `src/card_catalog.gd`
- `src/profile_store.gd`
- `src/main.gd`
- `src/duel_stage.gd`
- `tests/check.gd`

### Documentation actualisée

- README.md
- ROADMAP.md
- PROGRESS.md
- COMBAT.md
- CARD_ENGINE.md
- STATUSES.md
- MODIFIERS.md
- MAGE.md
- PILLEUR.md

Le document source Veille-2b7.md est conservé intact.

---

## 12. État Git et travaux des autres sessions

L'état initial du dépôt comprenait déjà les modifications de la session Design concernant le Pilleur.

J'ai conservé ces travaux, notamment :

- `veille_visuals/battle_view.gd`
- `veille_visuals/rogue/`
- `tests/test_rogue_actor.gd`
- Les adaptations de `tests/rogue_visuals.gd`.
- Les entrées documentaires du Déterreur B.
- Le retrait de l'ancienne étiquette provisoire dans `duel_stage.gd`.

Le nouveau rendu multiple étend le script graphique existant dans un fichier séparé.

| Vérification Git                        | Résultat                                            |
| --------------------------------------- | --------------------------------------------------- |
| Branche                                 | `main`                                              |
| État initial                            | 2 commits d'avance sur la référence distante locale |
| Catalogues de production modifiés       | Aucun                                               |
| Fixtures historiques modifiées          | Aucune                                              |
| Ressources graphiques écrasées          | Aucune                                              |
| Générateur des personnages modifié      | Non                                                 |
| `git diff --check`                      | Réussi                                              |
| Fichiers indexés par cette intervention | Aucun                                               |

---

## 13. Décisions restant ouvertes

### Feinte et attaques de zone

La convention provisoire applique Feinte à chaque cible de la première vague.

Elle est implémentée et testée dans le moteur. Elle restera à confirmer avant l'introduction de véritables cartes de zone dans les decks.

### Présentation des adversaires

Les cinq personnages ennemis utilisent actuellement le Guetteur comme support graphique commun. Chaque modèle possède un nom et une intention distincts.

La création de silhouettes ennemies spécifiques pourra poursuivre ce travail lors des prochains lots artistiques.

### Équilibrage des groupes

Les valeurs des ennemis de laboratoire permettent de vérifier les mécanismes. Elles ne constituent pas un équilibrage validé du premier monde.

### Périmètre du lot 2b.8

La roadmap mentionnait auparavant les catalogues restants, tandis que la nouvelle annexe propose des comportements ennemis.

J'ai signalé cet arbitrage dans la documentation sans développer ces comportements.

Les intentions cachées, les phases avancées, la fuite, les nouveaux ennemis définitifs et la Garde du corps restent hors périmètre.

---

## Bilan

Veille dispose désormais des fondations nécessaires aux combats de groupe avec ses trois classes jouables.

| Fonctionnalité                                  | État |
| ----------------------------------------------- | ---- |
| Trois classes jouables                          | ✅    |
| Personnages graphiques dédiés aux trois classes | ✅    |
| Cinq variantes raciales par classe              | ✅    |
| Jusqu'à cinq adversaires                        | ✅    |
| Ciblage au clic                                 | ✅    |
| Glisser-déposer et flèche                       | ✅    |
| Intentions individuelles recalculées            | ✅    |
| Résolution de gauche à droite                   | ✅    |
| Sauvegarde entre deux acteurs                   | ✅    |
| Contrats et primes multiples                    | ✅    |
| Redirection des incantations                    | ✅    |
| Duel historique préservé                        | ✅    |

**Le lot 2b.7 est terminé et prêt pour ta validation.**

Aucun commit ni push effectué. Aucun développement du lot 2b.8 entrepris.
