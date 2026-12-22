# Récompenses spéciales et équilibrage · 3a.5

**Conception du 22 décembre 2026.** Le joueur valide les six orientations et précise les récompenses d’élite et la Spécialisation. Le développement reste à lancer. La [version jouable 3a.4](REWARDS.md) paie seulement l’or des élites et clôt le test après le boss en enregistrant son fragment.

## 3a.5a · Récompenses du premier monde

### 1. Élite

Chaque victoire donne 20 à 30 PO et une chance sur deux de recevoir un fragment. Deux décisions indépendantes suivent.

- **Carte** — en prendre une parmi trois distinctes ou passer. À 10 en Chance, chaque emplacement a 45 % de chances de proposer une commune, 50 % une rare et 5 % une légendaire. En salle ordinaire, ces taux restent de 75 %, 23 % et 2 %. Appliquer aux cartes le même transfert qu’en salle ordinaire par point de Chance au-dessus de 10, soit −0,90 point de commune, +0,75 de rare et +0,15 de légendaire. Inverser sous 10 et borner le transfert.
- **Relique** — présenter systématiquement **un seul artefact** avec son effet et deux actions, **Prendre** et **Laisser**. Il s’ajoute à l’artefact de départ. Aucune sélection entre plusieurs reliques, aucune relance. La répartition des raretés de cette relique reste à décider.

Accepter les deux gains, un seul ou aucun conserve l’or et le résultat du tirage de fragment. Il n’existe qu’une catégorie d’élites. Conserver le traitement des anciennes salles de mini-boss pour les reprises historiques.

### 2. Boss et Spécialisation

Après la victoire, rétablir tous les PV et garantir 50 à 75 PO ainsi que le fragment du boss. Présenter ensuite trois propositions distinctes. En retenir une seule. Chaque emplacement tire indépendamment sa famille et sa qualité. Les quatre compositions sont possibles, de zéro à trois reliques. Une même relique ou une même caractéristique ne peut apparaître deux fois, même avec un bonus différent. La caractéristique est imposée et visible avant le choix.

**Dès la fin du monde 1**, puis à la fin du monde 2 si le personnage est toujours éligible, proposer **Spécialisation** en quatrième option. Consulter les voies et revenir conserve les trois propositions. Confirmer une voie remplace le choix parmi les trois et conserve les gains garantis. La voie est facultative, unique et définitive pour l’incarnation. Masquer l’option si une voie est déjà acquise, y compris par événement.

La disponibilité en cours de partie est décidée. La [feuille de route](ROADMAP.md) situe encore le développement complet des voies au lot 4. Prévoir le retour aux offres et l’état de la voie dès 3a.5a. Préciser le périmètre jouable des voies avant production pour éviter de proposer une option sans effet.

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

