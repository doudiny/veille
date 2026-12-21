# Veille · Direction artistique de l’abbaye

## Mission pour Codex Design

Réaliser deux livraisons autonomes dans cet ordre. D’abord la carte, le brouillard et les icônes. Ensuite les personnages ennemis et leurs animations. Aller jusqu’aux scènes Godot testables et au dossier de relais. Laisser au Codex principal l’intégration dans les écrans réels. Lire AGENTS.md et le paragraphe « Contrat avec Codex Design » de Veille-2c1-bis.md. Étudier le décor de l’abbaye, le Guetteur, le Guerrier, le Mage C2 et le Déterreur B déjà approuvés. Veille-Carte.html illustre le cadrage et la lecture des chemins. Les dessins définitifs sont à créer.

Travailler dans la session graphique séparée, avec son propre dossier ou worktree et cache Godot. Conserver les changements existants. Si la session partage le répertoire principal, créer un dossier de relais séparé pour le banc d’essai. Limiter les fichiers à livrer à veille_visuals/cartography/, veille_visuals/enemies/ et aux tests de présentation dédiés. Ne pas modifier src/, les catalogues, les scènes de production partagées, les sauvegardes ou la documentation commune. Aucun commit ni push.

## Livraison A · Le plan de l’abbaye

Imagine une carte tracée par le Fossoyeur sur la contre-garde d’un registre funéraire. Le cloître et les pentes du cimetière occupent le bas, le profil effacé d’une nef domine le sommet. Les annotations de la main du Fossoyeur sont rares. L’œil doit d’abord suivre les chemins. Réutiliser les contrastes et proportions du projet. Encre bleu-noir, pierre désaturée, ivoire, ocre de cire, rouge sombre réservé au boss. Aplats nets, hachures regroupées dans les ombres, grain discret. Éviter les ornements symétriques répétés, l’éclairage brillant et les détails minuscules. Créer une composition originale.

### Ce qui doit être livré

1. Une scène Control abbey_map.tscn avec le contrat de présentation du brief principal. Faire fonctionner un jeu de données fictif de 15 rangs, quatre entrées et cinq à sept lieux en largeur. Tester une seconde disposition différente. Les chemins et les nœuds sont placés dynamiquement. Ne pas les peindre sur le fond. Afficher le monde entier au premier regard.
2. Un fond sans texte, des éléments d’architecture sur les marges et un voile de brume indépendant. La brume adoucit les traits éloignés mais garde leurs bifurcations lisibles. Le chemin ne change jamais de place quand le voile recule. Si mouvement, le limiter à une dérive très lente désactivable. Prévoir un rendu immobile pour les tests et les machines modestes.
3. Une famille cohérente de pictogrammes originaux, fichiers sources éditables et ressources importables séparées. Même épaisseur optique et boîte d’ancrage. Prévisualiser à 24, 32 et 48 px. Aucun emoji. Garder le texte hors des images. Utiliser la police Lora du projet pour les intitulés d’interface.
4. Une légende repliable et les infobulles de catégorie au survol et au focus. Masquer les mots répétés sur les nœuds. Faire ressortir les seules sorties directes par une forme et un contraste propres. La carte n’affiche aucun avertissement de quête.

| Identifiant | Pictogramme proposé |
|---|---|
| start | Cierge de la morgue, flamme inclinée |
| combat | Deux fers croisés |
| event | Point d’interrogation tracé à la plume |
| elite | Crâne aux deux cornes brisées |
| miniboss | Heaume hérissé de trois pointes |
| forge | Enclume de profil |
| shop | Bourse nouée |
| rest | Feu bas sur deux bûches |
| shrine | Petite niche ogivale avec flamme verticale |
| boss | Grande couronne funéraire sur sceau rouge |
| secret | Trou de serrure dans une ogive, seulement après découverte |
| unknown | Tache d’encre neutre, même forme pour toutes les catégories |

| État | Lecture à petite taille |
|---|---|
| current | Repère de voyageur et anneau gravé |
| visited | Petit sceau barré, trajet continu à l’encre |
| available | Halo de cierge et double cercle, réaction immédiate au survol |
| visible | Encre claire et cercle fin, sans halo |
| fog | Bifurcations perceptibles, catégorie invisible |
| closed | Tracé éteint, désactivé, sans révéler d’information nouvelle |

