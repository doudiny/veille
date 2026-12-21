> Rapport historique. Les captures et liens locaux ont été omis. Les résultats concernent le lot indiqué.

# Veille — Lot 2b.1 terminé ✅

Les six étapes A à F sont terminées. Le moteur générique de cartes est implémenté, le duel historique est migré et les sauvegardes passent en version 2.

**Les 1 000 combats comparatifs reproduisent exactement les résultats du moteur du lot 2a.4.**

Aucune valeur d’équilibrage n’a été modifiée. Le générateur des personnages est intact.

---

## 1. Architecture implémentée

Trois nouveaux composants structurent le moteur.

| Composant                                                       | Responsabilité                                                                    |
| --------------------------------------------------------------- | --------------------------------------------------------------------------------- |
| card_catalog.gd   | Chargement, validation, versionnement et protection des définitions JSON          |
| card_instance.gd | Identifiants individuels, exemplaires et représentation des futures améliorations |
| card_resolver.gd | Calcul des valeurs, prévisualisation et résolution ordonnée des effets            |

Le moteur existant conserve la gestion des tours, des piles, de l’énergie, des statistiques et des conditions de victoire.

```
Catalogue JSON       Composition du deck
       │                       │
       └───────────┬───────────┘
                   ▼
             CardCatalog
                   │
             CardInstance
                   │
                   ▼
                Combat
                   │
             CardResolver
                   │
             CombatEffects
                   │
          ┌────────┴────────┐
          ▼                 ▼
       Aperçu           Exécution
```

Les trois cartes historiques utilisent désormais des définitions JSON. Les conditions spécifiques à `bash`, `guard` et `counter` ont été retirées du calcul de combat.

Les deux opérations disponibles sont `damage` et `gain_block`, conformément au périmètre validé.

---

## 2. Conservation du gameplay

Le deck actuel reste strictement identique.

| Carte             | Copies | Coût | Formule             |
| ----------------- | ------ | ---- | ------------------- |
| Heurt du bouclier | 4      | 1    | 4 + ⌊Force / 3⌋     |
| Garde             | 4      | 1    | 4 + ⌊Vitalité / 4⌋  |
| Contre            | 2      | 2    | 6 + armure actuelle |

Sont également conservés :

- Les dix exemplaires et leur ordre initial.
- Le mélange déterministe.
- Les trois artefacts.
- Les cinq passifs du Guerrier, dont celui du Gobelin toujours différé.
- Les statistiques et l’historique.
- Les défaites, victoires et revanches.
- Les valeurs du Guetteur.

### Vérification des effets multiples

Une carte fictive exclusivement présente dans les tests vérifie la résolution successive des opérations.

| Étape                        | Résultat attendu | Résultat obtenu |
| ---------------------------- | ---------------- | --------------- |
| Armure initiale              | 3                | 3 ✅             |
| Gain d’armure                | 5                | 5 ✅             |
| Armure finale                | 8                | 8 ✅             |
| Dégâts calculés              | 10               | 10 ✅            |
| Dégâts annoncés par l’aperçu | 10               | 10 ✅            |
| Mutation pendant l’aperçu    | Aucune           | Aucune ✅        |

Cette carte est absente du catalogue de production.

---

## 3. Résultats des tests automatisés

Les références ont été capturées avec le moteur du lot 2a.4 avant toute modification fonctionnelle.

Elles sont conservées dans tests/fixtures.

| Vérification                                    | Résultat           |
| ----------------------------------------------- | ------------------ |
| Compilation et lancement Godot 4.8              | ✅                  |
| 1 000 combats comparatifs                       | ✅ 1 000 identiques |
| 30 scénarios détaillés                          | ✅ 30 identiques    |
| 1 000 graines de génération                     | ✅                  |
| 3 000 profils de base                           | ✅ Inchangés        |
| 15 combinaisons passif et artefact              | ✅                  |
| 1 000 consultations répétées de la main humaine | ✅                  |
| 1 000 consultations répétées de la main orque   | ✅                  |
| Validation des catalogues                       | ✅                  |
| Rejet des valeurs fractionnaires invalides      | ✅                  |
| Effets multiples ordonnés                       | ✅                  |
| Tests historiques des passifs                   | ✅                  |
| Victoires, défaites et revanches                | ✅                  |
| Redémarrage dans un second processus            | ✅                  |

Les six groupes de tests produisent leurs marqueurs `OK`. Les commandes finales se terminent avec un code de sortie 0, sans erreur Godot ni erreur de script.

