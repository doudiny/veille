# Veille · Moteur de cartes

## Catalogue général · 2c.2c

La révision de départ 2 charge en complément [warrior_general_v1.json](../../data/cards/warrior_general_v1.json). Le chargeur valide et fige les modèles ensemble, conserve l’ordre de départ et expose la liste séparée `general` au tirage. Les révisions historiques du deck et la version du profil restent intactes. La [version du reçu](REWARDS.md) évolue indépendamment.

Les formules acceptent les sources d’état `attacks`, `sacrificed` et `block`. Le plafond `cap` limite le terme ajouté avant les passifs. `double_if` agit sur la base et `kill_energy` suit le coup fatal. Les opérations `sacrifice`, `energy`, `reaction` et `attack_boost` sont ordonnées. Une pioche `before_discard` précède la mise en défausse de l’exemplaire joué. Les conditions portent sur les attaques antérieures ou la présence d’un ennemi vivant faible.

L’état facultatif `turn_effects` conserve compteurs, réactions par exemplaire, charges restantes et nombre de cartes à piocher. Les sources sont vérifiées à la lecture. Les cibles des réactions sont les acteurs de la file ennemie sauvegardée. Aucun effet ne dépend du rendu. Voir les [cas de recette](../../tests/general_checks.gd).

## Consultation · 2c.2a

[DeckIndex](../../src/deck_index.gd) construit une projection par exemplaire avec le catalogue de la sauvegarde ou celui du scénario actif. Hors combat, le deck appartient à l’incarnation. L’aperçu prend les caractéristiques du personnage, son passif initial et zéro armure. En combat, `Combat.plan_instance` partage le calcul du moteur. Sans cible unique, la projection ordinaire exclut les statuts individuels des adversaires. Les incantations utilisent leur cible et le calcul de résolution. Les Pactes renvoient à leurs exemplaires sources déjà épuisés.

L’identifiant croissant de création donne l’ordre d’acquisition et départage les doublons. Le modèle actuel de chaque exemplaire reflète les transformations. La fiche conserve la référence d’amélioration lorsqu’elle existe. Les catalogues actuels ne fournissent ni rareté ni définition d’amélioration future. Aucun niveau ou effet supplémentaire n’est déduit. Une carte propre au combat peut figurer dans ses piles sans entrer dans le deck de l’incarnation. Ce cas est simulé dans les tests.

[DeckView](../../src/deck_view.gd) utilise les boutons de carte existants. La pioche est copiée puis rangée par identifiant avant tout tri de présentation. Son onglet s’ouvre par nom. Les filtres et le tri ne travaillent que sur les projections. La fenêtre désactive temporairement le traitement de la scène de jeu et conserve son écran, sa sélection et ses décisions. Aucune action métier, écriture de sauvegarde ou consommation aléatoire à l’ouverture, pendant la consultation ou à la fermeture.

## Du catalogue au duel

| Composant | Rôle |
| --- | --- |
| [CardCatalog](../../src/card_catalog.gd) | Lit la révision demandée, valide les deux documents, développe la composition dans l’ordre et conserve en mémoire des définitions en lecture seule. |
| [CardInstance](../../src/card_instance.gd) | Crée et contrôle les exemplaires sérialisables d’une incarnation. |
| [CardResolver](../../src/card_resolver.gd) | Calcule le coût, les valeurs et les opérations ordonnées à partir des caractéristiques effectives et du blocage courant. |
| [CombatEffects](../../src/combat_effects.gd) | Ajuste le coût et les dégâts en lecture seule. Enregistre les cartes jouées et les transitions de tour. |
| [Combat](../../src/combat.gd) | Possède le deck, les piles, les compteurs, l’état du Guetteur et le générateur dédié. Valide les actions, applique les opérations et décide de l’issue. |
| [Chronicle](../../src/chronicle.gd) et [ProfileStore](../../src/profile_store.gd) | Séparent le deck actif des statistiques permanentes, migrent les anciens profils et protègent les écritures. |
| [Main](../../src/main.gd) et [CardButton](../../src/card_button.gd) | Présentent les résultats. La sélection des trois classes calcule la carte indiquée par le deck avec zéro blocage et sans passif. Les autres profils gardent leur aperçu historique. |