Contrôler l’aperçu complet, les destinations densément regroupées, le quatrième rang caché, la légende, la mi-parcours et l’approche du boss. Toutes les décorations et la brume ignorent la souris. Vérifier que les nœuds restent sélectionnables au clavier et que seule une sortie valide envoie son identifiant au moteur.

## Livraison B · La dernière procession

Dessiner pour le combat en 2D, en regardant vers la gauche, en accord avec le Guetteur. Distinguer chaque silhouette en aplat noir. Garder une ligne de sol constante et la place des intentions au-dessus des têtes. Tester un acteur seul, le trio et cinq acteurs à 1280 × 720. Les personnages ne doivent pas couvrir les zones de ciblage voisines. Vérifier anatomie, orientation des mains, prise des objets et profondeur des vêtements. Utiliser des calques séparés et des articulations cohérentes. Prévoir des poses dessinées lorsque la silhouette change fortement. Ne pas déformer tout le personnage d’un seul bloc.

### B1 · Sonneur sans langue

Grand et étroit. Dos légèrement arqué, capuchon d’office et bouche cousue par deux points de fil grossier. Un lourd battant de bronze pend au bout d’une courte corde entre ses mains. Le poids guide la pose. Au repos, le métal termine son mouvement après le corps. Pour Lever le battant, il s’arc-boute et conserve la pose armée. Pour Glas funèbre, le bassin amorce le mouvement, le battant suit et tire les épaules. À la reprise de souffle, les mains s’appuient sur le battant au sol. Prévoir impact reçu et défaite. Ne générer aucun son ou dégât métier par le geste.

### B2 · Sœur des cendres

Silhouette triangulaire et basse. Un voile pâle descend en grands plis sur un manteau de cendre. Elle garde un petit encensoir percé au creux des mains. Le balancement de l’encensoir accuse un léger retard. Soin par un souffle clair vers l’allié, purification par un arc de cendre, Faiblesse par un voile sombre dirigé vers le joueur. Lorsqu’elle frappe seule, le même objet devient une arme courte. Prévoir repos, blessure et défaite. Conserver l’expression absorbée d’une personne qui continue son office.

### B3 · Porte-cercueil

Deux silhouettes reliées par une transformation. D’abord un porteur tassé sous une masse rectangulaire inclinée, sangles tendues, un genou fléchi. Le cercueil sert de couverture et d’arme. Ensuite le même personnage redressé, membres longs et nerveux, pans de sangles vides. Conserver un repère vestimentaire identique entre les deux formes.

Créer la chute de façon lisible. Il libère la sangle, décale le poids, laisse basculer le cercueil. Le couvercle s’entrouvre à l’impact et un linceul apparaît. Le porteur se redresse et reprend son souffle. Les griffes, la série de coups et le hurlement utilisent la forme libérée. Prévoir une pose de mort avant et après la chute. Le moteur décide du seuil, du nombre de corps et de Rage. La vue doit pouvoir afficher directement la deuxième forme après reprise sans rejouer la chute. L’ancienne place du cercueil ne doit jamais devenir une cible.

### B4 · Sonneur noyé

Après validation technique du Sonneur, créer une variante de quête réutilisant ses articulations. Épaules alourdies, corde au cou, vase au bas de la robe et gouttes tombant du battant. Un geste en deux temps accompagne sa double frappe. Conserver une différence lisible en niveaux de gris. Lire l’identifiant réel de la variante dans le projet avant de nommer les correspondances.

## Contrat de livraison des acteurs

Inspecter group_view.gd, battle_view.gd et les scènes existantes en lecture seule. Suivre leur convention d’échelle et d’état. Pour chaque acteur, fournir une scène indépendante, une position au sol, un repère d’intention, un cadre de ciblage stable et la correspondance entre les actions réelles de enemies.json et les poses. Aucun tirage métier. Séparer la synchronisation immédiate d’un état chargé de l’animation ponctuelle d’une action résolue. Une interruption ou un rechargement ne doit produire aucune attaque fantôme.

## Vérifications et relais

Tester sous Godot 4.8 aux résolutions 1280 × 720, 1600 × 900 et 1920 × 1080. Fournir pour chaque livraison une scène de démonstration, sources, ressources finales, .uid et .import applicables, captures et instructions de raccord. Ne pas livrer le cache .godot. Signaler ce qui reste provisoire et les tests réellement effectués. Donner au principal un point d’intégration pour la carte dès la fin de A, puis livrer les acteurs indépendamment. Continuer les étapes sans attendre une validation artistique intermédiaire.
