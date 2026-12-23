# Veille · Artefacts · 3a.6a

**Décisions du 23 décembre 2026.** Le joueur valide les six recommandations et retire la barre de la carte du monde. Il valide ensuite le lot jouable, la rangée et les six illustrations, désormais affichées par défaut. [Feuille de route](ROADMAP.md#3a6a--artefacts) · [Suivi](PROGRESS.md) · [Règles de progression](Veille-3a5c2.md)

## Le choix au sanctuaire

Après le choix du corps, proposer trois artefacts distincts. Tirer un des trois objets de départ historiques et deux autres communs accessibles à la classe et au profil. Le joueur en emporte un. Conserver le même choix et le même ordre quand il revient sur ses pas. La consultation et les animations ne tirent rien. Le choix ne devient définitif qu’à l’entrée en aventure.

## Une seule famille de 25 artefacts

Les [trois objets historiques](../../data/start.json) deviennent communs. Ceux que le joueur n’a pas pris peuvent revenir dans les récompenses autorisées. Un objet possédé ne revient jamais.

| Objet | Effet au départ ou en cours de traversée |
| --- | --- |
| Cœur de cire | +8 PV maximum et +8 PV actuels dès l’acquisition, une seule fois. |
| Cloche fendue | Pioche une carte supplémentaire au premier tour de chaque combat. |
| Fil d’argent | +2 aux tests de dialogue à partir de son acquisition. |

Conserver les [douze modèles de base](../../data/relics.json), les [sept modèles liés aux niveaux](../../data/unlock_relics.json) et les trois objets exclusifs des [rencontres événementielles](Veille-3a3b.md). L’élite garde une offre à prendre ou laisser. Le boss garde trois propositions et un seul choix. Pas de relance ni d’artefact ordinaire après un combat classique. Conserver les noms propres et les clés historiques. Les offres déjà enregistrées restent identiques.

## Une rangée visible pendant le jeu

Afficher tous les objets simultanément en haut du combat, des événements et des récompenses. **Sur la carte du monde, masquer la barre.** L’inventaire détaillé reste consultable. Mettre l’objet de départ à gauche, puis les autres dans l’ordre d’obtention. Viser 44 pixels par icône et réduire l’espacement puis la taille si nécessaire. Aucun défilement, aucune pagination, aucun plafond de possessions.

Au survol, montrer nom, rareté ou provenance événementielle, effet et origine. Le clic ouvre l’inventaire. Garder les intentions, les points de vie, les commandes et la file d’incantations accessibles aux trois formats.

## Acquisition et activation

À l’acquisition, enregistrer le gain immédiatement. Sur environ 0,45 seconde, agrandir légèrement l’objet puis réduire l’icône le long d’une courbe vers son emplacement. Terminer par un léger rebond et une lueur dorée. Si la carte suit, achever le mouvement sur l’écran d’origine avant de masquer la barre. Un refus, une simple sélection et une reprise ne rejouent pas l’acquisition.

Une pulsation lumineuse et un léger agrandissement signalent l’effet réel. Assombrir un usage consommé pour le combat. Rendre sa couleur à un effet renouvelable au tour suivant. Afficher un compteur pour les cumuls. Laisser les bonus permanents éclairés. Prévoir une restitution sobre en mode effets réduits.

## Équilibrage et vérification

Conserver les valeurs et les probabilités de rareté. La nouvelle composition des offres peut modifier la difficulté. Revoir les taux de victoire après les changements des événements et des soins. Ne pas engager les lots suivants.

- Tester les offres de chaque classe et les accès par niveau, les doublons, la compatibilité des sauvegardes et les reprises avant et après chaque gain.
- Comparer notamment le Cœur à PV entamés, la Cloche au tour suivant puis au combat suivant, et les jets de dialogue précédant et suivant le Fil. Vérifier l’historique après la reprise.
- Vérifier en fenêtre la rangée complète, les détails, l’arrivée et le refus, les activations et l’absence de barre sur la carte à 1 280 × 720, 1 600 × 900 et 1 920 × 1 080. Utiliser des profils isolés.

## Repères de recette du 23 décembre

Les [cas de départ](../../tests/artifact_rewards.gd) couvrent 34 profils, chacun sur les graines 1 à 64. Les [reprises](../../tests/artifact_saves.gd) comparent l’éligibilité, le soin d’ouverture réellement reçu, l’absence de répétition et les historiques antérieurs. Les [combats](../../tests/artifact_combat.gd) comparent le gain et le refus, les jets de dialogue et la finale.

| Objet historique | Graine et salle d’élite | Graine de finale |
| --- | --- | --- |
| Cœur de cire | 13, salle 6f | 48 |
| Cloche fendue | 6, salle 5f | 2 |
| Fil d’argent | 2, salle 4f | 19 |

Le [parcours en fenêtre](../../tests/artifact_visuals.gd) compare le document en mémoire et celui sur disque pendant le mouvement. La rangée de 25 icônes est une mise en situation de charge avec quatre incantations. Aucun profil ne reçoit l’ensemble des objets. Les parcours raccourcissent certains combats pour observer les récompenses. Ils ne mesurent pas le taux de victoire.

Voir aussi les [commandes du README](../../README.md#artefacts--3a6a) et le [statut des six dessins](ART_DIRECTION.md#artefacts--3a6a).
