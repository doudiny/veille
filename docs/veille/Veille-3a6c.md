# Veille · Jets de D20 visibles · 3a.6c

Le joueur valide les six recommandations et le lancement du lot le 23 décembre 2026. La [feuille de route](ROADMAP.md#3a6c--jets-visibles) réserve ce lot à la présentation des jets de combat déjà jouables. Aucun changement de probabilité, de coût, d’effet ou de règle de relance.

## Les six décisions

1. **Dé.** Un véritable icosaèdre en 3D, en obsidienne sombre, avec des arêtes dorées et des chiffres ivoire gravés. Une lueur discrète accompagne la stabilisation. La face tournée vers le joueur montre la valeur naturelle.
2. **Placement.** Au centre du champ de bataille, au-dessus de la main. Assombrir légèrement le décor pendant le lancer. Garder lisibles les dés et leurs conséquences.
3. **Rythme.** Rotation de 0,45 s puis lecture pendant 0,30 s. Un clic accélère la présentation. Il ne doit ni jouer une autre carte ni choisir un résultat par accident. En effets réduits, le résultat apparaît immédiatement sans rotation.
4. **Chance.** Montrer la face naturelle, puis la correction et le résultat final, borné entre 1 et 20. Afficher la conséquence concrète. Exemple pour une protection à seuil de 11 avec un bonus de 1 de Chance, « 10 + 1 → 11 · +13 armure ». Distinguer un résultat plafonné d’un résultat naturel.
5. **Jets multiples.** Présenter une paire simultanément avec la conséquence de chaque dé. Le joueur clique sur le dé retenu. Préserver le choix obligatoire et les deux indices même si les faces sont identiques. En cas de résolutions successives, respecter l’ordre des sorts et raccourcir les lancers suivants. Ne jamais inventer de jet pour une incantation qui attend sa cible.
6. **Extrêmes et périmètre.** Une face naturelle de 20 produit une animation dorée et un 1 naturel une pulsation rouge, sans effet de jeu supplémentaire. Garder une indication statique si les effets sont réduits. Les D6 des événements, les critiques, les gains aléatoires et les récompenses restent hors lot.

## Déclencheurs jouables

| Carte | Coût et effet de base | Déclenchement |
| --- | --- | --- |
| Jet de fortune | 1 énergie · Inflige à une cible le résultat ajusté du D20 en dégâts. | Jeu confirmé |
| Protection incertaine | 1 énergie · Donne 5 d’armure ou 13 si le D20 ajusté atteint 11. | Jeu confirmé |
| Double ou rien | 1 énergie · Inflige 5 dégâts à une cible ou 20 si le D20 ajusté atteint 11. | Jeu confirmé |
| Orage en bouteille | 1 énergie · Après 1 tour, inflige 8 + la moitié du D20 ajusté arrondie à l’inférieur, soit 8 à 18 dégâts de base à une cible. | À la résolution sur une cible valide, après redirection si nécessaire |
| Le dé du destin | 2 énergies · Pacte unique qui oblige le Pilleur à choisir un résultat entre deux D20 de combat. | Aucun lancer à la pose du pacte. Une paire au prochain jet et à chacun des suivants |

Le [Pilleur](PILLEUR.md) et le [Reliquaire](MAGE.md) appliquent déjà la Chance. Les aperçus reprennent le calcul du moteur. L’animation lit les données du jet réellement effectué. Même graine et mêmes décisions doivent donner les mêmes résultats et états de générateurs avec ou sans animation.

## Réception du 23 décembre 2026

[Essayer les deux duels](../../README.md#jets-de-d20--3a6c) · [Voir la réalisation graphique](../../veille_visuals/D20.md). Le joueur a validé le lot et demandé son intégration sur `main`. Voir les [résultats de la recette](PROGRESS.md).

Pour les lancers suivants d’une série, le jeu utilise 0,22 s de rotation puis 0,24 s de lecture. Un clic ou Espace pendant la rotation révèle le résultat. Le choix dans une paire exige un geste distinct. Les effets réduits affichent les résultats directement. Le cartouche donne les dégâts de la carte ou son armure. La perte réelle de PV tient aussi compte de la défense et des autres effets du combat.

## Vérification

Comparer les jets simples, le blocage, la paire, les lancers en série et la résolution après redirection. Tester les deux extrêmes naturels et les plafonds atteints par la Chance. Vérifier le clic, le clavier, les effets réduits, la fin du combat et le retour aux profils. À la reprise, montrer la paire en attente directement, sans lancer ni paiement supplémentaire. Un résultat résolu ne rejoue aucune animation. Une revanche recommence normalement.

Godot 4.8 avec assertions sur profils isolés. Vérifier les trois tailles de fenêtre du projet, les suites historiques et les nouveaux tests du lot. Consigner les résultats dans le [suivi](PROGRESS.md).
