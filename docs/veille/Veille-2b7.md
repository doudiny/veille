# Veille · Lot 2b.7 · Combats à plusieurs ennemis

## Mission pour Codex Desktop

Lire AGENTS.md, ROADMAP.md, PROGRESS.md et les guides locaux du combat, des statuts, du Mage, du Pilleur, des cartes et des passifs. Relever l’état Git et préserver les changements des autres sessions, notamment les travaux graphiques du Pilleur. Réaliser le lot 2b.7 uniquement. L’annexe de conception du lot 2b.8 reste à discuter.

**Résultat attendu** — Les trois classes peuvent affronter de un à cinq ennemis simultanément, viser au clic ou par glisser-déposer et reprendre le combat sans répéter une action. Conserver le duel historique du Guetteur. Fournir un scénario jouable de groupe sur profil isolé avant la création des rencontres de la première zone.

## 1. État du combat

- Limite de cinq ennemis présents, invocations comprises. Refuser une sixième entrée sans écraser un combattant. La limite concerne les places simultanées. Un emplacement libéré peut accueillir une nouvelle instance.
- Séparer le modèle, l’identité de l’instance et la position visuelle. Chaque ennemi possède ses PV, son armure, ses statuts, son intention, son éventuelle origine invoquée et les données nécessaires à sa prochaine action. Les ennemis restent sans caractéristiques de personnage.
- Conserver l’ordre relatif des survivants. Au début de la phase ennemie, établir l’ordre des acteurs de gauche à droite. Ignorer les morts et les disparus. Convention de prototype proposée pour les renforts futurs, une arrivée pendant cette phase agit au plus tôt à la phase ennemie suivante.
- Respecter les phases existantes du Poison, des autres statuts et des crédits d’énergie. Distinguer l’action d’un acteur du passage d’un tour complet. Un Contrat posé au tour 1 reste valide jusqu’à la fin de toute la phase ennemie du tour 2. Cinq acteurs ne doivent jamais raccourcir cinq fois la durée d’un effet porté par le joueur.
- Conserver pour chaque acteur un point de reprise après résolution. Une fermeture entre deux actions ne doit rejouer ni dégâts, ni jet, ni prime, ni animation ayant un effet métier. Bloquer les commandes de jeu pendant la résolution.

## 2. Ciblage et flèche de visée

Les deux modes doivent appeler la même validation et la même résolution. Au début du geste, enregistrer l’exemplaire de carte. Distinguer le clic du glissement par un seuil de déplacement adapté à l’échelle de l’interface.

| Geste | Résultat |
|---|---|
| Clic sur une carte à cible unique | Avec plusieurs cibles, mettre en évidence les cibles valides et attendre le clic sur l’ennemi. Avec une seule cible valide, garder le clic direct. |
| Glissement depuis une carte ciblée | Dès le franchissement du seuil, afficher une flèche dont le départ reste ancré sur la carte dans la main. La pointe suit la souris en continu, même entre les ennemis. |
| Survol d’une cible valide | Souligner la silhouette ou le socle, accentuer la pointe et afficher l’aperçu correspondant à cette instance. Employer aussi un changement de forme ou de contraste. |
| Relâchement sur une cible valide | Vérifier cible, exemplaire et coût, puis jouer la carte une seule fois. Un glissement ne doit jamais déclencher le clic direct à la pression. |
| Relâchement dans le vide, clic droit ou Échap | Annuler le geste, retirer flèche et surbrillances, restaurer la main. Aucun coût, tirage, consommation de Feinte, pioche ou changement de cible engagé. |
| Carte personnelle ou de zone | Conserver le clic direct. Lors du glissement, matérialiser la zone de dépôt et surligner le bénéficiaire ou le groupe. Respecter les choix internes de Concentration. |

Dessiner la flèche sur une couche qui ne capte aucun événement de souris. Proposition visuelle pour la DA gothique, un trait ivoire légèrement courbé avec liseré sombre et pointe pleine, suffisamment contrasté sur le décor. Utiliser le même repère de coordonnées pour les cartes, la souris et les cibles, y compris avec mise à l’échelle. Les zones de clic doivent être stables malgré les animations de respiration. Une carte ciblée sur cinq silhouettes identiques doit toujours atteindre l’instance sous le curseur. Ne pas sauvegarder la position de la souris. Une reprise rouvre tout choix obligatoire déjà engagé, sans paiement supplémentaire.

## 3. Intentions et ordre

