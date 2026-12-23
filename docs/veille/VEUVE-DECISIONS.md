# Veille · Les décisions du pilote face à la Veuve aux cent cierges

23 décembre 2026 · Analyse avec QA · Règles v7 inchangées

**Le pilote intermédiaire décide presque toujours de détruire les trois cierges.** Il gagne 111 des 276 combats. En lui faisant privilégier la Veuve dès qu’il peut choisir sa cible, il gagne 204 de ces mêmes combats. En lui faisant viser l’Enfant puis la Veuve, il en gagne 202. Ce résultat invite à vérifier comment les joueurs comprennent le combat avant d’en modifier la difficulté.

## Pourquoi il détruit les cierges

1. Le [pilote](../../src/behavior_combat.gd) choisit une cible **avant** de comparer les cartes de sa main. L’intermédiaire cherche le plus petit total de PV et d’armure. Chaque cierge a 14 PV. En cas d’égalité, le premier dans la formation l’emporte. Le Père précède la Mère et l’Enfant.
2. Une attaque immédiate dont les dégâts minimaux garantissent l’élimination de la cible gagne 500 points de priorité. Les attaques de zone sont valorisées en multipliant les dégâts par le nombre de cibles vivantes. Le calcul ignore le coût futur de la Rage et de la transition anticipée.
3. Le Père donne 6 armure à la Veuve chaque tour, la Mère lui rend 4 PV et l’Enfant frappe à 4. Détruire un cierge retire cette menace, mais ajoute 1 Rage à la prochaine sélection d’intention de la Veuve. Détruire le dernier déclenche **Le dernier deuil** même au-dessus de 60 PV. À 60 PV ou moins, elle peut aussi absorber les survivants et regagner 8 PV par cierge absorbé, sans Rage supplémentaire.

Sur **1 286 choix explicites** alors qu’au moins un cierge est vivant, dont 33 redirections, le pilote cible 453 fois le Père, 410 fois la Mère, 423 fois l’Enfant et **jamais la Veuve**. Dans les 270 combats avec une cible explicite à ce stade, il commence toujours par le Père. Dans 244 de ces combats, il suit l’ordre Père, Mère, Enfant. Dans les six combats sans ciblage individuel, les trois cierges disparaissent dès le tour 2. Une cible explicite peut aussi recevoir un effet sans dégâts.

Le pilote détruit tous les cierges dans **273 combats sur 276**. Il perd les trois autres avant la transition. Sur les 273 transitions, 271 ont lieu au-dessus de 60 PV et 202 à 100 PV ou plus. La Veuve entre donc très souvent dans la seconde phase avec beaucoup de vie et 3 Rage. **Mains des disparus** passe alors de 3 × 4 à 3 × 7, soit **21 dégâts au lieu de 12** avant les autres modificateurs et l’armure.

## Ce que change la cible

Chaque ligne repart des 276 mêmes arrivées intermédiaires. Les gains et pertes comptent les défaites du témoin devenues victoires et les victoires devenues défaites. « Puis pilote » rend la main au calcul habituel une fois la première cible éliminée.

| Priorité testée | Victoires | Taux | Gains / pertes | Trois cierges détruits |
| --- | ---: | ---: | ---: | ---: |
| Pilote actuel | 111 | 40,2 % | — | 273 |
| Pilote actuel sans les 500 points sur les cierges | 119 | 43,1 % | 21 / 13 | 271 |
| Enfant puis pilote | 134 | 48,6 % | 30 / 7 | 273 |
| Père puis Mère puis Veuve | 164 | 59,4 % | 57 / 4 | 79 |
| Mère puis Veuve | 176 | 63,8 % | 68 / 3 | 87 |
| Père puis Veuve | 184 | 66,7 % | 75 / 2 | 83 |
| Enfant puis Veuve | 202 | 73,2 % | 94 / 3 | 112 |
| Veuve directement | 204 | 73,9 % | 98 / 5 | 95 |

Changer uniquement la prime d’élimination rapporte huit victoires nettes. Commencer par l’Enfant aide davantage, mais le pilote revient immédiatement aux autres cierges. **Le choix déterminant est de revenir sur la Veuve alors qu’il reste des cierges.** Les deux meilleures priorités gagnent toutes les deux 183 combats et en perdent toutes les deux 53. Sur les 40 combats qui les départagent, 21 sont gagnés uniquement en visant la Veuve directement et 19 uniquement en visant l’Enfant d’abord. Deux victoires d’écart ne suffisent pas pour imposer un ordre unique.

