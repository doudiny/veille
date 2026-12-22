# Veille · Lot 3a.2 · Le Chœur

22 décembre 2026 · Base documentaire `39783e2` · Godot 4.8 stable · Lot jouable validé et intégré sur `main`

[Essayer dans Godot](../../README.md#essayer-le-bestiaire) · [Fiches et règles](BESTIAIRE.md#lot-3a2) · [Distribution v4](EXPLORATION.md#aventure-du-lot-3a2--v4) · [Protocole](SIMULATION.md)

## Changements jouables

- **Aventure.** Quinze adversaires ordinaires, cinq élites possibles. Trois élites distinctes par carte v4, dans leurs plages de rangs et jamais consécutives. Les sceaux cachent les identités. La quête et la finale du Grand Sonneur restent en place. Les cartes v1 à v3 se reprennent dans leur version.
- **Bestiaire.** Les 23 fiches donnent accès à des combats isolés. L’onglet **Chœur** présente les six nouveaux ordinaires, la Matrone et ses chiens, le Dévoreur de noms et les deux Jumeaux. Le bouton de geste permet de comparer les cycles des deux survivants.
- **Combat.** Les aperçus et la résolution partagent les actions de [soutien](../../src/abbey_ai.gd) et les [vols par auteur](../../src/enemy_theft.gd). La chronique attribue une mort de fin de tour à la malédiction qui l’a provoquée. Les offres déjà enregistrées et les statistiques des anciens acteurs sont conservées.
- **Réglages d’essai.** Onze nouvelles compositions de groupe et les poids par zone sont provisoires. Le Copiste et le Raturier sautent le vol si leur précédent prélèvement reste actif. Une protection apportée avant l’action d’un allié survit au renouvellement de sa garde. L’encouragement de la Matrone laisse deux tours complets avant réutilisation.

## Comparaison du premier monde

Chaque ligne compare 300 départs identifiés par le même profil, la même classe et la même graine. Les flèches vont du témoin 3a.1b sur la carte v3 au lot 3a.2 sur la carte v4. Les trois profils gardent leurs erreurs et leurs prises de risque. Aucun changement du pilote. Les tirages de groupes changent, les choix et les trajectoires peuvent diverger.

| Profil | Classe | Rang 8 atteint | Boss atteint | Victoires | Taux par départ |
|---|---|---:|---:|---:|---:|
| Débutant | Pilleur | 299 → 294 | 224 → 194 | 11 → 13 | 3,7 % → 4,3 % |
| Débutant | Mage | 300 → 299 | 269 → 254 | 96 → 92 | 32,0 % → 30,7 % |
| Débutant | Guerrier | 300 → 298 | 273 → 269 | 126 → 101 | 42,0 % → 33,7 % |
| Intermédiaire | Pilleur | 300 → 298 | 271 → 266 | 110 → 78 | 36,7 % → 26,0 % |
| Intermédiaire | Mage | 300 → 298 | 273 → 263 | 182 → 156 | 60,7 % → 52,0 % |
| Intermédiaire | Guerrier | 300 → 299 | 288 → 286 | 193 → 188 | 64,3 % → 62,7 % |
| Expérimenté | Pilleur | 300 → 298 | 276 → 272 | 136 → 115 | 45,3 % → 38,3 % |
| Expérimenté | Mage | 300 → 300 | 281 → 279 | 207 → 198 | 69,0 % → 66,0 % |
| Expérimenté | Guerrier | 300 → 300 | 293 → 292 | 231 → 215 | 77,0 % → 71,7 % |

Le profil intermédiaire passe de **485 à 422 victoires sur 900** (53,9 % → 46,9 %). Il atteint le rang 8 dans 895 cas et le boss dans 815 cas. La cible de 40 % après une dizaine de parties et la fourchette de 35 à 45 % par classe restent à confronter au jeu humain. Aucune des trois classes intermédiaires ne se situe dans cette fourchette pour la v4.

| Profil intermédiaire | Intervalle de Wilson à 95 % par départ en v4 | Victoires parmi les arrivées v4 | Graines atteignant le boss dans les deux versions | PV moyens à son entrée sur ces graines | Victoires sur ces graines |
|---|---:|---:|---:|---:|---:|
| Pilleur | 21,4–31,2 % | 29,3 % | 243 | 45,7 → 43,8 | 97 → 68 |
| Mage | 46,4–57,6 % | 59,3 % | 242 | 45,8 → 44,7 | 161 → 147 |
| Guerrier | 57,1–67,9 % | 65,7 % | 276 | 56,1 → 54,4 | 188 → 181 |

Chez le Pilleur, **29 des 32 victoires nettes perdues** proviennent des 243 graines où les deux versions atteignent la finale. Sur ces graines, 58 victoires deviennent des défaites et 29 défaites deviennent des victoires. Sur les 300 graines, seuls 55 itinéraires sont identiques. La perte moyenne de 1,9 PV à l’entrée du boss ne permet pas à elle seule d’expliquer l’écart. Le deck, les ressources et les risques pris peuvent avoir changé. Comparer des trajectoires et des décisions humaines avant de retoucher la difficulté. Les intervalles sont indicatifs, les neuf groupes partagent leurs graines.

## Vérifications

Les commandes suivantes s’exécutent depuis la racine du projet, sur profil isolé. Les campagnes jouent en mémoire. Les contrôles automatiques écrivent dans `user://tests/`.

~~~sh
godot --headless --import
godot --headless --quit
godot --headless --script tests/check.gd
godot --headless --script tests/behavior_sim.gd -- 300 1 all all runs 4
godot --headless --script tests/behavior_sim.gd -- 300 1 all all runs 3
godot --fixed-fps 60 --disable-vsync --script tests/bestiary_motion.gd -- --test-profile
godot --fixed-fps 60 --disable-vsync --script tests/bestiary_visuals.gd -- --test-profile
godot --fixed-fps 60 --disable-vsync --script tests/abbey_world_visuals.gd -- --test-profile
godot --fixed-fps 60 --disable-vsync --script tests/abbey_world_visuals.gd -- --test-profile --fallback-map
~~~

- Graines 1 à 1 000. Avant et après le changement de générateur, les 3 000 cartes sérialisées des versions 1 à 3 sont identiques. La v4 contient 14 954 745 itinéraires, dont 8 629 570 sans élite. Les dix trios apparaissent. Chacune des 1 000 cartes conserve une route sans élite.
- Reprises ciblées en v4. Matrone, graine 4 en 6f. Dévoreur, graine 1 en 12d. Jumeaux, graine 2 en 10f. Contrôles des primes après victoire et absence de double paiement. Mort face au Confesseur sur la graine 16 puis revanche sans seconde mort enregistrée.
- Témoin v3. Le moteur intégré reproduit à l’identique les 2 700 résultats individuels et les neuf résumés enregistrés en 3a.1b.
- Campagne v4. Graines 1 à 300, Cloche fendue, 2 700 résultats, aucun arrêt technique. Les neuf résumés ont été recomptés à partir des lignes individuelles.
- Contrôles visuels à 1280 × 720, 1600 × 900 et 1920 × 1080. Galerie, clics, survols, reprises, cinq élites et finale avec les deux rendus de la carte. Les planches couvrent 22 acteurs animés, 145 séquences à cinq instants et 2 023 poses pour les attaches des mains. Le Guetteur est contrôlé dans la galerie.
- Relecture visuelle. Les mains du Saint, le bras de la Matrone et l’ombre unique du survivant des Jumeaux ont été contrôlés après retouche. L’accord du joueur sur les silhouettes est provisoire. Certains coudes restent anguleux et des accessoires peuvent occulter les doigts pendant un geste.

## Suite à décider

Les [quatre pistes d’interface](ART_DIRECTION.md#interface-de-combat-à-étudier) ont été validées dans le [lot 3a.2b](Veille-3a2b.md). La difficulté reste à étudier en 3a.5. Les autres rencontres événementielles et finales relèvent de lots séparés.
