# Abbaye · Diagnostic des récompenses 3a.5b.1

23 décembre 2026 · Diagnostic validé sur `main`, issu de `4cc9711` · Godot 4.8 standard · [Protocole validé](Veille-3a5.md#6-3a5b--mesurer-avant-de-régler) · [Reproduction](SIMULATION.md#campagnes-appariées-3a5b1)

**Le profil intermédiaire gagne 453 fois sur 900 avec les nouvelles récompenses, contre 433 auparavant.** Il arrive pourtant quatre fois de moins au sommet. Les défaites au boss passent de 384 à 360. Le Pilleur entre dans la plage visée de 35 à 45 % par départ. Le Mage et le Guerrier la dépassent déjà dans le témoin. Aucun réglage du jeu ou du pilote.

## Où se perdent les parties intermédiaires

Sur 900 départs avec les gains de 3a.5a, 895 atteignent le rang 8 (99,4 %), 813 le boss (90,3 %) et 453 gagnent (50,3 % des départs, 55,7 % des arrivées). Les [repères après une dizaine de parties](Veille-3a1b.md) sont respectivement 90 %, 75 %, 40 % et 53 %. Le chemin jusqu’au boss explique une grande partie de l’écart global à la cible. La moyenne masque des écarts entre les classes.

Les fractions du tableau suivant comptent les morts sur le nombre de combats engagés. Le combat d’un événement est classé selon la rencontre, même dans une salle ordinaire.

| Combat | Témoin | 3a.5a | Mortalité 3a.5a | Morts du Pilleur | Mage | Guerrier |
| --- | --- | --- | --- | --- | --- | --- |
| Ordinaire | 60/6542 | 66/6560 | 1,0 % | 29 | 26 | 11 |
| Élite | 23/333 | 21/329 | 6,4 % | 9 | 8 | 4 |
| Événement | 0/217 | 0/220 | 0,0 % | 0 | 0 | 0 |
| Boss | 384/817 | 360/813 | 44,3 % | 152 | 103 | 105 |

- **Avant le sommet**, les défaites passent de 83 à 87. Sur les 87, 54 surviennent sans victoire d’élite préalable. Ces parcours restent identiques avec les nouvelles offres.
- **Le rang 11** concentre 51 morts contre 47 auparavant. Parmi les 51, 49 ont lieu en combat ordinaire, dont 19 face aux Voix captives et 8 face à La curée. Tous rangs confondus, ces deux groupes causent respectivement 22 morts en 82 combats et 14 en 76.
- **Chez les élites**, la Matrone des fosses cause 10 morts en 60 combats et les Jumeaux du dernier office 9 en 73. À eux deux, ils comptent pour 19 des 21 morts contre les élites. Les parcours dépendent des risques choisis. Une mortalité élevée sur les chemins empruntés ne suffit pas à désigner la règle à modifier.

| Rang de la défaite | Témoin | 3a.5a | Pilleur | Mage | Guerrier |
| --- | --- | --- | --- | --- | --- |
| 1 | 0 | 0 | 0 | 0 | 0 |
| 2 | 0 | 0 | 0 | 0 | 0 |
| 3 | 0 | 0 | 0 | 0 | 0 |
| 4 | 0 | 0 | 0 | 0 | 0 |
| 5 | 1 | 1 | 0 | 0 | 1 |
| 6 | 3 | 3 | 1 | 2 | 0 |
| 7 | 1 | 1 | 1 | 0 | 0 |
| 8 | 4 | 2 | 2 | 0 | 0 |
| 9 | 2 | 3 | 2 | 0 | 1 |
| 10 | 4 | 4 | 1 | 2 | 1 |
| 11 | 47 | 51 | 22 | 21 | 8 |
| 12 | 12 | 10 | 3 | 5 | 2 |
| 13 | 6 | 10 | 5 | 3 | 2 |
| 14 | 3 | 2 | 1 | 1 | 0 |
| 15 | 384 | 360 | 152 | 103 | 105 |

## Écarts entre classes

Série 3a.5a, profil intermédiaire. Les intervalles de Wilson sont indicatifs, par classe. Ils décrivent l’incertitude d’échantillonnage parmi les graines et ne mesurent pas l’écart entre le pilote et un humain.

| Classe | Rang 8 | Boss atteint | Victoires au boss | Victoires par départ | IC 95 % par départ |
| --- | --- | --- | --- | --- | --- |
| Pilleur de tombes | 298/300 | 262/300 | 110/262 (42,0 %) | 36,7 % | 31,4 % à 42,3 % |
| Mage | 298/300 | 266/300 | 163/266 (61,3 %) | 54,3 % | 48,7 % à 59,9 % |
| Guerrier | 299/300 | 285/300 | 180/285 (63,2 %) | 60,0 % | 54,4 % à 65,4 % |

Le Pilleur et le Mage arrivent presque aussi souvent au boss (262 et 266 fois), avec 42,77 et 43,29 PV en moyenne à l’entrée, contre 53,11 pour le Guerrier. Leurs chances de vaincre une fois arrivés diffèrent de 19,3 points. Observer les choix en combat final et les PV rapportés au maximum de chaque classe avant de discuter d’un changement global de difficulté.

## Les douze artefacts en route

Le profil intermédiaire remporte 308 combats d’élite sur 273 parcours distincts. Le pilote prend chaque artefact offert et conserve sa façon habituelle de choisir ou refuser une carte. Les 627 autres parcours ne reçoivent aucun artefact d’élite. Une activation peut donner zéro ressource effective. Les valeurs ci-dessous concernent les 900 parcours intermédiaires avec 3a.5a. Les dons de boss et artefacts d’événement sont exclus de ces douze lignes.

| Artefact | Porteurs | Porteurs avec déclenchement | Déclenchements | Contribution totale |
| --- | --- | --- | --- | --- |
| Clou de cercueil | 33 | 33 | 207 | 414 dégâts bruts |
| Boucle du portier | 29 | 29 | 65 | 195 de blocage, dont 133 absorbés |
| Signet du copiste | 44 | 42 | 92 | 92 cartes piochées sur 92 prévues |
| Pain du pèlerin | 41 | 16 | 22 | 66 PV récupérés sur 66 possibles |
| Obole du quêteur | 50 | 0 | 0 | 0 PO |
| Croc du limier | 9 | 9 | 75 | 300 dégâts bruts |
| Gargouille de chevet | 23 | 11 | 22 | 110 de blocage, dont 93 absorbés |
| Missel raturé | 15 | 11 | 46 | 46 cartes piochées sur 46 prévues |
| Calice de l’hospice | 31 | 26 | 28 | 52 PV récupérés sur 140 proposés |
| Sablier des vêpres | 25 | 19 | 53 | 53 points d’énergie, dont 30 dépensés |
| Le Trésor des rois morts | 6 | 5 | 5 | 5 paliers gagnés, aucun perdu. 10 entrées en combat avec +1 DEX et +1 CHC |
| Le Balancier du beffroi | 2 | 2 | 5 | 5 points d’énergie, dont 4 dépensés |

Le **Pain du pèlerin** rend 3 PV en entrant à mi-vie ou moins. Il ne se déclenche jamais pour 25 porteurs sur 41. L’**Obole du quêteur** verse 4 PO en cas de refus des trois cartes. Le pilote intermédiaire ne refuse que 14 offres sur 7 022, aucune avec l’Obole. Sur les trois profils, elle se déclenche une fois pour 144 porteurs. Observer les refus humains avant d’en déduire son intérêt. Les deux légendaires sont trop rarement acquises en chemin pour conclure sur leur puissance.

**Exemple reproductible, Pilleur intermédiaire, graine 204.** Les deux parcours empruntent le même chemin, remportent le combat du Dévoreur de noms au rang 14 et abordent la Veuve avec 34 PV. Le témoin a 17 cartes et meurt. Avec les nouvelles offres, il en a 18, obtient l’Obole, ne touche aucune pièce grâce à elle et gagne avec 9 PV. Imputer cette victoire à l’artefact serait trompeur.

## Écarts entre boss

Victoires sur arrivées, profil intermédiaire. Les trois colonnes de droite correspondent aux récompenses de 3a.5a.

| Boss | Témoin | 3a.5a | Pilleur | Mage | Guerrier |
| --- | --- | --- | --- | --- | --- |
| Grand Sonneur | 148/304 (48,7 %) | 158/304 (52,0 %) | 36/99 (36,4 %) | 59/98 (60,2 %) | 63/107 (58,9 %) |
| Abbé sans visage | 173/245 (70,6 %) | 182/242 (75,2 %) | 50/75 (66,7 %) | 56/82 (68,3 %) | 76/85 (89,4 %) |
| Veuve aux cent cierges | 112/268 (41,8 %) | 113/267 (42,3 %) | 24/88 (27,3 %) | 48/86 (55,8 %) | 41/93 (44,1 %) |

Le profil intermédiaire réussit particulièrement souvent face à l’Abbé, surtout avec le Guerrier. La Veuve est le combat le moins souvent gagné par le Pilleur. Les boss se rencontrent sur des graines différentes. Comparer le même boss entre les deux séries évite de confondre cette distribution avec l’effet du changement de récompenses.

## Comparaison des neuf groupes

Chaque ligne porte sur 300 paires. Les écarts sont calculés avant arrondi. Les deux dernières colonnes comptent les changements d’issue à graine, profil et classe identiques.

| Profil | Classe | Témoin | 3a.5a | Écart en points | Défaite → victoire | Victoire → défaite |
| --- | --- | --- | --- | --- | --- | --- |
| Débutant | Pilleur de tombes | 26 (8,7 %) | 32 (10,7 %) | +2,0 | 7 | 1 |
| Débutant | Mage | 101 (33,7 %) | 100 (33,3 %) | -0,3 | 15 | 16 |
| Débutant | Guerrier | 123 (41,0 %) | 126 (42,0 %) | +1,0 | 17 | 14 |
| Intermédiaire | Pilleur de tombes | 104 (34,7 %) | 110 (36,7 %) | +2,0 | 21 | 15 |
| Intermédiaire | Mage | 151 (50,3 %) | 163 (54,3 %) | +4,0 | 21 | 9 |
| Intermédiaire | Guerrier | 178 (59,3 %) | 180 (60,0 %) | +0,7 | 13 | 11 |
| Expérimenté | Pilleur de tombes | 132 (44,0 %) | 130 (43,3 %) | -0,7 | 9 | 11 |
| Expérimenté | Mage | 191 (63,7 %) | 194 (64,7 %) | +1,0 | 9 | 6 |
| Expérimenté | Guerrier | 214 (71,3 %) | 213 (71,0 %) | -0,3 | 7 | 8 |

Sur 900 départs par profil, le débutant passe de 250 à 258 victoires, l’intermédiaire de 433 à 453 (+55, −35), l’expérimenté reste à 537 (+25, −25). Chez l’intermédiaire, 82 paires divergent de chemin sur la portion parcourue en commun. Une offre supplémentaire peut changer le deck et le compteur des décisions du pilote. Les variations mesurent l’ensemble des récompenses de 3a.5a.

## Comment vérifier les mesures

- Deux séries de 2 700 départs chacune, carte v6, Cloche fendue, graines 1 à 300. Chaque combinaison de graine, classe et profil figure une seule fois par série. Aucun arrêt technique. Les rencontres, PV et chemins concordent jusqu’à la première victoire d’élite incluse ou jusqu’à la fin pour les parcours sans élite vaincue.
- Les [commandes séquentielles](SIMULATION.md#campagnes-appariées-3a5b1) utilisent `tests/behavior_sim.gd`. Pour cette recette, un lanceur local temporaire répartit les appels indépendants à `run_one` sur cinq fils de la même instance Godot. Les 27 premiers parcours de chaque série ont aussi été rejoués en séquentiel. Les 54 lignes concordent intégralement. Les 2 700 témoins reproduisent tous les champs de l’ancienne version. Les 2 700 résultats de 3a.5a sont identiques avec et sans observateur, compteurs exceptés.
- Les dégâts du Clou et du Croc précèdent le blocage et le plafonnement par les PV. Les soins sont plafonnés par les PV manquants, Pain avant Calice. Les pioches supplémentaires sont imputées en fin de séquence. Pour le blocage et l’énergie, les points ordinaires sont réputés consommés avant les bonus, puis les bonus dans l’ordre des gains. Cette convention estime l’utilisation des ressources interchangeables. Elle ne prédit pas ce qui se serait passé en leur absence. Le Trésor compte les hausses de palier, y compris à l’acquisition, et les paliers disponibles à l’entrée des combats.
- Utiliser `rooms[].hp_in` après le soin d’entrée et `rooms[].hp_out` avant les soins de sortie. Le champ historique `hp` peut inclure un soin après victoire. La victoire est comptée à la mort du boss. Le harnais confirme ensuite la première offre pour vérifier la clôture de la partie. Sur les 453 victoires intermédiaires, 256 premiers dons sont des artefacts. Aucun don de boss ni essai libre ne contribue aux résultats du parcours.
- Le pilote consulte les aperçus et les intentions sans effort de lecture, accepte l’artefact gratuit et ne planifie pas son trajet en fonction de chaque artefact. Il conserve ses prises de risque et ses choix imparfaits. Il n’est pas étalonné sur les décisions observées de vrais joueurs. Les trois profils et classes partagent les graines.
- Empreinte SHA-256 des paires triées par le [comparateur](compare_campaigns.mjs) pour cette recette, `7c44981d0950c293a7c1f2027853f6ce90363bbc672ce2bb7c07c22fab266cac`. Les journaux bruts restent hors du dépôt.

## Avant tout réglage

Comparer les [parties humaines anonymes](SIMULATION.md#grille-anonyme-pour-les-parties-humaines) aux choix simulés. Relever les PV et les groupes du rang 11, la fréquence des détours vers les élites, les refus de cartes avec l’Obole et les décisions du Pilleur face à la Veuve et du Guerrier face à l’Abbé. Distinguer un défaut de lecture, une erreur de décision du pilote et un écart de puissance. Après ce diagnostic, le joueur a retenu la [distribution progressive de 3a.5b.2a](EXPLORATION.md#courbe-des-rencontres-3a5b2a). Les autres réglages restent à discuter.
