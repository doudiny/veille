> Rapport historique. Les captures et liens locaux ont été omis. Les résultats concernent le lot indiqué.

# Veille — Lot 2c.1 bis terminé

La nouvelle carte procédurale est intégrée et jouable. Les tests automatisés et les contrôles en fenêtre passent aux trois résolutions.

J'ai également intégré les ressources livrées par Codex Design, sans modifier ses fichiers graphiques.

## 1. Résultat visuel

### Ancienne carte

### Nouvelle carte

### Après la découverte du chemin secret

### Mode agrandi

### À l'approche du boss

Télécharger les 51 captures avant/après et du rendu de secours

## 2. Comparaison des générateurs

Les mesures portent sur **1 000 graines et 100 000 parcours simulés par version**, avec une sélection uniforme parmi les destinations accessibles à chaque déplacement.

### Liberté d'exploration

| Indicateur                         | Ancienne carte | Nouvelle carte |
| ---------------------------------- | -------------- | -------------- |
| Destinations initiales             | 2              | **4**          |
| Largeur maximale                   | 2              | **7**          |
| Routes indépendantes               | 2              | **4**          |
| Lieux intermédiaires moyens        | 28             | **83,51**      |
| Tracés distincts sur 1 000 graines | 793            | **1 000**      |
| Itinéraires complets moyens        | 683            | **14 767**     |
| Itinéraires minimum                | 108            | 4 481          |
| Itinéraires maximum                | 1 430          | 46 824         |

Le nombre moyen d'itinéraires possibles est multiplié par **21,6**.

### Choix réellement rencontrés par le joueur

| Indicateur par aventure                                  | Avant | Après       |
| -------------------------------------------------------- | ----- | ----------- |
| Déplacements offrant un choix                            | 8,48  | **10,60**   |
| Choix entre catégories différentes                       | 6,48  | **7,23**    |
| Destinations proposées par déplacement                   | 1,57  | **1,99**    |
| Embranchements à trois destinations                      | 0     | **2,30**    |
| Parcours avec au moins deux embranchements triples       | 0 %   | **68,56 %** |
| Plus longue portion sans choix, en moyenne               | 2,67  | **1,08**    |
| Maximum de déplacements forcés consécutifs avant le boss | 7     | **2**       |
| Événements rencontrés                                    | 4,50  | **4,27**    |

La cible de deux embranchements triples sur un parcours médian est atteinte.

### Convergences et diversité

| Indicateur                                                | Avant   | Après       |
| --------------------------------------------------------- | ------- | ----------- |
| Proportion de lieux à entrées multiples                   | 53,57 % | **44,52 %** |
| Bifurcations permettant une jonction dès l'étape suivante | 100 %   | **76,87 %** |
| Fausses bifurcations imposant une jonction immédiate      | 0       | **0**       |
| Suites distinctes de catégories sur trois étapes          | 3,45    | **5,71**    |
| Générations de secours utilisées                          | 0       | **0**       |

**Un point mérite encore ton appréciation en jeu.** Les convergences locales restent possibles. Leur densité diminue, tandis que quatre chemins entièrement indépendants permettent désormais de traverser le monde sans partager une seule salle intermédiaire.

Le nombre brut de convergences augmente mécaniquement avec le triplement du nombre de lieux.

## 3. Fonctionnalités intégrées

### Génération

- Sept colonnes logiques.
- Quatre destinations initiales.
- Quatre routes principales indépendantes.
- Embranchements doubles et triples.
- Aucun croisement ambigu.
- Quinze étapes conservées.
- Boss déterminé dès la génération.
- Validation automatique du graphe et solution de secours déterministe.

### Affichage

- Géographie ordinaire entièrement visible.
- Brouillard masquant les catégories au-delà de trois déplacements accessibles.
- Icônes remplaçant les textes permanents.
- Destinations disponibles mises en évidence.
- Différenciation des chemins parcourus et délaissés.
- Légende rétractable.
- Zoom et retour à la vue complète.
- Identité du boss toujours visible.

### Narration

- Conservation du puits, de la sacristie et du beffroi.
- Chemin secret entièrement absent de la présentation avant sa découverte.
- Confirmation neutre des déplacements.
- Aucun avertissement concernant la perte d'une quête.
- Journal limité aux découvertes du personnage.

## 4. Architecture et compatibilité

Le générateur possède désormais deux versions.

| Version | Utilisation                              |
| ------- | ---------------------------------------- |
| V1      | Reprise des anciennes aventures          |
| V2      | Nouvelles aventures sur la carte élargie |

Les anciennes sauvegardes conservent leur géographie et leur progression.

