# Veille · Critiques, Épuisement et Pactes

## Extension du lot 2b.4 bis

Les [Pactes de caractéristiques](MODIFIERS.md) utilisent les déclencheurs `stat` et `stat_per_turn`. Le second sert uniquement aux essais. Les montants et reliquats actifs sont conservés par exemplaire. Le scénario `--test-profile --powers` garde son deck et sa sauvegarde d’origine.

## Essai du lot 2b.3

Depuis la racine, utiliser Godot 4.8 avec les arguments utilisateur après le séparateur.

~~~sh
godot -- --test-profile --powers
~~~

Vérifier « POUVOIRS » et « PROFIL DE TEST ». Le jeu charge [le scénario JSON](../../tests/fixtures/powers_scenario.json) dans `user://sandbox/powers/`. Le scénario `--test-profile --statuses` conserve son dossier séparé. Sans profil de test, le jeu ignore les arguments de scénario. Le deck normal et sa révision restent inchangés.

### Vérifier les effets ensemble

1. Garder la graine 4, choisir le Guerrier gobelin et la Cloche fendue. Au premier tour, Frappe précise affiche 8 dégâts, 20 % de critique et 16 dégâts critiques.
2. Jouer Brèche gratuitement. Le passif ajoute 3 et la Vulnérabilité multiplie les dégâts par 1,5. La Frappe affiche 16 en normal et 33 en critique. Pour poursuivre cet essai, conserver les trois énergies.
3. Jouer les deux Remparts et le Prédateur. Jouer Dernier effort pour 12 d’armure. Cliquer sur « Épuisées » pour retrouver les quatre exemplaires. Fermer et reprendre avec les mêmes arguments. Le blocage et les trois sources restent identiques.
4. Terminer le tour. Les deux Remparts donnent ensemble 6 d’armure. Le Guetteur a toujours 38 PV. Jouer un Vétéran. L’autre indique « Pacte déjà actif ». Il reste deux énergies.
5. Jouer Exécution parfaite. Vérifier le critique garanti à 24 dégâts, les 14 PV restants du Guetteur et le blocage passé de 6 à 10 grâce au Prédateur. Les effets de Pacte ne comptent pas comme cartes supplémentaires.
6. Rejouer à graine identique. Aucune carte épuisée et aucun Pacte actif au départ. Pour tester une autre branche, jouer cette fois Brèche puis Frappe précise. Comparer le résultat à celui d’une reprise juste avant le clic.

## Critiques

Seul un modèle d’attaque possédant `critical` est éligible. Exemple de définition à insérer dans le tableau des cartes d’un scénario de travail.

```json
{
  "id": "test.precise", "name": "Frappe précise",
  "cost": 1, "type": "attack", "target": "single_enemy",
  "critical": {"base_chance": 20, "use_luck": true},
  "effects": [{"op":"damage","value":{"base":8}}]
}
```

- `base_chance` est un entier obligatoire entre 0 et 100. `use_luck` vaut faux par défaut. Si activé, ajouter Chance − 10 sous 10 et 7 × (Chance − 10) à partir de 10. Ajouter les éventuels bonus puis borner entre 0 et 100.
- Le multiplicateur par défaut vaut 2. La paire entière `"factor":5,"divisor":2` dans `critical` donne ×2,5. Les deux termes doivent être strictement positifs, avec un rapport au moins égal à 1.
- `{"base_chance":100}` garantit le critique sans dépendre de la Chance. [CombatEffects.critical](../../src/combat_effects.gd) accepte aussi un bonus de probabilité, un remplacement du rapport et une garantie conditionnelle pour de futures règles GDScript. Aucun script ni condition arbitraire n’est chargé depuis le JSON.
- Le [résolveur](../../src/card_resolver.gd) calcule les deux valeurs sans tirage. Au montant de la formule sont ajoutés les bonus fixes, puis le rapport critique, Faiblesse, Vulnérabilité et Résistance. La division entière intervient une seule fois pour tous les multiplicateurs. L’armure puis les PV temporaires absorbent ensuite les dégâts et les statistiques comptent les PV retirés. Le poison n’emprunte jamais ce chemin critique.
- [Combat](../../src/combat.gd) initialise un générateur distinct avec la graine du combat combinée par XOR avec la constante stable `0x435249545F563031`. Chaque étape de dégâts exécutée sur la cible actuelle tire un entier entre 1 et 100 inclus et réussit si le résultat ne dépasse pas le taux. Les extrêmes 0 et 100, les cartes non éligibles, les aperçus et les actions refusées ne tirent rien. Les coups suivants ne sont pas lancés après une élimination.
- `resolved_hits` recense les impacts de la dernière carte, dont `critical`, la cible, le montant, l’armure absorbée et les PV perdus. Le bandeau signale les critiques jusqu’à l’action suivante. Cet affichage transitoire est effacé à la reprise.

