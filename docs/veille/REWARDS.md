# Récompenses de combat · 2c.2b

[Décisions](Veille-2c2b.md) · [Données](../../data/rewards.json) · [Tirages](../../src/rewards.gd) · [Aventure](../../src/journey.gd) · [Écran](../../src/abbey_view.gd)

## Gains et choix

Les bornes d’or sont inclusives, avec tirage entier uniforme. La catégorie est celle du lieu de combat dans le graphe. Le même groupe peut servir à plusieurs catégories. L’office noyé remplace la composition d’une salle ordinaire. Une élite ou un mini-boss verse son or puis ramène à la carte, sans écran dédié, carte ou fragment. La finale de laboratoire conserve sa conclusion de test sans paiement de boss.

| Salle | Monde 1 | Monde 2 | Monde 3 |
| --- | ---: | ---: | ---: |
| Ordinaire | 10–15 | 15–20 | 20–25 |
| Élite | 20–30 | 30–40 | 40–50 |
| Mini-boss | 30–45 | 45–60 | 60–75 |
| Boss réel, réservé | 50–75 | 75–100 | 100–125 |

Les primes déjà versées restent acquises. La salle verse une seule fois son or à la victoire. En combat ordinaire, le joueur peut prendre un exemplaire ou passer sans compensation. Le bouton Deck conserve l’offre et le focus de carte. Un double clic ou une reprise après décision ne peut plus déclencher la prise.

Un test de fragment à 30 % par victoire ordinaire. Faute d’inventaire, le profil d’essai conserve dans l’historique de l’incarnation `fragment_rolls` par lieu, avec le modèle source ou une chaîne vide en cas d’échec. Aucun objet utilisable. Choix provisoire à confirmer pour un groupe — tirage uniforme parmi les membres initiaux vaincus, doublons compris. La victoire exige leur élimination. Leur ordre de placement est stable, même si des invocations réoccupent des places.

## Reproductibilité et sauvegarde

Le hasard local utilise graine, version de règle, révision du catalogue, monde, identifiant du lieu et fonction. Or, fragment, source, rareté et modèle de chaque emplacement disposent de tirages séparés. Les trois rangs sont fixés avant la sélection. Les deux premiers emplacements resteront généraux. Une future voie pourra modifier le vivier du troisième par un tirage séparé à 50 %. Aucune spécialisation active ici.

Le reçu `active.journey.visits[lieu].loot` porte l’identité de l’incarnation et du lieu, les versions, le montant payé, les primes de la salle et, si applicable, la Chance, le résultat du fragment et les emplacements ordonnés avec rang tiré et rang proposé. L’identité de l’incarnation ne sert pas au hasard. Les choix restent dans `offers` et la décision dans `reward` (absente en attente, chaîne vide pour passer). Le versement, le reçu et la sortie du combat sont sauvegardés ensemble par ProfileStore. La décision et la création éventuelle d’un exemplaire forment la seconde écriture atomique. Au chargement, les données du reçu sont contrôlées sans nouveau tirage. Une ancienne offre sans reçu reste vérifiée par le générateur historique et verse encore ses 5 PO à la décision, pour les graphes v1 et v2.

## Raretés et transition

Après le retrait des effets de combat, utiliser la Chance effective restante. Sur 10 000 unités, chaque point d’écart à 10 déplace −90, +75 et +15 unités entre communes, rares et légendaires. Convention technique aux extrêmes — limiter le transfert au stock commun, en attribuer 5/6 aux rares avec arrondi au plus proche puis le reste aux légendaires. La Chance elle-même reste inchangée.

Un modèle de classe éligible est tiré uniformément dans son rang par identifiant trié, sans doublon. Si besoin, chercher d’abord les rangs inférieurs du plus proche au plus éloigné puis les supérieurs. Épuisement du vivier possible, même avec zéro carte le joueur peut passer. Les candidats sont indépendants des cartes possédées. Les cartes neutres, de peuple, funéraires et les sorts interdits sont exclus.

Les révisions jouables emploient uniquement une liste explicite de cartes de départ, traitées comme communes pour cet essai. Cette convention locale ne change aucune définition du catalogue. La Chance influe déjà sur les rangs tirés. Elle ne peut pas produire de rare ou de légendaire jouable tant que les modèles correspondants manquent.

## Résultats statistiques

[Essai reproductible](../../tests/reward_stats.gd) avec Godot 4.8, graines 1 à 100 000, lieu 1c, Chance 10. Pour chaque monde, comparer 100 000 offres du catalogue isolé de neuf modèles (trois de chaque rang) à 100 000 offres du Pilleur de révision 4 avec les mêmes clés de tirage. Les mondes 2 et 3 sont simulés uniquement. Les fréquences par emplacement portent sur 300 000 cartes par monde.

| Monde | Communes | Rares | Légendaires | Offres avec ≥ 1 légendaire observées / attendues | Fragments | Or moyen |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 75,001 % | 23,025 % | 1,974 % | 5,819 % / 5,8808 % | 29,915 % | 12,489 |
| 2 | 65,008 % | 30,976 % | 4,016 % | 11,617 % / 11,5264 % | 29,922 % | 17,496 |
| 3 | 54,843 % | 38,087 % | 7,069 % | 19,775 % / 19,5643 % | 29,888 % | 22,504 |

Le catalogue complet de test n’a nécessité aucune substitution. Avec le catalogue jouable, 100 % des cartes proposées sont communes provisoires, 0 % rares et 0 % légendaires. Respectivement 74 998, 104 975 et 135 470 substitutions sur 300 000 emplacements par monde. Les diagnostics distinguent `rolled` et `rank`.

[Tests métier](../../tests/reward_checks.gd) et [contrôles en fenêtre](../../tests/reward_visuals.gd). Voir le [guide de test](../../README.md#tester-les-récompenses).