J'ai séparé les responsabilités dans les fichiers suivants.

| Fichier                                                               | Responsabilité                             |
| --------------------------------------------------------------------- | ------------------------------------------ |
| abbey.gd                       | Génération et contenu des rencontres       |
| abbey_routes.gd         | Construction et validation des itinéraires |
| abbey_projection.gd | Filtrage des informations visibles         |
| abbey_view\.gd           | Intégration de la carte dans le jeu        |
| route_map.gd               | Présentation autonome de secours           |
| journey.gd                   | Progression et restauration                |
| profile_store.gd       | Compatibilité des versions                 |

Le contrat d'intégration avec Design est respecté. Les 29 fichiers de cartographie copiés depuis le relais sont identiques aux originaux.

La présentation reçoit uniquement les informations autorisées par le moteur. Elle ne peut donc pas révéler accidentellement une destination secrète au survol.

## 5. Résultats des tests

| Vérification                           | Résultat |
| -------------------------------------- | -------- |
| Démarrage Godot 4.8                    | ✅        |
| 16 groupes de tests historiques        | ✅        |
| Tests supplémentaires du lot           | ✅        |
| Comparaison sur 1 000 graines          | ✅        |
| Reproductibilité des générations       | ✅        |
| Compatibilité des anciennes cartes     | ✅        |
| Reprise entre six processus successifs | ✅        |
| Trois réponses au puits et évitement   | ✅        |
| Chemin secret                          | ✅        |
| Absence de révélation narrative        | ✅        |
| Guerrier, Mage et Pilleur              | ✅        |
| Zoom et zones de sélection             | ✅        |
| Rendu de secours                       | ✅        |
| `git diff --check`                     | ✅        |

### Contrôles en fenêtre

| Résolution  | Carte Design | Carte de secours |
| ----------- | ------------ | ---------------- |
| 1280 × 720  | ✅            | ✅                |
| 1600 × 900  | ✅            | ✅                |
| 1920 × 1080 | ✅            | ✅                |

Au total, **18 aventures complètes et 6 parcours de détour** ont été vérifiés en fenêtre sur les deux présentations.

Les déplacements utilisent les clics de l'interface. Les combats sont pilotés automatiquement par le moteur de test.

## 6. Comment tester toi-même

Dans Godot, ajoute ces arguments utilisateur aux paramètres d'exécution du projet.

```
--test-profile --map --seed=2
```

Ou depuis PowerShell, si Godot est dans ton PATH.

```
godot -- --test-profile --map --seed=2
```

**Attention aux anciennes sauvegardes.** Si tu reprends une aventure commencée avant cette modification, tu retrouveras volontairement son ancienne géographie. Commence une nouvelle aventure pour découvrir le nouveau générateur.

### Graines recommandées

| Graine | Finale provisoire      | Test conseillé                                      |
| ------ | ---------------------- | --------------------------------------------------- |
| **2**  | Les fidèles            | Découverte générale, trois classes et chemin secret |
| **1**  | La dernière procession | Guerrier et parcours jusqu'aux trois adversaires    |
| **5**  | Cortège silencieux     | Quête du Sonneur noyé et rencontre finale           |

Ces trois graines ont été testées jusqu'au bout.

### Pour découvrir la sacristie

Avec la graine 2 :

1. Choisis le Mage et la Cloche fendue.
2. Entre dans l'abbaye.
3. Prends le sanctuaire complètement à gauche.
4. Rejoins le puits.
5. Coupe la corde.
6. Reste à gauche à la troisième étape.
7. À la quatrième étape, prends la deuxième destination en partant de la gauche.
8. Sélectionne la sacristie désormais accessible.

Tu peux également recommencer en répondant aux trois coups du puits pour tester l'autre variante.

## 7. Documentation

Les documents suivants sont actualisés.

- README.md
- EXPLORATION.md — règles et statistiques détaillées
- ROADMAP.md
- PROGRESS.md

Le comparatif est reproductible avec cette commande.

```
godot --headless --script tests/route_stats.gd
```

## 8. Mon avis pour la prochaine validation

Je te recommande de tester particulièrement trois aspects avant de valider définitivement cette carte.

- Le sentiment de liberté offert par les quatre chemins principaux.
- La fréquence des convergences locales.
- La lisibilité des itinéraires éloignés sous le brouillard.

Les objectifs quantitatifs du lot sont atteints. Le ressenti d'exploration et l'équilibrage des destinations restent à valider en jouant.

**Je me suis arrêté au lot 2c.1 bis. Aucun développement du lot 2c.2, aucun commit et aucun push.**
