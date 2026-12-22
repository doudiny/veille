# Abbaye · Trois rencontres événementielles

22 décembre 2026 · Lot 3a.3 validé sur `main` · Base documentaire `9ab7662` · Godot 4.8 standard

## Retrouver les trois adversaires

Dans Godot 4.8, lancer **F5 → Bestiaire → Événements**. Sélectionner une fiche, puis **Voir le geste** ou **Choisir mon personnage**. Les duels emploient les decks de départ avec des sauvegardes de test séparées. L’onglet **Aventure** garde le prototype du Sonneur à 28 PV.

Pour les choix et leurs conséquences, utiliser une nouvelle aventure v5 sur le profil de test. Les anciennes aventures v1 à v4 continuent sur leur graphe et leur catalogue d’origine. Ne pas effacer une ancienne sauvegarde pour atteindre les duels.

| Rencontre | Parcours de contrôle en v5 | Repère |
|---|---|---|
| [Sonneur noyé](BESTIAIRE.md#sonneur-noyé) | Graine 2, répondre par trois coups au puits 2a et rejoindre le beffroi 8a. | 58 PV. Pour interrompre une action une fois, finir le tour avec exactement trois attaques ayant entamé l’armure ou les PV. Un quatrième coup valide annule l’écoute. Reflux exécuté donne 1 Rage la première fois puis 2. |
| [Frère sans visage](BESTIAIRE.md#frère-sans-visage) | Graine 14, Guerrier avec Fil d’argent, accepter le marché de la stèle 9a puis confesser au 10a. Pour l’échec, graine 2, Pilleur avec Fil d’argent, rejoindre la stèle puis le confessionnal 10c. | Une confession réussie à 13 purifie et rend jusqu’à 6 PV. Un échec conserve la Malédiction et les PV. Écouter lance le combat à 64 PV. À 32 PV le Frère imite la classe actuelle. |
| [Dernier fidèle](BESTIAIRE.md#dernier-fidèle) | Graine 3, Guerrier avec Fil d’argent, passer chez le colporteur puis offrir au 14c. Graine 12, Pilleur, examiner les inscriptions au 14a. | La première route paie 10 PO et la seconde obtient la paix gratuite. Pour le combat, éteindre les trois cierges. À 38 PV sur 76, le chevalier éteint sa flamme, perd ses soins et gagne 3 Rage. |

La paix et la victoire contre le Fidèle donnent la même relique et le même fragment. Seule la victoire offre aussi le butin ordinaire. La dernière flamme soigne 15 PV à la première victoire en vie strictement sous 25 % des PV maximum, y compris à l’acquisition. À 25 % exactement elle reste prête. Le bandeau et le journal distinguent la lanterne prête de la lanterne utilisée. Le monde suivant reste à réaliser.

## Mise en jeu

- La [carte v5](../../src/abbey.gd) utilise le catalogue de rencontres 4. Les trois [modèles](../../data/bestiary_v3.json) et les [dessins et animations](../../veille_visuals/enemies/RENCONTRES.md) s’ajoutent aux références historiques. Le [bestiaire](../../src/bestiary_view.gd) passe de 23 à 26 essais.
- Les [choix](../../src/event_journey.gd) et leur [présentation](../../src/event_view.gd) partagent seuils et chances. Les dés sont fixés par la graine et le lieu avant la décision. Le [voyage](../../src/journey.gd) vérifie les choix à la reprise. Le joueur peut quitter les deux scènes librement.
- Les fragments garantis remplacent le tirage à 30 %. Le lieu et la provenance sont conservés dans l’historique. L’activation attend **3b**. L’effet validé de Dernière bénédiction, option B, rendra 6 PV et donnera 8 armure.
- La carte v5 place les scènes aux rangs 10 et 14, après les branches utiles de la stèle et du colporteur. Elle réserve un dé distinct à l’inspection pour éviter de révéler le dé du choix suivant. Elle propose les offrandes avec au moins 15 PO pour garantir le paiement en cas d’échec.

## Contrôles reproductibles

Depuis la racine du projet, utiliser Godot 4.8 standard, assertions actives. Pendant la recette, le pilote `node tools/veille.mjs test` a consigné l’import, le démarrage, la régression et l’empreinte de la copie. Les contrôles complémentaires utilisent uniquement des profils isolés.

```sh
godot --headless --quit
godot --headless --script tests/check.gd
godot --headless --script tests/event_checks.gd
godot --fixed-fps 60 --disable-vsync --script tests/event_visuals.gd -- --test-profile --events-only
godot --fixed-fps 60 --disable-vsync --script tests/bestiary_visuals.gd -- --test-profile --events-only
godot --fixed-fps 60 --disable-vsync --script tests/bestiary_motion.gd -- --test-profile --events-only
godot --headless --script tests/behavior_sim.gd -- 30 1 all all summary 5
godot --headless --script tests/behavior_sim.gd -- 300 1 intermediate all summary 5
```

Les quatre suites ciblées de QA ont terminé avec le code 0 et leurs marqueurs `OK`. La [suite des rencontres](../../tests/event_checks.gd) fait également partie de la régression générale.

- Graines 1 à 1 000, 14 954 745 chemins, dont 8 629 570 sans élite. Les tests couvrent les seuils, le premier Reflux interrompu, les deux transformations, les offres, les reprises et l’unicité des gains.
- Fenêtres de 1280 × 720, 1600 × 900 et 1920 × 1080, graines 1, 2, 3 et 14. La recette a révélé des textes sous les boutons et un mauvais nom de constante dans la suite de la galerie. Corrections et relance des deux suites. Les scénarios accélèrent les combats intermédiaires, les seuils et certaines victoires. Les boutons, les jets, les paiements et l’action de transformation sont exercés en jeu.
- Sous `user://tests/`, les dossiers locaux `events_ui_22992_2195871` et `bestiary_11852_2028466` contiennent 78 et 30 captures. Le contrôle des mains porte sur 406 poses de 27 animations dans `motion_28604_1628404`. Échantillon relu visuellement, dont les deux états de la lanterne et les répliques de transformation. Le joueur a validé le lot. Le contrôle automatique ne mesure pas le rendu sonore des trois coups.

## Simulation du monde 1

Graine 1 à 30, trois profils et trois classes, 270 parcours sans action invalide ni arrêt technique. Seconde série sur 300 graines par classe pour le profil intermédiaire, Cloche fendue, mêmes limites de 50 tours et 600 actions. Les 30 premières graines sont communes aux deux séries. Le [pilote](../../src/behavior_pilot.gd) tient compte des options visibles des nouvelles salles sans lire les dés cachés.

| Classe | Victoires [v4](Veille-3a2.md) | Arrivées au boss v5 | Victoires v5 | Taux v5 |
|---|---:|---:|---:|---:|
| Pilleur de tombes | 78 | 263 | 77 | 25,7 % |
| Mage | 156 | 265 | 146 | 48,7 % |
| Guerrier | 188 | 288 | 174 | 58,0 % |
| Ensemble | 422 | 816 | 397 | 44,1 % |

Aucune interruption technique dans les 900 parcours. Le Pilleur perd 186 fois au boss, soit 186 de ses 223 défaites. La moyenne masque l’écart entre classes. Ces mesures du pilote restent à confronter à des parties humaines et ne permettent pas d’isoler l’effet de chaque rencontre. Aucun ajustement de difficulté appliqué.
