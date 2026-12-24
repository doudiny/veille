# Veille · Chemins de l’abbaye · 3a.7b

Le 24 décembre 2026, le joueur valide les six recommandations après réception de [la carte verticale](Veille-3a7a.md). Il demande le commit documentaire puis le développement avec les trois agents. Il valide ensuite la version jouable et demande son [intégration sur `main`](PROGRESS.md).

## Six décisions validées

1. **Lignes droites.** Viser au plus trois déplacements consécutifs sur la même colonne. Tolérer exceptionnellement un quatrième pour préserver la cohérence. Les [mesures v8](EXPLORATION.md#tracés-de-référence-en-v8) montrent que couper des liens seuls isolerait des lieux. Rediriger des liaisons entre colonnes voisines, à des rangs variables, sans croisement ambigu.
2. **Convergences.** Conserver quatre départs distincts. Garantir au moins trois itinéraires sans salle commune entre le départ et le boss. Deux branches peuvent se rejoindre puis se séparer. Aucun lieu ordinaire inaccessible, aucune impasse, aucune dépendance au secret pour atteindre le sommet.
3. **Engagement.** Viser trois à quatre étapes de séparation aux embranchements importants. Garder des bifurcations courtes. Une décision peut engager le joueur entre des services, un événement ou un risque. Éviter les fausses bifurcations qui se referment obligatoirement au pas suivant avant les deux derniers rangs.
4. **Passages imposés.** Deux déplacements consécutifs sans choix au maximum, hors entrée finale du boss. Une [élite peut être imposée](ELITES-DECISIONS.md#trois-ou-quatre-étapes-visibles). Aucun avertissement spécial, détour garanti ou nom d’élite révélé à l’avance.
5. **Richesse des décisions.** Comparer les deux versions sur les mêmes 1 000 graines et mesurer les objectifs moyens du tableau ci-dessous. Garder les carrefours répartis dans les trois parties de l’abbaye.
6. **Contenu et reprise.** Seules les liaisons changent. Réserver la carte v9 aux nouvelles aventures. À graine égale, conserver les quinze étapes, les salles, les services, les événements, les rencontres et le boss de la v8. Garder le catalogue 7, les règles des combats, les récompenses et le pilote. Préserver intégralement les cartes v1 à v8 et leurs reprises.

## Croisements sans bifurcation

Le 24 décembre 2026, le joueur précise que les chemins peuvent se croiser sans afficher de pont. Les traits se croisent directement. Aucun symbole de jonction, aucune salle ni destination supplémentaire, aucun changement de voie à l’intersection. Cette précision remplace le premier essai avec un pont dessiné.

À positions constantes, les deux chemins extérieurs resteraient continus sans croisement. Utiliser au besoin les colonnes occupées voisines. Vérifier la lisibilité des trajets en vue rapprochée, en vue complète et sous la brume. Le passage secret ne doit produire aucun indice à travers les traits.

## Mesures par trajet

| Indicateur | Référence v8 | Cible v9 |
|---|---:|---:|
| Décisions à plusieurs sorties | 10,60 | ≥ 10 |
| Dont décisions offrant des catégories différentes | 6,72 | ≥ 6,5 |
| Carrefours à trois sorties | 2,30 | ≥ 2 |
| Événements | 4,32 | 4 à 5 |

Graines 1 à 1 000, même poids par graine, sorties locales équiprobables sur 15 déplacements, sans simuler la survie. Calculer les moyennes en propageant la probabilité de visite. Mesurer le réseau ordinaire avec la sacristie fermée et contrôler le secret séparément. Relever les segments droits, convergences, engagements, solutions de secours et éventuels écarts. Les cibles moyennes ne sont pas des quotas par carte.

## Version intégrée

Les [résultats de la comparaison](EXPLORATION.md#chemins-de-la-v9) atteignent les quatre objectifs moyens. Les départs, les salles et leurs positions sont inchangés. À la graine 2, les liens 6a → 7b et 6b → 7a se croisent sans former de jonction. Pour les observer, voir les [commandes d’essai](../../README.md#chemins-de-labbaye--3a7b).

## Recette

Contrôler le déterminisme, les reprises et les branches du puits, la sacristie, le beffroi et les accès aux rencontres facultatives. Préserver l’absence d’indice sur les détours manqués. Vérifier la conservation du contenu des lieux et des flux aléatoires. Aucun changement aux règles de visibilité de 3a.7a.

Sur profils isolés, exécuter le démarrage et la régression Godot 4.8, puis examiner la carte rapprochée et complète au départ, après un embranchement et près du boss à 1280 × 720, 1600 × 900 et 1920 × 1080. Documenter les mesures et les captures avant réception par le joueur.