La génération des personnages reste indépendante. Les considérations de classe servent à l’origine des cartes. Les opérations lisent les caractéristiques par nom, quelle que soit la classe.

## Trois versions indépendantes

- Le champ `version` du profil vaut 2.
- Le champ `schema_version` des fichiers de données vaut 1 et décrit la structure JSON.
- Le champ `catalog_version` désigne une révision explicite des règles du duel. [current.json](../../data/decks/current.json) choisit la révision des nouveaux duels du Guerrier. Le Reliquaire emploie la révision 3 et le Pilleur la révision 4.

Le prototype historique porte le numéro 1. Pour un changement de gameplay approuvé, préparer les deux fichiers `prototype_vN.json` de même numéro dans `data/cards/` et `data/decks/`, renseigner leur `catalog_version` et changer ce numéro dans `current.json`. Conserver les anciens fichiers. Corriger une illustration, un nom ou une aide dans la révision concernée ne demande aucune copie. Redémarrer le jeu pour recharger les données mises en cache.

## Ciblage · 2b.7

Les quatre révisions de départ restent inchangées. En groupe, `preview(card, target)` évalue les statuts de l’instance sans modifier la partie. `play(card, target)` vérifie l’exemplaire, le coût et la cible avant paiement. Sans identifiant, une cible unique vivante est implicite. Survols et gestes annulés ne consomment rien.

Les attaques de laboratoire utilisent `single_enemy` pour une série sur la même instance, `random_enemy` pour un tirage par impact parmi les vivants et `all_enemies` pour une vague par impact. Les tests construisent leurs modèles en mémoire. Les plans par cible sont calculés avant consommation de Feinte. Le premier impact seul en bénéficie, provisoirement une fois par cible à la première vague. Les coups ciblés restants se perdent à la mort de leur cible.

Le profil reste en version 2. Le champ facultatif `active.combat.formation` remplace les champs de l’adversaire unique dans le scénario. Il conserve les modèles initiaux pour la revanche, le compteur d’apparitions, les instances, l’état du générateur de ciblage et la file des acteurs restant à jouer. Les choix de sorts restent dans `casting`. Le curseur et les gestes non confirmés restent dans la vue.

## Feinte et Contrat · 2b.6

La [révision 4](../../data/cards/prototype_v4.json) du [deck du Pilleur](../../data/decks/prototype_v4.json) réutilise les modèles de peuple de révision 2. L’opération `next_attack` ajoute un bonus pour le tour après la pioche. Seule une attaque validée le consomme. `apply_status` puis `damage` projettent et exécutent la pose avant le coup.

Le format du profil reste en v2. La position du Pilleur enregistre `next_attack`, `energy_credit`, `gold` et `bounty_gold`. L’état `enemy_statuses.contract` contient la durée et la source. Les deux montants sont aussi conservés dans l’historique, sans compléter les anciennes entrées. La revanche réinitialise la bourse depuis le passif.

## Incantation et Concentration · 2b.5

La [révision 3](../../data/cards/prototype_v3.json) contient cinq modèles de classe. `CardCatalog.starting` sélectionne le catalogue par classe et `revision` recharge celui de la sauvegarde. Les cinq références raciales du Reliquaire proviennent du catalogue figé de révision 2. Le [deck](../../data/decks/prototype_v3.json) contient neuf exemplaires de classe puis un du peuple.

- `delay` est un entier strictement positif. Une carte différée quitte la main et occupe une place dans [Incantations](../../src/incantations.gd). Les trois emplacements sont indépendants des caractéristiques. Les exemplaires en attente sont exclus de la pioche et du remélange.
- Le coût, la remise, le passif de carte jouée et les compteurs sont engagés une seule fois, au lancement. Le résolveur recalcule les effets avec les valeurs effectives à la résolution. Le gain de blocage conditionnel de Parole utilise `when = casting`. Gravure runique ne s’applique pas une deuxième fois.
- Après les phases de statut, l’expiration des effets de tour et le renouvellement de l’armure et de l’énergie, les délais baissent. Les sorts prêts sont traités par ordre de lancement. La cible est vérifiée avant chaque sort. Sans cible vivante le combat s’arrête. Une seule cible restante est choisie automatiquement. Plusieurs remplaçants suspendent la file et la pioche. Le [parcours de groupe](../../tests/multi_visuals.gd) vérifie ce choix après reprise.
- `focus` demande une sélection annulable avant paiement si un sort est présent. Sinon, l’exemplaire de Concentration reste hors de la défausse pendant sa pioche, puis le joueur défausse une carte de sa main, y compris celle reçue. La fin de tour reste bloquée pendant un choix.
- `active.combat.casting` est facultatif dans le profil v2. Il contient les entrées ordonnées (`instance_id`, `remaining`, `target`), le choix et la pioche en attente. Chaque exemplaire doit apparaître exactement une fois parmi main, pioche, défausse, épuisement et file. Les contrôles de reprise valident les références, les délais et la cohérence du choix.
- Le Gobelin utilise un tirage distinct dérivé de la graine du combat et du numéro de tour. L’identifiant remisé est sauvegardé dans `passive_state`. Le tirage ne décale ni mélange ni critique. Une carte défaussée perd sa remise.

