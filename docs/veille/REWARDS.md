# Récompenses de combat · jusqu’au lot 3a.5a

[Décisions](Veille-2c2b.md) · [Données](../../data/rewards.json) · [Tirages](../../src/rewards.gd) · [Aventure](../../src/journey.gd) · [Écran](../../src/abbey_view.gd)

## Gains et choix

**Nouvelles aventures de test avec `special`.** Le [tirage](../../src/special_rewards.gd) suit la [fiche 3a.5a](Veille-3a5.md). Une victoire d’élite crédite 20 à 30 PO, avec 50 % de chance de fragment. Les trois cartes et la relique unique se décident séparément puis se confirment ensemble. L’Obole du quêteur rapporte 4 PO en passant les cartes, même si on l’accepte sur cet écran. Ce bonus vaut aussi en salle ordinaire ou après un combat événementiel avec offre de cartes.

Au sommet, le joueur récupère tous ses PV, 50 à 75 PO et un fragment garanti. Il choisit un seul des trois dons proposés, caractéristique +2 ou +3 ou relique. La confirmation inscrit le gain dans l’historique et termine le parcours. Le [combat d’essai](../../src/relic_trial.gd) et ses revanches restent en mémoire. La Spécialisation sera ajoutée au lot 4 dès la fin du premier monde.

Les [douze reliques](../../data/relics.json) sont passives. Le catalogue peut grandir sans plafond de possession. Seuls les modèles acquis ou déjà présentés dans la même offre sont écartés. Une relique refusée reste admissible, sans relance de l’offre courante.

### Versions précédentes et reprises sans `special`

En [3a.4](Veille-3a4.md), la victoire au sommet de la v6 clôt l’aventure de test et enregistre un fragment garanti dans l’historique. Le Grand Sonneur donne Dernier glas, l’Abbé donne Souvenir et la Veuve donne Dernière bénédiction. Le lieu et la source distinguent ces gains de ceux des rencontres facultatives. Les cierges invoqués ne donnent aucun gain propre. Les autres récompenses de boss attendent 3a.5.

