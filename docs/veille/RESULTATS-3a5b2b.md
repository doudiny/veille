# 3a.5b.2b · Traversées et combats à entrée identique

23 décembre 2026 · Copie de recette issue de `29a2be1`, témoin jouable `7789dde`. Godot 4.8 standard, profils isolés. [Décisions et périmètre](Veille-3a5b2b.md) · [Diagnostic initial](PILLEUR-COMBATS.md).

Le Pilleur intermédiaire termine 263 traversées sur 600 en v8 avec les décisions d’essai, soit 43,8 %. Le repère de 40 % vise une personne ayant déjà joué une dizaine de parties. Les résultats du Mage et du Guerrier restent élevés. Ces données décrivent le simulateur. Elles ne suffisent pas pour modifier les classes.

## Traversées complètes

Intermédiaire, Cloche fendue, récompenses spéciales, graines 1 à 600 par classe. Chaque colonne de victoires compte tous les départs. Les autres indicateurs concernent la v8 avec le nouveau pilote. Une finale longue atteint le septième tour, quelle que soit son issue. La durée est calculée en tours et moyennée sur toutes les finales atteintes.

| Classe | v7 classique | v7 nouveau | v8 classique | v8 nouveau | Taux | Rang 8 | Rang 15 | Victoires au boss | Finales longues gagnées | Tours |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Pilleur | 251 | 282 | 238 | 263 | 43,8 % | 597 | 544 | 48,3 % | 262/521 | 10,74 |
| Mage | 348 | 388 | 333 | 374 | 62,3 % | 597 | 562 | 66,5 % | 307/422 | 7,78 |
| Guerrier | 380 | 412 | 365 | 405 | 67,5 % | 600 | 581 | 69,7 % | 394/554 | 10,30 |

Les intervalles de Wilson à 95 % sur les 600 graines sont de 39,9 à 47,8 % pour le Pilleur, de 58,4 à 66,1 % pour le Mage et de 63,7 à 71,1 % pour le Guerrier. Ils donnent un ordre de grandeur de l’incertitude d’échantillonnage du simulateur. Le partage des graines entre variantes et entre classes interdit de traiter les colonnes comme des séries indépendantes.

À pilote identique, les nouvelles règles retirent 19 victoires au Pilleur avec le pilote d’essai, 13 avec le témoin. À règles v8 identiques, les décisions d’essai lui apportent 25 victoires. Les résultats de la traversée comprennent aussi les changements de trajet, d’achat et de récompense. Une partie qui se termine tôt ne rencontre pas les adversaires suivants.

### Règles v8, pilote classique puis nouveau

Chaque cellule compare les deux campagnes complètes. Les arrivées diffèrent. Les PV sont ceux du boss, en moyenne à la fin du troisième tour observé pour l’Abbé et lors de la résolution du Dernier deuil pour la Veuve. Le passage des 95 PV du Sonneur est mesuré à la dernière observation du tour 5, parmi les combats qui y parviennent. « Glas » compte les combats où le Dernier glas a été exécuté au moins une fois.

| Classe | Abbé gagnés | PV tour 3 | Sonneur gagnés | ≤ 95 PV au tour 5 | Glas | Veuve gagnés | PV au Deuil | Deuils |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Pilleur | 101/184 → 101/182 | 126,0 → 126,8 | 80/192 → 88/196 | 41/192 → 51/196 | 138 → 132 | 57/169 → 74/166 | 118,8 → 103,6 | 165 → 161 |
| Mage | 130/188 → 130/186 | 103,6 → 103,5 | 132/201 → 142/204 | 146/201 → 153/202 | 42 → 40 | 71/172 → 102/172 | 101,4 → 89,6 | 170 → 168 |
| Guerrier | 137/193 → 146/196 | 115,5 → 116,6 | 137/202 → 146/206 | 73/202 → 77/206 | 153 → 149 | 91/183 → 113/179 | 107,8 → 97,7 | 181 → 177 |

Le Pilleur passe de 57 à 74 victoires sur la Veuve et de 80 à 88 sur le Sonneur. Face à l’Abbé, il reste à 101 victoires et son ouverture ne progresse pas. Les essais combinent plusieurs comportements. Ces chiffres ne permettent pas d’attribuer à une seule décision chaque victoire supplémentaire.