## Pilleur et paiements · 2c.2e

[Le catalogue](../../data/cards/rogue_general_v1.json) complète la révision 4 sans changer l’ordre du départ. La rareté provient du modèle et non du préfixe de sa clé. [La projection](../../src/rogue_plan.gd) lit le solde et les valeurs de combat. Un aperçu n’engage aucun dé. La pioche, les critiques, le D20 et les autres tirages du Pilleur conservent leurs états distincts.

[Les actions](../../src/rogue_actions.gd) proposent les choix avant le paiement. Un choix de D20 conserve les deux faces déjà tirées et ne peut être annulé. [La validation](../../src/rogue_state.gd) vérifie les choix, les coûts, les sources des copies et les états aléatoires. Les deux entrées facultatives `rogue` et `rogue_choice` sont absentes des anciens combats. Le mot-clé `exhaust` de `rogue.r21` envoie la créatrice dans la pile des cartes épuisées à la confirmation. La copie temporaire suit son propre Épuisement à l’utilisation. Les exemplaires temporaires disparaissent avec les effets de combat. La bourse peut être inférieure au cumul des primes après une dépense.

Pour une mise de protection, le [plan](../../src/rogue_plan.gd) indique la somme remboursable sous condition dans `insurance`. Avec paiement partiel ou intégral en PV, ou gratuité, ce montant vaut zéro. La perte de PV fait aussi tomber les remboursements en attente. L’aperçu ne modifie aucun solde. À la reprise, un paiement en attente applique la nouvelle règle à sa confirmation. Une mise déjà résolue avant le correctif conserve son remboursement en attente, car le format sauvegardé ne contient pas le mode de paiement de cette mise. Toute nouvelle perte de PV l’annule normalement.

[Les effets déclenchés](../../src/rogue_effects.gd) couvrent les Contrats, l’or et les modificateurs. Quand une prime déclenche une pioche en phase ennemie, conserver ces cartes en main et créditer l’énergie au début du prochain tour. [Scénarios de reprise](../../tests/rogue_save_checks.gd).

## Incantations et exemplaires du Reliquaire · 2c.2d

[Les 29 récompenses](../../data/cards/mage_general_v1.json) complètent les définitions de révision 3 sans modifier le deck de départ. [Souvenir noyé](../../data/cards/curses_v1.json) est accessible aux révisions 2, 3 et 4 uniquement par le marché de la stèle.

- Les choix de Dualité et de Mémoire restent en attente dans `casting.choice` jusqu’à la confirmation. Une incantation peut conserver le marqueur `exhaust` au-delà du tour de lancement. Distorsion ajoute `amplified` et autorise un délai initial augmenté de 1.
- [MageState](../../src/mage_state.gd) conserve dans `active.combat.mage` les identifiants des cartes récupérées et épuisées, le premier lancement du tour et, après usage, les états distincts du D20 et du Grimoire. L’absence de ce champ est valide pour une sauvegarde antérieure.
- Les exemplaires temporaires du Grimoire sont enregistrés pendant le combat. Ils restent visibles dans leurs piles, hors décompte du deck permanent. La fin du combat et la revanche les retirent avant la réutilisation du deck.
- Une pioche réelle de Malédiction peut déclencher des résolutions. En cas de choix de cible, conserver le nombre de cartes restant à piocher. Ne pas attribuer deux fois le malus ou la remise du Gobelin à la reprise.

## Caractéristiques dynamiques