### Différences constatées

**Aucune divergence de gameplay.**

Deux difficultés techniques ont été identifiées et corrigées pendant les vérifications.

- Une stratégie automatisée exclusivement défensive pouvait prolonger indéfiniment certains combats. Elle joue désormais cinq tours défensifs avant de reprendre une stratégie normale.
- Godot relit les entiers JSON sous forme de flottants. La comparaison des traces tient désormais compte de cette représentation, tout en conservant le contrôle strict des valeurs numériques.

L’empreinte du fichier historique des duels a été vérifiée après la migration. Les références n’ont pas été modifiées pour faire passer les tests.

---

## 4. Sauvegardes version 2

Les trois niveaux de versionnement sont maintenant distincts.

| Version                | Valeur actuelle |
| ---------------------- | --------------- |
| Sauvegarde du profil   | 2               |
| Schéma JSON des cartes | 1               |
| Révision de gameplay   | 1               |

Chaque exemplaire dispose désormais d’une représentation individuelle.

```
{
  "instance_id": 3,
  "card_id": "bash",
  "upgrade_id": null
}
```

Le champ `upgrade_id` est facultatif et accepte déjà des identifiants comme `standard`, `vampiric_blade` ou `spectral_blade`.

Aucun effet d’amélioration n’est encore appliqué.

### Résultats des migrations

Trois profils historiques ont été capturés avant la migration.

| Sauvegarde                                  | Résultat               |
| ------------------------------------------- | ---------------------- |
| Ancien duel sans race ni passif             | ✅                      |
| Guerrier humain avec réduction consommée    | ✅                      |
| Guerrier orque avec série d’attaques active | ✅                      |
| Conservation des mains et des piles         | ✅                      |
| Conservation du générateur aléatoire        | ✅                      |
| Conservation des compteurs                  | ✅                      |
| Sauvegarde de secours                       | ✅                      |
| Carte inconnue                              | ✅ Écriture verrouillée |
| Révision indisponible                       | ✅ Écriture verrouillée |
| Exemplaire dupliqué                         | ✅ Détecté              |
| Pile incohérente                            | ✅ Détectée             |

Lors d’une migration, le fichier original est archivé dans `profile.json.v1` avant la réécriture du profil.

Tous les tests ont utilisé des profils isolés. Le véritable profil du joueur n’a pas été utilisé.

---

## 5. Vérification en fenêtre

Les contrôles ont été exécutés avec Godot 4.8 en rendu OpenGL.

| Écran                   | Résolution  | Résultat |
| ----------------------- | ----------- | -------- |
| Sélection               | 1280 × 720  | ✅        |
| Sélection               | 1600 × 900  | ✅        |
| Sélection               | 1920 × 1080 | ✅        |
| Récapitulatif           | 1280 × 720  | ✅        |
| Duel                    | 1280 × 720  | ✅        |
| Historique              | 1280 × 720  | ✅        |
| Actualisation de Contre | 1280 × 720  | ✅        |

Les quinze combinaisons de classe et de peuple ont également été affichées.

### Capture réelle après une Garde

À la graine 7, le Guerrier orque possède 7 de blocage. Les deux Contres affichent correctement 13 dégâts et il reste 2 énergies.

---

## 6. Fichiers créés et modifiés

### Nouveaux fichiers de production

| Fichier                                                                           | Contenu                                   |
| --------------------------------------------------------------------------------- | ----------------------------------------- |
| prototype_v1.json — cartes | Trois définitions historiques             |
| prototype_v1.json — deck   | Composition des dix exemplaires           |
| current.json                    | Révision utilisée pour les nouveaux duels |
| card_catalog.gd                     | Catalogue                                 |
| card_instance.gd                   | Exemplaires                               |
| card_resolver.gd                   | Résolution                                |

### Fichiers existants adaptés

- `data/duel.gd`
- `src/combat.gd`
- `src/card_button.gd`
- `src/main.gd`
- `src/chronicle.gd`
- `src/profile_store.gd`

`combat_effects.gd` est réutilisé avec son comportement existant. `departure.gd` est resté intact.

### Tests

- `tests/capture_duels.gd`
- `tests/duel_regression_checks.gd`
- `tests/card_engine_checks.gd`
- `tests/fixtures/duels.json`
- `tests/fixtures/v1_1.json`
- `tests/fixtures/v1_2.json`
- `tests/fixtures/v1_7.json`
- `tests/check.gd`
- `tests/passive_checks.gd`
- `tests/render_passives.gd`

