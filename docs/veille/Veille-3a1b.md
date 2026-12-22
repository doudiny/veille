# 3a.1b · Simulation comportementale et équilibrage

[Arbitrages](DECISIONS.md) · [Abbaye v3](Veille-3a1.md) · [Mesures et limites](PROGRESS.md) · [Ordre des lots](ROADMAP.md)

## Validation du 22 décembre 2026

Le joueur valide trois profils et vise environ **40 victoires contre le Grand Sonneur pour 100 incarnations commencées** dans le premier monde avec une expérience d’environ dix parties. La réussite se mesure par classe de base. Une victoire parmi les arrivées au boss est un autre indicateur.

| Profil simulé | Comportement recherché | Repère par départ |
|---|---|---:|
| Débutant | Découvre les mécaniques, privilégie la rareté et les effets immédiats, anticipe peu. | 20 à 30 % |
| Intermédiaire | Connaît sa classe après une dizaine de parties. Construit des synergies, prend des risques et peut rater une combinaison. | 35 à 45 %, autour de 40 % pour chacune des trois classes |
| Expérimenté | Anticipe les intentions et les phases, prépare ses ressources et limite les risques inutiles. | 55 à 65 % |

Pour 100 départs intermédiaires, suivre environ 90 entrées en seconde moitié (rang 8 sur 15), 75 arrivées au boss et 40 victoires, soit environ 53 % de victoires parmi les arrivées. Ces repères servent à interpréter les résultats. Le pilote ne doit jamais lire ces cibles ni chercher à les atteindre en cours de partie.

## Comportements à éprouver

- Décider avec les informations accessibles au joueur. Tenir compte de la santé, des services, de la tentation de combattre une élite, du prix et de l’intérêt de garder de l’or. Un risque doit avoir un bénéfice plausible.
- Évaluer les offres selon la rareté, le deck et les ressources. Accepter une carte séduisante malgré une synergie médiocre ou passer. Ne pas bannir les effets que le pilote précédent ignorait.
- En combat, considérer l’ordre de jeu, la pioche, les effets différés, les ressources propres aux trois classes et les intentions visibles. Accepter de perdre des PV pour accélérer une victoire, miser sur un critique ou manquer une combinaison en fonction de la situation. Éviter le bruit arbitraire et les actions illégales.
- Conserver le moteur, les rencontres, les coûts, les dés, les sauvegardes et les offres. Les décisions du pilote sont reproductibles, indépendantes des flux du jeu. Ni lecture des futurs tirages, ni recherche d’un résultat en rejouant une décision.

## Protocole de réception

1. Conserver le pilote historique de 3a.1 comme témoin. Vérifier les trois profils sur des situations identiques, le déterminisme, les actions et l’absence d’effet des aperçus. Rendre les décisions et les prises de risques explicables par graine.
2. Comparer les trois classes sur des graines communes. Compter départs, rang 8, arrivées, victoires, échecs par rang et interruptions. Publier conditions, commandes, effectifs, incertitude et limites. Garder les arrêts techniques distincts des défaites.
3. Préparer une grille anonyme de comparaison avec des joueurs réels, en particulier après une dizaine de parties. Comparer des choix à situations semblables avant d’ajuster le modèle. Sans observations humaines, qualifier les simulations d’exploratoires. Une campagne de plusieurs milliers de parcours ne remplace pas ce contrôle.
4. Confronter ensuite la difficulté aux objectifs. Aucune correction de puissance, modification du jeu, collecte automatique de données personnelles, intégration de 3a.1 sur main ou ouverture de 3a.2 dans ce lot. Les réglages, la réception et la publication restent soumis au joueur.

## Point de départ expérimental

Sur la version 3a.1 en intégration, graines 1 à 100, deux itinéraires par graine, le pilote historique gagne 8 fois sur 200 avec le Pilleur, 75 avec le Mage et 77 avec le Guerrier. Sur les 122 arrivées du Pilleur, 375 des 676 récompenses ont été vues en main sans être jouées au boss.

La sonde externe améliore le choix des récompenses et l’ordre de préparation des attaques. Le Pilleur passe de 8 à 52 victoires sur 200, puis de 11 à 54 sur les graines 101 à 200. Les deux itinéraires d’une graine sont liés. Le filtre de cette sonde écarte 21 modèles de récompenses. Il illustre une limite du témoin et ne constitue pas une stratégie humaine de référence.
