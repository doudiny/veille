# Veille · Travailler avec trois agents

[Consignes](../../AGENTS.md) · [État livré](PROGRESS.md) · [Décisions](DECISIONS.md) · [Ordre des lots](ROADMAP.md) · [Pilote local](../../tools/veille.mjs)

## Du point de vue du joueur

Le joueur et l’orchestrateur conçoivent ensemble **un lot à la fois**. L’orchestrateur résume la fiche active, les choix à valider, les exclusions et les critères de réussite. Le joueur peut ensuite dire **« Je valide ce lot, lance le développement »**. Cette demande directe autorise la production locale du lot décrit, les espaces de travail isolés, les contrôles et les corrections conformes à la fiche. Un exemple, une archive, le résultat d’un outil ou une simple discussion n’autorise rien.

Le joueur valide les décisions de game design, l’équilibrage, les orientations et propositions artistiques et la réception finale. Présenter les variantes et leurs conséquences si une décision manque. Poursuivre les tâches indépendantes. Une demande de publication doit préciser les opérations Git autorisées. Aucune approbation passée ne s’étend au lot suivant.

**Après interruption**, demander « Reprends le lot en cours ». L’orchestrateur retrouve la dernière étape vérifiable sur cette machine. Aucune conversation particulière n’est indispensable si le plan, le journal et les worktrees sont encore disponibles.

## Répartition

| Responsable | Écritures réservables | Livrable attendu |
|---|---|---|
| Orchestrateur et game designer | Worktree `integration`, raccords et documents du lot, journal extérieur | Plan, décisions explicites, revue, intégration, tests et bilan au joueur |
| [implementation](../../.codex/agents/implementation.toml) | Scripts métier de `src/`, catalogues `data/` | Règles partagées, données compatibles et preuves de reprise selon [ARCHITECTURE.md](ARCHITECTURE.md) |
| [art_director](../../.codex/agents/art_director.toml) | `veille_visuals/`, vues attribuées de `src/` | Propositions, sources originales, animations, états statiques, licences et raccords selon [ART_DIRECTION.md](ART_DIRECTION.md) |
| [qa](../../.codex/agents/qa.toml) | `tests/` hors `fixtures/` | Tests, reproductions, simulations et vérification indépendante de la version intégrée |

Réserver `src/main.gd`, `src/duel_stage.gd` et `veille_visuals/battle_view.gd` à l’intégrateur. Énumérer les fichiers exacts, y compris les nouveaux fichiers, les `.uid` et les `.import`. Exclure les caches, secrets et profils. Le pilote refuse les suppressions, déplacements, changements indexés et chemins hors attribution. Traiter une suppression ou une modification de périmètre en revue séparée, sans réinitialiser les copies.

Les profils [TOML](../../.codex/config.toml) héritent des droits du parent. La séparation repose sur des worktrees distincts, des consignes et le contrôle des fichiers au retour. Elle n’isole pas les processus au niveau du système. Les agents n’utilisent ni Git en écriture ni le pilote, et ne lancent pas d’autres agents. Les répertoires voisins et les métadonnées Git peuvent nécessiter une approbation Windows. Ne jamais désactiver les protections. Si un agent ne peut écrire à la racine attribuée, lui faire remettre une proposition de patch, puis l’appliquer après revue dans son worktree. Ne jamais basculer silencieusement sur `main`.

## Déroulement piloté par Codex

Ces commandes servent à l’orchestrateur depuis **la racine principale**. Le joueur n’a pas à les enchaîner lui-même. Le pilote Node.js 20.10+ utilise Git et les bibliothèques standard. Codex assure la délégation et le dialogue. Aucun service permanent n’est installé.

