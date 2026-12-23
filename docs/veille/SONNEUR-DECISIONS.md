# Veille · Les décisions du pilote face au Grand Sonneur

23 décembre 2026 · Base `main` à `7789dde` · Carte v7 · Analyse avec QA

**Le pilote intermédiaire gagne 172 des 309 combats contre le Grand Sonneur (55,7 %).** Renoncer à toute consigne de dissipation le fait descendre à 142 victoires. Lui demander de passer dès qu’il économise des PV le fait descendre à 98. Le comportement actuel est utile, surtout en première phase. Deux exceptions ciblées portent le total à 180 victoires sur ce relevé. Le boss et le pilote restent inchangés.

## Comment le pilote prend sa décision

Le [Grand Sonneur](BESTIAIRE.md#grand-sonneur--190-pv--fragment-dernier-glas--aventure) commence avec 190 PV. Chaque carte jouée, même gratuite, ajoute 1 charge de Résonance, jusqu’à 10. Chaque charge ajoute 2 dégâts au prochain glas. Terminer un tour sans jouer de carte dissipe les charges avant l’action ennemie. La frappe de base demeure. Une fois une carte jouée, conserver son énergie ne suffit plus à dissiper les charges.

À 95 PV ou moins, **La cloche fendue** remplace l’action, efface les charges et donne 1 Rage au Sonneur. La Volée de bronze passe alors à 4 impacts de 4. Les bases du Deuxième et du Dernier glas passent respectivement à 9 et 11 dégâts avant les charges et autres effets.

Le [pilote](../../src/behavior_combat.gd) compare les PV qu’il perdrait d’après l’intention actuelle à ceux qu’il perdrait en terminant son tour immédiatement. Le seuil qui l’incite à passer est de 14 PV pour le débutant, 10 pour l’intermédiaire et 8 pour l’expérimenté. La [projection de fin de tour](../../src/combat.gd) peut inclure une protection automatique. Dans 25 des 986 décisions intermédiaires devant un glas, l’écart diffère de deux fois le nombre de charges. Ces cas se concentrent dans sept combats avec la Gargouille de chevet, qui donne 5 de blocage en fin de tour si aucune carte d’attaque n’a été jouée.

Sur les 986 tours où un glas est projeté au premier choix libre du pilote intermédiaire, le seuil de 10 PV est atteint 435 fois.

- **81 fois**, le pilote prend un risque et joue. Son tirage est inférieur à 22 sur 100 et il estime pouvoir survivre à la pression annoncée en jouant. Ce tirage n’est pas une probabilité inconditionnelle de jouer.
- **2 fois**, il prévoit une élimination immédiate et termine le combat.
- **352 fois**, réparties sur 251 combats, il passe sans jouer de carte. Il a au moins une option jouable dans chacun de ces cas. Seul le profil expérimenté autorise aussi, malgré la consigne de passer, une attaque qui semble pouvoir faire franchir le seuil des 95 PV.

## Où les combats se perdent

| Action annoncée au premier choix | Occasions | Tours sans carte | Frappes résolues | Défaites sur la frappe |
| --- | ---: | ---: | ---: | ---: |
| Premier glas | 424 | 319 | 404 | 2 |
| Deuxième glas | 356 | 24 | 323 | 58 |
| Dernier glas | 206 | 9 | 176 | 57 |
| **Total** | **986** | **352** | **903** | **117** |

Le même combat peut présenter plusieurs fois un même glas. La transition remplace 20 Premiers glas. Le héros gagne avant 33 Deuxièmes glas et 30 Derniers glas. Les 20 autres défaites surviennent sur la Volée de bronze. **135 des 137 défaites surviennent donc après la transition**, dont 115 sur un glas.

Sur ces 115 derniers coups, 71 resteraient mortels d’après l’aperçu même si le joueur passait sans jouer. Pour les 44 autres, un rejeu a modifié seulement la décision de ce tour, puis repris le pilote ordinaire. Les 44 héros survivent à la frappe, 13 finissent par gagner. Ce contrôle rétrospectif connaît à l’avance le tour de la défaite. Il indique le coût de ces choix, sans fournir une stratégie utilisable telle quelle. Passer plus souvent a aussi un coût dans les combats que le pilote gagnait déjà.

## Pourquoi le Pilleur est davantage exposé

| Profil intermédiaire | Victoires | PV à l’entrée | PV du héros à la transition | PV du boss à la transition | Durée moyenne | Combats avec au moins un Dernier glas subi | Défaites sur ce glas |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Pilleur de tombes | 40/98 | 44,4 | 30,0 | 83,4 | 11,6 tours | 76/98 | 33 |
| Mage | 65/105 | 44,3 | 29,5 | 75,9 | 8,3 tours | 24/105 | 11 |
| Guerrier | 67/106 | 53,1 | 36,2 | 82,2 | 11,0 tours | 73/106 | 13 |

Les PV à la transition sont mesurés juste avant la résolution de La cloche fendue, dans les 97, 105 et 105 combats concernés. Le Pilleur et le Mage y arrivent avec presque autant de vie. Le Sonneur conserve en moyenne 7,5 PV de plus face au Pilleur. Le Pilleur joue 32,4 cartes par combat contre 22,8 pour le Mage et 25,6 pour le Guerrier. Il reste exposé plus longtemps aux cycles de la seconde phase. Le Guerrier arrive avec davantage de PV.

Sur les 88 graines où les trois classes atteignent le boss, le Pilleur gagne 38 fois, le Mage 55 et le Guerrier 54. En limitant séparément la comparaison aux entrées entre 40 et 49 PV, le Pilleur gagne 32 fois sur 78 et le Mage 43 fois sur 76. Les decks et les ressources diffèrent. Ce relevé ne permet pas d’attribuer tout l’écart à une classe ou à une mécanique.

## Douze stratégies à état d’entrée identique

Les résultats sont les victoires du profil intermédiaire sur les mêmes 309 arrivées. Les gains et pertes sont les changements d’issue par rapport au pilote actuel. Retirer la consigne de passer laisse au pilote son choix ordinaire de carte et la possibilité de finir son tour.

| Consigne testée | Victoires | Gains / pertes |
| --- | ---: | ---: |
| Pilote actuel | 172 | — |
| Retirer la consigne de passer pour tous les glas | 142 | 24 / 54 |
| La retirer uniquement en première phase | 138 | 22 / 56 |
| La retirer uniquement en seconde phase | 176 | 6 / 2 |
| Abaisser le seuil d’économie de 10 à 6 PV | 126 | 11 / 57 |
| Relever ce seuil à 14 PV | 163 | 16 / 25 |
| Conserver le seuil de 10 PV même en cas de prise de risque | 178 | 13 / 7 |
| Passer dès qu’au moins 1 PV est économisé, sauf élimination immédiate | 98 | 17 / 91 |
| Autoriser et favoriser le franchissement de 95 PV devant un glas | 179 | 7 / 0 |
| Lever la consigne si passer est mortel selon l’aperçu | 173 | 1 / 0 |
| Limiter les cartes avant le glas une fois protégé | 156 | 9 / 25 |
| Combiner franchissement et levée de la consigne mortelle | **180** | **8 / 0** |

L’essai de limitation écarte les cartes non létales après deux cartes confirmées si la perte projetée est nulle devant Coup de battant, Volée de bronze ou Balancement de seconde phase. Cette restriction peut aussi écarter des attaques utiles. Aucun essai ne modifie les dégâts, la vie ou les cycles du Sonneur.

### Deux décisions à examiner

1. **Franchir les 95 PV.** Le pilote passe 44 fois alors qu’une attaque semble suffire à atteindre la transition. En autorisant cette attaque pendant la consigne de silence, 43 transitions se produisent à la place du glas. Cette seule exception gagne sept combats supplémentaires sans perdre de victoire sur la série. Lui ajouter les 140 points de priorité du profil expérimenté ne change pas le total. Accorder seulement les points sans lever la consigne reste à 172.
2. **Éviter de passer quand la frappe reste mortelle.** Quatre tours sans carte se soldent par une défaite immédiate. Rendre au pilote le choix de jouer dans cette situation sauve un combat. Une occasion recoupe le premier cas. Ensemble, les deux exceptions donnent 43/98 pour le Pilleur, 68/105 pour le Mage et 69/106 pour le Guerrier.

### Trois tours à rejouer

- **Guerrier, graine 13, tour 7.** Le Sonneur a 103 PV et 6 charges. Le pilote passe, perd 6 PV et finit par mourir au Dernier glas. Avec l’exception de transition, il joue trois cartes, laisse le boss à 76 PV, évite la frappe et gagne avec 13 PV.
- **Mage, graine 5, tour 12.** Il reste 4 PV au héros et 9 au Sonneur. Passer dissipe les charges mais laisse un Deuxième glas à 9 dégâts. En reprenant ses décisions ordinaires, le Mage joue quatre cartes et gagne avant la frappe.
- **Mage, graine 256, tour 7.** Le Sonneur a 106 PV. Dans la variante qui autorise le franchissement, le pilote retient **Météore** (2 énergies, 14 dégâts immédiats à une cible ou 34 après deux tours) pour ses dégâts immédiats. Au choix de Dualité, il retient pourtant l’effet différé. Le boss reste à 99 PV après le tour du Mage, qui subit 19 dégâts et gagne ensuite. En imposant l’effet immédiat pour franchir le seuil, le boss passe à 85 PV et le Mage évite la frappe, puis perd au tour 12. Ce choix cohérent à court terme n’assure pas la victoire. Le témoin, lui, passe au tour 7, perd 6 PV et gagne.

## Méthode et limites

La [campagne v7](COURBE-3a5b2a.md) utilise Godot 4.8 standard, les graines 1 à 300, la Cloche fendue, trois classes, trois profils et les récompenses spéciales. Sur les 2 700 départs, 111 graines désignent le Grand Sonneur, soit 999 départs. Les 92 parcours arrêtés avant le boss sont exclus des taux ci-dessous.

| Profil | Arrivées | Victoires actuelles | Sans consigne de passer | Avec les deux exceptions et la priorité au franchissement |
| --- | ---: | ---: | ---: | ---: |
| Débutant | 273 | 78 | 70 | 79 |
| Intermédiaire | 309 | 172 | 142 | 180 |
| Expérimenté | 325 | 209 | 158 | 215 |

Pour rejouer la référence ou une trace individuelle sur profil isolé depuis la racine, utiliser [le simulateur](../../tests/behavior_sim.gd).

```sh
godot --headless --script tests/behavior_sim.gd -- 300 1 all all runs 7 special
godot --headless --script tests/behavior_sim.gd -- 1 13 intermediate warrior trace 7 special
```

Les variantes sont des instruments de mesure locaux hors du dépôt dans `../Veille-worktrees/diagnostic-sonneur-7789dde/`. Les scripts prennent en arguments le chemin du relevé de campagne puis une limite de 2 700 lignes retenues. Les journaux portent le même nom que le script avec l’extension `.log`.

1. `glas-v7.gd` sélectionne les lignes `RUN` de rang 15 pour `great_ringer`. Rejouer chaque route, contrôler le chemin, les PV, l’issue et le nombre de décisions. Avant le premier choix, dupliquer le combat, le deck, les primes, les compteurs et [l’état du pilote](../../src/behavior_pilot.gd). Vérifier chaque décision du témoin contre le pilote livré. Comparer les douze variantes en laissant les décisions ultérieures et les tirages évoluer normalement. QA confirme les 907 témoins et les 10 884 combats terminés.
2. `seuil-95.gd` distingue l’autorisation de jouer malgré la consigne et la priorité de 140 points donnée au franchissement. Sept stratégies sur les 309 arrivées intermédiaires. `details-verifies.gd` examine les trois graines illustrées, y compris le choix de Dualité.
3. `contre-epreuve.gd` compare quatre variantes sur les mêmes 309 arrivées. Il isole le choix immédiat de Dualité lors d’un franchissement possible et le rejeu rétrospectif du seul tour fatal lorsque l’aperçu indiquait une survie en passant. Les gains de ces contrôles ne s’additionnent pas. Les séries complémentaires réutilisent des témoins déjà comptés.

Compter les cartes confirmées, y compris les gratuites, avec le compteur du combat. Distinguer la première décision libre, l’action effectivement résolue et les PV retirés. La recherche de cadavre du Pilleur peut coûter de l’énergie sans jouer de carte. Les profils partagent des graines. Les variantes ont été comparées sur une même série, sans validation sur d’autres graines ou auprès de joueurs. Les pourcentages parmi les arrivées au boss ne mesurent pas l’objectif humain de 40 % sur la traversée entière.

## Six décisions validées

Le 23 décembre 2026, le joueur confirme les quatre règles jouables et valide deux travaux pour la suite.

1. Conserver **190 PV** pour le Grand Sonneur.
2. Garder la **Résonance**. Chaque carte jouée ajoute une charge, jusqu’à dix. Chaque charge ajoute 2 dégâts au prochain glas. Terminer le tour sans jouer de carte dissipe les charges.
3. À **95 PV ou moins**, maintenir le remplacement de l’action par La cloche fendue, la dissipation et le gain de 1 Rage.
4. Garder les [dégâts et l’ordre des deux cycles](BESTIAIRE.md#grand-sonneur--190-pv--fragment-dernier-glas--aventure).
5. Améliorer ultérieurement le pilote sur deux décisions. Lui permettre de provoquer la transition malgré la consigne de passer et lever cette consigne si la frappe reste mortelle. Préserver les prises de risque et les différences d’expérience.
6. **Après les élites**, analyser séparément la capacité du Pilleur de tombes à terminer les combats longs, notamment son exposition au Dernier glas.

Le pilote `classic` reste le témoin. Après le [premier comparatif avec le pilote d’essai](RESULTATS-3a5b2b.md), comparer les exceptions sur des graines inédites et examiner la cohérence entre le choix d’un sort et son effet immédiat ou différé. Les points de priorité et les fréquences ne sont pas fixés. L’étude du Pilleur ne présume aucun changement de puissance.
