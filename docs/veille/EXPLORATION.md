# Veille · Exploration du monde 1

[Itinéraires 2c.1 bis](Veille-2c1-bis.md) · [Spécification v2](Veille-2c1-v2.md) · [Lancement](../../README.md#essayer-labbaye) · [Paramètres et événements](../../data/abbey.json)

## Rejouer les conséquences

Sur une nouvelle aventure de test, suivre le [lancement de l’abbaye](../../README.md#essayer-labbaye) avec la graine 2, le Reliquaire et la Cloche fendue. Prendre le sanctuaire de gauche, puis le puits. En v9, couper la corde et suivre le trajet 2a → 3c → 4b → 5s jusqu’à la sacristie. Une partie v8 conserve le trajet par 3a. Comparer avec une autre aventure où le personnage répond par trois coups et rejoint le beffroi. Une reprise conserve son graphe d’origine.

Le [rapport bis](archives/rapport-2c1-bis.md) détaille les parcours en fenêtre et les mesures historiques. Pour apprécier les choix en jeu, relever aussi le moment où les voies convergent et ce qui reste lisible sous la brume.

## Courbe des rencontres 3a.5b.2a

**Option B validée le 23 décembre 2026.** Les trois premiers rangs restent accueillants. Le joueur doit ensuite arbitrer progressivement entre ses PV, les gains d’un combat et les détours vers les élites. Le joueur autorise cette première modification de la distribution. Les valeurs individuelles des ennemis restent en place.

| Rang | Tirage des combats ordinaires | Perte moyenne indicative en PV |
| --- | --- | --- |
| 1 à 3 | Tirages historiques à l’identique | Inchangée |
| 4 | 30 % de solos, 70 % de duos | 4 |
| 5 | 10 % de solos, 90 % de duos | 5 |
| 6 | Conserver les événements, le marchand et la possibilité d’une élite | Sans objet |
| 7 | 60 % de groupes standards, 40 % de difficiles | 7 |
| 8 | 45 % de standards, 55 % de difficiles, hors beffroi réservé | 7,5 |
| 9 | 30 % de standards, 70 % de difficiles | 8 |
| 10 | 15 % de standards, 85 % de difficiles | 9 |
| 11 | Retirer La curée et Les voix captives de ce rang | À observer |
| 12 à 14 | Conserver les groupes de fin de monde, dont les deux groupes reportés. Les emplacements ordinaires actuels se trouvent aux rangs 12 et 13. | À observer |

- Les six solos et les six duos viennent du cimetière. Au cloître, les quatre formations difficiles sont **Les archives scellées**, **Les enfants de chœur**, **Le chenil du cloître** et **La garde funèbre**. Les huit autres formations du tirage ordinaire sont standards. Cette distinction reste interne. Le beffroi 8a et sa variante de quête gardent leurs règles.
- Les pourcentages concernent les emplacements ordinaires éligibles à la génération. Conserver les poids relatifs dans chaque ensemble. Un trajet choisi peut donner d’autres proportions. Les pertes de PV sont des hypothèses pour le profil intermédiaire. Elles ne déterminent jamais un tirage.
- Dès le rang 4 et jusqu’au rang 14, éviter de retrouver la même composition que lors du dernier combat ordinaire joué, y compris avec des salles intermédiaires. Garder la catégorie tirée et figer les possibilités à la génération. Les rangs 1 à 3 restent strictement identiques, y compris si une répétition y existait déjà. Préserver les cartes en cours et les reprises.
- Conserver le graphe des chemins, les lieux spéciaux, les événements, les élites, les boss, les fiches ennemies, les classes, les soins, les artefacts, les règles de récompense et le comportement du pilote. Aucune adaptation dynamique à la santé ou au profil du joueur.

La carte v7 fixe deux compositions différentes de même catégorie par salle concernée. La seconde est retenue uniquement si la première répète le dernier groupe ordinaire réellement combattu. Un groupe choisi en remplacement peut donc lui-même provoquer un remplacement à la salle suivante. Les combats d’élite et d’événement ne changent pas cette mémoire. Un beffroi ordinaire compte, le Sonneur noyé ne compte pas. Les [mesures du lot validé](COURBE-3a5b2a.md) sont séparées des objectifs.

### Vérifier la progression

Comparer les nouvelles cartes au témoin v6 avec les récompenses de 3a.5a. Contrôler la distribution par emplacement, la variété, les compositions le long des chemins, les sauvegardes et les anciennes versions sur des cas reproductibles. Rejouer les graines 1 à 300 avec la Cloche fendue, trois classes et trois profils. Mesurer séparément perte nette par combat ordinaire, morts par rang, arrivées au boss et victoires sur les mêmes départs. Confronter les résultats aux [parties humaines](SIMULATION.md#grille-anonyme-pour-les-parties-humaines) avant de décider d’autres ajustements.

## Monde et visibilité

La [carte verticale 3a.7a](Veille-3a7a.md) s’ouvre en vue rapprochée sur le personnage. On peut faire défiler la carte verticalement ou afficher les quinze étapes. Les géographies existantes sont conservées.

[Abbey](../../src/abbey.gd) construit le graphe complet une seule fois à l’entrée. Le sanctuaire initial est à 0. La version 1 reste disponible pour valider et reprendre toutes les anciennes cartes à deux voies. Le profil ne change pas de format. Une nouvelle aventure utilise la carte v9 et le catalogue de rencontres 7. Les salles et leurs contenus proviennent de la v8, avec des liaisons différentes. Une reprise v8 garde le tracé de la v7 et le catalogue 7. La v8 change [quatre combats](Veille-3a5b2b.md). Une sauvegarde v7 garde le catalogue 6. Une sauvegarde v6 garde le catalogue 5. Une sauvegarde v5 garde le catalogue 4. Une sauvegarde v4 garde le catalogue 3. Une sauvegarde v3 garde le catalogue 2. Un chargement v1 ou v2 garde le catalogue de rencontres 1, la finale originale et les anciennes salles spéciales. Le graphe sauvegardé reste la référence à la reprise.

En v2 à v8, [AbbeyRoutes](../../src/abbey_routes.gd) maintient quatre voies continues sur les colonnes 0, 2, 4 et 6 des rangs 1 à 14. Des passages latéraux ajoutent des carrefours et des convergences locales. Le rang 15 est la seule salle commune obligatoire. Les rangs pairs sont généralement les plus larges. La construction vérifie les accès, la progression, l’ordre des liens, les carrefours dans chaque segment et les séquences sans choix. Un échec déclenche une seule construction de secours à topologie fixe, également validée. Une erreur de catalogue reste explicite.

[AbbeyProjection](../../src/abbey_projection.gd) construit un instantané en lecture seule. Les lieux ordinaires lointains et fermés ont une icône neutre et un nom vide. Le nom du boss est public dès le départ. En v6, il est accompagné de son portrait et d’un indice. La légende de la carte illustrée et du rendu de secours exclut les mini-boss en v3 et ne mentionne la sacristie que lorsqu’elle est visible. L’identité d’une élite est révélée à l’entrée en combat. Les catégories accessibles sont visibles à quatre déplacements. Seul le premier est sélectionnable. Un secret non découvert est entièrement absent, liens compris. Le décalage horizontal est calculé par lieu indépendamment du contenu. La scène [Design](../../veille_visuals/cartography/abbey_map.tscn) et le [rendu de secours](../../src/route_map.gd) reçoivent le même modèle via `present_map`. Les signaux `node_hovered` et `node_requested` remontent au raccord. Le survol renseigne. Un seul clic sur une sortie autorisée engage le déplacement et le second appui d’un double clic est absorbé. Les écrans de journal, de scène et de récompense restent distincts.

**Portée de la carte.** À quatre déplacements, seule la catégorie apparaît, même en vue complète et au survol. La brume couvre les rangs plus lointains. La finale reste publique. Une [élite peut s’imposer sur le trajet](ELITES-DECISIONS.md#trois-ou-quatre-étapes-visibles), sans avertissement spécial, détour garanti ni révélation anticipée de son identité.

Le flux des routes porte un identifiant de version distinct. Les clés locales de contenu gardent le préfixe historique et dépendent de la graine, du monde et de la fonction, puis du lieu lorsque nécessaire. Les diagonales, positions, scènes, finale, groupes, tests, récompenses et combats disposent de tirages séparés. Le choix de groupe réutilise [Encounters](../../src/encounters.gd). La pioche et les critiques conservent les flux du moteur de combat. Les survols et le journal ne tirent rien.

## Rencontres et réglages de test

### Finales du lot 3a.4 · v6

Le rang 15 reçoit l’un des [trois boss](Veille-3a4.md) via le tirage indépendant `final_v6`. Pour une même graine, la topologie, les rencontres intermédiaires et les événements de la v5 restent en place. L’animation d’arrivée peut être passée. Reprendre au sommet redonne directement la main au joueur.

### Aventure du lot 3a.3 · v5

Le [parcours événementiel](Veille-3a3.md) conserve les quinze étapes, la distribution des élites et les entrées de la v4. Après la réponse au puits, le beffroi 8a déclenche la nouvelle version du Sonneur noyé. Le confessionnal au rang 10 et les trois cierges au rang 14 occupent chacun une branche facultative. Selon la graine, la stèle peut précéder le confessionnal et le colporteur peut précéder la nef.

Le [moteur des choix](../../src/event_journey.gd) fige les dés dès l’entrée. Un examen raté retire ce seul choix et conserve le dé des autres actions. Les trois offrandes demandent de pouvoir couvrir 15 PO avant le jet. Le prix payé est de 10 PO en cas de réussite et de 15 PO en cas d’échec. Le départ reste libre.

### Aventure du lot 3a.2 · v4

La [distribution v4](../../src/abbey_roster.gd) ajoute onze groupes et la Pleureuse seule au tirage existant. Elle conserve le beffroi, le puits, la sacristie, les embranchements et le Grand Sonneur. Les coûts et les statistiques des adversaires antérieurs restent inchangés.

| Rangs | Possibilités hors beffroi | Ajouts pour les essais |
|---|---|---|
| 1–2 | 6 solos | Pleureuse |
| 3–5 | 12 solos ou duos | Pleureuse seule, avec le Sonneur ou avec le Croque-mort |
| 6–10 | 12 groupes de deux ou trois | Copiste et Moine, Copiste et deux Enfants, Pleureuse et Porte-cercueil |
| 11–14 | 17 groupes | Chevalier et Sœur, Confesseur et deux Pénitents, Saint et Chantre, Saint et Pleureuse, Chevalier avec Chantre et Enfant, Copiste et Confesseur |

Les groupes sont équiprobables dans chaque zone sauf dans la nef. Le seul groupe de cinq y garde un poids de 1 contre 10 pour chacun des seize autres, soit une chance sur 161. Ces compositions et fréquences servent au test de difficulté.

Pour chaque graine, le générateur tire trois identités parmi cinq sans remise. Il choisit une affectation parmi les triplets de rangs qui respectent les [plages du bestiaire](BESTIAIRE.md) et laissent au moins un rang libre entre deux élites. Les branches latérales excluent les passages de quête et les quatre axes continus. Le sceau ne révèle que la catégorie. La récompense reste de 20 à 30 PO par victoire.

### Nouvelle aventure · v3

Cette distribution reste celle des sauvegardes de 3a.1.

Les [tables de rencontres](../../data/abbey_encounters.json) complètent les [modèles à cycles](../../data/bestiary_v1.json). Les quatre axes restent libres d’élites. Sur les branches latérales, le Bourreau du cimetière occupe une salle entre les rangs 4 et 9. Le Prieur aux mains liées arrive au moins deux rangs après, au plus tard au rang 13. Les passages de la quête restent libres. Les autres emplacements de combat spécial des cartes v2 deviennent ordinaires. Au rang 15, le Grand Sonneur attend seul au sommet du beffroi.

| Étapes | Tirage de combat ordinaire |
|---|---|
| 1–2 | Cinq possibilités, un seul adversaire. |
| 3–5 | Neuf possibilités, seul ou à deux. |
| 6–10 | Neuf possibilités de deux ou trois adversaires. Au beffroi, le Sonneur sans langue et l’Enfant de cire sont remplacés par le Sonneur noyé si le joueur a répondu au puits. |
| 11–14 | Dix groupes de deux à quatre avec un poids de 10 chacun. Les derniers sacrements, groupe de cinq, ont un poids de 1 sur 101. |

Les poids sont des réglages d’essai. Garder les valeurs des adversaires. La récompense d’une élite reste de 20 à 30 PO. La [fiche de livraison](Veille-3a1.md) distingue les offres futures et les règles du parcours de test.

### Anciennes aventures · v1 et v2

Les budgets ci-dessous décrivent les cartes historiques v1 et v2, qui restent rechargeables.

Les étapes 1–5 utilisent le début, 6–10 le milieu, 11–14 la fin. La finale de test à 15 choisit parmi trois compositions ordinaires admissibles en fin de monde. Les catégories de carte élite et mini-boss désignent aussi des groupes existants. Aucun modèle ne gagne de PV ou de dégâts en fonction du rang. Le filtre du catalogue vérifie d’abord le monde, le segment, les membres et les faits. Le budget de la salle restreint ensuite la somme des dangers et de la synergie. Une carte ne peut pas assouplir ces restrictions.

| Segment | Combat | Élite | Mini-boss | Finale |
| --- | --- | --- | --- | --- |
| Début | 3 | — | — | — |
| Milieu | 3–7 | 7–8 | — | — |
| Fin | 7–8 | 8 | 14 | 7–14 |

Le Guetteur vaut 4, les deux Sonneurs et la Sœur 3 chacun, le Porte-cercueil 5. La dernière procession ajoute 3 de synergie. Ces valeurs, les haltes à 26 PV, le baume de 32 PV pour 6 PO, les gains et la géographie sont provisoires. Le type forge est réservé, sans destination inactive. Le marchand ne vend que ce baume.

Le [lot 3a.9](ROADMAP.md#haltes-et-soins) fixera la récupération aux haltes et la place du pain, des sanctuaires et du baume avant la deuxième passe d’équilibrage du premier monde en 3d.

## La corde des absents

Le puits est facultatif au rang 2. Répondre inscrit `appel_repondu`. Le beffroi 8A affiche alors une trace de corde dans l’horizon. Son combat devient `office_noye`, réservé à la quête en milieu de monde, avec un glas à deux impacts de 5. Couper inscrit `corde_coupee`. La corde nouée ouvre 5S depuis 4B en versions 2 et 3 ou depuis les deux voies du rang 4 en version 1 et permet de lire le nom au beffroi ordinaire. La sacristie remplace le rang 5 et rejoint le rang 6. Écouter ou éviter le puits laisse le combat ordinaire. La victoire au beffroi apporte une révélation au journal. Si le dernier accès disparaît, seul l’état interne de la piste passe à `abandoned`. La confirmation standard reste identique sur tous les chemins. Le journal et le rappel sur la carte montrent uniquement les faits découverts par le personnage. Une annonce d’échec nécessiterait une découverte dans le récit. À la reprise des premières sauvegardes 2c.1, les anciennes indications de destination et d’échec sont retirées sans changer les choix. Aucune Malédiction automatique.

À la stèle **Le nom effacé**, une nouvelle visite propose trois choix aux trois classes. Les deux premiers conservent leurs effets, récupérer 10 PV ou recevoir 10 PO. Le dernier donne **30 PO et Souvenir noyé** ensemble, une fois. Une visite ancienne déjà enregistrée conserve ses deux options. Sur la carte de révision 2, graine 2, la suite `0a → 1a → 2a → 3a → 4a → 5a → 6a → 7a → 8a → 9a` mène à la stèle.

[Souvenir noyé](../../data/cards/curses_v1.json) reste dans le deck jusqu’à la fin de l’incarnation. La première pioche de chaque combat applique −2 INT, y compris dans la main initiale. Jouer la carte pour 1 énergie neutralise le malus et épuise l’exemplaire pour le combat. La défausse seule ne suffit pas. Les [règles du Reliquaire](MAGE.md#règles-des-rares-du-lot-2c2d) précisent son interaction avec Catalyseur.

Les cinq autres scènes courtes sont la veillée, le repas, la stèle, le colporteur et la barque. Leur placement par paires de rangs empêche les répétitions. Garder le pain ajoute 12 PV à la prochaine halte puis consomme la ration. Le passeur utilise le Charisme, le bonus de dialogue et un D6 local fixé à l’entrée. Le journal conserve les conséquences connues. Le Fossoyeur tient le sanctuaire et présente les corps. L’origine du cycle reste ouverte.

## Persistance

[Journey](../../src/journey.gd) orchestre les passages entre carte, scène, combat et récompense. [AbbeyView](../../src/abbey_view.gd) présente la carte et le journal. Le profil de test possède une seule entrée d’historique par traversée. Le champ facultatif `active.journey` du format v2 conserve le monde versionné, le parcours, les visites, les options, les jets, les faits, la piste, le journal, les PV et la bourse. Le deck de l’incarnation reste dans `active.deck`. Le champ `active.combat` existe pendant le combat. La restauration valide la version et vérifie le monde enregistré contre la génération de référence. Une incompatibilité de version protège les fichiers.

Un nouveau combat utilise la vie, la bourse, les primes et les métriques cumulées du parcours, avec des piles et effets de combat neufs. Les 40 PO du Gobelin pilleur sont accordées une fois. Les [récompenses 2c.2b](REWARDS.md) créditent l’or de salle à la victoire. Un combat ordinaire propose aussi une carte facultative parmi trois et un tirage de fragment. Seules les offres historiques encore en attente conservent les 5 PO à la décision. La finale clôt l’entrée avec `world_test`, sans victoire complète, déblocage, Registre ni progression du Fossoyeur.

## Contrôles

[Contrôles des trois versions](../../tests/abbey_world_checks.gd) · [Nouvelles fenêtres](../../tests/abbey_world_visuals.gd) · [Simulation des itinéraires](../../tests/abbey_world_sim.gd). Les parcours historiques suivants ouvrent leurs versions d’origine.

[Tests de génération et de continuité](../../tests/map_checks.gd) et [parcours en fenêtre](../../tests/map_visuals.gd). Le chiffre historique de 4,947 événements en v1 pondère chaque graine également, puis chaque chemin complet également, y compris les chemins secrets passant par le puits.

Les parcours en fenêtre utilisent de vrais clics pour les déplacements, le journal et les choix. Les actions de combat passent par le moteur avec une stratégie de test. Les résultats mesurent la continuité de la boucle, sans valider l’équilibrage ni le confort de lecture.

## Chemins de la v9

Les [liaisons](../../src/abbey_paths.gd) changent une fois le contenu de la v8 déterminé. Les sorties sont enregistrées avec le monde. À l’intersection de deux traits, continuer sur le même trait jusqu’à la prochaine salle. Les contraintes portent sur les sept colonnes logiques et les quatre départs, quelle que soit la vue.

Sur les graines 1 à 1 000, les [contrôles comparés](../../tests/path_stats.gd) donnent les résultats suivants, avec une pondération uniforme des sorties à chaque étape. Consulter les [mesures v8](#tracés-de-référence-en-v8) pour la méthode et la [fiche 3a.7b](Veille-3a7b.md) pour les cibles.

| Mesure | v8 | v9 |
|---|---:|---:|
| Plus longue ligne droite sur les rangs 1 à 14 | 13 | 3 |
| Plus longue suite imposée hors entrée du boss | 2 | 2 |
| Cartes à quatre itinéraires disjoints | 1 000 | 988 |
| Cartes à trois itinéraires disjoints | 0 | 12 |
| Cartes avec au moins une bifurcation séparant deux branches pendant 3 ou 4 étapes | 852 | 942 |
| Décisions par trajet | 10,60 | 10,26 |
| Dont décisions entre catégories différentes | 6,72 | 6,84 |
| Carrefours à trois sorties par trajet | 2,30 | 2,29 |
| Événements par trajet | 4,32 | 4,29 |

La séparation se mesure jusqu’au premier lieu commun possible entre deux sorties des rangs 1 à 12. Aucune bifurcation n’impose de rejoindre immédiatement un lieu unique sur ces rangs. Les 1 000 cartes v9 ont des liaisons distinctes. Elles totalisent 9 484 croisements, passage secret inclus. Les doubles diagonales ne créent aucune sortie.

**Effet sur les élites.** Un calcul complémentaire sur les mêmes graines répartit à chaque pas la probabilité entre les sorties. On comptabilise le premier passage où toutes les sorties immédiates conduisent à une élite. La part des trajets concernés passe de 5,83 % à 14,65 %. Le nombre moyen d’élites rencontrées passe de 0,47 à 0,62. Ces mesures ignorent la survie et les préférences du joueur. Un autre trajet en amont peut toujours avoir été disponible. Le comportement du pilote et les règles de combat restent inchangés.

**Colporteur de cierges.** Sur les 509 cartes où le colporteur apparaît au rang 9, sept v8 ne permettent de rejoindre les Trois cierges depuis aucun de ses emplacements. Les graines concernées sont 323, 418, 559, 614, 642, 695 et 817. La reprise conserve ces anciens tracés. En v9, chaque carte examinée propose au moins un accès. La réussite dépend du trajet choisi.

## Tracés de référence en v8

Le [lot 3a.7b](Veille-3a7b.md) modifie les branchements en conservant le contenu des salles. Ces mesures v8 servent de référence pour la comparaison.

Le 24 décembre 2026, mesure sur les graines 1 à 1 000 avec [le générateur v8](../../src/abbey.gd) de 3a.7a. On considère les sorties ordinaires, sacristie fermée. Les quatre axes relient chacun les rangs 1 à 14 sans interruption, soit 52 liens verticaux par carte.

Sur 52 000 liens d’axe, 51 346 sont l’unique sortie de leur origine ou l’unique entrée de leur destination. Les 654 autres partent des rangs 9 ou 13. Sur 706 cartes, aucun lien d’axe ne passe ce premier filtre. Sur 261 cartes, deux le passent et sur 33 cartes, quatre. Ce décompte ne garantit ni la continuité des quêtes ni la qualité des bifurcations après une éventuelle coupure.

Pour mesurer la fréquence des choix, attribuer une probabilité de 1 au départ, puis répartir à chaque rang la probabilité de chaque lieu à parts égales entre ses sorties. Additionner les probabilités des lieux satisfaisant chaque critère et moyenner sur les 1 000 cartes, sans simuler les combats. Sur les 15 déplacements, on compte en moyenne 10,60 décisions à plusieurs sorties, dont 6,72 présentent des catégories différentes. Un trajet rencontre en moyenne 2,30 carrefours à trois sorties et 4,32 événements.

## Mesures comparées

[Script reproductible](../../tests/route_stats.gd), Godot 4.8, graines 1 à 1 000 générées deux fois par version. Le réseau ordinaire est comparé à conditions égales, sans supposer que le joueur obtient la corde. Le chemin secret fait l’objet de tests séparés. Les décomptes de chemins complets et de suites sont exacts. Les mesures de parcours simulent 100 traversées par graine et par version, en choisissant uniformément une sortie à chaque pas, sans simuler la survie. Chaque graine pèse autant.

| Sur 15 déplacements, départ et finale inclus | v1 | v2 |
| --- | ---: | ---: |
| Décisions avec au moins deux sorties | 8,48 | 10,60 |
| Dont décisions avec au moins deux catégories différentes | 6,48 | 7,23 |
| Sorties proposées par déplacement | 1,57 | 1,99 |
| Carrefours à trois sorties rencontrés, moyenne | 0 | 2,30 |
| Médiane des carrefours à trois sorties | 0 | 2 |
| Parcours avec au moins deux de ces carrefours | 0 % | 68,56 % |
| Plus longue série sans choix avant la finale, moyenne | 2,67 | 1,08 |
| Plus longue série possible avant la finale, maximum exact | 7 | 2 |
| Événements rencontrés | 4,50 | 4,27 |

Si tous les itinéraires complets d’une même graine pèsent autant, 87,77 % en moyenne contiennent au moins deux carrefours à trois sorties en v2. Cette pondération favorise les branches qui se ramifient beaucoup après le premier choix.

| Géographie ordinaire | v1 | v2 |
| --- | ---: | ---: |
| Signatures de connexions distinctes | 793 | 1 000 |
| Voies sans lieu commun entre départ et finale | 2 | 4 |
| Lieux intermédiaires par carte | 28 | 83,51 |
| Parmi eux, sorties simples / doubles / triples par carte | 13 / 15 / 0 | 40,04 / 34,88 / 8,60 |
| Lieux à entrées multiples par carte | 15 | 37,18 |
| Part des lieux intermédiaires à entrées multiples | 53,57 % | 44,52 % |
| Bifurcations permettant une jonction dès le pas suivant | 100 % | 76,87 % |
| Bifurcations imposant une telle jonction | 0 | 0 |
| Itinéraires complets par carte, moyenne | 683,29 | 14 767,25 |
| Minimum et maximum | 108 à 1 430 | 4 481 à 46 824 |
| Suites distinctes de trois catégories par fenêtre | 3,45 | 5,71 |
| Replis observés | 0 | 0 |

Les jonctions locales sont comptées du départ au rang 12 inclus. Une jonction est possible quand deux sorties ont au moins un successeur commun, imposée si tous les successeurs se réduisent au même lieu. Le nombre brut de jonctions augmente sur la carte plus vaste. Leur densité baisse. Les suites de catégories sont comptées sur les douze fenêtres de trois rangs entre 1 et 14, puis moyennées sur les fenêtres et les graines.

Largeurs moyennes des rangs 1 à 14, hors secret. La v1 présente deux lieux à chaque rang. En v2, on observe successivement 4 · 7 · 5,252 · 7 · 5 · 7 · 5,246 · 7 · 5,247 · 6,652 · 5,172 · 7 · 5,257 · 6,683.
