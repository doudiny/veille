# Veille · 2b.8 · Comportements ennemis et rencontres

## Mission pour Codex Desktop

Lire AGENTS.md, ROADMAP.md, PROGRESS.md, COMBAT.md, STATUSES.md et les guides pertinents. Vérifier l’état Git et les modifications de la session graphique. Préserver le travail existant, les ressources du Pilleur et les références historiques. Réconcilier la numérotation locale en réservant 2b.8 aux comportements et en replanifiant les catalogues de récompenses sans les supprimer. Exécuter uniquement 2b.8. La carte jouable et la quête du document Veille-2c1.md sont l’étape suivante.

**Objectif** — permettre de jouer Le dernier office, Le fardeau et La dernière procession sur un profil isolé. Réutiliser les trois classes, le ciblage, les cinq emplacements, la projection des intentions et les sauvegardes de 2b.7. Préparer le choix de rencontres par la carte. Garder le Guetteur historique et --multi à l’identique.

## Décisions de conception

- Un modèle ennemi conserve les mêmes caractéristiques de combat à tous les endroits du monde. Les groupes et les synergies font monter la difficulté. Pas de caractéristiques de personnage pour les ennemis.
- Les modèles combinent librement séquence, tirage pondéré avec conditions, priorités, changement de phase facultatif et réaction différée. Aucun besoin de phase pour tous les ennemis.
- Le joueur garde le choix de sa cible. Aucune interception ni Garde du corps. Pas de résurrection. Pas de riposte offensive immédiate à une action du joueur. Les huit autres passifs proposés au chapitre 7.8 restent au catalogue de conception. Dernier souffle, notamment, devra être concilié avec l’absence de riposte surprise avant activation.
- Une intention engagée reste stable. Seules ses valeurs prévisionnelles sont recalculées selon l’état courant. Une réaction au jeu du joueur influence la prochaine annonce. Une transformation explicitement prévue peut remplacer l’intention en cours et consomme alors toute l’action sans dégâts directs.
- L’intention reste exclusivement au-dessus de la tête de l’acteur. Afficher « ??? » pour une première transformation inconnue, avec une infobulle indiquant qu’elle remplace l’action sans attaque. Une fois la transformation observée, révéler son nom et son effet lors des incarnations suivantes grâce au futur Registre des disparus. Pour ce lot, tester les deux présentations avec une connaissance simulée. Ne pas développer le registre permanent.
- Rage X est un statut positif cumulable disponible sur les deux camps. Ajouter X par impact avant multiplicateurs, arrondi existant, aucun effet sur Poison ou sacrifice. Par défaut jusqu’à la fin du combat. Une durée explicite est possible si le moteur sait l’exprimer. Tester le joueur avec une carte isolée. Aucun ajout au deck de production.

## Modèles et intentions

Séparer les modèles de données, les instances et les compositions. Utiliser les conventions JSON du dépôt. Chaque action a un identifiant stable, un libellé, une cible, un effet ordonné et les paramètres utiles. Valider les références, les cycles vides, les poids non positifs, les seuils et les replis. Chaque sélection doit aboutir sans boucle de retirage. Fournir une action de repli légale si aucune option pondérée ne reste.

À l’ouverture, annoncer l’action initiale. À chaque nouvelle décision, prendre en compte la phase et les conditions satisfaites, choisir une fois et mémoriser action et cible. Simuler le tour pour la prévision sur une copie sans consommer de tirage. Si la cible d’un soin disparaît, le soin échoue. Ne pas le convertir en attaque. Conserver l’ordre gauche-droite et l’ordre de renouvellement de 2b.7. Un acteur mort par Poison avant d’agir n’exécute pas son intention.

Les tirages utilisent une source déterministe par apparition construite à partir de la graine, de l’identifiant stable de la rencontre et de l’apparition. Aucun lien avec l’ordre des survols, le nombre de critiques ou les récompenses. Sauvegarder intention, cible, phase, seuil déjà déclenché, transformation en attente, position dans une séquence, délais, mémoire des réactions et état aléatoire. Conserver les anciennes sauvegardes.

## Trois prototypes jouables

Les valeurs de combat ci-dessous servent aux tests. Les PV du Sonneur et de la Sœur et les limites d’apparition sont des propositions. Utiliser les visuels existants avec des indicateurs distinctifs si les dessins dédiés ne sont pas livrés. Aucun changement des ressources partagées sans coordination.

| Modèle | PV | Règles du prototype |
|---|---:|---|
| Sonneur sans langue | 28 | Lever le battant donne 5 armure, Glas funèbre frappe pour 12, Reprendre son souffle passe l’action. Recommencer ce cycle sans changement de phase. |
| Sœur des cendres | 22 | Choisir un autre allié vivant. Priorité au soin de 10 sous 30 % des PV, avec deux actions intermédiaires avant réutilisation, puis retirer son Poison, puis soin de 5 sous 60 %. Sans besoin de soin, Faiblesse 1 tour au joueur. Seule, frappe pour 5. Pour départager, choisir le plus faible pourcentage de PV puis le plus à gauche. |
| Porte-cercueil | 48 | Ouvre avec Marche funèbre. Phase initiale pondérée, transformation à 24 PV ou moins, deuxième phase pondérée. |

