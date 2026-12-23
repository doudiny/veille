# Récompenses spéciales et équilibrage · 3a.5

**Lot 3a.5a validé et intégré sur `main` le 23 décembre 2026.** Les nouvelles aventures de test ouvrent les [écrans de butin](../../src/special_reward_view.gd). Les parties déjà commencées gardent leurs règles. La [version de départ 3a.4](REWARDS.md) paie seulement l’or des élites et clôt le test après le boss en enregistrant son fragment. Les réglages de 3a.5b restent hors périmètre.

## 3a.5a · Récompenses du premier monde

### 1. Élite

Chaque victoire donne 20 à 30 PO et une chance sur deux de recevoir un fragment. Deux décisions indépendantes suivent.

- **Carte** — en prendre une parmi trois distinctes ou passer. À 10 en Chance, chaque emplacement a 45 % de chances de proposer une commune, 50 % une rare et 5 % une légendaire. En salle ordinaire, ces taux restent de 75 %, 23 % et 2 %. Appliquer aux cartes le même transfert qu’en salle ordinaire par point de Chance au-dessus de 10, soit −0,90 point de commune, +0,75 de rare et +0,15 de légendaire. Inverser sous 10 et borner le transfert.
- **Relique** — présenter systématiquement **un seul artefact** avec son effet et deux actions, **Prendre** et **Laisser**. Il s’ajoute à l’artefact de départ. Aucune sélection entre plusieurs reliques, aucune relance. À 10 en Chance, tirer 65 % de communes, 33 % de rares et 2 % de légendaires. Chaque point de Chance au-dessus de 10 déplace 1 point de commune vers les rares (+0,90) et les légendaires (+0,10). Inverser sous 10 et borner le transfert pour éviter tout poids négatif.

Accepter les deux gains, un seul ou aucun conserve l’or et le résultat du tirage de fragment. Il n’existe qu’une catégorie d’élites. Conserver le traitement des anciennes salles de mini-boss pour les reprises historiques. Présenter carte et relique ensemble, avec deux décisions modifiables, l’or actualisé et une confirmation unique. Accepter l’Obole du quêteur et passer les cartes de la même victoire rapporte immédiatement 4 PO. Les choix, les variations d’or et les paliers du Trésor ne changent jamais les offres déjà tirées.

### 2. Boss et Spécialisation

Après la victoire, rétablir tous les PV et garantir 50 à 75 PO ainsi que le fragment du boss. Présenter ensuite trois propositions distinctes. En retenir une seule. Chaque emplacement tire indépendamment sa famille et sa qualité. Les quatre compositions sont possibles, de zéro à trois reliques. Une même relique ou une même caractéristique ne peut apparaître deux fois, même avec un bonus différent. La caractéristique est imposée et visible avant le choix.

**Dès la fin du monde 1**, puis à la fin du monde 2 si le personnage est toujours éligible, proposer **Spécialisation** en quatrième option. Consulter les voies et revenir conserve les trois propositions. Confirmer une voie remplace le choix parmi les trois et conserve les gains garantis. La voie est facultative, unique et définitive pour l’incarnation. Masquer l’option si une voie est déjà acquise, y compris par événement.

**Calendrier validé, option A.** En 3a.5a, afficher seulement les trois propositions jouables. Le lot 4 ajoutera la quatrième option avec les voies complètes, accessible dès la fin du premier monde. Aucun bouton de spécialisation inactif.

### 3. Effet de la Chance sur les offres de boss

Probabilités **par emplacement**, avant résolution des doublons. Les variations sont en points de pourcentage.

| Proposition | À 10 en Chance | Par point de Chance supplémentaire | Exemple à 12 |
| --- | ---: | ---: | ---: |
| Caractéristique +2 | 45 % | −0,25 | 44,5 % |
| Caractéristique +3 | 5 % | +0,25 | 5,5 % |
| Relique commune | 15 % | −0,50 | 14 % |
| Relique rare | 34 % | +0,45 | 34,9 % |
| Relique légendaire | 1 % | +0,05 | 1,1 % |

Inverser les transferts sous 10. Les borner séparément pour conserver des poids positifs ou nuls et 50 % par famille. Afficher l’évolution des valeurs, les seuils franchis et les cartes affectées avant validation.

### 4. Douze reliques pour les trois classes

