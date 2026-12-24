# Veille · Carte verticale de l’abbaye · 3a.7a

Le 24 décembre 2026, le joueur valide les six recommandations et demande de lancer ce lot avec les trois agents. La [feuille de route](ROADMAP.md#3a7a--carte-verticale) sépare la navigation des modifications du graphe prévues en 3a.7b.

## Six décisions

1. **Échelle.** Tripler la hauteur utile entre le sanctuaire et le sommet. Montrer environ six à sept rangs à la fois en vue rapprochée, avec des icônes plus grandes. Garder les quinze étapes.
2. **Cadrage initial.** Ouvrir sur le personnage dans le quart inférieur de la carte et dégager ses quatre prochaines étapes. Adapter le cadrage aux limites de la carte, particulièrement à l’approche du boss.
3. **Navigation.** Accepter la molette et le glisser-déposer, même si le geste débute sur un lieu. Un déplacement supérieur à 8 pixels annule le clic pour tout le geste, même après retour au point de départ. Un seul clic sur une sortie accessible suffit toujours. Le double clic ne traverse pas les écrans.
4. **Orientation.** Conserver « Vue complète » et ajouter « Recentrer sur moi ». Revenir sur le personnage après chaque salle. La vue complète facultative remplace l’ancien cadrage initial obligatoire de [2c.1 bis](Veille-2c1-bis.md#2-vue-densemble-et-brouillard).
5. **Brume.** Les chemins et les nœuds neutres restent discernables au loin sous une nappe légèrement mouvante. La brume se dissipe progressivement lors de la découverte sans déplacer les lieux. Conserver le registre funéraire du Fossoyeur, du cimetière à la nef, et la [palette de l’abbaye](ART_DIRECTION.md). En effets réduits, figer la brume.
6. **Informations.** Garder le panneau du boss et les commandes fixes. Sur les branches accessibles, montrer les catégories des quatre prochaines étapes. À la quatrième, afficher uniquement la catégorie, y compris au survol et au clavier. Conserver les indications connues aux trois premières. Seule la prochaine étape est jouable.

## Limites

La [décision sur les élites](ELITES-DECISIONS.md#trois-ou-quatre-étapes-visibles) reste applicable. Le boss est public. L’identité de l’élite reste secrète jusqu’au combat. Une élite peut être imposée sans détour garanti ni avertissement. Un secret non découvert est entièrement absent, y compris ses liens et sa légende. Au-delà de quatre déplacements, la vue complète, la brume, les infobulles et le focus respectent les mêmes restrictions.

Garder le raccourci des artefacts sans la rangée sur la carte. Ne modifier ni la génération des chemins, ni les rencontres, ni l’équilibrage, ni la stratégie du pilote. Une reprise utilise le graphe et les tirages enregistrés. Parcourir la carte sans voyager conserve la sauvegarde et les générateurs.

## Version validée le 24 décembre 2026

Les deux rendus partagent les commandes et le filtre des lieux. La vue rapprochée espace les rangs de 107,4 pixels logiques, la vue complète de 35,8. La molette vers le haut et le glissement vers le bas permettent de remonter vers le boss. Les touches Page précédente et Page suivante déplacent la vue de quatre rangs. Le Journal conserve le cadrage au retour.

La dissipation de la brume dure 0,60 s, ou est immédiate si les effets sont réduits. La version intégrée sur `main` conserve le générateur de l’abbaye v8. Voir le [parcours de vérification](../../README.md#carte-verticale--3a7a).

## Recette

Comparer les deux rendus, les anciennes cartes et les nouvelles sur profils isolés. Vérifier départ, carrefour, secret du puits, salles spéciales, approche du boss, reprise et choix au clavier. Essayer le clic, le double clic, un déplacement de 8 pixels puis un de 9, le retour sur le sceau, le défilement aux butées et la navigation sous une fenêtre de consultation. Contrôler les informations des quatrième et cinquième étapes.

Godot 4.8 standard avec assertions, démarrage, régression complète et essais en fenêtre en 1280 × 720, 1600 × 900 et 1920 × 1080. Les résultats et l’état de la livraison sont consignés dans le [suivi](PROGRESS.md).
