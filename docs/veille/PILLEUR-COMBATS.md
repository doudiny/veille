# Veille · Le Pilleur dans les combats longs

23 décembre 2026 · Diagnostic avec QA sur `main` à `7789dde` · Carte v7 · Pilote intermédiaire

**Le Pilleur gagne 257 des 258 combats ordinaires qui atteignent le septième tour. Ses difficultés se concentrent dans les finales.** Face à la Veuve, une meilleure priorité de cible rallonge le combat et double les victoires. Face au Grand Sonneur, l’écart de dégâts avec le Mage apparaît dès les premiers tours. Le pilote manque aussi quelques occasions de finir la partie avec deux attaques.

## Où se perdent les parties

600 départs par classe, trois classes, graines 1 à 600. La carte, les règles et les parcours témoins sont ceux de la [campagne v7](COURBE-3a5b2a.md). Le seuil du septième tour sert à décrire les combats qui durent, sans modifier le jeu. Pour éviter d’écarter les décès rapides, les comparaisons de stratégie portent sur toutes les arrivées au boss.

| Pilleur · victoires par type de combat | Toutes durées | Tour 7 atteint |
| --- | ---: | ---: |
| Combats ordinaires | 4 254/4 287 | 257/258 |
| Combats d’événement | 162/162 | 10/10 |
| Élites | 204/229 | 38/45 |
| Boss | 251/542 | 246/509 |

Avec un seuil au tour 8, le Pilleur gagne encore 82/83 combats ordinaires et 240/470 finales. Les victoires ordinaires de sept tours ou plus lui coûtent 14,17 PV nets en moyenne. Les sept défaites longues contre des élites se répartissent entre la Matrone (quatre) et les Jumeaux (trois). Les changements validés de ces deux rencontres restent à tester.

Parmi les 263 défaites en finale à partir du septième tour, le boss termine à 10 PV ou moins dans 34 cas, entre 11 et 25 dans 67 cas et au-dessus de 25 dans 162 cas. Le retard dépasse souvent la portée d’une dernière frappe.

| Pilote intermédiaire | Boss atteint | Mondes gagnés | PV moyens à l’entrée du boss | Tours moyens de finale |
| --- | ---: | ---: | ---: | ---: |
| Pilleur | 542/600 | 251/600 (41,8 %) | 43,07 | 10,31 |
| Mage | 561/600 | 348/600 (58,0 %) | 43,23 | 7,65 |
| Guerrier | 576/600 | 380/600 (63,3 %) | 53,16 | 10,05 |

Sur les 493 graines où les trois classes atteignent la finale, les victoires restent respectivement à 226, 300 et 324. Le Guerrier dispose d’environ 10 PV de plus pour une durée moyenne voisine de celle du Pilleur. Le Mage arrive avec une réserve comparable et conclut plus vite. Les classes peuvent avoir suivi des itinéraires différents. L’objectif de 40 % désigne la traversée entière par un joueur ayant environ dix parties d’expérience. Il ne fixe aucun quota par adversaire.

## Trois finales, trois difficultés

### Grand Sonneur

Sur les 175 graines où les trois classes l’affrontent, tous ces combats atteignent le tour 5. Les valeurs sont relevées à l’issue des cinq premiers tours, avant que la durée des combats ne sélectionne les seuls survivants tardifs.

| Classe | Cartes jouées | PV restants du boss | Boss à 95 PV ou moins | PV restants du héros |
| --- | ---: | ---: | ---: | ---: |
| Pilleur | 13,12 | 109,41 | 38/175 | 33,22 |
| Mage | 13,26 | 77,30 | 126/175 | 28,43 |
| Guerrier | 10,74 | 102,78 | 59/175 | 40,43 |

À 95 PV ou moins, la transition remplace l’action et dissipe la Résonance. Le Pilleur conserve plus de PV que le Mage au cinquième tour mais laisse au boss environ 32 PV de plus, pour presque autant de cartes jouées. Le type de carte, les temporisations, l’armure et le moment de la transition comptent.

