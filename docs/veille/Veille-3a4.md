# Lot 3a.4 · Les trois finales de l’abbaye

Le 22 décembre 2026, développement demandé sur la base `2da9dd0` de `main`. Le joueur a validé la livraison intégrée sur `main`. Elle réunit les [treize décisions sur les boss](BESTIAIRE.md#arbitrages-des-finales--3a4) et la demande de déplacement direct. Voir le [suivi](PROGRESS.md) pour les résultats et le statut de réception.

## Essai court

**F5 → Bestiaire → Boss** sur le profil de test. Choisir la fiche puis « Choisir mon personnage », choisir la classe, emporter un artefact et entrer en combat. Le raccourci du Grand Sonneur ouvre sa fiche historique dans « Cycles ». Chaque duel du bestiaire a sa propre sauvegarde de test.

| Finale | Graine d’exemple en v6 | À observer en duel | Fragment garanti en aventure |
| --- | --- | --- | --- |
| Grand Sonneur · 190 PV | 2 | Les cartes jouées chargent le prochain glas. Terminer volontairement un tour sans en jouer dissipe la Résonance. | Dernier glas |
| Abbé sans visage · 175 PV | 10 | Terminer deux tours, survoler l’exemplaire effacé et lui retirer 25 PV. À 87 PV ou moins, il déchire son registre et gagne 2 Rage. | Souvenir |
| Veuve aux cent cierges · 145 PV | 1 | Terminer le premier tour, vérifier les quatre cibles puis détruire un cierge. Observer la Rage à l’intention suivante et l’absorption à 60 PV ou moins. | Dernière bénédiction |

Pour voir la carte dès le sanctuaire, partir en nouvelle aventure. Depuis le dossier de test, `godot -- --test-profile --map --seed=10` propose la graine de l’Abbé. Une partie en cours conserve sa graine et sa version. Aucun effacement de sauvegarde nécessaire pour utiliser les duels du bestiaire.

## De la carte au combat

- Dès le sanctuaire, le nom, le portrait et un indice rappellent la finale. Chaque boss a une chance sur trois. Le flux local `final_v6` est indépendant du trajet, des groupes et des événements. Les sauvegardes v1 à v5 conservent leurs rencontres.
- Survoler ou donner le focus affiche le lieu. Cliquer une fois sur un sceau accessible engage le trajet, y compris en vue agrandie et sur le rendu de secours. Le second appui d’un double clic est absorbé. Le journal, le deck et l’abandon restent séparés.
- À l’entrée, le boss dispose d’environ deux secondes pour se présenter. « Passer » et Échap permettent d’abréger cette animation. Le combat est déjà enregistré. Après reprise, le premier tour reprend directement.
- Le Grand Sonneur réagit au Battant rouillé, l’Abbé au Visage de cire, la Veuve à La dernière flamme. Cette reconnaissance laisse les calculs du combat inchangés.

## Registre et cierges

Cette recette décrit la version jouable. Le [nouveau réglage du registre](BESTIAIRE.md#registre-de-labbé--réglage-validé) est validé pour un développement ultérieur. Le [diagnostic de la Veuve](VEUVE-DECISIONS.md) conserve les règles de 3a.4.

L’Abbé tire d’abord dans la défausse, puis dans la pioche si nécessaire. Les quêtes, Malédictions, exemplaires en main ou épuisés sont exclus. Rature inflige 6 dégâts même sans cible. Trois emplacements permettent de consulter les exemplaires dans leur ordre de retour. Chaque tranche de 25 PV effectivement retirés rend le plus ancien en main. Le surplus compte tant que le registre contient une carte. La déchirure rend le solde à la défausse. **Oubli** coûte 0 énergie, exige de défausser une autre carte au choix puis s’épuise. Cette Malédiction temporaire est injouable seule. Le choix peut être annulé ou repris.

Après l’invocation, les trois cierges ont chacun 14 PV. Dès la deuxième phase ennemie, la Veuve agit, puis le Père lui donne 6 armure, la Mère la soigne de 4 et l’Enfant frappe à 4. Une attaque de zone se résout entièrement avant de compter les destructions. Chaque cierge détruit donne 1 Rage à l’annonce suivante. Au seuil de vie ou à la disparition du dernier cierge, Le dernier deuil remplace l’action et absorbe les survivants avant leur tour. La Veuve récupère 8 PV par absorption, sans Rage supplémentaire. Sa mort éteint les survivants. Aucun gain individuel pour les cierges.

## Points de réception

Les [figures, prises et mouvements](../../veille_visuals/enemies/FINALES.md), les répliques originales et le placement des informations font partie du lot validé. La réplique de reconnaissance de la Veuve est « Cette flamme… Il a donc trouvé le chemin du retour. »

- Priorité du seuil dans la version reçue. Si la Veuve tombe à 60 PV ou moins avant sa toute première action, Le dernier deuil prime sur l’invocation. Aucun cierge ne peut alors être absorbé.
- La règle commune de Vulnérabilité 1 reste en vigueur. Sur le joueur, elle peut modifier le poison de début de tour, puis expire avant les attaques suivantes. Aucun ajustement d’équilibrage dans ce lot.
- La victoire clôt le monde de test et consigne le fragment dans l’historique. Les choix de récompense de boss attendent 3a.5 et les pouvoirs des fragments attendent 3b.

## Reproduire les contrôles

Depuis la racine du projet avec Godot 4.8 standard et assertions actives, exécuter une commande à la fois. Les suites écrivent sous `user://tests/`. Les scénarios graphiques accélèrent les passages intermédiaires pour contrôler les reprises. Seules les simulations de parcours complets servent à observer les taux de victoire.

```sh
godot --headless --quit
godot --headless --script tests/check.gd
godot --headless --script tests/finale_checks.gd
godot --fixed-fps 60 --disable-vsync --script tests/finale_visuals.gd -- --test-profile
godot --fixed-fps 60 --disable-vsync --script tests/finale_visuals.gd -- --test-profile --fallback-map
godot --fixed-fps 60 --disable-vsync --script tests/bestiary_visuals.gd -- --test-profile --boss-only
godot --headless --script tests/behavior_sim.gd -- 300 1 intermediate all summary 6
```