| Priorité | Transitions résolues | Tour moyen | PV moyens avant le soin | Soin moyen | PV moyens après le soin |
| --- | ---: | ---: | ---: | ---: | ---: |
| Pilote actuel | 273 | 3,8 | 109,7 | 0 | 109,7 |
| Veuve directement | 260 | 5,8 | 59,2 | 15,0 | 74,2 |
| Enfant puis Veuve | 267 | 6,7 | 63,8 | 9,3 | 73,1 |

Les moyennes portent sur les transitions effectivement résolues et sont arrondies séparément. Accepter le soin peut donc laisser moins de PV à combattre en phase 2. La contrepartie est tangible. Sur l’ensemble des 276 combats, l’Enfant retire en moyenne 9,3 PV si le pilote privilégie la Veuve, contre 0,7 en le visant d’abord et 5,6 avec le pilote actuel.

## Selon le personnage et l’expérience

| Classe intermédiaire | Arrivées | PV moyens à l’entrée | Victoires du pilote | Veuve | Enfant puis Veuve |
| --- | ---: | ---: | ---: | ---: | ---: |
| Guerrier | 96 | 51,2 | 48 | 74 | 71 |
| Mage | 91 | 41,7 | 36 | 75 | 72 |
| Pilleur de tombes | 89 | 42,0 | 27 | 55 | 59 |

Sur les 83 graines où les trois classes atteignent la Veuve, le Pilleur gagne 25 combats avec le pilote actuel, 51 en visant la Veuve et 53 en commençant par l’Enfant puis en visant la Veuve. Les mêmes priorités donnent 32, 67 et 65 victoires au Mage et 41, 62 et 59 au Guerrier. Le ciblage explique une partie des défaites du Pilleur. Les decks, les ressources d’entrée et les effets de zone diffèrent entre classes.

| Profil, toutes classes | Pilote actuel | Veuve | Enfant puis Veuve |
| --- | ---: | ---: | ---: |
| Débutant | 52/240 | 124/240 | 125/239 |
| Intermédiaire | 111/276 | 204/276 | 202/276 |
| Expérimenté | 156/281 | 217/281 | 224/281 |

Le profil expérimenté commence par l’Enfant dans 256 combats, mais détruit les trois cierges dans 279 combats sur 281. Son attention à la menace immédiate ne suffit donc pas à lui faire préserver des cierges.

QA a contrôlé les 797 arrivées uniques et la concordance des témoins avec la v7. Sur 6 376 essais, un seul a atteint la limite de 50 tours, avec le Pilleur débutant, graine 103, Enfant puis Veuve. Il restait 22 PV au héros et 101 à la Veuve. Cet essai est exclu du dénominateur de sa seule variante. Tous les essais intermédiaires ont abouti.

## Un combat en détail

Pilleur de tombes intermédiaire, graine 20, 43 PV à l’entrée. Les trois essais utilisent le même deck de 20 cartes.

| Priorité | Dernier deuil | PV de la Veuve après le soin | Rage pour la suite | Issue |
| --- | --- | ---: | ---: | --- |
| Pilote actuel | Tour 4, trois cierges détruits | 130 + 0 = 130 | 3 | Défaite au tour 9, il lui reste 44 PV |
| Veuve | Tour 7, trois absorbés | 57 + 24 = 81 | 0 | Victoire au tour 11, 11 PV restants |
| Enfant puis Veuve | Tour 10, deux absorbés | 45 + 16 = 61 | 1 | Victoire au tour 12, 24 PV restants |

Dans le premier essai, le pilote vise deux fois le Père, deux fois la Mère puis l’Enfant. Il subit 8 PV de dégâts de l’Enfant. Dans le deuxième, il en subit 13 et gagne quand même. Dans le troisième, il détruit l’Enfant dès le tour 2 et évite toutes ses frappes. Laisser les parents en vie rallonge ici le combat.

**La graine 54 montre le risque inverse.** Le Pilleur intermédiaire arrive avec 48 PV. Le pilote actuel gagne avec 17 PV. En visant directement la Veuve, il perd 16 PV à cause de l’Enfant et meurt alors que la Veuve n’a plus que 2 PV. En ciblant l’Enfant puis la Veuve, il gagne avec 9 PV.

## Méthode et limites

Base `7789dde`, Godot 4.8 standard, assertions actives, [campagne v7](COURBE-3a5b2a.md), Cloche fendue et récompenses spéciales, graines 1 à 300. Pour reproduire le témoin depuis la racine sur profil isolé, utiliser la première commande pour la campagne et la seconde pour le combat illustré.

