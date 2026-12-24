# Veille — Univers et incarnations

Décisions de conception du 18 décembre 2026 • Dossier de conception du projet local. Le duel du lot 1 a été réalisé et testé par Yann dans son dépôt. Ce complément documente la suite sans remplacer son code.

## Le cycle

Depuis plusieurs siècles, la mort fonctionne mal. Les défunts reviennent et certains esprits passent de corps en corps. Au sanctuaire, le Fossoyeur présente trois dépouilles à une âme prisonnière du cycle. Le joueur choisit celle qu’il habitera, puis l’un de trois artefacts. Le corps change à chaque mort. L’âme garde des souvenirs et quelques habitants la reconnaissent malgré son nouveau visage.

Fantasy gothique avec des peuples issus de la fantasy traditionnelle. Décors dessinés en 2D, silhouettes lisibles, lumière contrastée. Les lieux et les objets racontent la catastrophe. L’humour noir vient surtout des personnages qui ont eu des siècles pour s’habituer à la mort. Écrire nos propres dialogues, histoires, règles et illustrations.

> « Trois corps aujourd’hui. Deux sont encore relativement frais. »

Direction narrative de travail pour concilier les deux pistes proposées — annoncer dès le début le désir de briser le cycle. Laisser le joueur découvrir sa cause, le rôle du Fossoyeur et le prix de la délivrance.

## Sélection des corps

L’âme conserve son identité d’une vie à l’autre. Le joueur exprime sa personnalité par ses décisions. Le corps lui apporte ses caractéristiques et les gestes appris durant sa vie.

Dans l’abbaye, le Fossoyeur présente trois corps de peuples différents. La [progression de classe](Veille-3a5c1.md) commence avec trois Guerriers. Une fois le Reliquaire accessible, chaque classe disponible a un représentant et la graine détermine la classe du troisième corps. Après le déblocage du Pilleur de tombes, chaque classe a son propre corps. Afficher les six caractéristiques finales, le deck et le passif unique de chaque combinaison avant la sélection. Toutes les associations sont possibles entre classes et peuples débloqués.

- Le peuple modifie les caractéristiques et ouvre des options de dialogue.
- La classe détermine le profil de départ, le deck, les cartes accessibles et les voies de spécialisation.
- Le couple peuple et classe donne exactement un passif de départ. Aucun passif racial ou de classe séparé. Aucun trait de personnalité aléatoire.
- Les effets des reliques et de la sous-classe facultative peuvent s’ajouter en cours de partie.

## Présentation du personnage

**Souhaits du joueur du 24 décembre 2026.** Voir le personnage à la sélection et pouvoir consulter les six caractéristiques pendant l’incarnation. Aujourd’hui, le [choix des corps](../../src/main.gd) présente les profils chiffrés. En combat, l’affichage des modificateurs dépend de la classe et des effets actifs.

