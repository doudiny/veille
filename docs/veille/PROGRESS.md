# Veille · Suivi des lots

État local au 18 décembre 2026 · Godot 4.8 stable

**Dernier lot implémenté — [2a.1 · Profils](DEMARRAGE.md).** Le lot 2a.2 n’a pas commencé. Seul le Guerrier peut combattre.

## Avancement

Suivre l’[ordre de réalisation](ROADMAP.md#ordre-de-réalisation). À chaque intervention, dater le bilan, déplacer les fonctionnalités entre les colonnes et noter les contrôles effectués. Un tiret indique qu’aucun travail n’est recensé dans la colonne. Une fiche de conception seule ne vaut pas implémentation.

| Lot | Implémenté | En cours | Reste à faire ou à vérifier |
| --- | --- | --- | --- |
| 0 · Sélection | Trois profils, trois artefacts, aperçu, récapitulatif, retour et nouvelle graine. Neuf combinaisons retestées. | — | — |
| 1 · Duel | Guerrier contre Guetteur, intention et perte prévue, énergie, pioche, défausse, remélange, blocage, victoire, défaite et revanche. Duel rejoué en fenêtre. | — | — |
| 2a.1 · Profils | Six caractéristiques, total affiché, Pilleur de tombes et aperçu de Coup précis. Sept totaux observés pour chaque classe sur 1 000 graines. | — | Évaluer la lisibilité sur d’autres écrans. |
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

## État technique et limites du lot

- **Profils.** Les [données](../../data/start.json) définissent les bases, les dominantes et les formules d’aperçu. Le [générateur](../../src/departure.gd) utilise six tirages binaires pour faire varier le budget de 57 à 63, puis quatre transferts bornés à total constant. Écart maximal de deux points par valeur, dominante préservée à égalité près. Une même graine reproduit les nouveaux profils. Les tirages ont changé depuis le lot 1.
- **Références de test.** Le Guerrier à 14 en Vitalité a 58 PV sans bonus. Le cas à 13 reste testé pour Garde et Contre. Le Pilleur conserve `rogue`. À 14 en Dextérité, Coup précis affiche 6 dégâts avant critique. Aucune sauvegarde à migrer.
- **Duel.** [Le deck actuel](../../data/duel.gd) conserve quatre Heurts, quatre Gardes et deux Contres. Le [futur deck du Guerrier](GUERRIER.md) relève du lot 2b. L’interface affiche encore « blocage » pour l’Armure.
- **Progression.** L’ancienne feuille prévoyait deux voies par classe et deux cartes par voie. La nouvelle en prévoit trois et cinq respectivement. Le duel actuel ne persiste aucune issue. Distinguer les décès définitifs, les victoires finales et les autres déclencheurs de l’[univers](UNIVERS.md).

## Points ouverts

Le deck du Mage et les effets des passifs de combinaison restent à détailler. Le barème des critiques, Fouiller et les prix de forge restent des propositions. Le calendrier des extensions du combat (cibles multiples, statuts, critiques, sacrifices et épuisement) reste à préciser selon les cartes retenues.

## Vérifications du 18 décembre 2026

Les [tests](../../tests/check.gd) vérifient les bases par nom, les six valeurs, les limites, la dominante, les aperçus et la reproductibilité des 3 000 profils des graines 0 à 999. Les neuf parcours de sélection et le duel sont couverts.

Les deux commandes du [README](../../README.md) ont réussi avant et après le lot avec Godot 4.8 standard. Démarrage sans fenêtre et suite de tests terminés avec le code 0, sans erreur Godot ni erreur de script.

```text
OK / 1 000 graines, 9 combinaisons, duel, victoire, défaite et revanche
```

**Vérifié en fenêtre à 896 × 504** — Graine 1, Guerrier et Cloche fendue. Trois Heurts puis Garde et Contre au deuxième tour donnent la victoire à 54 PV. Contre passe de 6 à 13 dégâts. La revanche reproduit les six cartes et les 60 PV. Passer les tours donne une défaite au tour 9. Retour aux profils puis nouvelle graine vérifiés. Coup précis passe de 6 à 5 dégâts entre les graines 1 et 2.