## Épuisement

```json
{
  "id":"test.effort", "name":"Dernier effort", "cost":0,
  "type":"defense", "target":"self", "keywords":["exhaust"],
  "effects":[{"op":"gain_block","value":{"base":12}}]
}
```

Après utilisation, l’identifiant rejoint `exhausted`. Un exemplaire non joué suit la défausse normale. Au remélange, seule la défausse est recyclable. Si les réserves sont vides, la pioche s’arrête avec une main réduite. La composition permanente reste intacte. Un nouveau combat ou une revanche restaure les exemplaires.

## Pactes et réactions

```json
{
  "id":"test.wall", "name":"Pacte du rempart", "cost":1,
  "type":"power", "target":"self", "keywords":["pact"],
  "pact":{"trigger":"turn_started","amount":3},
  "effects":[]
}
```

Le mot-clé `pact` implique l’épuisement. Le modèle utilise une liste vide d’effets immédiats. La carte est validée et payée une fois, sa source est enregistrée puis son exemplaire est épuisé. Les réactions additionnent directement les contributions dans l’ordre d’activation. Elles ne repassent jamais par `play`.

| Déclaration | Moment | Effet de `amount` |
| --- | --- | --- |
| `turn_started` | Après le poison et la conservation d’armure, avant la pioche | Armure ajoutée à chaque nouveau tour du joueur |
| `critical_hit` | Après chaque impact critique de carte | Armure immédiate |
| `attack_bonus` | Calcul du premier coup de la carte d’attaque | Dégâts fixes avant multiplicateurs |

Le mode `stack` est implicite. Chaque exemplaire contribue indépendamment. Avec `"mode":"unique"` dans `pact`, une seconde carte du même modèle est refusée avant paiement. Son motif reste visible. Le cumul se fait par identifiant de modèle. Victoire, défaite, abandon et revanche suppriment les pouvoirs actifs.

### Ajouter un Pacte

1. Copier le modèle du Rempart dans un catalogue d’essai. Attribuer un identifiant et un nom uniques, un coût, un déclencheur reconnu, un montant entier positif et le mode voulu. Le Vétéran utilise `{"trigger":"attack_bonus","amount":2,"mode":"unique"}`.
2. Référencer le modèle dans le deck d’essai. Prévoir deux exemplaires pour contrôler le cumul. Les ordres de pioche documentés supposent le scénario livré sans modification.
3. Pour un nouveau type de réaction, étendre la validation de [CardCatalog](../../src/card_catalog.gd), la résolution dans CombatEffects, le point d’appel, les libellés et les tests. Prévoir un état par source si la règle introduit un compteur. Seuls les deux événements et le modificateur continu du tableau sont utilisés aujourd’hui.

## Reprise et intégrité

Le profil reste en v2. Les decks éligibles enregistrent `crit_rng_state` sous forme de texte 64 bits. Les anciens decks sans critique n’en ont pas besoin. Les champs `exhausted` et `pacts` sont omis quand ils sont vides. Chaque source contient `instance_id`, `card_id`, `mode`, `trigger` et `amount`. Aucun des trois Pactes n’a de compteur interne.

Le lecteur vérifie la présence unique de chaque exemplaire entre main, pioche, défausse et épuisement. Il reconstitue la liste attendue des sources selon la révision et l’ordre des Pactes épuisés, refuse les doublons uniques et contrôle l’état aléatoire. La restauration copie l’état sans repayer, réactiver ni rejouer le début du tour. Les protections v1 et v2, la copie de secours et les écritures temporaires sont conservées.

Les [tests déterministes](../../tests/power_checks.gd) s’exécutent avec `godot --headless --script tests/check.gd`. Les contrôles en fenêtre utilisent `godot --script tests/render_passives.gd`. Les empreintes historiques du prototype restent inchangées.
