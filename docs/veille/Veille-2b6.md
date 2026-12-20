# Veille · Lot 2b.6 · Duel du Pilleur de tombes

## Mission pour Codex Desktop

Rendre le Pilleur jouable sous Godot 4.8 face au Guetteur avec les cinq peuples initiaux et les artefacts existants. Exécuter ce lot uniquement. La section « Duel 2b.6 » de PILLEUR-v2.md est la référence de conception. Tout ce qui suit « Après 2b.6 » est documentaire.

### Avant de modifier

1. Lire AGENTS.md, ROADMAP.md, PROGRESS.md et les documents du dépôt consacrés au combat, aux cartes, aux passifs, aux modificateurs et au Pilleur. Examiner les catalogues actifs, les tests et les vues du Guerrier et du Mage.
2. Relever l’état Git initial. Au dernier rapport, .gitignore, AGENTS.md, docs/veille/PROGRESS.md et le nouveau .gitattributes contenaient la maintenance locale. Préserver leur contenu et les changements des autres sessions. Compléter le suivi sans remplacer les entrées existantes. Ne rien indexer, réinitialiser, committer ou pousser.
3. Identifier la révision de chaque classe et le mécanisme de sélection. Préserver les révisions 1 à 3, leurs duels, leurs revanches et les identifiants de peuple. Ajouter la définition du Pilleur selon les conventions existantes, par exemple une révision 4 si le numéro est libre. Distinguer la version du profil et celle des cartes.

## Périmètre de production

### Départ et cartes

- Conserver l’identifiant rogue et le générateur actuel. Réutiliser sélection, récapitulatif, artefacts, Guetteur, revanche et historique. Créer dix instances distinctes. Réutiliser les modèles de peuple du lot 2b.4.
- Quatre Coups précis à 1. Dégâts de 2 + 30 % DEX, critique de base 20 %. Trois Dérobades à 1. Armure de 2 + 30 % DEX. Un Mort ou vif à 1. Appliquer Contrat avant les 5 dégâts. Une Feinte à 0. Piocher une carte et ajouter 3 dégâts à la prochaine attaque du tour. Ajouter une carte du peuple.
- Réutiliser les caractéristiques effectives, les formules existantes, le moteur d’effets ordonnés et le générateur de critiques. L’aperçu et la résolution doivent partager le calcul. Garder le bonus de Feinte pendant une technique, un survol ou une tentative refusée. Additionner les Feintes. Consommer le bonus une seule fois sur une attaque effectivement jouée, y compris une attaque de peuple. Effacer le reliquat en fin de tour. Reporter l’arbitrage des futures attaques multiples.
- Préserver la définition des cartes de peuple et leurs déclencheurs. Un critique de Trait de lune doit faire piocher avec le résultat du jet déjà réalisé.

### Contrat

- Statut négatif sur l’instance de la cible, deux tours du joueur incluant celui de la pose. La dernière phase ennemie est comprise. À la transition suivante, expirer avant les effets du nouveau tour. Réappliquer remplace la durée restante par deux tours. Ne jamais empiler ni déclencher les effets d’expiration au renouvellement.
- Le calcul des dégâts de Mort ou vif doit voir le Contrat déjà posé. Utiliser la voie commune de traitement des décès, y compris après Poison. Une cible éligible morte sous Contrat verse 10 PO et 1 énergie une seule fois. Enregistrer ce gain avant la clôture du dernier duel, y compris sur le dernier ennemi. Un effet de fin de combat ne doit ni rendre une action possible après victoire ni effacer l’or du bilan.
- Si la phase ennemie produit une prime et que le combat continue, conserver le crédit d’énergie puis l’appliquer une seule fois après le renouvellement. Ne pas transférer l’énergie hors combat. Une invocation ennemie est ciblable et marquée mais sa mort ne paie rien. Simuler les cas à plusieurs cibles dans les tests, sans ajouter de combat réel à plusieurs ennemis.

### Bourse et passifs

Réutiliser la bourse de l’incarnation si elle existe. Sinon, créer un solde entier sauvegardé avec l’incarnation. Convention provisoire de test et de prototype en l’absence de règle locale, démarrer à 0 PO avant les bonus. L’or ne devient jamais une monnaie permanente du profil. Conserver le montant final consultable au bilan. À la création d’une revanche, repartir de la situation initiale du duel, sans reprendre le solde de fin ni modifier le duel normal.

| Peuple | Vérification |
|---|---|
| Gobelin | +40 PO une seule fois à la création de l’incarnation. Aucun gain à la consultation, à la reprise ou au changement d’écran. |
| Nain | +5 PO par Contrat honoré, soit 15 PO au total. Aucun bonus sur une invocation ou une expiration. |
| Elfe | +10 points de pourcentage de critique, uniquement si la carte y est éligible. Plafond final 100 %. |
| Orc | Remplacer le multiplicateur critique ×2 par ×2,5. Appliquer l’arrondi du moteur. |
| Humain | Afficher Négociateur, −15 % sur les marchandises hors forge. Conserver la dépendance au futur marchand et la signaler dans l’interface. Ne pas modifier les primes. |

