# Veille · Statuts des lots 2b.2, 2b.6 et 2b.8

## Essai isolé

Depuis la racine, lancer Godot 4.8 avec les deux arguments utilisateur.

~~~sh
godot -- --test-profile --statuses
~~~

Vérifier les mentions « STATUTS » et « PROFIL DE TEST ». La partie utilise `user://sandbox/statuses/`. Un lancement ordinaire conserve le profil permanent. Le seul argument `--test-profile` conserve le bac à sable historique. Le [scénario](../../tests/fixtures/status_scenario.json) fournit un catalogue et un deck distincts identifiés par `test.statuses`. Le lecteur normal refuse ce deck.

1. À la graine 4, choisir Guerrier gobelin et Cloche fendue. Les six cartes comprennent deux Lames toxiques, Intimidation, Brèche, Posture défensive et Parade. Chaque Lame annonce 5 dégâts.
2. Jouer Intimidation. L’attaque prévue descend de 6 à 4. Les Lames passent à 8 grâce à Combat déloyal.
3. Jouer Brèche. Les Lames annoncent 12. Jouer Posture défensive. La perte prévue passe à 3.
4. Jouer une Lame. Le Guetteur passe à 26 PV. Vérifier trois malus sous sa jauge, une protection sous celle du joueur et les infobulles. Fermer, relancer avec les mêmes arguments et reprendre. Les valeurs restent identiques.
5. Jouer la seconde Lame. Le Guetteur a 14 PV et 6 charges. Terminer le tour. Le poison retire 9 PV, laisse 5 charges et le Guetteur attaque pour 3. Le joueur passe de 62 à 59 PV. Les trois durées ont expiré.
6. Passer encore un tour. Le poison tue le Guetteur avant son attaque. La revanche remet les statuts à zéro. Tester aussi Parade pour absorber jusqu’à 5 dégâts.

Les indicateurs portent un signe + ou −, un nom ou une abréviation et une unité. « ch » compte les charges et « t » les tours. Le survol affiche le nom complet, la classification et la règle.

## Modèle et cumul

[Statuses](../../src/statuses.gd) indexe les définitions communes en lecture seule. Le [catalogue](../../data/statuses.json) est une liste de définitions. Exemple tiré du catalogue de production.

```json
{
  "id":"weakness", "name":"Faiblesse", "short":"Fai", "kind":"negative",
  "description":"Les attaques du porteur infligent 25 % de dégâts en moins jusqu’à la fin de sa phase d’action.",
  "stack":"max", "trigger":"attack", "expiry":"action_end", "factor":3, "divisor":4
}
```

Les champs sont obligatoires. L’identifiant technique est unique. `name`, `short` et `description` servent au rendu français. `kind` vaut `negative` ou `positive`. `factor` et `divisor` sont des entiers de 1 à 1 000. Le couple définit un coefficient rationnel. Les trois autres champs coordonnent le cumul, le déclenchement et la perte d’une unité.

| Identifiant | Classe | Cumul | Déclenchement | Décrément | Coefficient |
| --- | --- | --- | --- | --- | --- |
| `poison` | Négatif | `add` | `turn_start` | `after_tick` | 1/1 par charge |
| `weakness` | Négatif | `max` | `attack` | `action_end` | 3/4 |
| `vulnerable` | Négatif | `max` | `received` | `after_poison` | 3/2 |
| `resistance` | Positif | `max` | `received` | `after_poison` | 3/4 |
| `contract` | Négatif | `replace` | `death` | `enemy_end` | Prime unique |
| `rage` | Positif | `add` | `impact` | `combat_end` | +X par impact |

Rage s’ajoute au montant de chaque impact d’attaque avant les multiplicateurs, y compris critiques. Elle persiste jusqu’à la fin du combat, sans compteur de tours. Aucun effet sur Poison ou sacrifice. Le Porte-cercueil reçoit 2 à la chute. Le joueur est couvert par une carte de test isolée. Les decks existants restent identiques.

Chaque combattant possède un dictionnaire indépendant. Une entrée associe l’identifiant à `{"value":3,"source":"player"}`. Les sources du duel sont `player` et `watcher`. Une valeur calculée nulle ne pose aucun statut. Le poison additionne les charges et mémorise la dernière source. Contrat remplace la durée, même en cas d’égalité, sans paiement ni expiration. Une durée `max` conserve la plus grande valeur et sa source, avec priorité à l’ancienne en cas d’égalité. La réapplication ne multiplie jamais l’intensité. À zéro, l’entrée disparaît.

## Ordre exact d’un tour

En [groupe](COMBAT.md), chaque acteur possède ses propres états. Répéter seulement la phase de chaque ennemi, de gauche à droite. Décrémenter tous les Contrats après le dernier acteur, puis résoudre une seule transition vers le tour du joueur. Un Poison mortel annule l’action de son porteur. Les primes différées survivent aux sauvegardes entre acteurs.

Le porteur est le combattant affecté. Les déclenchements suivent sa propre phase.

