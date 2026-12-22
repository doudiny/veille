# Caractéristiques dynamiques · 2b.4 bis

[Décisions v3](Veille-2b4-bis-v3.md) · [Essai dans Godot](../../README.md#essayer-les-caractéristiques-dynamiques)

## Sources et durées

[StatModifiers](../../src/stat_modifiers.gd) conserve des contributions indépendantes. La génération et l’historique gardent les valeurs tirées et celles après application du peuple. `Combat.stats()` part de ces dernières et ajoute chaque source signée avant de borner chaque résultat à zéro. Aucune limite de cumul des caractéristiques. Le plan de carte utilise ces valeurs, y compris CHC (Chance) pour les seuls critiques éligibles. CHA désigne le Charisme.

| Durée | Convention de cette version |
| --- | --- |
| `next` | La première carte acceptée utilisant cette caractéristique dans sa formule, ou sa probabilité pour CHC, consomme la source. Un refus, un aperçu ou une carte sans rapport la laisse en place. |
| `turn` | Jusqu’au prochain tour du joueur, phase ennemie et poison compris. |
| `combat` | Jusqu’à la victoire, la défaite, l’abandon ou la réinitialisation du duel. Un vol prend fin plus tôt si son propriétaire meurt. |
| `run` | Conservée à la revanche et transférable au prochain combat via `run_modifiers` avec l’instantané après nettoyage. Le parcours entre salles reste à développer. |

Une expiration retire la source. Une valeur négative ne crée pas de gain artificiel à sa disparition. Le survol de chaque attribut montre sa base, la contribution du peuple, les effets et leur durée. Les actions d’essai sont définies dans [modifier_actions.gd](../../tests/fixtures/modifier_actions.gd).

## Pactes et modèles

Les [six modèles neutres](../../data/cards/stat_pacts.json) coûtent 1, activent le bonus dès le paiement et épuisent l’exemplaire. Chaque instance possède une source distincte. Le champ `forge_amount` documente la valeur future. Le scénario [modifiers](../../tests/fixtures/modifiers_scenario.json) importe quatre modèles de la révision 2 et ajoute Élan croissant, un exemple de progression donnant +1 FOR immédiatement puis au début de chaque tour du joueur. Deux exemplaires progressent séparément.

| Pacte | Caractéristique | Base | Forge future |
| --- | --- | ---: | ---: |
| Force du colosse | FOR | +3 | +4 |
| Grâce spectrale | DEX | +3 | +4 |
| Cœur de pierre | VIT | +3 | +4 |
| Esprit éveillé | INT | +2 | +3 |
| Faveur du destin | CHC | +2 | +3 |
| Voix souveraine | CHA | +3 | +4 |

Ces cartes ne sont ni distribuées au départ normal ni offertes en butin. La distribution future des six Pactes est réservée au marchand et aux événements. Élan croissant reste un exemple d’essai.

## Vol, échange et PV

Un prélèvement enregistre la quantité disponible effectivement soustraite, l’attribut, l’instance du voleur et la capacité. `held` filtre ces trois clés. L’attaque d’essai vaut 5 plus la FOR détenue par Drain pour cette instance. La phase de dégâts applique ensuite les statuts habituels. Les ennemis n’ont aucune caractéristique propre. `release` retire toutes les sources de ce propriétaire. La mort du seul ennemi clôt le duel et libère tous les vols. Dans le scénario 2b.7, le décès d’une instance appelle `release` sur sa seule identité. Les prélèvements sont injectés par les tests.

L’échange FOR ↔ INT fige l’écart à l’activation. Les nouveaux modificateurs continuent de viser leur attribut. Au prochain tour ou à la libération, seuls les écarts de l’échange disparaissent. Un seul échange est admis à la fois, hors VIT.

Une source temporaire positive de VIT fournit 2 PV temporaires par point. Après les multiplicateurs puis l’armure, les réserves sont consommées dans leur ordre d’acquisition. Les PV réels absorbent le reste. Seule l’armure alimente le compteur de blocage. Le sacrifice ignore les protections et peut être fatal. Un vol de VIT réduit le maximum de 2 PV par point prélevé et plafonne les PV actuels sans impact ni sacrifice. La restitution remonte le maximum sans soigner.

## Sauvegarde et limites

Le champ facultatif `active.combat.modifiers` du profil v2 contient les sources et l’échange. Le signe des malus est codé par `negative` avec une quantité positive pour respecter la normalisation historique des entiers. Le lecteur contrôle les références aux Pactes épuisés, les durées, les montants et les réserves. La reprise restaure les reliquats sans activer les Pactes une seconde fois. L’absence du champ dans les anciens duels signifie qu’aucun modificateur n’est actif.

Pour [3a.2](BESTIAIRE.md#lot-3a2), le vol de VIT laisse intactes les réserves de PV temporaires. Le [contrôle des deux voleurs](../../tests/choir_checks.gd) vérifie le plafond de vie, la conservation de la réserve et le retour sans soin. Les permutations simultanées et les échanges de VIT restent à décider. Les intentions dissimulées et les contenus des annexes ne sont pas implémentés.

[Tests métier](../../tests/modifier_checks.gd) · [Contrôles en fenêtre](../../tests/duel_visuals.gd)
