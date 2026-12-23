# Veille · Lot 2a.4 — Passifs de combinaison

Au lot 2b.6, quatorze passifs sont actifs. Seul Négociateur attend le marchand. Chaque couple classe et peuple initial possède exactement un passif fixe. Les modificateurs de caractéristiques du peuple restent applicables. Aucun passif racial ou de classe séparé, aucun trait de personnalité. Les sous-classes et reliques restent indépendantes.

## Catalogue

Les identifiants proposés utilisent les clés de classe et de peuple. Vérifier leur correspondance avec le dépôt local avant intégration.

| Identifiant | Passif | Effet |
|---|---|---|
| warrior.human | Vétéran | La première attaque du combat coûte 1 énergie de moins. |
| warrior.elf | Discipline martiale | Après un tour ennemi sans perte de PV, pioche 1 carte supplémentaire au prochain tour. |
| warrior.dwarf | Forteresse vivante | Conserve jusqu’à 4 points d’armure entre les tours. |
| warrior.orc | Soif de bataille | Chaque attaque consécutive pendant le même tour inflige 2 dégâts supplémentaires cumulatifs. |
| warrior.goblin | Combat déloyal | Depuis le lot 2b.2, ajoute 3 au premier coup de la carte d’attaque si la cible a au moins un statut négatif. Bonus unique avant multiplicateurs, sans effet sur le poison périodique. |
| rogue.human | Négociateur | Les marchandises coûtent 15 % moins cher, hors forge. |
| rogue.elf | Œil du prédateur | Ajoute 10 points de pourcentage au taux des cartes pouvant réaliser un critique. |
| rogue.dwarf | Chercheur d’or | Chaque contrat honoré rapporte 5 PO supplémentaires. |
| rogue.orc | Brutalité inattendue | Les critiques infligent 250 % des dégâts après bonus fixes, dont Feinte, avant arrondi final. |
| rogue.goblin | Opportuniste | Commence chaque partie avec 40 PO supplémentaires. |
| mage.human | Érudit | Commence chaque combat avec 2 cartes supplémentaires. |
| mage.elf | Maîtrise arcanique | La première carte du combat coûtant au moins 2 énergies coûte 1 énergie de moins. |
| mage.dwarf | Gravure runique | Chaque carte coûtant au moins 2 énergies octroie 4 points d’armure après utilisation. |
| mage.orc | Magie brutale | Les attaques infligent 2 dégâts supplémentaires tant que le Reliquaire ne possède aucune armure. |
| mage.goblin | Magie instable | Au début de chaque tour, une carte aléatoire de la main coûte 1 énergie de moins pendant ce tour. |

## Application au Reliquaire · 2b.5

Érudit et la Cloche fendue portent la première main à huit cartes. Maîtrise arcanique reste disponible tant qu’aucune carte de coût au moins 2 n’a été jouée. Le départ elfe ne contient aucune carte de ce coût. Le Serment de pierre nain en coûte 2 et déclenche Gravure runique. Magie brutale vérifie l’armure lors de chaque impact. Magie instable choisit après la pioche de début de tour, avec une remise liée à un exemplaire et conservée à la reprise. Voir [les tests](../../tests/mage_checks.gd).

## Périmètre historique du lot 2a.4

1. Vérifier l’état du lot 2a.3 et les identifiants réellement utilisés. Intégrer les 15 définitions dans un catalogue de données. Séparer les valeurs d’équilibrage des textes. Valider l’unicité et la couverture des cinq peuples initiaux pour chacune des trois classes.
2. Afficher nom et effet dès la sélection puis dans le récapitulatif. Enregistrer l’identifiant avec l’incarnation. Conserver les anciens duels à l’identique sans leur attribuer d’effet rétroactif.
3. Activer les effets compatibles avec les systèmes déjà disponibles. Signaler clairement dans l’interface et dans PROGRESS.md les effets encore en attente. Ne pas ajouter un marchand, une économie, de nouveaux combats ou des statuts uniquement pour ce lot.
4. Utiliser les mêmes calculs pour l’aperçu et la résolution. Sauvegarder les déclenchements consommés, les séquences et les réductions temporaires. Une reprise ne doit ni doubler un gain ni retirer une carte aléatoire au sort. Isoler les tests du profil réel.

## Conventions de prototype à vérifier en jouant

- Guerrier orc — trois attaques consécutives gagnent respectivement 0, 2 et 4 dégâts. Une autre carte ou la fin du tour interrompt la série. Compter une attaque multiple comme une seule carte et appliquer le bonus au premier coup par cible.
- Guerrier nain — avec 7 points restants, en conserver 4 avant les gains du nouveau tour. Avec 2, en conserver 2. Guerrier elfe — un coup entièrement absorbé ne retire aucun PV.
- Reliquaire gobelin — tirer après la pioche parmi les cartes dont le coût actuel est positif. Sans cible éligible, aucun effet. Le coût reste positif ou nul. Après rechargement conserver le même exemplaire et son coût. La remise expire à la fin du tour.
- Pilleur elfe — borner à 100 % et ne jamais rendre éligible une carte sans critique. Pilleur gobelin — attribuer les 40 PO une seule fois à la création de la partie. Négociateur concerne le marchand, la forge conserve ses prix.
- Comparer à graine identique les résultats avec et sans passif pour le Guerrier orc et le Reliquaire gobelin. Relever les dégâts supplémentaires et l’énergie effectivement économisée avant de modifier les valeurs.