### Même pilote d’essai, v7 puis v8

Les PV nets perdus incluent les soins. Les petits écarts sur les combats inchangés sont possibles car les parties divergent avant d’y entrer.

| Élite | Victoires v7 | PV perdus v7 | Victoires v8 | PV perdus v8 |
|---|---:|---:|---:|---:|
| Bourreau | 156/158 | 9,35 | 156/158 | 9,35 |
| Prieur | 133/135 | 7,61 | 134/135 | 7,62 |
| Jumeaux | 139/150 | 17,15 | 138/151 | 17,54 |
| Matrone | 118/135 | 28,77 | 123/135 | 26,68 |
| Dévoreur | 141/141 | 6,89 | 140/141 | 7,36 |

### Graines de contrôle 601 à 700

Victoires sur 100 départs par groupe, v8 et pilote d’essai. Aucune retouche après lecture des résultats. Les 100 graines sont communes aux neuf groupes. Le Guerrier expérimenté obtient ici moins de victoires que l’intermédiaire. Ce petit échantillon ne permet pas de garantir un classement des profils.

| Classe | Débutant | Intermédiaire | Expérimenté |
|---|---:|---:|---:|
| Pilleur | 14 | 42 | 57 |
| Mage | 42 | 63 | 67 |
| Guerrier | 45 | 76 | 73 |

## Comparaisons à entrée identique

Trois classes et trois profils, graines 1 à 300. Sélection des 1 184 parcours v7 qui comprennent au moins un des quatre combats modifiés. Reproduction du trajet, des décisions comptées, des PV et de l’issue du témoin. Les 1 340 combats retenus sont rejoués depuis le même état initial, avec le même deck et le même état du pilote classique. Les variantes n’influencent pas le reste du parcours.

### Abbé sans visage

739 entrées par variante. « Pic » mesure le maximum moyen de cartes simultanément retenues. L’armure est relevée à la déchirure, uniquement sur les transitions exécutées, zéros compris.

| Variante | Victoires | PV nets perdus | Pic | Déchirures | Avec armure | Armure moyenne |
|---|---:|---:|---:|---:|---:|---:|
| Témoin v7 | 523 | 33,69 | 1,04 | 732 | 0 | 0,00 |
| Deux effacements | 510 | 34,05 | 2,14 | 731 | 0 | 0,00 |
| Restitution à 35 | 520 | 34,00 | 1,08 | 733 | 0 | 0,00 |
| Armure seule | 519 | 33,80 | 1,04 | 732 | 96 | 0,80 |
| Cumul v8 | 472 | 35,58 | 2,22 | 729 | 570 | 6,47 |

Les effets se renforcent ensemble. Avec l’armure seule, 96 transitions sur 732 donnent de l’armure. Avec les trois changements, 570 sur 729 en donnent. Le cumul enlève 51 victoires contre 13, 3 et 4 pour les changements isolés.

### Dévoreur de noms

188 entrées. Chaque flèche va de la v7 à la v8. La durée moyenne compte les tours qui commencent avec au moins un vol actif. Les cumuls comptent les combats avec deux vols simultanés. Les retours comptent les vols restitués par seuil pendant les actions, hors fin du combat et restitution automatique. T5 compte les frappes de restitution réellement exécutées au tour 5. Les PV perdus sont nets et moyens.

