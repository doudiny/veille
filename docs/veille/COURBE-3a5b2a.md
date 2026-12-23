# Abbaye · Progression des rencontres 3a.5b.2a

23 décembre 2026 · Godot 4.8 stable · Base `a56bb10` · [Sept décisions](DECISIONS.md#difficulté-progressive-3a5b2a--23-décembre-2026) · [Distribution validée](EXPLORATION.md#courbe-des-rencontres-3a5b2a) · [Commandes reproductibles](SIMULATION.md#progression-des-rencontres-3a5b2a)

**Entre les rangs 10 et 11, la hausse de perte moyenne en combat ordinaire passe de 8,88 à 2,37 PV chez le pilote intermédiaire.** La difficulté monte plus tôt et la traversée entière devient plus accessible sur ces graines. On compte 472 victoires au lieu de 453 sur 900 départs. Seul le Pilleur se situe dans la zone visée de 35 à 45 % par classe.

## Fréquences par emplacement

Les [tests de génération](../../tests/abbey_progression_checks.gd) comparent les cartes v6 et v7 sur les graines 1 à 1 000. Chaque emplacement éligible compte une fois, même si le pilote ne l’emprunte jamais. Le beffroi 8a est réservé. Les pourcentages attendus sont des probabilités de tirage et les fréquences observées varient avec les graines.

| Rang | Groupe suivi | Attendu | Observé | Fréquence |
| --- | --- | --- | --- | --- |
| 4 | Duo | 70 % | 2397 / 3413 | 70,2 % |
| 5 | Duo | 90 % | 2076 / 2296 | 90,4 % |
| 7 | Difficile | 40 % | 1030 / 2558 | 40,3 % |
| 8 | Difficile | 55 % | 3067 / 5694 | 53,9 % |
| 9 | Difficile | 70 % | 706 / 1000 | 70,6 % |
| 10 | Difficile | 85 % | 2256 / 2651 | 85,1 % |

Aucun emplacement ordinaire au rang 6 ni au rang 14. Le rang 11 ne propose ni La curée ni Les voix captives, y compris en variante. Les tirages principaux de ces deux groupes comptent respectivement 78 et 53 occurrences au rang 12, puis 54 et 65 au rang 13. Les rangs 12 et 13 conservent les tirages principaux de la v6.

Les liens, les catégories de salles, les trois premiers rangs, le beffroi, les élites, les événements et le boss sont identiques à ceux du témoin sur ces 1 000 cartes. La projection publique à l’entrée est identique sur les trois premières graines. Revue graphique statique, sans changement de vue ni capture en fenêtre.

## Variété et sauvegarde

La vérification propage sur chaque chemin les derniers groupes ordinaires possibles, avec les deux issues du beffroi et la voie secrète. Dès le rang 4, aucune répétition ne subsiste sur les 1 000 cartes contrôlées. Une élite ou un événement ne remet pas cette mémoire à zéro. À la génération, la seconde formation exclut la première tout en conservant sa catégorie et les poids relatifs des autres formations.

Sur la graine 10, trajet `1a → 2a → 3a → 4a → 5a → 6a → 7a → 8b → 9a → 10b`, le test rejoue la bifurcation après une élite. Le chenil du cloître aurait été répété. Les enfants de chœur le remplacent. La reprise donne le même combat et la même offre, interdit un double paiement et rejette une visite falsifiée. Ce scénario technique vérifie la persistance et ne contribue pas aux taux de victoire.

## Pertes par rang du pilote intermédiaire

Les combats et pertes de PV du tableau concernent les combats ordinaires empruntés, y compris le beffroi ordinaire. Calculer pour chacun les PV après soin d’entrée moins les PV avant soin de sortie. La dernière colonne comprend aussi les combats d’événement et les élites. Les repères ne sont jamais utilisés par le moteur.

| Rang | Combats v6 → v7 | PV perdus v6 | PV perdus v7 | Repère | Défaites ordinaires v6 → v7 | Toutes défaites v6 → v7 |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 900 → 900 | 0,67 | 0,67 | — | 0 → 0 | 0 → 0 |
| 2 | 894 → 894 | 0,64 | 0,64 | — | 0 → 0 | 0 → 0 |
| 3 | 259 → 259 | 2,76 | 2,76 | — | 0 → 0 | 0 → 0 |
| 4 | 837 → 837 | 2,81 | 3,79 | 4 | 0 → 0 | 0 → 0 |
| 5 | 397 → 404 | 3,07 | 4,73 | 5 | 0 → 0 | 1 → 0 |
| 6 | 0 → 0 | — | — | — | 0 → 0 | 3 → 4 |
| 7 | 550 → 541 | 6,12 | 6,31 | 7 | 1 → 2 | 1 → 3 |
| 8 | 869 → 858 | 6,56 | 7,05 | 7,5 | 1 → 4 | 2 → 5 |
| 9 | 305 → 284 | 6,80 | 8,80 | 8 | 1 → 3 | 3 → 4 |
| 10 | 355 → 340 | 6,26 | 9,23 | 9 | 0 → 1 | 4 → 5 |
| 11 | 877 → 868 | 15,14 | 11,60 | — | 49 → 16 | 51 → 16 |
| 12 | 41 → 36 | 14,90 | 10,89 | — | 4 → 0 | 10 → 8 |
| 13 | 276 → 306 | 12,38 | 13,04 | — | 10 → 12 | 10 → 12 |
| 14 | 0 → 0 | — | — | — | 0 → 0 | 2 → 4 |

La perte moyenne monte à chaque étape de combat ordinaire entre les rangs 4 et 11. Les rangs 7 et 8 sont un peu sous les estimations, le rang 9 au-dessus. Avant le rang 11, le nombre de morts toutes causes passe de 14 à 21. Au rang 11 il passe de 51 à 16. Le résultat du rang 12 est fragile avec seulement 36 combats ordinaires en v7.

## Traversées complètes

Chaque ligne compte 900 départs par version. Une répétition désigne une occurrence consécutive de la même formation parmi les combats ordinaires d’un parcours à partir du rang 4. Un parcours peut en contenir plusieurs.

| Profil | Répétitions | Rang 8 | Boss atteint | Victoires |
| --- | --- | --- | --- | --- |
| Débutant | 187 → 0 | 891 → 886 | 718 → 737 | 258 → 258 |
| Intermédiaire | 250 → 0 | 895 → 893 | 813 → 839 | 453 → 472 |
| Expérimenté | 239 → 0 | 898 → 898 | 851 → 867 | 537 → 571 |

Chaque groupe ci-dessous représente 300 paires. « Gagnées / perdues » compte les bascules d’une défaite en victoire puis d’une victoire en défaite. Les pourcentages sont les victoires par départ.

| Profil | Classe | Rang 8 | Boss atteint | Victoires | V7 par départ | Gagnées / perdues |
| --- | --- | --- | --- | --- | --- | --- |
| Débutant | Pilleur | 294 → 291 | 197 → 198 | 32 → 27 | 9,0 % | 13 / 18 |
| Débutant | Mage | 299 → 298 | 254 → 265 | 100 → 111 | 37,0 % | 51 / 40 |
| Débutant | Guerrier | 298 → 297 | 267 → 274 | 126 → 120 | 40,0 % | 40 / 46 |
| Intermédiaire | Pilleur | 298 → 295 | 262 → 268 | 110 → 120 | 40,0 % | 50 / 40 |
| Intermédiaire | Mage | 298 → 298 | 266 → 281 | 163 → 164 | 54,7 % | 55 / 54 |
| Intermédiaire | Guerrier | 299 → 300 | 285 → 290 | 180 → 188 | 62,7 % | 33 / 25 |
| Expérimenté | Pilleur | 298 → 298 | 281 → 282 | 130 → 153 | 51,0 % | 43 / 20 |
| Expérimenté | Mage | 300 → 300 | 280 → 290 | 194 → 202 | 67,3 % | 33 / 25 |
| Expérimenté | Guerrier | 300 → 300 | 290 → 295 | 213 → 216 | 72,0 % | 29 / 26 |

Le profil intermédiaire atteint le rang 8 dans 99,2 % des cas, le sommet dans 93,2 % et gagne 52,4 % des départs. Les victoires parmi les arrivées passent de 55,7 % à 56,3 %. L’augmentation des arrivées joue donc un rôle important dans le résultat. Les parties appariées peuvent suivre des chemins différents après les premiers combats modifiés. Cette expérience mesure les sept décisions ensemble. Elle n’isole pas l’effet propre de la variété, d’un duo ou d’une composition donnée.

## Élites et boss en v7

Sur les 900 départs intermédiaires, chaque fraction de boss compte les victoires du pilote parmi ses arrivées. Les élites sont facultatives et peuvent être rencontrées à différents rangs.

| Boss | Pilleur | Mage | Guerrier | Ensemble |
| --- | --- | --- | --- | --- |
| Abbé sans visage | 53/81 | 63/85 | 73/88 | 189/254 (74,4 %) |
| Grand Sonneur | 40/98 | 65/105 | 67/106 | 172/309 (55,7 %) |
| Veuve aux cent cierges | 27/89 | 36/91 | 48/96 | 111/276 (40,2 %) |

Les PV moyens d’entrée sont de 47,2 face à l’Abbé, 47,3 face au Grand Sonneur et 45,1 face à la Veuve. Les trois boss se jouent sur des graines différentes.

Le 23 décembre, relecture en mémoire des 254 combats contre l’Abbé avec une observation temporaire des actions du pilote et de la taille du registre. Les chemins, le nombre de décisions, les PV d’entrée et de sortie et les issues concordent avec le relevé v7. Dans 247 combats le registre ne dépasse jamais un exemplaire. Il atteint deux dans les sept autres, jamais trois. Lors des 252 transitions effectivement résolues, le registre est déjà vide 224 fois. Ces observations ne démontrent pas l’effet qu’aurait une modification du registre.

| Élite | Défaites du pilote / combats | PV nets perdus en moyenne en cas de victoire |
| --- | --- | --- |
| Dévoreur de noms | 0/60 | 7,0 |
| Prieur aux mains liées | 2/73 | 9,8 |
| Bourreau du cimetière | 1/72 | 10,5 |
| Jumeaux du dernier office | 11/87 | 20,1 |
| Matrone des fosses | 9/61 | 30,3 |

Ces chiffres mesurent les combats choisis et les stratégies du pilote. Avant un ajustement, vérifier avec des joueurs le ressenti du registre, les cibles choisies face à la Veuve et le coût des détours vers les élites. Aucune valeur de boss ni d’élite modifiée.

Voir le [réglage validé du registre](BESTIAIRE.md#registre-de-labbé--réglage-validé), les décisions pour la [Veuve](VEUVE-DECISIONS.md#cinq-décisions-validées) et le [Grand Sonneur](SONNEUR-DECISIONS.md#six-décisions-validées), puis [l’analyse des élites](ELITES-DECISIONS.md) sur les mêmes parcours v7.

## Reproduction et limites

- [Comparateur](compare_progression.mjs) sur les graines 1 à 300, trois classes, trois profils, Cloche fendue et récompenses de 3a.5a des deux côtés. Les 2 700 paires ont le même boss et les mêmes trois premières étapes. Aucun arrêt technique. Les graines communes ne constituent pas des échantillons indépendants entre classes et profils.
- Le témoin de [3a.5b.1](DIAGNOSTIC-3a5b1.md), sa relecture avant intégration et la campagne v6 avec le moteur révisé donnent les mêmes 2 700 résultats champ par champ. Un lanceur local temporaire répartit les appels indépendants à `run_one` sur cinq fils dans une seule instance de Godot. Les 27 cas séquentiels par version (graines 1 à 3) reproduisent ces parcours. Empreinte SHA-256 des paires triées par le comparateur, `e7140dd02dbe553f566435ceb74245a307b7237712a802cf86484cc9d08ad4a0`.
- Les chiffres décrivent les décisions simulées, avec leurs erreurs et leurs limites de lecture. Ils ne permettent pas de conclure que la cible humaine de 40 % est atteinte. Prochaine observation conseillée, comparer les détours pour se soigner avant le rang 11 et la difficulté perçue de l’arrivée au boss sur la [grille anonyme](SIMULATION.md#grille-anonyme-pour-les-parties-humaines). Aucune modification de puissance décidée dans cette recette.
