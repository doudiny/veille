# Veille · Les décisions du pilote face aux élites

23 décembre 2026 · Analyse avec QA sur `main` à `7789dde` · Carte v7 · Règles et pilote inchangés

**Le Dévoreur de noms ne conserve jamais deux vols à la fois dans les 60 combats intermédiaires.** Le pilote y parvient sans consigne dédiée. Chez les Jumeaux et la Matrone, l’ordre des cibles modifie sensiblement le résultat. Ces observations portent sur les combats atteints dans la [campagne v7](COURBE-3a5b2a.md#élites-et-boss-en-v7). Le [réglage validé pour le Dévoreur](BESTIAIRE.md#dévoreur-de-noms--restitution-validée) reste à développer et à tester.

## Dévoreur de noms

**Décision du 23 décembre 2026.** Les résultats ci-dessous décrivent le témoin v7. Le prochain essai comptera les 25 PV uniquement sous vol actif, avec remise à zéro dès que le dernier vol est rendu. Les 88 PV, les vols de 3 points avec recalcul, les dégâts, l’armure et le cycle sont conservés. Comparer le compteur seul avant tout autre réglage.

### Ce que fait le joueur simulé

Le [Dévoreur](BESTIAIRE.md#élites) commence à 88 PV. Au tour 1, il vole 3 points à la caractéristique effective la plus élevée. Au tour 2, il frappe à 12. Au tour 3, il recalcule la meilleure caractéristique et vole de nouveau 3 points. Il gagne ensuite 10 armure puis frappe à 18 et restitue les vols au tour 5. Le cycle recommence s’il survit.

Le [compteur de restitution](../../src/enemy_theft.gd) avance dès les premiers PV retirés par le joueur, y compris avant le premier vol. Tous les 25 PV, le plus ancien vol actif est rendu. Le surplus reste acquis. Un palier franchi sans vol actif est consommé. Les dégâts absorbés par l’armure ne comptent pas. La mort rend tout ce qui reste.

**Au moment du premier vol, il reste en moyenne 12,68 PV à retirer pour atteindre le prochain palier.** Dans 26 combats sur 60, il en reste au plus 10. Dans 17 de ces combats, il en reste au plus 5. Le pilote peut ainsi récupérer une caractéristique avec une attaque modeste tout en consacrant le reste du tour à sa défense.

Le [pilote](../../src/behavior_combat.gd) ne donne aucun point de priorité au retour d’une caractéristique. Il profite des tours sans frappe pour attaquer ou préparer ses effets. Devant une frappe, il compare les dégâts, le blocage utile et les effets de sa main. Le risque de baisse du plafond de PV en cas de vol de Vitalité ne figure pas dans son calcul de pression.

| Moment du combat | Observation sur les 60 intermédiaires |
| --- | --- |
| Premier vol | 60 vols. Le Dévoreur a déjà perdu en moyenne 26,48 PV à son action du tour 1. Dans 32 combats, au moins un palier est déjà passé. |
| Frappe du tour 2 | Dans 51 combats, au moins un choix est motivé par la protection. 59 frappes résolues, dont 45 retirent des PV. Une seule victoire avant la frappe. |
| Second vol | 42 actions résolues. Le premier vol a déjà été rendu dans les 42 cas. Le Dévoreur reprend la même caractéristique 38 fois. |
| Carapace | 19 résolutions dans le premier cycle. |
| Restitution du tour 5 | 18 combats offrent encore une décision au joueur à ce tour. 11 frappes résolues, dont 9 retirent des PV. Un seul vol reste actif lors de l’action. |
| Nouveau cycle | Deux nouveaux vols au tour 6. Aucun nouveau coup au tour 7. |

Au total, **104 vols**, dont 35 de Force, 32 d’Intelligence, 25 de Dextérité, 8 de Chance, 3 de Vitalité et 1 de Charisme. Les paliers en rendent 85 avant la mort, le décès en rend 18 et la restitution du tour 5 un seul. Dans 54 combats, le pilote commence au moins un tour avec une caractéristique réduite. L’absence de cumul chez l’intermédiaire ne vaut pas impossibilité technique. Deux débutants et trois expérimentés subissent deux vols simultanés sur les 188 rencontres des trois profils.

### Coût réel et choix de défense

Les 60 victoires représentent 41 graines distinctes. Le pilote entre avec 41,90 PV en moyenne et en perd **7,05**. La médiane est de 7 PV. Il ressort sans perte cinq fois. Seules six graines sont communes aux trois classes.

| Classe intermédiaire | Victoires | PV nets perdus par victoire | Restitutions du tour 5 subies |
| --- | ---: | ---: | ---: |
| Pilleur de tombes | 16/16 | 5,25 | 5 |
| Mage | 24/24 | 7,00 | 0 |
| Guerrier | 20/20 | 8,55 | 6 |

Les **423 PV nets** se répartissent entre 294 retirés par la frappe du tour 2, 52 par celle du tour 5, 9 perdus lors de deux plafonnements après un vol de Vitalité et 68 liés aux choix du joueur. Ces 68 PV comprennent 57 PV sacrifiés et 11 PV perdus lorsque le Mage réduit son propre maximum. Le coût d’une victoire inclut ces choix.

| Stratégie d’essai | Victoires | PV nets perdus en moyenne | Frappes du tour 5 |
| --- | ---: | ---: | ---: |
| Pilote actuel | 60/60 | 7,05 | 11 |
| Désactiver la prise de risque offensive | 60/60 | 6,68 | 11 |
| Priorité à une frappe pouvant restituer le plus ancien vol | 60/60 | 7,40 | 10 |
| Priorité aux attaques tant qu’un vol est actif | 60/60 | 8,20 | 10 |
| Prendre le risque offensif dès que la pression paraît supportable | 60/60 | 9,50 | 6 |

**Pilleur, graine 9, rang 8.** Le héros entre à 35 PV. Au tour 1, il retire 23 PV et perd 3 Chance. Au tour 2, le pilote gagne 7 armure, frappe à 6 pour récupérer sa Chance, puis monte à 13 armure. Il absorbe toute la frappe. Il gagne avec 30 PV au tour 6. La variante qui donne la priorité à la restitution frappe en premier et finit par gagner dès le tour 4, mais laisse passer les 12 dégâts du tour 2. Elle sort à 23 PV. Les deux variantes récupèrent la Chance le même tour.

**Guerrier, graine 205, rang 14.** Seul cas intermédiaire où la frappe du tour 5 rend encore un vol. Le Dévoreur reste à 22 PV, le vol de Force prend fin et le héros perd 11 PV. Il termine le combat au tour 6 avec 40 PV.

### Comparaison avec les salles ordinaires

Sur les 34 rencontres des rangs 8 à 13, la perte moyenne est de 6,94 PV. En prenant pour chacune la perte moyenne des victoires ordinaires du même rang et de la même classe, on obtient **9,31 PV**. Les 26 rencontres du rang 14 sont exclues car il n’y a aucun combat ordinaire à ce rang. Les PV d’arrivée, les parcours et les decks diffèrent. Cette comparaison est indicative. Elle justifie de vérifier si le risque du Dévoreur est perceptible compte tenu de la récompense d’élite.

## Les quatre autres élites

Comparaison sur les mêmes arrivées intermédiaires. Le coût est la perte nette moyenne **sur les victoires de chaque ligne**. La colonne des bascules compte les défaites devenues victoires puis les victoires devenues défaites.

| Adversaire et consigne testée | Victoires actuelles → essai | Coût actuel → essai | Gains / pertes |
| --- | ---: | ---: | ---: |
| Bourreau, favoriser le coup qui interrompt | 71 → 71 sur 72 | 10,54 → 8,85 PV | 0 / 0 |
| Prieur, enlever la pénalité de dernière énergie | 71 → 71 sur 73 | 9,80 → 8,82 PV | 0 / 0 |
| Prieur, réserver une énergie sauf coup mortel prévu | 71 → 69 sur 73 | 9,80 → 13,14 PV | 1 / 3 |
| Jumeaux, viser le Raturier en premier | 76 → 81 sur 87 | 20,11 → 12,40 PV | 5 / 0 |
| Matrone, la viser en premier | 52 → 58 sur 61 | 30,27 → 29,09 PV | 8 / 2 |
| Matrone, viser un chien puis la Matrone | 52 → 60 sur 61 | 30,27 → 21,38 PV | 9 / 1 |

### Bourreau du cimetière

**Réglage confirmé le 23 décembre 2026.** Le [cycle jouable](BESTIAIRE.md#élites) commence par 8 armure puis Sentence, qui applique Vulnérabilité pour l’Exécution. Au tour 3, les 18 dégâts de base passent à 27 sous Vulnérabilité, avant les autres effets et le blocage. Retirer 20 PV au Bourreau pendant la préparation remplace l’Exécution par Chanceler. L’armure absorbée et les dégâts des tours précédents ne comptent pas. Récupération lui fait ensuite passer un tour, même après une interruption.

Le profil intermédiaire rencontre le Bourreau **72 fois sur 45 graines**. Il entre avec 47,57 PV en moyenne. Ses 71 victoires lui coûtent 10,54 PV nets en moyenne. Dans 19 victoires il ressort avec autant de PV qu’à l’entrée. Dans 32 autres il perd au moins 15 PV. La seule défaite concerne le Mage au rang 9, graine 37. Il entre avec 18 PV et le Bourreau survit avec 16 PV.

| Classe | Victoires | Bourreau tué avant son action du tour 3 | Chanceler résolu | Exécution résolue | Coût net par victoire |
| --- | ---: | ---: | ---: | ---: | ---: |
| Pilleur de tombes | 28/28 | 2 | 5 | 21 | 11,89 PV |
| Mage | 21/22 | 6 | 7 | 9 | 7,86 PV |
| Guerrier | 22/22 | 5 | 0 | 17 | 11,36 PV |
| **Ensemble** | **71/72** | **13** | **12** | **47** | **10,54 PV** |

Les 47 Exécutions retirent en moyenne 15,47 PV, après les protections et dans la limite de la vie restante. Deux frappes ne retirent rien et 16 retirent au moins 20 PV. Le pilote choisit au moins une fois une protection dans 44 des 47 tours concernés. Trois combats atteignent le tour 7, aucun ne subit de deuxième Exécution. La menace se concentre donc sur le premier cycle.

Pour les 55 victoires qui ont un équivalent ordinaire au même rang et dans la même classe, le coût est de 10,09 PV contre 5,19 PV pour les salles ordinaires pondérées de la même façon. Les 16 victoires au rang 6 sont exclues, faute de combat ordinaire à ce rang. Les decks, chemins et PV d’entrée peuvent différer.

#### Décisions du pilote au tour 3

Seul le profil expérimenté donne d’office une priorité supplémentaire à l’attaque immédiate qui peut achever l’interruption. Quand l’intermédiaire subit l’Exécution, il a atteint 18 ou 19 PV de dégâts dans 10 cas. Dans cinq de ces dix cas, il a vu au moins une attaque dont les dégâts minimaux annoncés suffisaient à franchir le seuil. Ce décompte porte sur les choix effectivement rencontrés. Il ne cherche pas la meilleure séquence possible pour toute la main.

| Comportement sur les 72 arrivées | Exécutions | Chanceler | PV nets perdus par victoire |
| --- | ---: | ---: | ---: |
| Témoin intermédiaire | 47 | 12 | 10,54 |
| Désactiver la prise de risque liée à la pression | 47 | 12 | 9,00 |
| Favoriser seulement le coup qui franchit le seuil | 40 | 19 | 8,85 |
| Favoriser aussi chaque attaque qui entame les PV pendant la préparation | 31 | 26 | 9,38 |

Les quatre variantes gagnent les 71 mêmes combats. La priorité au seul coup décisif épargne sept frappes. Sept héros finissent avec davantage de PV et un en perd trois de plus, pour un gain net de 120 PV. Forcer davantage l’attaque donne plus d’interruptions, mais laisse moins de protection en cas d’échec.

**Pilleur, graine 21, rang 5.** À 18 dégâts sur 20, le témoin privilégie une préparation puis 6 de blocage. Il perd 21 PV et finit à 19 PV. En donnant la priorité à une attaque disponible de 5 dégâts, il atteint 23, interrompt le Bourreau et gagne avec ses 40 PV d’entrée.

#### Cinq décisions validées pour le Bourreau

1. Garder les rangs 4 à 9, les 78 PV et les 8 d’armure d’Aiguiser. Le Bourreau est la première élite accessible et coûte déjà davantage de PV qu’un combat ordinaire comparable.
2. Conserver Sentence et l’Exécution à 18 dégâts de base, soit 27 sous Vulnérabilité. La frappe peut déjà coûter 20 PV ou davantage après protection.
3. Conserver le seuil de 20 PV retirés pendant la préparation. Vérifier en partie humaine que le joueur comprend le compteur et la différence entre dégâts à l’armure et PV retirés.
4. Garder le cycle de quatre tours, y compris Récupération après Chanceler. L’interruption réussie laisse un tour pour conclure. Suivre les combats qui atteignent une seconde Exécution.
5. Pour un futur essai du pilote, donner à l’intermédiaire une chance de reconnaître le coup qui suffit à interrompre. Sinon, conserver son arbitrage entre attaque et défense. Garder les erreurs, distinguer les profils et valider sur des graines inédites avant de fixer une fréquence.

Les règles du Bourreau restent inchangées. Pour [3a.5b.2b](Veille-3a5b2b.md), le joueur retient 50 % des occasions de reconnaissance de l’interruption chez l’intermédiaire en mode `modern`. `classic` conserve le témoin.

### Prieur aux mains liées

**Décisions validées le 23 décembre 2026.** Le Prieur apparaît aux rangs 6 à 13 avec 82 PV. En terminant son tour avec au moins 1 énergie, le joueur lui fait perdre 6 PV une seule fois, avant l’action ennemie, même à travers l’armure. Conserver davantage d’énergie ne renforce pas cet effet. La perte est limitée aux PV restants et peut conclure le combat. Elle ne compte pas comme une élimination par le joueur.

| Tour | Action du Prieur | Effet | Actions résolues sur les 73 combats intermédiaires |
| --- | --- | --- | ---: |
| 1 | Vœu de silence | Entrave, soit 1 énergie de moins au tour suivant | 73 |
| 2 | Prière douloureuse | 12 dégâts | 73 |
| 3 | Vœu de faiblesse | Faiblesse pendant deux tours, les attaques du héros infligent 25 % de dégâts en moins | 67 |
| 4 | Châtiment | 5 impacts de 3 dégâts | 48 |
| 5 | Recueillement | 10 armure | 14 |

Le profil intermédiaire rencontre le Prieur sur 43 graines distinctes. Il gagne **71 combats sur 73**, perd 9,80 PV nets en moyenne par victoire et ne ressort avec ses PV d’entrée qu’une fois. Sur les 60 victoires ayant un équivalent ordinaire du même rang et de la même classe, la perte atteint 10,18 PV contre 8,92 pour les victoires ordinaires pondérées de la même façon. Les 11 victoires du rang 6 sont exclues de ce rapprochement. Les decks, trajets et PV d’entrée peuvent différer.

| Classe intermédiaire | Victoires | PV moyens à l’entrée | PV nets perdus par victoire | Tours terminés avec réserve / fins de tour |
| --- | ---: | ---: | ---: | ---: |
| Pilleur de tombes | 26/27 | 38,11 | 9,58 | 43/110 |
| Mage | 23/24 | 38,13 | 9,30 | 23/79 |
| Guerrier | 22/22 | 47,86 | 10,59 | 40/95 |

#### Que vaut la dernière énergie ?

Le [pilote de combat](../../src/behavior_combat.gd) retire 19 points au score des cartes qui consommeraient toute l’énergie restante chez l’intermédiaire et l’expérimenté. Cela peut le faire passer, mais aussi lui faire choisir une autre carte. La règle joue même quand une défense préviendrait des dégâts. Le débutant n’applique pas cette pénalité.

Sur les **284 fins de tour**, le pilote intermédiaire garde de l’énergie 106 fois, dont 100 fois exactement une. Les 106 déclenchements retirent **620 PV** et donnent le coup final huit fois. Les autres effets de fin de tour sont exclus du décompte. En comparant la même main au même instant, sans pénalité, le pilote aurait dépensé sa dernière énergie dans 54 de ces cas et passé dans les 52 autres. Un seul de ces 106 choix ne présente aucune carte admissible selon le pilote.

- **Prière douloureuse** retire au total 447 PV. Au tour 2, le héros commence avec 2 points d’énergie dans 72 combats et 4 dans le dernier cas. Le pilote garde une réserve seulement 4 fois sur 73.
- **Châtiment** retire 245 PV. Le pilote garde une réserve lors de 26 des 49 fins de tour précédant cette attaque. Une de ces réserves élimine le Prieur. Les 48 autres fins de tour mènent à la frappe. Sous Faiblesse, les 6 PV fixes restent intéressants, mais 24 de ces 26 réserves laissent encore des dégâts prévus.
- **Recueillement** arrive tard. Sur les 14 combats concernés, aucune réserve ne retire de PV alors que le Prieur a encore de l’armure. Le passage à travers l’armure est bien couvert par les [tests de combat](../../tests/bestiary_checks.gd). Son intérêt pratique reste à observer.

#### Essais à l’entrée du combat

| Choix du pilote sur les 73 rencontres | Victoires | Réserves | PV nets perdus par victoire |
| --- | ---: | ---: | ---: |
| Pilote actuel | 71 | 106 | 9,80 |
| Garder une énergie sauf élimination immédiate prévue | 69 | 293 | 13,14 |
| Supprimer la pénalité de dernière énergie | 71 | 37 | 8,82 |
| Lever la pénalité seulement pour les cartes qui bloquent en cas de menace | 71 | 111 | 8,10 |

L’obligation de garder une énergie transforme une défaite en victoire mais perd trois combats gagnés par le témoin. L’exception de blocage conserve les 71 mêmes victoires. Le héros termine avec plus de PV dans 30 cas, moins dans trois, soit **121 PV préservés** au total. Une carte qui donne du blocage conserve son score normal si l’aperçu prévoit une perte de PV. Les prises de risque ordinaires du pilote restent actives.

**Guerrier, graine 78, rang 12.** Il arrive à 22 PV. Au tour 2, le témoin dépense sa dernière énergie pour attaquer, conserve 5 de blocage et perd 7 PV. L’exception de blocage lui fait choisir une seconde défense. Il atteint 11 de blocage et ne perd qu’un PV. Les deux stratégies gagnent, avec respectivement 5 et 17 PV en sortie. Garder systématiquement une énergie mène ici à la défaite au tour 4.

**Contrôle sur les graines 301 à 600.** Sur 900 nouveaux départs intermédiaires, 56 combats contre le Prieur sont atteints sur 33 graines. L’exception de blocage conserve les 55 mêmes victoires et abaisse le coût moyen de **9,62 à 7,20 PV**. Le héros finit avec plus de PV dans 23 cas, moins dans deux. Le gain moyen varie selon la classe. Ces essais ne mesurent ni le taux de réussite humain ni l’effet des PV conservés sur le reste du monde.

#### Cinq décisions validées pour le Prieur

1. Conserver les rangs 6 à 13 et les 82 PV pendant les essais du pilote.
2. Garder la perte de 6 PV à travers l’armure, une seule fois en fin de tour s’il reste au moins 1 énergie.
3. Maintenir l’Entrave, les deux tours de Faiblesse et les frappes à 12 et 5 × 3. La Prière exerce déjà une pression importante dès le deuxième tour.
4. Garder pour l’instant le cycle et les 10 d’armure du cinquième tour. Vérifier en partie humaine si le joueur comprend le compromis, le plafond d’une activation et la possibilité de finir le combat en passant.
5. Pour un futur essai du pilote intermédiaire, lever la pénalité de 19 points sur les cartes apportant du blocage quand elles dépensent la dernière énergie et que la fin de tour annonce une perte de PV. Laisser les autres priorités et les erreurs de jugement actives. Cet essai reste à intégrer.

### Jumeaux du dernier office

**Décisions validées le 23 décembre 2026.** Les deux frères ont 48 PV chacun aux rangs 10 à 14. Le [pilote intermédiaire](../../src/behavior_combat.gd) vise la plus petite somme de PV et d’armure. Une égalité favorise le premier dans la formation. Il commence donc par le Scribe dans 87 combats sur 87, puis 57 sur les 60 nouvelles rencontres. La cible déjà blessée reste souvent prioritaire.

**Le choix du survivant.** Tant qu’ils sont deux, le Raturier attaque à 9, vole 2 points à la meilleure caractéristique sans cumul, puis frappe à 4 × 3. Le Scribe ajoute à la défausse une **Culpabilité** (Malédiction temporaire, 1 énergie pour l’épuiser, −3 PV hors armure si elle reste en main à la fin du tour), donne 7 d’armure aux deux frères, puis frappe à 8. Le [survivant](BESTIAIRE.md#élites) consacre une action à déchirer le registre et gagne 2 Rage et 10 d’armure. S’ils tombent dans le même tour, cette transition disparaît.

| Cible éliminée | Première action après la transition | Deuxième | Troisième |
| --- | --- | --- | --- |
| Scribe | Entaille à 14 | Lacération à 4 × 5 | Avancée à 10 et 8 d’armure |
| Raturier | Accusation, une nouvelle Malédiction dans la défausse | Sentence à 12 et 6 d’armure | Dernier mot à 16 |

Les valeurs incluent les 2 Rage, avant les autres effets. Le Scribe laisse donc deux actions ennemies consécutives sans frappe directe, transition comprise. Sur les 147 combats témoins, **100 Lacérations renforcées retirent 924 PV et achèvent sept héros**. En donnant priorité au Raturier, le Scribe seul résout 133 Accusations, 89 Sentences et 46 Derniers mots. Le pilote dépense plus souvent une énergie pour neutraliser une Malédiction (36 fois contre 19). Les pertes observées au passage de tour avec la Malédiction en main restent proches, 264 PV contre 278.

| Intermédiaire · mêmes arrivées | Victoires du combat | PV nets perdus par victoire | Boss atteint | Victoires du monde |
| --- | ---: | ---: | ---: | ---: |
| Graines 1 à 300 · témoin | 76/87 | 20,11 | 72 | 32 |
| Priorité au Raturier | 81/87 | 12,40 | 79 | 45 |
| Graines 301 à 600 · témoin | 56/60 | 18,64 | 54 | 24 |
| Priorité au Raturier | 56/60 | 10,70 | 56 | 29 |

Les 147 arrivées couvrent 89 graines. Sur les **131 victoires communes**, le héros préserve en moyenne **7,95 PV**. Le gain concerne les trois classes. Le Pilleur reste le plus exposé avec 39 victoires sur 50, puis 41 sur 50. Sur la seconde série, le bilan du combat masque un gain et une perte, tous deux avec le Pilleur. Sur l’ensemble des parcours, 23 défaites du monde deviennent des victoires et cinq victoires deviennent des défaites. La suite des décisions et des tirages peut diverger. Ces résultats sont conditionnels à l’arrivée chez les Jumeaux.

**Mage, graine 29, rang 12.** Le Mage entre à 28 PV et finit le premier tour à 22. S’il élimine le Scribe au deuxième tour, le Raturier lui retire 8 PV au troisième, puis il perd 3 PV en fin de tour et les 11 derniers sous Lacération. En éliminant le Raturier au deuxième tour, il peut achever le Scribe au quatrième à 22 PV et gagner le monde avec 14 PV.

#### Cinq décisions validées pour les Jumeaux

1. Conserver les rangs 10 à 14, les 48 PV chacun et les deux cycles en duo.
2. Conserver le tour de transition à 2 Rage et 10 d’armure, la possibilité d’éliminer les deux au même tour et les frappes actuelles du Raturier. Chaque point de Rage supplémentaire vaudrait quatre dégâts sur Lacération.
3. Garder l’avantage tactique de laisser le Scribe en vie. Pour un essai de renforcement léger, comparer isolément sa Sentence à **14 au lieu de 12** avec la Rage (base 10 → 12, armure inchangée). Laisser un délai pour l’achever. Vérifier d’abord l’effet sur les héros fragilisés, notamment le Pilleur.
4. Au survol de chaque frère, préciser ce que fera le survivant, en incluant la Rage. Vérifier si cette information permet de comprendre le choix sans indiquer de cible « correcte ».
5. Essayer séparément un pilote intermédiaire qui privilégie le Raturier avec une probabilité de 50 % par rencontre et garde son comportement actuel sinon. Fixer la tendance une fois par combat sans toucher aux tirages du jeu. Cette fréquence d’essai reste à confronter aux parties humaines. La priorité systématique ci-dessus sert à mesurer l’écart.

Les cinq décisions sont intégrées dans la v8 et son pilote. Le tableau de diagnostic porte sur la Sentence v7 à 12 et la priorité systématique de l’essai.

### Matrone des fosses

**Décisions du 23 décembre 2026 · Conception validée.** Le premier diagnostic sur les graines 1 à 300 est complété par les graines 301 à 600. Les règles actuelles sont décrites dans le [bestiaire](BESTIAIRE.md#élites).

**Matrone des fosses.** Le pilote attaque les chiens à 20 PV avant leur maîtresse à 54 PV. Les deux chiens meurent avant elle dans les 61 combats. Elle gagne alors 4 Rage et sa Rafale atteint 4 × 7 avant les autres effets. Les 65 Rafales résolues disparaissent quand le pilote vise un chien puis la Matrone. Sur les 51 victoires communes, il conserve **10,06 PV supplémentaires** en moyenne. Cette priorité perd un combat gagné par le témoin, avec le Pilleur sur la graine 199.

Sur 1 800 départs intermédiaires, 136 arrivées sur 86 graines. Le pilote privilégie les plus petites sommes de PV et d’armure. Dans les 136 combats témoins, les deux chiens meurent avant la Matrone. Sa Rafale tue dix héros et Massacre sept. Le Pilleur subit douze de ces dix-sept défaites.

| Priorité testée sur les mêmes arrivées | Victoires du combat | PV nets perdus par victoire | Mondes terminés |
| --- | ---: | ---: | ---: |
| Pilote livré, deux chiens en premier | 119/136 | 29,79 | 67 |
| Matrone en priorité | 126/136 | 29,24 | 72 |
| Un chien puis la Matrone | 131/136 | 21,69 | 74 |
| Pilote livré, seule Rafale passe à 24 | 124/136 | 26,52 | 73 |

La dernière ligne est un essai en mémoire. Le changement sauve quatre Pilleurs et un Mage, sans perdre de victoire sur la Matrone. La suite du monde peut diverger. Les priorités de ciblage influencent aussi le choix des cartes. Une attaque de zone peut changer l’ordre effectif des décès.

#### Décisions validées pour la Matrone

1. Conserver les rangs 5 à 11, les 54 PV de la Matrone et les deux chiens de 20 PV.
2. Conserver les actions en meute, leurs pondérations, leurs conditions et leurs délais.
3. Conserver 2 Rage par chien perdu et l’action de transition Deuil sauvage.
4. Pour Rafale, passer de 3 à 2 dégâts de base par impact. Avec 4 Rage, les quatre impacts passent de 28 à 24 au total. Massacre reste à 16 et Se couvrir à 8 d’armure.
5. **Proposition de survol refusée.** Laisser découvrir en jouant les effets de la perte des chiens et le passage au Deuil. Le joueur peut s’appuyer sur le souvenir de ses rencontres. Garder les intentions et réactions existantes.
6. Tester le profil intermédiaire avec 50 % de priorité aux deux chiens, 35 % à un chien puis la Matrone et 15 % à la Matrone d’abord. Conserver le choix de stratégie pendant le combat. Cette répartition n’a pas été évaluée par les essais de priorité systématique.

## Qui prend le risque de rencontrer une élite

Le [pilote de trajet](../../src/behavior_pilot.gd) ne connaît pas l’identité de l’élite au moment de choisir. Sur les 900 départs intermédiaires, 636 parcours présentent au moins une possibilité d’élite. Sur 883 décisions avec une élite accessible, 39 ne proposent que des élites à ce rang. Le pilote choisit l’élite **314 fois sur 844** lorsqu’il a une autre option. Ces 353 rencontres sont réparties sur 312 parcours.

Son tirage de tentation est inférieur à 28 sur 100 pour 256 des 883 décisions. Il prend l’élite 250 fois dans ces circonstances et 103 fois sur les 627 autres occasions. Les PV restants, les destinations concurrentes et la possibilité de rejoindre ensuite un service interviennent aussi. Une élite peut être incontournable à l’étape actuelle tout en étant évitable par un chemin choisi plus tôt.

| Adversaire | Débutant | Intermédiaire | Expérimenté |
| --- | ---: | ---: | ---: |
| Dévoreur de noms | 80/81 | 60/60 | 47/47 |
| Bourreau du cimetière | 92/93 | 71/72 | 47/47 |
| Prieur aux mains liées | 88/93 | 71/73 | 46/46 |
| Jumeaux du dernier office | 56/89 | 76/87 | 52/54 |
| Matrone des fosses | 55/85 | 52/61 | 33/37 |

Ces fractions comptent les victoires par combat engagé. Les profils rencontrent respectivement 441, 353 et 231 élites. La seule défaite face au Dévoreur concerne le Pilleur débutant, graine 157, rang 10. Le Dévoreur lui porte le coup fatal à la deuxième Restitution.

## Risque et récompense des élites

**Question du joueur · 23 décembre 2026.** L’artefact justifie-t-il le risque de l’affrontement ? En v7, une [victoire d’élite](Veille-3a5.md) donne 20 à 30 PO, une chance sur deux de recevoir un fragment, une offre de trois cartes dont on peut en prendre une et un artefact unique à prendre ou laisser indépendamment. Le choix du chemin précède la révélation de l’adversaire.

Sur 1 800 départs intermédiaires (600 graines et trois classes), 619 parcours rencontrent au moins une élite, pour 707 combats. Pour chacun, comparer le parcours livré au meilleur autre chemin selon le même pilote, à partir du dernier embranchement permettant d’éviter cette élite. Les autres élites restent accessibles plus tard. Les résultats par adversaire servent à analyser le risque après coup.

| Élite | Victoires du combat | PV nets perdus par victoire | Mondes gagnés via cette élite | Mondes gagnés par l’autre chemin |
| --- | ---: | ---: | ---: | ---: |
| Dévoreur | 141/141 | 7,26 | 81 | 78 |
| Bourreau | 153/154 | 9,94 | 81 | 87 |
| Prieur | 126/129 | 9,72 | 72 | 66 |
| Jumeaux | 132/147 | 19,48 | 56 | 81 |
| Matrone | 119/136 | 29,79 | 67 | 80 |

**Une seule comparaison par parcours.** Au premier engagement vers une élite, 320 mondes gagnés sur 619 en affrontant l’élite, 345 en la contournant. L’écart vient de la première série (156 contre 181), la seconde est à égalité (164 contre 164). Le chemin alternatif change aussi les soins, l’or, les offres et les rencontres. Avec la priorité au Raturier, la ligne des Jumeaux passe de 56 à **74** mondes gagnés, pour 81 par les autres chemins.

**Valeur de l’artefact seul.** Sur les 588 parcours avec au moins une élite vaincue, rejouer la première victoire en gardant exactement le même choix de carte et en laissant l’artefact. En le prenant, le pilote termine le monde **320 fois contre 304** (156 contre 154, puis 164 contre 150). L’acceptation fait basculer 50 parcours en faveur du joueur et 34 en sa défaveur, suite des décisions et offres comprise. Les classes partagent des graines. Ces comparaisons ne prédisent pas le taux de victoire global ni le comportement humain.

**Orientation validée.** Ajuster chaque élite séparément en gardant une raison d’emprunter son chemin. Tester seul le compteur du Dévoreur. Conserver le Bourreau et le Prieur pendant les essais du pilote. Isoler la hausse de Sentence chez les Jumeaux et la baisse de Rafale chez la Matrone.

### Trois ou quatre étapes visibles

La [projection actuelle](EXPLORATION.md#monde-et-visibilité) montre les catégories à trois déplacements. Sur 707 arrivées, 605 laissent une autre sortie à l’étape immédiate. Dans les **102 autres cas**, répartis sur 45 graines, le dernier embranchement se trouve exactement deux déplacements avant l’élite. Son icône y est visible dans les 102 cas. L’autre voie évite effectivement la rencontre dans les 102 rejeux. Le pilote gagne le monde 51 fois par l’élite, 50 par le détour. Cette comparaison est incluse dans la précédente.

**Exemple de la graine 17.** Depuis 10b, la branche 11b mène obligatoirement à l’élite 12b. Le joueur peut encore passer par 11a ou 11c. Arrivé en 11b, voir plus loin ne lui permet plus de bifurquer. Le pilote livré tient compte des services après un combat et ignore ce type d’engagement indirect.

Sur les 600 cartes v7, hors passage secret, les 2 893 combinaisons entre un embranchement et une élite où une sortie engage et une autre évite se répartissent à un déplacement (2 479) ou deux (414). Aucune n’exige un quatrième rang. Cette observation concerne les cartes examinées. Une future suppression de liens pourrait allonger les couloirs.

**Décision du 23 décembre 2026.** Passer à quatre étapes visibles en 3a.7a pour anticiper les services. Garder la brume au-delà et l’identité des élites secrète. Une élite peut s’imposer au cours d’une partie. Les chemins de 3a.7b peuvent donc engager le joueur sans détour garanti ni avertissement particulier. Les 102 échappatoires observées décrivent la v7 et ne constituent pas une règle de génération.

## Reproduction et contrôles

Godot 4.8 standard, assertions actives, profils isolés. Graines 1 à 300, trois classes, trois profils, Cloche fendue et récompenses spéciales. La première commande reproduit la [campagne](../../tests/behavior_sim.gd). La seconde détaille le parcours du Pilleur de la graine 9.

```sh
godot --headless --script tests/behavior_sim.gd -- 300 1 all all runs 7 special
godot --headless --script tests/behavior_sim.gd -- 1 9 intermediate rogue trace 7 special
```

Les variantes ont été évaluées en mémoire hors du dépôt. Le dossier local `../Veille-worktrees/diagnostic-elites-7789dde/` contient les scripts et relevés de même nom. Les scripts reçoivent le chemin du journal de campagne et une limite de 2 700 lignes retenues.

1. `elites-v7.gd` rejoue les 2 700 parcours. Relever les options accessibles dans la projection de la carte avant le choix. Vérifier chemin, nombre de décisions, PV et issue contre le relevé v7. À chaque entrée d’élite, dupliquer le combat, le deck, la graine, les compteurs et l’état du pilote. Contrôler chaque décision témoin par comparaison avec le pilote livré.
2. Comparer le témoin et deux variantes communes du choix offensif. L’une désactive la prise de risque liée à la pression, l’autre l’active dès que la pression est positive et inférieure aux PV. Les autres sources de risque subsistent. Ajouter deux essais spécifiques par élite, trois pour la Matrone.
3. Pour le Dévoreur, ajouter 140 points si une frappe immédiate peut rendre un vol, ou 100 points aux frappes qui passent l’armure pendant un vol en activant aussi la prise de risque si la pression le permet. Pour le Bourreau, favoriser de 140 points la frappe qui interrompt, puis essayer en plus 100 points sur les frappes qui passent l’armure pendant l’Exécution. Pour le Prieur, enlever la pénalité de 19 points ou réserver la dernière énergie, y compris lors d’une fouille, sauf élimination prévue.
4. Pour les Jumeaux, privilégier le Scribe ou le Raturier. Pour la Matrone, privilégier la Matrone, le premier chien vivant, ou un chien puis la Matrone. La cible est choisie avant l’évaluation de la main. Le choix des cartes et les tirages suivants peuvent donc changer. Les attaques aléatoires ou de zone restent possibles.
5. `devoreur-v7.gd` détaille les 188 rencontres du Dévoreur. Les traces concordent avec la série principale une fois les détails supplémentaires retirés. `plafond.gd` contrôle les deux baisses de PV maximum du Mage aux graines 204 et 276.
6. `bourreau-v7.gd` rejoue les 212 parcours où le Bourreau est affronté et relève, à chaque décision, le progrès vers l’interruption et les attaques admissibles. Les traces concordent avec la campagne des élites après retrait des observations supplémentaires. Ces reprises ne constituent pas de nouveaux départs. Pour l’exemple ci-dessus, remplacer `1 9 intermediate rogue trace` par `1 21 intermediate rogue trace` dans la commande de trace.
7. `prieur-v7.gd` rejoue les 212 parcours du Prieur et compare dix stratégies par rencontre. Les traces des stratégies déjà observées concordent après retrait des informations supplémentaires. Compter les pertes du Prieur identifiées par `enemy_self_loss`, séparément des attaques automatiques. Reproduire l’exemple avec `1 78 intermediate warrior trace 7 special`. Les essais de diagnostic incluent aussi des variations de la pénalité et le choix de passer pour achever le Prieur.
8. `prieur-controle.gd` génère directement 900 parcours supplémentaires sans argument, avec les mêmes réglages et les graines 301 à 600. Il compare uniquement le témoin et l’exception de blocage dans les 56 rencontres du Prieur. Les trajectoires suivent le pilote livré après chaque comparaison.
9. `jumeaux-v7.gd` reprend les 312 parcours intermédiaires avec élite, vérifie chemins, décisions, salles et issues contre le témoin, puis génère 900 départs de contrôle (graines 301 à 600). Suivre la priorité au Raturier jusqu’à la conclusion. Reproduire l’exemple avec `1 29 intermediate mage trace 7 special`. Pour les graines 1 à 300, les PV de sortie des 87 combats concordent avec le premier diagnostic pour les deux stratégies.
10. `chemins-controle.gd` étend le détour et le refus d’artefact aux graines 301 à 600. Les 60 comparaisons des Jumeaux concordent avec le relevé précédent. `horizon-cartes.gd` relève les sorties et les icônes publiques de 600 cartes, sans secret. Rechercher le dernier embranchement où une branche impose une élite au rang visé et une autre l’évite. `bifurcations.gd` rejoue les 102 engagements indirects en excluant à l’étape précédente les branches sans sortie ordinaire au rang visé. Pour les totaux par parcours, retenir le premier engagement ou le premier artefact selon la question.

11. `matrone-v7.gd` reprend les 136 arrivées et compare les trois priorités jusqu’à la conclusion du parcours. `matrone-modele24.gd` rejoue les mêmes arrivées en réduisant uniquement la base de Rafale. Exemple du Pilleur au rang 6 avec `1 35 intermediate rogue trace 7 special`. Sur ses 34 PV d’entrée, il en conserve 12 avec un chien puis la Matrone, 1 avec le pilote livré et la Rafale à 24, et aucun avec le témoin intégral.

QA a vérifié la couverture et la conformité des 1 025 combats témoins. Les 5 308 essais principaux sont terminés sans arrêt. Les variantes de combat des points 1 à 8 ne propagent ni PV ni récompenses au reste du parcours. Les points 9 à 11 mesurent séparément les parcours complets. Les gains de combats ne s’additionnent pas pour prédire le taux de victoire du monde. Les résultats sur graines communes et la sélection des routes limitent leur généralisation.

## Vérifications restantes

- Pour le Bourreau et le Prieur, vérifier avec des joueurs la compréhension de l’interruption et du coût de la dernière énergie. Les écarts de PV observés ne tranchent pas seuls leur difficulté.
- Pour les Jumeaux et la Matrone, comparer l’ordre des cibles des joueurs à celui du pilote avant de modifier les adversaires. Un pilote qui apprend peut varier ses priorités et conserver des erreurs. Vérifier les variantes sur d’autres graines avant de retenir des fréquences.

Les priorités retenues pour les Jumeaux et la Matrone restent à vérifier en situation. Voir aussi [l’étude du Pilleur sur les combats longs](PILLEUR-COMBATS.md).