### Interface et sauvegarde

Afficher le solde, la durée restante et la prime du Contrat, le bonus actif de Feinte et les résultats critiques possibles. Montrer la prime au bilan même sur le dernier coup. Préserver les animations et l’habillage existants. Vérifier les ressources du Pilleur réellement disponibles. Si elles manquent, utiliser une présentation provisoire identifiable, documenter la limite et ne pas écraser les ressources de la session graphique.

Sauvegarder les états nécessaires à la reprise exacte, y compris solde, Feinte, durée du Contrat par cible, crédits différés et état des tirages. Distinguer un bonus déjà payé d’un paiement restant à effectuer. Réutiliser le mécanisme existant de sauvegarde après action. Ne pas ajouter de réinitialisation aléatoire au chargement. Rétrocompatibilité des profils v1 et v2 et des duels Guerrier et Mage. Si des champs facultatifs suffisent, conserver la version actuelle. Ne pas inventer un solde historique pour les anciennes incarnations.

## Recette automatisée

Les valeurs numériques ci-dessous supposent des caractéristiques finales imposées dans des tests isolés, sans défense, statut ou artefact modifiant le résultat. Les graines en jeu sont à rechercher dans le dépôt réel.

| Cas | Résultat attendu |
|---|---|
| 14 DEX, 12 CHC | Coup précis 6 ou 12, taux 34 %. Dérobade 6. |
| Même profil elfe | Coup précis 44 %. Mort ou vif reste sans critique. Vérifier aussi Trait de lune. |
| Même profil orc | Critique à 15. Avec une Feinte, 9 × 2,5 donne 22 après arrondi inférieur. |
| CHC à 5 puis à 22 | Coup précis à 15 % puis 100 %. Les aperçus ne consomment aucun tirage. |
| Feinte, Dérobade, Coup précis | Une pioche. 6 armure. 9 dégâts ou 18 en critique ordinaire. Attaque suivante sans bonus. |
| Deux Feintes simulées à 14 DEX | 12 dégâts ou 24. Aucun bonus conservé si le tour se termine avant l’attaque. |
| Mort ou vif sur une cible à 5 PV | Contrat posé puis prime versée une fois. Gain de 10 PO, ou 15 pour le Nain. Victoire et élimination comptées une seule fois. |
| Cible à 6 PV, sans autre effet | Il reste 1 PV. Aucune prime immédiate. Une élimination au tour suivant paie encore. |
| Pose T1, sans renouvellement | Actif pendant la phase ennemie T2. Absent avant les effets de début T3. Une mort après expiration ne paie rien. |
| Pose T1, renouvellement T2 | Un seul Contrat actif jusqu’à la fin de la phase ennemie T3. Expiration avant T4. |
| Poison létal en phase ennemie | Une seule prime. Avec une seconde cible simulée, énergie du tour suivant augmentée de 1 exactement une fois. |
| Deux instances dont une invoquée | Durées indépendantes. Seule la mort éligible donne une prime. Vérifier la classification négative du statut. |
| Gobelin avec base à 0 | 40 PO au départ, 40 après reprise, 50 après prime finale. Revanche à 40, aucun enrichissement du profil. |
| Reprise après Feinte et après pose du Contrat | Même main, même bonus, même durée, même solde et même prochaine résolution que dans un duel sans interruption. |
| Action invalide, survol répété, fermeture au bilan | Ni consommation du bonus ou de tirage, ni seconde prime, ni seconde entrée dans l’historique. |

Vérifier aussi au moins 100 départs couvrant les cinq peuples, l’indépendance des exemplaires, les trois artefacts, le remélange et les cas de victoire, défaite, abandon, suspension et revanche. Relancer les suites historiques sans régénérer les références, dont les 1 000 duels, les 30 traces, les 3 000 profils, le Guerrier, le Mage et les scénarios --statuses, --powers et --modifiers. Utiliser des profils isolés et contrôler les erreurs de script en plus des codes de sortie.

## Contrôles en fenêtre et livraison

- Tester à 1280 × 720, 1600 × 900 et 1920 × 1080. Contrôler les clics, la main, les infobulles, les effets et le bilan de victoire avec prime. Fermer et relancer au moins une fois avec Contrat ou Feinte actif.
- Fusionner la conception dans PILLEUR.md en préservant les notes locales. Actualiser ROADMAP.md, PROGRESS.md, les guides pertinents et le README. Distinguer les fonctions actives, les dépendances futures et les simulations.
- Rapporter les commandes, graines réellement vérifiées, résultats chiffrés, limites et différences Git. Distinguer les changements préexistants de ceux du lot. Aucun commit ni push.

## Hors périmètre

Aucune nouvelle rencontre, génération de route, implémentation des graines partagées, évolution des générateurs globaux, boutique, forge, récompense normale, carte de spécialisation, Fouiller, cadavre, mise, D20, relique ou refonte artistique. Ne pas ajouter de Poison au deck. Ne pas démarrer le lot suivant.
