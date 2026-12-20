# Veille · Mage · Complément 5.10

Décision de conception pour le futur lot Mage. Conserver les huit cartes rares et les quatre alternatives. Le catalogue général passe à 28 modèles, soit 12 communes, 12 rares et 4 légendaires. Les 15 cartes de sous-classe et les sorts interdits restent séparés. Ces douze cartes ne font pas partie du deck de départ.

À fusionner avec MAGE.md lors du lot Mage. Préserver les notes techniques et les références déjà utilisées par le dépôt. Les numéros de ligne sont des repères de conception, pas des identifiants à imposer au moteur.

| N° | Carte | Énergie | Effet retenu |
|---|---|---:|---|
| 01 | Armure sculptée | 1 | Gagne autant d’armure que ta Force. |
| 02 | Double geste | 1 | Réduis de 1 le délai de toutes tes incantations. |
| 03 | Dette vitale | 2 | Surcharge. Inflige 6 + Vitalité. Ajoute 6 si des PV ont été sacrifiés pour payer la carte. |
| 04 | Lecture interdite | 0 | Sacrifie 2 PV et pioche 2 cartes. Épuisement. |
| 05 | Constellation brisée | 1 | Incantation 1. Inflige 12 dégâts. Critique de base 30 %, modifié par la Chance. Sur critique, avance une autre incantation de 1 si possible. |
| 06 | Ordre du silence | 1 | Inflige 11 dégâts. Si la cible souffre de Faiblesse, lui applique ensuite Vulnérabilité. |
| 07 | Fontaine de mana | 1 | Incantation 1. Gagne 2 énergies à la résolution. Épuisement. |
| 08 | Rituel du sang | 0 | Sacrifie 4 PV pour résoudre immédiatement une incantation au choix. |
| 09 | Connaissance interdite | 1 | Pacte. Gagne 5 INT et perds 3 VIT pendant ce combat. |
| 10 | Catalyseur de malédictions | 1 | Pacte. Chaque fois que tu pioches une Malédiction, avance toutes tes incantations de 1. |
| 11 | Distorsion temporelle | 2 | Double les dégâts des incantations actuellement en attente et augmente leur délai de 1. Épuisement. |
| 12 | Mémoire fragmentée | 1 | Récupère un exemplaire de la défausse. Il coûte 0 ce tour et gagne Épuisement. Mémoire fragmentée s’épuise également. |

## Arbitrages proposés pour les essais

- Tirer la rareté avant de tirer la carte. Augmenter le nombre de modèles rares ne doit pas augmenter la fréquence des offres rares.
- Pour Distorsion temporelle, tester une amplification au maximum par incantation. Sans cette limite, deux exemplaires font passer Météore de 34 à 68 puis 136 dégâts. Une autre option consiste à accepter le cumul avec son coût en temps et en énergie.
- Pour Mémoire fragmentée, limiter l’Épuisement ajouté à la prochaine utilisation pendant ce tour. Si la carte reste en main à la fin du tour, rétablir ses propriétés normales. Conserver un éventuel Épuisement natif. Aucun changement permanent du deck.
- Connaissance interdite implique de préciser l’effet d’un malus de VIT volontaire sur les PV actuels avant implémentation. Catalyseur doit réagir aux cartes Malédiction réellement piochées. Les reliques maudites seules ne déclenchent rien.
- Les valeurs de forge et les règles de cumul des deux Pactes atypiques restent à tester. Conserver les Pactes neutres de caractéristiques dans le catalogue marchand et événements.