### Documentation

- CARD_ENGINE.md — nouveau guide technique complet.
- ROADMAP.md — découpage de 2b.1 à 2b.9.
- PROGRESS.md — avancement et résultats.
- README.md — fonctionnement, migration et essais.

La feuille de route historique à la racine est conservée intacte, conformément à `AGENTS.md`.

---

## 7. Exemple d’ajout d’une carte uniquement en JSON

Le moteur accepte désormais une nouvelle carte utilisant les opérations existantes sans modification du GDScript.

Par exemple, dans une nouvelle révision de travail du catalogue :

```
{
  "id": "warrior.test_strike",
  "name": "Frappe d’essai",
  "class_id": "warrior",
  "type": "attack",
  "cost": 1,
  "target": "single_enemy",
  "effects": [
    {
      "op": "damage",
      "value": {
        "base": 7
      }
    }
  ]
}
```

Pour l’intégrer au deck de travail, il suffit ensuite de remplacer un exemplaire de Heurt par cette référence.

```
{
  "card_id": "warrior.test_strike",
  "count": 1
}
```

La nouvelle carte bénéficie automatiquement du calcul des coûts, des passifs offensifs, de la prévisualisation, des statistiques et des piles.

La procédure complète de création d’une nouvelle révision est documentée dans `CARD_ENGINE.md`.

Cet exemple n’a pas été ajouté au jeu.

---

## 8. Vérifications manuelles recommandées

Pour protéger ta sauvegarde habituelle, utilise le profil de test.

```
godot -- --test-profile
```

Vérifie la présence de la mention **PROFIL DE TEST**.

### Test 1 — Duel historique

1. Choisis la graine 1.
2. Sélectionne le Guerrier elfe.
3. Prends la Cloche fendue.
4. Joue les trois Heurts.
5. Termine le tour.
6. Joue Garde puis Contre.

Résultat attendu :

- 58 PV au départ.
- 52 PV après la première attaque du Guetteur.
- 7 de blocage après Garde.
- Contre affiche 13 dégâts.
- Victoire contre le Guetteur.

### Test 2 — Actualisation des cartes

Avec la graine 7 et la Cloche fendue :

1. Observe les deux Contres à 6 dégâts.
2. Joue Garde.
3. Vérifie que les deux Contres passent à 13 dégâts.
4. Vérifie qu’il reste 2 énergies.

### Test 3 — Sauvegarde et reprise

1. Ferme le jeu après avoir joué Garde.
2. Relance avec le même profil de test.
3. Clique sur « Reprendre le duel ».
4. Vérifie les cartes, leur ordre, l’énergie et le blocage.
5. Joue Contre.

### Test 4 — Passifs

| Graine | Vérification                                                                    |
| ------ | ------------------------------------------------------------------------------- |
| 1      | L’Elfe pioche une carte supplémentaire après avoir entièrement bloqué l’attaque |
| 2      | La première attaque de l’Humain est gratuite                                    |
| 4      | Le Gobelin conserve son passif différé                                          |
| 6      | Le Nain conserve jusqu’à 4 de blocage                                           |
| 7      | L’Orque reçoit les bonus successifs de 0, 2 puis 4 dégâts                       |

### Test 5 — Revanche

Vérifie qu’une revanche reproduit la main initiale et ne modifie pas les statistiques permanentes.

---

## 9. Limites restantes

Le moteur reste volontairement limité aux besoins du lot actuel.

- Deux opérations disponibles.
- Un seul ennemi.
- Un deck fixe pendant le duel.
- Aucun effet fonctionnel d’amélioration.
- Aucun statut ni critique.
- Aucun Pacte, contrat ou système d’incantation.
- Aucun nouveau personnage jouable.
- Aucune carte raciale.

La règle de Concentration du Mage est consignée dans la feuille de route pour le lot 2b.7.

Le contrôle manuel du confort de lecture et des interactions à la souris reste à effectuer sur ton écran.

---

## Bilan final

| Étape                        | État       |
| ---------------------------- | ---------- |
| A — Capture des références   | ✅ Terminée |
| B — Catalogue JSON           | ✅ Terminée |
| C — Exemplaires individuels  | ✅ Terminée |
| D — Résolution générique     | ✅ Terminée |
| E — Persistance et interface | ✅ Terminée |
| F — Tests et documentation   | ✅ Terminée |

**Le lot 2b.1 est implémenté et prêt pour ta validation.**

Le lot 2b.2 n’a pas commencé. Aucun commit ni push n’a été effectué.
