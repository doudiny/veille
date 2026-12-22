# Veille · Lot 3a.2b · Interface de combat

22 décembre 2026 · Interface validée par le joueur et intégrée sur `main` à partir du commit documentaire `ddb872f`.

[Arbitrages](DECISIONS.md#interface-de-combat--3a2b) · [Direction artistique](ART_DIRECTION.md#interface-de-combat) · [Combat](COMBAT.md) · [Suivi](PROGRESS.md)

## Les cinq décisions du joueur

1. **Main en éventail.** Arc léger avec le centre surélevé et une rotation progressive aux extrémités. Les cartes se recouvrent légèrement quand la main se remplit. Au survol, la carte se redresse, monte et grandit de 25 %. Ses voisines s’écartent. Montrer toutes les cartes jusqu’à dix puis permettre un défilement horizontal. Aucune limite de main dans les règles.
2. **Décor visible.** Supprimer le bandeau sombre derrière la main. Chaque carte projette une ombre légère. Les compteurs d’énergie, de pioche et de défausse ont leurs propres supports. Conserver les commandes du bas et l’accès aux autres piles.
3. **Ciblage.** Remplacer le grand rectangle visible par un halo blanc qui épouse la silhouette animée. Éclairer la cible unique, tous les ennemis concernés en zone ou le personnage pour une action personnelle. Conserver de grandes surfaces de sélection, la prévision des effets et la flèche courbe, affinée. Aucune lueur sur une cible invalide. Retirer la lueur dès l’annulation ou la mort.
4. **Intentions.** Bulles de bande dessinée sur parchemin ivoire vieilli, bord noir irrégulier et pointe vers leur auteur. Pictogrammes colorés et valeurs immédiatement lisibles. Donner le détail au survol. Séparer nom, PV, armure et statuts de la bulle. Conserver les impacts multiples, la cible d’un soutien et les informations cachées. Adapter le placement aux formations jusqu’à cinq adversaires.
5. **Mouvement.** Harmoniser pioche, défausse, déplacement, survol et ciblage. Les animations de combat des personnages et la reprise de leurs articulations feront l’objet d’une autre passe.

## Journal des ajustements du 22 décembre 2026

Le joueur a complété les cinq décisions pendant les essais. Ces précisions concernent la disposition de l’interface.

- **Abaisser le champ de bataille.** La ligne de sol, les acteurs et les intentions descendent de 32 unités à la résolution de référence de 1280 × 720. Les zones de sélection, le halo et l’aperçu suivent le même décalage. Le bas d’une silhouette reste une cible valide.
- **Montrer les points de vie sur les personnages.** Dans chaque jauge, lire le nombre de PV restants et le maximum. La barre verte et le bouclier chiffré suivent la taille du héros. Les adversaires ont une jauge rouge et l’armure séparée. Le bouclier du joueur représente le blocage existant, y compris à zéro. Le cartouche reste immobile pendant une attaque pour ne pas gêner la lecture.
- **Répartir les piles de part et d’autre de la main.** Lors d’un tour ordinaire, l’énergie, le Deck et la pioche sont à gauche, la défausse et les cartes épuisées à droite. Le Deck et la pioche ont chacun leur accès, avec les règles de consultation existantes. L’ancienne disposition centrale cachait l’énergie au survol. Les actions du bas et les choix imposés restent accessibles avec leurs restrictions habituelles.

Le joueur a retenu cette disposition à la réception du lot.

## Réalisation et vérification

Le développement couvre les combats de l’aventure, de la galerie et du duel. Les données, le pilote, l’équilibrage, les illustrations existantes et les sauvegardes sont conservés. Les animations ne font avancer aucun générateur de jeu. Un survol, un changement de cible ou une annulation ne consomme ni carte ni énergie.

- **Développement** — disposition, transitions de main, déplacement et choix de cible.
- **Direction artistique** — bulles, pictogrammes, ombres, compteurs et cohérence graphique.
- **QA** — essais automatisés, clic et glisser-déposer, reprise, profils isolés et captures.
- **Intégration** — scène, halo, raccord des vues, relecture, suivi et recette avec le joueur.

Comparer le duel et les groupes de un, trois et cinq ennemis à 1280 × 720, 1600 × 900 et 1920 × 1080. Exercer les mains de une à dix cartes puis les grandes mains. Contrôler les bords de l’éventail, la stabilité du survol, l’accès aux piles, le choix obligatoire, la redirection et la disparition d’une cible. Vérifier les textes et les gestes sur le décor. Utiliser exclusivement les profils isolés du [README](../../README.md).

## Recette locale · base documentaire `ddb872f`

La copie `3a2b-combat/integration` conserve la livraison validée. Avant le transfert sur `main`, les empreintes des fichiers ont été comparées à celles du dernier passage réussi de `node tools/veille.mjs test`. Le suivi local est clos.

### Contrôles reproductibles

Depuis la racine du projet, utiliser Godot 4.8 standard avec les assertions activées. Les tests créent leurs parties sous `user://tests/`. Les chemins des captures figurent dans les sorties de chaque commande.

```sh
godot --headless --import
godot --headless --quit
godot --headless --script tests/check.gd
godot --fixed-fps 60 --disable-vsync --script tests/combat_ui_visuals.gd -- --test-profile
godot --fixed-fps 60 --disable-vsync --script tests/duel_visuals.gd -- --test-profile
godot --fixed-fps 60 --disable-vsync --script tests/folio_visuals.gd -- --test-profile
godot --fixed-fps 60 --disable-vsync --script tests/bestiary_visuals.gd -- --test-profile
```

| Vérification | Observations sur profil isolé |
|---|---|
| [Gestes en combat](../../tests/combat_ui_visuals.gd) · graines 4, 5, 9 et 16 | Duel et formations de 1, 3 et 5, mains de 1 à 10 puis 14 cartes, survol des dix emplacements, défilement au clavier et à la molette, consultation et retour. Mesures de la vie et du blocage, sélection aux pieds, annulations, redirection, défausse obligatoire et reprise. 46 PNG par taille avec les scénarios de groupe, dont 38 propres à la nouvelle suite. |
| [Duel](../../tests/duel_visuals.gd) et [illustrations](../../tests/folio_visuals.gd) | Cinq peuples, états, reprise et revanche, 112 modèles et sept formats de main. Contrôle visuel complémentaire des cartouches de l’Orc et du Gobelin. |
| [Galerie](../../tests/bestiary_visuals.gd) · graine 2 | 23 fiches, gestes et combats. Cinq reprises historiques. L’aventure mise en pause est conservée. |
| Parcours complémentaires sans fenêtre | `duel_visuals`, `multi_visuals`, `deck_visuals`, `mage_visuals`, `rogue_visuals`, `encounter_visuals` et `map_visuals` avec `--headless --fixed-fps 60 --script tests/<suite>.gd -- --test-profile`. Ces contrôles vérifient les gestes et états sans juger du rendu. |

### Points de vigilance

Le contrôle à trois tailles porte sur 1280 × 720, 1600 × 900 et 1920 × 1080. Le premier essai du compteur central masquait l’énergie. Le changement de disposition et le contrôle des piles pendant le survol couvrent ce cas. Le dessin du halo combine ses trois épaisseurs en une passe pour être compatible avec le compilateur sans fenêtre.

À dix cartes, le chevauchement peut cacher une partie du texte d’une voisine. Le survol met la carte concernée au premier plan. Les illustrations et les articulations des personnages sont inchangées.
