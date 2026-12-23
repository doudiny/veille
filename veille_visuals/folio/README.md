# Les cartes du Reliquaire

[Folio](folio.gd) adapte le cadre B de `Veille-Relais/Cartes/banc/folio/folio.gd` à la main et aux offres du jeu. Le composant réutilise [Lora Bold](../Lora_700Bold.ttf) et sa [licence OFL](../OFL.txt). Le banc de démonstration et le shader de bois des autres variantes restent dans le relais.

## Provenance des illustrations

- [Départ](depart/index.gd) reprend les 18 images référencées par `Veille-Relais/Cartes/DEPART.md`. Les quatre cartes Guerrier, cinq Reliquaire, quatre Pilleur et cinq de peuple sont prioritaires sur les motifs de classe.
- [Guerrier](guerrier/index.gd) reprend les 24 récompenses et le heaume de secours `warrior.fallback.png` du lot décrit dans `Veille-Relais/Cartes/Guerrier/LIRE-MOI.md`.
- [Motifs](motifs.gd) dessine une châsse violette pour les 29 récompenses Reliquaire et un médaillon englouti pour les quatre Malédictions. Une étoile sert de secours hors des banques connues.
- [Motifs du Pilleur](rogue_motifs.gd) associe les 37 identifiants de récompense à [six silhouettes provisoires](../../docs/veille/ART_DIRECTION.md#motifs-du-pilleur). Les dessins originaux sont réalisés directement en GDScript, sans texture supplémentaire ni tirage aléatoire. Garder le fichier `.gd.uid` avec la source.

| Famille | Silhouette | `art_kind` | Modèles |
|---|---|---|---:|
| Contrats | Parchemin scellé | `scroll` | 5 |
| Avarice | Coffre ouvert | `chest` | 4 |
| Mises et dépenses | Pièces d’or | `coins` | 7 |
| Hasard | Dé à vingt faces | `d20` | 4 |
| Cadavres | Crâne | `skull` | 6 |
| Techniques | Dague | `dagger` | 11 |

La famille indique la mécanique dominante. Le coffre identifie les effets liés aux réserves personnelles d’or. Les pièces regroupent les mises, les dépenses et leurs modificateurs. Les techniques incluent les effets de main et les attaques de vol. Les trois Malédictions de combat partagent le motif `souvenir` de la Malédiction existante.

Les PNG et les registres gardent leurs noms et leur contenu d’origine. Conserver les fichiers `.uid` et `.import` avec chaque livraison. Les chemins d’import ciblent ce projet et les mipmaps sont activées pour le rendu des petites cartes.

## Intégration

Le bouton appelle `present_card(snapshot, 1, selected)` et relaie les changements de sélection avec `set_marked(active)`. Il garde le focus, les entrées et l’info-bulle. Le composant affiche les valeurs déjà calculées, y compris le coût en PV et le motif de refus, sans modifier le dictionnaire reçu. Si le résumé contient un champ `cost_label`, celui-ci remplace le chiffre de l’énergie dans le blason. Cela permet de distinguer une carte injouable (« — ») d’une carte gratuite (« 0 »).

`art_kind` identifie la provenance du visuel. Après dessin, `minimum` indique le plus petit corps utilisé et `layout_ok` contrôle les limites de placement. Ces mesures ne suffisent pas à garantir la lisibilité. Inspecter les titres sur deux lignes, les coûts, les refus et les valeurs longues dans le jeu à 1280 × 720, 1600 × 900 et 1920 × 1080.
