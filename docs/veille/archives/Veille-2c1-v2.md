# Veille · 2c.1 · v2 · Première carte jouable et conséquences narratives

Cette version remplace Veille-2c1.md pour le développement. Lire AGENTS.md, ROADMAP.md, PROGRESS.md et les guides concernés. Vérifier les changements locaux, préserver les autres sessions, les duels historiques, les profils et la DA existante. Ne pas modifier les références des tests pour masquer une régression.

Le rapport 2b.8 annonce un catalogue fonctionnel dans data/enemies.json et data/encounters.json, une sélection déterministe et les comportements de groupe. Vérifier le dépôt puis réutiliser ces composants. Garder les scénarios --multi et --encounters. Ajouter un accès isolé documenté, par exemple --test-profile --map, qui permet de choisir la graine et l’une des trois classes. Le prototype représente le monde 1. F5 reste compatible avec les modes existants.

Le Fossoyeur présente les corps et tient le sanctuaire. Ne pas lui attribuer le pouvoir de réincarner l’âme ni une intention malveillante. L’origine du cycle et le nombre de fins restent ouverts. La quête, les noms de lieux et les paramètres numériques d’équilibrage ci-dessous sont des propositions de prototype.

## Décisions et priorité

Une incarnation traverse trois mondes. Le premier conserve son identité, ses routes varient à chaque graine. Après les mondes 1 et 2, choisir entre deux destinations. Chaque monde dispose à terme de trois boss de fin possibles, dont un seul est sélectionné par la graine. Pour le monde 1, prévoir 12 ennemis ordinaires, 3 élites, 3 mini-boss, 3 boss et 3 invocations, soit 24 entrées de conception. Les invocations ne sont pas des rencontres ordinaires autonomes.

**Objectif de ce lot** — sur un profil de test, choisir un chemin, combattre, faire un choix narratif, retrouver sa conséquence plus loin, terminer le parcours et pouvoir reprendre après fermeture. Garder les duels et les scénarios existants. Ne pas attendre 24 dessins ou un catalogue complet pour tester le plaisir d’explorer.

## 1. Règles de la carte

- Générer le monde complet avant l’entrée. Quinze étapes jouées, boss inclus. Le départ au sanctuaire est à profondeur zéro. Début aux étapes 1 à 5, milieu 6 à 10, fin 11 à 14 et boss à 15. Le monde initial garde son identité et change de géographie selon la graine. Les 15 étapes sont la référence dès ce lot. Une variante courte de neuf étapes peut servir aux tests rapides uniquement.
- Construire un graphe orienté sans cycle. Paramètres de départ proposés, deux à quatre lieux par rang hors boss et une à trois sorties. Chaque déplacement normal avance d’un rang. Prévoir plusieurs embranchements et convergences. Ne générer ni chemins sans issue, ni lieux ordinaires inaccessibles, ni dépendance à une clé pour atteindre la sortie. À la confirmation, avancer sans retour arrière.
- Viser quatre à cinq lieux d’événement sur un trajet typique, distincts des simples dialogues de combat. Mesurer la distribution par chemin et par graine. Laisser le joueur choisir des routes plus ou moins narratives. Pour le prototype, prévoir au moins quatre scènes courtes différentes en plus de la quête du puits, sans répétition sur un trajet. Exemple de thèmes provisoires, une veillée sans défunt, le repas du sonneur, le nom effacé d’une stèle et un colporteur de cierges. Faire au moins un choix ayant une conséquence jouable en plus de la branche du beffroi.
- Prévoir les types combat, événement, élite, mini-boss, marchand, forge, repos, sanctuaire et boss. Afficher uniquement des destinations jouables. Un même lieu peut aussi porter une suite narrative. À défaut des trois boss définitifs, utiliser trois rencontres finales de test distinctes issues des compositions existantes, avec des libellés explicites. Ne pas tricher sur les segments autorisés. Si nécessaire, définir des entrées de fin dédiées en données de test, sans toucher aux combats historiques.

### Visibilité à trois étapes

