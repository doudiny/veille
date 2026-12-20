# Veille · 2c.2b · Récompenses des combats ordinaires

## Mission de Codex principal

Lire AGENTS.md, ROADMAP.md, PROGRESS.md, EXPLORATION.md et les documents locaux sur le moteur des cartes et les piles. Relever l’état Git et l’avancement réel du lot 2c.2a. Préserver les changements locaux et ceux de Codex Design. Intégrer les récompenses à l’aventure existante. Les nouvelles illustrations pourront remplacer le rendu actuel indépendamment. Ne pas créer de nouveaux modèles de production pour remplir artificiellement les catalogues.

## Règles validées pour les premiers essais

Une victoire ordinaire donne de l’or garanti, le choix facultatif d’une carte parmi trois modèles distincts et 30 % de chances d’obtenir un fragment d’âme. Un seul tirage de fragment par combat, même avec cinq adversaires. Aucune relique ordinaire. Aucun bouton de relance. Le bouton « Passer » renonce uniquement à la carte, sans compensation. L’or et le résultat du tirage de fragment sont identiques quel que soit le choix de carte.

Ne jamais offrir deux fois le même modèle dans une proposition, même avec des identifiants d’exemplaire différents. Un modèle déjà dans le deck peut réapparaître. Chaque prise crée un exemplaire indépendant. Aucun ajustement aux synergies du deck. Les cartes neutres, y compris les six Pactes de caractéristiques, sont réservées aux marchands et événements. Respecter les autres exclusions du catalogue, dont les cartes de peuple, les objets funéraires et les sorts interdits. Les cartes de départ éventuellement utilisées comme solution provisoire restent explicitement identifiées comme telles.

### Or garanti par victoire

| Catégorie | Monde 1 | Monde 2 | Monde 3 |
|---|---:|---:|---:|
| Ordinaire | 10–15 | 15–20 | 20–25 |
| Élite | 20–30 | 30–40 | 40–50 |
| Mini-boss | 30–45 | 45–60 | 60–75 |
| Boss | 50–75 | 75–100 | 100–125 |

Configurer les quatre lignes dans les données. Proposition de tirage uniforme entier, bornes incluses. Activer selon la catégorie explicite de la rencontre réelle. Ne pas assimiler une finale de laboratoire à un vrai boss. Les règles de cartes et de fragments de cette fiche portent sur les combats ordinaires. Maintenir hors du lot les écrans de récompenses des élites, mini-boss et boss. Le nouveau gain remplace les 5 PO provisoires. Additionner les primes déjà versées pendant le combat sans les payer à nouveau. Ni le nombre de victimes ni les invocations ne multiplient le gain de salle.

### Rareté par emplacement à 10 de Chance

| Monde | Commune | Rare | Légendaire |
|---|---:|---:|---:|
| 1 | 75 % | 23 % | 2 % |
| 2 | 65 % | 31 % | 4 % |
| 3 | 55 % | 38 % | 7 % |

Prendre la Chance effective de l’incarnation après retrait des effets de combat, avec les effets persistants encore applicables. Pour chaque point au-dessus de 10, transférer 0,90 point de pourcentage des communes vers les rares (+0,75) et les légendaires (+0,15). Appliquer le différentiel signé sous 10. Ne pas utiliser la formule des critiques ou celle du D20. Garder les 30 % de fragment et les montants d’or indépendants de cette modification.

Convention technique proposée pour les valeurs extrêmes, à documenter comme telle. Utiliser 10 000 unités pour 100 %. Pour un écart d = CHC − 10, les variations sont −90d, +75d et +15d. À CHC ≥ 0 les rares et légendaires restent positives. Limiter le transfert à la masse commune disponible puis conserver le partage 5 pour 1, arrondir les unités rares au plus proche et réserver le reliquat aux légendaires. Aucune limite sur la caractéristique elle-même. Toujours obtenir exactement 10 000 unités et aucun poids négatif.

## Tirages par salle et compatibilité