**Déclenchement passif.** Une fois la relique acceptée, son effet s’applique automatiquement dès que ses conditions sont remplies. Le joueur n’a pas à l’activer en combat. Voir le [journal des décisions](DECISIONS.md#reliques-passives--22-décembre-2026).

**5 communes, 5 rares, 2 légendaires.** Les douze modèles sont validés pour les trois classes. Le [catalogue jouable](../../data/relics.json) associe chaque modèle à un identifiant stable. Pour qu’une offre unique d’élite soit utile aux trois classes, garder les synergies de Malédictions et les effets liés aux cadavres dans des catalogues dédiés. Les artefacts de départ, les exclusivités événementielles et les reliques maudites restent à part.

| Rareté | Répartition retenue | Modèles validés |
| --- | --- | ---: |
| Commune | Attaque, défense, pioche, soins, économie | 5 |
| Rare | Attaque, défense, pioche, soins, énergie | 5 |
| Légendaire | Économie (Trésor), énergie (Balancier) | 2 |

**Unicité.** Aucune limite de collection, un exemplaire par modèle pour l’incarnation. Exclure les reliques déjà possédées et celles déjà proposées dans la même offre. Une relique refusée reste disponible dans les offres ultérieures.

**Réserve par rareté.** Si un rang n’a plus de modèle admissible, conserver l’offre de relique. Pour une légendaire, essayer rare puis commune. Pour une rare, essayer commune puis légendaire. Pour une commune, essayer rare puis légendaire. Aucun nouveau jet de rareté. L’extension prévue du catalogue rend l’épuisement total irréaliste en jeu. À titre défensif uniquement, si aucun modèle n’est disponible dans aucun rang, donner 30 PO supplémentaires pour l’élite ou proposer une caractéristique distincte pour l’emplacement de boss. Ne pas construire de mécanique de progression autour de ce cas.

#### Communes validées

Le 22 décembre 2026, le joueur valide ces cinq effets pour les trois classes. Ils sont disponibles dans les nouvelles aventures de test.

| N° | Relique | Effet validé | Cas de contrôle |
| --- | --- | --- | --- |
| C01 | **Clou de cercueil** · attaque | La première attaque contre chaque ennemi présent au début du combat inflige **2 dégâts supplémentaires** sur son premier impact. Exclure les invocations. | Une attaque de zone peut appliquer le bonus à chaque cible initiale encore éligible. Une frappe multiple ne l’applique qu’une fois par cible. |
| C02 | **Boucle du portier** · défense | Le premier gain de blocage de chaque combat donne **3 de blocage supplémentaires**. | Un premier gain de 6 devient 9. Le deuxième gain de 6 reste à 6. |
| C03 | **Signet du copiste** · pioche | Au premier remélange de la défausse pour reformer la pioche de chaque combat, **piocher 1 carte supplémentaire**. | Le mélange initial ne déclenche rien. Les remélanges suivants non plus. |
| C04 | **Pain du pèlerin** · soins | Au début de chaque combat, à **50 % des PV maximum ou moins**, récupérer **3 PV**. | Avec 60 PV maximum, passer de 30 à 33 PV. À 31 PV, aucun soin. |
| C05 | **Obole du quêteur** · économie | Refuser les trois cartes proposées après une victoire rapporte **4 PO**. Inclure les combats ordinaires, les élites et les victoires événementielles avec cette offre. | Prendre une carte ou refuser seulement la relique ne rapporte aucun bonus. Passer à 96 PO donne 100 PO et active le premier palier du Trésor. |

Vérifier les reprises avant et après chaque déclenchement, en particulier la liste des cibles déjà touchées et le paiement unique de l’Obole. Mesurer en 3a.5b l’effet du Pain du pèlerin sur les arrivées au sommet et les victoires. Tester aussi les 4 PO de l’Obole reçue sur cette même victoire, quels que soient l’ordre des choix et les changements avant confirmation.

#### Rares validées

Le 22 décembre 2026, le joueur valide les cinq rares ci-dessous, dont le Calice de l’hospice en option A. Elles se déclenchent automatiquement. Leur impact sur les parcours sera mesuré en 3a.5b.

| N° | Relique | Effet validé | Cas de contrôle |
| --- | --- | --- | --- |
| R01 | **Croc du limier** · attaque | Une fois par tour, la première attaque qui touche un ennemi à **50 % de ses PV maximum ou moins** lui inflige **4 dégâts supplémentaires**. Vérifier les PV au moment de l’impact. | Limiter ce bonus au premier impact et à une seule cible, même en cas de coups multiples ou d’attaque de zone. |
| R02 | **Gargouille de chevet** · défense | À la fin de chaque tour où le joueur n’a joué **aucune carte d’attaque**, gagner **5 de blocage**. | Passer son tour, utiliser des techniques, jouer des Pactes ou effectuer des actions utilitaires reste compatible. Une incantation offensive lancée lors d’un tour antérieur peut se résoudre sans désactiver la Gargouille. |
| R03 | **Missel raturé** · pioche | Si le joueur a joué **deux cartes ou moins** pendant son tour, piocher **1 carte supplémentaire** au début du tour suivant. | Zéro, une ou deux cartes donnent le bonus une seule fois. Trois cartes l’annulent. Compter une incantation à son lancement. Aucun bonus au premier tour. |
| R04 | **Calice de l’hospice** · soins | Au début de chaque combat contre **une élite ou un boss**, récupérer **5 PV** dans la limite des PV maximum. | À 58 PV sur 60, remonter à 60. Aucun soin en combat ordinaire ni à la victoire. |
| R05 | **Sablier des vêpres** · énergie | Conserver **jusqu’à 1 énergie inutilisée** pour le tour suivant. Le report ne se cumule pas et disparaît en fin de combat. | Avec 3 énergies de base et sans autre bonus, finir à 0 donne 3 au tour suivant. Finir à 1, 2 ou 3 donne 4. |

**Cas de régression.** Avec la Gargouille, le Missel et le Sablier, passer sans jouer avec 1 énergie restante doit donner 5 de blocage avant les ennemis puis, si le combat continue, une carte et une énergie de plus au tour suivant. Vérifier la reprise de part et d’autre de ce changement de tour, sans double gain. Contrôler aussi le cumul du Calice et du Pain du pèlerin. Évaluer toutes les conditions de soin sur les PV d’entrée avant d’appliquer les gains cumulés, plafonnés au maximum. Avec les deux reliques, un personnage entrant à 28/60 contre une élite passe à 36/60, dans les deux ordres d’acquisition.

#### Légendaires validées

| N° | Relique | Effet validé | Cas de contrôle |
| --- | --- | --- | --- |
| L01 | **Le Trésor des rois morts** · économie | +1 DEX et +1 CHC par tranche complète de 100 PO détenues, sans plafond, même hors combat. | Dépenser 1 PO pour passer de 300 à 299 PO ramène chaque bonus de +3 à +2. |
| L02 | **Le Balancier du beffroi** · énergie | Gagner automatiquement **1 énergie supplémentaire au début de chaque tour pair** du joueur. Chaque combat recommence au tour 1. | Avec 3 énergies de base et sans autre effet, les tours 1 à 6 donnent 3, 4, 3, 4, 3, 4. Reprendre au tour 2 conserve le tour et l’énergie disponible sans réappliquer le bonus. |

**Cumul avec le Sablier des vêpres.** Si le joueur termine le tour 1 avec au moins 1 énergie inutilisée, il commence le tour 2 avec 5 énergies en l’absence d’autres effets. Les 3 énergies de base s’ajoutent à celle du Sablier et à celle du Balancier. Un nouveau combat commence à 3, sans report.

### 5. Fragments, sauvegarde et essai de la récompense

- Un seul jet par victoire ordinaire (30 %) ou d’élite (50 %), un fragment au maximum. Choisir la source uniformément parmi les combattants initiaux vaincus, doublons compris. Exclure les invocations. Une victoire événementielle ou de boss donne sa source garantie sans jet supplémentaire.
- Conserver le lieu et la source. L’inventaire et les pouvoirs des fragments relèvent de 3b.
- Figer les offres et enregistrer les décisions déjà prises. Tester sauvegarde avant et après chaque acceptation ou refus, consultation du deck ou des voies, double clic et rechargement. Aucun nouveau tirage ni second paiement. Conserver les offres des anciennes sauvegardes.
- Permettre un combat d’essai facultatif après le boss pour éprouver le gain. La traversée des mondes relève du lot 5.

## 6. 3a.5b · Mesurer avant de régler

**3a.5b.1 · Diagnostic validé le 23 décembre 2026.** Garder les règles, les valeurs, les rencontres et le comportement du pilote. Les [cinq décisions](DECISIONS.md#diagnostic-3a5b1-et-suite-de-labbaye--23-décembre-2026) portent sur les deux campagnes suivantes.

| Série | Conditions communes | Seule différence de règles |
| --- | --- | --- |
| Témoin 3a.4 | Carte v6, Cloche fendue, graines 1 à 300, trois profils et trois classes | Récompenses historiques |
| Série 3a.5a | Mêmes 2 700 départs, appariés par graine, classe et profil | Nouvelles récompenses, dont les artefacts et les trois propositions du boss |

Le pilote prend l’artefact gratuit d’élite et conserve sa politique habituelle pour choisir une carte ou passer. Il bénéficie des effets passifs sans optimiser artificiellement ses refus ou ses trajets. Après la victoire, un choix reproductible clôt la partie. Aucun combat d’essai ne contribue aux mesures.

Compter les départs, l’entrée au rang 8, l’arrivée au sommet, la victoire par départ et parmi les arrivées, les pertes par rang et type de combat. Séparer les arrêts techniques des défaites. Mesurer les acquisitions et les contributions des artefacts, dont les soins, les dégâts et l’énergie. Distinguer un bonus brut d’une ressource réellement utilisée et un gain après victoire d’un gain utile en route. Comparer les écarts appariés. Les deux campagnes mesurent l’ensemble des nouvelles récompenses. L’association entre un artefact donné et une victoire ne suffit pas à lui attribuer la victoire.

[Résultats de 3a.5b.1 validés sur main](DIAGNOSTIC-3a5b1.md) · [Commandes de reproduction](SIMULATION.md#campagnes-appariées-3a5b1)

**3a.5b.2a · Distribution validée.** Appliquer uniquement la [courbe des rencontres](EXPLORATION.md#courbe-des-rencontres-3a5b2a). Conserver les [observations humaines](SIMULATION.md#grille-anonyme-pour-les-parties-humaines) pour les décisions suivantes. Les résultats du pilote seuls restent exploratoires. Ne pas changer ses critères pour atteindre la cible.

| Repère du profil intermédiaire, après environ dix parties | Référence 3a.4 | Cible indicative |
| --- | ---: | ---: |
| Atteindre le rang 8, par départ | 895/900 · 99,4 % | 90 % |
| Atteindre le boss, par départ | 817/900 · 90,8 % | 75 % |
| Battre le boss, parmi les arrivées | 433/817 · 53,0 % | 53 % |
| Finir le monde, par départ | 433/900 · 48,1 % | 40 %, de 35 à 45 % par classe |

Sur [ces 900 départs](PROGRESS.md#simulation-intermédiaire), le Pilleur gagne 104/300 (34,7 %), le Reliquaire 151/300 (50,3 %) et le Guerrier 178/300 (59,3 %). Parmi les arrivées, l’Abbé est vaincu 173/245 fois (70,6 %), le Grand Sonneur 148/304 (48,7 %) et la Veuve 112/268 (41,8 %). Examiner d’abord les pertes avant le sommet et l’écart de l’Abbé. Aucun renforcement général des boss n’est décidé.

## Reliques déjà conçues

Les [fiches du Pilleur](PILLEUR.md#reliques-et-rencontres-futures), les [annexes sur les Malédictions](Veille-2b4-bis-v3.md#reliques-maudites--sept-modèles-retenus) et les [règles de la forge](ROADMAP.md#cartes-déjà-améliorées--propositions-à-tester) décrivent les **20 modèles antérieurs**. Les [cinq communes validées](#communes-validées), les [cinq rares validées](#rares-validées) et le [Balancier du beffroi](#légendaires-validées) portent le total à 31 concepts, dont les douze modèles du lot. Le Trésor est déjà compté parmi les vingt. Les quatre objets funéraires maudits sont des cartes d’événement. Les quatre reliques événementielles déjà jouables sont recensées séparément.

### Reliques universelles

Parmi ces deux concepts antérieurs à 3a.5, le Trésor occupe la première place légendaire. Le Marteau reste lié aux améliorations de la forge et ne figure pas parmi les cinq rares retenues.

| Modèle | Rareté envisagée | Effet conçu |
| --- | --- | --- |
| Le Trésor des rois morts | Légendaire | +1 DEX et +1 CHC par tranche complète de 100 PO détenues, sans plafond, même hors combat. Passer de 300 à 299 PO ramène chaque bonus de +3 à +2. |
| Marteau des trois serments | Rare | Améliorer automatiquement les trois prochaines cartes permanentes éligibles ajoutées au deck, y compris par achat ou événement. |

Pour le Marteau, une carte refusée, temporaire, déjà améliorée, sans évolution ou de type Souvenir ne consomme aucune charge. Si une carte offre plusieurs branches, le joueur choisit lors de l’acquisition. Préserver les évolutions exclusives d’événement et les tarifs du forgeron. Enregistrer ensemble l’exemplaire, la branche et la charge consommée.

### Synergies avec les Malédictions

Ces cinq reliques ne sont pas elles-mêmes maudites. Elles récompensent la présence de Malédictions dans le deck.

| Modèle | Rareté envisagée | Effet conçu |
| --- | --- | --- |
| Chapelet brisé | Commune | La première neutralisation jouable de Malédiction de chaque combat est gratuite. |
| Encens noir | Rare | Gagner 4 d’armure à chaque pioche d’une Malédiction. |
| Évangile interdit | Rare | Au début du combat, gagner +1 INT par Malédiction dans le deck. |
| Couronne du damné | Légendaire | Au début du combat, gagner +1 FOR et +1 CHC par Malédiction dans le deck. |
| Reliquaire des pécheurs | Légendaire | Annuler le malus de la première Malédiction piochée du combat, l’épuiser puis piocher une carte. |

### Cadavres

Ces six modèles concernent le Pilleur de tombes et, à terme, le Reliquaire spécialisé Nécromancien. Les autres personnages n’ont pas accès à cette ressource.

| Modèle | Rareté envisagée | Effet conçu |
| --- | --- | --- |
| Dent en or | Commune | Gagner 10 PO à la première consommation d’un cadavre du combat. |
| Pelle du Fossoyeur | Rare | L’action Fouiller coûte 0 énergie. |
| Aiguille du croque-mort | Rare | À la première consommation d’un cadavre de chaque tour, gagner +1 DEX jusqu’à la fin du combat. |
| Sac mortuaire | Rare | Emporter jusqu’à deux cadavres au combat suivant. |
| Cloche des disparus | Légendaire | Récupérer un cadavre à la première consommation de chaque tour. |
| Crâne du saint | Légendaire | Récupérer 4 PV après cinq cadavres consommés, une fois par combat. |

### Reliques maudites

Ces sept modèles comportent une contrepartie. Leurs raretés restent à définir. Les garder hors des douze.

| Modèle | Bénéfice et prix |
| --- | --- |
| Soif de sang | +4 FOR en combat. Perdre 2 PV à la fin de chaque tour du joueur sans élimination. |
| Le Prix du savoir | +5 INT en combat. Perdre 1 PV par incantation résolue, quel que soit le nombre de cibles. |
| La Pièce maudite | Un D20 au début de chaque combat. Sur 1 à 10, perdre 10 PO. Sur 11 à 20, gagner 12 PO. |
| Le Sixième Doigt | +3 DEX et −4 CHA tant que la relique est portée. |
| Le Cœur pétrifié | +5 VIT tant que la relique est portée. Soins reçus divisés par deux. |
| La Couronne sans roi | +1 énergie par tour. Créer une Malédiction temporaire au début de chaque combat. Elle disparaît à sa fin. |
| Les Chaînes du bourreau | +6 dégâts à la première attaque de chaque tour. Piocher une carte de moins par tour. |

### Autres règles liées aux reliques

- Le [Reliquaire](MAGE.md) dispose de trois emplacements d’incantation. Des reliques pourront en ajouter. Aucun modèle nommé ni valeur à ajouter au décompte.
- Le [Reliquaire des condamnés](Veille-2b4-bis-v3.md#annexe-58--le-reliquaire-des-condamnés) propose notamment une légendaire aléatoire contre deux Malédictions permanentes. La purification de certaines reliques maudites par [l’Exorciste](Veille-2b4-bis-v3.md#annexe-59--exorciste) reste une piste à décider au cas par cas.
- Les salles ordinaires n’accordent aucune relique de combat. Les élites ont remplacé les mini-boss. Les offres des élites et des boss sont sans relance. L’effet de la Chance sur la qualité des reliques de boss est défini plus haut. Sa formule pour les élites reste ouverte.

### Objets déjà jouables, hors des douze

| Relique d’événement | Obtention | Effet actuel |
| --- | --- | --- |
| Éclat de bronze | Vaincre le Sonneur noyé | +8 dégâts sur le premier impact de la troisième attaque jouée du combat, sur une seule cible. |
| Sceau des oubliés | Vaincre le Frère sans visage | Piocher deux cartes de plus au début du tour 2. |
| Serment brisé | Vaincre le Dernier fidèle | Réduire de 6 la première perte de PV après protections de chaque combat, hors sacrifice volontaire. Le reliquat éventuel est perdu. |
| La dernière flamme | Apaiser ou vaincre le Dernier fidèle | À la première victoire de chaque monde terminée en vie strictement sous 25 % des PV maximum, récupérer jusqu’à 15 PV. La victoire d’acquisition compte. |

Voir [les trois victoires](Veille-3a3b.md), [les deux issues du Dernier fidèle](BESTIAIRE.md#dernier-fidèle) et [les trois artefacts de départ](../../data/start.json). Les objets funéraires maudits de la fiche du Pilleur sont des cartes d’événement et restent en dehors du décompte.
