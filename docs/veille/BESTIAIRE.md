# Abbaye · Adversaires du premier monde

[Essai dans Godot](../../README.md#essayer-le-bestiaire) · [Moteur des rencontres](COMBAT.md) · [Exploration actuelle](EXPLORATION.md) · [Suivi](PROGRESS.md)

## Galerie de test du 22 décembre

Les [vingt-trois entrées](../../src/bestiary_view.gd) incluent désormais **Chœur** avec six ordinaires et trois élites. La Matrone arrive avec ses chiens et les Jumeaux se combattent ensemble. Dans **Aventure**, on peut désormais essayer seul le Guetteur, le Sonneur sans langue, la Sœur des cendres, le Porte-cercueil ou le Sonneur noyé. Ce dernier reste lié à l’événement du puits en aventure. La Sœur attaque seule pour 5 dégâts. Pour voir ses soins en situation, lancer la rencontre de groupe `derniere_procession`. **Cycles** conserve les neuf essais de la première version avec leurs identifiants et leurs sauvegardes.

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

**Lecture.** « Aventure » désigne la carte actuelle. La [distribution v4](../../src/abbey_roster.gd) associe le [chœur](../../data/bestiary_v2.json) aux [cycles existants](../../data/bestiary_v1.json). Les sauvegardes v3 gardent leur [distribution d’origine](../../data/abbey_encounters.json). « Fiche » désigne un adversaire conçu qui attend sa réalisation. Les fragments sont indiqués pour mémoire. Les obtenir ou les jouer relève de leur propre lot. Les nombres d’impacts précèdent les dégâts par impact. Les valeurs sont données avant Rage, autres statuts et protections.

## Lot 3a.2

Le 22 décembre 2026, le joueur valide les [six arbitrages de conception](DECISIONS.md#bestiaire-du-lot-3a2). Le [lot 3a.2](Veille-3a2.md) validé et intégré sur `main` les applique. Le lot couvre la Pleureuse, le Copiste aveugle, le Chevalier du chœur, le Chantre dissonant, le Confesseur et le Saint décapité, ainsi que la Matrone des fosses, le Dévoreur de noms et les Jumeaux du dernier office.

**Mesure de la difficulté.** Introduire les synergies sans augmenter les statistiques existantes. Après intégration, rejouer [les 2 700 parcours](SIMULATION.md) sur les graines 1 à 300 avec les trois profils et les trois classes. Comparer au témoin de 3a.1b par classe, du départ au rang 8, puis au boss et à la victoire. La cible intermédiaire reste proche de 40 % de victoires par départ pour un joueur ayant effectué une dizaine de parties. Les valeurs ci-dessous servent aux essais. Les réglages définitifs relèvent de 3a.5.

**Soutiens.** Les pourcentages de la Pleureuse, du Chantre et de la Matrone sont les poids de départ. À chaque sélection libre, écarter les actions impossibles ou en récupération et répartir leur poids au prorata des actions disponibles. Conserver les ouvertures, réactions et transitions imposées.

**Vols.** Le Copiste, le Dévoreur et le Raturier visent la caractéristique effective la plus élevée au moment de chaque vol. En cas d’égalité, tirer parmi les ex æquo de façon reproductible à partir de la graine. Plusieurs voleurs peuvent agir indépendamment. À la mort de l’un, restituer immédiatement ses seuls prélèvements. Chaque point de Vitalité volé réduit les PV maximum de 2. Plafonner les PV actuels sans toucher aux réserves temporaires. Rétablir le maximum sans soigner à la restitution. Voir les [règles de restitution](MODIFIERS.md#vol-échange-et-pv).

**Malédiction du Confesseur et du Scribe.** **Culpabilité** (Malédiction temporaire, 1 énergie pour l’épuiser) fait perdre 3 PV par exemplaire encore en main en fin de tour, en ignorant l’armure. Une défausse volontaire avant le contrôle de fin de tour évite la perte pour cet exemplaire. La carte suit les interactions habituelles du Mage avec les Malédictions et disparaît à la fin du combat.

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

Chacun de ces trois adversaires laisse un corps. Une victoire ajoute le gain narratif aux récompenses ordinaires. Les branches pacifiques et leurs effets dépendent du scénario.

- **Sonneur noyé, 58 PV.** Trois coups en réponse au puits le réveillent au beffroi, étape 8. Écoulement à 6 et Faiblesse 1, Inspiration pour 8 armure, Glas des profondeurs à 4 × 3, Reflux pour 1 Rage et 6 armure. Une fois dans le combat, exactement trois cartes d’attaque lui infligeant des dégâts dans un tour remplacent l’action par Écouter, sans attaque. Battant rouillé et fragment garanti Écho des profondeurs à la place du tirage. **Le prototype de quête en aventure reste à 28 PV** avec son cycle historique. Prévoir une migration avant de le remplacer.
- **Frère sans visage, 64 PV, fragment Souvenir.** Le confessionnal du cloître peut mener au combat. Confession forcée vole 3 au meilleur score, Jugement inflige 10, Faux témoignage ajoute à la défausse une **Culpabilité** (1 énergie pour l’épuiser, −3 PV si elle reste en main en fin de tour, temporaire), Absolution donne 10 armure et dissipe ses malus. À 32 PV ou moins, Emprunt d’identité consomme une action. Alterner défense à 8 armure et attaque copiée du Guerrier (12 et 6 armure), du Mage (5 × 3) ou du Pilleur (9 et vol de 10 PO). Le Visage de cire évoque une incarnation passée si elle existe.
- **Dernier fidèle, 76 PV, fragment Dernière bénédiction.** Éteindre trois cierges peut provoquer le combat, trois offrandes permettent une rencontre pacifique. Rempart sacré pour 12 armure (35 %), Lance du fidèle à 12 (40 %) ou Prière pour 6 PV (25 %). À 38 PV ou moins, il éteint sa flamme, gagne 3 Rage et perd ses soins. Ensuite, Désespoir à 12 (50 %), Frénésie à 3 × 3 (30 %) ou Dernier serment à 8 et 8 armure (20 %). La dernière flamme restaure 15 PV à la première fin de combat sous 25 % des PV maximum de chaque monde.

## Élites

La carte v3 de 3a.1 propose deux élites. La carte v4 de 3a.2 place trois rencontres distinctes parmi les cinq ci-dessous sur chaque nouvelle carte, dans leurs plages de rangs. Conserver provisoirement 20 à 30 PO par victoire contre une élite. Un itinéraire peut en croiser de zéro à trois. Jamais deux étapes consécutives, jamais deux fois la même élite dans le monde. Au moins une route complète permet de les éviter. Plusieurs branches peuvent en proposer au même rang. L’identité visible dans le laboratoire de test reste cachée sur la carte de l’aventure.

| Rencontre | Étapes | PV | Corps | Fragment | État |
|---|---|---:|---:|---|---|
| Bourreau du cimetière | 4–9 | 78 | 1 | Agonie | Aventure |
| Matrone des fosses | 5–11 | 54 et deux chiens à 20 | 3 | Instinct | Aventure v4 |
| Prieur aux mains liées | 6–13 | 82 | 1 | Souffle | Aventure |
| Dévoreur de noms | 8–14 | 88 | 0 | Lucidité | Aventure v4 |
| Jumeaux du dernier office | 10–14 | 48 chacun | 2 | Souvenir et Fragilité | Aventure v4 |

- **Bourreau.** Aiguiser donne 8 armure. Sentence applique Vulnérabilité 1 pour couvrir l’Exécution du tour suivant (18, soit 27 sous Vulnérabilité). S’il perd au moins 20 PV du fait du joueur pendant la préparation de l’Exécution, elle devient Chanceler et il passe son action. La Récupération qui suit reste un tour de repos. Afficher l’avancement dans l’intention.
- **Matrone.** Un Chien de fosse de chaque côté. Avec ses chiens, elle peut les soigner de 5 (30 %), leur donner 1 Rage au plus une fois tous les trois tours (25 %), leur donner 7 armure (25 %) ou infliger 9 dégâts (20 %). Chaque chien qui meurt lui donne 2 Rage. Sans chiens, Deuil sauvage consomme sa prochaine action puis elle alterne 4 × 3, 12 et 8 armure. Si elle tombe la première, ses chiens perdent seulement la Rage qu’elle leur avait donnée. Pas de renforts.
- **Prieur.** Vœu de silence applique Entrave. Suivent Prière douloureuse à 12, Vœu de faiblesse pour deux tours, Châtiment à 5 × 3 et Recueillement pour 10 armure. S’il reste au moins 1 énergie à la fin du tour du joueur, le Prieur perd 6 PV à travers son armure, une seule fois.
- **Dévoreur.** Vole 3 points au meilleur score, frappe à 12, recalcule le meilleur score pour en voler 3, gagne 10 armure, puis inflige 18 en restituant les vols. Chaque tranche de 25 PV retirés par le joueur rend le plus ancien vol encore actif. Garder l’excédent et tout restituer au décès.
- **Jumeaux.** Le Scribe ajoute à la défausse une **Culpabilité** (1 énergie pour l’épuiser, −3 PV si elle reste en main en fin de tour, temporaire), donne 7 armure aux deux frères puis frappe à 8. Le Raturier inflige 9, vole 2 au meilleur score sans cumul puis frappe à 4 × 3. Le survivant consacre une action à déchirer le registre, gagne 2 Rage et 10 armure. Si les deux meurent dans le même tour, aucune transition. Aucune résurrection.

Après cette action de transition, le survivant répète le cycle suivant. Les valeurs sont indiquées avant les 2 points de Rage gagnés en déchirant le registre.

| Action | Scribe survivant | Raturier survivant |
|---|---|---|
| 1 | Ajoute à la défausse une **Culpabilité** (Malédiction temporaire, 1 énergie pour l’épuiser, −3 PV hors armure si elle reste en main en fin de tour). | Frappe à 12. |
| 2 | Frappe à 10 et gagne 6 armure. | Frappe à 4 × 3. |
| 3 | Frappe à 14. | Frappe à 8 et gagne 8 armure. |

## Boss du monde 1

Un seul boss par graine, trois chances égales au départ. Annoncer son identité dès l’entrée dans le monde. Isoler son tirage des autres rencontres. Une brève introduction et une entrée évolutive du Registre sont prévues. Aucun retour à la vie, aucune immunité générale aux statuts, Contrats ou critiques. Un corps et un fragment garanti par boss. Dans le lot 3a.1, le Grand Sonneur est seul disponible en aventure. Les anciennes cartes gardent leur finale historique. Les gains de boss seront traités plus tard.

### Abbé sans visage · 175 PV · fragment Souvenir · fiche

La salle des noms. Mitre très haute, robe noire brodée d’or usé, visage vide, parchemins aux manches, registre tenu par des mains d’encre et plume démesurée.

1. Lecture du registre donne 12 armure. Rature efface un exemplaire puis inflige 6. Plume acérée frappe à 5 × 3. Correction donne 8 armure et applique Faiblesse 1.
2. Puis Rature (30 %), Plume acérée (30 %), Sentence à 16 (25 %) ou Correction (15 %). Exclure Rature si trois exemplaires sont déjà effacés.
3. L’effacement vise la défausse puis la pioche, jamais la main, les quêtes, les Malédictions ou les exemplaires épuisés. Les trois emplacements sont consultables. À partir du premier effacement, chaque tranche de 25 PV retirés rend directement en main le plus ancien exemplaire. Tout rendre en fin de combat.
4. À 87 PV ou moins, Une page manquante remplace l’action. Le registre est déchiré, les cartes effacées retournent à la défausse et l’Abbé gagne 2 Rage. Plus d’effacement.
5. Souvenirs parasites (20 %) ajoute à la défausse deux **Oublis** (Malédictions temporaires, 0 énergie, défausser une autre carte au choix puis épuiser cet exemplaire). Encre noire (30 %) inflige 4 × 4, Déchirement (30 %) inflige 18 et Dernière correction (20 %) donne 10 armure et Vulnérabilité 1.

### Veuve aux cent cierges · 145 PV · fragment Dernière bénédiction · fiche

La chapelle des absents. Voiles de deuil, couronne de cire, longues manches et silhouettes spectrales dans les plis. Distinguer les petites flammes des trois invocations ciblables.

1. **Départ seule.** Au premier tour, Allumer les derniers cierges invoque le Père, la Mère et l’Enfant, chacun à 14 PV. Pas d’autre invocation. Au tour 2, Étreinte inflige 10. Les cierges commencent à agir à cette deuxième phase ennemie.
2. Chaque phase, le Père donne 6 armure à la Veuve, la Mère la soigne de 4 et l’Enfant frappe à 4. Intentions séparées, ni cadavre, ni prime, ni fragment, ni gain individuel. Chaque destruction donne 1 Rage à la Veuve à sa prochaine sélection d’intention et déclenche une courte réaction sans bloquer l’action.
3. À partir du tour 3, Étreinte à 10 (35 %), Larmes brûlantes à 3 × 3 (30 %), Protection maternelle pour 6 armure à chaque cierge (15 %) ou Lamentation pour Faiblesse 1 et 8 armure (20 %).
4. À 60 PV ou moins ou à la destruction du dernier cierge, Le dernier deuil absorbe les cierges restants. Chaque absorption restaure 8 PV sans Rage. Selon le nombre détruit de 0 à 3, le soin vaut 24, 16, 8 ou 0 PV.
5. Hurlement à 14 (35 %), Mains des disparus à 3 × 4 (30 %), Désespoir pour Vulnérabilité 1 (15 %) ou Cendres à 8 et 10 armure (20 %).

### Grand Sonneur · 190 PV · fragment Dernier glas · aventure

Sommet du beffroi. Masque de bronze, cloche monumentale sur les épaules, chaînes et cordes, battant utilisé comme marteau. Les fissures de la seconde phase laissent passer une lumière froide.

- Chaque carte jouée, même gratuite, ajoute 1 charge de Résonance, maximum 10. Les fragments et les activations automatiques d’artefacts ne comptent pas. Un tour volontairement terminé sans jouer de carte dissipe toutes les charges avant la phase ennemie.
- Le prochain glas gagne 2 dégâts par charge, puis remet le compteur à zéro. Afficher les charges et le prochain glas en permanence. Avec 3, 3 puis 2 cartes jouées, le premier glas atteint 22 avant les autres modificateurs.
- Premier cycle, Balancement pour 10 armure, Coup de battant à 10, Premier glas à 6 de base, Silence passe.
- À 95 PV ou moins, La cloche fendue remplace l’action, efface la Résonance et donne 1 Rage. Pas d’attaque pendant la transition.
- Deuxième cycle, Volée de bronze à 4 × 3, Deuxième glas à 8, Balancement pour 12 armure, Dernier glas à 10. Ajouter Rage par impact et charges aux glas.

## À préparer avant la carte définitive

Distinguer les essais au deck de départ et la difficulté d’un affrontement de fin de monde avec un deck construit. Les fréquences définitives des groupes restent à éprouver. Le scénario complet, les gains spéciaux, les fragments et le Registre dépassent le lot 3a.2. Les interactions possibles du Battant rouillé avec le Grand Sonneur et du médaillon avec la Veuve restent des pistes narratives. Toute modification des anciennes offres, rencontres et sauvegardes doit prévoir leur relecture.
