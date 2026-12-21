> Rapport historique. Les captures et liens locaux ont été omis. Les résultats concernent le lot indiqué.

# Lot 2b.5 — Mage jouable

**Le développement est terminé.** Le Mage peut désormais affronter le Guetteur avec ses cinq variantes raciales, son deck initial, ses passifs et ses incantations.

Les tests automatisés et les contrôles en fenêtre sont passés. Le lot est prêt pour ta validation en jeu.

Aucun commit ni push effectué.

## 1. Résultat en jeu

### Mage gobelin avec une Explosion arcanique en préparation

La ligne supérieure indique l'incantation, son délai, sa cible et ses dégâts prévisionnels.

On retrouve également la réduction de coût du Gobelin sur Parole interdite et son bonus conditionnel de 3 d'armure.

### Sélection d'une incantation avec Concentration

Cette seconde capture provient d'un scénario automatisé avec trois exemplaires d'Explosion arcanique. Le deck normal en contient toujours un seul.

**Télécharger les 33 captures aux trois résolutions**

Autres captures disponibles :

- Mage humain avec huit cartes
- Défausse manuelle
- Accélération d'une incantation
- Victoire
- Défaite

## 2. Deck initial

Les dix exemplaires respectent les nouvelles définitions de MAGE-v3.md.

| Carte                | Quantité | Énergie  | Effet à 15 INT                      |
| -------------------- | -------- | -------- | ----------------------------------- |
| Projectile arcanique | 3        | 1        | 8 dégâts                            |
| Barrière magique     | 3        | 1        | 6 armure                            |
| Parole interdite     | 1        | 1        | 7 dégâts et éventuellement 3 armure |
| Explosion arcanique  | 1        | 1        | 16 dégâts, Incantation 1            |
| Concentration        | 1        | 0        | Accélération ou pioche et défausse  |
| Carte du peuple      | 1        | Variable | Effet existant                      |
| **Total**            | **10**   |          |                                     |

Les coefficients utilisent les caractéristiques effectives du lot 2b.4 bis et les règles d'arrondi existantes.

Les cinq cartes de peuple conservent leurs définitions et identifiants.

## 3. Système d'Incantation

Le nouveau composant incantations.gd gère les incantations indépendamment de l'interface.

Les fonctionnalités suivantes sont opérationnelles.

- Trois emplacements indépendants de l'Intelligence.
- Paiement unique au lancement.
- Conservation de l'exemplaire hors des piles pendant sa préparation.
- Résolution dans l'ordre de lancement avant la pioche du nouveau tour.
- Accélération individuelle et résolution immédiate à zéro.
- Refus du lancement lorsque les trois emplacements sont occupés.
- Conservation des sorts malgré les dégâts reçus.
- Recalcul des effets au moment de la résolution.
- Gestion des cibles disparues.
- Sauvegarde des délais, de l'ordre, des cibles et des décisions en attente.

### Vérification des caractéristiques dynamiques

Le cas de référence demandé est couvert par les tests.

| Situation               | Intelligence | Explosion              |
| ----------------------- | ------------ | ---------------------- |
| Lancement               | 15           | 16 dégâts prévus       |
| Gain de caractéristique | 20           | 18 dégâts prévus       |
| Vol de 5 Intelligence   | 15           | 16 dégâts prévus       |
| Restitution             | 20           | 18 dégâts              |
| Résolution              | 20           | **18 dégâts infligés** |

Les dégâts sont donc calculés à la résolution. La prévision évolue pendant la préparation.

### Concentration

Deux comportements sont disponibles.

**Avec une incantation en attente**

Le joueur sélectionne le sort à accélérer. Il peut annuler son choix avant validation.

**Sans incantation**

Le joueur pioche une carte puis sélectionne manuellement celle qu'il souhaite défausser. La carte nouvellement piochée est également sélectionnable.

Les deux décisions peuvent être interrompues par une fermeture du jeu puis reprises.

## 4. Les cinq passifs du Mage

| Peuple  | Passif             | Comportement                                   | Tests |
| ------- | ------------------ | ---------------------------------------------- | ----- |
| Humain  | Érudit             | Deux cartes supplémentaires au départ          | ✅     |
| Elfe    | Maîtrise arcanique | Première carte coûtant au moins 2 réduite de 1 | ✅     |
| Nain    | Gravure runique    | +4 armure après une carte coûtant au moins 2   | ✅     |
| Orc     | Magie brutale      | +2 dégâts sans armure                          | ✅     |
| Gobelin | Magie instable     | Réduction aléatoire de 1 énergie chaque tour   | ✅     |