**5 communes, 5 rares, 2 légendaires.** Le choix de chaque modèle reste ouvert. Garder à part les objets de départ, les exclusivités événementielles et les reliques maudites. Voir [les modèles déjà conçus](#reliques-déjà-conçues).

Avant de figer le catalogue, décider de la place des effets conditionnels, des poids de la relique d’élite, du traitement d’une relique déjà portée et de la solution en cas de rareté épuisée. Par exemple, trois tirages légendaires ne peuvent fournir trois reliques différentes avec seulement deux modèles.

### 5. Fragments, sauvegarde et essai de la récompense

- Un seul jet par victoire ordinaire (30 %) ou d’élite (50 %), un fragment au maximum. Choisir la source uniformément parmi les combattants initiaux vaincus, doublons compris. Exclure les invocations. Une victoire événementielle ou de boss donne sa source garantie sans jet supplémentaire.
- Conserver le lieu et la source. L’inventaire et les pouvoirs des fragments relèvent de 3b.
- Figer les offres et enregistrer les décisions déjà prises. Tester sauvegarde avant et après chaque acceptation ou refus, consultation du deck ou des voies, double clic et rechargement. Aucun nouveau tirage ni second paiement. Conserver les offres des anciennes sauvegardes.
- Permettre un combat d’essai facultatif après le boss pour éprouver le gain. La traversée des mondes relève du lot 5.

## 6. 3a.5b · Mesurer avant de régler

Conserver les règles de combat pendant 3a.5a. Les reliques obtenues en route peuvent modifier les chances d’arriver en haut et de vaincre le boss. Rejouer ensuite les 2 700 parcours du [protocole](SIMULATION.md) avec la Cloche fendue, les graines 1 à 300, les trois profils et les trois classes. Conserver les erreurs et prises de risque du pilote. Confronter les résultats aux parties humaines avant de modifier les valeurs.

| Repère du profil intermédiaire, après environ dix parties | Référence 3a.4 | Cible indicative |
| --- | ---: | ---: |
| Atteindre le rang 8, par départ | 895/900 · 99,4 % | 90 % |
| Atteindre le boss, par départ | 817/900 · 90,8 % | 75 % |
| Battre le boss, parmi les arrivées | 433/817 · 53,0 % | 53 % |
| Finir le monde, par départ | 433/900 · 48,1 % | 40 %, de 35 à 45 % par classe |

Sur [ces 900 départs](PROGRESS.md#simulation-intermédiaire), le Pilleur gagne 104/300 (34,7 %), le Mage 151/300 (50,3 %) et le Guerrier 178/300 (59,3 %). Parmi les arrivées, l’Abbé est vaincu 173/245 fois (70,6 %), le Grand Sonneur 148/304 (48,7 %) et la Veuve 112/268 (41,8 %). Examiner d’abord les pertes avant le sommet et l’écart de l’Abbé. Aucun renforcement général des boss n’est décidé.

## Reliques déjà conçues

Les [fiches du Pilleur](PILLEUR.md#reliques-et-rencontres-futures) et les [annexes sur les Malédictions](Veille-2b4-bis-v3.md#reliques-maudites--sept-modèles-retenus) décrivent **19 modèles futurs**. Leurs valeurs sont à tester. Aucune place parmi les douze n’est encore attribuée.

### Fortune et Malédictions

Le premier modèle fonctionne avec les trois classes sans exiger de carte particulière. Les cinq suivants récompensent la présence de Malédictions dans le deck. Ils ne sont pas eux-mêmes maudits et peuvent rester sans effet toute une partie.

| Modèle | Rareté envisagée | Effet conçu |
| --- | --- | --- |
| Le trésor des rois morts | Légendaire | +1 DEX et +1 CHC par tranche complète de 100 PO détenues, sans plafond, même hors combat. Passer de 300 à 299 PO ramène chaque bonus de +3 à +2. |
| Chapelet brisé | Commune | La première neutralisation jouable de Malédiction de chaque combat est gratuite. |
| Encens noir | Rare | Gagner 4 d’armure à chaque pioche d’une Malédiction. |
| Évangile interdit | Rare | Au début du combat, gagner +1 INT par Malédiction dans le deck. |
| Couronne du damné | Légendaire | Au début du combat, gagner +1 FOR et +1 CHC par Malédiction dans le deck. |
| Reliquaire des pécheurs | Légendaire | Annuler le malus de la première Malédiction piochée du combat, l’épuiser puis piocher une carte. |

### Cadavres

Ces six modèles concernent le Pilleur de tombes et, à terme, le Mage spécialisé Nécromancien. Les autres personnages n’ont pas accès à cette ressource.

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

### Objets déjà jouables, hors des douze

| Relique d’événement | Obtention | Effet actuel |
| --- | --- | --- |
| Éclat de bronze | Vaincre le Sonneur noyé | +8 dégâts sur le premier impact de la troisième attaque jouée du combat, sur une seule cible. |
| Sceau des oubliés | Vaincre le Frère sans visage | Piocher deux cartes de plus au début du tour 2. |
| Serment brisé | Vaincre le Dernier fidèle | Réduire de 6 la première perte de PV après protections de chaque combat, hors sacrifice volontaire. Le reliquat éventuel est perdu. |
| La dernière flamme | Apaiser ou vaincre le Dernier fidèle | À la première victoire de chaque monde terminée en vie strictement sous 25 % des PV maximum, récupérer jusqu’à 15 PV. La victoire d’acquisition compte. |

Voir [les trois victoires](Veille-3a3b.md), [les deux issues du Dernier fidèle](BESTIAIRE.md#dernier-fidèle) et [les trois artefacts de départ](../../data/start.json). Les objets funéraires maudits de la fiche du Pilleur sont des cartes d’événement et restent en dehors du décompte.
