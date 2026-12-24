# Carte verticale du registre · 3a.7a

[Six décisions de présentation](../../docs/veille/Veille-3a7a.md) · [Direction artistique](../../docs/veille/ART_DIRECTION.md)

## Provenance

Le contrôle [AbbeyMap](abbey_map.gd) réemploie le [registre de l’abbaye](registre.png) et les [sceaux existants](icons/) de Veille, conservés depuis la base `b9fef09`. Les fichiers et leurs réglages d’import restent inchangés. Les ornements, chemins et nappes de brume sont tracés par le script. Aucune image externe.

## Raccord

Le contrôle hérite de [RouteChart](../../src/route_chart.gd). Le rendu exploite les coordonnées et les états de la projection publique sans consulter les salles du monde. La commande de voyage, le panneau latéral et le clavier restent communs aux deux vues.

En vue rapprochée, le cadre découvre le cimetière puis le clocher par un léger défilement du fond. La vue complète reprend le registre entier. Un médaillon distingue le personnage du sceau de la salle. Les sorties ont un cerclage double, deux losanges et un trait continu. Le boss conserve le sceau de cire rouge. Un lieu lointain présente uniquement le symbole neutre.

La lisière suit la rangée sous la brume la plus proche du joueur. Deux nappes au grain déterministe dérivent en sens opposés et reculent à la découverte. Le bruit de présentation garde la graine locale 93 de l’ancien rendu. Avec les effets réduits les nappes restent immobiles et le quatrième rang apparaît immédiatement.