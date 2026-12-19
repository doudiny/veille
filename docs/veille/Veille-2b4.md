# Veille · Lot 2b.4 · Guerrier et cartes de peuple

## Mission de Codex principal

Après le lot graphique en cours, lire les consignes, la roadmap, PROGRESS, les catalogues de classes et de peuples, PASSIFS, CARD_ENGINE, STATUSES et POWERS du dépôt réel. Respecter les modifications locales. Exécuter les tests de référence sur profils isolés avant les changements. Implémenter le nouveau départ du Guerrier et les cinq définitions partagées, les tester, puis actualiser la documentation. Préserver l’intégration visuelle, les scénarios historiques et les sauvegardes. Ne pas importer les règles de la démonstration graphique. Aucun commit ni push demandé.

## Décisions de conception

À la création, chaque deck contient neuf exemplaires de classe et un exemplaire de peuple. Les quantités sont fixes. La graine peut influer sur la pioche et les caractéristiques. La définition de peuple est commune aux trois classes. Ses valeurs sont calculées avec les caractéristiques effectives du porteur, bonus raciaux déjà compris, sans les appliquer deux fois.

Les cinq lignes suivantes remplacent les anciennes propositions Adaptation, Grâce ancestrale, Peau de pierre, Cri de guerre et Coup bas, ainsi que les cartes temporaires du prototype graphique. Conserver les références stables du catalogue de races. Si une définition a déjà servi dans une sauvegarde, assurer sa compatibilité sans en changer silencieusement le sens. Ne pas modifier les cinq peuples verrouillés.

| Peuple et carte | Type | Coût | Effets dans l’ordre |
|---|---|---:|---|
| Humain · Instinct de survie | Compétence | 1 | Gagner 3 + 25 % du Charisme en armure. Piocher 1 carte. |
| Elfe · Trait de lune | Attaque | 1 | Infliger 4 + 20 % de la Dextérité. Critique de base 20 % avec modificateur de Chance. Si le coup est critique, piocher 1 carte. |
| Nain · Serment de pierre | Compétence | 2 | Gagner 8 + 35 % de la Vitalité en armure. Appliquer Résistance au joueur pendant 1 tour. |
| Orc · Fureur ancestrale | Attaque | 1 | Infliger 5 + 25 % de la Force. Ajouter 4 dégâts si le joueur a zéro armure au moment de résoudre l’attaque. |
| Gobelin · Poussière aux yeux | Attaque | 1 | Appliquer Faiblesse à la cible pendant 1 tour, puis lui infliger 2 + 20 % de la Chance. |

Seul Trait de lune est éligible aux critiques parmi ces cinq cartes. Reprendre le calcul de Chance existant. Pour les effets dépendants du critique, utiliser le résultat du tirage effectué par le moteur. Aucun second jet. Les aperçus sont sans effet sur le combat, la pioche et les générateurs. Respecter les règles de cumul des statuts et d’arrondi du moteur. Pour les bases des cartes, la table ci-dessous suit la convention des fiches de classe, partie entière après addition de la caractéristique. Conserver ensuite la résolution du lot 2b.3 pour les bonus, critiques, multiplicateurs de statuts et armure.

## Nouveau départ du Guerrier

| Quantité | Coût | Carte | Effet |
|---:|---:|---|---|
| 4 | 1 | Coup d’épée | 3 + 40 % de la Force en dégâts |
| 3 | 1 | Garde | 3 + 30 % de la Vitalité en armure |
| 1 | 2 | Frappe lourde | 6 + 70 % de la Force en dégâts |
| 1 | 1 | Provocation | Faiblesse sur la cible pendant 1 tour et 20 % du Charisme en armure pour le joueur |
| 1 | variable | Carte de peuple | Selon le tableau précédent |

L’ancien coup de bouclier ne figure plus dans les nouveaux decks de départ. Conserver les définitions nécessaires aux anciens duels et leurs exemplaires. Ne pas reconstruire un deck déjà sauvegardé à partir du nouveau modèle. Conserver le fonctionnement des revanches historiques. Vérifier le comportement de la revanche pour un duel créé avec le nouveau deck. Aucun changement des profils, des passifs ou des déblocages.

## Vérifications