[StatModifiers](../../src/stat_modifiers.gd) compose les caractéristiques effectives à partir du profil de départ et des sources enregistrées. Chaque aperçu appelle `Combat.stats()`. L’exécution relit le plan avant paiement. Les charges de prochaine carte sont consommées après validation. La [fiche technique](MODIFIERS.md) décrit les Pactes, les durées et l’extension facultative de la sauvegarde. Les révisions 1 et 2 restent intactes.

## Départ du Guerrier en révision 2

Le [modèle du deck](../../data/decks/prototype_v2.json) développe neuf exemplaires de classe. Avec `add_race_card`, la création ajoute une seule fois le modèle `card_id` du [peuple](../../data/races.json). Le [catalogue](../../data/cards/prototype_v2.json) conserve ces clés historiques, auparavant réservées. Les définitions de peuple n’imposent aucune classe. Les caractéristiques finales incluent déjà les bonus. Les identifiants `warrior.sword`, `warrior.guard`, `warrior.heavy` et `warrior.taunt` restent distincts des récompenses et du deck historique.

- `draw` emploie la même pioche et le même remélange que le début de tour. Avec `"when":"critical"`, il doit suivre directement un coup éligible et lit le résultat de cet impact. Le plan ne tire ni carte ni nombre aléatoire.
- `unarmored_bonus` dans une opération `damage` ajoute un montant fixe si le blocage projeté au moment du coup vaut zéro. Les bonus précèdent les multiplicateurs.
- La révision 2 enregistre le flux critique pour tout le catalogue, même si le deck courant ne contient pas Trait de lune. La reprise restaure les exemplaires sauvegardés. Une revanche réinitialise le combat avec leur révision et leur ordre d’origine. Le profil reste en version 2.
- La révision 1 demeure disponible pour les anciens duels, les profils sans peuple et les essais de peuples encore verrouillés. Les scénarios dédiés fournissent leurs propres catalogues.

## Cartes

Le [catalogue historique](../../data/cards/prototype_v1.json) contient les trois modèles historiques. Voici un exemple minimal de document valide pour le parseur de cartes. Le deck doit référencer des modèles présents dans ce document.

```json
{
  "schema_version": 1,
  "catalog_version": 1,
  "cards": [
    {
      "id": "bash",
      "name": "Heurt du bouclier",
      "class_id": "warrior",
      "type": "attack",
      "cost": 1,
      "target": "single_enemy",
      "hint": "Selon la Force",
      "icon": "strike",
      "effects": [
        {"op": "damage", "value": {"base": 4, "source": "stat", "key": "strength", "factor": 1, "divisor": 3}}
      ]
    }
  ]
}
```

Les trois champs racine sont obligatoires. La liste `cards` doit être non vide. Les champs inconnus sont refusés.

| Champ de carte | Règle |
| --- | --- |
| `id` | Obligatoire et unique. Identifiants ASCII minuscules séparés éventuellement par des points. Chaque segment commence par une lettre ou un souligné. |
| `name` | Nom français obligatoire, non vide. |
| `type`, `target` | Obligatoires. Une carte contenant des dégâts est une `attack` sur `single_enemy`. Une défense emploie `defense` et `self`. Une carte de statut sans dégâts peut aussi utiliser `skill` et viser `self` ou `single_enemy`. Les gains de blocage bénéficient toujours au joueur. |
| `cost` | Entier obligatoire, positif ou nul, en énergie. |
| `effects` | Liste ordonnée non vide sauf pour un Pacte, qui exige une liste vide. Chaque ligne contient `op` et `value`. L’application de statut exige aussi `status_id` et accepte `target`. |
| `class_id` | Facultatif parmi `warrior`, `rogue`, `mage`. Les trois classes sont jouables. |
| `hint` | Aide facultative, vide par défaut. |
| `icon` | Facultatif parmi `strike`, `shield`, `cross`. Par défaut, frappe pour une attaque et bouclier pour une défense. |

### Critiques et mots-clés du lot 2b.3

Le [guide des pouvoirs](POWERS.md) décrit les champs facultatifs `critical`, `keywords` et `pact`. Les critiques sont calculés par coup, uniquement sur les attaques éligibles. Le plan stocke les deux résultats sans tirage. Le modèle `power` cible `self`, déclare le mot-clé `pact`, un pouvoir et une liste `effects` vide. `exhaust` retire seulement l’exemplaire joué pour la durée du duel.

