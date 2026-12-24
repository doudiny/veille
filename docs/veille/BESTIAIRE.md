# Abbaye · Adversaires du premier monde

[Essai dans Godot](../../README.md#essayer-le-bestiaire) · [Moteur des rencontres](COMBAT.md) · [Exploration actuelle](EXPLORATION.md) · [Suivi](PROGRESS.md)

## Galerie de test du 22 décembre

La galerie compte [vingt-huit entrées](../../src/bestiary_view.gd), essais historiques inclus. **Boss** permet d’affronter les deux nouvelles finales et de rejoindre la fiche du Grand Sonneur dans **Cycles**. **Chœur** rassemble six ordinaires et trois élites. La Matrone arrive avec ses chiens et les Jumeaux se combattent ensemble. Dans **Aventure**, on peut désormais essayer seul le Guetteur, le Sonneur sans langue, la Sœur des cendres, le Porte-cercueil ou le Sonneur noyé. Ce dernier conserve ses 28 PV. **Événements** réunit les trois [duels de la carte v5](Veille-3a3.md), dont le Sonneur noyé à 58 PV. La Sœur attaque seule pour 5 dégâts. Pour voir ses soins en situation, lancer la rencontre de groupe `derniere_procession`. **Cycles** conserve les neuf essais de la première version avec leurs identifiants et leurs sauvegardes.

**Voir le geste** parcourt les animations, y compris celles qui demandent normalement un allié, un seuil de vie ou un autre état. Leur ordre dans l’aperçu ne détermine pas les intentions du combat. La fiche précise le premier cycle ou les priorités, selon le modèle. Le retour depuis un duel rouvre sa fiche. La galerie ne révèle aucune identité avant un combat sur la carte.

## Ce qui a été validé

Le 21 décembre 2026, les réponses du joueur dans le fil *Roadmap jeu vidéo roguelike* du projet Veille ont été rapprochées des chapitres 19 et 20 de ce fil. Ce document conserve les décisions de conception avec leurs rectifications. Les nombres servent aux essais. Le 22 décembre, le joueur a validé le bestiaire, ses quatorze duels d’essai et les dessins corrigés. La difficulté en aventure reste à évaluer avec des decks construits.

| Source | Décision du joueur retenue |
|---|---|
| 19.1 à 19.8 | 15 ordinaires, sans variantes rares pour le moment. Le vol du Copiste vise la caractéristique effective la plus élevée au moment du vol. |
| 19.9 à 19.13 | 3 rencontres événementielles, 5 élites. L’identité d’une élite reste cachée sur la carte. Supprimer la piste de la longue-vue. Garantir une route sans élite. Cumuler gains ordinaires et gains narratifs des combats événementiels. |
| 20.1 à 20.5 et correction 20.11 | 3 boss possibles, un seul tiré par graine. La Veuve arrive seule et consacre sa première action à l’invocation. |
| 20.10 | Pas de limite de main imposée par les règles. Permettre de piocher tout le deck et de rendre les cartes directement à la main. La protection technique contre les réactions automatiques infinies reste distincte. |
| 20.7 et 20.12 | Après le boss, restauration complète des PV, gains puis choix de destination s’il existe. Aucune scène de transition obligatoire. Révéler le prochain boss une fois la destination choisie. La progression dépend de la [v9](ROADMAP.md#règles-de-progression--version-9). |

Pour les effectifs, cette fiche remplace la cible initiale de 12 ordinaires et 3 élites. Le joueur a confirmé le 22 décembre la fusion des mini-boss avec les élites. Seules les élites figurent dans les nouvelles aventures du [lot 3a.1](Veille-3a1.md). Le nom définitif du lieu et les autres mondes sont hors de ce lot. Le prototype garde ses libellés.

**Lecture.** « Aventure » désigne la carte actuelle. La [v6](Veille-3a4.md) ajoute les deux finales à la distribution de la v5. La carte v5 ajoute les [rencontres événementielles](../../data/bestiary_v3.json). La [distribution v4](../../src/abbey_roster.gd) associe le [chœur](../../data/bestiary_v2.json) aux [cycles existants](../../data/bestiary_v1.json). Les sauvegardes v3 gardent leur [distribution d’origine](../../data/abbey_encounters.json). « Fiche » désigne un adversaire conçu qui attend sa réalisation. Les fragments sont indiqués pour mémoire. Les trois gains événementiels sont enregistrés. Leur activation est prévue en 3b. Les nombres d’impacts précèdent les dégâts par impact. Les valeurs sont données avant Rage, autres statuts et protections.

## Lot 3a.2

Le 22 décembre 2026, le joueur valide les [six arbitrages de conception](DECISIONS.md#bestiaire-du-lot-3a2). Le [lot 3a.2](Veille-3a2.md) validé et intégré sur `main` les applique. Le lot couvre la Pleureuse, le Copiste aveugle, le Chevalier du chœur, le Chantre dissonant, le Confesseur et le Saint décapité, ainsi que la Matrone des fosses, le Dévoreur de noms et les Jumeaux du dernier office.

**Mesure de la difficulté.** Introduire les synergies sans augmenter les statistiques existantes. Après intégration, rejouer [les 2 700 parcours](SIMULATION.md) sur les graines 1 à 300 avec les trois profils et les trois classes. Comparer au témoin de 3a.1b par classe, du départ au rang 8, puis au boss et à la victoire. La cible intermédiaire reste proche de 40 % de victoires par départ pour un joueur ayant effectué une dizaine de parties. Les valeurs ci-dessous servent aux essais. Les réglages définitifs relèvent de 3a.5.

**Soutiens.** Les pourcentages de la Pleureuse, du Chantre et de la Matrone sont les poids de départ. À chaque sélection libre, écarter les actions impossibles ou en récupération et répartir leur poids au prorata des actions disponibles. Conserver les ouvertures, réactions et transitions imposées.

**Vols.** Le Copiste, le Dévoreur et le Raturier visent la caractéristique effective la plus élevée au moment de chaque vol. En cas d’égalité, tirer parmi les ex æquo de façon reproductible à partir de la graine. Plusieurs voleurs peuvent agir indépendamment. À la mort de l’un, restituer immédiatement ses seuls prélèvements. Chaque point de Vitalité volé réduit les PV maximum de 2. Plafonner les PV actuels sans toucher aux réserves temporaires. Rétablir le maximum sans soigner à la restitution. Voir les [règles de restitution](MODIFIERS.md#vol-échange-et-pv).

**Malédiction du Confesseur et du Scribe.** **Culpabilité** (Malédiction temporaire, 1 énergie pour l’épuiser) fait perdre 3 PV par exemplaire encore en main en fin de tour, en ignorant l’armure. Une défausse volontaire avant le contrôle de fin de tour évite la perte pour cet exemplaire. La carte suit les interactions habituelles du Reliquaire avec les Malédictions et disparaît à la fin du combat.

## Ennemis ordinaires

Les groupes et les synergies assurent la progression. Un même modèle garde ses caractéristiques. Les ennemis d’une première zone peuvent revenir plus loin. Une apparition ne requiert pas d’avoir déjà vu cet adversaire. Aux étapes 1 et 2, un seul adversaire par combat.

| Zone initiale | Adversaire | PV | Corps | Fragment | État |
|---|---|---:|---:|---|---|
| Cimetière · 1–5 | Guetteur | 38 | 1 | Vigilance | Aventure |
| Cimetière | Sonneur sans langue | 28 | 1 | Dernier glas | Aventure |
| Cimetière | Chien de fosse | 20 | 1 | Instinct | Aventure, seul ou en groupe |
| Cimetière | Pénitent | 32 | 1 | Détermination | Aventure |
| Cimetière | Pleureuse | 22 | 1 | Fragilité | Aventure v4 |
| Cimetière | Croque-mort | 42 | 1 | Rempart | Aventure |
| Cloître · 6–10 | Sœur des cendres | 22 | 1 | Dernière bénédiction | Aventure |
| Cloître | Porte-cercueil | 48 | 2 | Fardeau abandonné | Aventure |
| Cloître | Moine aux chaînes | 36 | 1 | Souffle | Aventure |
| Cloître | Copiste aveugle | 30 | 1 | Lucidité | Aventure v4 |
| Cloître | Enfant de cire | 18 | 0 | Renaissance | Aventure |
| Nef · 11–14 | Chevalier du chœur | 52 | 0 | Rempart | Aventure v4 |
| Nef | Chantre dissonant | 34 | 1 | Dernier glas | Aventure v4 |
| Nef | Confesseur | 40 | 1 | Souvenir | Aventure v4 |
| Nef | Saint décapité | 56 | 1 | Agonie | Aventure v4 |

### Le cimetière des oubliés

- **Guetteur.** Conserver le cycle historique, témoin du duel.
- **Sonneur sans langue.** Gagne 5 armure, frappe à 12, se repose puis recommence.
- **Chien de fosse.** Morsure à 6, Lacération à 3 × 3, Grognement pour +1 Rage. La mort d’un autre chien ajoute 1 Rage pour les intentions suivantes, sans fausser l’attaque déjà annoncée.
- **Pénitent.** Flagellation coûte 4 PV et donne 2 Rage. Il peut en mourir. Deux Châtiments de base 5 suivent.
- **Pleureuse.** Lamentation applique Faiblesse 1 à l’ouverture. Puis Sanglot à 5 (60 %) ou Désespoir, Vulnérabilité 1 (40 %, délai de deux tours). À la mort d’un allié, placer la Lamentation à la prochaine sélection libre. Conserver l’action engagée. Seule, elle choisit systématiquement Sanglot à 5 lors de ses sélections libres.
- **Croque-mort.** Creuser donne 8 armure, Jet de terre inflige 4 et applique Faiblesse 1, Coup de pelle inflige 14. Le nom le distingue du Fossoyeur.

### Le cloître des silencieux

- **Sœur des cendres et Porte-cercueil.** Conserver [leurs priorités, poids et transitions](Veille-2b8.md#trois-prototypes-jouables). Le second abandonne son cercueil à 24 PV ou moins, libère un premier corps et gagne 2 Rage. Deux corps au total, même en cas de mort avant la transition.
- **Moine aux chaînes.** Entrave retire 1 énergie au début du prochain tour du joueur. Plusieurs Entraves ne se cumulent pas et les autres sources d’énergie continuent d’agir. Suivent Fouet de chaînes à 4 × 2 puis Étranglement à 10.
- **Copiste aveugle.** Rature vole 3 points au meilleur score effectif, un vol actif au maximum, restitution immédiate à la mort. Plume acérée à 7, Annotation applique Faiblesse 1, Déchirure à 11 si le vol est actif. Pour les égalités, appliquer la [règle commune de vol](#lot-3a2).
- **Enfant de cire.** Vacillement à 3, Fonte à 5, Combustion à 16 puis mort volontaire. Afficher le décompte. Aucun corps ni gain exigeant explicitement que le joueur l’ait tué. Le Contrat conserve sa règle de mort toutes causes.

### La nef des dernières vêpres

- **Chevalier du chœur.** Garde sacrée donne 14 armure, Frappe cérémonielle inflige 12, Position défensive donne 8 armure et Résistance 1, Balayage inflige 5 × 3. Si une attaque du joueur brise entièrement son armure, il reçoit Vulnérabilité 1.
- **Chantre dissonant.** Un seul par groupe. Avec des alliés, Chant guerrier leur donne 1 Rage (30 %, délai de trois tours), Litanie leur donne 5 armure (35 %) et Fausse note inflige 8 dégâts (35 %). Seul, il utilise Hurlement à 12.
- **Confesseur.** Accusation ajoute à la défausse une **Culpabilité** (Malédiction temporaire, 1 énergie pour l’épuiser, perte de 3 PV en fin de tour si elle reste en main). Sentence inflige 11, Repentir forcé applique Vulnérabilité 1.
- **Saint décapité.** Marche solennelle à 10 (40 %), Prière silencieuse pour 10 armure (30 %) ou Regard du saint pour Faiblesse 2 (30 %). À 28 PV ou moins, Le dernier commandement remplace l’action. Il pose sa tête, dégaine et gagne 2 Rage. La tête reste décorative. Ensuite, Décapitation à 15 (35 %), Frénésie à 3 × 4 (40 %) ou Marche aveugle à 8 et 6 armure (25 %).

**Exemples de compositions en v4.** Seul, le Chien peut apparaître dès le début, puis en meute de deux ou avec le Guetteur. La Pleureuse accompagne le Sonneur. Le cloître peut réunir le Moine et le Pénitent ou la Sœur et deux Enfants de cire. La nef peut associer le Chevalier à la Sœur ou le Confesseur à deux Pénitents. Les anciennes rencontres et les compositions déjà enregistrées conservent leur identité.

## Rencontres événementielles

Les [reliques exclusives de victoire](Veille-3a3b.md) s’ajoutent aux gains décrits ici à partir du lot 3a.3b.

Chacun de ces trois adversaires laisse un corps. Une victoire ajoute le gain narratif aux récompenses ordinaires. Les branches pacifiques et leurs effets dépendent du scénario.

### Sonneur noyé

**Anciennes cartes v1 à v4.** Dans *La corde des absents*, répondre par trois coups au puits (2a) puis rejoindre le beffroi (8a) remplace le groupe ordinaire par le Sonneur noyé seul. Le [prototype à 28 PV](../../data/enemies.json) alterne Lever le battant (5 armure), Glas englouti (2 coups de 5) et Reprendre son souffle (passe son tour). Les aventures déjà commencées gardent cette version.

**Jouable sur la v5.** Le puits et le beffroi restent facultatifs. Dans les nouvelles aventures, le Sonneur noyé a **58 PV**, laisse un corps et répète ce cycle fixe.

| Tour du cycle | Intention | Effet avant modificateurs |
|---|---|---|
| 1 | Écoulement | 6 dégâts et Faiblesse 1. Les attaques du joueur infligent 25 % de dégâts en moins à son prochain tour. |
| 2 | Inspiration | Gagne 8 armure. |
| 3 | Glas des profondeurs | 4 impacts de 3 dégâts chacun. |
| 4 | Reflux | Gagne 6 armure et **1 Rage au premier Reflux, puis 2 à chaque Reflux suivant**. |

Chaque charge de Rage ajoute 1 dégât par impact avant les multiplicateurs, jusqu’à la fin du combat. Seul le gain de charges du Sonneur noyé change. Sans interruption, les quatre premiers cycles commencent à 0, 1, 3 et 5 charges. Écoulement inflige alors 6, 7, 9 et 11 dégâts, et le Glas **12, 16, 24 et 32** avant protection.

#### Le secret des trois coups

Une fois par combat, terminer un tour avec exactement trois attaques ayant infligé des dégâts au Sonneur remplace son action par **Écouter**. Le joueur peut ainsi reproduire sa réponse au puits.

- Compter chaque carte d’attaque une fois par utilisation si elle entame l’armure ou les PV du Sonneur. Une attaque gratuite ou de zone compte aussi. Plusieurs impacts d’une même attaque comptent pour un seul coup. Compter un sort offensif différé au tour où il inflige ses dégâts. Exclure poison, ripostes et passifs.
- Dès le troisième coup, l’intention affiche Écouter. La cloche s’immobilise, le Sonneur incline la tête et trois coups étouffés retentissent. L’infobulle indique « Il reconnaît les trois coups. Une nouvelle attaque rompra son attention. »
- Un quatrième coup valide dans le même tour rétablit l’intention initiale et laisse le secret disponible pour un autre tour. Les cartes sans attaque ne rompent pas l’écoute.
- Consommer le secret seulement si Écouter se réalise. L’action prévue est entièrement sautée et le cycle avance. Interrompre Reflux empêche le gain d’armure et de Rage. Pour les essais, compter uniquement les Reflux exécutés. Si le premier est interrompu, le prochain accorde encore 1 Rage.
- Garder le secret caché avant sa découverte. À la première interruption réussie, mémoriser la découverte sur le profil. Afficher alors trois marques discrètes dans l’intention lors des rencontres suivantes. Prévoir son inscription ultérieure au Registre des disparus.

#### Victoire et suite de la quête

Conserver la révélation du [journal](../../src/journey.gd) « Le registre du noyé porte le nom de la fillette, rayé aujourd’hui. » Si le Sonneur a effectivement écouté pendant ce combat, ajouter « Sous son nom, trois mots ont été inscrits d’une main tremblante. *Elle répond encore.* » Cette découverte n’accorde aucun gain mécanique supplémentaire.

- **Récompenses ordinaires** · 10 à 15 PO et une carte au choix parmi trois, avec possibilité de passer.
- **Écho des profondeurs** · Fragment garanti à la place du tirage ordinaire de 30 %. En 3a.3, enregistrer le gain et le conserver à la reprise. En [3b](ROADMAP.md#fragments-dâme--dès-la-première-incarnation), l’activation sur un ennemi infligera **18 dégâts si le joueur a joué exactement trois attaques ce tour au moment de l’activation, sinon 6**. Le fragment compte les attaques jouées, même si elles n’ont infligé aucun dégât à la cible.
- **Battant rouillé** · Objet de quête sans emplacement d’équipement. Le conserver jusqu’à la fin de l’incarnation, sauf transformation narrative. « Un lourd morceau de bronze rongé par l’eau. Lorsque vous le portez à votre oreille, vous entendez quelqu’un frapper contre une paroi. »

Si le joueur porte le Battant rouillé, le Grand Sonneur le reconnaît avant le combat. « Où avez-vous trouvé cela ? » puis « Je lui avais pourtant ordonné de ne jamais répondre. » Cette réplique ne modifie aucune valeur de combat. Une transformation du Battant après la victoire, en lien avec les Archives, reste une piste.

**Contrôle de reprise de 3a.3.** La reprise conserve l’intention, les coups comptés dans le tour, l’usage du secret et la progression de Reflux. Ni la réouverture du journal ni le chargement ne modifient une offre figée ou ne versent deux fois un gain. Comparer les combats avec et sans interruption pour les trois classes avant l’équilibrage de 3a.5.

### Frère sans visage

**Conception validée le 22 décembre 2026 pour 3a.3.** Le Frère sans visage, 64 PV et un corps, se rencontre au [confessionnal du cloître](#le-confessionnal) au rang 10 de la v5. Son duel est aussi disponible dans Événements. Le Frère imite le corps actuel. Le masque qu’il laisse à sa mort rappelle une incarnation passée. L’[Abbé sans visage](#abbé-sans-visage--175-pv--fragment-souvenir--fiche) est un boss distinct, jouable dans la v6.

#### Le confessionnal

Placer le confessionnal sur une branche facultative du cloître, entre les étapes 6 et 10, une fois dans le monde. Annoncer les conséquences avant que le joueur confirme.

> Un confessionnal de bois noir occupe le fond du couloir. Derrière la grille, quelqu’un respire.
>
> Tu t’assieds. Avant même que tu ouvres la bouche, une voix commence à réciter tes péchés.
>
> C’est ta voix.

**Jets validés.** Reprendre le [D6 du passeur](EXPLORATION.md#la-corde-des-absents). Fixer le dé de l’événement à l’entrée et le garder secret jusqu’à la confirmation. Afficher à l’avance la caractéristique, les bonus applicables, le seuil et les deux issues. Résoudre uniquement le test du choix confirmé. Conserver le résultat à la reprise, y compris si le joueur consulte le journal.

Le joueur peut **quitter le confessionnal** librement, sans test ni effet. Pour confesser une faute, il doit avoir au moins une Malédiction permanente dans son deck et choisir l’exemplaire concerné avant de confirmer.

| Choix | Test | Réussite | Échec |
|---|---|---|---|
| Écouter jusqu’au bout | Intelligence + D6 ≥ 14 | Le combat commence. Le Frère vole 1 point à l’ouverture. | Le combat commence avec le vol normal de 3 points. |
| Confesser une faute | Charisme + bonus de dialogue + D6 ≥ 13 | Retirer la Malédiction choisie pour le reste de l’incarnation et récupérer 6 PV, dans la limite du maximum. | La Malédiction reste dans le deck. Aucun soin. |

#### La confession et l’emprunt d’identité

**Phase 1.** Ouvrir avec Confession forcée une seule fois, puis répéter les trois actions suivantes dans l’ordre.

| Ordre | Intention | Effet |
|---|---|---|
| Ouverture | Confession forcée | Vole 1 point à la caractéristique effective la plus élevée si le test d’Intelligence a réussi, 3 en cas d’échec. Appliquer les [règles du Copiste](#lot-3a2) pour les égalités, le plancher de zéro et la Vitalité. Le vol persiste pendant la transformation. Tout restituer à la mort du Frère, sans soin. |
| 1 | Jugement | Inflige 10 dégâts. |
| 2 | Faux témoignage | Ajoute à la défausse une **Culpabilité** (Malédiction temporaire, 1 énergie pour l’épuiser, perte de 3 PV hors armure si elle reste en main en fin de tour). La défausser avant ce contrôle évite la perte. |
| 3 | Absolution | Gagne 10 armure et retire tous ses statuts négatifs, dont le Poison restant, la Faiblesse, la Vulnérabilité et le Contrat. Le vol de caractéristique reste actif. |

**À 32 PV ou moins**, Emprunt d’identité remplace immédiatement l’intention en cours, même Absolution. La transformation consomme cette action entière. Le joueur peut ainsi empêcher une purification annoncée.

> Le Frère porte ses mains à son visage. Ses doigts s’enfoncent dans une matière qui ressemble à de la cire chaude. Lentement, il se façonne tes traits.
>
> « Voilà. Je me souviens. »

**Phase 2.** Commencer par l’attaque de la classe actuelle, puis alterner avec une défense à 8 armure. Les valeurs de base sont fixes, indépendantes des caractéristiques du joueur. Voir les [trois silhouettes](ART_DIRECTION.md#frère-sans-visage).

| Classe imitée | Attaque | Effet |
|---|---|---|
| Guerrier | Force empruntée | Inflige 12 dégâts et gagne 6 armure. |
| Reliquaire | Savoir emprunté | Inflige 5 impacts de 3 dégâts chacun. |
| Pilleur de tombes | Larcin emprunté | Inflige 9 dégâts. Si le joueur perd au moins 1 PV réel, dérobe jusqu’à 10 PO disponibles. |

**Or dérobé.** Afficher le montant possible dans l’intention avec une bourse. L’armure et les PV temporaires peuvent empêcher le vol. Chaque attaque qui entame les PV réels peut prélever de nouveau, sans rendre le solde négatif. Les sommes retenues par le Frère sont indisponibles pour l’Avarice et les mises. À sa mort, les restituer intégralement une seule fois, séparément du butin.

#### Victoire au confessionnal

- **Récompenses ordinaires** · 10 à 15 PO et une carte au choix parmi trois, avec possibilité de passer. Le Frère laisse un corps.
- **Fragment Souvenir, option A** · Gain garanti en remplacement du tirage ordinaire à 30 %. Enregistrer le gain en 3a.3. En [3b](ROADMAP.md#fragments-dâme--dès-la-première-incarnation), choisir une carte de la défausse et reprendre cet exemplaire en main à son coût normal. Défausse vide, activation impossible. Annulation ou cible invalide, aucun fragment consommé. Cet effet est commun aux sources du fragment Souvenir. Il est accessible dès la première incarnation, indépendamment des [souvenirs du Fossoyeur](ROADMAP.md#souvenirs--après-la-cinquième-mort).
- **Visage de cire** · Objet de quête garanti, sans emplacement d’équipement, conservé jusqu’à la fin de l’incarnation. Évoquer la dernière incarnation réellement décédée dans la [chronique](../../src/chronicle.gd), avec son peuple, sa classe et la cause de sa mort lorsque ces données existent. Ignorer les abandons et les victoires. Si aucune mort n’est enregistrée, le masque reste lisse.

Exemple pour un Guerrier nain décédé, si le corps actuel est imberbe.

> Une barbe tressée. Un front large. Des paupières closes. Tu reconnais ce visage. Tu te souviens même du poids de cette barbe lorsqu’elle était mouillée. Pourtant, tu n’as plus de barbe.

Avant le premier décès.

> Un masque parfaitement lisse. Lorsque tu détournes le regard, tu entends quelqu’un respirer derrière.

En 3a.4, si le joueur porte le masque, l’Abbé sans visage le reconnaît avant le combat. « Ah. Vous avez retrouvé l’un de vos visages. » Puis « Nous en conservons encore beaucoup d’autres. » Cette rencontre n’accorde aucun bonus de combat.

**Contrôle du confessionnal de 3a.3.** Tester une route où le joueur peut obtenir une Malédiction avant le confessionnal. Pour la confession, vérifier qu’un total de 12 laisse le deck et les PV intacts et qu’un total de 13 retire uniquement l’exemplaire choisi et soigne jusqu’à 6 PV. Pour l’écoute, vérifier le passage de 3 à 1 point volé entre les totaux de 13 et 14. Reprendre chaque issue sans nouveau jet ni double effet.

Vérifier le seuil de 32 PV juste avant Absolution, les trois imitations, un vol entièrement bloqué, une bourse de moins de 10 PO et deux prélèvements suivis d’une reprise. Restituer l’or et verser les récompenses une seule fois. Préserver les anciennes aventures.

### Dernier fidèle

**Conception validée le 22 décembre 2026 pour 3a.3.** Chevalier de 76 PV, un corps en cas de victoire. [Silhouette et transformation](ART_DIRECTION.md#dernier-fidèle). La v5 place les trois cierges dans la nef au rang 14, sur une branche facultative de la plage 11 à 14.

> Trois cierges brûlent devant un autel dont la statue a été décapitée. Un homme agenouillé prie depuis si longtemps que la cire a recouvert ses épaules. À côté de chaque cierge repose une petite coupelle de cuivre.
>
> « Il n’entend plus nos prières. Mais il serait impoli de s’arrêter. »

#### Les trois cierges

Afficher le seuil, les chances et les conséquences avant confirmation. Utiliser le D6 hors combat. Une caractéristique élevée peut garantir la réussite. Figer les jets à l’entrée. Conserver les résultats et l’examen déjà tenté à la reprise.

| Choix | Test | Réussite | Échec |
|---|---|---|---|
| Éteindre les trois cierges | DEX + D6 ≥ 14 | Combat avec 1 énergie supplémentaire au premier tour. | Combat normal. |
| Déposer trois offrandes | CHA + bonus de dialogue + D6 ≥ 13 | Une prière remplace la troisième offrande. Payer 10 PO pour la paix. | Payer 15 PO pour la paix. |
| Examiner les inscriptions, une fois | INT + D6 ≥ 15 | Accomplir le rituel pacifiquement et gratuitement. | Garder les autres choix, sans nouvel examen. |
| Respecter son recueillement | Aucun | Repartir librement. | — |

#### Le silence des dieux

- **Dévotion.** Rempart sacré donne 12 armure (35 %), Lance du fidèle inflige 12 dégâts (40 %), Prière soigne 6 PV (25 %), sans dépasser 76. À pleine vie, écarter Prière et répartir les poids au prorata, soit 7/15 et 8/15. Aucune limite de prières consécutives tant qu’il peut se soigner.
- **À 38 PV ou moins**, la transformation remplace l’intention en cours et consomme toute l’action. « Je vous ai attendu. » Il éteint sa flamme. « J’ai assez attendu. » Il gagne 3 Rage, conserve ses autres statuts et perd définitivement ses soins.
- **Désespoir dès l’action suivante.** Désespoir à 12 (50 %), Frénésie à 3 × 3 (30 %) ou Dernier serment à 8 et 8 armure (20 %). Avec 3 Rage et avant les autres modificateurs, afficher 15, 3 × 6 ou 11 et 8 armure.

#### La lanterne et la bénédiction

Les deux issues donnent **La dernière flamme** et le fragment garanti **Dernière bénédiction**. Seule la victoire ajoute un corps, 10 à 15 PO et une carte facultative parmi trois. Remplacer le tirage ordinaire de 30 % par le fragment garanti. La paix donne la révélation exclusive sans récompense de combat.

> « Vous êtes le premier à donner quelque chose depuis que les cloches se sont tues. » Il détache de sa poitrine une petite lanterne. « Prenez-la. Je crois que je peux rentrer maintenant. »

**Colporteur.** Conserver ses deux choix habituels. S’il précède le Fidèle, il confie « Trois pour la nef. Comme chaque matin. Il faudra bien qu’un jour quelqu’un lui dise. » Lors d’une résolution pacifique après cette rencontre, demander qui apporte les cierges. « Le même homme depuis trois cents ans. Il refuse toujours que je le paie. » Aucun avantage mécanique.

**La dernière flamme** est une relique unique conservée jusqu’à la fin de l’incarnation. À la première victoire de chaque monde terminée en vie strictement sous 25 % des PV maximum, récupérer automatiquement 15 PV sans dépasser le maximum. Inclure la victoire d’acquisition. Aucun déclenchement à la défaite ni résurrection. Indiquer si elle reste disponible. Recharger à l’entrée du monde suivant.

> Une petite lanterne dont la mèche semble ne jamais se consumer. « Tant qu’une seule lumière demeure, quelqu’un attend encore. »

**Dernière bénédiction, option B.** Enregistrer le fragment et sa provenance en 3a.3. En 3b, l’activer pour récupérer 6 PV et gagner 8 armure. Même pouvoir pour le Fidèle, la Sœur des cendres et la Veuve aux cent cierges.

## Élites

Le [diagnostic des élites avec QA](ELITES-DECISIONS.md) commence par le Dévoreur de noms. Le tableau et les descriptions qui le suivent donnent les valeurs v7, suivies des changements v8. Le [nouveau compteur du Dévoreur](#dévoreur-de-noms--restitution-validée) s’applique aux nouvelles aventures et au bestiaire.

La carte v3 de 3a.1 propose deux élites. La carte v4 de 3a.2 place trois rencontres distinctes parmi les cinq ci-dessous sur chaque nouvelle carte, dans leurs plages de rangs. Conserver provisoirement 20 à 30 PO par victoire contre une élite. Un itinéraire peut en croiser de zéro à trois. Jamais deux étapes consécutives, jamais deux fois la même élite dans le monde. Au moins une route complète permet de les éviter. Plusieurs branches peuvent en proposer au même rang. L’identité visible dans le laboratoire de test reste cachée sur la carte de l’aventure.

| Rencontre | Étapes | PV | Corps | Fragment | État |
|---|---|---:|---:|---|---|
| Bourreau du cimetière | 4–9 | 78 | 1 | Agonie | Aventure |
| Matrone des fosses | 5–11 | 54 et deux chiens à 20 | 3 | Instinct | Aventure v4 |
| Prieur aux mains liées | 6–13 | 82 | 1 | Souffle | Aventure |
| Dévoreur de noms | 8–14 | 88 | 0 | Lucidité | Aventure v4 |
| Jumeaux du dernier office | 10–14 | 48 chacun | 2 | Souvenir et Fragilité | Aventure v4 |

- **Bourreau.** Aiguiser donne 8 armure. Sentence applique Vulnérabilité 1 pour couvrir l’Exécution du tour suivant (18, soit 27 sous Vulnérabilité). S’il perd au moins 20 PV du fait du joueur pendant la préparation de l’Exécution, elle devient Chanceler et il passe son action. La Récupération qui suit reste un tour de repos. Afficher l’avancement dans l’intention. [Réglage confirmé le 23 décembre 2026](ELITES-DECISIONS.md#cinq-décisions-validées-pour-le-bourreau). La compréhension du compteur reste à vérifier auprès de joueurs.
- **Matrone.** Un Chien de fosse de chaque côté. Avec ses chiens, elle peut les soigner de 5 (30 %), leur donner 1 Rage au plus une fois tous les trois tours (25 %), leur donner 7 armure (25 %) ou infliger 9 dégâts (20 %). Chaque chien qui meurt lui donne 2 Rage. Sans chiens, Deuil sauvage consomme sa prochaine action puis elle alterne 4 × 3, 12 et 8 armure. Si elle tombe la première, ses chiens perdent seulement la Rage qu’elle leur avait donnée. Pas de renforts.
  - [Réglage validé le 23 décembre 2026](ELITES-DECISIONS.md#décisions-validées-pour-la-matrone), en v8. Après la perte des deux chiens, Rafale passe de 4 × 7 à 4 × 6 avec les 4 Rage. Massacre reste à 16. Le joueur découvre les conséquences de ses choix en combat. Ne pas les expliquer à l’avance au survol.
- **Prieur.** Vœu de silence applique Entrave. Suivent Prière douloureuse à 12, Vœu de faiblesse pour deux tours, Châtiment à 5 × 3 et Recueillement pour 10 armure. S’il reste au moins 1 énergie à la fin du tour du joueur, le Prieur perd 6 PV à travers son armure, une seule fois. Cette perte peut l’achever avant son action. [Réglage confirmé le 23 décembre 2026](ELITES-DECISIONS.md#cinq-décisions-validées-pour-le-prieur).
- **Dévoreur.** Vole 3 points au meilleur score, frappe à 12, recalcule le meilleur score pour en voler 3, gagne 10 armure, puis inflige 18 en restituant les vols. En v7, le compteur avance dès les premiers PV retirés par le joueur, même sans vol actif. Chaque tranche de 25 PV rend le plus ancien vol s’il en reste un. Garder l’excédent et tout restituer au décès.
- **Jumeaux.** Le Scribe ajoute à la défausse une **Culpabilité** (1 énergie pour l’épuiser, −3 PV si elle reste en main en fin de tour, temporaire), donne 7 armure aux deux frères puis frappe à 8. Le Raturier inflige 9, vole 2 au meilleur score sans cumul puis frappe à 4 × 3. Le survivant consacre une action à déchirer le registre, gagne 2 Rage et 10 armure. Si les deux meurent dans le même tour, aucune transition. Aucune résurrection.

Après cette action de transition, le survivant répète le cycle suivant. Les valeurs sont indiquées avant les 2 points de Rage gagnés en déchirant le registre.

| Action | Scribe survivant | Raturier survivant |
|---|---|---|
| 1 | Ajoute à la défausse une **Culpabilité** (Malédiction temporaire, 1 énergie pour l’épuiser, −3 PV hors armure si elle reste en main en fin de tour). | Frappe à 12. |
| 2 | Frappe à 10 et gagne 6 armure. | Frappe à 4 × 3. |
| 3 | Frappe à 14. | Frappe à 8 et gagne 8 armure. |

Avec les 2 points de Rage, la première frappe du Raturier atteint 14 et sa Lacération 4 × 5. Le Scribe commence par une action sans frappe, puis attaque à 12 et 16. Le [diagnostic de l’ordre des cibles](ELITES-DECISIONS.md#jumeaux-du-dernier-office) porte sur ces valeurs jouables.

**[Décisions du 23 décembre 2026](ELITES-DECISIONS.md#cinq-décisions-validées-pour-les-jumeaux) · En v8.** Seule modification des dégâts pour la Sentence du Scribe survivant à 12 de base, soit 14 avec la Rage, en gardant ses 6 d’armure. Au survol de chaque frère, indiquer ce qui attend le joueur s’il l’élimine. Le Raturier survivant déchire le registre puis frappe à 14. Le Scribe survivant déchire le registre puis lance Accusation avant sa première frappe. Laisser au joueur le choix de sa cible.

### Dévoreur de noms · Restitution validée

**23 décembre 2026 · En v8, [comparaison avec la v7](RESULTATS-3a5b2b.md).** Le joueur valide cinq décisions à la suite du [diagnostic des vols](ELITES-DECISIONS.md#dévoreur-de-noms).

1. Garder **88 PV** pour le premier essai.
2. Garder les deux vols de **3 points**. Recalculer la caractéristique effective la plus élevée à chaque vol, avec le départage existant.
3. Compter les PV effectivement retirés par le joueur **uniquement si au moins un vol est actif**. Le compteur reste à zéro avant le premier vol et revient à zéro dès que le dernier vol est rendu, quelle que soit la cause. Un second vol ne remet pas à zéro le progrès déjà acquis. À chaque palier, rendre le plus ancien vol. Conserver le surplus uniquement s’il reste un vol.
4. Garder les paliers de **25 PV**, les frappes à **12 et 18**, les **10 d’armure** et l’ordre des actions. Restitution et la mort rendent toujours l’ensemble des vols restants.
5. Comparer ce changement seul au témoin v7 à états d’entrée identiques. Mesurer le temps sous vol, les cumuls, les restitutions, les frappes du tour 5, les PV nets perdus et les défaites par profil et classe avant de décider d’un autre seuil ou cycle.

**Cas à tester.** Retirer 23 PV avant le premier vol puis 2 PV après doit laisser le compteur à 2 et le vol actif. Avec deux vols actifs, un compteur à 24 puis 8 PV retirés rendent le premier vol et laissent 7 au compteur. Avec un seul vol actif, le même impact rend le vol et laisse zéro. Vérifier aussi le blocage, les paliers multiples, la restitution du tour 5, le décès et une sauvegarde suivie d’une reprise. Préserver la lecture des combats v7 et faire correspondre l’aperçu à la règle du combat en cours.

## Boss du monde 1

Un seul boss par graine, trois chances égales au départ. Annoncer son identité dès l’entrée dans le monde. Isoler son tirage des autres rencontres. Une brève introduction et une entrée évolutive du Registre sont prévues. Aucun retour à la vie, aucune immunité générale aux statuts, Contrats ou critiques. Un corps et un fragment garanti par boss. De la v3 à la v5, le Grand Sonneur est la seule finale des nouvelles aventures. Le tirage des trois boss est jouable en v6. Les anciennes cartes gardent leur finale historique. La victoire consigne le fragment. Le choix de récompense attend 3a.5.

### Abbé sans visage · 175 PV · fragment Souvenir · fiche

**Règles jouables depuis la v6**, conservées en reprise v7. Pour la v8 et le bestiaire voir le [réglage v8](#registre-de-labbé--réglage-validé).

La salle des noms. Mitre très haute, robe noire brodée d’or usé, visage vide, parchemins aux manches, registre tenu par des mains d’encre et plume démesurée.

1. Lecture du registre donne 12 armure. Rature efface un exemplaire puis inflige 6. Plume acérée frappe à 5 × 3. Correction donne 8 armure et applique Faiblesse 1.
2. Puis Rature (30 %), Plume acérée (30 %), Sentence à 16 (25 %) ou Correction (15 %). Exclure Rature si trois exemplaires sont déjà effacés.
3. L’effacement vise la défausse puis la pioche, jamais la main, les quêtes, les Malédictions ou les exemplaires épuisés. Les trois emplacements sont consultables. À partir du premier effacement, chaque tranche de 25 PV retirés rend directement en main le plus ancien exemplaire. Tout rendre en fin de combat.
4. À 87 PV ou moins, Une page manquante remplace l’action. Le registre est déchiré, les cartes effacées retournent à la défausse et l’Abbé gagne 2 Rage. Plus d’effacement.
5. Souvenirs parasites (20 %) ajoute à la défausse deux **Oublis** (Malédictions temporaires, 0 énergie, défausser une autre carte au choix puis épuiser cet exemplaire). Encre noire (30 %) inflige 4 × 4, Déchirement (30 %) inflige 18 et Dernière correction (20 %) donne 10 armure et Vulnérabilité 1.

#### Registre de l’Abbé · Réglage validé

**23 décembre 2026 · Option A « Le savoir volé » · En v8.** Sur les [254 combats intermédiaires de référence](COURBE-3a5b2a.md#élites-et-boss-en-v7), le registre ne dépasse jamais un exemplaire dans 247 combats. Il est vide lors de 224 des 252 transitions résolues. Le joueur valide une menace liée aux cartes encore retenues.

| Action | Version jouable | Cible validée |
| --- | --- | --- |
| Rature | Un effacement puis 6 dégâts | Jusqu’à deux effacements distincts puis **6 dégâts au total**, même sans cible admissible |
| Restitution | Une carte en main par 25 PV retirés | Une carte en main par **35 PV** effectivement retirés à l’Abbé |
| Une page manquante | À 87 PV ou moins, déchirure et 2 Rage | Même seuil et même Rage. Ajouter **6 armure par exemplaire encore effacé** au moment de la déchirure |

Conserver ses 175 PV, les 12 d’armure de Lecture du registre, les trois places du registre, les autres intentions, leurs poids et leurs dégâts. Pour chaque effacement, choisir au hasard dans la défausse admissible puis, si nécessaire, dans la pioche. Respecter les exclusions existantes. Si une seule place ou une seule carte est disponible, effacer un seul exemplaire. Conserver l’exclusion de Rature du tirage quand le registre est plein.

Compter les pertes de PV tant que le registre contient au moins une carte. Rendre la plus ancienne directement en main, conserver le surplus et remettre le compteur à zéro quand le registre se vide. Un impact qui franchit aussi le seuil de phase peut donc réduire la future armure.

À la résolution d’Une page manquante, compter les exemplaires **après les restitutions et avant de vider le registre**. Zéro, un, deux ou trois exemplaires donnent respectivement 0, 6, 12 ou 18 armure supplémentaire. Les exemplaires restants rejoignent la défausse. L’Abbé gagne toujours 2 Rage et cesse d’effacer. Aucun dégât direct à la transition.

La [recette](RESULTATS-3a5b2b.md) compare séparément le second effacement, le seuil de 35 PV et l’armure, puis leur cumul à graines identiques. Contrôler les seuils 34, 35 et 70 PV, le dernier emplacement libre, le mélange défausse et pioche, la prévision du gain d’armure et une reprise juste avant la déchirure.

### Veuve aux cent cierges · 145 PV · fragment Dernière bénédiction · fiche

Disponible depuis la v6 et dans le bestiaire. **Réglage confirmé le 23 décembre 2026.** Les [cinq décisions validées](VEUVE-DECISIONS.md#cinq-décisions-validées) maintiennent les valeurs ci-dessous. La diversité des choix du pilote et la lisibilité de la Rage et du Dernier deuil feront l’objet de vérifications distinctes.

La chapelle des absents. Voiles de deuil, couronne de cire, longues manches et silhouettes spectrales dans les plis. Distinguer les petites flammes des trois invocations ciblables.

1. **Départ seule.** Au premier tour, Allumer les derniers cierges invoque le Père, la Mère et l’Enfant, chacun à 14 PV. Pas d’autre invocation. Au tour 2, Étreinte inflige 10. Les cierges commencent à agir à cette deuxième phase ennemie.
2. Chaque phase, le Père donne 6 armure à la Veuve, la Mère la soigne de 4 et l’Enfant frappe à 4. Intentions séparées, ni cadavre, ni prime, ni fragment, ni gain individuel. Chaque destruction donne 1 Rage à la Veuve à sa prochaine sélection d’intention et déclenche une courte réaction sans bloquer l’action.
3. À partir du tour 3, Étreinte à 10 (35 %), Larmes brûlantes à 3 × 3 (30 %), Protection maternelle pour 6 armure à chaque cierge (15 %) ou Lamentation pour Faiblesse 1 et 8 armure (20 %).
4. À 60 PV ou moins ou à la destruction du dernier cierge, Le dernier deuil absorbe les cierges restants. Chaque absorption restaure 8 PV sans Rage. Selon le nombre détruit de 0 à 3, le soin vaut 24, 16, 8 ou 0 PV.
5. Hurlement à 14 (35 %), Mains des disparus à 3 × 4 (30 %), Désespoir pour Vulnérabilité 1 (15 %) ou Cendres à 8 et 10 armure (20 %).

### Grand Sonneur · 190 PV · fragment Dernier glas · aventure

**Réglage confirmé le 23 décembre 2026.** Les [six décisions validées](SONNEUR-DECISIONS.md#six-décisions-validées) maintiennent les règles ci-dessous. Les deux améliorations du pilote sont actives en mode `modern`. Voir [les mesures du Pilleur](RESULTATS-3a5b2b.md).

Sommet du beffroi. Masque de bronze, cloche monumentale sur les épaules, chaînes et cordes, battant utilisé comme marteau. Les fissures de la seconde phase laissent passer une lumière froide.

- Chaque carte jouée, même gratuite, ajoute 1 charge de Résonance, maximum 10. Les fragments et les activations automatiques d’artefacts ne comptent pas. Un tour volontairement terminé sans jouer de carte dissipe toutes les charges avant la phase ennemie.
- Le prochain glas gagne 2 dégâts par charge, puis remet le compteur à zéro. Afficher les charges et le prochain glas en permanence. Avec 3, 3 puis 2 cartes jouées, le premier glas atteint 22 avant les autres modificateurs.
- Premier cycle, Balancement pour 10 armure, Coup de battant à 10, Premier glas à 6 de base, Silence passe.
- À 95 PV ou moins, La cloche fendue remplace l’action, efface la Résonance et donne 1 Rage. Pas d’attaque pendant la transition.
- Deuxième cycle, Volée de bronze à 4 × 3, Deuxième glas à 8, Balancement pour 12 armure, Dernier glas à 10. Ajouter Rage par impact et charges aux glas.

## Arbitrages des finales · 3a.4

Les treize recommandations sont validées le 22 décembre 2026. Les deux nouvelles finales et le tirage sont jouables sur `main` depuis [3a.4](Veille-3a4.md).

1. L’Abbé efface au hasard un exemplaire admissible de la défausse, puis de la pioche si nécessaire. Respecter les exclusions de sa fiche.
2. Montrer trois emplacements au-dessus du registre, consultables au survol, et les dégâts restants avant restitution.
3. Sans cible valide, Rature inflige quand même 6 dégâts.
4. Tant que le registre contient une carte, compter les PV réellement retirés. À chaque tranche de 25, restituer le plus ancien exemplaire en main. Conserver le surplus entre restitutions et remettre le compteur à zéro quand le registre est vide.
5. **Oubli** · Malédiction temporaire à 0 énergie. Défausser une autre carte au choix puis épuiser cet exemplaire. Jeu impossible sans autre carte à défausser.
6. Résoudre la Veuve puis le Père, la Mère et l’Enfant. L’intention active indique qui agit. Depuis [3a.8a](Veille-3a8a.md), la Veuve garde sa place au fond dès le premier tour. Du héros vers la Veuve, les invocations occupent les places du Père, de la Mère puis de l’Enfant.
7. Le dernier deuil remplace l’intention et consomme l’action. Les cierges sont absorbés avant de pouvoir agir.
8. Résoudre toute l’attaque de zone avant le décompte des cierges détruits, la Rage et la transformation.
9. À la mort de la Veuve, éteindre les cierges sans soin, action ni gain supplémentaire.
10. Si le personnage porte La dernière flamme, faire réagir la Veuve sans effet mécanique.
11. Donner à chaque boss une entrée animée d’environ deux secondes avec nom, titre et réplique, que le joueur peut passer.
12. Dès le sanctuaire, afficher le portrait, le nom et un indice sur la mécanique du boss tiré pour que le joueur prépare son deck.
13. Réserver les récompenses spéciales de boss à 3a.5. Les pouvoirs des fragments restent prévus en 3b.

## À préparer avant la carte définitive

Distinguer les essais au deck de départ et la difficulté d’un affrontement de fin de monde avec un deck construit. Les fréquences définitives des groupes restent à éprouver. Le scénario complet, les gains spéciaux, les fragments et le Registre dépassent le lot 3a.2. Le dialogue du Grand Sonneur au sujet du [Battant rouillé](#victoire-et-suite-de-la-quête) est validé. L’interaction du médaillon avec la Veuve reste une piste narrative. Toute modification des anciennes offres, rencontres et sauvegardes doit prévoir leur relecture.
