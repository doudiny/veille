# Veille · Feuille de route

[Index](INDEX.md) · [Suivi des lots](PROGRESS.md) · [Arbitrages](DECISIONS.md)

Seule feuille de route active. La progression v9 prévaut sur la [v8](archives/ROADMAP-v8.md). L’ordre des lots indique les dépendances. Les étapes de prototype déjà dépassées, dont le parcours court du lot 3, ne justifient aucune réduction de l’abbaye actuelle.

Nom de travail • jeu solo de cartes au tour par tour • prototype PC en français

**Question du premier test** — Un même pilleur de tombes joue-t-il différemment s’il a beaucoup de charisme ou de chance ? Le joueur doit pouvoir expliquer son choix en regardant ses cartes, puis vérifier son intuition au premier combat.

Les règles générales figurent dans COMBAT.md. Les classes détaillées sont dans GUERRIER.md et PILLEUR.md. [MAGE.md](MAGE.md) décrit le départ, les récompenses générales et les orientations futures. Les cartes proposées sont des prototypes. Voir PROGRESS.md pour l’état des lots et UNIVERS.md pour les races (peuples).

## Contrat de jeu

Dans l’abbaye, la [progression de classe](#xp-de-classe-entre-les-traversées) ouvre d’abord le Guerrier, puis le Reliquaire et le Pilleur de tombes. Les anciens profils ayant déjà joué gardent les trois classes. Chaque classe dispose de son propre ensemble de cartes. Six caractéristiques modifient leurs valeurs ou leurs effets. On choisit ensuite un artefact parmi trois. Le lot 4 prévoit le choix d’une spécialisation pendant la partie. Voir aussi UNIVERS.md pour les peuples et passifs de combinaison.

Chaque traversée compte exactement trois mondes. Le premier garde son identité. Après chacun des deux premiers boss, le joueur choisit entre deux destinations distinctes. Le troisième boss conclut la partie. Des événements aléatoires peuvent se poursuivre dans un monde ultérieur. Remporter une première victoire débloque la création de classe.

**Hypothèses à tester** — Les trois profils de base changent par leurs valeurs. Une victoire complète débloque l’éditeur. Les salles du premier monde peuvent varier. Les chiffres, contenus, noms et emplacements des choix ci-dessous sont des propositions.

## Classes et constitution du deck

Chaque classe de base définit neuf exemplaires fixes, doublons compris. Chaque peuple apporte une dixième carte fixe, identique pour toutes les classes. La graine peut changer l’ordre de pioche et les caractéristiques. Elle ne change jamais la composition du deck pour un couple donné. Le passif de combinaison reste distinct de la carte du peuple.

| Classe | Spécialisation 1 | Spécialisation 2 | Spécialisation 3 |
| --- | --- | --- | --- |
| Guerrier | Gardien | Berserker | Maître d’armes |
| Pilleur de tombes | Chasseur de primes | Profanateur | Flambeur |
| Reliquaire | Élémentaliste | Nécromancien | Illusionniste |

Pour le Guerrier, une spécialisation donne un passif et ouvre cinq cartes exclusives aux récompenses futures. La [v3 du Reliquaire](MAGE.md#spécialisations) prévoit dix cartes par voie et trois offres communes facultatives à son acquisition. La [v2 du Pilleur](PILLEUR.md#spécialisations-futures) prévoit trois choix initiaux indépendants, dix cartes du Chasseur, quinze du Profanateur et un catalogue du Flambeur à définir. Ces spécialisations restent à développer.

## Pilleur de tombes

Le [Pilleur de tombes](PILLEUR.md) conserve `rogue`. Le [départ de dix cartes](PILLEUR.md#duel-2b6), le Contrat et la bourse sont jouables. Le [lot 2c.2e](../../README.md#essayer-les-récompenses-du-pilleur) ajoute l’Avarice, les mises, les D20 de combat, l’action Fouiller et les cadavres.

## Guerrier · Deck de départ

Les quantités sont fixes. Arrondir les valeurs de base à l’entier inférieur après addition.

| Copies | Carte | Énergie | Effet |
| ---: | --- | ---: | --- |
| 4 | Coup d’épée | 1 | 3 + 40 % de la Force en dégâts |
| 3 | Garde | 1 | 3 + 30 % de la Vitalité en armure |
| 1 | Frappe lourde | 2 | 6 + 70 % de la Force en dégâts |
| 1 | Provocation | 1 | Faiblesse pendant le prochain tour de la cible et 20 % du Charisme en armure |
| 1 | Carte du peuple | Variable | Selon le peuple |

Coup de bouclier sort du deck initial. À 15 de Force, deux Coups d’épée infligent 18 dégâts et une Frappe lourde en inflige 16. La frappe économise une carte. Vérifier si cet avantage suffit lors des essais.

## Cartes de peuple

Les cinq premières lignes suivent les [décisions du lot 2b.4](Veille-2b4.md). Seul Trait de lune peut réaliser un critique parmi ces cinq cartes. Les cinq dernières lignes restent des propositions pour les peuples verrouillés.

Une seule carte de peuple est garantie à la création. Chaque copie pourra évoluer indépendamment, y compris par amélioration ou transformation. Retirer la carte laisse intact le passif de combinaison. Les valeurs de forge restent à tester.

| Peuple | Carte | Coût | Effet de base |
| --- | --- | ---: | --- |
| Humain | Instinct de survie | 1 | 3 + 25 % du Charisme en armure, puis piocher 1 carte |
| Elfe | Trait de lune | 1 | 4 + 20 % de la Dextérité en dégâts. Critique de base 20 % modifié par la Chance. Piocher 1 carte si critique |
| Nain | Serment de pierre | 2 | 8 + 35 % de la Vitalité en armure, puis Résistance sur soi pendant 1 tour |
| Orc | Fureur ancestrale | 1 | 5 + 25 % de la Force en dégâts, +4 si aucune armure au moment du coup |
| Gobelin | Poussière aux yeux | 1 | Faiblesse sur la cible pendant 1 tour, puis 2 + 20 % de la Chance en dégâts |
| Vampire | Morsure | 1 | 5 dégâts et jusqu’à 2 PV volés selon les PV retirés |
| Squelette | Reconstruction | 1 | 6 d’armure et suppression d’un statut négatif |
| Revenant | Écho du passé | 1 | Récupérer une carte aléatoire de la défausse, coût réduit de 1 ce tour |
| Lycanthrope | Instinct sauvage | 1 | 6 dégâts ou 12 sous 50 % des PV |
| Sang-maudit | Sacrifice interdit | 0 | Sacrifier 3 PV, gagner 1 énergie et piocher une carte |

## Cartes neutres

Disponibles pour toutes les classes, exclusivement chez le marchand ou lors d’événements. Exclure ces cartes de tous les butins de combat, y compris les boss, et des cartes de départ. Conserver leur caractère rare et atypique.

| Carte | Coût | Effet |
| --- | ---: | --- |
| Pile ou face | 0 | Une chance sur deux de gagner 2 énergies, sinon en perdre 1 |
| Tout ou rien | 1 | Défausser la main puis piocher 5 cartes |
| Le prix du sang | 0 | Sacrifier 10 % des PV maximum pour doubler les dégâts de la prochaine attaque |
| Main du destin | 1 | Choisir parmi trois cartes aléatoires des autres classes et ajouter celle choisie en main pour ce combat |
| Dernier recours | 0 | Sous 15 % des PV, gagner 20 d’armure |
| Pacte du Fossoyeur | 2 | Réduire les PV maximum de 1 pour le reste de la partie et récupérer 10 PV |
| Dé pipé | 1 | Infliger le résultat d’un D20 en dégâts. Sur 20, répéter gratuitement une seule fois |

Les six [Pactes neutres de caractéristiques](MODIFIERS.md) du lot 2b.4 bis suivent les mêmes restrictions de distribution. Seul le scénario isolé les distribue aujourd’hui. Les malédictions, les reliques et les rencontres des annexes de [la fiche v3](Veille-2b4-bis-v3.md) restent réservées aux lots de contenu.

## Le forgeron

Lieu dédié sur la carte, indépendant des événements aléatoires. Deux services seulement.

- Améliorer plusieurs cartes. Chaque achat confirmé augmente le tarif de la prochaine amélioration de cette visite. Le prix initial revient à la prochaine rencontre avec un forgeron.
- Détruire au maximum un exemplaire par rencontre, y compris la carte du peuple. Demander confirmation en montrant l’exemplaire choisi. Le prix de destruction reste à définir.

Conserver les compteurs dans l’état de la rencontre. Fermer le menu ou recharger la partie ne réinitialise rien. Une annulation ne consomme aucune ressource. La destruction est indépendante du compteur des améliorations.

### Améliorations

Par défaut, chaque carte améliorable possède une évolution fixe. Quelques cartes peuvent proposer un choix explicite entre plusieurs branches. Un événement peut offrir une transformation exclusive absente de la forge. Montrer les effets avant et après en utilisant les caractéristiques actuelles. Appliquer la modification à l’exemplaire sélectionné uniquement.

Proposition de prototype — une évolution définitive par exemplaire, quelle que soit sa source. Prix successifs de 30, 45 et 60 pièces, puis +15 par achat supplémentaire. Trois améliorations coûtent 135 pièces. À la forge suivante, la première coûte à nouveau 30.

Exemple à tester — Coup d’épée coûte 1 énergie et inflige 3 + 40 % de la Force. À la forge, Taille profonde inflige 5 + 50 % de la Force. Lors d’un événement, Entaille précise conserve les dégâts initiaux et ajoute 15 % de critique de base modifié par la Chance. Les deux évolutions s’excluent.

### Cartes déjà améliorées · Propositions à tester

- Monde 3 seulement, hors reliques et événements spécifiques — 15 % par offre de récompense de combat de présenter une carte déjà améliorée parmi les trois. Tirer un seul emplacement éligible et figer le résultat. Ne pas modifier les sources des cartes neutres.
- Relique rare « Marteau des trois serments » — dès son acquisition, améliorer automatiquement les trois prochaines cartes permanentes éligibles ajoutées au deck. Inclure les achats et événements. Exclure les cartes déjà améliorées, temporaires ou sans amélioration, ainsi que les souvenirs. Une carte refusée ne consomme aucune charge. Pour les rares cartes à branches, laisser choisir la branche lors de l’acquisition. Les évolutions exclusives d’événement restent réservées à leur rencontre.
- Afficher l’effet de la relique avant le choix. Sauvegarder simultanément l’exemplaire et la charge. Un gain déjà amélioré au monde 3 ne consomme aucune charge. Aucun effet sur les tarifs de la forge.

## Reliquaire · Duel et suite de la conception

Le Reliquaire affronte le Guetteur avec trois Projectiles arcaniques, trois Barrières magiques, Parole interdite, Explosion arcanique, Concentration et une carte de peuple. Les dégâts subis n’interrompent pas les incantations. Concentration est une carte de choix et d’accélération. Voir [MAGE.md](MAGE.md) pour les coefficients et les effets.

Le [catalogue général retenu](DECISIONS.md#catalogue-du-mage) comporte 12 communes, 12 rares et 5 légendaires. Résonance remplace Éclat d’obsidienne. Geste vif et Voix du caveau sont conservées. Les récompenses, la Dualité, la Surcharge et le marché de Souvenir noyé sont jouables depuis le lot 2c.2d. Voir les [règles des rares](MAGE.md#règles-des-rares-du-lot-2c2d). Les sorts interdits et les voies restent séparés de ce catalogue. Pour l’[Illusionniste](MAGE.md#illusionniste), Double de brume interceptera le premier coup entier. Les intentions cachées restent en discussion.

### Tests de conception

1. Comparer plusieurs graines pour chacun des quinze couples de départ. Toujours dix exemplaires, dont exactement une carte du peuple. Un mage nain et un pilleur de tombes nain reçoivent la même carte de peuple et deux passifs distincts.
2. Comparer le deck avant et après spécialisation. Pour le Reliquaire, essayer les huit combinaisons des trois offres initiales et vérifier la reprise sans double attribution.
3. Vérifier les deux sources de cartes neutres pour chaque classe et leur exclusion de toute table de butin de combat.
4. Améliorer un Coup d’épée et détruire la carte de peuple. Recharger la visite. Les trois autres Coups d’épée restent inchangés, le tarif a augmenté et la destruction reste bloquée. Vérifier la remise à zéro à la forge suivante.
5. Si l’Illusionniste est testé, vérifier qu’un leurre face à 3 × 4 laisse passer 8 dégâts avant armure. Un leurre sacrifié ne déclenche aucune riposte. Tester Seconde silhouette avec et sans leurre au tour suivant.
6. Tester une offre passée, une carte déjà améliorée, trois acquisitions éligibles et une quatrième. Seules les trois acquisitions éligibles initiales bénéficient du Marteau.

## Contenu futur de l’abbaye

Le [bestiaire du premier monde](BESTIAIRE.md) actualise la [fiche de carte v2](Veille-2c1-v2.md). Le joueur a validé les modèles de 15 adversaires ordinaires, trois adversaires événementiels, cinq élites et trois boss. Le joueur confirme la fusion des mini-boss avec les élites. Les nouvelles cartes proposent seulement des élites. Les trois cierges sont des invocations. La [galerie de test](../../README.md#essayer-le-bestiaire) réunit 28 essais avec 3a.4. Les duels sont séparés de l’aventure. Le joueur a validé le bestiaire le 22 décembre 2026 après la reprise des mains et des attaches des avant-bras. La galerie est intégrée sur `main`. Le tirage v6 fixe une finale par graine. Les cartes v3 à v5 ont le Grand Sonneur pour finale. Les trois finales provisoires restent accessibles à la reprise. Le futur Registre des disparus retiendrait les transformations observées, attaques, relations et éléments d’histoire après victoire. Le distinguer du [journal de l’incarnation](EXPLORATION.md) et de la connaissance simulée en combat.

## Interface de combat · 3a.2b

Le joueur valide une main de cartes en arc de cercle, le décor visible derrière la main, un halo blanc autour de l’ennemi visé en glissant la flèche et des intentions dans des bulles de bande dessinée. La [version validée sur `main`](Veille-3a2b.md) abaisse aussi le plateau, place les jauges près des personnages et répartit les piles de chaque côté de la main.

## Ordre de réalisation

**Ordre validé le 23 décembre 2026 pour les lots 3a.5c.1 à 3d.** Le joueur valide le lancement de [l’XP des classes](Veille-3a5c1.md). La deuxième passe d’équilibrage du premier monde attendra les changements de contenu et de soins. La [v8 à catalogue complet](RESULTATS-3a5b2b.md) sert de référence. Les tests de régression restent prévus à chaque livraison.

| Lot | Livrable jouable | Critère de passage |
| --- | --- | --- |
| 0 · Inclus | Choix du profil et de l’objet, aperçu de carte, récapitulatif | Les neuf combinaisons fonctionnent. La même graine reproduit le tirage. |
| 1 · Duel réalisé localement | Un guerrier contre un guetteur, intentions visibles, pioche et défausse | Gagner, perdre et rejouer sans état résiduel. Le calcul annoncé correspond au résultat. |
| 2a.1 · Profils | Ajouter la Dextérité et remplacer le Voleur par le Pilleur. Voir DEMARRAGE.md. | Duel existant et sélection jouables avec six caractéristiques. |
| 2a.2 · Historique | Enregistrer chaque incarnation dès le départ. | Restaurer le profil sans doubler un décès. Vérifier les anciennes sauvegardes. |
| 2a.3 · Races | Dix races dont cinq disponibles au départ. Tirages indépendants par classe, caractéristiques finales, sélection et historique. | Couvrir les 15 couples initiaux, préserver les 3 000 profils avant bonus et reprendre les anciennes sauvegardes sans effet rétroactif. |
| 2a.4 · Passifs de combinaison | [15 passifs](PASSIFS.md) définis, dont quatorze actifs au lot 2b.6. Négociateur attend le marchand. | Contrôler les 15 couples, les [effets du duel](LOT-2a-4.md) et la reprise sans attribution rétroactive. |
| 2b.1 · Moteur de cartes | [Catalogue et deck JSON, exemplaires et résolution ordonnée](CARD_ENGINE.md). Migrer les trois cartes du duel et les profils v1. | Comparer 1 000 duels à 2a.4, vérifier les aperçus purs et la reprise v2. |
| 2b.2 · Statuts | [Résistance, Faiblesse, Vulnérabilité et Poison](STATUSES.md). Conserver la provenance des dégâts et activer Combat déloyal. | Tester les durées, renouvellements, charges et interactions avec l’armure. |
| 2b.3 · Critiques, Épuisement et Pactes | [Critiques explicites, épuisement et pouvoirs persistants](POWERS.md). | Contrôler la Chance, le hasard indépendant, le cumul et la reprise. |
| 2b.3 bis · Décor et acteurs | Première tranche intégrée. Décor animé, cinq variantes du Guerrier, Guetteur et réactions aux résultats du moteur. | Contrôler la garde, les impacts, les critiques, les deux issues et la reprise dans les trois résolutions. |
| 2b.3 bis · Interface et cartes | Deuxième tranche partielle. Le joueur a validé le [cadre du Reliquaire et les cartes illustrées](ART_DIRECTION.md#cartes-du-reliquaire) en l’état. La refonte des contrôles et des jauges reste à faire. | Préserver l’accès aux infobulles, aux piles, aux Pactes, aux intentions et aux deux valeurs de dégâts. |
| 2b.4 · Guerrier et peuples | [Départ du Guerrier et cinq cartes partagées](Veille-2b4.md) intégrés. | Neuf exemplaires de classe, un de peuple, quinze profils de calcul et compatibilité des reprises et revanches. |
| 2b.4 bis · Caractéristiques dynamiques | [Sources signées et durées](MODIFIERS.md), Pactes fixes, progression d’essai, vols par instance, échange et PV temporaires. | Vérifier la reprise entre deux effets, les intentions visibles, le plafonnement des PV sans soin, la restitution et les revanches. |
| 2b.5 · Reliquaire jouable | [Deck initial, cinq passifs et trois emplacements](MAGE.md). | Lancer, accélérer, défausser au choix, reprendre et rejouer sans second paiement. |
| 2b.6 · Pilleur de tombes | [Deck, critiques, Feinte, Contrat, bourse et quatre passifs actifs](Veille-2b6.md). | Vérifier durée, primes, reprises, historique et revanches sans transfert d’or. |
| 2b.7 · Combats multiples | [Un à cinq ennemis](Veille-2b7.md), clic et glissement, intentions individuelles, résolution de gauche à droite et reprise par acteur. | Sur profil de test, vérifier la cinquième cible, les morts simultanées, la redirection et la reprise après le deuxième acteur. |
| 2b.8 · Comportements et rencontres | [Trois prototypes, transformation et cinq rencontres](Veille-2b8.md) sur profil isolé. | Tester Rage, l’ordre des actions, les choix pondérés et la reprise avant et après la chute. |
| 2c.1 · Exploration du monde 1 | [Aventure de test de 15 étapes](EXPLORATION.md) selon la [fiche v2](Veille-2c1-v2.md). Carte à trois pas, journal, puits, sacristie, beffroi et trois finales provisoires. | Contrôler 1 000 graines, les conséquences, la continuité d’une seule incarnation et les reprises. Réserver la carte définitive, les services complets et les véritables boss aux suites. |
| 2c.1 bis · Itinéraires | [Carte étendue](Veille-2c1-bis.md), quatre voies indépendantes, sept colonnes, brume à trois déplacements, icônes et zoom. | [Comparatif sur 1 000 graines](EXPLORATION.md#mesures-comparées), compatibilité des deux générateurs et essais des deux vues. Recueillir le ressenti joueur. |
| 2c.2a · Consultation | [Deck et piles](CARD_ENGINE.md), exemplaires, recherche, filtres, tris et fiches de calcul. | Préserver la confidentialité de la pioche, les décisions et les tirages. Tester les parcours aux trois résolutions. |
| 2c.2b · Récompenses | [Or, offres et fragments](REWARDS.md) selon [la fiche validée](Veille-2c2b.md). | Contrôler les distributions, les substitutions et la reprise sans double gain. |
| 2b.9 · Équilibrage | Simulations automatiques et essais comparatifs des trois classes. | Comparer les décisions tactiques au deuxième tour sur cinq graines communes et évaluer le plaisir de jeu. |
| 2c.2c · Guerrier | [24 récompenses générales](Veille-2c2c.md), ripostes et compteurs de tour. Tirages communs de salle v2. | Vérifier [les trois raretés en aventure](GUERRIER.md#essais-du-lot-2c2c), les reprises et les offres historiques. |
| 2c.2d · Reliquaire validé | [29 récompenses générales et Souvenir noyé](MAGE.md#règles-des-rares-du-lot-2c2d). | Contrôler les tirages, les reprises, les choix de carte, le paiement unique à la stèle et la neutralisation. |
| 2c.2e · Pilleur validé | [Catalogue jouable](PILLEUR.md#arbitrages-du-lot-2c2e) de 16 communes, 16 rares et 5 légendaires. | [Corrections validées le 22 décembre](DECISIONS.md#catalogue-du-pilleur) pour l’Épuisement et les mises avec sacrifice. Contrôler les reprises, les offres provisoires et le scénario de la graine 19. |
| 3a.1 · Validé sur main · [L’abbaye et le Grand Sonneur](Veille-3a1.md) | Neuf ordinaires, deux élites, le Grand Sonneur et la quête existante. | Tester les quinze étapes et la reprise. Mesurer les trois classes après un véritable parcours. |
| 3a.1b · Validé sur main · [Simulation comportementale](Veille-3a1b.md) | Trois niveaux d’expérience, choix imparfaits et prise de risque sur l’Abbaye v3. [Protocole](SIMULATION.md). | Comparer les décisions aux parties humaines et mesurer les trois classes. Cible intermédiaire de 40 % après environ dix parties. |
| 3a.2 · [Bestiaire](BESTIAIRE.md#lot-3a2) · [Validé sur main](Veille-3a2.md) | Six ordinaires et trois élites supplémentaires. Placer trois élites distinctes parmi cinq par carte. | Vérifier les synergies, les chemins sans élite et l’absence de répétition ou de rencontres d’élite consécutives. Rejouer les 2 700 parcours. |
| 3a.2b · [Interface de combat](Veille-3a2b.md) · Validé sur `main` | Éventail, piles latérales, jauges sur les personnages, décor, halo et bulles d’intention. | Conserver les contrôles des dix emplacements, des piles et des cinq intentions aux trois résolutions. |
| 3a.3 · [Rencontres événementielles](BESTIAIRE.md#rencontres-événementielles) · [validé sur main](Veille-3a3.md) | Sonneur noyé, Frère sans visage et Dernier fidèle. Conserver les fragments garantis jusqu’à leur activation en 3b. | Reprendre la quête du puits, les tests au D6 et chaque issue sans double gain. Conserver les anciennes aventures. |
| 3a.3b · [Combats facultatifs et dernière action](Veille-3a3b.md) · validé sur `main` | Trois reliques de victoire annoncées, effets au contact, derniers gestes puis dialogues sur le champ de bataille. | Gains uniques, reprise, mode réduit, Dualité et trois résolutions. |
| 3a.4 · [Finales](Veille-3a4.md) · validé sur `main`, déplacement direct inclus | Abbé sans visage et Veuve aux cent cierges. | Tirage équiprobable des trois boss, annonce à l’entrée et reprise. |
| 3a.5a · [Récompenses spéciales](Veille-3a5.md) · validé sur `main` | Douze reliques, carte et relique d’élite indépendantes, trois offres du boss. La Spécialisation arrive au lot 4 dès la fin du monde 1. | Vérifier chaque choix après reprise et essayer le gain en combat. |
| 3a.5b.1 · [Diagnostic du monde 1](DIAGNOSTIC-3a5b1.md) · validé sur main | Deux campagnes de 2 700 départs avec et sans les nouvelles récompenses. | Mesurer les écarts à conditions égales. Aucun réglage. |
| 3a.5b.2a · [Courbe des rencontres](EXPLORATION.md#courbe-des-rencontres-3a5b2a) · [validé sur main](COURBE-3a5b2a.md) | Répartir les duos et les groupes difficiles, reporter deux rencontres du rang 11 et éviter les répétitions. | Comparer à la v6 à graines égales. Aucun autre changement de difficulté. |
| 3a.5b.2b · [Finales, élites et pilote](Veille-3a5b2b.md) · intégré sur `main` | [Réglage de l’Abbé](BESTIAIRE.md#registre-de-labbé--réglage-validé) en v8. [Veuve](VEUVE-DECISIONS.md#cinq-décisions-validées) et [Grand Sonneur](SONNEUR-DECISIONS.md#six-décisions-validées) conservés. | Examiner [les effets séparés et cumulés](RESULTATS-3a5b2b.md). Pour la Veuve, diversifier le ciblage et vérifier la compréhension de la Rage et du Dernier deuil. Pour le Sonneur, permettre la transition et éviter les attentes mortelles. Préserver les erreurs et prises de risque des profils. |
| 3a.5b.2b · Élites et combats longs · validé | [Compteur du Dévoreur](BESTIAIRE.md#dévoreur-de-noms--restitution-validée) comparé seul à la v7. [Bourreau](ELITES-DECISIONS.md#cinq-décisions-validées-pour-le-bourreau) et [Prieur](ELITES-DECISIONS.md#cinq-décisions-validées-pour-le-prieur) conservés. [Jumeaux](ELITES-DECISIONS.md#cinq-décisions-validées-pour-les-jumeaux) avec Sentence à 14 et survol. [Matrone](ELITES-DECISIONS.md#décisions-validées-pour-la-matrone) avec Rafale à 24 et découverte en combat sans explication au survol. | Comparer les décisions du pilote, dont les priorités à 50/35/15 pour la Matrone. [Détection de deux attaques](PILLEUR-COMBATS.md#cinq-décisions-validées) à 25/60/90 %. Analyser les écarts du Guerrier puis du Reliquaire avec la QA avant tout ajustement. |
| 3a.5c.1 · [XP de classe](Veille-3a5c1.md) · intégré sur main | Profil, bilan de partie et accès au Reliquaire puis au Pilleur de tombes. | Préserver les anciens profils et le versement unique. |
| 3a.5c.2 · [Contenus par niveau](Veille-3a5c2.md) · intégré sur main | Paliers des trois classes, légendaires et sept artefacts validés. | Vérifier les offres sur profils débutants et complets. Intégrer le choix des voies au lot 4. |
| 3a.6a · [Artefacts](Veille-3a6a.md) · intégré sur `main` | Fusionner reliques et artefacts de départ. Afficher les possessions et signaler les activations. | Retrouver chaque effet et son origine à la reprise, sans doublon. |
| 3a.6b · [Incantations et cartes](Veille-3a6b.md) · intégré sur `main` | Cercles d’incantation, survol et choix par clic ou flèche, défausse à confirmer, animations de pioche et de défausse. | Permettre une correction avant validation et préserver les tirages. |
| 3a.6c · [D20](Veille-3a6c.md) · intégré sur `main` | Animer les jets de combat et rendre les paires cliquables. | Montrer le résultat du moteur une seule fois, même après reprise. |
| 3a.7a · [Carte verticale](Veille-3a7a.md) · intégré sur `main` | Défilement, vue complète, recentrage, quatre étapes et brume. | Séparer clic et glissement. Vérifier la visibilité et les reprises dans les deux rendus. |
| 3a.7b · [Chemins](Veille-3a7b.md) · intégré sur `main` | Réduire les longues lignes droites parallèles. | Comparer les versions 8 et 9 sur 1 000 graines à contenu identique. |
| 3a.8a · [Arènes](Veille-3a8a.md) · intégré sur `main` | Trois zones, trois finales, trois variantes événementielles et ambiance des élites. | Contrôler les groupes de un à cinq adversaires et la place de la Veuve derrière les cierges. |
| 3a.8b.1 · [Mon incarnation](Veille-3a8b1.md) · intégré sur `main` | Personnage, valeurs expliquées et effets en attente. | Revenir au même choix sans modifier les tirages. |
| 3a.8b.2 · [Sanctuaire](UNIVERS.md#les-trois-corps-du-sanctuaire) · lancement demandé | Comparer les trois corps en pied et les réveiller progressivement. | Préserver les offres et la reprise. |
| 3a.8b.3 · [Événements indépendants](Veille-3a8b.md) | Neuf nouvelles rencontres et leurs effets dans la fiche. | Mesurer les fréquences et vérifier les conséquences, les quêtes et la reprise. |
| 3a.8b.4 · Présentation narrative | Dix-huit scènes illustrées. | Faire valider les compositions puis contrôler cadrage et lecture. |
| 3a.8c · [Diversité des adversaires](#3a8c--diversité-des-adversaires-à-évaluer) | Examiner la diversité du bestiaire. | Vérifier la variété des rencontres avant de proposer de nouveaux ennemis. |
| 3a.9 · [Haltes et soins](#haltes-et-soins) | Définir la récupération de PV et le coût des soins dans l’abbaye. | Vérifier les pertes, les soins utiles et la réserve de vie à l’arrivée au boss. |
| 3b · Fragments | Inventaire et pouvoirs ennemis, fragment garanti de boss | Enchaîner trois fragments puis une carte. Tester aussi un inventaire plein. |
| 3c · Forge et marchand | Placer la forge sur la carte et intégrer les deux sources de cartes neutres. | Contrôler la hausse par visite, la destruction unique, les doublons et la sauvegarde. |
| 3d · [Deuxième passe d’équilibrage](#deuxième-passe-déquilibrage) | Réévaluer le premier monde après les changements de contenu, de soins et de services. | Comparer les classes, les peuples et les niveaux d’accès. Confronter aux parties humaines avant arbitrage. |
| 4 · Spécialisation | Trois voies par classe, accessibles par événement ou contre la récompense de fin de monde. Appliquer les règles de chaque classe, dont les trois offres facultatives du Reliquaire. | Le choix modifie le combat suivant et ne peut être acquis deux fois. Prévoir une salle de test après le boss. |
| 5 · Traversée | Monde fixe A puis deux choix successifs parmi B, C et D. Une règle de terrain et un boss par destination. | Tester les six parcours ordonnés admissibles sur plusieurs graines. Aucun monde répété, aucune quatrième étape. |
| 6 · Récits | Tester la rencontre du Flambeur, deux événements courts et une chaîne en trois temps. Tests de caractéristiques et conséquences persistantes. | Une promesse peut être tenue ou rompue quel que soit l’itinéraire. Recharger ne rejoue aucun gain. |
| 6b · Souvenirs | Rencontre du Fossoyeur et cartes liées aux incarnations passées | Tester le seuil de cinq morts, la reprise et la consommation définitive. |
| 7 · Héritage | Victoire finale, profil persistant et éditeur de classe | Avant la victoire, l’éditeur est verrouillé. Après redémarrage, la classe créée peut terminer une traversée. |
| 8 · Démo | Direction artistique originale, sons, transitions, réglages, export PC | Faire jouer trois personnes sans explication. Relever les incompréhensions, vérifier les sauvegardes et les textes à plusieurs résolutions. |

Livrer un lot à la fois. Après le lot 2, vérifier le plaisir du combat avant de produire davantage de cartes. Après le lot 5, mesurer durée et difficulté par itinéraire avant de multiplier les mondes.

## XP de classe entre les traversées

**Conception validée le 23 décembre 2026.** La progression appartient au profil permanent. Chaque classe cumule sa propre XP au fil des incarnations. Une défaite ou un abandon confirmé conserve toute l’XP de la classe jouée. Le premier monde d’une traversée de trois mondes ne constitue pas une fin de partie.

| Condition | Accès permanent |
| --- | --- |
| Nouveau profil | Guerrier seul |
| Guerrier niveau 2 | Reliquaire |
| Reliquaire niveau 2 | Pilleur de tombes |
| Paliers de la fiche 3a.5c.1 | Certaines cartes, certains artefacts et certaines spécialisations, y compris du contenu à créer |

**Placement validé.** Introduire l’XP avant les nouveaux événements de 3a.8, le marchand de 3c et les spécialisations du lot 4. Les nouvelles sources de contenu pourront ainsi consulter la même liste d’éléments accessibles. La [fiche 3a.5c.1](Veille-3a5c1.md) fixe le rythme et les paliers des récompenses.

- **3a.5c.1.** Afficher les classes verrouillées et leurs conditions. Préserver le choix entre trois corps en proposant au début trois Guerriers de peuples différents. Attribuer une seule fois l’XP à la clôture. Distinguer la fin de test du monde 1, l’abandon, la reprise et une véritable fin de traversée. Préserver les accès existants lors de la migration et garder les essais isolés hors de la progression personnelle.
- **3a.5c.2.** Conserver les decks de départ fixes et des choix viables dès le premier niveau. Filtrer les offres futures à partir des accès acquis au départ, sans modifier une offre sauvegardée. Conserver assez de modèles pour toutes les raretés et les récompenses sans doublon. Tester les profils initiaux, partiellement débloqués et complets.
- **Lot 4.** Le niveau rend une voie disponible pour les prochaines incarnations. Le joueur choisit toujours sa spécialisation pendant la traversée selon les règles du monde ou de l’événement. La nouvelle classe obtenue après une victoire avec chacune des trois classes de base et l’éditeur après une première victoire finale restent des objectifs du lot 7.

**Pour 3a.5c.2**, revoir la [répartition validée](Veille-3a5c1.md#déblocages-des-trois-classes--3a5c2) lors des prochaines extensions de catalogue. Aucun bonus permanent de caractéristique n’est prévu à ce stade.

## Améliorations de l’abbaye

Le joueur valide cet ordre le 23 décembre 2026. Signaler les conséquences sur la difficulté avant d’engager les changements de parcours ou de contenu.

### 3a.6a · Artefacts

Le joueur a validé [la version jouable et les illustrations du lot](Veille-3a6a.md) le 23 décembre. Un objet de départ historique et deux autres communs éligibles forment l’offre initiale. Les trois objets historiques deviennent également accessibles en cours d’aventure. Conserver les exclusivités et ne jamais reproposer un objet possédé.

Afficher une rangée horizontale adaptative en combat, pendant les événements et les récompenses. Masquer la barre sur la carte du monde et conserver l’accès à l’inventaire. Distinguer l’arrivée en arc de cercle, les activations, les usages dépensés et les compteurs. Préserver les offres, les sauvegardes et les probabilités de rareté.

### 3a.6b · Incantations et manipulation des cartes

Le joueur a validé les [six arbitrages et les durées de référence](Veille-3a6b.md) le 23 décembre 2026. Le joueur a validé le lot et ses corrections. Les trois points sont jouables sur `main`. Les règles et le format des sauvegardes sont conservés.

3. Afficher un cercle par incantation près du personnage avec le nombre de tours restants. Choisir le sort à avancer directement sur le cercle par clic ou glisser-déposer. Au survol, indiquer les sorts en attente, leurs effets, leurs cibles et les délais restants.
4. Pour une défausse choisie, déplacer la carte cliquée vers un socle au centre de l’écran. Permettre de corriger la sélection puis de confirmer avant de la défausser. Distinguer cette étape des défausses automatiques.
5. Animer la pioche vers la main et la défausse vers sa pile. Respecter la réduction des effets et éviter tout double déplacement à la reprise.

### 3a.6c · Jets visibles

Les [six décisions du 23 décembre 2026](Veille-3a6c.md) fixent la présentation, les durées, la lecture de la Chance et le traitement des paires. Le joueur a validé le lot et demandé son intégration sur `main`. Les [deux duels d’essai](../../README.md#jets-de-d20--3a6c) restent disponibles depuis les profils de test.

6. Montrer un D20 qui tourne puis se pose sur le résultat de chaque véritable jet. Le joueur cite Baldur’s Gate 3 pour la lisibilité du lancer. Concevoir une animation originale pour Veille. Le dé révèle le résultat déjà tiré. Aucun jet au survol, à la reprise ou en accélérant l’animation.

### 3a.7a · Carte verticale

Le joueur a validé la [carte jouable](../../README.md#carte-verticale--3a7a) le 24 décembre 2026. Le [transfert sur `main`](PROGRESS.md) conserve les tracés de chaque version de l’abbaye.

Le 24 décembre 2026, le joueur valide les [six recommandations de navigation et de présentation](Veille-3a7a.md) et demande le développement du lot avec les trois agents.

7. Agrandir la carte en hauteur et permettre un défilement vertical. Garder le personnage et les destinations accessibles faciles à retrouver. Distinguer un défilement du clic qui engage le déplacement.
8. [Décision du 23 décembre 2026](ELITES-DECISIONS.md#trois-ou-quatre-étapes-visibles). Montrer les catégories des quatre prochaines étapes au lieu de trois pour anticiper les services. Garder le brouillard au-delà, les secrets non découverts masqués, le boss public et l’identité de chaque élite cachée jusqu’au combat. Seule la prochaine étape est sélectionnable.

### 3a.7b · Chemins

Le joueur a validé les [chemins de la v9](../../README.md#chemins-de-labbaye--3a7b) le 24 décembre 2026. Les liaisons se croisent sans pont et sans possibilité de bifurquer entre deux salles. Le [transfert sur `main`](PROGRESS.md) préserve les tracés des aventures en cours.

9. Le 24 décembre 2026, le joueur valide les [six décisions de tracé](Veille-3a7b.md). Rediriger des liens entre colonnes voisines. Vérifier par graine que chaque destination proposée reste accessible, que le sommet est atteignable et que des bifurcations intéressantes subsistent. Préserver les anciennes cartes en cours.

Le hasard du parcours peut imposer une élite. Aucune obligation de proposer une autre branche ni d’ajouter un avertissement spécial. Le chemin vers le sommet doit toujours exister.

### 3a.8a · Arènes

Le 24 décembre 2026, le joueur valide les [six décisions artistiques et fonctionnelles](Veille-3a8a.md), les neuf compositions puis la [version jouable](../../README.md#arènes-de-combat--3a8a). Le lot est intégré sur `main` avec le placement fixe de la Veuve derrière ses invocations.

10. Faire évoluer le décor de combat selon la partie du niveau traversée. Définir les zones et valider les compositions avant production. Préserver la lisibilité des intentions, des cibles et de la main.

### 3a.8b · Événements indépendants

Le 24 décembre 2026, le joueur valide les [six orientations](Veille-3a8b.md#six-décisions-validées) et les neuf nouvelles rencontres du [Cimetière](Veille-3a8b.md#cimetière-des-oubliés--rangs-1-à-5), du [Cloître](Veille-3a8b.md#cloître-des-silencieux--rangs-6-à-10) et de la [Nef](Veille-3a8b.md#nef-des-dernières-vêpres--rangs-11-à-14). Le combat facultatif de la Fosse oppose le Croque-mort et le Pénitent. Il se déroule sur place et garantit le Poumon d’argile en cas de victoire. La variante B de la Rosace coûte 1 énergie au premier tour du prochain combat si le jet de Force échoue. Développement non lancé.

11. Ajouter trois scènes indépendantes par zone, sans changer la fréquence des salles. Répartition indicative de 35 % favorables, 45 % de dilemmes et 20 % défavorables. Diversifier les branches, préserver les quêtes et empêcher les répétitions dans une incarnation. Afficher les coûts, les chances et les conséquences en entrant. Les pertes directes laissent au moins 1 PV, les combats restent mortels.
12. Illustrer les dix-huit scènes. Valider les compositions avec le joueur avant intégration. Garder le lot 6 pour les récits plus longs et les chaînes d’événements.

### Sélection des corps et fiche de personnage

**Ordre validé le 24 décembre 2026.** Réaliser [Mon incarnation](Veille-3a8b1.md) en 3a.8b.1, puis reprendre ses repères et les silhouettes de combat pour [les trois corps du sanctuaire](UNIVERS.md#les-trois-corps-du-sanctuaire) en 3a.8b.2. Les neuf rencontres et leurs effets rejoindront la fiche en 3a.8b.3. La présentation narrative et les dix-huit illustrations suivront en 3a.8b.4. Chaque lancement reste distinct.

### La clé et le coffre

**Idée du joueur pour une chaîne entre les mondes.** Trouver d’abord une clé qui encombre le deck. Plus tard, utiliser la clé pour ouvrir un coffre ou le forcer avec un jet de Force et obtenir un artefact abîmé en cas de réussite. Le joueur envisage les mondes 2 et 3 pour le coffre.

**Proposition pour le lot 6, après la traversée du lot 5.** Activer les deux rencontres ensemble. Au monde 1, accepter ou laisser une clé représentée par une carte injouable, sans coût ni effet, qui occupe une place lorsqu’elle est piochée et peut être défaussée. Si on l’emporte, prévoir au moins un chemin vers le coffre au monde 2 ou 3 sans bloquer l’accès au boss. L’ouverture consomme la clé et livre l’artefact intact. Sans clé, proposer Force + D6 ou le départ libre. Montrer les deux états du même artefact avant le choix. Le seuil, l’échec, la possibilité de forcer avec la clé et les effets abîmés restent à arbitrer. Cette histoire s’ajoute aux rencontres indépendantes de 3a.8b.

**Exemple à discuter.** Un serrurier enterré avec son trousseau accepte de céder la seule clé qu’il n’a jamais essayée. Plus tard, le coffre porte deux traces de rouille à la place des yeux. Il contient le **Ressort du dernier verrou**, un artefact propre à cette rencontre. Intact, il donne +1 énergie et une pioche supplémentaire au premier tour de chaque combat. Un coup de force brise une dent du mécanisme. La version abîmée conserve seulement la pioche supplémentaire au premier tour. Cette paire permettrait de tester la valeur d’une place de pioche sacrifiée pendant le trajet sans devoir décliner tous les artefacts en deux états.

### 3a.8c · Diversité des adversaires à évaluer

13. Mesurer les répétitions d’ennemis et de compositions par zone. Décider ensuite avec le joueur s’il faut ajouter de nouveaux adversaires, varier les groupes existants ou conserver la distribution. Aucun effectif supplémentaire n’est fixé.

### Haltes et soins

Au lot **3a.9**, décider ensemble du soin de la halte et de la place des autres sources de récupération. En v8, la halte rend 26 PV, ou 38 avec la ration de pain. Le sanctuaire propose 15 PV et le baume du marchand rend 32 PV pour 6 PO. Ces [valeurs provisoires](EXPLORATION.md) sont plafonnées par les PV maximum. Examiner les arbitrages de trajet et les soins perdus à pleine vie avant de fixer les montants.

### Deuxième passe d’équilibrage

Au lot **3d**, après les fragments, la forge et le marchand, reprendre les mesures du premier monde. Distinguer un profil neuf, un profil en cours de progression et un catalogue complet. Comparer les passages au rang 8, les arrivées au boss, les PV disponibles et les victoires sur tous les départs. Le repère d’environ 40 % concerne un joueur ayant une dizaine de parties. Le confronter aux observations humaines. Aucun ajustement de classe ou du pilote n’est décidé par ce calendrier.

## Règles de progression · Version 9

Cette version remplace les règles de progression antérieures. Conserver le duel réalisé localement. Les pistes chiffrées de réglage restent provisoires.

- Force, Dextérité, Vitalité, Intelligence, Chance et Charisme. Varier légèrement le total de départ. Essayer 57 à 63 avant les modificateurs de peuple, avec davantage de tirages proches de 60. Remplacer les anciennes contraintes de 50 points et les indices fixes de statistiques, y compris pour les classes personnalisées.
- Aucun niveau ni gain d’expérience pendant l’incarnation. La [progression de classe entre les traversées](#xp-de-classe-entre-les-traversées) est prévue sur le profil permanent. Jets de dés principalement hors combat. Les cartes de combat à dés utilisent le D20. La relance du Flambeur concerne le dé de combat uniquement.
- Deck consultable à tout moment. Avant une décision, montrer les valeurs avant et après ainsi que les cartes affectées et les seuils franchis. Aucune relance des offres.
- Combat ordinaire — or, une carte facultative parmi trois et possibilité de fragment. Aucune potion. 
- Élite — or, une carte facultative parmi trois de rareté améliorée, **une seule relique garantie à prendre ou à laisser** et 50 % de chance de fragment. La carte et la relique se décident séparément. Aucune seconde récompense de mini-boss.
- Boss de monde — soin complet, or et fragment garanti. Prendre une seule des trois offres distinctes de relique ou de caractéristique imposée. À 10 en Chance, chaque emplacement donne 45 % de +2, 5 % de +3, 15 % de relique commune, 34 % de rare et 1 % de légendaire. La [Chance améliore la qualité](Veille-3a5.md) sans modifier la répartition entre les deux familles.
- Dès la fin du monde 1, puis à la fin du monde 2, la quatrième option **Spécialisation** remplace les trois offres si le joueur confirme une voie. Consulter les voies et revenir conserve le tirage. Une seule sous-classe, facultative et définitive. Si elle est déjà acquise, masquer cette option. L’or et le fragment du boss restent garantis.
- Une rencontre peut aussi accorder une relique, une caractéristique ou une voie. Le Flambeur peut former un pilleur de tombes sans spécialisation contre de l’or. Afficher le prix et les effets avant confirmation. Un refus laisse les occasions futures ouvertes.

## Fragments d’âme · Dès la première incarnation

Chaque fragment reproduit un pouvoir de l’ennemi vaincu. Le joueur peut en activer autant qu’il en possède au cours du même tour. Résoudre chaque pouvoir dans l’ordre choisi et retirer uniquement le fragment effectivement utilisé. Une cible invalide ou une annulation ne consomme rien.

Chaque boss de monde donne systématiquement son propre fragment en supplément. Réserver cet objet en dehors du tirage. Le boss final le donne aussi. Son usage après la victoire reste à définir.

Le lot 2c.2b fixe le tirage ordinaire à 30 %, un fragment maximum par combat. Source enregistrée sur profil de test. Pour un groupe, choisir uniformément parmi les adversaires initiaux vaincus, doublons compris, sans les invocations. Réglages futurs proposés — trois emplacements et coût nul en énergie. En cas d’inventaire plein, présenter le gain et laisser remplacer ou abandonner un fragment. Conserver les fragments entre les mondes jusqu’à utilisation ou fin de partie.

## Souvenirs · Après la cinquième mort

Dès la première partie, enregistrer les faits marquants sous forme de données structurées. Conserver l’identifiant d’incarnation, le peuple, la classe, les exploits, l’issue et la cause de mort éventuelle. Distinguer le nombre de décès du numéro de partie.

Après cinq morts, garantir une rencontre narrative unique. Mise en scène proposée — le Fossoyeur accueille le joueur au prochain retour au sanctuaire, avant le choix des corps. Une victoire, un abandon ou une résurrection suivie de la poursuite de la partie ne comptent pas comme une mort définitive. Enregistrer la rencontre en attente avec le cinquième décès et le déblocage avec la fin du dialogue.

Créer les souvenirs à partir de faits enregistrés. Exemple — après une mort par poison, proposer une carte qui immunise contre le poison pendant un combat. Si aucun exploit spécifique ne convient, utiliser la dernière mort réelle pour un souvenir générique. Conserver l’origine de la carte dans sa description.

Proposition de fonctionnement — une carte souvenir non jouée circule dans le deck. Dès qu’elle est jouée, retirer son exemplaire de la partie entière et empêcher sa duplication. L’historique reste intact.

## Tests de régression pour Codex

1. Quatre morts et deux victoires laissent les souvenirs verrouillés. Le cinquième décès programme la scène. Recharger avant le dialogue le conserve. Recharger après sa conclusion ne le répète pas.
2. Un souvenir doit correspondre à une incarnation existante. Défausser puis repiocher est possible. Après utilisation, le souvenir ne revient ni au mélange ni au combat suivant.
3. Vérifier les quatre répartitions de butin, les bonus proches du plafond, le +3 et la légendaire sur tirage contrôlé. Revenir de la sélection de voie ou recharger conserve les offres.
4. Tester le fragment de boss avec choix de relique, de bonus ou de voie, y compris inventaire plein. Un double clic ne donne jamais deux fragments.
5. Enregistrer les coûts et récompenses d’événement ensemble. Une spécialisation obtenue avant le boss laisse disponibles les trois offres habituelles.
