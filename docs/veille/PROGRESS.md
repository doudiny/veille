# Veille · Suivi des lots

État local au 18 décembre 2026 · Godot 4.8 stable

**Dernier lot implémenté — 1, duel du Guerrier.** Aucun lot de gameplay en cours. Le prochain ticket est [2a.1 · Profils](DEMARRAGE.md). La préparation technique est terminée. Les valeurs et les cartes jouables restent celles du lot 1.

## Avancement

Suivre l’[ordre de réalisation](ROADMAP.md#ordre-de-réalisation). À chaque intervention, dater le bilan, déplacer les fonctionnalités entre les colonnes et noter les contrôles effectués. Un tiret indique qu’aucun travail n’est recensé dans la colonne. Une fiche de conception seule ne vaut pas implémentation.

| Lot | Implémenté | En cours | Reste à faire ou à vérifier |
| --- | --- | --- | --- |
| 0 · Sélection | Trois profils, trois artefacts, aperçu, récapitulatif, retour et nouvelle graine. Neuf combinaisons testées. | — | Recontrôler la lisibilité et les neuf parcours lors du passage à six caractéristiques. |
| 1 · Duel | Guerrier contre Guetteur, intention et perte prévue, énergie, pioche, défausse, remélange, blocage, victoire, défaite et revanche. | — | Vérifier en fenêtre les interactions et la lisibilité décrites ci-dessous. |
| 2a.1 · Profils | — | — | Ajouter la Dextérité, le Pilleur et son aperçu. Tester sur 1 000 graines les six valeurs, les totaux variables de 57 à 63 avant bonus, la dominante et la reproductibilité. Rejouer le duel. |
| 2a.2 · Historique | — | — | Enregistrer chaque incarnation au départ, les exploits, l’issue et la cause de mort. Restaurer le profil, vérifier la compatibilité et éviter les décès comptés deux fois. |
| 2a bis · Passifs | — | — | Associer un passif unique à chaque couple peuple et classe. Appliquer les bonus une fois. Vérifier les 15 couples initiaux et leur stabilité après chargement. |
| 2b · Trois styles | — | — | Construire trois decks de neuf exemplaires de classe et un de peuple. Ajouter un ennemi. Comparer les choix tactiques au deuxième tour sur cinq graines communes et évaluer le plaisir de jeu. |
| 3 · Premier monde | — | — | Deux combats, repos ou mini-boss, puis boss. Ajouter or et offres persistantes, dont une carte facultative sur trois en combat ordinaire. Reprendre entre salles avec PV et deck conservés, effets temporaires expirés. |
| 3b · Fragments | — | — | Inventaire et pouvoirs ennemis, fragment garanti de chaque boss. Tester trois activations puis une carte, l’annulation, l’inventaire plein et le double clic. |
| 3c · Forge et marchand | — | — | Forge sur la carte, améliorations par exemplaire, tarif croissant par visite et une destruction maximum. Vérifier la reprise et réserver les cartes neutres au marchand et aux événements. |
| 4 · Spécialisation | — | — | Trois voies par classe. Choix facultatif et définitif par événement ou en échange de la récompense de fin de monde. Vérifier le passif au combat suivant et les cinq cartes ajoutées aux offres sans modifier le deck. |
| 5 · Traversée | — | — | Monde A puis deux choix successifs parmi B, C et D, avec règles et boss locaux. Tester les six parcours sans répétition sur plusieurs graines. Mesurer durée et difficulté. |
| 6 · Récits | — | — | Flambeur, deux événements courts, chaîne en trois temps et tests de caractéristiques. Vérifier les conséquences sur tous les itinéraires et l’absence de gain répété après reprise. |
| 6b · Souvenirs | — | — | Programmer la rencontre unique du Fossoyeur à la cinquième mort définitive. Vérifier la reprise avant et après dialogue, l’origine des souvenirs et leur consommation définitive. |
| 7 · Héritage | — | — | Victoire finale et éditeur lié au profil permanent. Tester le verrouillage avant la victoire puis une traversée avec une classe créée après redémarrage. |
| 8 · Démo | — | — | Illustrations et sons originaux, transitions, réglages et export PC. Tester sauvegardes et textes à plusieurs résolutions, puis observer trois personnes sans explication. |

## Écarts à traiter dans les prochains lots

- **Profils.** Les [données](../../data/start.json), le [générateur](../../src/departure.gd), l’écran, les PV, Garde et les tests utilisent des clés nommées. La génération valide les clés et la dominante. Chaque transfert tente au plus 64 tirages, puis examine les paires dans un ordre déterministe. Le lot 2a.1 devra ajouter la Dextérité, les nouvelles bases et le budget variable. Les transferts actuels conservent encore le total de départ.
- **Références de test.** Le Guerrier de base passe de 13 à 14 en Vitalité, donc de 56 à 58 PV sans bonus. Adapter aussi les PV attendus après les attaques. Conserver le cas contrôlé à 13 pour Garde et Contre. Pour `rogue`, remplacer Voleur et Lame truquée par Pilleur de tombes et Coup précis, soit 6 dégâts avant critique à 14 en Dextérité. Aucune sauvegarde de profil dans le code actuel.
- **Duel.** [Le deck actuel](../../data/duel.gd) contient quatre Heurts, quatre Gardes et deux Contres. Le conserver en 2a.1. Le [futur deck du Guerrier](GUERRIER.md) relève du lot 2b. L’interface affiche encore « blocage » pour l’Armure. Les trois énergies, la pioche de cinq avec exception de la Cloche et l’expiration de la protection sont déjà compatibles avec [COMBAT.md](COMBAT.md).
- **Progression.** L’ancienne feuille prévoyait deux voies par classe et deux cartes par voie. La nouvelle en prévoit trois et cinq respectivement. Le duel actuel ne persiste aucune issue. Distinguer les décès définitifs, les victoires finales et les autres déclencheurs de l’[univers](UNIVERS.md).

## Points ouverts

Le deck du Mage et les effets des passifs de combinaison restent à détailler. Le barème des critiques, Fouiller et les prix de forge restent des propositions. Le calendrier des extensions du combat (cibles multiples, statuts, critiques, sacrifices et épuisement) reste à préciser selon les cartes retenues.

## Vérifications du 18 décembre 2026

Les 3 000 profils des graines 0 à 999 ont la même empreinte avant et après la préparation technique. Les [catalogues du Guerrier](GUERRIER.md) et du [Pilleur](PILLEUR.md) distinguent désormais les modèles par classe (`warrior.c01` et `rogue.c01` par exemple). Les identifiants jouables du duel sont conservés.

Les deux commandes du [README](../../README.md) ont réussi sur le prototype à cinq caractéristiques avec Godot 4.8 standard, hors bac à sable Windows. Démarrage sans fenêtre et suite de tests terminés avec le code 0, sans erreur Godot ni erreur de script.

```text
OK / 1 000 graines, 9 combinaisons, duel, victoire, défaite et revanche
```

**À vérifier en fenêtre** — Graine 1, Guerrier et Cloche fendue. Contrôler survol, clic sur toute la carte, jauges, coût insuffisant et actualisation de Contre après Garde. Gagner avec les Heurts, rejouer à graine identique, comparer les six cartes, perdre en passant les tours puis revenir aux profils. Ces contrôles visuels restent à faire lors de cette revue.
