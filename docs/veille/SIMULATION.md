# Comparer les décisions dans l’Abbaye

[Objectifs validés](Veille-3a1b.md) · [Résultats](PROGRESS.md) · [Démarrage](../../README.md) · [Simulateur](../../tests/behavior_sim.gd)

## Question posée

Comment un joueur qui a effectué environ dix parties choisit-il son chemin, ses récompenses et les risques qu’il prend en combat ? Les trois profils servent d’hypothèses pour la comparaison. Le jeu ne sélectionne aucun profil à la place d’une personne et ne change pas de difficulté au fil des parties.

## Reproduction

Depuis la racine du projet avec Godot 4.8 standard et assertions actives, effectuer l’import initial sur une copie neuve. Le harnais travaille en mémoire. La première ligne rejoue une seule aventure avec les décisions. Les deux suivantes mesurent les trois profils et les trois classes sur les mêmes graines avec la distribution de 3a.1b puis celle de 3a.2. La dernière conserve le pilote historique de 3a.1 comme témoin.

~~~sh
godot --headless --script tests/behavior_sim.gd -- 1 64 intermediate rogue trace 3
godot --headless --script tests/behavior_sim.gd -- 300 1 all all runs 3
godot --headless --script tests/behavior_sim.gd -- 300 1 all all runs 4
godot --headless --script tests/abbey_world_sim.gd -- 100 1
~~~

Le nouveau harnais lit les paramètres dans cet ordre après `--`.

1. Nombre de graines puis première graine.
2. Profil parmi `beginner`, `intermediate`, `experienced` ou `all`.
3. Classe parmi `rogue` (Pilleur), `mage`, `warrior` (Guerrier) ou `all`.
4. Niveau de sortie. `summary` donne les totaux. `runs` ajoute une ligne JSON par aventure. `trace` détaille aussi les décisions. Les identifiants techniques permettent de retrouver les modèles indépendamment des libellés.
5. Version de carte. `3` rejoue le témoin de 3a.1b, `4` reste la valeur par défaut de [3a.2](Veille-3a2.md), `5` ajoute les rencontres de 3a.3, `6` les trois boss de 3a.4, `7` la progression de 3a.5b.2a et `8` les réglages de 3a.5b.2b.
6. Récompenses. `legacy` par défaut préserve les séries historiques. `special` active les offres de 3a.5a sur les cartes v6, v7 ou v8.
7. Pilote. `classic` préserve les décisions historiques. `modern` active les choix de 3a.5b.2b. Le pilote par défaut est `modern` pour la v8 et `classic` pour les autres versions.

La priorité des deux itinéraires du témoin historique est imposée. Comparer séparément les décisions du nouveau pilote, qui peut bifurquer. Ne pas agréger les deux itinéraires du témoin avec la nouvelle campagne.

## Campagnes appariées 3a.5b.1

Depuis une copie importée, sous PowerShell 7, utiliser deux noms de fichiers libres hors du dépôt. Les journaux contiennent les lignes `RUN` nécessaires à la comparaison. Prévoir plusieurs minutes par commande Godot.

~~~powershell
$dir = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString())
New-Item -ItemType Directory -Path $dir | Out-Null
foreach ($mode in 'legacy', 'special') {
    godot --headless --script tests/behavior_sim.gd -- 300 1 all all runs 6 $mode *> "$dir/$mode.log"
    if ($LASTEXITCODE) { throw "Campagne interrompue ($mode)" }
}
node docs/veille/compare_campaigns.mjs "$dir/legacy.log" "$dir/special.log"
~~~

Le [comparateur](compare_campaigns.mjs) vérifie les 2 700 paires, les étapes jusqu’à la première victoire d’élite, les dons de boss et les compteurs avant de produire un bilan JSON. En troisième argument facultatif, un journal v6 d’avant instrumentation permet de vérifier chaque champ historique. Les trois profils partagent les graines. Ne pas additionner leurs résultats pour estimer le taux d’un joueur intermédiaire.

Pour rejouer une décision, remplacer `300 1 all all runs` par `1 2 intermediate rogue trace` dans les appels à Godot. Adapter la graine et la classe au parcours étudié. Les [mesures et conventions](DIAGNOSTIC-3a5b1.md) distinguent le combat du boss, la clôture et les ressources réellement utilisées.

## Progression des rencontres 3a.5b.2a

Comparer deux distributions avec les mêmes règles de récompenses. Les tests par emplacement portent sur toutes les cartes générées, les pertes sur les trajets réellement joués. [Résultats et limites](COURBE-3a5b2a.md).

~~~powershell
godot --headless --script tests/abbey_progression_checks.gd
if ($LASTEXITCODE) { throw "Échec du test des rencontres" }
$dir = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString())
New-Item -ItemType Directory -Path $dir | Out-Null
foreach ($version in 6, 7) {
    godot --headless --script tests/behavior_sim.gd -- 300 1 all all runs $version special *> "$dir/v$version.log"
    if ($LASTEXITCODE) { throw "Campagne interrompue (v$version)" }
}
node docs/veille/compare_progression.mjs "$dir/v6.log" "$dir/v7.log"
~~~