Tester séparément les cinq départs du Guerrier sur plusieurs graines et les définitions partagées sur les quinze profils de référence. Pour le Mage et le Pilleur, utiliser des tests de données si leur combat n’est pas disponible. Conserver l’identifiant rogue.

Les profils ci-dessous utilisent les bases du lot 2a.1 sans variation, puis les modificateurs raciaux du lot 2a.3. Les nombres sont les valeurs normales avant les passifs, les statuts et les critiques. La ligne Orc indique les résultats avec armure puis sans armure.

| Peuple | Guerrier | Mage | Pilleur |
|---|---:|---:|---:|
| Humain · armure | 5 | 6 | 5 |
| Elfe · dégâts | 6 | 5 | 6 |
| Nain · armure | 13 | 11 | 11 |
| Orc · dégâts | 9 / 13 | 7 / 11 | 7 / 11 |
| Gobelin · dégâts | 3 | 4 | 4 |

- Humain. Vérifier la pioche même lorsque la pioche vide nécessite un remélange. La compétence ne consomme pas Vétéran.
- Elfe. Tester critique impossible et garanti, un seul exemplaire pioché en cas de critique, aucun sinon. Vérifier la reprise après sauvegarde, les interactions avec les Pactes et l’absence de tirages supplémentaires. Le Pilleur elfe ajoute 10 points de probabilité via son passif lorsque celui-ci est actif.
- Nain. À 16 en Vitalité, face à 24 dégâts, Résistance réduit le coup à 18, puis les 13 points d’armure laissent passer 5 PV. À 10 en Vitalité, un Mage nain avec Gravure runique active atteint 15 d’armure. La duplication de la carte ne multiplie pas la réduction de Résistance.
- Orc. Tester le seuil 0 contre 1 armure. Avec 8 en Force et sans armure, le Mage orc avec Magie brutale active atteint 13 dégâts. Vérifier aussi les séries du Guerrier orc.
- Gobelin. À 9 en Chance, sur cible neutre, le Guerrier applique Faiblesse puis inflige 3 + 3 = 6 dégâts. À 10 en Chance, vérifier le passage à 7 dégâts. Avec plusieurs malus le bonus reste unique. La carte ne lance aucun critique.
- Contrôler les états en fenêtre à 1280 × 720, 1600 × 900 et 1920 × 1080, dont une main à six cartes, les textes longs, les aperçus et les animations. Vérifier le duel historique et les scénarios --statuses et --powers. Ne pas régénérer les traces historiques pour masquer une différence volontaire de deck. Isoler la référence historique et ajouter des tests pour les nouveaux départs.

## Évolution pendant la partie

Les cartes de peuple peuvent être dupliquées. L’exemplaire initial est garanti une seule fois à la création. Aucune contrainte d’unicité en cours de partie. Les copies ont des identifiants d’exemplaire distincts. Leur amélioration, transformation ou suppression est indépendante. Aucune de ces opérations ne retire le passif de combinaison. Tester l’indépendance avec deux exemplaires en données de test, sans créer de nouvelle source de duplication dans ce lot.

Une amélioration classique chez le forgeron et des transformations exceptionnelles par événement sont retenues. Conserver cette possibilité dans le modèle. Ne pas développer le forgeron, les reliques, les événements ou leurs écrans dans ce lot.

### Valeurs de forge proposées pour les essais futurs

Conserver les coefficients, coûts et effets annexes. Pour l’Humain passer la base de 3 à 6. Pour l’Elfe passer la base de 4 à 6 et le critique de 20 à 30 %. Pour le Nain passer la base de 8 à 12. Pour l’Orc passer la base de 5 à 7 et le bonus de 4 à 6. Pour le Gobelin passer la base de 2 à 5. Ces chiffres transposent les écarts des cartes à valeurs fixes. Leur équilibrage reste à tester.

Le principe d’héritage racial est validé. Le prix, les effets et le devenir d’une amélioration déjà payée lors d’une transformation restent à préciser. La forge funéraire et le Serment des ancêtres sont des pistes narratives.

## Livraison attendue

Rapporter les fichiers modifiés, la compatibilité des anciens duels, les résultats de test et les limites. Distinguer les simulations des essais en fenêtre. Signaler les dépendances futures des passifs de Mage et de Pilleur. S’arrêter après le lot 2b.4.