Afficher uniquement l’intention individuelle au-dessus de la tête de chaque ennemi. Aucun total sur le joueur ou ailleurs. Distinguer dégâts, répétitions, armure et effets. Une attaque de trois coups de 4 s’affiche « 3 × 4 ». Une infobulle précise le nom et l’effet. Ne pas introduire d’intentions masquées.

Prévoir les actions de gauche à droite à partir d’une copie de l’état. Si un premier acteur applique Vulnérabilité et que le suivant attaque pour 6, sa propre intention indique 9 avant armure. Si le premier est éliminé avant de jouer, rétablir 6 en l’absence d’autre modificateur. Conserver les règles d’arrondi existantes. Ne pas attribuer deux fois la même armure à plusieurs attaques. Les survols et le recalcul ne tirent aucun dé et ne choisissent aucune nouvelle action.

## 4. Impacts, morts et victoire

- Feinte ajoute son bonus au premier impact de l’attaque, avant critique. Le bonus est consommé une fois. Pour une zone multi-impact, convention provisoire à confirmer avant d’ajouter des cartes de production, appliquer le bonus à la première vague sur chaque cible. Isoler ce choix dans le calcul. Les attaques actuelles du Pilleur restent inchangées.
- Si une attaque à coups multiples visant une seule cible la tue, perdre les coups restants. Une attaque explicitement aléatoire choisit parmi les ennemis encore vivants pour chaque impact. Ne jamais transférer automatiquement une série ciblée.
- À la résolution d’une incantation, conserver la cible vivante. Si elle a disparu, sélectionner automatiquement l’unique cible restante ou suspendre la file pour laisser choisir parmi plusieurs survivants. Un remplaçant au même emplacement n’hérite jamais de l’identité du mort. Conserver les autres sorts dans l’ordre de lancement.
- Traiter les morts une seule fois par instance. Pour une même vague de zone, traiter toutes les victimes légitimes de cette vague avant le bilan. Verser chaque prime due, aussi sur la dernière cible. Les invocations peuvent être marquées mais leur mort ne paie ni prime ni énergie et ne produit aucun cadavre. Ne pas implémenter la ressource cadavre dans ce lot.
- Dès qu’aucun ennemi non invoqué ne survit, faire disparaître les invocations restantes et conclure la victoire. Leur disparition ne constitue pas une élimination. Tant qu’un autre ennemi non invoqué vit, la seule mort de l’invocateur ne termine pas la rencontre. Éviter toute nouvelle action, pioche ou sélection de cible après clôture.
- À la mort du joueur, arrêter les actions restantes. Conserver la règle de fin de combat existante. Une seule issue, un seul bilan et aucune progression permanente pendant une revanche.

## 5. Intégration artistique du Pilleur

Le dessin du Pilleur a été réalisé par la session DA. Vérifier les fichiers livrés et leur état d’intégration avant de modifier duel_stage.gd. Si une scène compatible ou un ensemble de ressources prêt à intégrer est disponible, raccorder le visuel aux points d’ancrage existants et contrôler l’alignement de la visée, des impacts et des cinq variantes réellement disponibles. Si seul un dessin ou une référence existe, conserver le remplacement provisoire pour les éléments manquants et indiquer exactement ce qu’il reste à livrer. Ne pas écraser les fichiers de la session DA ni inventer des animations ou variantes. Séparer cette adaptation du changement de règles dans le compte rendu.

## 6. Recette reproductible

Prévoir un lancement documenté, par exemple `--test-profile --multi`, isolé du profil personnel. Scénario principal proposé de gauche à droite, Guetteur affaibli à 18 PV et 4 dégâts, Guetteur historique à 38 PV avec son comportement actuel, auxiliaire à 15 PV et 3 dégâts. Réutiliser les visuels disponibles. Prévoir aussi une variante à cinq acteurs dont deux instances identiques. Les actions spéciales de test restent hors des catalogues de production.