Le [lot 3a.3b](Veille-3a3b.md#un-gain-annoncé-avant-le-risque) ajoute une relique unique à chacune des trois victoires événementielles. Les issues pacifiques gardent leurs gains de 3a.3.

En [3a.3](Veille-3a3.md), une victoire événementielle donne les gains ordinaires et un fragment garanti qui remplace le tirage à 30 %. L’historique et le parcours actif conservent dans `fragments` le lieu et la source. La paix aux trois cierges accorde uniquement la lanterne, le fragment et la révélation narrative. L’activation des fragments reste prévue en 3b. La lanterne, elle, soigne déjà de 15 PV à la première victoire en vie sous 25 % des PV du monde, y compris celle de son acquisition.

Le [lot 3a.1](Veille-3a1.md) conserve seulement les élites pour les nouvelles aventures. Les lignes de mini-boss restent nécessaires aux reprises v1 et v2. Les aventures antérieures à 3a.5a conservent les règles ci-dessous.

Les bornes d’or sont inclusives, avec tirage entier uniforme. La catégorie est celle du lieu de combat dans le graphe. Le même groupe peut servir à plusieurs catégories. L’office noyé remplace la composition d’une salle ordinaire. Une élite verse son or puis ramène à la carte, sans écran dédié, carte ou fragment. La même règle s’applique aux mini-boss des cartes historiques. La victoire finale clôt le parcours de test sans paiement en or.

| Salle | Monde 1 | Monde 2 | Monde 3 |
| --- | ---: | ---: | ---: |
| Ordinaire | 10–15 | 15–20 | 20–25 |
| Élite | 20–30 | 30–40 | 40–50 |
| Mini-boss, v1 et v2 uniquement | 30–45 | 45–60 | 60–75 |
| Boss, monde 1 à partir de 3a.5a | 50–75 | 75–100 | 100–125 |

Les primes déjà versées restent acquises. La salle verse une seule fois son or à la victoire. En combat ordinaire, le joueur peut prendre un exemplaire ou passer sans compensation. Le bouton Deck conserve l’offre et le focus de carte. Un double clic ou une reprise après décision ne peut plus déclencher la prise.

Un test de fragment à 30 % par victoire ordinaire. Faute d’inventaire, le profil d’essai conserve dans l’historique de l’incarnation `fragment_rolls` par lieu, avec le modèle source ou une chaîne vide en cas d’échec. Aucun objet utilisable. Pour un groupe, tirage uniforme confirmé parmi les membres initiaux vaincus, doublons compris. La victoire exige leur élimination. Leur ordre de placement est stable, même si des invocations réoccupent des places.

## Reproductibilité et sauvegarde

**Enquête graine 2.** Trois nouvelles aventures, carte v2, Cloche fendue, monde 1, chemin `0a → 1c`, rencontre ordinaire `dernier_office`, troupe initiale `[bell_ringer]`. L’ancien préfixe `reward/1/{catalogue}/2/1/1c/` incluait indirectement la classe. Révision 2 du Guerrier, 12 PO sans fragment. Révision 3 du Reliquaire, 14 PO sans fragment. Révision 4 du Pilleur, 13 PO et un fragment du Sonneur, plus 10 PO de Contrat sur le parcours testé.

Les nouveaux reçus v2 utilisent le préfixe commun `reward/2/2/1/1c/` (version, graine, monde, lieu), puis `gold`, `fragment`, `source` ou `rank/i`. Résultat vérifié pour chaque classe, 14 PO sans fragment. Seul le choix des modèles ajoute `catalog/{révision}/model/i`. La Chance modifie les seuils des rangs. Les anciennes offres v1 restent figées, y compris une offre provisoire du Guerrier déjà payée. Les salles futures utilisent la version 2. Or, fragment, source, rareté et modèle de chaque emplacement disposent de tirages séparés. Les trois rangs sont fixés avant la sélection. Les deux premiers emplacements resteront généraux. Une future voie pourra modifier le vivier du troisième par un tirage séparé à 50 %. Aucune spécialisation active ici.

Le reçu `active.journey.visits[lieu].loot` porte l’identité de l’incarnation et du lieu, les versions, le montant payé, les primes de la salle et, si applicable, la Chance, le résultat du fragment et les emplacements ordonnés avec rang tiré et rang proposé. L’identité de l’incarnation ne sert pas au hasard. Les choix restent dans `offers` et la décision dans `reward` (absente en attente, chaîne vide pour passer). Le versement, le reçu et la sortie du combat sont sauvegardés ensemble par ProfileStore. La décision et la création éventuelle d’un exemplaire forment la seconde écriture atomique. Au chargement, les données du reçu sont contrôlées sans nouveau tirage. Une ancienne offre sans reçu reste vérifiée par le générateur historique et verse encore ses 5 PO à la décision, pour les graphes v1 et v2.

## Raretés et transition

Après le retrait des effets de combat, utiliser la Chance effective restante. Sur 10 000 unités, chaque point d’écart à 10 déplace −90, +75 et +15 unités entre communes, rares et légendaires. Convention technique aux extrêmes — limiter le transfert au stock commun, en attribuer 5/6 aux rares avec arrondi au plus proche puis le reste aux légendaires. La Chance elle-même reste inchangée.

Exemple de la transmission — au monde 1, CHC 12 déplace 180 unités des communes vers les rares et les légendaires. Les probabilités par emplacement passent de 75 / 23 / 2 % à 73,2 / 24,5 / 2,3 %. Ce calcul laisse intacts le montant d’or et le taux de fragment. Le barème des critiques et celui du D20 sont indépendants.

Un modèle de classe éligible est tiré uniformément dans son rang par identifiant trié, sans doublon. Si besoin, chercher d’abord les rangs inférieurs du plus proche au plus éloigné puis les supérieurs. Épuisement du vivier possible, même avec zéro carte le joueur peut passer. Les candidats sont indépendants des cartes possédées. Les cartes neutres, de peuple, funéraires et les sorts interdits sont exclus.

Le Guerrier v2 tire exclusivement parmi ses 12 communes, 8 rares et 4 légendaires. Le Reliquaire v3 tire parmi ses [12 communes, 12 rares et 5 légendaires](MAGE.md#suite-de-la-conception). La révision 4 du Pilleur tire parmi ses [16 communes, 16 rares et 5 légendaires](PILLEUR.md#récompenses-générales). Le prototype historique v1 garde ses communes provisoires. Les Malédictions sont exclues des tirages.

**Reprise du Reliquaire.** Les nouvelles offres ordinaires du Reliquaire portent `pool_version = 1` dans le reçu v2. Les anciens reçus provisoires sans ce champ conservent leurs trois modèles de départ. [Les contrôles de reprise](../../tests/mage_reward_checks.gd) couvrent les offres en attente, prises et passées ainsi que les salles quittées, sur les deux révisions de la carte. Une reprise conserve le paiement et l’ordre affiché.

**Reprise du Pilleur.** Le reçu v2 des nouvelles offres porte aussi `pool_version = 1`. Les modèles de départ restent utilisables pour [relire les offres provisoires](../../tests/rogue_reward_checks.gd). Ne jamais recomposer une offre déjà enregistrée. Les dépenses en combat modifient le solde, sans soustraire les primes de l’historique. Une copie du combat ne constitue pas une acquisition permanente.

## Résultats statistiques

[Essai reproductible](../../tests/reward_stats.gd) avec Godot 4.8, graines 1 à 100 000, lieu 1c, Chance 10. Pour chaque monde, comparer 100 000 offres du catalogue isolé de neuf modèles (trois de chaque rang) à 100 000 offres du Guerrier, 100 000 du Reliquaire et 100 000 du Pilleur de révision 4 avec les mêmes clés de tirage. Les mondes 2 et 3 sont simulés uniquement. Les fréquences par emplacement portent sur 300 000 cartes par monde.

| Monde | Communes observées / prévues | Rares | Légendaires | Offres avec ≥ 1 légendaire observées / attendues | Fragments | Or moyen |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 75,075 % / 75 % | 22,888 % / 23 % | 2,037 % / 2 % | 5,999 % / 5,8808 % | 30,019 % | 12,502 |
| 2 | 64,989 % / 65 % | 30,952 % / 31 % | 4,059 % / 4 % | 11,679 % / 11,5264 % | 29,997 % | 17,508 |
| 3 | 54,940 % / 55 % | 38,053 % / 38 % | 7,007 % / 7 % | 19,574 % / 19,5643 % | 29,902 % | 22,507 |

Les taux par rareté du tableau sont identiques après sélection pour les trois classes. Les 24 modèles du Guerrier, les 29 du Reliquaire et les 37 du Pilleur sont apparus dans chaque monde. Aucune substitution sur les trois catalogues actuels ni sur le catalogue de test.

| Monde simulé | Communes par classe | Rares | Légendaires | Offres avec au moins une légendaire |
|---|---:|---:|---:|---:|
| 1 | 225 225 | 68 664 | 6 111 | 5 999 |
| 2 | 194 968 | 92 855 | 12 177 | 11 679 |
| 3 | 164 821 | 114 159 | 21 020 | 19 574 |

Chaque classe a reçu 900 000 emplacements sur les trois mondes. La distribution seule ne mesure pas la puissance en combat. Voir aussi les [essais économiques du Pilleur](PILLEUR.md#observations-du-lot-2c2e).

Le témoin historique du Pilleur utilise 100 % de communes provisoires, avec 74 775, 105 032 et 135 179 substitutions sur 300 000 emplacements par monde. Les diagnostics distinguent `rolled` et `rank`.

[Tests métier](../../tests/reward_checks.gd) et [contrôles en fenêtre](../../tests/reward_visuals.gd). Voir le [guide de test](../../README.md#tester-les-récompenses).
