# Veille · Événements indépendants de l’abbaye · 3a.8b

Les [effets en attente](Veille-3a8b1.md) auront leur place dans la fiche dès 3a.8b.1. Ajouter ces neuf rencontres et leurs mécaniques en 3a.8b.3, après le sanctuaire. Réserver les dix-huit illustrations et la présentation narrative à 3a.8b.4.

[Feuille de route](ROADMAP.md#3a8b--événements-indépendants) · [Décisions](DECISIONS.md#événements-indépendants--3a8b--24-décembre-2026) · [Exploration actuelle](EXPLORATION.md)

**Conception du 24 décembre 2026.** Le joueur a validé les six orientations et les neuf nouvelles rencontres du Cimetière des oubliés, du Cloître des silencieux et de la Nef des dernières vêpres, dont le combat et le butin de la Fosse. Il a retenu la variante B pour la Rosace. Les règles sont définies pour le futur lot. Le développement et la production des illustrations n’ont pas commencé.

## Six décisions validées

1. **Neuf nouvelles rencontres courtes.** Ajouter trois scènes propres à chaque zone. Avec les neuf scènes existantes, l’abbaye comptera dix-huit événements illustrés. Les nouvelles rencontres se résolvent sur place, sans exiger une quête.
2. **Répartition indicative.** Viser 35 % de situations favorables, 45 % de dilemmes ou prises de risque et 20 % de situations défavorables parmi les événements indépendants. Il s’agit de fréquences de rencontre. Le nombre de dessins par catégorie ne fixe pas ces fréquences.
3. **Variété des chemins.** Tirer la scène de chaque salle séparément. Conserver la densité des salles événementielles et les accès aux quêtes. Ne jamais faire vivre deux fois la même scène à une incarnation.
4. **Réactions.** Mobiliser les six caractéristiques avec le D6 existant. Une conséquence directe peut faire perdre des ressources et laisse toujours au moins 1 PV. Un combat déclenché reste mortel.
5. **Découverte et reprise.** Une salle indépendante affiche seulement « Événement » sur la carte une fois sa catégorie visible. À l’entrée, montrer les choix, les coûts, les probabilités et les effets de chaque issue. Aucun nouveau tirage au survol, à la fermeture d’une fiche ou à la reprise.
6. **Illustrations.** Une composition originale par événement, y compris les anciens. Grande illustration gothique à gauche, récit et choix à droite. Soumettre les compositions au joueur avant intégration.

## Ce qui existe sur main

Le [catalogue](../../data/abbey.json) contient cinq scènes courtes (Une veillée sans défunt, Le repas du sonneur, Le nom effacé, Le colporteur de cierges, La barque immobile), le puits (La corde des absents) et La sacristie inondée. Le [confessionnal et les trois cierges](../../src/event_journey.gd) complètent les neuf scènes. Les arènes de combat et les illustrations des choix ont des usages différents.

En [v9](../../src/abbey.gd), plusieurs salles d’un même rang partagent la même scène. Les [mesures sur 1 000 graines](EXPLORATION.md#chemins-de-la-v9) donnent 4,29 événements par trajet, toutes catégories confondues, à sorties équiprobables sans tenir compte de la survie. Conserver les accès au puits, au beffroi et à la sacristie, ainsi que les itinéraires de la stèle au confessionnal et du colporteur aux trois cierges lorsqu’ils sont possibles.

## Rencontres par zone

Les effets du prochain combat expirent à sa fin. Les pertes directes de PV respectent le plancher de 1 PV. Les tests de dialogue incluent le bonus de dialogue. Les textes d’ambiance et les indications visuelles restent des pistes de travail.

### Cimetière des oubliés · rangs 1 à 5

**Trois événements validés le 24 décembre 2026.** Les deux premières options de la Fosse restent disponibles avec l’ajout de la troisième.

#### Le manteau aux deux boutons · favorable

> Un manteau de voyage pend à une croix. Dans la doublure, ton nom est cousu par-dessus six autres. Deux boutons d’argent ferment encore le col.

- **Enfiler le manteau.** Gagner 8 points d’armure au début du premier tour du prochain combat. Le manteau tombe en poussière à la fin de ce tour.
- **Découdre les boutons.** Recevoir immédiatement 9 PO.

Ce choix oppose une protection certaine à une réserve pour les prochains achats. Les boutons brillent dans le brouillard, avec les noms superposés sur le revers.

#### Le graveur de gestes · dilemme

> Sur la dalle, tu reconnais l’un de tes gestes, gravé dans la pierre. Le tailleur pose son burin dessus. « Je peux te donner un talent. Il me faut juste un peu de place. »

**Échange validé.** Le jeu désigne un exemplaire précis du deck. Le joueur le voit avant de décider, sans pouvoir en désigner un autre. Sacrifier cet exemplaire permet de choisir +1 dans une des trois caractéristiques proposées jusqu’à la fin de l’incarnation.

**Modalités validées.** À l’entrée, figer l’exemplaire et trois caractéristiques distinctes parmi les six. Afficher le coût, l’effet actuel, les éventuelles améliorations, les valeurs avant et après et la durée. Permettre de repartir sans effet. Confirmer en une fois la perte de cet exemplaire et le gain choisi. Les autres exemplaires du même modèle restent dans le deck.

- Tirer parmi les cartes jouables du deck permanent, y compris celles du départ et les exemplaires améliorés. Exclure Malédictions, objets de quête, souvenirs et exemplaires temporaires. Ne pas proposer un sacrifice qui laisserait le deck sans moyen offensif. Si aucune carte ne convient, écarter cette scène avant de l’afficher.
- Exemple de choix entre Force, Vitalité et Chance. Pour +1 Vitalité, appliquer les 2 PV maximum correspondants sans soin immédiat. Le geste effacé et les trois marques dans la pierre servent de repères visuels.

**Point de vigilance.** Retirer un exemplaire peu utile améliore déjà les pioches futures. Le tirage imposé et le droit de refuser gardent une vraie décision lorsque le graveur désigne au contraire une pièce importante du deck. Mesurer les refus avant de modifier le gain de +1.

#### La fosse qui respire · défavorable

> Toutes les tombes se soulèvent d’un pouce, puis s’affaissent. Quand tu retiens ton souffle, elles s’arrêtent aussi.

- **Traverser en apnée.** Vitalité + D6 ≥ 14. Réussite sans perte. Échec, perdre 5 PV.
- **Ramper sous la brume.** Garder ses PV et subir −1 Dextérité pendant le prochain combat.
- **Soulever la dalle.** Déclencher immédiatement un combat particulier dans cette salle, sans quête, objet à rapporter ni étape ultérieure. Le joueur choisit cette troisième option avant tout jet. Aucun malus de Dextérité ne s’applique à cette issue. Le combat peut tuer. Après victoire et remise du butin, reprendre le trajet normal.

Montrer la terre bombée et la brume aspirée sous les pierres. Le danger est lisible avant le choix. Avec 10 en Vitalité, trois faces du dé sur six permettent de passer indemne.

**Combat validé.** Sous la dalle, un Croque-mort de 42 PV creuse pendant qu’un Pénitent de 32 PV se flagelle. Leurs gestes soulèvent la terre au même rythme. Réserver ce duo à la Fosse et conserver les [cycles du cimetière](BESTIAIRE.md#le-cimetière-des-oubliés). Aucun ne frappe le héros au premier tour. En additionnant les [attaques de référence](../../tests/bestiary_checks.gd) des deux adversaires vivants, on obtient 11 dégâts au tour 2 puis 21 au tour 3, avant protection. Vérifier ce risque au rang 3 avec les trois classes.

**Récompense validée.** Reprendre le [principe des combats facultatifs](Veille-3a3b.md#un-gain-annoncé-avant-le-risque). Annoncer avant l’engagement le **Poumon d’argile**, artefact exclusif garanti en cas de victoire, en plus du butin ordinaire. Il donne 6 points d’armure au début du troisième tour de chaque combat suivant, une fois par combat, jusqu’à la fin de l’incarnation. Les deux autres issues ne donnent pas cet artefact.

### Cloître des silencieux · rangs 6 à 10

**Trois rencontres validées le 24 décembre 2026.** Le Miroir utilise une paire aléatoire. La Force et l’Intelligence ne constituent qu’un exemple.

#### Le pupitre des absents · favorable

> Le copiste trempe sa plume dans un encrier sec. « J’ai déjà écrit la fin de ton prochain combat. Il me manque la première ligne. »

- **Dicter la première ligne.** Choisir dans le deck un exemplaire jouable à retrouver dans la main initiale du prochain combat. Il prend une place normale et conserve son coût, ses conditions et son éventuelle amélioration. Aucun duplicata. Consulter le deck puis revenir sans sélectionner reste possible.
- **Tourner la page.** Piocher une carte supplémentaire au premier tour du prochain combat. Le contenu de la main reste aléatoire.

**Arbitrage.** Assurer une ouverture précise ou voir davantage de cartes. Sans autre bonus, la première option donne une main de cinq cartes dont une choisie, la seconde une main de six. La [Cloche fendue](Veille-3a6a.md) ajoute une pioche au premier tour de chaque combat. Avec elle seule, les mains comptent respectivement six et sept cartes.

**Cas limites proposés.** Exclure les Malédictions, les objets de quête et les cartes temporaires de la sélection. Une main garantie ne rend pas son contenu jouable sans cible ou sans ressource. Si le choix devient indisponible avant le prochain combat, appliquer la pioche supplémentaire annoncée comme solution de repli. Conserver l’effet en traversant des salles sans combat. Une reprise du combat ne redonne aucune pioche.

**Illustration.** La plume du copiste flotte au-dessus de la première ligne vide. Seule l’ombre de sa main est visible sur le registre.

#### Le miroir du novice · dilemme

> Dans la glace, ton reflet porte l’habit d’un novice. Deux signes apparaissent sur le verre. Il en efface un du bout du doigt. L’autre devient plus net.

- **Renforcer la première caractéristique.** +1 dans celle-ci et −1 dans la seconde jusqu’à la fin de l’incarnation.
- **Renforcer la seconde caractéristique.** Échange inverse pour la même durée.
- **Couvrir la glace.** Repartir sans rien modifier.

**Paire aléatoire validée.** Tirer deux caractéristiques distinctes parmi Force, Dextérité, Vitalité, Intelligence, Chance et Charisme. Figer la paire et son ordre à l’entrée. Afficher les vrais noms et les deux valeurs avant et après pour chaque sens d’échange. Le total ne change pas. Aucun jet de réussite. Le changement s’applique aux combats et aux événements futurs. Ce tirage évite que chaque classe retrouve systématiquement le même choix.

**Exemple.** Pour une paire Force et Intelligence, avec 10 en Intelligence, le test d’écoute du [confessionnal](BESTIAIRE.md#le-confessionnal) demande Intelligence + D6 ≥ 14. Ses chances de réussite sont de 33 % après avoir renforcé la Force, de 50 % en refusant et de 67 % après avoir renforcé l’Intelligence.

**Cas limites proposés.** Confirmer les deux variations ensemble. Empêcher une baisse sous 1. Pour la Vitalité, proposer ±2 PV maximum par point, sans soin à la hausse et en plafonnant les PV actuels à la baisse. Afficher ces valeurs avant confirmation. Ne pas modifier le corps de départ archivé. Un effet de combat ne peut pas être échangé.

**Illustration.** Le reflet porte l’habit d’un novice. Superposer les deux signes correspondant au tirage sur le verre du miroir.

#### Le péage des morts · défavorable

> Le portier examine le registre. « Vous êtes entré ici les pieds devant. » Il referme le livre. « L’entrée est gratuite. C’est pour sortir qu’on paie. »

- **Payer le portier.** Dépenser 8 PO et passer sans perdre de PV. Choix visible et grisé si la bourse contient moins de 8 PO.
- **Se glisser entre les barreaux.** Perdre 3 PV et garder son or. Aucun jet ni combat.
- **Faire valoir une erreur de registre.** Charisme + bonus de dialogue + D6 ≥ 13. Réussite, passage gratuit. Échec, perdre 5 PV et garder son or. Le jet termine la scène.

**Arbitrage.** À 10 en Charisme sans bonus, les faces 3 à 6 réussissent, soit environ 67 %. Le [Fil d’argent](Veille-3a6a.md) ajoute 2 aux tests de dialogue. Avec le même Charisme, les six faces réussissent. Montrer le pourcentage et la perte réelle plafonnée avant engagement. À 3 PV, chacune des deux pertes possibles est limitée à 2 PV. Une bourse vide ne bloque jamais la sortie.

**Comparaison pour la conception.** À partir de 6 PV, une négociation avec un score de 8 avant le dé coûte en moyenne 3,33 PV. À 9, elle coûte 2,50 PV. Le passage à 3 PV garde donc un intérêt pour un personnage peu charismatique ou un joueur qui ne veut pas risquer 5 PV. Ces moyennes servent au réglage. L’écran annonce les conséquences réelles et les chances de réussite.

**Illustration.** Un tourniquet de fer traverse la galerie. Sur le comptoir, huit empreintes rondes ont usé le bois du guichet.

### Nef des dernières vêpres · rangs 11 à 14

**Trois événements validés le 24 décembre 2026.** L’Organiste et la Rosace peuvent influencer le boss si aucun autre combat n’intervient. Une visite sans combat conserve l’effet en attente. Les effets qui visent le prochain combat prennent fin à son issue.

#### L’organiste sans souffle · favorable

> Le vieil homme a les deux pieds sur le soufflet. L’air s’échappe par une couture. « Il m’en reste assez pour ton entrée. Si tu sais lire la suite, tourne la page. »

- **Demander un accord bref.** +1 énergie au début du tour 1 du prochain combat, sans jet.
- **Déchiffrer la partition.** +1 énergie au début du tour 2 du prochain combat, quel que soit le résultat. Si Intelligence + D6 ≥ 13, gagner aussi +1 énergie au début du tour 3. Résoudre le jet dès le choix.

| Issue | Tour 1 | Tour 2 | Tour 3 |
|---|---:|---:|---:|
| Accord bref | 4 | 3 | 3 |
| Partition, échec | 3 | 4 | 3 |
| Partition, réussite | 3 | 4 | 4 |

Exemple avec 3 énergies de base, sans autre effet. À 10 en Intelligence, quatre faces sur six donnent le bonus du troisième tour. Le choix porte sur le moment où l’énergie sera utile. Contre la Veuve, le premier tour permet de préparer son jeu avant l’invocation. Le deuxième permet de réagir aux trois cierges.

**Cumul.** Ajouter le bonus à ceux déjà acquis. Avec le [Balancier du beffroi](Veille-3a5.md#légendaires-validées), qui donne +1 énergie chaque tour pair, la partition porte le deuxième tour à 5 énergies sans autre effet. Un tour jamais atteint ne donne rien et le reliquat ne passe pas au combat suivant. Reprendre au début d’un tour ne verse rien deux fois.

**Illustration.** Un orgue monumental dans la pénombre. Un trait de lumière traverse le cuir déchiré du soufflet et éclaire le coin d’une page.

#### La quête des statues · dilemme

> À mesure que tu avances, les saints de marbre tournent leur sébile vers toi. Le dernier la retourne. Huit pièces tombent sur les dalles. Quelque chose tinte encore à l’intérieur.

Ici, les statues font la quête. La rencontre se termine dans cette salle.

- **Ramasser les huit pièces.** +8 PO garanties, sans perte de PV.
- **Retourner la sébile.** Renoncer aux 8 PO garanties et tenter Chance + D6 ≥ 15. Réussite, +24 PO au total. Échec, aucun gain, perte de 3 PV au maximum, sans descendre sous 1 PV.

| Chance effective | Réussite | Gain moyen du pari | Perte moyenne si au moins 4 PV |
|---|---:|---:|---:|
| 9 | 1/6 | 4 PO | 2,5 PV |
| 10 | 2/6 | 8 PO | 2 PV |
| 11 | 3/6 | 12 PO | 1,5 PV |
| 12 | 4/6 | 16 PO | 1 PV |
| 13 | 5/6 | 20 PO | 0,5 PV |
| 14 ou plus | 6/6 | 24 PO | 0 PV |

**Arbitrage.** À 10 en Chance, le pari rapporte en moyenne autant d’or que le choix sûr et coûte des PV. Dès 11, il rapporte davantage en moyenne. Prendre la Chance effective avant attribution de l’or. Avec le [Trésor des rois morts](Veille-3a5.md#légendaires-validées), chaque tranche complète de 100 PO donne +1 Dextérité et +1 Chance. À 80 PO, la réussite fait franchir le seuil, sans modifier rétroactivement le jet. L’écran montre les issues et leur probabilité, les moyennes servent à la conception.

**Illustration.** Une rangée de saints usés, tous penchés dans la même direction. Les pièces d’or dessinent un arc sur les dalles. Une fissure court le long du poignet de la dernière statue.

#### La rosace fendue · défavorable

> Le premier éclat se plante dans le banc, entre tes genoux. Très haut dans la nef, la rosace vient de perdre son centre. Le reste du vitrail bascule vers toi.

| Réaction | Test | Réussite | Coût ou échec |
|---|---|---|---|
| Bondir dans le bas-côté | Dextérité + D6 ≥ 14 | Aucune perte | −5 PV |
| Soulever un banc en guise de toit | Force + D6 ≥ 13 | Aucune perte | −1 énergie au premier tour du prochain combat |
| Se couvrir le visage | Aucun | Issue certaine | −2 PV |

**Variante B validée.** Un seul choix engage le joueur. À 10 dans les deux caractéristiques, le saut réussit sur 3 faces sur 6, le banc sur 4 sur 6. La Force sert uniquement au jet. En cas d’échec, l’effort coûte 1 énergie au premier tour du prochain combat, quelle que soit la classe. La fiche affiche ce malus en attente jusqu’à son application. Avec 3 énergies de base et sans autre effet, le joueur commence à 2 puis retrouve 3 au deuxième tour. Aucun changement de caractéristique.

**Risque annoncé.** Montrer la perte réelle de PV avec le plancher de 1. À 11 en Dextérité et au moins 6 PV, le saut coûte en moyenne 1,67 PV, avec un risque de perdre 5 PV d’un coup. Le choix sûr limite la perte à 2 PV.

**Illustration.** Rouge et or sur le sol de la nef. Le centre de la rosace est déjà vide, les éclats sont encore suspendus au-dessus des bancs.

## Vérifications à prévoir au développement

- Comparer la diversité entre salles et graines, puis compter les événements réellement rencontrés par catégorie sur les chemins. Séparer les scènes de quête des fréquences indépendantes. Contrôler les routes facultatives existantes avec les [tests de chemins](../../tests/path_checks.gd).
- Vérifier les seuils exacts et les échecs à un point près, le manque d’or, le cas à 1 PV, le refus, les doublons, les modifications du prochain combat et le retour aux valeurs normales. Reprendre une ancienne partie sans déplacer ses événements.
- Pour la Fosse, vérifier les trois issues isolément. Reprendre avant l’engagement, en combat puis au butin. Contrôler la défaite, le retour sur la carte sans quête ni détour et l’absence de double récompense. Vérifier les 6 points d’armure du Poumon au seul tour 3, y compris après reprise.
- Pour le Cloître, contrôler la main choisie avec ou sans bonus de pioche, l’exemplaire retiré entre les deux salles et le cas où le deck s’épuise. Vérifier les quinze paires du miroir, les deux sens, le refus et la reprise avant et après l’échange. Comparer les aperçus aux valeurs effectives. Au péage, vérifier les frontières de 7 et 8 PO, les totaux de 12 et 13 et le plancher de 1 PV.
- Pour la Nef, vérifier les bonus à chaque début de tour, les combats écourtés et le franchissement de 100 PO après le jet. Tester un échec du banc puis une reprise avant et après le premier tour. Vérifier la Force inchangée, le coût unique de 1 énergie et l’absence de report au combat suivant. Couvrir une rencontre facultative avant le boss puis un trajet sans combat intermédiaire.
- Conserver le jet, les offres et les identifiants des exemplaires. Tester le rechargement avant et après confirmation. Les pertes et les gains s’appliquent ensemble, une seule fois. Contrôler la [fiche du personnage](UNIVERS.md#présentation-du-personnage) sans modifier le combat ou les choix ouverts.
- Faire valider les illustrations, puis vérifier le cadrage et la lisibilité aux trois résolutions du projet. La [chaîne de la clé et du coffre](ROADMAP.md#la-clé-et-le-coffre) fait l’objet d’une discussion distincte.