1. Pendant la main du joueur, les effets de carte s’appliquent immédiatement dans l’ordre du tableau. Le résolveur projette les deux dictionnaires sur des copies locales. Une Vulnérabilité posée avant un coup s’applique à ce coup. Posée après, elle profite seulement aux coups suivants.
2. À la fin de l’action du joueur, défausser la main et diminuer sa Faiblesse. Une Faiblesse appliquée au Guetteur conserve sa durée.
3. Début du tour du Guetteur. Résoudre son poison avec les protections, la Vulnérabilité et l’armure encore présentes. Retirer une charge même si tout a été absorbé. À zéro PV, conclure immédiatement le duel.
4. Diminuer la Vulnérabilité et la Résistance du Guetteur, puis effacer son reliquat d’armure. Il attaque avec sa Faiblesse et les modificateurs reçus par le joueur. Une mort interrompt la transition. Après la phase d’attaque complète, diminuer la Faiblesse du Guetteur puis son Contrat. La mort sous Contrat, même par Poison pendant cette phase, verse la prime avant clôture. Une invocation ne paie rien. Un crédit d’énergie de phase ennemie s’applique une fois après renouvellement si le combat continue.
5. Début du tour du joueur. Même ordre pour son poison, la perte d’une charge, la vérification de survie et les durées défensives. La Résistance a donc couvert la phase ennemie et le poison du joueur. Résoudre la conservation éventuelle du blocage restant, renouveler l’énergie et piocher. Une perte de PV pendant la transition empêche le bonus de pioche elfe.

Les durées décrivent le nombre de passages restants au point d’expiration du porteur. Une durée de Vulnérabilité ennemie couvre le reste de la main actuelle et le poison du Guetteur, puis prend fin avant son action. Une durée de Faiblesse ennemie couvre son action entière. Aucun compteur ne diminue simplement parce qu’une carte est jouée.

## Calcul et provenance

Après la formule entière de la carte, ajouter les bonus fixes. Combat déloyal utilise la classification des statuts de la cible et ajoute 3 au premier coup de la carte d’attaque si au moins un statut est négatif. Plusieurs malus ne donnent qu’un bonus. Le poison est un dégât périodique, sans attaque jouée, bonus de carte, Faiblesse de la source ni critique.

Multiplier par la Faiblesse de l’attaquant pour une attaque, puis par la Vulnérabilité et la Résistance du porteur ciblé. Effectuer une seule division entière à la fin des multiplicateurs. Exemple avec 20 dégâts, les trois modificateurs et 5 d’armure, le calcul donne ⌊20 × 3/4 × 3/2 × 3/4⌋ = 16 puis 11 PV retirés. Les statistiques mesurent les PV effectivement perdus, excédent exclu. Le poison infligé au Guetteur contribue aux dégâts, au plus gros coup et à l’élimination éventuelle.

`Combat.last_damage` décrit le dernier impact par `kind`, `source`, `target`, `instance_id` (−1 sans carte), `amount`, `absorbed` et `hp_lost`. Les origines utilisées sont `card_attack`, `enemy_attack` et `poison`. Les origines `retaliation`, `relic`, `sacrifice`, `environment` sont réservées. Les multiplicateurs sont ignorés pour un sacrifice. Aucun paiement de PV n’est introduit dans ce lot.

## Sauvegarde

La v2 accepte les champs facultatifs `player_statuses`, `enemy_statuses` et `enemy_block` dans `active.combat`. Un dictionnaire vide ou une armure ennemie nulle est omis. L’absence de champs dans les combats v1 migrés ou v2 antérieurs restitue les valeurs vides. La copie des états contient quantité et source. Un statut inconnu ou invalide verrouille la lecture et préserve les fichiers.

Les sauvegardes se font entre les actions complètes, jamais à mi-transition. La restauration affecte directement les états et les compteurs sans rejouer de phase. Le dernier impact est transitoire. La cause d’une mort par poison est inscrite dans l’historique. La sauvegarde du scénario n’est destinée qu’au profil de test.

## Ajouter et tester un statut

1. Ajouter une définition unique et ses textes à la liste. Pour un autre multiplicateur, réutiliser un triplet de phases existant. Un comportement inédit exige un déclencheur explicite dans `Statuses` et son appel dans `Combat`. Le seul traitement périodique pris en charge aujourd’hui est celui du poison.
2. Employer `apply_status` dans un catalogue de test avec un identifiant connu, une formule et éventuellement `target`. Vérifier la classification, la durée, le survol et les valeurs calculées avant et après l’action.
3. Étendre [status_checks.gd](../../tests/status_checks.gd) avec les cas d’ordre, de renouvellement, de mort et de reprise. Lancer `godot --headless --script tests/check.gd`, puis `godot --script tests/render_passives.gd`. Vérifier le marqueur « OK / 6 statuts » ainsi que les 1 000 duels historiques. Les fichiers de référence de 2b.1 restent en lecture seule.