```sh
godot --headless --script tests/behavior_sim.gd -- 300 1 all all runs 7 special
godot --headless --script tests/behavior_sim.gd -- 1 20 intermediate rogue trace 7 special
```

Sur les 2 700 départs, 98 graines désignent la Veuve, soit 882 départs sur les trois classes et les trois profils. Filtrer les lignes `RUN` où `boss == "candle_widow"` et `depth == 15`. Les 85 parcours terminés plus tôt restent hors de l’analyse. Les mêmes graines sont partagées par plusieurs classes et profils.

Les commandes ci-dessus rejouent le pilote livré. L’instrumentation temporaire reste hors du dépôt. Sur la machine de mesure, le dossier `../Veille-worktrees/diagnostic-veuve-7789dde/` contient le script `veuve-paires.gd` et le relevé complet `veuve-integrale.log`. Le script prend en arguments le journal de campagne puis le nombre maximal de rencontres à rejouer. Utiliser 2 700 pour inclure toutes les arrivées. Pour reproduire les variantes indépendamment de ces fichiers, suivre ce protocole.

1. Reprendre le parcours avec [le simulateur](../../tests/behavior_sim.gd). Vérifier le chemin, les PV d’entrée et de sortie, l’issue et le nombre de décisions contre le relevé v7.
2. Avant la première décision du combat, dupliquer l’état du combat, le deck, les primes et les compteurs. Restaurer pour chaque variante [le même profil et le même état du pilote](../../src/behavior_pilot.gd). Comparer chaque action témoin à celle du pilote livré.
3. Dans une copie de [la décision de combat](../../src/behavior_combat.gd), à chaque appel de `_victim`, prendre la première cible vivante de la liste de priorité, puis revenir au calcul habituel si la liste est vide ou épuisée. Garder l’ordre de formation. Pour l’essai sans prime de score, conserver le ciblage habituel et sauter la branche `+500` uniquement pour les cierges.
4. Compter séparément les cibles explicites, les destructions enregistrées par [la Veuve](../../src/finale_ai.gd), les absorptions et les PV juste avant et après la résolution du Dernier deuil. Les cierges qui s’éteignent à la mort du boss ne sont pas des destructions du joueur.

Changer de cible peut changer le choix de carte, la défense, la Dualité, la redirection des sorts et le nombre de tirages ultérieurs. Les attaques de zone, effets différés et cibles aléatoires peuvent encore détruire des cierges. L’essai compare des stratégies à entrée identique. Il ne garantit ni les mêmes actions ultérieures ni une stratégie optimale.

Les [règles jouables](BESTIAIRE.md#veuve-aux-cent-cierges--145-pv--fragment-dernière-bénédiction--fiche) et les [tests du combat](../../tests/widow_checks.gd) restent inchangés.

## Cinq décisions validées

Le 23 décembre 2026, le joueur confirme les trois règles jouables et valide deux axes de travail pour la suite.

1. Maintenir **145 PV** pour la Veuve.
2. Conserver les **trois cierges de 14 PV**. À chaque phase où ils agissent, le Père donne 6 armure à la Veuve, la Mère lui rend 4 PV et l’Enfant inflige 4 dégâts.
3. Conserver **1 Rage par destruction** à la sélection d’intention suivante. À 60 PV ou moins ou à la destruction du dernier cierge, Le dernier deuil absorbe les survivants et restaure 8 PV par absorption sans Rage supplémentaire.
4. Faire varier progressivement les priorités du pilote selon son expérience. Garder une part d’erreurs, dont la poursuite des cierges. Pour [3a.5b.2b](Veille-3a5b2b.md), le joueur retient un essai à 15 %, 35 % et 65 % pour la priorité à l’Enfant puis à la Veuve. Conserver `classic` comme témoin.
5. Vérifier que le joueur peut comprendre les conséquences d’une destruction, y compris celle du dernier cierge, sans lui révéler la stratégie à suivre. Aucun changement graphique engagé.

Sur la [grille de parties humaines](SIMULATION.md#grille-anonyme-pour-les-parties-humaines), relever la première cible choisie, les cierges détruits, les PV et la Rage au Dernier deuil, puis l’issue. Après le combat, demander ce qui a motivé les choix et si le joueur avait compris la Rage et la transition. Comparer la première rencontre aux suivantes avant de pérenniser les fréquences d’essai.

La cible humaine d’environ 40 % concerne la traversée entière après une dizaine de parties. Les pourcentages ci-dessus sont conditionnels à l’arrivée chez ce boss.
