# Veille · 2c.1 bis · Refaire les itinéraires de l’abbaye

## Mission du Codex principal

Après les essais de 2c.1, la carte est trop étroite. Les bifurcations se referment immédiatement. Intervenir avant les catalogues 2c.2. Lire AGENTS.md, EXPLORATION.md, la roadmap et le suivi. Préserver les modifications locales et les ressources de la session Design. Veille-Carte.html est une étude de cadrage à données fixes. Ne pas en importer les salles, la densité, le hasard ou les commandes de démonstration.

## Contrat avec Codex Design

Le Codex principal possède abbey.gd, journey.gd, abbey_view.gd, main.gd, les données, les tests métier, les sauvegardes et l’intégration finale. Design livre dans un autre worktree ou un dossier de relais les composants autonomes de veille_visuals/cartography/ et veille_visuals/enemies/. Ne pas éditer ces composants en parallèle. Le principal peut utiliser un rendu provisoire dans un emplacement distinct pendant leur préparation. Ne pas remplacer les écrans de journal, événements ou récompenses en intégrant le composant.

Interface de présentation commune proposée pour Godot 4.8, à adapter uniquement dans le raccord du principal. Scène res://veille_visuals/cartography/abbey_map.tscn, racine Control. Méthode present_map(model: Dictionary). Signaux node_requested(id: String) et node_hovered(id: String), chaîne vide en sortie du survol. Le moteur fournit un instantané en lecture seule.

- model contient nodes, edges, boss_label, step, total_steps. Le départ est à 0, le boss à 15.
- Chaque nœud possède id stable de type String, rank entier, x normalisé entre 0 et 1, state parmi current, visited, available, visible, fog, closed, icon et label. icon appartient à start, combat, event, elite, miniboss, forge, shop, rest, shrine, boss, secret ou unknown. Pour le brouillard, transmettre unknown et label vide. Fournir un éventuel indice déjà découvert séparément. Une destination cachée n’est jamais dans cet instantané. L’état du boss peut rester fog avec l’exception explicite de son icône boss et de son nom public.
- Chaque lien possède from, to et state parmi traveled, available, visible, fog, closed. La vue ne décide aucune éligibilité. Seul available émet une demande de voyage. Le moteur revalide puis prend en charge la confirmation et le déplacement. Aucune mutation au survol.
- Vérifier le rendu de secours et l’intégration effective sur le même modèle. Si les actifs arrivent plus tard, fournir un point de raccord documenté et laisser un prototype pleinement jouable.

## 1. Largeur réelle et liberté de décision

Conserver les 15 étapes, les segments de difficulté, le boss connu, les rencontres, les événements et la persistance du lot 2c.1. Une étape correspond à une action sur un lieu. Voici les cibles de réglage proposées pour le nouveau générateur.

- Sept colonnes logiques avec léger décalage visuel déterministe. Quatre départs distincts accessibles sans combat commun obligatoire. Entre cinq et sept lieux ordinaires pour la majorité des rangs 2 à 13, quatre ou davantage aux autres rangs intermédiaires. Garder le rang 14 assez large puis converger sur le boss. N’ajouter ni étape ni récompense en élargissant.
- Construire d’abord trois ou quatre routes principales séparées. Ajouter des bifurcations locales et des liaisons latérales choisies. Maintenir au moins trois itinéraires sans nœud commun entre départ et boss sur les rangs 1 à 14. Aucune salle obligatoire avant le boss. Des branches locales peuvent se rejoindre.
- Viser au moins trois carrefours à trois sorties par carte, répartis entre début, milieu et fin. Viser au moins deux carrefours à trois sorties sur un parcours médian. Une section à sortie unique peut donner du poids à une décision. Éviter trois déplacements forcés consécutifs avant le boss. Ne pas connecter tous les voisins mécaniquement.
- Une bifurcation importante doit permettre des parcours restant distincts au moins trois étapes. Mesurer aussi les fausses bifurcations, quand tous les enfants mènent forcément au même lieu suivant. Les exclure avant les deux derniers rangs. Assurer à chaque zone des différences de services, risque ou contenu narratif entre routes. Mesurer la diversité des suites de catégories sur trois étapes, au-delà du nombre total de chemins.
- Aucun croisement ambigu entre deux liens. Un croisement jouable est un véritable nœud. Tout lieu doit être atteignable et avoir une suite jusqu’au sommet. Génération bornée avec validation et repli valide documenté. Si une cible de réglage s’avère irréalisable, publier la mesure et la cause.
- Conserver en moyenne quatre à cinq événements sur les parcours joués, sans imposer ce quota sur chaque branche. Les étapes 2, 5 et 8 de La corde des absents peuvent être sur des branches distinctes selon les faits. Ne pas faire du puits ou du beffroi une convergence obligatoire. Tester qu’après le choix proposé au puits chaque suite annoncée possède un trajet valide, même si le joueur peut la manquer. Ne jamais annoncer qu’un choix condamne une quête, y compris dans le journal. Conserver la confirmation neutre.

## 2. Vue d’ensemble et brouillard

Montrer toute la géographie ordinaire du sanctuaire au boss dans le cadrage initial. Les itinéraires éloignés et nœuds neutres restent discernables sous un voile de brume. Aucun accès secret, trait tronqué, décalage dédié ou cible de focus avant découverte. À trois déplacements accessibles ou moins, révéler les catégories par icônes. Le premier déplacement seulement est cliquable. Différencier le parcours effectué, la position et les chemins délaissés. Boss identifié au sommet en permanence. Retirer les étiquettes répétées « Combat », « Événement », etc. Conserver les noms au survol, au focus, en confirmation et dans la légende. L’icône des nœuds neutres doit être distincte du signe des événements.

Prévoir un mode ajusté à la fenêtre et un zoom facultatif centré sur la position, avec retour immédiat à la vue complète. À 720p, vérifier la taille des zones de sélection, l’absence de chevauchement et la place du HUD. Le brouillard ne capte aucun clic. Ne jamais transmettre les noms ou types cachés aux infobulles ou à la navigation clavier.

## 3. Compatibilité et recette

- Versionner le générateur. Conserver intégralement les graphes déjà sauvegardés. Pour une nouvelle aventure, mêmes graines et version donnent mêmes routes, contenus et boss. Séparer le placement graphique de tout tirage métier. Ne pas changer de chemin en redimensionnant ou en chargeant une partie.
- Comparer ancien et nouveau sur 1 000 graines. Relever largeur par rang, sorties par nœud, parcours à trois choix, longueur sans choix, convergences forcées, chemins indépendants, variété des itinéraires, événements et replis. Préciser la pondération. Une simulation de joueurs choisissant uniformément parmi les sorties locales complète le comptage des chemins.
- Tester les graines 1, 2 et 5 sur une nouvelle partie, les trois branches du puits et son évitement, reprise, ancien profil, 15 étapes, zéro fuite d’information sous brouillard. Vérifier au départ, après une bifurcation et près du boss aux trois résolutions habituelles. Rejouer les 16 groupes historiques et documenter toute évolution attendue sans réécrire les références pour masquer une régression.
- Fournir captures avant/après, commande de lancement, graines réellement testées et mesures. Mettre à jour les guides principaux. Aucun développement 2c.2, aucun commit ni push.
