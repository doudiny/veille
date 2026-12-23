# Veille · Contenus par niveau · 3a.5c.2

23 décembre 2026 · Validé et intégré sur `main` à partir de `35c0168`. [État des contrôles](PROGRESS.md) · [Décisions et effets des 28 déblocages](Veille-3a5c1.md#déblocages-des-trois-classes--3a5c2) · [Essais isolés](../../README.md#contenus-par-niveau--3a5c2)

## Ce que gagne le joueur

Le bilan de partie présente les nouveaux contenus à feuilleter, avec illustration, effet et coût ou portée. **Dernier bilan** rouvre le reçu sans ajouter de gain. Un passage de niveau rend un modèle possible au départ suivant. Il ne le place ni dans le deck initial ni dans l’inventaire.

- Aux niveaux 3, 5 et 7, chaque classe ouvre une commune et une rare. Au niveau 10, la marque de maîtrise s’accompagne d’une [nouvelle légendaire](../../data/cards/mastery_v1.json).
- Les [douze artefacts d’origine](../../data/relics.json) restent éligibles. Les [sept nouveaux artefacts](../../data/unlock_relics.json) sont passifs. Les deux du Guerrier s’ouvrent pour toutes les classes. Les deux du Reliquaire demandent de jouer le Reliquaire. Les trois liés aux cadavres sont accessibles au Pilleur. Le Nécromancien attend le lot 4.
- Les niveaux 6 et 9 préparent l’ordre futur des voies. Aucun choix de spécialisation ni passif de voie n’est annoncé au bilan aujourd’hui. L’XP, l’abandon, les douze artefacts initiaux et les poids de rareté gardent leurs règles.

| Classe | Cartes éligibles au niveau 1 | Au niveau 10 | Artefacts à profil complet |
| --- | ---: | ---: | ---: |
| Guerrier | 18 | 25 | 14 |
| Reliquaire | 23 | 30 | 16 |
| Pilleur de tombes | 31 | 38 | 17 |

Ces nombres excluent les cartes de départ et les artefacts réservés aux événements. Le nombre de modèles accessibles n’est pas le nombre de récompenses obtenues.

## Périmètre des sauvegardes

Les nouveaux départs avec progression figent les accès. Une graine personnalisée les consulte sans faire progresser le profil. L’ancienne version de l’abbaye, les duels, les essais indépendants et les aventures déjà en cours conservent leur liste d’origine en l’absence de ces accès. L’historique ne rejoue aucun tirage. Le dernier bilan d’une aventure close avant la mise à jour ne reçoit aucune récompense rétroactive.

La remise du Reliquaire gobelin expire quand la main part en défausse. Avant ce correctif, le jeu pouvait enregistrer la remise sur un exemplaire défaussé pendant la phase ennemie. Le lecteur reconnaît uniquement ce cas historique, puis le combat repris oublie la remise. Le document chargé est préservé. Une remise indue sur une carte de pioche, à la phase du joueur ou sur une défausse des nouveaux départs est refusée.

## Conventions de résolution à éprouver

- L’Éperon du rempart vérifie que l’armure absorbe la totalité de l’attaque, rafale entière comprise. Les PV temporaires ne comptent pas. La riposte précède les autres réactions de carte.
- La Dent en or et l’Aiguille du croque-mort appliquent leurs gains au paiement effectif des cadavres. L’aperçu projette les effets de cette consommation, y compris un éventuel changement de tranche de fortune. Annuler n’utilise aucun déclenchement.
- La vague du Guerrier intervient après le poison de début de tour et avant la perte d’armure. La seconde vague du Reliquaire dépend des autres sorts encore en file au moment de la résolution, y compris un sort prêt qui attend son tour. Le gain d’or du Pilleur exclut les invocations.

## Contrôles

Les [tests métier](../../tests/unlock_checks.gd) comparent les listes, les offres et les reçus, y compris des états incohérents. Les [tests en fenêtre](../../tests/unlock_visuals.gd) ouvrent des profils isolés et parcourent les déblocages. La préparation des profils abrège des combats et certains tests contrôlent la main. Cette recette n’évalue ni la vitesse réelle de progression ni les taux de victoire. Les simulations d’équilibrage restent en pause.

Consulter [l’architecture](ARCHITECTURE.md) et [la provenance des gravures](../../veille_visuals/relics/RELIQUES.md) avant de modifier les listes ou les représentations.