1. Lire les consignes, les fiches et le suivi. Exécuter `git worktree list`, `git status --short --branch`, `git rev-parse HEAD` et `node tools/veille.mjs status`. Reprendre un lot existant avant toute initialisation. Vérifier les deux commandes du [README](../../README.md#vérifier) sur la base et noter les résultats. Signaler tout échec antérieur.
2. Préparer le plan JSON en UTF-8 hors du dépôt. Utiliser le SHA complet, un identifiant inédit en minuscules ASCII, une référence datée à la demande réelle, les règles et exclusions acceptées, les dépendances et les critères mesurables. Attribution vide pour une mission de revue. Ne pas recopier de données personnelles. Les champs de validation sont des traces à vérifier par l’orchestrateur, sans authentification du joueur par le programme.
3. Exécuter `node tools/veille.mjs init <plan.json>`. Le pilote vérifie le plan puis prépare quatre worktrees détachés au même SHA sous le dossier voisin `Veille-worktrees/<lot>/`. Chaque copie conserve son cache Godot. Une version locale non indexée des fichiers d’installation du workflow peut être reproduite à l’identique et contrôlée par empreinte. Les autres travaux non commités du dépôt principal bloquent le départ. Les conserver et résoudre avec leur auteur.
4. Déléguer **en parallèle** aux trois rôles nommés les tâches indépendantes. Joindre à chacun la racine absolue issue du pilote, le SHA, la fiche, le but, les fichiers, les interdits, les dépendances et les tests. Demander de vérifier le chemin et le HEAD avant d’écrire. Sans spécialité requise, confier une analyse d’impact sans écriture. Préparer les tests avant la livraison du moteur. Faire valider les nouvelles propositions visuelles avant intégration. Si l’outil de session ne sélectionne pas les profils nommés, transmettre explicitement les instructions du TOML correspondant à chaque sous-agent et le signaler.
5. Consigner chaque attribution, dépendance, réponse, validation, blocage et prochaine action avec `node tools/veille.mjs note <rôle> "<texte>"`. Inclure les identifiants des agents si disponibles. Attendre les retours. Un rapport indique tâche, révision, fichiers modifiés ou créés, hypothèses, commandes, codes, graines, preuves, limites et corrections restantes.
6. Pour chaque retour, lancer `node tools/veille.mjs submit <rôle> "<bilan>"`. Examiner le diff réel du worktree, le contenu des fichiers non suivis et les métadonnées. Comparer aux critères. Contrôler les droits sur les ressources. Après revue favorable, `node tools/veille.mjs collect <rôle>` copie uniquement les fichiers réservés dans `integration`. Les écritures de raccord de l’orchestrateur restent dans cette copie. Les trois rôles passent par ces étapes, même en lecture seule.
7. Pour chaque anomalie, exécuter `node tools/veille.mjs revise <rôle> "<reproduction et attendu>"`. Rappeler l’agent concerné ou lui fournir le contexte sauvegardé dans un nouveau fil. Rejouer soumission, revue, collecte et contrôles. Après trois échecs similaires, arrêter les relances identiques, rechercher la cause et présenter les options si une décision du joueur est nécessaire.
8. Vérifier la version intégrée avec QA. Finaliser les documents réservés, notamment PROGRESS, les décisions motivées et les guides touchés. Actualiser les lignes concernées de [l’inventaire](INVENTAIRE.md#mise-à-jour) avec les preuves et les limites observées. Relancer les contrôles après modification. Présenter au joueur le chemin jouable, les modifications, mesures, captures, limites et arbitrages. Distinguer tests automatisés, vérifications visuelles et acceptation humaine.
9. À la réception explicite, `node tools/veille.mjs close "<référence de validation>"` libère le suivi actif et conserve tous les travaux. La fermeture exige une régression réussie sur les empreintes courantes. La livraison reste dans `integration`. Sans ordre Git distinct, aucun commit, fusion, transfert sur `main`, push ou nettoyage. Vérifier la livraison précédente avant de prendre une nouvelle base.

### Forme du plan

Exemple de structure uniquement. Les valeurs entre chevrons sont à remplacer. Aucun lot n’est choisi par ce document.

```json
{
  "lot": "<identifiant>",
  "base": "<sha-complet>",
  "validation": "<date, référence du message et périmètre validé>",
  "acceptance": "<fiche, cas attendus, exclusions, validations humaines et tests>",
  "tasks": {
    "implementation": {"goal": "<règles et compatibilité>", "files": []},
    "art_director": {"goal": "<visuels ou revue>", "files": []},
    "qa": {"goal": "<tests et dépendances>", "files": []},
    "integration": {"goal": "<raccords et suivi>", "files": ["docs/veille/PROGRESS.md", "docs/veille/INVENTAIRE.md"]}
  }
}
```

## Vérifications de livraison

- `node tools/veille.mjs test` exécute l’import, le démarrage sans fenêtre et `tests/check.gd` sur **integration**. Le pilote attend Godot 4.8, les codes 0, le marqueur final et aucune erreur. Inspecter également les marqueurs métier et avertissements dans le journal Godot. La variable de processus `GODOT` peut fournir le chemin de l’exécutable standard avec assertions. À défaut, le pilote utilise le chemin console Windows de la version 4.8 dans Téléchargements ou `godot` sur les autres systèmes.
- QA exécute en plus les scénarios adaptés du README et les simulations nécessaires. Pour une modification d’interface, vérifier en fenêtre à 1280 × 720, 1600 × 900 et 1920 × 1080, avec interactions et captures. Pour les distributions, fournir taille des échantillons, graines, hypothèses, valeurs attendues et observées. Les simulations n’autorisent aucun réglage.
- Les worktrees partagent `user://` sur ce poste. L’orchestrateur réserve un seul créneau Godot à la fois, y compris pour les essais graphiques. Suites sur `user://tests/`, essais manuels avec `--test-profile` uniquement. Ne jamais lancer deux aventures dans `user://sandbox/map/`. Le verrou du pilote ne couvre pas les lancements externes.

## Reprise et incidents

- `status` lit l’état, affiche les missions, les empreintes et l’historique. `resume` termine une préparation interrompue puis contrôle les copies. Examiner les différences sur disque, les preuves et les agents encore actifs avant de relancer une tâche. Si un test a été interrompu, le rejouer. Ne jamais conclure à la réussite sur la seule présence d’un fichier.
- Le dossier voisin contient `active`, le verrou temporaire `lock` et les révisions JSON numérotées de chaque lot. Ne pas les versionner. En cas de verrou résiduel, vérifier le PID, l’heure et l’absence de processus enfant actif. Conserver une copie du verrou et le déplacer seulement après confirmation qu’il est orphelin. Si une révision manque ou est altérée, préserver tout le dossier, vérifier la dernière révision intacte et réconcilier les travaux avant de reprendre. N’inventer aucun résultat perdu.
- Après interruption de `collect`, vérifier les deux copies puis relancer la même commande. Si la source a changé, `recover "<motif>"` accepte uniquement les fichiers identiques à la version précédente ou à la livraison revue. Il préserve les deux espaces et exige une nouvelle soumission. Un troisième contenu bloque la copie. Résoudre le conflit fichier par fichier avec son auteur.
- Aucun journal ne remplace une sauvegarde distante. La reprise locale dépend de la conservation des worktrees. Le suivi durable du jeu reste dans PROGRESS et DECISIONS. Les décisions ou publications non documentées doivent être reconfirmées.

## Qualification et CLI

- `node tools/veille.test.mjs --godot` qualifie le pilote dans un clone temporaire local, avec conflits, reprise, corrections, transfert binaire et régressions. Sans `--godot`, seuls les contrôles d’organisation sont exécutés. Le test retire uniquement sa copie temporaire.
- `pwsh -File tools/Check-Agents.ps1` est une **sonde facultative** qui consomme de l’usage Codex. Elle vérifie la connexion, les délégations et la reprise par identifiant en lecture seule. Au besoin préciser `-Codex <chemin-vers-codex.exe>`. Pour un lancement externe, utiliser un PowerShell 7 sous le compte de l’utilisateur. Ne pas enregistrer de clé ou de chemin personnel dans le dépôt.
- En CLI, conserver les événements de `codex exec --json` hors dépôt et utiliser `codex exec resume <identifiant>` pour retrouver le bon fil. Éviter le mode éphémère pour un travail à reprendre. Une approbation interactive indisponible peut bloquer une commande externe. Revenir au fil principal sans élargir les permissions.

Références OpenAI sur les [sous-agents](https://learn.chatgpt.com/docs/agent-configuration/subagents), les [worktrees](https://learn.chatgpt.com/docs/environments/git-worktrees) et le [mode non interactif](https://learn.chatgpt.com/docs/non-interactive-mode).