Convention d’interface retenue pour ce prototype, interpréter « trois prochains nœuds » comme trois déplacements d’avance sur chacune des branches accessibles. Depuis la position actuelle, parcourir les arêtes actuellement ouvertes sur une distance de 1 à 3. Afficher les types de lieux et les connexions de cette fenêtre. Seuls les voisins directs sont sélectionnables. À la profondeur 0, les étapes 1 à 3 sont découvertes. Après le premier déplacement, les étapes 2 à 4 accessibles sont visibles. À la profondeur 12, la route vers le boss apparaît. Conserver le parcours effectué. Les anciennes branches fermées restent discrètes sans dévoiler de contenu supplémentaire.

Afficher en permanence l’identité du boss tiré pour ce monde, dès le premier écran, avec son nom et son portrait ou un médaillon temporaire. Tant qu’il se trouve à plus de trois pas, le présenter en tête de carte sans tracer le chemin jusque-là. N’afficher ni salles, ni icônes, ni embranchements, ni infobulles, ni destinations au clavier au-delà de l’horizon. Éviter que le cadrage automatique révèle une bifurcation secrète. Aucune surprise de quête ne doit être divulguée par le journal.

Proposition de DA, un plan de l’abbaye à l’encre dont la brume masque les lieux lointains. Le chemin parcouru est marqué au fusain, les sorties possibles à la lueur des cierges. Forme, contraste et survol doivent suffire sans dépendre exclusivement de la couleur.

### Difficulté et rencontres

Conserver les PV et actions d’un même modèle dans tout le monde. Filtrer les groupes prédéfinis selon les restrictions des membres, du groupe et du récit. Ajouter un budget de difficulté interne par segment et catégorie. Additionner la dangerosité des membres et un ajustement de synergie fixé sur le groupe. Filtrer avant de tirer selon les poids. Un budget ne doit jamais rendre admissible une composition interdite. En cas d’échec, utiliser un groupe de repli autorisé ou signaler une erreur de catalogue explicite. Ne pas inventer un niveau ou une montée automatique des statistiques.

Exemple à calibrer, Sonneur seul 3, Sœur 3, Porte-cercueil 5 et synergie de procession +3, soit 14 pour la procession. Les bornes ne sont pas une validation d’équilibrage. Les poids égaux de 2b.8 peuvent rester pour ce premier essai. Ne pas imposer de rencontre préalable avec chaque membre.

### Continuité de l’incarnation

- Les PV et PV maximum de l’incarnation, l’or, les exemplaires du deck, l’artefact, les éventuels choix déjà acquis et les faits narratifs persistent. Nettoyer entre combats les effets temporaires, l’armure, les incantations, la réserve de cadavres ordinaire, les Contrats et les crédits d’énergie. Le Gobelin ne regagne pas 40 PO à chaque combat. Refaire une pioche de combat à partir du deck de l’incarnation.
- Pour rendre le parcours testable avant l’économie complète, prévoir une halte de test si nécessaire et un petit choix facultatif de 1 carte parmi 3 modèles compatibles déjà jouables. Ne pas inventer des modèles de production. Conserver les exemplaires indépendants. Si les récompenses ordinaires existent déjà, les réutiliser.

## 2. Même graine, mêmes possibilités

Une graine partagée fixe la carte indépendamment du deck, des combats et des choix. À version du générateur, catalogues et paramètres de partage identiques, deux joueurs obtiennent les mêmes lieux, connexions, types de salle et boss. À conditions d’éligibilité identiques, les offres et rencontres d’un même lieu sont identiques. Un choix narratif explicite peut activer une variante prévue de ce lieu. Une conséquence ne régénère jamais le monde.