Deux interactions importantes ont été vérifiées.

- **Orc** — l'armure est vérifiée au moment de l'impact de l'incantation.
- **Gobelin** — la réduction concerne un exemplaire précis et reste identique après rechargement.

Le passif elfe fonctionne, mais son deck initial ne contient aucune carte suffisamment coûteuse pour le déclencher. Les tests utilisent donc des cartes isolées à deux énergies, conformément à ta demande.

Le projet possède maintenant **10 passifs actifs sur 15**. Les cinq passifs du Pilleur restent différés.

## 5. Architecture et compatibilité

### Révisions du catalogue

J'ai conservé les anciennes révisions et ajouté une révision dédiée au Mage.

| Révision | Utilisation                         |
| -------- | ----------------------------------- |
| 1        | Duels historiques du Guerrier       |
| 2        | Guerrier actuel et cartes de peuple |
| 3        | Mage jouable                        |

Les modèles de cartes restent séparés des exemplaires individuels. Plusieurs Explosions identiques peuvent ainsi disposer de délais et d'identifiants différents.

### Sauvegardes

Le format permanent reste en version 2.

La position du combat accepte désormais un état supplémentaire pour les incantations, sans imposer ce champ aux anciennes sauvegardes.

La reprise conserve notamment :

- Les exemplaires en préparation.
- Leurs délais et leurs cibles.
- Les choix de Concentration.
- La défausse en attente.
- La réduction du Gobelin.
- Les caractéristiques dynamiques.
- Les états des générateurs existants.

Les revanches restent isolées des statistiques permanentes.

### Présentation

J'ai réutilisé les personnages Mage C2 déjà intégrés, leurs cinq variantes et les animations existantes.

L'interface a été adaptée pour les incantations et les mains élargies, sans entreprendre de refonte graphique.

## 6. Résultats des tests

Tests exécutés avec **Godot 4.8 stable**, sur des profils isolés.

### Tests automatisés

| Suite                                           | Résultat |
| ----------------------------------------------- | -------- |
| Import et démarrage du projet                   | ✅        |
| 1 000 duels historiques et 30 traces détaillées | ✅        |
| Catalogue, exemplaires et migrations            | ✅        |
| Quatre statuts et intentions                    | ✅        |
| Critiques, Pactes et Épuisement                 | ✅        |
| 100 départs du Guerrier                         | ✅        |
| Caractéristiques dynamiques et PV temporaires   | ✅        |
| 100 départs du Mage                             | ✅        |
| Incantations et accélérations                   | ✅        |
| Sauvegardes, reprises et revanches              | ✅        |
| 15 couples de passifs                           | ✅        |
| 3 000 profils de base inchangés                 | ✅        |
| Présentation Mage C2                            | ✅        |
| Export du pack Windows                          | ✅        |

Les douze groupes de la suite principale sont passés.

Les scénarios `--statuses`, `--powers` et `--modifiers` ont également été relancés avec succès.

### Contrôles en fenêtre

| Résolution  | Guerrier | Mage |
| ----------- | -------- | ---- |
| 1280 × 720  | ✅        | ✅    |
| 1600 × 900  | ✅        | ✅    |
| 1920 × 1080 | ✅        | ✅    |

Les parcours contrôlent notamment les clics, les huit cartes de l'Humain, les choix de Concentration, les animations, les reprises et les fins de combat.

Tous les processus de vérification ont retourné un code de sortie 0. Aucune erreur Godot ou GDScript relevée.

## 7. Comment tester manuellement

### Lancement

Tu peux simplement ouvrir le projet dans Godot et appuyer sur **F5**.

Le Mage est accessible directement depuis la sélection des personnages.

Je te conseille néanmoins d'utiliser le profil de test pour ces essais.

Dans PowerShell, depuis le dossier du projet :

```
$g = "$HOME\Downloads\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64_console.exe"

& $g -- --test-profile
```

Vérifie la présence de la mention **PROFIL DE TEST**.

Utilise « Nouvelle graine » pour atteindre les graines suivantes et sélectionne systématiquement la **Cloche fendue**.

### Essai 1 — Graine 4, Mage nain

C'est le parcours que je recommande pour commencer.

1. Jouer Explosion arcanique.
2. Vérifier l'apparition de l'incantation à 16 dégâts.
3. Jouer Parole interdite.
4. Vérifier les 7 dégâts et les 3 d'armure.
5. Jouer Projectile arcanique.
6. Terminer le tour.

Le Guetteur doit conserver **7 PV** après la résolution de l'Explosion.