Pour lire le détail d’un trajet, passer par exemple `1 2 intermediate rogue trace 7 special` après `--`. Rejouer en remplaçant `7` par `6` pour le témoin. Le [comparateur](compare_progression.mjs) exige deux séries complètes en mode `runs`. Une répétition se compte à partir du rang 4 par rapport au dernier combat ordinaire, quel que soit le nombre de salles intermédiaires.

## Comment lire les choix

Voir les analyses du [ciblage face à la Veuve](VEUVE-DECISIONS.md) et du [choix de jouer ou de passer face au Grand Sonneur](SONNEUR-DECISIONS.md). Les variantes sont des essais isolés à l’entrée du boss. Le témoin `classic` reprend les décisions historiques. Les [essais de 3a.5b.2b](RESULTATS-3a5b2b.md) utilisent `modern`. La v8 emploie `modern` par défaut, les versions précédentes `classic`. On peut croiser règles et pilote en passant un huitième argument, par exemple `600 1 intermediate all runs 8 special classic`. Sans arguments, le banc conserve son témoin historique v4.

Pour la Veuve, la [diversification des stratégies selon l’expérience](VEUVE-DECISIONS.md#cinq-décisions-validées) est active avec `modern`. Pour les essais, le joueur retient la priorité à l’Enfant puis à la Veuve dans 15 % des rencontres du débutant, 35 % de celles de l’intermédiaire et 65 % de celles de l’expérimenté. L’intermédiaire reconnaît le coup qui interrompt le Bourreau dans 50 % des occasions. Garder la décision habituelle dans les autres cas pour préserver les erreurs et la prise de risque. Ces taux concernent uniquement le simulateur.

Pour le Grand Sonneur, les [deux évolutions du pilote](SONNEUR-DECISIONS.md#six-décisions-validées) sont actives avec `modern`. Permettre une attaque qui peut déclencher la transition et lever la consigne de passer si l’aperçu de fin de tour reste mortel. Garder des profils distincts. Les seuils du tableau décrivent le témoin actuel.

Pour les [cinq élites](ELITES-DECISIONS.md), compter les décisions de trajet avant de comparer les combats. L’icône ne révèle pas l’identité de l’adversaire. Distinguer les embranchements où l’élite est évitable des situations où toutes les sorties du rang y mènent.

Pour le [Bourreau](ELITES-DECISIONS.md#cinq-décisions-validées-pour-le-bourreau), la reconnaissance de l’interruption reste stable pendant le tour. Pour le [Prieur](ELITES-DECISIONS.md#cinq-décisions-validées-pour-le-prieur), il valide un essai distinct qui lève la pénalité de 19 points si une carte de blocage dépense la dernière énergie alors qu’une perte de PV est prévue.

### Reconnaître deux attaques décisives · 3a.5b.2b

Le [diagnostic sur 600 départs du Pilleur](PILLEUR-COMBATS.md) a mesuré une reconnaissance systématique. Le joueur valide pour les trois classes un essai à 25 %, 60 % et 90 % selon l’expérience. Employer les informations accessibles au joueur, avec une décision reproductible sans consommer de tirage du jeu. Réévaluer la main après chaque action. Éviter de compter deux fois une remise, une prime de première attaque ou un bonus de prochain impact. Conserver le témoin pour distinguer les effets des choix du pilote de ceux des nouveaux réglages des ennemis.

Pour les [Jumeaux](ELITES-DECISIONS.md#cinq-décisions-validées-pour-les-jumeaux), tester une priorité au Raturier dans 50 % des rencontres du profil intermédiaire. Fixer la tendance une seule fois par combat sans consommer les tirages du jeu. Dans les autres cas, garder le choix habituel. Comparer cet essai au témoin avant de modifier la Sentence. Le diagnostic initial mesure une priorité systématique. Ces essais sont actifs avec `modern`.

Pour la [Matrone](ELITES-DECISIONS.md#décisions-validées-pour-la-matrone), le joueur valide un essai de répartition par combat. Viser les deux chiens en premier dans 50 % des cas, un chien puis la Matrone dans 35 %, et la Matrone en premier dans 15 %. Comparer à réglage de Rafale identique. Le [diagnostic du Pilleur](PILLEUR-COMBATS.md) utilise le pilote et les adversaires actuels pour la traversée, puis isole les décisions au boss.

Les scripts [de décision](../../src/behavior_pilot.gd), [de combat](../../src/behavior_combat.gd) et [d’évaluation du deck](../../src/behavior_rewards.gd) ne sont appelés que par les simulations. L’aléa propre au pilote dépend d’une graine et du compteur d’actions validées, transitions ennemies comprises. Consulter un plan n’avance aucun de ces compteurs. L’état du pilote peut être restauré pour les tests sans ajouter de données à la sauvegarde du joueur.

Les paramètres ci-dessous sont des hypothèses de travail. Ce sont des seuils pour un tirage uniforme de 0 à 99, soumis aux conditions de chaque décision. Le résultat observé dépend des options disponibles. Un même tirage peut intervenir dans plusieurs choix de priorité à l’intérieur d’une décision. Quand plusieurs destinations obtiennent le meilleur score, le pilote les départage uniformément avec une graine distincte par rang, indépendante du compteur de décisions, de ce premier tirage et des flux de jeu. La trace donne la destination retenue. Pour compter toutes les occasions offertes, examiner aussi les issues accessibles à cet instant du rejeu.

| Situation | Débutant | Intermédiaire | Expérimenté |
|---|---|---|---|
| Privilégier la rareté à l’offre | Toujours | Tirage inférieur à 22 | Évalue les effets et le deck |
| Favoriser un trajet plus risqué | Tirage inférieur à 46 | Inférieur à 28 | Inférieur à 12 si au moins la moitié des PV |
| Préparer une attaque disponible | Aucune priorité spéciale | Tirage d’au moins 18 | Priorité systématique hors urgence |
| Accentuer l’attaque quand la menace est positive et non létale | Tirage inférieur à 38 | Inférieur à 22 | Inférieur à 8 |
| Économie de PV qui incite à passer devant le glas | 14 | 10 | 8 |

Un coup décisif ou une transition du boss peuvent primer selon le profil. Le score d’un effet de dé reste une approximation. La politique agit par priorités locales, sans dérouler le combat à l’avance. Un profil expérimenté peut perdre davantage qu’un autre sur une situation donnée.

Les sorties `RUN` décrivent un départ. `SUMMARY` regroupe une classe et un profil. `CHOICE` contient le choix, le motif, la situation et un indicateur de risque. Les compteurs de décisions excluent les résolutions ennemies, d’où les sauts dans les numéros de trace. Une prise de risque signalée peut être justifiée et réussir. Une erreur ne porte pas nécessairement cet indicateur.

## Grille anonyme pour les parties humaines

Ne consigner que les essais volontaires sur une copie de test. Conserver les notes hors du dépôt. Aucun nom, identifiant personnel, chemin local ni sauvegarde. Une série regroupe les essais d’une même version. Numéroter les essais dans cette série. Distinguer une première découverte, une expérience d’environ dix parties et une maîtrise régulière. Noter l’expérience de la classe si elle diffère.

### Une ligne par départ

| Essai | Expérience | Graine | Classe et artefact | Rang 8 atteint | Boss atteint | PV et taille du deck à l’entrée du boss | Issue | Dernier rang |
|---|---|---|---|---|---|---|---|---|
| | | | | | | | | |

Distinguer victoire, défaite, abandon, interruption technique et essai encore en cours. Conserver le nombre de départs et rendre compte des essais incomplets séparément. Une reprise poursuit la même ligne.

### Une ligne par occasion

| Essai | Rang et tour | PV, énergie, or | État et options visibles | Choix retenu | Raison facultative | Effet immédiat |
|---|---|---|---|---|---|---|
| | | | | | | |

- Carte du monde. Noter les alternatives accessibles, les soins et les élites annoncées. L’identité d’une élite et les salles masquées ne font pas partie du choix.
- Récompense. Relever l’offre complète, la possibilité de passer et le rôle des options dans le deck. Si une carte est nommée, noter son coût, son effet et les conditions utiles.
- Combat. Relever la main, les cibles, les intentions, l’armure, les ressources de classe et les charges du boss. Distinguer le pari annoncé avant le jet et son résultat. Le joueur connaît la composition de sa pioche, jamais l’ordre des prochaines cartes.
- Veuve. Distinguer première rencontre et retour. Relever la première cible après l’invocation, le nombre de cierges détruits, les PV et la Rage à la transition. Après le combat, demander ce que le joueur attendait en détruisant un cierge puis le dernier. Ne pas conseiller de cible.
- Événement. Noter le prix, la santé manquante, l’or disponible et les alternatives affichées. Consigner un jet de négociation seulement après la décision.

## Exploitation

1. Retenir les mêmes conditions de départ. Lire la trace pour la même graine, la même classe et le même artefact. Repérer la première divergence. Une autre route, une dépense ou une nouvelle carte peut suffire à rendre les décisions suivantes incomparables.
2. Compter les choix uniquement lorsque l’option existait réellement. Par exemple, rapporter les élites volontairement choisies aux bifurcations avec et sans élite, et les refus de récompense aux offres reçues. Distinguer une option absente, une donnée manquante et un refus. Une raison du pilote est une hypothèse, jamais une intention prêtée au joueur.
3. Examiner les écarts de décision par classe et par situation avant de discuter des taux de victoire. Si le modèle doit changer, tester la nouvelle politique sur d’autres graines. Ne pas sélectionner des graines gagnantes, supprimer des défaites ou imposer un taux de réussite à la politique.
4. Rapport d’équilibrage. Compter séparément l’entrée au rang 8, l’arrivée au rang 15 et la victoire sur tous les départs, puis la victoire parmi les arrivées au boss. Une moyenne toutes classes confondues ne permet pas de valider une classe. Les essais partageant une graine sont appariés. Les intervalles de simulation ne décrivent pas la variabilité d’une population de joueurs.
