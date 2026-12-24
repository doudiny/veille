# Veille · Inventaire des décisions et de leur mise en jeu

[Accueil](../../README.md) · [Index](INDEX.md) · [Arbitrages](DECISIONS.md) · [Ordre des lots](ROADMAP.md) · [Résultats des essais](PROGRESS.md)

**Point de contrôle du 23 décembre 2026** — Inventaire initial sur `ce8cad4`, actualisé à la réception du lot 2c.2d puis à l’intégration des [cartes du Reliquaire](ART_DIRECTION.md#cartes-du-reliquaire) sur la base `aafb8c7`. Le joueur a validé le lot 2c.2e issu de `6efdd20` avec les corrections de la copie et des mises. Le [bestiaire](BESTIAIRE.md) est passé de quatorze à vingt-trois combats isolés avec le [lot 3a.2](Veille-3a2.md) validé sur `main`. [Contrôles des deux lots](PROGRESS.md#22-décembre-2026--pilleur-et-bestiaire-intégrés-sur-main). Le [lot 3a.1 validé sur main](PROGRESS.md#parcours-des-trois-classes) met les huit modèles à cycles sur la carte. Cet inventaire relie les décisions retrouvées aux parties jouables, aux essais isolés et au travail restant. Les fiches métier conservent les textes, coûts et formules carte par carte. La [progression v9](ROADMAP.md#règles-de-progression--version-9) prime sur les versions antérieures.

Le [lot 3a.2b](Veille-3a2b.md) issu de `ddb872f` est validé et intégré sur `main`. Les contrôles E01 et A04a couvrent le ciblage, les jauges et l’éventail.

## Où reprendre

| Domaine | Disponible | Écart à traiter |
|---|---|---|
| [Mon incarnation](Veille-3a8b1.md) | 3a.8b.1 intégré sur `main`. [Contrôles](PROGRESS.md) sur la carte, en événement, combat et récompense. | Le sanctuaire et les nouveaux effets sont réservés aux étapes suivantes. |
| [Diagnostic 3a.5b.1](DIAGNOSTIC-3a5b1.md) | Validé sur main, deux séries appariées et contributions des douze artefacts. | Comparer les choix avec les parties humaines. |
| [Finales, élites et pilote](Veille-3a5b2b.md) | Intégré sur `main` en v8. [Comparaisons avec la v7](RESULTATS-3a5b2b.md). | Diagnostic du Guerrier puis du Reliquaire avec la QA avant tout ajustement. |
| [Courbe 3a.5b.2a](EXPLORATION.md#courbe-des-rencontres-3a5b2a) | Distribution v7 validée sur `main`. [Comparatif des pertes et de la variété](COURBE-3a5b2a.md). | Confronter aux retours humains avant les ajustements suivants. |
| [Simulation 3a.1b](SIMULATION.md) | Trois profils de décision, dont un intermédiaire après dix parties. [Objectifs](Veille-3a1b.md). | Vérifier les comportements sur des parties humaines avant d’interpréter l’écart à 40 %. |
| [Départ](#départ-et-peuples) | 3 classes, 5 peuples, 15 couples, 14 passifs actifs | Négociateur attend le marchand. Cinq peuples supplémentaires ont des données de profil. |
| [Combat](#combat-et-effets) et [groupes](#ennemis-et-groupes) | Les trois départs, le duel, les groupes de 1 à 5 et la reprise | Distinguer les effets distribués des scénarios isolés. [Quatorze combats isolés](../../README.md#essayer-le-bestiaire) permettent d’essayer les treize adversaires jouables du monde 1 et la meute. |
| [Guerrier](#guerrier) | 24 récompenses générales sur 24, en plus du départ | Conventions de riposte et équilibre à éprouver. |
| [Reliquaire](#reliquaire) | Départ et [23 à 30 récompenses selon le niveau](Veille-3a5c2.md) | Cumul des Pactes et valeurs à éprouver. [Règles du lot 2c.2d](MAGE.md#règles-des-rares-du-lot-2c2d). |
| [Pilleur](#pilleur-de-tombes) | Départ et 37 récompenses jouables | [Conception validée](PILLEUR.md#arbitrages-du-lot-2c2e) pour 16 communes, 16 rares et 5 légendaires. |
| [Voies](#spécialisations) | Aucune voie accessible | 9 voies prévues, 70 modèles décrits pour 8 voies. Catalogue du Flambeur ouvert. |
| [Abbaye](#exploration-et-récits) et [butin](#récompenses-et-fragments) | 15 étapes, quinze ordinaires, trois rencontres événementielles, trois élites parmi cinq, une finale parmi trois, or et offre ordinaire | Choix du monde suivant, activation des fragments, gains de fin de monde. |
| [Services](#forge-marchand-et-neutres) et [marchés maudits](#malédictions-et-reliques) | Colporteur d’essai, Pactes et marché de Souvenir noyé | Forge, marchand complet, événements, cartes neutres et reliques. |
| [Héritage](#incarnations-et-déblocages) | Historique et mise en attente du Fossoyeur en duel | Conserver les exploits, conclure la rencontre, créer les souvenirs et ouvrir les déblocages. |
| [Présentation](#présentation-et-recette) | Acteurs, carte, intentions et consultation du deck | Lisibilité, accessibilité, retours de jeu et validation artistique. |

### Lot 2c.2d validé

Le [catalogue du Reliquaire](../../data/cards/mage_general_v1.json) complète la révision 3. Les [tests de reprise](../../tests/mage_reward_checks.gd) préservent les anciennes offres et les stèles déjà visitées. Les trois classes peuvent accepter Souvenir noyé. Les [contrôles de combat](../../tests/mage_general_checks.gd) comparent les deux modes de cumul des Pactes.

Le réglage définitif attend le retour en jeu. Les voies, les sorts interdits et la forge suivent leurs propres lots.

### Comment lire une ligne

- 🟢 **Acté** désigne une règle retenue dans le domaine concerné. Les chiffres d’un prototype restent révisables.
- 🔵 **Essai** signale une valeur de travail, un exemple ou une variante proposée. Son existence en jeu ne vaut pas approbation définitive.
- 🟠 **Ouvert** signale un choix à rendre ou deux sources divergentes. 🔴 **Retiré** identifie une ancienne piste à écarter des nouvelles parties.
- **Jouable** signifie accessible dans le périmètre actuel, y compris l’aventure sur profil de test. **Partiel** précise ce qui manque. **Isolé** désigne un contrôle ou un scénario hors distribution normale. **Absent** indique une cible future. Les vérifications à faire sont formulées à l’infinitif.
- Un repère identifie la règle ou la famille partageant le même état. Scinder la ligne si une partie seulement est livrée. Pour mettre à jour ce relevé, voir le [mode de suivi](#mise-à-jour).

## Sauvegardes et graines

[Architecture](ARCHITECTURE.md) · [Récompenses](REWARDS.md) · [Formats](../../src/profile_store.gd) · [Reprises](../../tests/save_checks.gd)

**Transition des récompenses.** [Rewards](../../src/rewards.gd) conserve les reçus provisoires du Reliquaire et du Pilleur et distingue les nouveaux tirages par `pool_version`. [Journey](../../src/journey.gd) contrôle aussi les lieux déjà quittés. Les nouvelles offres du Pilleur utilisent les 37 modèles généraux de la révision 4.

| Repère | Règle | État et preuve | Vérification avant intégration |
|---|---|---|---|
| S01 | 🟢 Conserver les gains et les offres déjà tirés | **Jouable** · [reçus v1 et v2](../../tests/reward_checks.gd), [visites](../../tests/map_checks.gd), transitions du [Reliquaire](../../tests/mage_reward_checks.gd) et du [Pilleur](../../tests/rogue_reward_checks.gd). | Pour chaque classe, charger un reçu v2 provisoire en attente, pris, passé et une visite antérieure. Préserver ordre, prix payé, prime, fragment et exemplaires. Seules les nouvelles offres suivent la nouvelle distribution. |
| S02 | 🟢 Distinguer sauvegarde, modèles, graphe et tirages | **Jouable** · profil v2, révisions de départ 2, 3 et 4, graphes V1 et V2, offres sans reçu et reçus v1/v2. | Conserver les anciennes clés et les revanches. Vérifier le versement historique à la décision sans cumuler les deux modes de paiement. Ne jamais régénérer les [références](../../tests/fixtures/). |
| S03 | 🟢 Un modèle stable, plusieurs exemplaires indépendants | **Jouable** · [catalogue](../../src/card_catalog.gd), [exemplaire](../../src/card_instance.gd), [tests moteur](../../tests/card_engine_checks.gd). | Conserver `bash`, `guard`, `counter` et `rogue`. Modifier une copie sans changer ses sœurs. Distinguer les homonymes de classes différentes. |
| S04 | 🟢 Même graine, version, état et décisions, mêmes résultats | **Jouable** dans le périmètre actuel · [duels](../../tests/duel_regression_checks.gd), [carte](../../tests/map_checks.gd). | Comparer deux durées de combat à conditions de récompense égales, avec et sans reprise. Aperçu, annulation, animation et consultation laissent les tirages intacts. |
| S05 | 🟢 Séparer personnages, combats, récompenses, mondes, marchands et événements | **Partiel** · clés dédiées par usage, lieu et emplacement. Plusieurs systèmes restent futurs. | Dériver les six flux de clés stables et préserver leurs états ou paramètres de reconstruction. Ajouter un tirage marchand sans décaler le combat suivant. |
| S06 | 🟢 Graines personnalisées avec statistiques séparées et aucun déblocage permanent | **Absent** · le paramètre d’essai du [README](../../README.md) ne démontre pas un mode utilisateur. | Conserver les conditions d’éligibilité du partage. Exclure aussi les seuils du Fossoyeur. |

## Départ et peuples

[Univers](UNIVERS.md) · [Peuples](../../data/races.json) · [Passifs](PASSIFS.md) · [Cartes de peuple](Veille-2b4.md) · [Sélection](../../src/main.gd)

| Repère | Règle | État et preuve | Suite ou contrôle |
|---|---|---|---|
| D01 | 🟢 Choisir un des trois corps puis un des trois artefacts | **Jouable** · [départ](../../src/departure.gd) et [données](../../data/start.json). Caractéristiques finales, passif, deck et valeurs consultables. | Préserver le choix et la comparaison avant engagement. La scène narrative du sanctuaire reste à compléter. |
| D02 | 🟢 Force, Dextérité, Vitalité, Intelligence, Chance et Charisme par clé, total variable, aucun niveau pendant l’incarnation | **Jouable** · [profils](../../tests/race_checks.gd). 🔵 57 à 63 avant peuple, davantage autour de 60. PV de base de 30 + 2 × VIT. | Appliquer le peuple une fois, migrer par nom. Conserver les six caractéristiques pour les futurs profils personnalisés. |
| D03 | 🔵 Cœur de cire, Cloche fendue, Fil d’argent | **Jouable** · +8 PV, +1 carte à la première pioche, +2 en dialogue. [Parcours](../../src/journey.gd). | Vérifier le bonus au passeur et la main de huit cartes du Reliquaire humain avec la Cloche. |
| D04 | 🟢 Un passif par couple, sans trait aléatoire. Neuf exemplaires fixes de classe et une carte fixe du peuple | **Jouable** · [contrôles](../../tests/passive_checks.gd) sur les couples initiaux. La graine affecte les valeurs et la pioche. | Conserver le passif même si la carte de peuple est retirée. Distinguer le passif reconnu de son effet disponible. |
| D05 | 🟢 Cinq peuples initiaux et cinq à débloquer | **Partiel** · 30 combinaisons de profils simulées, 15 passifs définis, 14 actifs. [Tests des peuples](../../tests/race_checks.gd). | Prévoir les 15 autres passifs avant ouverture. 🟠 Choix de passif des classes personnalisées à définir. |
| D06 | 🔵 Cartes des peuples verrouillés | **Absent** · [propositions](ROADMAP.md#cartes-de-peuple) Vampire / Morsure, Squelette / Reconstruction, Revenant / Écho du passé, Lycanthrope / Instinct sauvage, Sang-maudit / Sacrifice interdit. | Valider valeurs et déblocages avant de les ajouter au tirage. |

### Les quinze couples initiaux

Les cellules reprennent les [passifs par identifiant](../../data/passives.json). Les cinq cartes sont communes aux trois départs. Seul Trait de lune peut critiquer et réutilise le même résultat pour la pioche. Poussière aux yeux applique Faiblesse avant les dégâts.

| Peuple et carte | Guerrier | Reliquaire | Pilleur |
|---|---|---|---|
| Humain · Instinct de survie | Vétéran | Érudit | **Négociateur** · en attente du marchand, remise de 15 % hors forge |
| Elfe · Trait de lune | Discipline martiale | Maîtrise arcanique | Œil du prédateur |
| Nain · Serment de pierre | Forteresse vivante | Gravure runique | Chercheur d’or |
| Orc · Fureur ancestrale | Soif de bataille | Magie brutale | Brutalité inattendue |
| Gobelin · Poussière aux yeux | Combat déloyal | Magie instable | Opportuniste |

## Combat et effets

[Combat](COMBAT.md) · [Moteur de cartes](CARD_ENGINE.md) · [Statuts](STATUSES.md) · [Pouvoirs](POWERS.md) · [Modificateurs](MODIFIERS.md)

| Repère | Règle | État et preuve | Cas de référence ou reste à faire |
|---|---|---|---|
| C01 | 🟢 Renouveler 3 énergies, piocher 5, défausser la main en fin de tour sauf effet, remélanger au besoin | **Jouable** · [combat](../../src/combat.gd), [tests](../../tests/card_engine_checks.gd). | Perdre le surplus. Respecter piles et ordre des effets lors d’une reprise intermédiaire. |
| C02 | 🟢 Dégâts universels, sans affinités. Un point d’armure absorbe un dégât. Le reliquat expire au prochain tour sauf exception. | **Jouable** · [résolution](../../src/card_resolver.gd), [effets](../../src/combat_effects.gd). | Formule de base, bonus fixes, critique, multiplicateurs puis arrondi inférieur, armure, PV temporaires, PV réels. Avec Résistance et 6 armure, 12 dégâts retirent 3 PV. |
| C03 | 🟢 Critique explicite seulement, double par défaut. 🔵 Par point de CHC au-dessus de 10, +7 points de pourcentage, en dessous, −1. Limites 0–100 %. | **Jouable** · [contrôles](../../tests/power_checks.gd). | Avec 14 CHC, 30 % devient 58 %. Vérifier le seuil de 100 % sur une vraie traversée. Aucun tirage pour une carte inéligible, un critique certain ou impossible. |
| C04 | 🟢 Résistance ×0,75 en défense, Faiblesse ×0,75 en attaque, Vulnérabilité ×1,5 en défense. Renouveler la durée sans multiplier l’intensité. | **Jouable** · [statuts](../../src/statuses.gd), [tests](../../tests/status_checks.gd). | Résistance et Vulnérabilité expirent après le poison du porteur, Faiblesse après sa phase d’action complète. |
| C05 | 🟢 Poison cumulatif, X dégâts puis −1 charge en début de tour. Ni critique ni Faiblesse de la source. | **Isolé** · [scénario](../../tests/fixtures/status_scenario.json). Défenses de la cible avant expiration. | Garder le Poison hors des récompenses du Pilleur. Une mort interrompt l’action prévue. |
| C06 | 🟢 Rage cumulative avant multiplicateurs, par impact d’attaque. Contrat négatif par cible. | **Jouable** · [rencontres](../../tests/encounter_checks.gd) et P02. | Exclure poison et sacrifice du bonus de Rage. Distinguer la transformation ennemie des essais côté joueur. |
| C07 | 🟢 Épuisement limité à la copie et au combat. Un Pacte épuisé garde son effet, cumulable ou unique selon sa fiche. | **Jouable** pour l’Épuisement et les [Pactes du Reliquaire](../../tests/mage_general_checks.gd). [Scénarios isolés](../../tests/power_checks.gd) pour les autres pouvoirs. | Vérifier deux copies et le retour au combat suivant. Traiter séparément la consommation d’un souvenir. |
| C08 | 🟢 Modificateurs par source, plancher zéro, durées prochaine carte concernée, tour, combat, incarnation | **Partiel** · bonus et malus en jeu avec Connaissance interdite et Souvenir noyé. [Scénarios avancés isolés](../../tests/modifier_checks.gd). | Un aperçu ou refus ne consomme rien. Tester le transfert des effets d’incarnation sur une traversée complète. |
| C09 | 🟢 +2 PV temporaires par VIT de bonus, réserves par source dans l’ordre d’arrivée. Vol lié à l’ennemi, restitution sans soin. | **En combat** · 48/50 puis vol de 3 VIT donne 44/44, retour à 44/50. | [3a.2](BESTIAIRE.md#lot-3a2) · Réserves temporaires préservées au vol et à la restitution. Tester le cumul avec la perte volontaire de VIT qui écrête déjà les PV. Les échanges de VIT restent à décider. |
| C10 | 🟢 Sacrifice volontaire même mortel, sans réduction par les défenses. Compter seulement les PV payés. | **Jouable** · [régressions du Guerrier](../../tests/general_checks.gd). | Dîme à 6, 5, 4 PV, seuls 6 PV permettent d’infliger les dégâts. 🔵 Ordre proposé avec résurrection à éprouver quand elle existera. |
| C11 | 🟢 Ennemis sans les six caractéristiques. Vol à sens unique et restitution à la mort du voleur ou en fin de combat. | **Isolé** · [modificateurs](MODIFIERS.md). Un échange FOR ↔ INT fige l’écart initial. Les nouveaux bonus continuent de viser leur caractéristique. | Vérifier la libération de chaque source indépendamment et les valeurs annoncées. 🟠 Permutations simultanées à préciser. |

## Ennemis et groupes

[Combat multiple](Veille-2b7.md) · [Comportements](Veille-2b8.md) · [Modèles](../../data/enemies.json) · [Compositions](../../data/encounters.json)

| Repère | Règle | État et preuve | Cas de référence ou reste à faire |
|---|---|---|---|
| E01 | 🟢 Une à cinq cibles libres, clic ou glissement, intentions individuelles stables, valeurs actualisées | **Jouable** · [ciblage](../../src/targeting.gd), [tests](../../tests/multi_checks.gd), [halo des acteurs](../../src/target_halo.gd) et [gestes de ciblage](../../tests/combat_ui_visuals.gd). | Conserver l’identité d’une cible au-delà de sa position. Un nouvel occupant ne récupère ni Contrat ni sort. |
| E02 | 🟢 Ordre de gauche à droite fixé pour la phase, nouvelles invocations en attente. Résoudre les morts d’une vague avant clôture. | **Jouable** pour les groupes, cas d’invocation **isolés** · [formation](../../src/formation.gd). | Reprendre après le deuxième acteur. À la mort du dernier ennemi naturel, retirer les invocations sans prime ni corps. |
| E03 | 🟢 Annonce normale visible, comportement choisi une fois, ouverture et priorités avant cycle ou tirage pondéré | **Jouable** · [comportements](../../src/enemy_behavior.gd) et [intentions](../../src/intentions.gd). | 🟠 Dissimuler certaines intentions selon l’INT reste en suspens. Le « ??? » de transformation dépend de la connaissance du monstre. |
| E04 | 🔵 Guetteur, Sonneur sans langue, Sœur des cendres, Porte-cercueil et variante noyée | **Jouable** · [contrôles](../../tests/encounter_checks.gd). Cycle armure, glas, repos. La Sœur soigne en priorité, purifie le Poison ou inflige Faiblesse. Seule, elle attaque. | Contrôler les égalités de pourcentage de PV, le délai du grand soin et les deux impacts du glas noyé. |
| E04a | [Galerie des cinq modèles historiques](BESTIAIRE.md) et nouveaux dessins | **Essai isolé** · [aperçu des gestes](../../src/bestiary_view.gd), [contrôle des poses](../../tests/bestiary_motion.gd) et [essai des duels](../../tests/bestiary_visuals.gd). | Dessins validés le 22 décembre 2026. Surveiller les cadrages en groupe. |
| E04c | 🟢 [Chœur](BESTIAIRE.md#lot-3a2) · six ordinaires, trois élites | **Jouable en v4 et en galerie** · [modèles](../../data/bestiary_v2.json), [groupes](../../src/abbey_roster.gd). | [Carte et reprises](../../tests/abbey_v4_checks.gd). |
| E04b | 🟢 [Premier groupe à cycles](BESTIAIRE.md) · cinq ordinaires, deux élites, le Grand Sonneur | **Jouable en aventure v3 et en galerie** · [règles](../../src/enemy_cycles.gd), [contrôles](../../tests/bestiary_checks.gd) et [reprises](../../tests/bestiary_save_checks.gd). | [Contrôles de carte](../../tests/abbey_world_checks.gd) et [reprises en fenêtre](../../tests/abbey_world_visuals.gd). |
| E05 | 🟢 Chute du cercueil, sans attaque lors de la transition. 🔵 Seuil à 24 PV, forme libérée et Rage. | **Partiel** · transition persistante et signal de corps dans [Formation](../../src/formation.gd). | Conserver la transition malgré un soin. Deux corps si mort avant chute, sinon un à la chute et un à la mort. Une élimination. Reste à créditer la réserve des classes éligibles. |
| E06 | 🟢 Filtrer par segment, membres, conditions et budget de danger | **Jouable** · [sélection](../../src/encounters.gd). Les budgets historiques restent en v1 et v2. La [v3](../../data/abbey_encounters.json) sélectionne des compositions pondérées par segment, avec une variante de quête au beffroi. | 🔵 Poids et synergies à mesurer. Les groupes de test ne suffisent pas à valider les futurs boss. |
| E07 | 🔵 Registre des disparus après victoire, attaques, transformations, relations et récits | **Absent** · [cible de l’abbaye](Veille-2c1-v2.md). | Séparer progression permanente, journal de l’incarnation et connaissance simulée en combat. |
| E08 | 🟢 Pas d’interception automatique, de résurrection ni de contre-attaque ennemie surprise dans les rencontres 2b.8 | **Jouable** · [règles des ennemis](Veille-2b8.md). Les réactions différées préservent l’action annoncée. | 🟠 Concilier Dernier souffle avec cette règle avant activation. Distinguer ces réactions des ripostes du Guerrier. |

## Guerrier

[Fiche et valeurs](GUERRIER.md) · [Départ v2](../../data/decks/prototype_v2.json) · [Catalogue général](../../data/cards/warrior_general_v1.json) · [Recette](Veille-2c2c.md) · [Tests](../../tests/general_checks.gd)

**G01 · 🟢 Jouable.** Quatre Coups d’épée, trois Gardes, Frappe lourde, Provocation et la carte de peuple. Six orientations combinables. Les 24 noms, identifiants et coûts du catalogue correspondent à la fiche. Les améliorations de forge sont futures.

| Repère | Rareté et clés | Modèles jouables, dans l’ordre des clés |
|---|---|---|
| G02 | Communes `warrior.c01` à `c06` | Coup de bouclier, Tenir la porte, Prix du fer, Lame dentelée, Revers, Pommeau |
| G03 | Communes `warrior.c07` à `c12` | Fendoir, Grand balayage, Garde épineuse, À découvert, Mise en joue, Ralliement |
| G04 | Rares `warrior.r01` à `r08` | Herse, Dette de sang, Danse du fer, Dernier glas, Cercle de lames, Sentence, Pied ferme, Second souffle |
| G05 | Légendaires `warrior.l01` à `l04` | La cloche assiégée, Dîme du bourreau, Les trois serments, Le roi sans voix |

- **G06 · 🟢 Jouable.** Forteresse et puissance brute utilisent armure et Force. Herse porte 16 à 28, Coup de bouclier conserve l’armure. Sacrifice et enchaînement dépendent des PV payés et des attaques déjà jouées ce tour. Une zone compte une fois. Les Serments bonifient le premier coup sur chaque cible. Commandement exploite le Charisme et Faiblesse avant Combat déloyal.
- **G07 · 🔵 Jouable, convention d’essai.** Ripostes après les coups d’un acteur si le Guerrier survit, dans l’ordre de pose, arrêt à la mort de l’assaillant. Avec 5 armure contre 3 × 3, Garde épineuse laisse perdre 4 PV et riposte une fois pour 5. À découvert examine la première attaque même bloquée et exige des PV réels perdus. La cloche compte l’armure absorbée, Pied ferme réserve deux pioches au premier blocage intégral. Confirmer cumul et PV temporaires avant généralisation.

## Reliquaire

[Départ v3](../../data/decks/prototype_v3.json) · [Définitions de départ](../../data/cards/prototype_v3.json) · [29 récompenses](../../data/cards/mage_general_v1.json) · [Fiche de synthèse](MAGE.md) · [Rares](Veille-Mage-Rares.md) · [Tests](../../tests/mage_checks.gd)

**M01 · 🟢 Jouable.** Trois Projectiles arcaniques, trois Barrières magiques, Parole interdite, Explosion arcanique, Concentration et la carte de peuple. Concentration avance un sort ou fait piocher une carte puis défausser au choix en l’absence de sort. Parole vérifie la file au moment de jouer.

**M02 · 🟢 Jouable.** Trois places d’[incantation](../../src/incantations.gd) indépendantes de l’INT. Payer une fois, conserver hors des piles, ne pas interrompre sur un coup. Après renouvellement et avant pioche, résoudre dans l’ordre de lancement avec les valeurs courantes. Explosion lancée à 15 INT puis résolue à 20 passe de 16 à 18. Si la cible a disparu, choisir à nouveau ou viser l’unique survivant. Suspendre et reprendre la file sans second paiement. L’extension par relique reste future.

### Récompenses du Reliquaire

**Distribution jouable pour M03 à M11.** La [décision du 21 décembre 2026](DECISIONS.md#catalogue-du-mage) fixe les 29 modèles. Voir les [règles de combat](../../tests/mage_general_checks.gd), les [27 combinaisons de raretés](../../tests/mage_reward_checks.gd) et les [interactions](../../tests/mage_general_visuals.gd). Les valeurs restent à éprouver et la forge est hors lot.

| Repère | Modèles documentés | Dépendance ou arbitrage |
|---|---|---|
| M03 | [Communes](MAGE.md#12-communes) · Poing de pierre, Aiguilles de verre, Offrande, Mur de chair, Onde de choc, Étincelle errante | 🔵 Combiner Force, coups multiples, sacrifice, Vitalité, zone et critique explicite. Tester les six caractéristiques sans attendre une voie. |
| M04 | Encre vive, Chœur funèbre, Orage en bouteille | 🟢 Dualité sur les deux premières. Choisir effet immédiat ou différé. File pleine, laisser l’immédiat disponible. Pour Orage, vérifier que la reprise conserve le résultat du D20 et que l’aperçu ne lance aucun dé. |
| M05 | Résonance, Geste vif, Voix du caveau | 🟢 Résonance remplace Éclat d’obsidienne. Conserver Geste vif pour l’armure liée à la DEX et l’accélération, Voix du caveau pour Faiblesse et l’armure liée au CHA. |
| M06 | [Rares](MAGE.md#12-rares) · Armure sculptée, Double geste, Lecture interdite, Ordre du silence, Fontaine de mana, Rituel du sang | 🟢 Conserver les six effets documentés. Contrôler accélérations simultanées, sacrifice, Faiblesse et énergie différée. |
| M07 | Dette vitale, Constellation brisée | 🟢 Surcharge sur carte marquée, après réductions. Dépenser l’énergie disponible puis 3 PV par unité manquante, coût visible et potentiellement mortel. Sur critique de Constellation, avancer une autre incantation éligible. |
| M08 | Connaissance interdite, Catalyseur de malédictions | 🟢 Écrêter les PV excédentaires sans soin au retrait. Avancer les sorts à chaque vraie pioche de Malédiction. Souvenir noyé accessible contre 30 PO reçues à la stèle. |
| M09 | Distorsion temporelle | 🟢 Une amplification et un allongement par sort. Tester Météore à 68 dégâts et la reprise au-delà du délai initial. |
| M10 | Mémoire fragmentée | 🟢 Injouable si la défausse est vide. Récupérer un exemplaire gratuitement jouable ce tour avec Épuisement. Préserver ses propriétés natives si inutilisé. |
| M11 | [Légendaires](MAGE.md#5-légendaires) · Météore, Cathédrale de chair, Mains de l’horloger, Voix du roi mort, Grimoire vivant | 🟢 Cinq modèles retenus. Tester Dualité, premier sacrifice, premier lancement, Surcharge et création temporaire à coût réduit hors Grimoire. |
| M12 | Hors catalogue général · Le Soleil noir, Le Dernier Mot, Le Livre sans fin | 🟢 Principe des sorts interdits. 🔵 Trois exemples et accès par événement. Tester la perte de PV maximum, les résolutions immédiates et l’absence de copie récursive. |

**M13 · Continuité.** Les 29 modèles de la fiche portent leur identifiant. Les huit nouvelles clés sont `mage.c13`, `mage.r09` à `mage.r13`, `mage.l05` et `mage.l06`. Conserver `mage.c03` pour Geste vif et `mage.c11` pour Voix du caveau. Réserver `mage.c01` à Éclat d’obsidienne, `mage.r05` à Présage et `mage.l03` à l’ancienne légendaire Le dernier mot. Distinguer le sort interdit homonyme. `mage.r08` suit Rituel du sang. Les numéros du tableau des rares ne créent aucune clé.

## Pilleur de tombes

[Départ v4](../../data/decks/prototype_v4.json) · [Modèles disponibles](../../data/cards/prototype_v4.json) · [Fiche](PILLEUR.md) · [Contrat et or](Veille-2b6.md) · [Tests](../../tests/rogue_checks.gd)

**P01 · 🟢 Jouable.** Quatre Coups précis (2 + 30 % DEX dégâts, 20 % de critique de base), trois Dérobades (2 + 30 % DEX armure), Mort ou vif (Contrat puis 5 dégâts), Feinte (pioche 1 et ajoute 3 dégâts à la prochaine attaque du tour avant critique) et la carte de peuple. Le bonus cumulable concerne le premier impact ou chaque cible de la première vague de zone.

**P02 · 🟢 Jouable.** Un Contrat par cible, renouvelable pour deux tours sans cumul. Payer 10 PO et 1 énergie à la mort, toute cause, dernier ennemi compris. Reporter l’énergie si la mort survient en phase ennemie et que le combat continue. Une invocation peut porter Contrat sans prime. Ne jamais transférer la bourse entre incarnations. Elfe +10 points de critique éligible, Nain +5 PO par prime, Orc ×2,5 sur critique, Gobelin +40 PO une fois. Humain en attente du marchand.

### Récompenses du Pilleur

**Distribution du lot 2c.2e.** Les [16 communes](PILLEUR.md#16-communes), [16 rares](PILLEUR.md#16-rares) et [5 légendaires](PILLEUR.md#5-légendaires) sont recensées ci-dessous. La fiche v2 conserve les coûts et cibles de forge. Voir le [catalogue](../../data/cards/rogue_general_v1.json), les [tests métier](../../tests/rogue_general_checks.gd) et les [résultats des deux corrections](PILLEUR.md#observations-du-lot-2c2e).

| Repère | Modèles documentés | Dépendance ou arbitrage |
|---|---|---|
| P03 | Communes · Mise à prix, Exécuteur, Pointe d’argent, Pas de côté, Pied-de-biche, Coup bas, Menaces | 🟢 Contrat, critique et pioche, attaque préalable, retrait d’armure, statut négatif, seuil de Charisme. Vérifier l’ordre de chaque effet. |
| P04 | Lame dorée, Armure d’apparat, Pari sanglant, Poudre aveuglante | 🟢 Avarice sur l’or à la résolution, par tranches entières sans plafond. À 1 200 PO, Lame vaut 70. Mise à la confirmation. Refuser à 9 PO, payer 10 et recevoir 25 donne +15 hors prime. |
| P05 | Jet de fortune, Protection incertaine | 🟢 D20 distinct du critique, parité sur face naturelle, résultat modifié borné à 1–20. 🔵 Seuil ≥11 sans relance à 5, 10, 12 CHC, respectivement 45, 50, 55 %. Aperçu sans tirage. |
| P06 | Exhumation, Bouclier de fortune, Fouille rapide | 🟢 Création ou consommation de cadavres. Distinguer coût obligatoire et facultatif à réserve vide. Voir P14. |
| P07 | Rares · Le registre noir, Le poids de l’or, Intérêts composés, Bourse percée, Assurance, Mercenaire | 🟢 Distinguer primes, or courant, instantané à l’activation, dépenses réelles, remboursement et fins de tour. Une mise remboursée compte une fois. La gratuité et le sacrifice initial excluent le remboursement. |
| P08 | Danse des lames, Réflexes surnaturels, Double ou rien, Vol à la tire, Mauvais payeur | 🔵 Vérifier critique par impact, premier critique du tour, seuil du dé, survie après attaque et expiration du Contrat. |
| P09 | Les poches du défunt, Derniers préparatifs | 🟢 Un corps pour 10 à 30 PO et une pioche. Pour la seconde carte, choisir de 1 à 3 corps, chacun donnant 4 armure et une pioche. Bloquer les deux à zéro. |
| P10 | Dette de sang, Dos au mur, Contrefaçon | 🟢 [Or puis sacrifice facultatif](PILLEUR.md#or-et-sacrifices). +5 DEX et +5 CHC tant que les PV sont sous 30 %. [Copie temporaire à −1 énergie, minimum 0](PILLEUR.md#copies-cadavres-et-attaques). La créatrice s’épuise à la résolution, la copie à son utilisation. Seul le même modèle est exclu. |
| P11 | Légendaires · Le dernier contrat, La grande arnaque | 🟢 Contrat automatique et +1 DEX par Contrat honoré. Gratuité des dépenses en PO pour le tour, versement du bénéfice net sans double paiement. |
| P12 | Danse macabre, Le dé du destin, L’héritage du pendu | 🟢 Un impact par cadavre, bonus de la prochaine attaque au premier impact seulement. Choix entre deux D20. Carte gratuite pour le combat contre une [Malédiction temporaire parmi trois](PILLEUR.md#malédictions-de-combat). |
| P13 | Clés historiques | 🟢 Respecter [la liste réservée](PILLEUR.md#continuité-des-identifiants-historiques). Assurance `rogue.c06` (1 énergie, mise de 15 PO, 12 armure, restitution sans perte de PV dès le paiement jusqu’au prochain tour ou à la victoire, hors gratuité) et Le registre noir `rogue.l04` (pioche 2 et gagne 5 armure par Contrat honoré) sont désormais rares. Garder `rogue.f01` pour le gain historique de 1D20 PO, distinct du choix entre deux D20. |

**P14 · 🟢 Jouable pour le Pilleur.** Réserve, dépenses et action Fouiller sont intégrées. L’accès du Reliquaire spécialisé Nécromancien attend le lot des voies. Une mort ordinaire laisse un corps sauf créature particulière, une invocation zéro. Aucun plafond entre les tours. Vider à la fin du combat sauf Sac mortuaire. À réserve vide, Fouiller crée un corps pour 1 énergie une fois par tour, même face à un boss. Chez le Pilleur, montrer l’action avec une carte de consommation ou le passif du Profanateur. Aucune carte jouée, Malédiction, prime ou occupation d’un emplacement de fragment.

## Spécialisations

[Lot 4 et progression v9](ROADMAP.md#règles-de-progression--version-9) · [Guerrier](GUERRIER.md) · [Reliquaire](MAGE.md#spécialisations) · [Pilleur](PILLEUR.md#spécialisations-futures)

**V01 · 🟢 Absent.** Une seule voie, facultative et définitive. Accès par événement ou quatrième option après les boss des mondes 1 et 2. Remplacer les trois choix, garder le fragment garanti, masquer l’option si la voie est acquise. Consulter puis revenir conserve l’offre. 🟠 L’exception de changement par événement rare du Reliquaire reste à arbitrer face à la v9, y compris le sort des cartes déjà obtenues.

**Distribution future.** Pour le Guerrier, le passif ouvre cinq modèles sans ajout immédiat. Pour le Reliquaire et le Pilleur, garder le passif même si les trois premières communes sont refusées. Tester les huit combinaisons d’acceptation, y compris à la reprise. Ensuite, deux emplacements généraux et un troisième avec 50 % de chances de puiser dans la voie active. 🟠 Confirmer si les cartes proposées à l’entrée peuvent revenir.

| Repère | Voie et modèles décrits, tous absents du jeu | Effet à éprouver et cas limite |
|---|---|---|
| V02 | [Gardien](GUERRIER.md#gardien--tenir-sous-les-coups) · 5 | 🔵 Inébranlable, première attaque entièrement bloquée, armure différée après expiration. Exclure l’esquive. |
| V03 | [Berserker](GUERRIER.md#berserker--décider-du-prix-à-payer) · 5 | 🔵 Sang chaud, premier sacrifice du tour, bonus au premier impact par cible, y compris sur la carte qui paie. |
| V04 | [Maître d’armes](GUERRIER.md#maître-darmes--choisir-lordre-des-gestes) · 5 | 🔵 Alternance, deux attaques de noms différents de suite. Une défense intercalée interrompt la séquence. |
| V05 | [Élémentaliste](MAGE.md#élémentaliste) · 10 | 🔵 Résonance élémentaire, +4 à la première incantation offensive résolue du tour, une fois par cible. Aucun bonus sur annulation. |
| V06 | [Nécromancien](MAGE.md#nécromancien) · 10 | 🟢 Dernières volontés, cadavres et Fouiller. Accélérer une fois par tour en consommant un corps. Deux invocations maximum, actions de fin de tour dans l’ordre d’arrivée. Revoir la cible si l’une disparaît. 🔵 Variantes de soutien à la forge. |
| V07 | [Illusionniste](MAGE.md#illusionniste) · 10 | 🟢 Double de brume à l’ouverture puis tous les trois lancements, un seul leurre. Intercepter le premier coup et ses malus avant armure. Sur 3 × 4, laisser passer 8. Exclure poison, sacrifice et riposte du leurre. |
| V08 | [Chasseur de primes](PILLEUR.md#chasseur-de-primes--10-cartes) · 10 | 🔵 Travail rémunéré, Contrat gratuit à l’ouverture. Multiplier prime, bonus nain et énergie. Une prime de 10 + 10 + 5 doublée vaut 50 PO et 2 énergies. Résoudre l’expiration avant réapplication si la cible survit. |
| V09 | [Profanateur](PILLEUR.md#profanateur--15-cartes) · 15 | 🔵 Toujours prévoyant, un corps à l’ouverture, armure à la première consommation du tour quelle que soit la quantité. Tester les déclenchements de Malédictions et les copies. |
| V10 | [Flambeur](PILLEUR.md#flambeur--catalogue-à-concevoir) · 🟠 liste à définir | Bonne étoile remplace le D20 de combat une fois par tour après le jet. 🔵 10 PO. Résultat obligatoire. Avec deux dés, remplacer la paire entière. Exclure critiques, événements et butin. |

Les 70 modèles correspondent à 15 + 30 + 25 selon les tableaux des fiches actuelles. Les anciennes esquisses du Flambeur, les sorts interdits et les départs restent hors de ce total.

## Exploration et récits

[Exploration](EXPLORATION.md) · [Carte bis](Veille-2c1-bis.md) · [Abbaye](../../data/abbey.json) · [Parcours](../../src/journey.gd) · [Tests](../../tests/map_checks.gd)

| Repère | Règle | État et preuve | Suite ou contrôle |
|---|---|---|---|
| X01 | 🟢 Monde 1 fixe, contenu variable, choix durables | **V9 sur `main`** · [liaisons](../../src/abbey_paths.gd) et [mesures](../../tests/path_stats.gd). Quatre départs, au moins trois itinéraires sans salle commune, sept colonnes et 15 étapes finale comprise. | Conserver la carte enregistrée à la reprise. Avancer sans retour sur un graphe sans cycle ni impasse. La sortie doit rester accessible sans clé. |
| X02 | 🟢 Montrer les catégories à quatre déplacements et permettre seulement le premier. Cacher les secrets et leurs liens. | **Jouable** · [projection](../../src/abbey_projection.gd) et [contrôles v1 à v8](../../tests/vertical_map_checks.gd). Finale publique, lieux ordinaires lointains neutralisés. | Contrôler carte, survol, journal et rendu de secours après reprise. Aucun avertissement spécial sur le dernier accès. |
| X02a | 🟢 Faire défiler la carte, consulter la vue complète et se recentrer. Une élite peut être imposée par le trajet. | **Jouable** · [3a.7a](Veille-3a7a.md) et [essais des deux rendus](../../tests/vertical_map_visuals.gd). | Préserver la brume au-delà, les secrets et l’identité cachée de l’élite. Aucun détour garanti ni alerte spéciale. |
| X03 | 🟢 La corde des absents relie le puits, la sacristie et le beffroi | **Jouable** · couper ouvre 5S depuis 4B en V2 et le nom d’Agathe peut être révélé. Répondre modifie le beffroi 8A. Écouter ou éviter conserve la rencontre ordinaire. | Vérifier chaque conséquence inconnue, connue ou abandonnée. La perte d’accès reste interne tant qu’aucune découverte ne l’explique. |
| X04 | 🔵 Veillée, repas, stèle, colporteur, barque, halte | **Jouable** · ration +12 à la prochaine halte, halte +26 PV, baume +32 pour 6 PO. Passeur avec CHA, dialogue et D6 local. | Figer le jet à l’entrée, consommer une seule ration. Comparer la valeur des soins et de l’or au fil du parcours. |
| X05 | 🟢 Une incarnation, PV, deck, or et conséquences d’une salle à l’autre | **Jouable** · [chronique](../../src/chronicle.gd). | Nettoyer armure, statuts, Pactes, crédits et incantations. Conserver les exemplaires acquis et les décisions. |
| X06 | 🟢 [Cible du monde 1](BESTIAIRE.md), 15 ordinaires, 3 événementiels, 5 élites et 3 boss. Élites et mini-boss fusionnés en une seule catégorie. | **Jouable sur `main`** · [3a.4](Veille-3a4.md) réunit les 26 adversaires. | Trois élites et une finale par aventure v6. Les anciennes finales restent en place à la reprise. |
| X06a | 🟢 [Sonneur noyé](BESTIAIRE.md#sonneur-noyé) à 58 PV, secret des trois coups, Rage progressive et Battant rouillé. | **Jouable** · version à 58 PV et fragment Écho des profondeurs garanti. Les aventures v1 à v4 conservent le prototype à 28 PV. | En 3b, infliger à un ennemi 18 dégâts si exactement trois attaques ont été jouées ce tour à l’activation, sinon 6. |
| X06b | 🟢 [Frère sans visage](BESTIAIRE.md#frère-sans-visage) à 64 PV, confessionnal, imitation à 32 PV et Visage de cire. | **Jouable** · deux jets au choix, purification sur réussite, restitution de l’or à la victoire et fragment Souvenir garanti. | En 3b, reprendre en main une carte de la défausse à son coût normal. Activation impossible à défausse vide. |
| X06c | 🟢 [Dernier fidèle](BESTIAIRE.md#dernier-fidèle) à 76 PV, trois tests au D6, paix ou combat, transformation à 38 PV. | **Jouable** · les deux issues donnent la relique et le fragment. La lanterne soigne 15 PV sous 25 % à la première victoire éligible du monde. | En 3b, activer Dernière bénédiction pour 6 PV et 8 armure. |
| X06d | 🟢 [Trois reliques de victoire](Veille-3a3b.md) annoncées avant le risque. | **Jouable** · Éclat de bronze, Sceau des oubliés et Serment brisé, sans perte de l’artefact initial. | [Gains et usages](../../tests/relic_checks.gd), issues pacifiques, sauvegardes anciennes et reprise en combat. |
| X06e | 🟢 Effets au contact et dernier geste avant le dialogue. | **Jouable** · [gravures](../../veille_visuals/IMPACTS.md), réduction des effets et panneaux de résultat. | [Contrôles en fenêtre](../../tests/impact_visuals.gd) sur les deux camps et interruption durant le dernier coup. |
| X07 | 🟢 Exactement trois mondes, deux destinations après chacun des deux premiers boss, sans répétition | **Absent** · [lot 5](ROADMAP.md#ordre-de-réalisation). | Tester six parcours ordonnés depuis A avec B, C, D. Une règle de terrain et un boss par destination. Terminer au troisième, mesurer durée et difficulté. |
| X08 | 🟢 Événements à conséquences, options de peuple ou de classe, issue accessible à tous | **Partiel** · une chaîne locale, persistance entre mondes à créer. | Lot 6, Flambeur contre de l’or, deux événements courts et chaîne en trois temps. Montrer coût et effet avant accord. Un refus préserve les occasions futures. Tester les promesses sur chaque trajet. |

## Récompenses et fragments

[Butin actuel](REWARDS.md) · [Règles](../../data/rewards.json) · [Tirages](../../src/rewards.gd) · [Tests](../../tests/reward_checks.gd) · [Cible v9](ROADMAP.md#règles-de-progression--version-9)

| Repère | Règle | État et preuve | Suite ou contrôle |
|---|---|---|---|
| R01 | 🟢 Combat ordinaire, or et zéro ou une carte sur trois, sans potion ni relance | **Jouable** · passer conserve l’or et le résultat de fragment. Seule l’Obole ajoute 4 PO. Les primes restent acquises. | Figer l’offre pendant la consultation du deck et après rechargement. Empêcher toute deuxième attribution. |
| R02 | 🟢 Modèles distincts dans une offre, doublons de deck admis même légendaires. Aucun biais de synergie. | **Jouable** · 24 modèles du Guerrier, 29 du Reliquaire et 37 du Pilleur. `starter_fallback` reste nécessaire à la relecture des anciennes offres. | Tirer les rangs avant les modèles. Séparer rang tiré et rang proposé. Exclure les cartes de peuple, les neutres et les voies non éligibles. Voir S01. |
| R03 | 🔵 À CHC 10, répartition commune / rare / légendaire de 75/23/2, 65/31/4, 55/38/7 % selon le monde | **Jouable** au monde 1, **isolé** ensuite · [mesures](REWARDS.md). | Après retrait des bonus de combat, chaque point de CHC déplace −0,9 / +0,75 / +0,15 point. Tester les extrêmes indépendamment du barème critique. |
| R04 | 🟢 Or, fragment, source et rangs indépendants de la classe à conditions égales en v2 | **Jouable** · graine 2, Cloche fendue, 0a → 1c, Sonneur, 14 PO hors prime et aucun fragment pour les trois classes. | Garder le choix de modèle propre au catalogue. Comparer les résultats à CHC égale. Préserver les offres historiques. |
| R05 | 🔵 Or du monde 1 par catégorie, 10–15, 20–30, 50–75 PO. Les 30–45 PO sont réservés aux anciennes cartes | **Jouable** · nouvelles aventures de test, boss payé et soin complet. Les reprises sans `special` conservent les anciennes règles. | Séparer catégorie du lieu et composition rencontrée. Les tables des boss et des mondes suivants ne prouvent pas leur jouabilité. |
| R06 | 🟢 Élite, une carte facultative parmi trois, un artefact garanti à prendre ou à laisser indépendamment et 50 % de chance de fragment | **Jouable** · [choix et reprises](../../tests/special_reward_checks.gd). À CHC 10, cartes à 45/50/5 % par emplacement. | Relique à 65/33/2 % à CHC 10. Obole éligible dès cette victoire. Quatre combinaisons de prise ou de refus contrôlées. |
| R07 | 🟢 Boss, trois propositions distinctes. Spécialisation dès la fin du monde 1 au lot 4. | **Jouable** · trois dons et [essai libre](../../tests/special_reward_visuals.gd). À CHC 10, par emplacement, 45 % de +2 et 5 % de +3, reliques à 15/34/1 %. | [Transferts de Chance](../../tests/special_reward_stats.gd) contrôlés. Les voies et leur acquisition préalable relèvent du lot 4. |
| R08 | 🟢 Fragment ordinaire dès la première incarnation, un au plus, 30 % par victoire | **Partiel** · trace `fragment_rolls` et source, aucun objet activable. | [Tirage](../../src/rewards.gd) parmi les membres initiaux vaincus, doublons compris, hors invocations. |
| R09 | 🟢 Reproduire le pouvoir ennemi, activations multiples dans l’ordre choisi. Persister entre mondes. | **Absent** · [lot 3b](ROADMAP.md#fragments-dâme--dès-la-première-incarnation). | Annulation et cible invalide ne consomment rien. Remplacer ou abandonner à inventaire plein. 🔵 Trois places et coût nul. |
| R10 | 🟢 Fragment du boss garanti en plus du choix, finale comprise | **Partiel** · fragment garanti au sommet, puis choix du don en 3a.5a. Pouvoirs en 3b. | Tester double clic et reprise avec réserve pleine. 🟠 Définir l’usage du fragment final après victoire. |

## Forge, marchand et neutres

[Services du lot 3c](ROADMAP.md#le-forgeron) · [Neutres](ROADMAP.md#cartes-neutres) · [Pactes](MODIFIERS.md) · [Exemplaires](../../src/card_instance.gd)

| Repère | Règle | État et preuve | Cas de référence ou reste à faire |
|---|---|---|---|
| F01 | 🟢 Forge dédiée, plusieurs améliorations et au plus une destruction par visite | **Absent** · type de lieu réservé. | Montrer la copie et le résultat avant confirmation. Annuler sans débit. Recharger sans remettre à zéro. Détruire la carte de peuple sans retirer le passif. 🟠 Prix de destruction à définir. |
| F02 | 🟢 Prix croissant par achat, indépendant de la destruction. Évolution propre à une copie, fixe par défaut, branches explicites ou transformation exclusive d’événement. | **Absent** · les colonnes Forge sont des cibles. | 🔵 Une évolution définitive, 30 + 45 + 60 = 135 PO puis +15 par achat. Repartir à 30 à la visite suivante. Taille profonde ou Entaille précise sur un seul Coup d’épée. |
| F03 | 🔵 Carte déjà améliorée dans 15 % des offres du monde 3, un seul emplacement | **Absent** · [hypothèse](ROADMAP.md#cartes-déjà-améliorées--propositions-à-tester). | Tirage figé, garder les sources des cartes neutres. |
| F04 | 🔵 Marteau des trois serments, trois prochaines acquisitions permanentes éligibles | **Absent** · inclure achats et événements. | Refus, cartes temporaires, souvenirs, modèles sans évolution et cartes déjà améliorées ne consomment rien. Enregistrer branche, copie et charge ensemble. |
| F05 | 🟢 Marchand, remise Négociateur hors forge, retrait et offre de neutres | **Partiel** · baume du colporteur uniquement dans [l’abbaye](EXPLORATION.md). | Vérifier les prix, l’absence de remise à la forge et la conservation du stock à la reprise. |
| F06 | 🟢 Neutres toutes classes, uniquement marchand et événements | **Absent** · sept essais, Pile ou face, Tout ou rien, Le prix du sang, Main du destin, Dernier recours, Pacte du Fossoyeur, Dé pipé. | Exclure départ et tout butin de combat. Tester la copie interclasse sans déblocage implicite de ressource. |
| F07 | 🟢 Six Pactes neutres soumis aux mêmes restrictions | **Isolé** · [données](../../data/cards/stat_pacts.json), [scénario](../../tests/fixtures/modifiers_scenario.json). Force du colosse, Grâce spectrale, Cœur de pierre, Esprit éveillé, Faveur du destin, Voix souveraine. | Vérifier sources multiples et reprise. Élan croissant sert d’exemple de progression au test. |

## Malédictions et reliques

[Annexes 5.6 à 5.9](Veille-2b4-bis-v3.md#annexe-de-conception-56--malédictions-et-reliques-maudites) · [Contenu funéraire](PILLEUR.md#reliques-et-rencontres-futures)

**[D20 · 3a.6c](Veille-3a6c.md) intégré sur `main`.** Jets réels du Pilleur et du Reliquaire, paire obligatoire cliquable, lecture de la Chance et des conséquences, reprise immobile et effets réduits. Les relances de spécialisation, les critiques et les D6 sont hors périmètre. [Règles et reprise](../../tests/dice_checks.gd) · [Parcours graphique](../../tests/dice_visuals.gd) · [Essai manuel](../../README.md#jets-de-d20--3a6c).

**[Incantations et cartes · 3a.6b](Veille-3a6b.md) intégrées sur `main`.** Chaque sort dispose de son propre cercle de consultation et de sélection par clic ou glisser-déposer, jusqu’à quatre cercles. La pastille indique les tours restants. Le socle conserve le choix en attente tant que le joueur n’a pas confirmé. Le combat signale les mouvements de cartes sans les sauvegarder. [Contrôles et limites](PROGRESS.md) · [Recette en fenêtre](../../tests/casting_ui_visuals.gd).

**[Artefacts · 3a.6a](Veille-3a6a.md) intégrés sur `main`.** Les 25 gravures sont actives par défaut. La collection comprend trois objets historiques communs, douze modèles de base, sept liés aux niveaux et trois exclusifs aux rencontres. Le sanctuaire propose un objet historique et deux autres communs accessibles. [Offres et reprises](../../tests/artifact_checks.gd) · [Acquisition, inventaire et barre hors carte](../../tests/artifact_visuals.gd). Les termes « relique » des fiches antérieures et les clés historiques désignent désormais les artefacts.

**Catalogue 3a.5a validé sur `main`.** Les [douze modèles](../../data/relics.json) et leurs [effets en combat](../../tests/relic_combat_checks.gd) comprennent [cinq communes](Veille-3a5.md#communes-validées), [cinq rares](Veille-3a5.md#rares-validées) et [deux légendaires](Veille-3a5.md#légendaires-validées). Le Trésor des rois morts récompense l’épargne et le Balancier du beffroi donne 1 énergie de plus aux tours pairs. L’[inventaire des reliques](Veille-3a5.md#reliques-déjà-conçues) distingue les vingt concepts antérieurs, dont le Marteau des trois serments (F04), et les quatre gains d’événement déjà jouables.

**Premier marché jouable.** Les trois classes peuvent acquérir [Souvenir noyé](../../data/cards/curses_v1.json) à la stèle. Le Pilleur peut aussi recevoir trois Malédictions temporaires. Les autres marchés, Malédictions et reliques de cette section restent à développer. Les valeurs restent à équilibrer.

| Repère | Décision ou piste | Contrôle futur |
|---|---|---|
| L01 | 🟢 Toutes classes. Acquisition explicite à l’événement, contrepartie visible et appliquée une fois. | Aucun ajout retardé ou automatique par Fouiller, consommation de cadavre ou usage normal d’une relique. Enregistrer prix et gain ensemble. |
| L02 | 🟢 Première pioche par exemplaire et par combat, main initiale comprise. Forme A avec malus, forme C avec neutralisation payante et Épuisement. | La défausse ne dissipe rien. Une seconde pioche ne répète rien. Neutraliser une copie sur deux sans restituer les PV ou dépenses déjà perdus. |
| L03 | 🟢 Passagère, temporaire, persistante, permanente ou liée | Un combat, deux à cinq, fin du monde, fin d’incarnation ou condition. 🔵 Décompter un combat achevé même sans pioche, jamais deux fois après reprise. |
| L04 | 🟢 Souvenir noyé jouable, +30 PO, −2 INT à la première pioche de chaque combat jusqu’à neutralisation pour 1 énergie. [Marché de la stèle](MAGE.md#règles-des-rares-du-lot-2c2d). | 🟢 [Trois effets temporaires retenus pour le Pilleur](PILLEUR.md#malédictions-de-combat), jouables. 🔵 Les [six autres pistes](Veille-2b4-bis-v3.md#premier-catalogue-à-tester) restent à examiner. |
| L05 | 🟢 Retrait marchand et événement rare de l’Exorciste | Afficher coût, durée et condition. 🟠 Tarifs, forge, exception des cartes liées et purification des reliques à décider. |
| L06 | 🟢 Sept reliques maudites retenues | Soif de sang, Le Prix du savoir, La Pièce maudite, Le Sixième Doigt, Le Cœur pétrifié, La Couronne sans roi, Les Chaînes du bourreau. Tester le jet unique de la Pièce et la carte temporaire par combat de la Couronne. |
| L07 | 🔵 Cinq pistes de synergie | Chapelet brisé, Encens noir, Évangile interdit, Couronne du damné, Reliquaire des pécheurs. Contrôler le comptage des cartes avant distribution et les boucles de pioche. |
| L08 | 🟢 Reliquaire des condamnés, Cœur, Pièce, légendaire contre deux Malédictions permanentes ou départ. Fouille réservée au Pilleur puis départ. | 🔵 25 à 60 PO. 🟠 Variante INT ou FOR à difficulté 15, une seule tentative pour réduire le prix à une carte de cinq combats. |
| L09 | 🔵 Reliques de corps et de fortune | Pelle du Fossoyeur, Dent en or, Aiguille du croque-mort, Sac mortuaire, Cloche des disparus, Crâne du saint. Vérifier le transport limité à deux corps. Le trésor des rois morts suit les tranches de 100 PO pour toutes les classes. |
| L10 | 🟢 Objets funéraires maudits, cartes uniques d’événement à prix annoncé | Couronne du roi sans visage, Main du condamné, Les trente pièces du traître, Linceul de la première morte. Une Malédiction associée peut être retirée en gardant l’objet. Vérifier séparément les pertes de VIT ou de PV maximum. |

## Incarnations et déblocages

[Univers](UNIVERS.md) · [Souvenirs v9](ROADMAP.md#souvenirs--après-la-cinquième-mort) · [Chronique](../../src/chronicle.gd) · [Sauvegardes](../../tests/save_checks.gd) · [Carte](../../tests/map_checks.gd)

| Repère | Règle | État et preuve | Suite ou contrôle |
|---|---|---|---|
| H01 | 🟢 Une âme, des corps successifs, certains habitants la reconnaissent. Le Fossoyeur présente trois dépouilles. | **Partiel** · choix du corps et historique. | 🔵 Désir de briser le cycle comme point de départ. 🟠 Cause, rôle du Fossoyeur, prix et fins ouverts. Préserver l’humour noir et les récits par les lieux. |
| H02 | 🟢 Profil durable distinct de la partie active. Enregistrer chaque incarnation au départ, ses faits marquants et son issue. | **Partiel** · identité, classe, peuple, bilan, cause et traces de fragments. Les faits et le journal de `active.journey` cessent avec la partie active. | Conserver les exploits nécessaires aux souvenirs avant clôture. Relire une incarnation terminée, sans reconstruire ses faits à partir d’une nouvelle graine. |
| H03 | 🟢 Première mort, répliques modifiées. Premier boss vaincu, ouverture d’un peuple. | **Absent** · compteurs et données de peuples disponibles. | Faire persister chaque déblocage une fois. Définir le peuple concerné avant distribution. |
| H04 | 🟢 Cinquième mort définitive, rencontre unique mise en attente, déblocage à la conclusion du dialogue | **Partiel** · en duel, `Chronicle._finish` inscrit `gravedigger = pending`. Les morts de l’aventure d’essai sont comptées, mais la branche `journey` exclut cette programmation. Dialogue et déblocage absents. | Lot 6b. Quatre morts et deux victoires laissent verrouillé. Au cinquième décès éligible, recharger avant et après dialogue. Exclure abandons et résurrections suivies de poursuite. 🔵 Accueil au sanctuaire avant les corps. |
| H05 | 🟢 Souvenir lié à un exploit réel ou à la dernière mort réelle, avec origine indiquée | **Absent** · dépend de H02 et H04. | 🔵 Exemple d’immunité après mort par Poison. Défausser et repiocher avant usage, supprimer de toute la partie après usage, sans duplication ni effacement de l’historique. |
| [XP de classe · 3a.5c.1](Veille-3a5c1.md) | Guerrier seul au départ, Reliquaire au niveau 2 du Guerrier, Pilleur au niveau 2 du Reliquaire. XP par classe à la fin de la partie, défaites comprises. | **Intégré** · dix niveaux sur la carte de test. Les anciens profils ayant déjà joué gardent les trois classes. | [Contrôles](Veille-3a5c1.md#contrôles-sur-profil-isolé) · 300 offres, dix niveaux, reprises et abandon. Rythme en partie réelle à observer. |
| [Contenus par niveau · 3a.5c.2](Veille-3a5c2.md) | Accès à 18 cartes existantes, trois légendaires de maîtrise et sept artefacts. | **Intégré** · niveaux figés au départ, bilan relisible et accès conservés en reprise. | [Contrôles](../../tests/unlock_checks.gd) et [limites](PROGRESS.md). Choix et passifs des voies prévus au lot 4. |
| H06 | 🟢 Première victoire finale, éditeur de classe. Victoire avec chacune des trois classes de base, nouvelle classe. | **Absent** · la conclusion `world_test` dans [Journey](../../src/journey.gd) ne compte pas comme victoire finale. | Lot 7. Garder l’éditeur verrouillé avant le vrai seuil. Recharger un profil débloqué et terminer une traversée avec une création. |
| H07 | 🟢 Quêtes pour peuples et artefacts secrets, victoires répétées pour les révélations, conditions cachées pour le véritable boss et plusieurs fins | **Absent** · une quête locale de prototype existe. | 🟠 Contenu et conditions à préciser sans révéler une piste inconnue. Tester les déblocages séparément des profils à graine personnalisée. |

## Présentation et recette

[Direction artistique](ART_DIRECTION.md) · [Présentation du duel](../../src/duel_stage.gd) · [Groupes](../../src/group_view.gd) · [Contrôles du README](../../README.md#vérifier)

| Repère | Cible | État et preuve | Vérification restante |
|---|---|---|---|
| A01 | 🟢 Gothique original en 2D, silhouettes lisibles, contrastes et accessoires animés | **Partiel** · [scène de combat](../../veille_visuals/battle_view.gd), variantes du Guerrier, Reliquaire C2, Déterreur B, Guetteur et quatre acteurs de groupe. | Vérifier les variantes de peuple, les silhouettes à cinq acteurs, intentions, ligne de sol et reprise directe de la seconde forme. [Essai des acteurs](../../tests/art_enemies/integration.gd). |
| A01a | 🟢 [Arènes de combat](Veille-3a8a.md) · zones, élites et salles spéciales | **Intégré sur `main`** · neuf illustrations validées, [sélecteur et reprises](../../tests/arena_checks.gd) et [rendu en combat](../../tests/arena_visuals.gd) contrôlés aux trois tailles. | Conserver le placement de la Veuve pendant [l’allumage et le deuil](../../tests/finale_visuals.gd). |
| A02 | 🟢 Résolution indépendante des animations | **Partiel** · la vue présente les événements du moteur. | Contrôler interruption et rechargement sans nouvel effet, prévoir une présentation immobile complète. |
| A03 | 🟢 Une seule protection affichée « Armure » | **Partiel** · même mécanique, libellés « blocage » encore présents dans [l’interface](../../src/main.gd) et [les intentions](../../src/intentions.gd). | Harmoniser les textes lors du lot d’interface, préserver les calculs et les identifiants. |
| A04 | 🟢 Deck consultable, piles, recherche, tris et détails, ordre de pioche confidentiel | **Jouable** · [vue](../../src/deck_view.gd), [tests](../../tests/deck_checks.gd). [Reliquaire](ART_DIRECTION.md#cartes-du-reliquaire) validé en l’état avec 42 illustrations, un motif pour les 29 récompenses du Reliquaire et un dessin provisoire pour Souvenir noyé. [Six motifs provisoires](ART_DIRECTION.md#motifs-du-pilleur) validés pour le Pilleur. | Le joueur confond plusieurs illustrations. Conserver les dessins actuels pour le moment. Étendre les comparaisons avant/après, seuils et cartes affectées aux futurs choix. |
| A04a | 🟢 [Interface de combat](Veille-3a2b.md) · main en arc, piles latérales, vie et blocage, intentions, halo | **Validé sur `main`** · [éventail](../../src/hand_fan.gd), [jauges et bulles](../../src/intent_view.gd), [recette aux trois tailles](../../tests/combat_ui_visuals.gd). | Préserver le survol à 125 % et l’accès aux piles. À dix cartes, une voisine peut masquer la fin d’un titre. |
| A05 | 🟢 Carte de registre funéraire à l’encre, police Lora, brume et zoom | **Jouable** · [carte](../../veille_visuals/cartography/abbey_map.gd), [secours](../../src/route_map.gd), [essais](../../tests/map_visuals.gd). | Recueillir l’avis du joueur sur densité et lecture des embranchements. Vérifier icônes à 24, 32, 48 px, clavier, souris et secrets. |
| A06 | 🔵 Équilibrage 2b.9 et question fondatrice du Pilleur, Chance ou Charisme | **Partiel** · simulations techniques et [parcours Guerrier](../../tests/warrior_route.gd). | Comparer les trois classes sur cinq graines communes au deuxième tour. Observer les choix expliqués par le joueur, l’intérêt des attributs, les sacrifices et le plaisir du combat. |
| A07 | 🟢 Démo PC en français, sons, transitions, réglages et export | **Absent** comme livraison finale · lot 8. | Vérifier une partie sauvegardée, l’export et les ressources. Faire jouer trois personnes sans explication. Contrôler toute interface modifiée à 1280 × 720, 1600 × 900 et 1920 × 1080. |

## Règles remplacées

[Journal des arbitrages](DECISIONS.md) · [Historique](archives/ROADMAP-v8.md)

| Repère | 🔴 Retiré ou remplacé pour les nouvelles parties | Règle à conserver |
|---|---|---|
| T01 | Budget fixe de 50, anciens indices, Voleur, traits aléatoires et passifs séparés | D02 à D05. Clé `rogue` et migration par nom. |
| T02 | Affinités de dégâts, critique implicite, Coup de bouclier au départ, anciennes cartes de peuple | C02, C03, G01 et les cinq cartes de départ actuelles. |
| T03 | Dépense systématique de 10 PO sur Mort ou vif, Poison dans les récompenses de classe, anciennes relances | P01, P02, P05 et V10. La prime suit l’élimination. |
| T04 | Fragment ordinaire à 15 %, gain fixe de 5 PO, préfixe de tirage dépendant de la classe pour l’or | R01 à R08. Garder la lecture historique et les paiements déjà engagés. |
| T05 | Avertissement de perte du dernier chemin secret, carte V1 comme défaut, seuil de cinq décès pour tous les événements | X01 à X03 et H04. La V1 reste lisible. Seule la rencontre de déblocage dépend de ce seuil. |
| T06 | Même procédure d’acquisition de voie pour toutes les classes | V01 à V10. Respecter les règles propres à chaque classe. |

## Mise à jour

1. Suivre les repères concernés depuis le plan du lot. Réserver ce document à l’intégration pour éviter les modifications concurrentes.
2. Lors d’une décision du joueur, renseigner [DECISIONS](DECISIONS.md) et la fiche métier. Conserver ici la référence et distinguer validation, essai, question ouverte et règle remplacée.
3. À la livraison, actualiser l’état, la preuve, le contrôle restant et le résumé. Conserver les repères existants. Inscrire la révision examinée et les résultats réellement obtenus dans [PROGRESS](PROGRESS.md).
4. Reprendre avec le [workflow](WORKFLOW.md) et son journal. Un résultat de test confirme un comportement observé. Le joueur garde la validation du lot, de l’équilibrage, de la direction artistique et des publications Git.
