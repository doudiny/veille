# Veille · Première tâche pour Codex Desktop

Dans le dossier contenant project.godot, ouvrir une conversation locale et envoyer la demande ci-dessous. Les fichiers de conception sont déjà au bon endroit si ce document se trouve dans docs/veille/.

## Demande à copier

Lis les consignes du dépôt, docs/veille/CONSIGNES.md et docs/veille/ROADMAP.md. Fusionne les consignes actualisées dans le fichier AGENTS.md de la racine en préservant mes instructions locales compatibles. Je valide explicitement le remplacement des anciennes règles à cinq caractéristiques. Vérifie le code et les tests actuels, puis implémente uniquement le lot 2a.1 décrit dans docs/veille/DEMARRAGE.md. Le duel du Guerrier est déjà développé, conserve-le. Exécute les tests, corrige les régressions et donne-moi un parcours de test dans Godot. Ne fais ni commit ni push.

## Lot 2a.1 · Profils à six caractéristiques

1. Inspecter les données de départ, l’accès aux caractéristiques, la génération, les écrans et le duel. Vérifier les changements locaux et l’état des tests avant modification. Conserver les mécanismes de compilation et de lancement du dépôt.
2. Remplacer le nom visible du Voleur par Pilleur de tombes. Conserver son identifiant interne si possible. Ajouter la Dextérité en préservant la correspondance des cinq autres caractéristiques. Dans le prototype d’origine, les tableaux suivent Intelligence, Vitalité, Chance, Force, Charisme. Ne jamais recopier les lignes du tableau ci-dessous en supposant le même ordre.
3. Utiliser ces bases de prototype, données par nom. Si le dépôt a déjà des profils à six caractéristiques, comparer et signaler les écarts avant de modifier leur équilibrage.

| Classe | Force | Dextérité | Vitalité | Intelligence | Chance | Charisme |
|---|---:|---:|---:|---:|---:|---:|
| Guerrier | 15 | 10 | 14 | 6 | 7 | 8 |
| Pilleur de tombes | 8 | 14 | 8 | 8 | 12 | 10 |
| Mage | 6 | 9 | 8 | 15 | 11 | 11 |

4. Avant les éventuels bonus de peuple, faire varier le total de 57 à 63. Proposition simple pour ce lot — tirer indépendamment six valeurs parmi 0 et 1, additionner puis retrancher 3 pour obtenir la variation. Distribuer les points en respectant ±2 autour de chaque valeur de base. Conserver la variation interne des profils et leur attribut dominant, avec égalité autorisée. Éviter toute boucle aléatoire non bornée.
5. Afficher les six valeurs et conserver un aperçu correct. Pour le Pilleur, proposer Coup précis avec 2 + plancher(0,30 × Dextérité) avant critique. Conserver le fonctionnement du duel actuel, notamment le calcul des PV, de l’armure, les artefacts et la revanche. Adapter les anciens tests de budget à la nouvelle règle. Migrer par nom les sauvegardes de profils si elles existent.
6. Ne pas implémenter dans ce lot les races manquantes, les passifs, l’historique, les cartes du Pilleur, l’économie ou les dés. Ne pas figer les valeurs des lots futurs.

## Acceptation

- Même graine, mêmes valeurs. Sur 1 000 graines, chaque profil comporte six caractéristiques, chaque budget de base est dans la plage, plusieurs totaux apparaissent et aucun index n’est décalé.
- Profils de référence sans bonus avec PV = 30 + 2 × Vitalité, si cette règle est toujours celle du dépôt. Pour le Guerrier à 14 de Vitalité, 58 PV. Pour le Pilleur à 14 de Dextérité, 6 dégâts avant critique.
- Trois choix de classe, trois choix d’artefact, retour et nouvelle graine restent fonctionnels. Tester manuellement une victoire, une défaite et une revanche du Guerrier si l’environnement le permet.
- Depuis la racine, les commandes initiales étaient godot --headless --quit et godot --headless --script tests/check.gd. Utiliser les commandes du dépôt si elles ont évolué et, sous Windows, le chemin réel de l’exécutable console si nécessaire.

## Suite

Après validation, demander le lot 2a.2 pour l’historique. Dans une nouvelle conversation, demander à Codex de résumer les consignes actives et le dernier lot terminé avant de poursuivre. Ne fournir que le ticket de l’étape souhaitée.