1. Dériver des sources distinctes pour la topologie, les catégories, le boss, les candidats de rencontre, les scènes, les tests d’événement et les récompenses. Utiliser des clés stables de monde, de lieu et de fonction. Éviter tout hachage dépendant du processus. Garder la pioche et les critiques indépendants de la carte.
2. Construire puis sauvegarder les connexions, les identifiants de lieux, le boss et les variantes candidates du monde lors de sa création. Les identifiants ne doivent dépendre ni du nombre de lieux visités ni de l’ordre de parcours.
3. Pour une salle, sélectionner une seule fois à l’entrée la variante éligible en fonction des faits narratifs. Conserver un candidat de base valide. Un monstre conditionnel peut remplacer une rencontre uniquement selon une règle documentée. Respecter monde, segment, catégorie et limite de cinq adversaires. En cas de conflit entre plusieurs quêtes, conserver la priorité définie dans les données et éviter de perdre silencieusement une suite promise.
4. Le nombre de tours, les critiques, le temps passé, les survols et la consommation du hasard dans une autre salle ne décalent jamais les tirages futurs. Aucune pondération en fonction des synergies du deck. Si la classe, la spécialisation, une règle de Chance ou un effet annoncé modifient l’offre, appliquer cette règle au tirage local et en documenter l’effet.
5. Stocker graine, version, paramètres, parcours, état de salle, résultat des jets, choix et récompenses déjà appliquées. Vérifier la compatibilité au chargement. Les graines personnalisées restent sans déblocage permanent et avec statistiques séparées. Aucun progrès du Registre ou du Fossoyeur. Le format complet du code de partage peut attendre.

## 3. Les histoires font partie des routes

Distinguer les faits de l’incarnation, qui peuvent traverser une frontière de monde, et les découvertes permanentes du profil, dont le Registre des disparus. Le registre enrichit les informations et ne modifie pas le tracé. Préserver les expertises de classe et les futurs choix de peuple. Aucune pénalité automatique de Malédiction pour une décision narrative antérieure.

### Quête de prototype · La corde des absents

Première scène proposée au début, hors de la salle d’entrée. Une corde pend au-dessus d’un puits sans fond. Trois coups viennent de dessous. Une fillette en habit de chœur demande de ne surtout pas répondre.

| Choix à la margelle | Fait enregistré | Conséquence préparée |
|---|---|---|
| Répondre par trois coups | appel_repondu | La cloche se met à sonner sous terre. Une trace de corde marquera le beffroi quand il entrera dans les trois étapes visibles. |
| Couper la corde | corde_coupee | Le beffroi demeure silencieux. Un morceau de corde nouée devient un objet de quête sans occuper une place de relique. |
| Écouter puis repartir | appel_ignore | La fillette murmure le nom du joueur. Le beffroi garde son contenu ordinaire. |

Deuxième scène au beffroi sur une branche du milieu compatible avec le Sonneur, à au moins deux étapes de la première. L’icône annonce toujours un combat. Si le joueur a répondu, le **Sonneur noyé** peut y apparaître à la place du Sonneur ordinaire. C’est une variante exclusive à cet événement. Pour la première version, réutiliser son modèle visuel de test avec un libellé distinct. Exemple de comportement à éprouver, deux coups de 5 à la place du glas à 12. Si la corde est coupée, le Sonneur ordinaire est présent et la corde permet de lire le nom brodé sur son poignet. Si la première scène a été évitée ou ignorée, garder la rencontre normale.

Après la rencontre, révéler un détail de l’histoire selon le choix. Exemple pour la réponse, le noyé garde dans sa main un registre où le nom de la fillette a été rayé le jour même. Si le joueur contourne le beffroi, marquer la piste abandonnée dès que le beffroi devient inaccessible. Ne pas imposer un détour. Pour une suite obligatoire, réserver plutôt un lieu de convergence garanti. Ne pas activer le Sonneur noyé par un simple tirage indépendant.

### Chemin secret et journal

Réserver dès la génération au moins un embranchement secret de test à longueur de trajet constante. Proposition liée au puits, la corde nouée permet de descendre dans une sacristie inondée par un accès latéral. Cette salle remplace une étape et rejoint ensuite le réseau ordinaire. Sans corde, aucun indice graphique de cette liaison. Avec la corde, révéler l’accès seulement dans la fenêtre de trois déplacements. La route normale reste disponible. Tester les deux états sur une même graine.