1. Identifier la récompense par incarnation et salle pour empêcher les doubles traitements. Pour le hasard partagé, utiliser uniquement la graine, les versions de règles et de catalogue, le monde, l’identifiant stable du lieu et la fonction du tirage. Ne jamais mélanger l’identifiant unique d’une incarnation au hasard partagé. Ne pas dépendre de la durée du combat, du chemin, des jets précédents, d’un survol ou d’une consultation du deck.
2. Utiliser des tirages locaux distincts pour l’or, le fragment et chacun des trois emplacements. Fixer le rang de rareté de chaque emplacement avant de choisir son modèle. Trois légendaires restent possibles avec trois modèles disponibles. Choisir uniformément parmi les modèles éligibles de la rareté dans un ordre stable. Exclure les modèles déjà proposés. Ne pas renormaliser les probabilités selon la taille du catalogue.
3. Prévoir pour un lot ultérieur deux emplacements généraux et, avec une spécialisation, 50 % de chances que le troisième utilise la voie active. Ne pas activer les spécialisations ou les améliorations aléatoires maintenant.
4. Si les catalogues réels sont incomplets, garder une offre jouable avec les modèles compatibles existants. Proposition pour la transition, compléter avec les rangs disponibles en privilégiant le rang inférieur le plus proche puis le supérieur. Signaler toute substitution dans les diagnostics de test. Si moins de trois modèles légaux sont disponibles, présenter uniquement les modèles uniques disponibles et permettre de passer. Ne jamais faire entrer de carte neutre par ce mécanisme. Une offre de trois doit être la règle sur les catalogues complets.
5. Sauvegarder l’offre figée, les gains, leur état de versement et la décision de carte. Réutiliser le mécanisme atomique de sauvegarde. Une offre déjà générée en 2c.1 garde ses trois choix et ses anciennes conditions financières. Préserver graphes V1 et V2, anciens duels et compatibilité des profils. Prévenir les doubles prises au double clic ou à la reprise.

## Fragments d’âme

Le taux validé de 30 % remplace les anciens 15 % de prototype pour les combats ordinaires. Le principe existant lie un fragment à un pouvoir de l’ennemi vaincu. Si un inventaire compatible existe, le réutiliser et ne rien écraser à inventaire plein. Sinon, enregistrer le résultat et la source en profil d’essai, les tester et signaler clairement ce qui reste à intégrer. Ne pas annoncer au joueur un objet utilisable inexistant. Ne pas inventer les effets définitifs ni activer de consommation en combat dans ce lot. Proposition pour les groupes, choisir uniformément une instance non invoquée vaincue, dans un ordre d’apparition stable et indépendant de l’ordre des éliminations, puis enregistrer son modèle. Ce choix de source reste à confirmer. Un tirage réussi est conservé après « Passer ».

## Interface

Présenter l’or de la salle séparément des primes. Distinguer ce qui est déjà acquis du choix restant. Pouvoir ouvrir le deck depuis l’offre si le lot 2c.2a est disponible. Préserver l’offre et la sélection à la fermeture du deck. Afficher la rareté par symbole et texte accessible au survol ou au focus. Conserver un bouton « Passer » explicite, sans avertissement de quête ni paiement de consolation. Coordonner les cadres et illustrations avec Design via les composants existants.

## Recette attendue

| Vérification | Résultat |
|---|---|
| Monde 1, CHC 5 | 79,50 % communes, 19,25 % rares, 1,25 % légendaires |
| Monde 1, CHC 10 | 75 %, 23 %, 2 % |
| Monde 1, CHC 20 | 66 %, 30,50 %, 3,50 % |
| Monde 2, CHC 20 | 56 %, 38,50 %, 5,50 % |
| Monde 3, CHC 20 | 46 %, 45,50 %, 8,50 % |
| Pacte temporaire +2 CHC pendant le combat | Même distribution à la victoire que sans ce Pacte |
| Gobelin avec 40 PO, une prime de 10 et un gain forcé de 12 | 62 PO en prenant une carte ou en passant, y compris après reprise |
| Offre forcée de trois légendaires compatibles | Trois modèles distincts, aucune relance |
| Exemplaire possédé puis choisi à nouveau | Deux identifiants d’instance indépendants |
| Un adversaire puis cinq, 30 % de fragment | Un seul test par combat. Forcer les deux issues, puis passer ou prendre |
| Sauvegarde avant et après paiement ou sélection | Aucun gain, fragment ou exemplaire dupliqué |
| Même salle à contexte égal, deux durées de combat | Même offre ordonnée, même montant, même fragment |

Tester les seuils et la somme exacte pour chaque monde de 0 à 200 CHC, puis une valeur extrême. Comparer les fréquences avant substitution sur au moins 100 000 offres déterministes par monde à CHC 10 avec un catalogue de test complet. Rapporter séparément les fréquences effectivement proposées avec le catalogue jouable et le nombre de substitutions. À 10 CHC, la probabilité théorique d’au moins une légendaire sur trois tirages indépendants vaut 5,8808 %, 11,5264 % et 19,5643 % selon le monde.

Rejouer les tests existants et contrôler les trois résolutions, les trois classes et les reprises sur profils isolés. Donner les commandes, les graines observées, les limites et les fichiers modifiés. Mettre à jour la documentation sans écraser les notes des autres sessions. Aucun commit ni push. Ne pas démarrer les catalogues 2c.2c à 2c.2e.
