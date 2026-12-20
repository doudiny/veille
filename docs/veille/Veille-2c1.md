# Veille · 2c.1 · Première carte jouable et conséquences narratives

Document de préparation pour Codex Desktop. À lancer après validation de 2b.8. Les nombres de salles, la présentation, les fréquences et l’histoire du prototype sont des propositions à éprouver. Conserver les conventions AGENTS.md et l’état de travail des autres sessions.

## Décisions et priorité

Une incarnation traverse trois mondes. Le premier conserve son identité, ses routes varient à chaque graine. Après les mondes 1 et 2, choisir entre deux destinations. Chaque monde dispose à terme de trois boss de fin possibles, dont un seul est sélectionné par la graine. Pour le monde 1, prévoir 12 ennemis ordinaires, 3 élites, 3 mini-boss, 3 boss et 3 invocations, soit 24 entrées de conception. Les invocations ne sont pas des rencontres ordinaires autonomes.

**Objectif de ce lot** — sur un profil de test, choisir un chemin, combattre, faire un choix narratif, retrouver sa conséquence plus loin, terminer le parcours et pouvoir reprendre après fermeture. Garder les duels et les scénarios existants. Ne pas attendre 24 dessins ou un catalogue complet pour tester le plaisir d’explorer.

## 1. Carte et parcours proposés

- Carte originale de l’abbaye dessinée comme un plan annoté. Des chemins relient des lieux identifiables. Afficher la position, les chemins déjà empruntés, les destinations accessibles et les chemins désormais fermés. Distinguer les états par forme et contraste. Permettre d’inspecter toute la carte avant de choisir. Ne pas révéler le texte ou les résultats des choix à l’avance.
- Prototype court à neuf étapes jouées dont le boss. Début aux étapes 1–3, milieu 4–6, fin 7–8, boss à 9. La profondeur du lieu détermine la phase, indépendamment du nombre de combats disputés. À terme, stocker ces limites par monde. Aucun système de niveau.
- Construire un graphe orienté sans cycle. Une entrée et une sortie communes, deux à quatre lieux par rang intermédiaire, une à trois sorties par lieu, au moins deux embranchements et une convergence avant le boss. Ne jamais créer de chemin sans issue, de lieu inaccessible ou de liaison ambiguë. Une fois le choix confirmé, avancer sans retour en arrière.
- Tester avec une première salle de découverte, des combats simples et des événements. Proposer au moins deux scènes narratives par parcours, dont une occasion de retrouver une conséquence. Laisser un choix entre exploration et affrontement à au moins une bifurcation. Les deux routes doivent pouvoir accueillir de l’histoire. Ne pas exiger le même nombre de combats sur chaque route.
- Prévoir les catégories combat, événement, élite, mini-boss, marchand, forge, halte et boss. Ne présenter que des salles réellement jouables. En attendant les boss définitifs, utiliser trois variantes de fin identifiées comme tests, avec des groupes déjà jouables et ajustables. Ne pas présenter ces variantes comme des boss terminés. Le parcours d’essai ne débloque ni classe personnalisée ni victoire complète.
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
| Répondre par trois coups | appel_repondu | La cloche se met à sonner sous terre. Une trace de corde marque le beffroi sur la carte. |
| Couper la corde | corde_coupee | Le beffroi demeure silencieux. Un morceau de corde nouée devient un objet de quête sans occuper une place de relique. |
| Écouter puis repartir | appel_ignore | La fillette murmure le nom du joueur. Le beffroi garde son contenu ordinaire. |

Deuxième scène au beffroi sur une branche du milieu ou de fin, à au moins deux étapes de la première. L’icône annonce toujours un combat. Si le joueur a répondu, le **Sonneur noyé** peut y apparaître à la place du Sonneur ordinaire. C’est une variante exclusive à cet événement. Pour la première version, réutiliser son modèle visuel de test avec un libellé distinct. Exemple de comportement à éprouver, deux coups de 5 à la place du glas à 12. Si la corde est coupée, le Sonneur ordinaire est présent et la corde permet de lire le nom brodé sur son poignet. Si la première scène a été évitée ou ignorée, garder la rencontre normale.

Après la rencontre, révéler un détail de l’histoire selon le choix. Exemple pour la réponse, le noyé garde dans sa main un registre où le nom de la fillette a été rayé le jour même. Si le joueur contourne le beffroi, conserver une note ouverte, puis la clore comme piste abandonnée au départ du monde. Ne pas imposer un détour. Pour une suite obligatoire, réserver plutôt un lieu de convergence garanti. Ne pas activer le Sonneur noyé par un simple tirage indépendant.

### Données minimales d’un événement

Identifiant et version, lieux et segments admissibles, conditions requises et exclusions, fréquence ou unicité, texte, options visibles, éventuel jet, effets immédiats, faits posés ou retirés, suite et échéance. Les propositions de choix et résultats déjà tirés restent stables à la reprise. Donner un avertissement avant toute conséquence irréversible connue, préserver les surprises narratives. Prévoir un court journal des indices dans l’écran de carte.

## 4. Validation

- Sur 1 000 graines, comparer deux générations, vérifier toutes les connexions, la progression vers la sortie et la disponibilité de rencontres autorisées. Vérifier que le corpus contient plusieurs tracés et les trois fins. Génération bornée avec repli déterministe en cas d’échec.
- Comparer deux parties identiques avec des durées de combat différentes puis deux parcours divergents qui se rejoignent. À contexte identique, vérifier les mêmes offres au lieu commun. Comparer la topologie avec et sans réponse à la corde. Seuls les effets explicitement liés au choix doivent changer.
- Contrôler les trois choix, l’absence de première scène, la branche évitée et la reprise avant et après l’événement. Interdire le Sonneur noyé en début de monde et en l’absence du fait requis. Vérifier une suite narrative garantie sur chaque chemin où elle a été promise.
- Une incarnation pour tout le parcours. Reprendre sur la carte, au milieu d’un combat et pendant une récompense sans dupliquer l’or, les choix ou les statistiques. La victoire intermédiaire revient à la carte. La mort clôt l’incarnation une seule fois.
- Conserver les sauvegardes historiques, les tests existants et le duel classique. Vérifier le parcours avec les trois classes aux trois résolutions. Fournir une commande isolée, deux graines intéressantes, les étapes de la quête et les limites de l’essai. Aucun commit ni push.

## Suite prévue

Développer ensuite les services du monde, la carte définitive, les suites entre mondes, les trois véritables boss et le Registre des disparus. Le Registre apprend les attaques et les transformations observées, l’histoire après victoire et les relations découvertes. La connaissance d’Enfin libre remplace « ??? » par son nom, son effet et le cadavre libéré. Une transformation n’est requise que pour les monstres dont l’histoire ou le comportement la justifie.