### Porte-cercueil

- Avant transformation, Marche funèbre inflige 6 (poids 40), Se couvrir donne 8 armure (35, interdit deux fois de suite), Heurt du cercueil inflige 9 (25, interdit en ouverture).
- Dès que ses PV sont positifs et au plus à 24, remplacer sa prochaine action disponible par Enfin libre. Si le seuil est atteint avant son action par Poison, respecter d’abord le contrôle de mort. S’il a déjà agi, attendre son prochain créneau. Ne jamais le faire agir deux fois.
- Lorsqu’il exécute Enfin libre, le cercueil tombe, un cadavre est libéré, le porteur gagne 2 Rage et passe en phase 2. Aucune attaque durant cette action. Aucun retour à la phase initiale après soin.
- Ensuite, Griffes inflige 2 × 3 (poids 45), Acharnement 3 × 2 (30), Hurlement applique Vulnérabilité 1 tour (25). Avec Rage 2, attendre respectivement 2 × 5 et 3 × 4 avant autres modificateurs.
- Comptabiliser un seul corps du cercueil et celui du porteur. Si la mort précède la chute effective, même avec transformation annoncée, libérer deux cadavres à la mort. Sinon, en libérer un à la chute puis un à la mort. Jamais plus de deux au total. Le corps libéré n’est ni un ennemi, ni une élimination, ni une prime. Prévoir un signal métier testable si le système de cadavres du Pilleur et du Nécromancien est absent. Reporter Fouiller et les cartes spécialisées.

### Réactions et relations

Avec des données de test uniquement, faire réagir un duelliste à trois attaques du joueur. Il conserve sa frappe annoncée et annonce la parade au tour suivant. Tester aussi la mort d’un allié qui conditionne la prochaine action d’un survivant. Les couples narratifs définitifs et leurs dialogues seront conçus plus tard.

## Catalogue de rencontres

Modèle ennemi et composition ont des identifiants distincts. Une entrée de rencontre précise les mondes et segments autorisés, les positions ordonnées, les éventuelles conditions narratives, le poids et la catégorie. Vérifier les restrictions des ennemis et celles du groupe. Interdire une composition précoce dès qu’un de ses membres est trop avancé. La présence d’un ennemi simple reste possible dans une rencontre tardive. Une occurrence antérieure n’est pas requise, sauf condition narrative explicite.

| Identifiant de travail | Composition de gauche à droite | Segment du monde 1 |
|---|---|---|
| dernier_office | Sonneur | Début ou milieu |
| le_fardeau | Porte-cercueil | Milieu |
| les_fideles | Guetteur, Sœur | Milieu ou fin |
| cortege_silencieux | Sonneur, Porte-cercueil | Milieu ou fin |
| derniere_procession | Sonneur, Sœur, Porte-cercueil | Fin uniquement |

Prévoir un filtre pur recevant le contexte de monde, de segment et les faits narratifs de la run. Tester une rencontre conditionnelle fictive impossible avant un choix, admissible après et toujours refusée en zone trop précoce. Une rencontre sans condition doit rester disponible comme solution de repli. Pas de menu de carte ou de moteur narratif dans ce lot.

## Tests et livraison

1. Fournir un lancement isolé documenté, par exemple --test-profile --encounters avec un choix de rencontres. Préserver F5 et les scénarios existants.
2. Tester deux cycles du Sonneur, les priorités et le délai de soin de la Sœur, les poids et interdictions du Porte-cercueil. Vérifier la projection, les effets de Rage et la réaction différée.
3. Tester 25 → 24 PV, 25 → 0, 24 → 0 avant transformation, mort après transformation et soin après transition. Fermer puis rouvrir avant et après la chute. Vérifier deux cadavres au total, un seul gain de Rage et une seule élimination.
4. Sur 1 000 graines, vérifier les compositions éligibles, la reproductibilité et l’absence de modification des tirages après survol ou reprise. Tester deux acteurs de même modèle. Rejouer les suites historiques sans régénérer les références.
5. Contrôler les trois classes, le clic et le glissement aux trois résolutions habituelles. Inclure une capture du seuil, une du groupe et une du changement de phase. Si des visuels sont provisoires, le préciser.
6. Documenter les commandes et graines vérifiées, les résultats et les limites. Actualiser les guides concernés et le suivi. Ne pas développer le reste du bestiaire, le boss, la carte, le registre complet ou les futurs catalogues de cartes. Aucun commit ni push.
