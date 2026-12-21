# Veille · Le Pilleur de tombes

« Ah, un collègue. Nous travaillons généralement dans des directions opposées. » — Le Fossoyeur

Cette classe remplace le Voleur. La [conception v2](PILLEUR-v2.md) prévaut sur les anciennes propositions. Le départ du [duel 2b.6](Veille-2b6.md) est aussi jouable en [groupe](Veille-2b7.md) et dans [l’abbaye de test](EXPLORATION.md). Les offres de cartes utilisent encore les modèles de départ. Le [catalogue général, les voies](INVENTAIRE.md#pilleur-de-tombes) et les améliorations de forge restent à développer.

## Duel 2b.6

Identifiant stable `rogue`. Base avant tirage et peuple de 8 FOR, 14 DEX, 8 VIT, 8 INT, 12 CHC (Chance), 10 CHA (Charisme). Réutiliser les valeurs effectives et les arrondis du moteur. Ne pas modifier le générateur. Le Poison reste disponible dans le moteur et sort du catalogue du Pilleur pour l’instant.

| Copies | Carte | Énergie | Effet | Forge future |
|---:|---|---:|---|---|
| 4 | Coup précis | 1 | 2 + 30 % DEX dégâts. Critique de base 20 %. | Base 4 |
| 3 | Dérobade | 1 | 2 + 30 % DEX armure. | 3 + 40 % DEX |
| 1 | Mort ou vif | 1 | Applique Contrat puis inflige 5 dégâts. | 8 dégâts |
| 1 | Feinte | 0 | Pioche 1. La prochaine attaque ce tour gagne 3 dégâts avant critique. Les Feintes se cumulent. | Bonus 5 |
| 1 | Carte du peuple | Selon modèle | Même exemplaire de départ que pour les autres classes du même peuple, avec son propre identifiant d’instance. | Selon modèle |

Seules les attaques qui l’indiquent peuvent critiquer. Au-dessus de 10 CHC, ajouter 7 points de pourcentage par point. En dessous, retirer 1 point par point manquant. Borner à 0–100 % après les bonus. Multiplicateur ×2 par défaut.

| Peuple | Passif | Règle |
|---|---|---|
| Humain | Négociateur | −15 % chez le marchand, hors forge. Afficher la dépendance tant que le marchand manque. |
| Elfe | Œil du prédateur | +10 points de critique aux seules cartes éligibles, carte de peuple comprise. |
| Nain | Chercheur d’or | +5 PO par Contrat honoré. |
| Orc | Brutalité inattendue | Les critiques utilisent ×2,5 au lieu de ×2. |
| Gobelin | Opportuniste | +40 PO une fois à la création de l’incarnation. |

### Contrat et or

Contrat est un statut négatif. Un par cible, plusieurs cibles possibles. Posé au tour 1, il reste actif jusqu’à la fin de la phase ennemie du tour 2 inclus et expire avant les effets du tour 3. Renouvelé au tour 2, il expire à la transition vers le tour 4. Renouveler réinitialise le délai sans cumuler les primes ni déclencher l’expiration.

Une mort sous Contrat rapporte 10 PO et 1 énergie, quelle qu’en soit la cause. Payer une fois avant de clôturer le duel, même sur le dernier ennemi. L’énergie inutilisée disparaît. Si la mort intervient pendant la phase ennemie et que le combat continue, reporter l’énergie après le renouvellement suivant. Un ennemi invoqué accepte le statut et ses interactions, mais sa mort ne verse aucune prime et ne compte pas comme Contrat honoré. L’or appartient à l’incarnation. Aucun transfert de fortune entre incarnations.

### Références techniques du duel

Le [deck de révision 4](../../data/decks/prototype_v4.json) porte la clé `prototype.rogue`. Les [quatre modèles](../../data/cards/prototype_v4.json) ont pour identifiants `rogue.precise`, `rogue.dodge`, `rogue.bounty` et `rogue.feint`. La carte de peuple réutilise le modèle de révision 2. Les exemplaires gardent chacun leur numéro.

Le solde initial provisoire est de 0 PO avant passif. La sauvegarde de profil reste en v2. Le combat conserve la bourse, les primes reçues, le crédit d’énergie et le bonus de Feinte. La chronique conserve les montants du bilan par incarnation. Les anciens duels gardent leurs données historiques. Une revanche repart du montant initial.

En [combat multiple](COMBAT.md), les Contrats restent indépendants et couvrent toute la seconde phase ennemie. Les primes d’une vague se cumulent avant la victoire. Le [test métier](../../tests/rogue_checks.gd) couvre notamment les invocations et le relais entre cibles en simulation. Le [parcours en fenêtre](../../tests/rogue_visuals.gd) conserve le Guetteur seul. Voir les [graines d’essai](../../README.md#essayer-le-pilleur-de-tombes). Le [Déterreur B](../../veille_visuals/rogue/rogue.gd) représente les cinq peuples. Les huit animations suivent les événements déjà résolus par le moteur.

## Après 2b.6 · Règles transversales

- Avarice utilise l’or disponible à la résolution, par tranches entières, sans plafond. Recalculer après chaque transaction.
- Mise X prélève X PO à la confirmation. Si le solde est insuffisant, bloquer avant paiement sauf [gratuité ou sacrifice accepté](#arbitrages-du-lot-2c2e). Le versement annoncé inclut la mise. Payer 10 et recevoir 25 donne +15 net. Une relance ne paie ni ne prélève deux fois. Une dépense réellement payée puis remboursée déclenche une seule fois le gain de 1 DEX de Bourse percée. Une gratuité ne le déclenche pas.
- D20 de combat distinct des critiques. Valeurs de travail issues du prototype pour les tranches de CHC 0–5, 6–11, 12–15, 16–19, 20–23, 24 et plus, respectivement −1, 0, +1, +2, +3, +4. Borner le résultat à 1–20. Parité sur face naturelle. Afficher les probabilités sans consommer de tirage.
- Les cadavres sont réservés au Pilleur et au Nécromancien. Une mort ennemie ordinaire en laisse un. Plusieurs uniquement si la créature le justifie, par exemple un assemblage de corps. Les invocations n’en laissent aucun. Réserve sans plafond, conservée entre les tours et vidée en fin de combat sauf Sac mortuaire. À réserve vide, Fouiller coûte 1 énergie une fois par tour, même face à un boss. Cette action ne joue aucune carte et ne provoque aucune Malédiction. L’afficher au Pilleur lorsqu’il possède une carte de consommation ou le passif du Profanateur.
- Le Poison reste hors des récompenses de classe. Les Malédictions restent accessibles aux autres classes. Une expertise du Pilleur peut ouvrir une option d’événement pour une serrure, un tombeau ou une estimation. Le jeu normal du Pilleur n’entraîne pas de Malédiction automatique.
- À conditions et version identiques, une même graine reproduit routes et offres par emplacement. Aucune pondération selon les synergies du deck. Séparer les tirages de combat, de pioche et de récompense pour qu’un tour supplémentaire ne modifie pas le futur butin. Conserver les paramètres d’éligibilité du partage. Statistiques distinctes et aucun déblocage permanent en partie personnalisée, y compris pour le Fossoyeur.

## Récompenses générales

Les coûts sont en énergie. La forge indique uniquement ce qui change. Les Pactes épuisent l’exemplaire et persistent pour le combat. Les montants et améliorations restent à équilibrer.

### 16 communes

| Carte | Énergie | Effet | Forge |
|---|---:|---|---|
| Mise à prix | 0 | Applique Contrat. | Pioche 1 une fois par tour par exemplaire. |
| Exécuteur | 1 | 7 dégâts, doublés sous Contrat. | Base 9. |
| Lame dorée | 2 | 10 dégâts +1 par 20 PO. | Base 15. |
| Armure d’apparat | 1 | 4 armure +1 par 30 PO. | Base 7. |
| Pari sanglant | 1 | Mise 10. Inflige 10 dégâts. Reçois 25 PO si ce coup tue un ennemi non invoqué. | 14 dégâts. |
| Poudre aveuglante | 0 | Dépense 10 PO. Gagne 8 armure et pioche 1. | 12 armure. |
| Jet de fortune | 1 | 1D20 dégâts. | +3 dégâts. |
| Protection incertaine | 1 | 5 armure ou 13 sur D20 ≥ 11. | 7 ou 16. |
| Exhumation | 1 | Crée 2 cadavres. Épuisement. | Coût 0. |
| Bouclier de fortune | 1 | 6 armure. Consommation facultative de 1 cadavre pour +8. | Bonus 12. |
| Pointe d’argent | 1 | 2 + 25 % DEX dégâts. Critique de base 30 %. Pioche 1 sur critique. | À ajuster pour la formule DEX. |
| Pas de côté | 1 | 50 % DEX en armure. Pioche 1 si une attaque a déjà été jouée ce tour. | 70 %. |
| Pied-de-biche | 2 | Détruit 5 armure puis inflige 10 + FOR dégâts. | Détruit toute l’armure. |
| Coup bas | 1 | 3 + 25 % DEX dégâts. Si la cible a un statut négatif, applique Faiblesse 1 tour. | À ajuster pour la formule DEX. |
| Fouille rapide | 0 | Consomme 1 cadavre. Pioche 1 et gagne 1 énergie. | Pioche 2. |
| Menaces | 1 | Faiblesse 1 tour. À CHA ≥ 12, ajoute Vulnérabilité 1 tour. | Seuil 9. |

### 16 rares

| Carte | Énergie | Effet | Forge |
|---|---:|---|---|
| Le registre noir | 1 | Pacte. Par Contrat honoré, pioche 2 et gagne 5 armure. | 8 armure. |
| Le poids de l’or | 1 | Pacte. +1 FOR par 100 PO disponibles. | Par 75 PO. |
| Intérêts composés | 2 | Pacte unique. Mémorise 5 % de l’or à l’activation et verse cette somme à la victoire. | 8 %. |
| Bourse percée | 1 | Pacte. +1 DEX pour le combat par transaction payée, mises et relances incluses. | +2 armure également. |
| Danse des lames | 2 | 3 coups de 2 + 20 % DEX. Critique de base 15 % par coup. | 4 coups. |
| Réflexes surnaturels | 2 | Pacte. Le premier critique du tour donne 50 % DEX en armure. | Coût 1. |
| Assurance | 1 | Mise 15. Gagne 12 armure. Récupère 15 PO sans perte de PV avant le tour suivant ou la victoire. | 16 armure. |
| Mercenaire | 1 | Dépense 30 PO. 8 dégâts à tous aux trois prochaines fins de tour du joueur. Épuisement. | 11 dégâts. |
| Les poches du défunt | 0 | Consomme 1 cadavre. Gagne 10 à 30 PO et pioche 1. Épuisement. | 20 à 40 PO. |
| Derniers préparatifs | 1 | Choisis et consomme de 1 à 3 cadavres disponibles. Par cadavre, 4 armure et pioche 1. Injouable à réserve vide. | 6 armure. |
| Double ou rien | 1 | D20 de 1 à 10, 5 dégâts. De 11 à 20, 20 dégâts. | 8 ou 25. |
| Vol à la tire | 1 | 4 + 40 % DEX dégâts. Si la cible survit, gagne 15 PO. Épuisement. | 25 PO. |
| Mauvais payeur | 1 | Pacte. Chaque expiration de Contrat inflige 12 dégâts à la cible. | 18 dégâts. |
| Dette de sang | 0 | Pour la prochaine carte ce tour, utilise les PO disponibles et propose de sacrifier 1 PV par tranche entamée de 5 PO manquantes. | Par 10 PO. |
| Dos au mur | 2 | Pacte. Sous 30 % des PV maximum, +5 DEX et +5 CHC. Retirer les bonus dès que la condition cesse. | Seuil 40 %. |
| Contrefaçon | 1 | Copie une carte de la main hors Contrefaçon. Copie temporaire à −1 énergie, minimum 0, avec Épuisement. | Copie gratuite. |

### 5 légendaires

| Carte | Énergie | Effet | Forge |
|---|---:|---|---|
| Le dernier contrat | 2 | Pacte unique. Au début de chaque tour, applique Contrat à un ennemi aléatoire sans Contrat. +1 DEX par Contrat honoré. | +1 CHC également. |
| La grande arnaque | 1 | Dépenses gratuites ce tour. Les mises gagnantes ne versent que le bénéfice net. Épuisement. | Coût 0. |
| Danse macabre | 2 | Consomme tous les cadavres, minimum 1. Par cadavre, 5 + 30 % DEX dégâts à un ennemi aléatoire, critique de base 20 %. Épuisement. | Base 8. |
| Le dé du destin | 2 | Pacte unique. Lance deux D20 de combat et choisis le résultat. La relance payante remplace les deux dés. | Coût 1. |
| L’héritage du pendu | 0 | Une carte en main coûte 0 pour ce combat. Ajoute une Malédiction temporaire aléatoire à la défausse. Épuisement. | Choix parmi trois Malédictions. |

## Arbitrages du lot 2c.2e

Le joueur a validé la conception des 37 récompenses générales le 21 décembre 2026. Ces précisions complètent la v2. Les valeurs restent à éprouver en jeu.

### Or et sacrifices

**Dette de sang** (0 énergie) permet de compléter le paiement de la prochaine carte du tour avec des PV. Calculer la part en or en premier, puis afficher le sacrifice et demander confirmation avant tout débit. Prévenir du risque mortel sans interdire le choix. Avec 4 PO pour une dépense de 10 PO, le joueur peut payer 4 PO et 2 PV. **Bourse percée** (1 énergie) donne 1 DEX pour le combat par transaction réellement payée en or. Le paiement mixte déclenche le Pacte une fois, un paiement intégral en PV ne le déclenche pas.

**La grande arnaque** (1 énergie, Épuisement) rend les dépenses en PO gratuites ce tour. Une mise gagnante rapporte uniquement son bénéfice net. La gratuité ne déclenche aucun bonus de dépense.

| Carte et effet habituel | Pendant la gratuité |
|---|---|
| Pari sanglant · 1 énergie, mise de 10 PO, 10 dégâts, versement de 25 PO si le coup tue un ennemi non invoqué | +15 PO en cas de succès, sinon 0. La prime de Contrat reste indépendante. |
| Assurance · 1 énergie, mise de 15 PO, 12 armure, remboursement sans perte de PV avant le prochain tour ou la victoire | 12 armure, aucun remboursement. |
| Mercenaire · 1 énergie, 30 PO, 8 dégâts à tous aux trois prochaines fins de tour du joueur, Épuisement | Même effet sans les 30 PO. |
| Poudre aveuglante · 0 énergie, 10 PO, 8 armure et pioche 1 | Même effet sans les 10 PO. |

### Copies, cadavres et attaques

- **Contrefaçon** (1 énergie) conserve sa règle actuelle. Copier une carte de la main hors Contrefaçon. La copie temporaire coûte 1 énergie de moins, minimum 0, et s’épuise après utilisation. Ne pas ajouter d’exclusion pour les Malédictions ou les copies temporaires. Si les essais révèlent un problème, rediscuter le remplacement de cette carte avec le joueur.
- **Derniers préparatifs** (1 énergie) laisse choisir de 1 à 3 cadavres dans la limite de la réserve. Chaque corps donne 4 armure et fait piocher 1. À zéro, bloquer la carte. **Bouclier de fortune** (1 énergie) donne toujours 6 armure et permet de consommer 1 cadavre pour 8 armure supplémentaires.
- **Feinte** (0 énergie) fait piocher 1 et ajoute 3 dégâts avant critique à la prochaine attaque du tour. Le bonus cumulable touche le premier impact, ou chaque cible de la première vague d’une attaque de zone. **Danse macabre** (2 énergies, Épuisement) consomme tous les cadavres, minimum 1. Chaque corps inflige 5 + 30 % DEX à un ennemi aléatoire avec 20 % de critique de base. Seul le premier impact reçoit le bonus, même si les suivants changent de cible.

### Malédictions de combat

**L’héritage du pendu** (0 énergie, Épuisement) rend une carte en main gratuite pour ce combat. Il ajoute à la défausse une Malédiction tirée au hasard parmi les trois suivantes. Elle disparaît en fin de combat. Conserver le tirage à la reprise.

| Malédiction | Effet à la première pioche | Neutralisation |
|---|---|---|
| Membres engourdis | −2 DEX | 1 énergie |
| Mauvais présage | −2 Chance | 1 énergie |
| Cupidité maladive | Perte de 5 PO | Injouable |

### Périmètre et vérification

Prévoir [six motifs provisoires](ART_DIRECTION.md#motifs-du-pilleur), les simulations économiques et la recherche de boucles de pioche, de copies ou de gains d’or. Vérifier les coûts avant et après reprise, les anciens exemplaires et les offres provisoires déjà tirées. Les spécialisations, la relance payante du Flambeur, la forge, les reliques, les objets funéraires maudits et le transport de cadavres restent hors du lot.

## Spécialisations futures

Une voie par incarnation, acquise lors d’un événement ou à la place d’une autre récompense de boss de fin de monde. Les trois premières cartes de chaque tableau sont proposées immédiatement et acceptées ou refusées séparément. Le passif reste acquis. Pour les victoires donnant des cartes, choisir zéro ou une carte sur trois, sans relance. Deux offres générales. La troisième a 50 % de chances de provenir de la voie active, sinon du catalogue général. Les autres cartes de la voie deviennent éligibles. Confirmer si les trois offres initiales peuvent réapparaître. Les doublons de deck sont permis.

### Chasseur de primes · 10 cartes

Travail rémunéré applique gratuitement Contrat à un ennemi éligible aléatoire à l’ouverture du combat. Les quatre premières cartes sont communes, les quatre suivantes rares et les deux dernières légendaires.

| Carte | Énergie | Effet | Forge |
|---|---:|---|---|
| Mandat | 1 | Contrat et Vulnérabilité 1 tour. | Vulnérabilité 2 tours. |
| Traque | 1 | 5 + 30 % DEX dégâts. Si la cible survit sous Contrat, renouvelle-le et pioche 1. | Base 8. |
| Chasseur méthodique | 1 | 5 armure +4 par Contrat actif. | Bonus 6. |
| Ultimatum | 1 | 8 dégâts. Retire 1 tour au Contrat de la cible. À zéro, expiration immédiate. | 12 dégâts. |
| Prime exceptionnelle | 0 | Double la prochaine prime du combat, bonus accumulés inclus. Épuisement. Plusieurs exemplaires préparent des primes successives. | Triple. |
| Mort sans appel | 2 | 16 dégâts. Sous Contrat uniquement, critique de base 30 %. | 20 dégâts. |
| Clause pénale | 1 | Pacte. À chaque expiration, 6 armure et pioche 1. | 9 armure. |
| Négociation musclée | 2 | Sous Contrat, ajoute CHA PO à la prime avant les 8 + FOR dégâts. Trois augmentations maximum par cible et par combat. Expiration efface le montant. | Base 12. |
| Le grand nettoyage | 3 | Applique Contrat aux cibles éligibles puis inflige 12 + 50 % DEX à tous. Épuisement. | Coût 2. |
| Jusqu’à ce que mort s’ensuive | 2 | Pacte unique. Après les effets d’expiration, redonne un Contrat de deux tours à la cible encore vivante. | Ajoute Faiblesse 1 tour. |

Pour Prime exceptionnelle, multiplier aussi l’énergie et le bonus du Nain. Une prime de 10 PO augmentée de 10 PO et bonifiée de 5 PO vaut 50 PO et 2 énergies avec le doublement. À l’expiration, retirer d’abord le Contrat, résoudre les effets d’expiration et vérifier la survie avant toute réapplication. Préserver l’armure de Clause pénale après la transition de tour. Le prix de la trahison reste en réserve.

### Profanateur · 15 cartes

Toujours prévoyant donne 1 cadavre à l’ouverture. La première consommation du tour accorde 3 armure, même si plusieurs cadavres sont consommés ensemble. Quatre communes, six rares et cinq légendaires. Conserver la distribution des raretés indépendante du nombre de modèles.

| Carte | Énergie | Effet | Forge |
|---|---:|---|---|
| Fosse commune | 2 | 3 cadavres et 6 armure. | Coût 1. |
| Explosion cadavérique | 1 | Consomme 1 cadavre. Inflige 12 dégâts à tous. | 16 dégâts. |
| Linceul | 1 | Consomme 1 cadavre. 8 armure et Résistance 1 tour. | 12 armure. |
| Éclats d’ossements | 1 | 3 + 25 % DEX dégâts. Consomme éventuellement 1 cadavre pour répéter. | Base 5. |
| Récupération | 0 | Consomme 1 cadavre. Reprends une carte de la défausse en main. | −1 énergie ce tour sur la carte reprise. |
| Profanation | 1 | Consomme 1 cadavre. Obtiens un fragment ordinaire aléatoire. Épuisement. | Choix parmi 3. |
| Anatomie macabre | 2 | Pacte. +1 DEX par cadavre consommé, sans plafond, avant calcul des dégâts. | Coût 1. |
| Rituel impur | 1 | Pacte. À chaque pioche d’une Malédiction non neutralisée, gagne 1 cadavre et 4 armure. | +1 DEX également. |
| Autopsie | 1 | Consomme 1 cadavre. Choisis +3 FOR, DEX ou VIT pour le combat. Épuisement. | +5. |
| Les derniers effets personnels | 0 | Consomme 1 cadavre. Choisis 1 offre sur 3 parmi 15 PO, 1 énergie, 2 cartes piochées, 8 armure, 2 DEX de combat et 1 fragment ordinaire. Épuisement. | Choisis 2 sur 3. |
| La fosse sans fond | 2 | Pacte unique. 1 cadavre à chaque début de tour. Pioche 1 la première fois du tour qu’une consommation vide la réserve. | 2 cadavres. |
| L’ossuaire | 3 | Consomme tous les cadavres. Par cadavre, 7 dégâts à tous et 4 armure. Épuisement. | 9 dégâts et 5 armure. |
| Marché avec les défunts | 2 | Pacte unique. Consomme éventuellement 1 cadavre pour annuler un déclenchement négatif de Malédiction avant le gain de Rituel impur. | Pioche 1 par annulation. |
| Le charnier | 3 | Pacte unique. Par cadavre consommé, 5 dégâts à tous. | Coût 2. |
| Souvenirs des disparus | 1 | Consomme 2 cadavres. Copie améliorée temporaire d’une carte de départ ou de récompense de cette incarnation. Gratuite ce tour. Les deux s’épuisent. | Copie gratuite jusqu’à utilisation. |

### Flambeur · catalogue à concevoir

Bonne étoile permet une fois par tour, après le jet, de dépenser 10 PO pour remplacer le D20 de combat. Résultat obligatoire. Avec Le dé du destin, abandonner les deux premiers dés, relancer la paire et choisir entre les deux nouveaux résultats. Aucune relance des critiques, événements ou récompenses. Les anciennes esquisses de cartes restent à discuter.

## Reliques et rencontres futures

Le trésor des rois morts est une relique légendaire toutes classes. +1 DEX et +1 CHC par tranche de 100 PO, sans plafond, y compris hors combat.

| Relique de cadavres | Rareté | Effet |
|---|---|---|
| Pelle du Fossoyeur | Rare | Fouiller coûte 0. |
| Dent en or | Commune | Première consommation du combat, +10 PO. |
| Aiguille du croque-mort | Rare | Première consommation du tour, +1 DEX pour le combat. |
| Sac mortuaire | Rare | Transporte jusqu’à deux cadavres au combat suivant. Aucune généralisation à l’armure ou aux autres ressources. |
| Cloche des disparus | Légendaire | Restitue un cadavre à la première consommation du tour. |
| Crâne du saint | Légendaire | Récupère 4 PV après cinq cadavres consommés, une fois par combat. |

### Objets funéraires maudits

Principe retenu, valeurs à tester. Cartes uniques d’événements rares. Afficher la contrepartie avant l’acquisition. Une Malédiction associée peut être retirée en conservant l’objet.

| Objet | Énergie | Effet | Prix à l’acquisition |
|---|---:|---|---|
| Couronne du roi sans visage | 2 | Pacte unique. Double les bonus d’Avarice. | Cupidité retire 5 PO à sa première pioche du combat si disponibles. |
| Main du condamné | 0 | Joue gratuitement une carte de la défausse. Épuise les deux cartes. | −2 VIT pour l’incarnation. |
| Les trente pièces du traître | 1 | Pacte unique. Double le bénéfice net des mises gagnantes. | Dette éternelle consomme 1 énergie disponible à sa première pioche du combat. |
| Linceul de la première morte | 1 | Consomme 1 cadavre. Ignore les dégâts d’attaque jusqu’au prochain tour. Épuisement. | −5 PV maximum pour l’incarnation. |

### Points de vigilance pour les futurs lots

Tester les boucles de pioche, les gains répétables sans élimination et les copies de cartes gratuites selon les [arbitrages du lot 2c.2e](#arbitrages-du-lot-2c2e). Préciser les interactions du transport de cadavres lors du lot des reliques. Ne pas faire dépendre les offres du profil d’un ami ni de ses anciennes incarnations.


### Continuité des identifiants historiques

Ces clés de conception restent réservées à leur modèle d’origine, même lorsqu’une carte change de rareté ou disparaît du catalogue v2. Les anciennes valeurs et les anciennes règles de relance sont remplacées par la présente fiche. Aucune de ces clés de récompense n’est nécessaire au duel.

- rogue.c01 · Mise à prix
- rogue.c02 · Exécuteur
- rogue.c03 · Lame dorée
- rogue.c04 · Armure d’apparat
- rogue.c05 · Pari sanglant
- rogue.c06 · Assurance
- rogue.c07 · Jet de fortune
- rogue.c08 · Protection incertaine
- rogue.c09 · Exhumation
- rogue.c10 · Bouclier de fortune
- rogue.c11 · Pointe d’argent
- rogue.c12 · Lame empoisonnée
- rogue.r01 · Liste noire
- rogue.r02 · Dernier délai
- rogue.r03 · Droit de fouille
- rogue.r04 · Double ou rien
- rogue.r05 · Pile ou face
- rogue.r06 · Fouille macabre
- rogue.r07 · Décomposition
- rogue.r08 · Chantage
- rogue.l01 · Poids de la fortune
- rogue.l02 · Dé truqué
- rogue.l03 · Banquet des corbeaux
- rogue.l04 · Le registre noir
- rogue.h01 · Mandat
- rogue.h02 · Chasseur méthodique
- rogue.h03 · Prime exceptionnelle
- rogue.h04 · Traque
- rogue.h05 · Mort sans appel
- rogue.p01 · Fosse commune
- rogue.p02 · Récupération
- rogue.p03 · Profanation
- rogue.p04 · Explosion cadavérique
- rogue.p05 · Linceul
- rogue.f01 · Dé du destin, ancienne carte du Flambeur à 0 énergie qui donne 1D20 PO et s’épuise (révision `4cd4b20`). Réserver une autre clé au Pacte légendaire à 2 énergies qui permet de choisir entre deux D20 de combat.
- rogue.f02 · Table haute
- rogue.f03 · Pair gagnant
- rogue.f04 · Dernière mise
- rogue.f05 · La maison gagne

### Notes techniques à conserver pour la suite

- Une copie de carte ne débloque pas l’accès aux cadavres. Un cadavre ne porte aucun Contrat et n’occupe aucun emplacement de fragment. À zéro, bloquer uniquement les consommations obligatoires.
- Vérifier une seule application du modificateur de Chance. Sur D20 ≥ 11 sans relance, attendre 45 %, 50 % et 55 % à 5, 10 et 12 CHC. Les anciennes probabilités de relance sont obsolètes.
- À 1 200 PO, vérifier 70 dégâts pour Lame dorée. Pour Pari sanglant, tester le refus à 9 PO et la prime unique avec mise de 10 PO et élimination sous Contrat. Surveiller les doubles paiements après résurrection.
- Vérifier le [bonus de la prochaine attaque](#copies-cadavres-et-attaques) sur les impacts successifs et sur la première vague de zone.
