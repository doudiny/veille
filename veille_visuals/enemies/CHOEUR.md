# Le Chœur · Veille 3a.2

Les planches [Visages](choeur_visages.png) et [Habits](choeur_habits.png) ont été créées pour Veille avec ImageGen le 22 décembre 2026, à partir de la direction artistique du Guetteur. Ce sont les sources transparentes d’origine. Conserver leurs imports avec mipmaps. Aucune illustration tierce n’est nécessaire. Les mains, les manches et les attaches reprennent les [cycles](CYCLES.md). Les accessoires, les effets et les gestes du Chœur sont dessinés en GDScript.

Les cinq colonnes des deux planches correspondent aux mêmes modèles. Le découpage de [choir_figures.gd](choir_figures.gd) conserve la place des plumes, des pipes de l’orgue et de l’auréole brisée. Le mouvement du col et celui de l’ourlet sont indépendants.

| Rangée | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|
| Haute | Pleureuse | Copiste aveugle | Chevalier du chœur | Chantre dissonant | Confesseur |
| Basse | Saint décapité | Matrone des fosses | Dévoreur de noms | Scribe | Raturier |

Le [même acteur](abbey_cycles.gd) sert au portrait et à la rencontre. Les [six ordinaires](choir_enemies.gd) et les [quatre modèles des élites](choir_elites.gd) n’effectuent aucun tirage de jeu. Les chiens de la Matrone conservent leur dessin et leurs actions. L’état de phase donne la posture à restaurer après interruption. Le Saint porte sa tête puis la pose et dégaine. La Matrone s’abaisse après son deuil. Le survivant des Jumeaux déchire le registre et garde un feuillet.

Dans le profil de test, ouvrir **Bestiaire → Chœur**. Le bouton de geste fait défiler les actions sans combat. Le portrait d’un groupe distingue les frères et montre le survivant seul pendant la transition et les gestes de sa deuxième phase. Relire les deux côtés du poignet sur les planches des [contrôles de mouvement](../../tests/bestiary_motion.gd), notamment le passage du bouclier, les prises des registres et le dépôt de la tête.