### Valeurs et opérations

Les opérations sont `damage`, `gain_block`, `draw`, `focus` et `apply_status`. Une quantité fixe s’écrit `{"base": 5}`. Une formule exige les cinq champs `base`, `source`, `key`, `factor` et `divisor`.

- `stat` lit `strength`, `dexterity`, `vitality`, `intelligence`, `luck` ou `charisma`.
- `state` lit uniquement `block`.
- Le calcul donne la base plus le quotient entier inférieur de la source multipliée par le facteur et divisée par le diviseur. L’arrondi intervient pour chaque opération. Le moteur utilise des entiers 64 bits. Garder les produits et les sommes dans cette plage.
- La base et le facteur sont positifs ou nuls. Le diviseur est strictement positif. Le lecteur accepte 1.0 comme 1, refuse les fractions, les booléens, les chaînes numériques et les valeurs au-delà de 2⁵³ − 1. Un éventuel modificateur signé aura sa propre validation.

Les données ne peuvent exécuter aucun script.

### Appliquer un statut

```json
{"op":"apply_status","status_id":"poison","target":"single_enemy","value":{"base":3}}
```

La cible de l’effet, facultative, prend par défaut la cible de la carte. `self` vise le joueur et `single_enemy` le Guetteur. Le catalogue vérifie la référence dans [statuses.json](../../data/statuses.json). Les mêmes formules déterminent les charges ou les tours. Les deux tables de statuts sont copiées pendant l’aperçu. Un effet posé avant une attaque modifie son calcul dès la même carte. Le [guide des statuts](STATUSES.md) détaille les multiplicateurs, le bonus du Gobelin et la sauvegarde v2. Le deck de test est injecté uniquement dans le profil dédié.

## Deck et exemplaires

Le [deck historique](../../data/decks/prototype_v1.json) utilise les champs obligatoires ci-dessous.

```json
{
  "schema_version": 1,
  "catalog_version": 1,
  "id": "prototype.warrior",
  "preview_id": "bash",
  "cards": [
    {"card_id": "bash", "count": 4},
    {"card_id": "guard", "count": 4},
    {"card_id": "counter", "count": 2}
  ]
}
```

`preview_id` désigne une attaque connue. Chaque groupe de la liste définit une référence existante et une quantité entière strictement positive. Le lecteur accepte de 6 exemplaires, minimum pour la Cloche, à 10 000 pour borner l’allocation. L’ordre détermine les identifiants avant mélange. Le duel livré garde ses dix positions, de 0 à 9.

```json
{"instance_id": 3, "card_id": "bash", "upgrade_id": null}
```

`instance_id` et `card_id` sont obligatoires. `upgrade_id` peut être absent, nul ou contenir un identifiant comme `spectral_blade`. Il est conservé individuellement sans effet en 2b.1. Le compteur `next_instance_id` progresse sans tirage. Les piles ne contiennent que les entiers. La révision 1 et les scénarios contrôlent la composition historique. En révision 2, les identifiants doivent être uniques et inférieurs au prochain identifiant. Ils peuvent être discontinus. Chaque identifiant doit apparaître dans une seule pile. Un changement de `card_id` ou de `upgrade_id` concerne uniquement cet exemplaire. Les [tests](../../tests/warrior_checks.gd) simulent ces changements sans ajouter de source de duplication ni de forge.

## Aperçu, passifs et exécution

`Combat.preview` demande un plan à `CardResolver.plan`. La réduction de la première attaque et le bonus de série proviennent de `CombatEffects.preview`. Le premier coup reçoit le bonus de série une seule fois. Le résolveur parcourt les effets dans l’ordre et modifie uniquement une copie locale du blocage. Avec 3 de blocage initial, un gain de 5 suivi de dégâts égaux à 2 plus le blocage annonce un gain de 5, un total final de 8 et 10 dégâts avant bonus.

Le plan contient le coût, le motif d’indisponibilité, les totaux et les étapes individuelles. La consultation ne déplace aucune carte, ne consomme aucun bonus et ne touche pas au générateur. Au clic, `Combat.play` redemande le plan. Une action refusée laisse le duel intact. Une action acceptée paie une fois. Les exemplaires ordinaires sont défaussés avant les étapes, les autres rejoignent la pile d’épuisement après résolution. Les métriques comptent les PV réellement retirés par coup. Une seule notification de carte jouée précède la vérification de victoire. Les bonus de début de tour restent dans le moteur existant.