Sur les 192 arrivées du Pilleur, 138 combats voient au moins un Dernier glas résolu. Cette attaque tue le Pilleur 55 fois. Dans ces 55 cas, le boss conserve en moyenne 25,98 PV, huit fois seulement 10 PV ou moins. QA a vérifié dans le [premier diagnostic](SONNEUR-DECISIONS.md) que, sur les 33 morts au Dernier glas des graines 1 à 300, passer sans jouer aurait aussi été mortel dans 24 cas selon l’aperçu. Les deux exceptions validées pour le pilote donnent 84 victoires au lieu de 79 sur les 192 arrivées. Elles provoquent sept gains et deux revers.

### Abbé sans visage

Le Pilleur gagne 114/182 combats. Sur 163 graines communes, après trois tours, il reste 125,61 PV à l’Abbé face au Pilleur, 102,23 face au Mage et 115,63 face au Guerrier. Sur les 75 graines communes de la première série, QA compte 58 Corrections au tour 4 face au Pilleur contre 32 face au Mage. L’action donne 8 d’armure et applique un tour de Faiblesse. Sur les 81 arrivées du Pilleur de cette première série, 27 des 28 défaites surviennent en seconde phase. Ce constat porte sur le [registre actuel](BESTIAIRE.md#registre-de-labbé--réglage-validé). Refaire la mesure avec le futur réglage du registre.

### Veuve aux cent cierges

Le [ciblage des cierges](VEUVE-DECISIONS.md) explique le plus grand écart. Le pilote poursuit généralement les cibles fragiles. Chaque destruction apporte de la Rage à la Veuve, et la disparition du dernier cierge déclenche sa transition. Les cierges ne donnent aucun cadavre. Viser systématiquement l’Enfant puis la Veuve fait passer les victoires du Pilleur de **58 à 118 sur 168** et la durée moyenne de **9,45 à 12,75 tours**. Les deux séries évoluent de 27 à 59 sur 89, puis de 31 à 59 sur 79. Cette tactique perd aussi deux combats remportés par le témoin.

**Graine 14.** Avec 46 PV à l’entrée, le pilote livré meurt au tour 9 en laissant 67 PV à la Veuve. Avec l’Enfant puis la Veuve comme priorités, il gagne au tour 18 avec 3 PV.

## Décisions du pilote

Chaque variante repart de la même entrée en finale, avec les mêmes cartes, ressources et états aléatoires. Les 58 défaites avant le boss restent incluses dans les 600 départs. La colonne des bascules indique les défaites devenues victoires, puis les victoires devenues défaites.

| Variante isolée | Mondes gagnés sur 600 | Gains / pertes |
| --- | ---: | ---: |
| Pilote livré | 251 | — |
| Ignorer le Pacte qui ne verse son or qu’à la victoire | 251 | 5 / 5 |
| Ignorer aussi, hors Veuve, le Pacte de pioche et de blocage au décès sous Contrat | 254 | 14 / 11 |
| Priorité à Fouiller si le pilote repère un besoin de corps et assez d’énergie | 244 | 10 / 17 |
| Favoriser l’attaque chaque fois que la pression paraît supportable | 155 | 24 / 120 |
| Même prise de risque limitée à une cible à 25 PV et armure cumulés ou moins | 245 | 14 / 20 |
| Compter l’armure détruite pour reconnaître une frappe mortelle | 251 | 0 / 0 |
| Repérer deux attaques abordables qui semblent suffire | 260 | 9 / 0 |
| Deux exceptions du Sonneur et priorité systématique à l’Enfant puis à la Veuve | 316 | 69 / 4 |
| Même variante de boss et détection de deux attaques | 322 | 75 / 4 |

La priorité au ciblage de l’Enfant est volontairement systématique pour isoler son influence. Le résultat à 322/600 ne représente pas la cible du pilote intermédiaire. Les gains ne s’additionnent pas. Les essais ne justifient pas de systématiser la fouille, de supprimer les défenses ou d’interdire les dépenses de préparation. Dans 132 finales, au moins une main de début de tour présente une consommation obligatoire sans corps. Le pilote fouille dans 37 finales. Cette différence seule ne mesure pas une occasion manquée.

### Un coup décisif en deux attaques

Le [pilote livré](../../src/behavior_combat.gd) donne une forte priorité à une frappe qui semble suffisante à elle seule. L’essai examine aussi deux exemplaires distincts contre un seul ennemi vivant. Il vérifie les dégâts immédiats affichés, l’armure, le coût cumulé et l’absence de bonus de prochaine attaque en attente. Il favorise la première attaque puis réévalue la situation. La somme de deux aperçus peut compter deux fois une réduction ou un effet temporaire. Cette méthode n’offre donc aucune garantie générale.

Les 89 déclenchements en finale permettent de gagner dans le tour. Dans 30 cas, le témoin joue déjà les mêmes cartes dans le même ordre. Dans 37 autres, il gagne au même tour avec des choix différents. La variante gagne un tour dans 13 combats. Elle transforme neuf défaites en victoires entre les tours 9 et 18, quatre contre le Grand Sonneur, trois contre la Veuve et deux contre l’Abbé. Limiter ce repérage aux tours 7 et suivants donne les mêmes issues sur cette série.

**Graine 96, Grand Sonneur, tour 18.** Le Pilleur a 4 PV et le boss 10 sans armure. Le pilote dépense deux énergies en défense et une en attaque. Avec 11 d’armure, il meurt sous la Volée de bronze en laissant 4 PV au boss. Deux attaques à 1 énergie chacune suffisent à gagner avant la Volée, avec les 4 PV restants.

## Cinq décisions validées

Le 23 décembre 2026, le joueur retient ces décisions pour [3a.5b.2b](Veille-3a5b2b.md).

1. Conserver les statistiques et le catalogue du Pilleur.
2. Pour les trois classes, tester la reconnaissance d’une fin de combat en deux attaques immédiates avec 25 % de chances chez le débutant, 60 % chez l’intermédiaire et 90 % chez l’expérimenté. Ne pas consulter les tirages futurs.
3. Conserver les priorités de défense et de fouille. Les restrictions systématiques et la prise de risque offensive généralisée n’ont pas amélioré la traversée.
4. Appliquer les décisions propres aux boss et aux élites. Laisser au pilote ses erreurs de jugement et au joueur la découverte des réactions de la Matrone.
5. Réévaluer les trois classes après les modifications. Mesurer notamment les trois premiers tours contre l’Abbé, le passage des 95 PV contre le Grand Sonneur et les transitions de la Veuve. Suivre le Mage et le Guerrier, au-dessus de l’objectif indicatif de 40 %. Confronter aux parties humaines avant tout changement de classe.

## Reproduction et limites

Godot 4.8 standard, assertions actives, profils isolés en mémoire, carte v7, Cloche fendue, récompenses spéciales. Depuis la racine, ces commandes reproduisent les parcours témoins et les deux exemples.

```sh
godot --headless --script tests/behavior_sim.gd -- 600 1 intermediate all runs 7 special
godot --headless --script tests/behavior_sim.gd -- 1 14 intermediate rogue trace 7 special
godot --headless --script tests/behavior_sim.gd -- 1 96 intermediate rogue trace 7 special
```

Mesures locales hors du jeu, dans `../Veille-worktrees/diagnostic-elites-7789dde/`. Les scripts prennent le journal de référence `../Veille-worktrees/3a5b2a-progression/nouveau-v7.log` et le nombre de parcours. Les graines 1 à 300 reprennent la campagne v7, celles de 301 à 600 sont générées directement.

- `pilleur-combats-v7.gd` avec 1 800 parcours. Comparer le témoin à chaque décision et tester les priorités de ressources, de pression et d’attaques en paire.
- `pilleur-decisions-v7.gd` avec 600 parcours. Reprendre le Pilleur seul, vérifier les paires et les corrections de lecture des boss séparément, puis ensemble.

QA a contrôlé les 600 parcours témoins entre les deux relevés, les traces des 542 finales, les résultats des paires et la concordance des premières 300 graines avec les études antérieures. Les victoires passent de 120 à 125 puis de 131 à 135 avec les paires seules. Avec les priorités de boss seules, elles passent à 155 puis 161. Les deux essais combinés donnent 159 puis 163. Les classes partagent des graines. Ce diagnostic ne mesure aucune partie humaine et n’intègre pas les réglages validés encore en attente de développement.
