# Veille · Lot 2a.4 — Passifs de combinaison

## Consigne pour Codex

Lire AGENTS.md et les versions locales de docs/veille/ROADMAP.md, PROGRESS.md, UNIVERS.md et PASSIFS.md. Vérifier l’état du dépôt et les commandes de test du README. Préserver les changements locaux. Si les identifiants de cartes ont déjà été normalisés, conserver leur convention. MAGE.md est un brouillon de conception pour plus tard.

## À réaliser

- Définir les 15 passifs de PASSIFS.md dans un catalogue de données. Vérifier l’unicité par couple et la validité des références. Les cinq peuples verrouillés restent hors du lot. Un déblocage simulé sans passif doit rester consultable sans erreur, sans effet inventé.
- Présenter le passif de chaque profil à la sélection, au récapitulatif et dans l’historique des nouvelles incarnations. Rendre lisible la différence entre effet actif et effet prévu. Éviter de figer un texte de bonus distinct du calcul.
- Activer dans le duel du Guerrier les quatre effets pris en charge. Le Gobelin attend les statuts négatifs. Déclarer les autres effets et documenter leur dépendance. Ne pas simuler un statut, inventer une monnaie, modifier les decks ni développer les lots 2b.
- Préserver la génération, les graines et le profil isolé. Sauvegarder l’identifiant et les états utiles au combat. Distinguer une reprise d’une nouvelle incarnation. Un ancien duel sans identifiant doit continuer sans passif même si sa race est connue. Ne pas réécrire les anciennes données historiques. Préserver les règles de revanche et de statistiques.
- Conserver le fichier ROADMAP.md et PROGRESS.md du dépôt, mettre à jour uniquement les entrées concernées. Documenter les passifs disponibles et différés. Examiner le statut Git de tests/baseline_tmp.gd mentionné dans le bilan précédent. Ne supprimer aucun travail local.

## Tests ciblés en complément des suites existantes

| Scénario | Résultat |
|---|---|
| Humain | Une Garde ne consomme pas la réduction. La première attaque à 1 coûte 0, la seconde coûte 1. Une action annulée ne déclenche rien. |
| Elfe | 6 dégâts entièrement absorbés donnent une carte supplémentaire au tour suivant. Une perte de 1 PV empêche le bonus. Aucune pioche gratuite au premier tour. |
| Nain | Après une attaque laissant 7 points d’armure, le tour suivant commence avec 4. Si le reliquat est de 2, il reste 2. |
| Orc | Bonus de 0, 2 et 4 pour trois attaques successives. Après une Garde ou un changement de tour, reprise à 0. Une reprise depuis la sauvegarde conserve la série en cours. |
| Gobelin | Aucun bonus sur le Guetteur sans statut. Afficher que le mécanisme attend les statuts. |
| Compatibilité | Anciens duels sans race et avec race sans passif, nouvelle sauvegarde, reprise après action, revanche de test isolée. |
| Graine 1 | Guerrier elfe et Cloche fendue. Après les trois Heurts et la première attaque ennemie non bloquée, aucune pioche de discipline. Après Garde au tour 2, vérifier 52 PV, 7 de blocage, 2 énergies et 11 PV adverses. |

Vérifier les trois résolutions déjà utilisées si possible. Signaler les tests non exécutés. Donner le bilan, les fichiers modifiés et le parcours de test manuel. Aucun commit ni push.