## Reprise et migration

Le document v2 contient `profile`, `history` et `active`. Une incarnation en cours conserve `active.id`, `active.combat` et `active.deck`. Ce dernier réunit `deck_id`, `catalog_version`, `instances` et `next_instance_id`. La reprise charge la révision enregistrée, restaure les piles puis l’état aléatoire 64 bits stocké en texte.

Après vérification de la somme v1, le lecteur reconstruit le deck historique en mémoire pour une partie active. L’historique terminé reste inchangé. Il contrôle le document, archive les octets d’origine dans `profile.json.v1` (suffixe de somme si nécessaire), puis écrit le profil v2 et son secours avec les remplacements temporaires existants. Une référence indisponible verrouille les écritures avec un message. Conserver les fichiers et rétablir la révision manquante avant de relancer. En cas de corruption, le lecteur peut récupérer la copie de secours ou le temporaire.

Exception historique pour un premier lancement sans progression — si aucune copie vérifiée ne peut être chargée et que chaque fichier présent est exactement le document initial v1 vide sans somme de contrôle, le lecteur l’archive et écrit le profil v2. Un document différent, même accompagné d’une copie vierge, ne bénéficie pas de cette exception.

## Ajouter une carte simple uniquement en JSON

Dans une révision de travail, ajouter cet objet à `cards` du catalogue.

```json
{
  "id": "warrior.test_strike",
  "name": "Frappe d’essai",
  "type": "attack",
  "cost": 1,
  "target": "single_enemy",
  "effects": [{"op": "damage", "value": {"base": 7}}]
}
```

Dans une copie de travail du deck historique, remplacer une copie de Heurt en passant son groupe à 3 et en ajoutant `{"card_id":"warrior.test_strike","count":1}`. Sélectionner la révision de travail dans `current.json`. Lancer un nouveau duel isolé. La carte doit annoncer 7 dégâts hors bonus et retirer au plus les PV restants. Cette carte d’exemple ne figure pas dans le jeu livré.

## Ajouter une opération et la tester

1. Définir les champs et le domaine dans `CardCatalog`, puis tester les rejets.
2. Ajouter la projection ordonnée dans `CardResolver.plan`. Partager la quantité calculée avec l’exécution.
3. Dans `Combat.play`, appliquer l’étape, contrôler les métriques et la fréquence des événements. Adapter l’affichage et la sauvegarde si le nouvel état le nécessite.
4. Dans [card_engine_checks.gd](../../tests/card_engine_checks.gd), composer un catalogue local avec `Catalog.parse`. Vérifier l’aperçu, l’absence de mutation, le coût, le résultat, les passifs et les cas limites. La carte fictive à deux effets sert de modèle.
5. Relancer la suite et le contrôle en fenêtre décrits dans le [README](../../README.md).

## Références du lot 2a.4

[duels.json](../../tests/fixtures/duels.json) contient les 30 premières traces détaillées et 1 000 empreintes de séquences complètes. Pour les graines 1 à 1 000, le reste de la division par 3 sélectionne l’artefact et celui par 5 choisit la stratégie. Dans l’ordre, passer, attaquer, défendre cinq tours puis jouer librement, jouer la dernière carte disponible ou jouer la première. Aucun de ces choix ne tire de nombre aléatoire. Les traces incluent les piles ordonnées, les aperçus mécaniques, les actions, les compteurs, le passif et l’état RNG. Les textes décoratifs sont exclus.

La suite courante lit seulement ces fichiers. Pour une évolution volontaire du gameplay, conserver d’abord la référence historique dans une copie de travail distincte. Depuis la racine de la copie avec Godot 4.8 standard et assertions actives, exécuter explicitement `godot --headless --script tests/capture_duels.gd -- --capture`. Cette commande réécrit `tests/fixtures/duels.json` dans la copie. Contrôler `CAPTURE_OK`, l’absence d’erreur et les différences attendues avant d’adopter une nouvelle référence. Les profils `v1_1.json`, `v1_2.json` et `v1_7.json` proviennent du moteur v1 et ne sont jamais recréés par la v2.
