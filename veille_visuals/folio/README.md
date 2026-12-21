# Les cartes du Reliquaire

[Folio](folio.gd) adapte le cadre B de `Veille-Relais/Cartes/banc/folio/folio.gd` à la main et aux offres du jeu. Le composant réutilise [Lora Bold](../Lora_700Bold.ttf) et sa [licence OFL](../OFL.txt). Le banc de démonstration et le shader de bois des autres variantes restent dans le relais.

## Provenance des illustrations

- [Départ](depart/index.gd) reprend les 18 images référencées par `Veille-Relais/Cartes/DEPART.md`. Les quatre cartes Guerrier, cinq Mage, quatre Pilleur et cinq de peuple sont prioritaires sur les motifs de classe.
- [Guerrier](guerrier/index.gd) reprend les 24 récompenses et le heaume de secours `warrior.fallback.png` du lot décrit dans `Veille-Relais/Cartes/Guerrier/LIRE-MOI.md`.
- [Motifs](motifs.gd) dessine provisoirement une châsse violette pour les 29 récompenses Mage et un médaillon englouti pour `curse.drowned`. Ces dessins sont déterministes. Une étoile sert de secours hors des banques connues.

Les PNG et les registres gardent leurs noms et leur contenu d’origine. Conserver les fichiers `.uid` et `.import` avec chaque livraison. Les chemins d’import ciblent ce projet et les mipmaps sont activées pour le rendu des petites cartes.

## Intégration

Le bouton appelle `present_card(snapshot, 1, selected)` et relaie les changements de sélection avec `set_marked(active)`. Il garde le focus, les entrées et l’info-bulle. Le composant affiche les valeurs déjà calculées, y compris le coût en PV et le motif de refus, sans modifier le dictionnaire reçu.

`art_kind` identifie la provenance du visuel. Après dessin, `minimum` indique le plus petit corps utilisé et `layout_ok` contrôle les limites de placement. Ces mesures ne suffisent pas à garantir la lisibilité. Inspecter les titres sur deux lignes, les coûts, les refus et les valeurs longues dans le jeu à 1280 × 720, 1600 × 900 et 1920 × 1080.