| Test | Attendu |
|---|---|
| Clic puis glissement dans deux parties identiques | Même cible, même coût, mêmes dégâts, mêmes tirages, même état final. Clic et relâchement ne jouent pas deux cartes. |
| Viser le cinquième ennemi puis annuler | Tous les états métier restent identiques. Tester aussi la sortie de fenêtre et le retour à la main. |
| Deux ennemis identiques | Contrat, marqueur de vol de caractéristique et Poison indépendants. La restitution d’un voleur respecte les autres sources. |
| Trois impacts de 5 avec une Feinte | 8, 5, 5 avant défense et critique. Sur une cible à 7 PV, 7 PV retirés et aucun transfert des deux coups restants. |
| Deux cibles réelles marquées à 5 PV, vague de 5 | Deux éliminations et 20 PO, ou 30 pour le Nain. Bilan unique même si des invocations disparaissent. |
| Mort par Poison avant attaque, autre ennemi vivant | L’acteur mort ne frappe pas. Crédit de 1 énergie au renouvellement, une fois, y compris après reprise. |
| Sort en attente dont la cible meurt | Tester zéro, un puis plusieurs survivants. Sauvegarder au choix de remplacement et reprendre sans second paiement. |
| Deux invocations et un ennemi naturel | Éliminer le naturel fait disparaître les deux autres immédiatement. Aucune prime fictive, aucun tour ennemi supplémentaire. |
| Fermeture après le deuxième acteur sur cinq | Reprendre au troisième, mêmes PV, même suite, même historique que sans fermeture. |
| Ancien duel mono-ennemi | Reprendre et rejouer à l’identique. Préserver les catalogues 1 à 4 et les références historiques. |

Relancer la suite existante et les scénarios isolés, dont les 13 groupes du lot 2b.6. Tester les trois classes, de une à cinq cibles, et les interfaces à 1280 × 720, 1600 × 900 et 1920 × 1080. Inclure une capture pendant le glissement, une avec cinq intentions et une sélection de remplacement. Vérifier la lisibilité avec huit cartes du Mage humain. Contrôler le pack exporté si de nouvelles ressources sont utilisées.

Documenter commandes, graines ou scénarios, limites, fichiers touchés et résultats réellement obtenus. Actualiser les guides concernés, ROADMAP.md et PROGRESS.md. Aucun commit, push ou lancement du lot suivant.

## Annexe de conception · Lot 2b.8 à discuter

Conserver le comportement historique du Guetteur. Les variantes suivantes sont des prototypes à équilibrer. Le lot 2b.7 doit permettre de stocker et afficher une intention par instance. Il n’a pas à développer ces ennemis ni un système complet de comportements.

### Une règle de décision par ennemi

1. Avant la toute première annonce, choisir une ouverture reconnaissable.
2. Pour chaque annonce suivante, vérifier un éventuel changement de phase puis une action promise, par exemple la frappe suivant un armement. Un seuil ne doit pas effacer une attaque déjà annoncée ou une suite obligatoire.
3. Si aucune action n’est promise, suivre la séquence ou tirer parmi les actions éligibles selon leurs poids et délais de réutilisation. Prévoir une action de secours toujours valide.
4. Enregistrer le choix et ses cibles. Pendant le tour du joueur, seuls les paramètres affectés par le jeu changent. Une action devenue sans cible suit son repli annoncé ou échoue. Ne jamais la convertir par surprise en attaque.
5. Mémoriser phase, étape de séquence, attentes, déclenchements uniques, dernière action, intention et état aléatoire par instance. Dériver les tirages de la rencontre et d’une identité d’apparition déterministe. Aucun lien avec le nombre de survols, de critiques ou les récompenses.

| Prototype | Personnalité et action | Contre-jeu |
|---|---|---|
| Le Sonneur sans langue | Suit son office sans dévier. Il lève le battant et gagne 5 armure, frappe pour 12, puis reprend son souffle sans attaquer. Le cycle recommence. | Préparer une défense pour le coup de cloche et réserver les attaques au tour de repos. |
| La Pénitente des fosses | Ouvre avec deux coups de 3. Ensuite, poids 3 pour deux coups de 3 et poids 2 pour 5 armure. Jamais deux gardes de suite. Après avoir perdu son dernier allié, sa prochaine annonce devient une fuite dans un tour. | Décider si on veut l’arrêter avant qu’elle parte. Les conséquences d’une fuite restent à définir. |
| Le Porte-cercueil | Marche lentement et frappe pour 6. À 50 % de PV ou moins, annonce une fois la chute du cercueil pour 12. Ensuite, libéré de son poids, attaque deux fois pour 4. | Décider quand franchir le seuil. La chute déjà déclenchée ne revient pas après un soin. |

La mécanique de Garde du corps reste à confirmer. Ne pas introduire de redirection dans ce lot. Les valeurs, la fuite et les nouvelles phases ci-dessus restent des pistes de conception.