**Décisions du 24 décembre 2026.** Le joueur valide les six recommandations et [l’ordre de réalisation](ROADMAP.md#sélection-des-corps-et-fiche-de-personnage). [Mon incarnation](Veille-3a8b1.md) précède la sélection des corps.

### Fiche en cours d’incarnation

1. **Accès.** Un bouton « Personnage » et la touche P ouvrent une fenêtre au-dessus de la carte, d’un événement, d’un combat ou d’une récompense. Échap, P ou la croix ramènent au même choix. Conserver la position de la carte, la sélection et le focus. Ne pas relancer de jet ni interrompre un paiement. Pendant une résolution, attendre le prochain état stable.
2. **Lecture immédiate.** À gauche, le personnage en pied, son peuple, sa classe, ses PV actuels et maximum, son or et son passif. À droite, les six caractéristiques dans le même ordre qu’au sanctuaire. Distinguer les valeurs de l’incarnation des valeurs qui ne s’appliquent qu’au combat en cours. Sur la carte, les artefacts restent consultables dans la fiche sans rétablir leur barre sur le trajet.
3. **Détail sur demande.** Sélectionner une caractéristique pour déplier ses sources et leur durée. Séparer le tirage initial, le peuple, les événements, les artefacts, les échanges et les modificateurs temporaires. Garder le bonus de dialogue à part du Charisme. Utiliser les valeurs réellement calculées, y compris pour les vols et les inversions. Aucune information cachée sur les futures rencontres.
4. **Prochain combat.** Montrer les effets en attente avec leur tour, puis les retirer à la résolution. Exemple des [règles de la Nef](Veille-3a8b.md#nef-des-dernières-vêpres--rangs-11-à-14) avec la Rosace, −1 énergie au tour 1, et une partition réussie, +1 aux tours 2 et 3. Avec 3 énergies de base et aucun autre effet, cela donnerait 2, 4 puis 4 énergies. Identifier les sources même lorsque leurs effets se compensent.

Pour les échanges proposés pendant un événement, présenter les valeurs actuelles et l’aperçu séparément. Afficher les PV maximum si la Vitalité change. Consulter une fiche ou annuler l’aperçu laisse le personnage et les offres intacts.

### Les trois corps du sanctuaire

1. **Une seule scène.** Trois niches de pierre éclairées à la bougie. Réutiliser en priorité les apparences de combat, avec des poses de repos distinctes. Même ligne de sol, proportions propres à chaque peuple, silhouette entière et équipement reconnaissable. Les trois offres restent visibles et à leur place.
2. **Comparer sans changer d’écran.** Aligner classe, peuple, PV maximum et six valeurs finales sous chaque corps. Indiquer la meilleure valeur de chaque ligne avec un signe discret, égalités comprises. Le panneau commun au bas de l’écran donne l’effet du passif du corps examiné et l’accès au deck de départ. Le détail du deck rappelle les coûts, quantités et effets calculés pour ce corps. Conserver les niveaux et les conditions de déblocage à part des trois emplacements.
3. **Examiner puis choisir.** Le survol ou le focus éclaire la niche. Un clic sur le corps fixe l’examen sans engager la partie. Le bouton « Choisir ce corps » mène aux artefacts. Revenir conserve les trois corps et les offres déjà tirées. Si une aventure est en pause, conserver « Reprendre l’aventure » en évidence et protéger la reprise.
4. **Mouvement.** Au survol ou au focus, le personnage relève la tête et reprend son souffle. Ses yeux s’éclairent à la sélection. À la confirmation, il avance d’un pas pendant que les autres s’effacent. Conserver les mains attachées aux manches et les prises sur les objets. Avec les effets réduits, garder l’éclairage et le repère de sélection fixes. La lecture et les commandes restent disponibles au clavier et au clic.

**Contrôles à prévoir.** Comparer les trois Guerriers des débuts puis les offres à deux et trois classes. Vérifier les quinze couples de départ, la lecture à 1280 × 720, 1600 × 900 et 1920 × 1080, le retour depuis les artefacts, les aides au survol et la reprise après consultation. Les silhouettes, leurs animations et leur direction artistique devront être validées avant intégration.

## Modificateurs de peuple

Valeurs proposées pour les premiers essais.

| Peuple | Accès | Modificateurs |
|---|---|---|
| Humain | Départ | +1 charisme |
| Elfe | Départ | +2 intelligence, −1 vitalité |
| Nain | Départ | +2 vitalité, −1 chance |
| Orc | Départ | +2 force, −1 intelligence |
| Gobelin | Départ | +2 chance, −1 charisme |
| Vampire | À débloquer | +2 charisme, −1 vitalité |
| Squelette | À débloquer | +2 chance, −1 force |
| Revenant | À débloquer | +2 vitalité, −1 charisme |
| Lycanthrope | À débloquer | +2 force, −1 charisme |
| Sang-maudit | À débloquer | +2 intelligence, −1 chance |

Les peuples ouvrent des choix de récit. Un gobelin négocie avec les bandits de son clan, un squelette traverse le cimetière sans combat, un vampire doit trouver une autre entrée dans la cathédrale. Prévoir une issue accessible à tous.

## Parcours et progression

Le premier monde reste fixe. Les deux premiers boss donnent chacun le choix entre deux destinations. Le troisième conclut la traversée. Des événements en plusieurs étapes traversent les frontières entre mondes.

- À la fin d’une traversée, l’âme conserve l’expérience de la classe jouée. Le Guerrier au niveau 2 ouvre le Reliquaire, puis le Reliquaire au niveau 2 ouvre le Pilleur de tombes. Au bilan de l’abbaye de test, l’abandon confirmé et la défaite conservent l’XP des rangs atteints et du boss éventuellement vaincu. Ces gains restent sur le profil isolé.
- Première mort — le Fossoyeur change de répliques.
- Premier boss vaincu — un peuple devient accessible.
- Première victoire complète — déblocage de la création de classe.
- Victoire avec chacune des trois classes initiales — nouvelle classe.
- Quêtes — peuples et artefacts secrets.
- Cinquième mort définitive — rencontre garantie avec le Fossoyeur et déblocage des souvenirs.
- Victoires répétées — révélations. Des conditions cachées ouvrent la voie au véritable boss final et à plusieurs fins.

## Vérifications pour Codex

Générer Force, Dextérité, Vitalité, Intelligence, Chance et Charisme, puis appliquer les modificateurs une seule fois. Retrouver le passif par le couple d’identifiants de peuple et de classe. Il reste identique pour deux corps de même combinaison, même si leurs caractéristiques diffèrent.

Vérifier 15 associations initiales, puis 30 avec tous les peuples débloqués et les trois classes de base. Signaler tout passif manquant ou dupliqué. Écarter les anciens traits de la génération, de l’interface et des calculs, y compris au chargement d’une ancienne sauvegarde. Préserver les souvenirs et l’historique.

Les effets individuels restent à équilibrer. Pour les classes personnalisées, la règle de sélection du passif reste à définir.
