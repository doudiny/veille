# Lot 3a.3b · Combats facultatifs et dernière action

Le 22 décembre 2026, le joueur valide ce lot après la [livraison 3a.3](Veille-3a3.md). Le périmètre s’arrête avant les nouvelles finales. Les valeurs décrivent la cible du lot. Voir le [suivi](PROGRESS.md) pour l’état jouable.

## Un gain annoncé avant le risque

Chaque victoire ci-dessous donne une relique exclusive jusqu’à la fin de l’incarnation, sans remplacer l’artefact initial. Annoncer son nom et son effet avant l’engagement. Le butin ordinaire, le fragment garanti et l’objet narratif restent acquis selon les règles de [3a.3](BESTIAIRE.md#rencontres-événementielles).

| Victoire en aventure | Relique | Effet par combat |
|---|---|---|
| Sonneur noyé à 58 PV | Éclat de bronze | La troisième attaque jouée inflige 8 dégâts supplémentaires, une seule fois dans le combat. |
| Frère sans visage | Sceau des oubliés | Piocher 2 cartes supplémentaires au début du deuxième tour. |
| Dernier fidèle | Serment brisé | Réduire de 6 les premiers dégâts qui devraient entamer les PV, une fois dans le combat. |

La paix aux trois cierges conserve La dernière flamme et le fragment, sans Serment brisé. La lanterne rend jusqu’à 15 PV à la première victoire du monde en vie strictement sous 25 % des PV maximum. Le départ libre, la confession, une défaite et les essais de galerie ne donnent aucune des trois nouvelles reliques.

Vérifier l’unicité du gain et le suivi des usages en sauvegarde. Compter les attaques jouées séparément du secret des trois coups du Sonneur. Contrôler les impacts multiples, l’armure qui absorbe tout, le passage au deuxième tour, la fin d’incarnation et la reprise des anciennes parties. Une offre ou une récompense passée ne doit pas être recalculée.

## Laisser finir le combat

Enregistrer immédiatement le résultat, puis laisser voir l’attaque, l’impact, les valeurs et la chute du dernier adversaire ou du personnage. Viser 200 à 900 ms pour la mort selon le geste, puis environ 300 ms de pause. Assombrir progressivement le champ de bataille et ouvrir une fenêtre par-dessus. Empêcher les nouvelles actions de combat pendant la transition. Préserver les choix et éviter tout double paiement après interruption.

- En victoire, présenter les gains réellement obtenus et, lorsqu’elle existe, l’offre de trois cartes avec possibilité de passer. Respecter les issues propres aux élites, au boss et aux duels.
- En défaite, garder le dernier adversaire visible et rappeler la cause, l’étape atteinte et le parcours de l’incarnation. Permettre de poursuivre.
- En reprise, revenir au résultat enregistré sans rejouer le coup. Les animations ne commandent aucun tirage ou versement.

## Lire chaque impact

Superposer au geste des effets courts en gravure animée. Orienter l’entaille au contact. En critique, l’élargir avec des éclats et une légère secousse. Distinguer les frappes multiples. Sur la cible concernée, afficher un bouclier bleu translucide à l’obtention d’armure, des étincelles au blocage et une fracture à la rupture. Réserver des particules ascendantes au soin, des volutes au poison, une pulsation rouge à la Rage, des éclats aux sorts et un symbole bref aux malus. Couvrir les deux camps. Prévoir une option pour réduire les effets et les secousses.

## Recette attendue

Godot 4.8 standard sur profils isolés. Vérifier le moteur et les sauvegardes avec la suite générale, puis les interactions à 1280 × 720, 1600 × 900 et 1920 × 1080. Observer une victoire par attaque, une résolution indirecte, une défaite et la reprise d’une récompense. Contrôler les trois reliques, leurs alternatives pacifiques et le mode réduit. Les simulations ne valent pas décision d’équilibrage.

## Essai du 22 décembre 2026

Base documentaire `30b101c`. Le joueur a validé les reliques, les dialogues, les effets et les corrections de présentation du Mage. Le lot est intégré sur `main`.

1. Depuis **F5 → Bestiaire → Événements**, choisir un adversaire puis **Choisir mon personnage**. Comparer les coups, le blocage et la fin du duel avec et sans **Effets réduits**. L’option vaut pour la session.
2. Sur une aventure v5, graine 2, répondre par trois coups au puits 2a et rejoindre le beffroi 8a. Après la victoire, vérifier le gain dans le Journal puis survoler **Reliques** pendant le prochain combat.
3. Sur la même graine, écouter au confessionnal 10c. Sur la graine 3, éteindre les cierges en 14c pour combattre. Les [parcours de 3a.3](Veille-3a3.md) permettent aussi de comparer les issues pacifiques.

### Vérifier le choix du Mage

Sur la copie d’intégration, démarrer avec **F5** sur profil de test, choisir le Mage et la Cloche fendue. Avec **Nouvelle graine**, chaque clic avance d’une unité. Les deux parcours suivants utilisent une nouvelle aventure v5.

- **Graine 3**. Gagner en 1c et prendre la première récompense. **Encre vive** coûte 1 énergie et inflige 6 dégâts immédiatement ou 18 après 1 tour. Rejoindre 2b et glisser le sort sur le Guetteur. Les deux grandes cartes apparaissent après le ciblage. Annuler avec Échap, le clic droit ou le bouton, puis recommencer et cliquer sur la carte souhaitée. L’énergie est débitée une seule fois au choix.
- **Graine 5**. Gagner en 1e et prendre la première récompense. **Orage en bouteille** coûte 1 énergie et frappe automatiquement après 1 tour. Le jeu lance alors un D20 ajusté par la Chance. Les dégâts de base valent 8 plus la moitié du résultat ajusté, arrondie vers le bas. En 2e, la carte est dans la main de départ. La plage affichée tient compte des modificateurs. Le détail du deck donne l’exemple d’un résultat ajusté de 13, soit 14 dégâts avant modificateurs.

### Points à apprécier en jeu

- L’[Éclat de bronze](../../src/event_relics.gd) ajoute 8 après les multiplicateurs, au premier impact sur une seule cible. Une attaque de zone touche ainsi la première cible admissible avec le bonus. Une incantation garde le rang de son lancement.
- Le Sceau des oubliés ajoute deux pioches au début du tour 2. Le Serment brisé attend que les protections soient dépassées. Il couvre le poison et exclut les sacrifices volontaires. Si les premiers dégâts aux PV sont inférieurs à 6, le reliquat est perdu.
- Le [dialogue](../../src/combat_result_view.gd) attend la fin du dernier geste puis 300 ms avant son apparition progressive. La victoire le place à droite et la défaite à gauche. Sauvegarder le résultat avant ce délai permet de revenir directement à l’offre enregistrée. Reprendre une ancienne partie ne redistribue aucun gain passé.

### Contrôles sur profil isolé

Depuis la racine du projet, avec Godot 4.8 standard et les assertions actives. Le pilote du lot enregistre la régression générale avec `node tools/veille.mjs test`. Commandes complémentaires reproductibles sur la copie d’intégration.

```sh
godot --headless --script tests/relic_checks.gd
godot --headless --fixed-fps 60 --disable-vsync --script tests/duel_visuals.gd
godot --fixed-fps 60 --disable-vsync --script tests/reward_visuals.gd -- --test-profile
godot --fixed-fps 60 --disable-vsync --script tests/event_visuals.gd -- --test-profile
godot --fixed-fps 60 --disable-vsync --script tests/impact_visuals.gd -- --test-profile
godot --fixed-fps 60 --disable-vsync --script tests/mage_general_visuals.gd -- --test-profile
godot --fixed-fps 60 --disable-vsync --script tests/feedback_visuals.gd -- --test-profile
godot --headless --script tests/behavior_sim.gd -- 300 1 intermediate all summary 5
```

Les contrôles ciblés passent. Les suites en fenêtre couvrent les trois tailles. La suite des impacts prépare certains seuils de PV, puis joue la dernière action par les commandes de combat. Elle vérifie notamment le poison, la reprise pendant la chute, la défaite, les dialogues sans choix de cartes, la revanche et le Guetteur en groupe à la graine 5. Le ressenti du rythme reste à valider par le joueur.

La [suite de choix du Mage](../../tests/feedback_visuals.gd) couvre huit scénarios par résolution sur une main préparée en 3a de la graine 5. Les trois sorts à Dualité conservent le ciblage, le paiement et la reprise. Sur le deuxième ennemi, les 18 dégâts différés laissent 2 PV. Les quatre cartes en pioche imposent un mélange à la cinquième pioche, l’exemplaire reste unique. La vérification des deux routes de récompense utilise les offres du jeu avec la première salle résolue par le pilote de test.

### Simulation intermédiaire

Abbaye v5 avec Cloche fendue, graines 1 à 300 par classe. Aucun parcours invalide et aucune limite atteinte.

| Classe | Arrivées au boss | Victoires en 3a.3 | Victoires en 3a.3b |
|---|---:|---:|---:|
| Pilleur de tombes | 264 | 77 | 70 (23,3 %) |
| Mage | 266 | 146 | 149 (49,7 %) |
| Guerrier | 287 | 174 | 178 (59,3 %) |
| Ensemble | 817 | 397 | 397 (44,1 %) |

Le total stable masque les écarts par classe. Le Pilleur perd 194 des 264 combats contre le boss. Cette comparaison seule ne permet pas d’attribuer la baisse à une relique. Aucun réglage de difficulté dans ce lot.