Achever le duel puis essayer une revanche.

### Essai 2 — Graine 19, Mage gobelin

Pour tester l'accélération et la sauvegarde.

1. Vérifier que Parole interdite coûte 0.
2. Jouer Explosion arcanique.
3. Jouer Concentration.
4. Fermer le jeu pendant la sélection.
5. Relancer avec `--test-profile`.
6. Reprendre le duel.
7. Sélectionner Explosion arcanique n°7.

Le Guetteur doit passer immédiatement de **38 à 22 PV**.

Parole interdite ne doit désormais plus proposer ses 3 points d'armure supplémentaires.

### Essai 3 — Graine 16, Mage humain

Pour vérifier la pioche et la défausse manuelle.

1. Vérifier la présence de huit cartes.
2. Jouer Concentration sans incantation.
3. Observer la nouvelle carte piochée.
4. Cliquer sur la carte à défausser.

Tu peux également fermer le jeu avant de choisir. La reprise doit conserver la main sans effectuer une seconde pioche.

### Autres graines intéressantes

| Graine | Mage    | Vérification                                      |
| ------ | ------- | ------------------------------------------------- |
| 9      | Elfe    | Explosion et Concentration dès le premier tour    |
| 10     | Nain    | Serment de pierre donne 15 d'armure               |
| 15     | Orc     | Explosion à 17 dégâts sans armure, 15 avec armure |
| 16     | Humain  | Huit cartes et défausse manuelle                  |
| 19     | Gobelin | Réduction de coût et accélération immédiate       |

## 8. Commandes de vérification

Avec la variable $g définie précédemment.

### Compilation et suite complète

```
& $g --headless --import
& $g --headless --quit
& $g --headless --script tests/check.gd
```

### Vérifications graphiques

```
& $g --headless --script tests/test_mage.gd

& $g --script tests/render_passives.gd -- --test-profile

& $g --fixed-fps 60 --script tests/duel_visuals.gd -- --test-profile

& $g --fixed-fps 60 --script tests/mage_visuals.gd -- --test-profile
```

La dernière commande reproduit les contrôles du Mage aux trois résolutions, notamment le scénario artificiel avec trois incantations simultanées.

## 9. Fichiers principaux

### Nouveaux fichiers

| Fichier                                                                             | Rôle                           |
| ----------------------------------------------------------------------------------- | ------------------------------ |
| data/cards/prototype_v3.json | Définitions des cartes du Mage |
| data/decks/prototype_v3.json | Deck initial                   |
| src/incantations.gd                   | Gestion des incantations       |
| tests/mage_checks.gd                 | Tests métier                   |
| tests/mage_visuals.gd               | Contrôles en fenêtre           |

### Moteur et interface modifiés

- `data/passives.json`
- `src/card_catalog.gd`
- `src/card_resolver.gd`
- `src/combat.gd`
- `src/combat_effects.gd`
- `src/profile_store.gd`
- `src/main.gd`
- `src/card_button.gd`
- `src/duel_stage.gd`

Les tests existants ont également été adaptés pour intégrer la nouvelle classe et les dix passifs actifs.

### Documentation actualisée

- MAGE.md — fusion des décisions de la v3 et conservation des références techniques.
- ROADMAP.md
- PROGRESS.md
- COMBAT.md
- CARD_ENGINE.md
- PASSIFS.md
- MODIFIERS.md
- README.md

Le document source `MAGE-v3.md` est conservé.

## 10. Points restant ouverts

Aucun blocage technique identifié pour le duel actuel.

Trois points méritent cependant d'être conservés pour la suite.

**Les ennemis multiples.** La disparition et la réattribution des cibles sont testées avec des identités simulées. Le véritable combat conserve uniquement le Guetteur. L'ancien lot consacré aux ennemis multiples est marqué « À replanifier » dans la roadmap, puisque le numéro 2b.5 appartient désormais au Mage.

**Le passif elfe.** Sa résolution est fonctionnelle et testée. Son intérêt en partie normale dépendra de l'arrivée de cartes plus coûteuses.

**La présentation des incantations.** Les informations sont disponibles avec l'interface actuelle. Leur confort de lecture, particulièrement avec trois sorts simultanés, pourra être réévalué pendant la future refonte graphique.

---

**Le lot 2b.5 est implémenté, testé et documenté.** Les modifications locales antérieures ont été préservées. Aucun développement du Pilleur, des spécialisations, de la Surcharge, de la Dualité ou des autres lots futurs n'a été entrepris.

Je m'arrête ici pour te laisser tester le Mage et valider son fonctionnement.