Le journal de l’incarnation reste consultable sur la carte et en combat, sans coût ni tirage. Consigner les faits, les indices découverts et les pistes ouvertes, résolues ou abandonnées. Éviter un inventaire des solutions. Une quête facultative peut échouer si sa branche devient inaccessible. Pour une piste connue, montrer avant confirmation un avertissement discret si le choix condamne son unique accès, par exemple « Ce sentier vous éloignera définitivement du beffroi. » Ne pas dévoiler la route cachée ni les conséquences inconnues. Distinguer l’abandon d’une piste de l’abandon d’une incarnation. N’ajouter aucune Malédiction automatique. Le Registre des disparus permanent reste séparé.

### Données minimales d’un événement

Identifiant et version, lieux et segments admissibles, conditions requises et exclusions, fréquence ou unicité, texte, options visibles, éventuel jet, effets immédiats, faits posés ou retirés, suite et échéance. Les propositions de choix et résultats déjà tirés restent stables à la reprise. Donner un avertissement avant toute conséquence irréversible connue, préserver les surprises narratives. Prévoir un court journal des indices dans l’écran de carte.

## 4. Livraison et validation

Ordre d’implémentation conseillé dans ce lot, générateur et tests de graphe, visibilité et déplacements, persistance de l’incarnation, branche du puits et journal, équilibrage du parcours de test. Garder des étapes testables et livrer la boucle complète. Les boss réels, la rédaction définitive du monde et les services complets suivront.

- Vérifier que tout chemin complet, secrets compris, fait 15 étapes et que chaque choix normal permet d’atteindre le boss. Tester les fenêtres 0, 1, 11, 12 et 14 ainsi qu’une convergence. Vérifier les trois prochains rangs sur toutes les branches et aucune fuite sur le quatrième. Le boss annoncé reste identique après choix, fermeture et reprise. Vérifier l’absence de cible secrète à la souris et au clavier.
- Contrôler qu’une piste évitable reste réalisable à son ouverture, que l’avertissement correspond à la perte du dernier accès connu et qu’aucune suite obligatoire n’est manquable. Mesurer minimum, moyenne et maximum d’événements par parcours, pondérés de manière explicite. Vérifier les budgets de difficulté et l’absence de renforcement automatique des modèles.

- Sur 1 000 graines, comparer deux générations, vérifier toutes les connexions, la progression vers la sortie et la disponibilité de rencontres autorisées. Vérifier que le corpus contient plusieurs tracés et les trois fins. Génération bornée avec repli déterministe en cas d’échec.
- Comparer deux parties identiques avec des durées de combat différentes puis deux parcours divergents qui se rejoignent. À contexte identique, vérifier les mêmes offres au lieu commun. Comparer la topologie avec et sans réponse à la corde. Seuls les effets explicitement liés au choix doivent changer.
- Contrôler les trois choix, l’absence de première scène, la branche évitée et la reprise avant et après l’événement. Interdire le Sonneur noyé en début de monde et en l’absence du fait requis. Vérifier une suite narrative garantie sur chaque chemin où elle a été promise.
- Une incarnation pour tout le parcours. Reprendre sur la carte, au milieu d’un combat et pendant une récompense sans dupliquer l’or, les choix ou les statistiques. La victoire intermédiaire revient à la carte. La mort clôt l’incarnation une seule fois.
- Conserver les sauvegardes historiques, les 15 groupes de tests existants et le duel classique. Vérifier le parcours avec les trois classes aux trois résolutions. Fournir une commande isolée, deux graines intéressantes, les étapes de la quête et les limites de l’essai. Aucun commit ni push.

## Suite prévue

Développer ensuite les services du monde, la carte définitive, les suites entre mondes, les trois véritables boss et le Registre des disparus. Le Registre apprend les attaques et les transformations observées, l’histoire après victoire et les relations découvertes. La connaissance d’Enfin libre remplace « ??? » par son nom, son effet et le cadavre libéré. Une transformation n’est requise que pour les monstres dont l’histoire ou le comportement la justifie.