| Classe | Profil | N | Tours sous vol | Cumuls | Retours | T5 | PV perdus | Défaites |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| Pilleur | Débutant | 18 | 3,72 → 4,44 | 2 → 6 | 27 → 22 | 11 → 13 | 11,28 → 12,39 | 1 → 0 |
| Pilleur | Intermédiaire | 16 | 2,31 → 3,06 | 0 → 3 | 27 → 20 | 5 → 5 | 5,25 → 5,81 | 0 → 0 |
| Pilleur | Expérimenté | 14 | 2,29 → 3,07 | 1 → 2 | 23 → 17 | 3 → 2 | 5,71 → 5,79 | 0 → 0 |
| Mage | Débutant | 35 | 1,51 → 2,34 | 0 → 0 | 49 → 37 | 4 → 4 | 7,00 → 6,97 | 0 → 0 |
| Mage | Intermédiaire | 24 | 1,33 → 1,71 | 0 → 0 | 28 → 23 | 0 → 0 | 7,00 → 6,50 | 0 → 0 |
| Mage | Expérimenté | 16 | 1,63 → 2,00 | 1 → 1 | 19 → 17 | 2 → 2 | 9,31 → 9,38 | 0 → 0 |
| Guerrier | Débutant | 28 | 2,29 → 2,96 | 0 → 0 | 45 → 32 | 5 → 9 | 8,32 → 9,46 | 0 → 0 |
| Guerrier | Intermédiaire | 20 | 2,20 → 3,15 | 0 → 0 | 30 → 21 | 6 → 8 | 8,55 → 9,50 | 0 → 0 |
| Guerrier | Expérimenté | 17 | 2,76 → 3,35 | 1 → 2 | 26 → 19 | 9 → 10 | 8,18 → 8,94 | 0 → 0 |

Un contrôle complémentaire sur la graine 16 a reproduit puis vérifié la correction de l’aperçu du prochain vol. À 24 PV retirés, 1 point de poison infligé par le joueur suffit à rendre la Force avant le prochain vol, sauf si l’armure l’absorbe. La correction concerne uniquement la prévision v8. Les campagnes précèdent cette correction d’affichage, sans changement de résolution ou des critères de choix du pilote.

Le vol dure plus longtemps, de 2,14 à 2,82 tours en moyenne. La perte nette passe de 7,83 à 8,27 PV. Une seule défaite en v7 et aucune en v8 sur ces entrées. Ce relevé mesure mieux l’exposition au vol que le risque de mourir.

### Jumeaux et Matrone

Sur 230 rencontres des Jumeaux, 184 victoires dans les deux variantes et 21,83 puis 22,06 PV nets perdus. Sur 183 rencontres de la Matrone, 140 puis 153 victoires et 31,92 puis 29,05 PV nets perdus. Les conseils de ciblage restent absents. L’observation en combat révèle les réactions de la Matrone.

## Reproduction

```sh
godot --headless --script tests/behavior_sim.gd -- 600 1 intermediate all runs 7 special classic
godot --headless --script tests/behavior_sim.gd -- 600 1 intermediate all runs 7 special modern
godot --headless --script tests/behavior_sim.gd -- 600 1 intermediate all runs 8 special classic
godot --headless --script tests/behavior_sim.gd -- 600 1 intermediate all runs 8 special modern
godot --headless --script tests/behavior_sim.gd -- 100 601 all all runs 8 special modern
```

Les commandes ci-dessus reproduisent les traversées. Les mesures de tour et les comparaisons isolées utilisent des sondes locales supplémentaires qui appellent le même moteur et le même pilote. Traces conservées hors du dépôt sous `../Veille-worktrees/`.

- `diagnostic-elites-7789dde/pilleur-combats-v7.log` fournit les 1 800 témoins. `3a5b2b-finales/v7-moderne`, `v8-classique` et `v8-moderne` contiennent les trois autres campagnes et leurs sondes. La dernière inclut les 900 contrôles.
- `3a5b2b-finales/isoles.gd` utilise `3a5b2a-progression/nouveau-v7.log` et 1 184 comme nombre de parcours. Les variantes modifient uniquement les champs étudiés sur une copie du combat.
- `3a5b2b-finales/frequences.gd` vérifie les tendances sur 10 000 graines, en simulant la situation au tour 4. Priorité à l’Enfant sur 1 480, 3 466 et 6 529 graines. Reconnaissance de l’interruption pour l’intermédiaire sur 4 918. Détection de paires sur 2 581, 5 997 et 8 938. Priorité au Raturier sur 5 011. Pour la Matrone, 5 036, 3 438 et 1 526 selon la répartition validée. Ces compteurs mesurent la stratégie tirée, même si la main ne permet pas de la jouer.

Le pilote évalue les paires immédiates contre une seule cible en vie. Il écarte notamment les dégâts différés, choix multiples, sacrifices, paiements supplémentaires et bonus temporaires qu’il ne peut pas garantir. Il réévalue la main après le premier coup et peut se tromper. Il ne consulte pas les tirages futurs. Comparer ses priorités à celles de joueurs avant de retoucher les profils ou la difficulté.
