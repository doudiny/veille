# Veille · Combat

## Défausse choisie · 3a.6b

Depuis [3a.6b](Veille-3a6b.md), sélectionner un exemplaire éligible le place sur le socle. En sélectionner un autre remplace le premier. Cliquer sur le socle occupé le vide. **Confirmer la défausse** valide le choix. Une défausse obligatoire reste due après reprise, même si le joueur avait rempli le socle. Seules les utilisations déjà annulables proposent **Annuler le choix**. Les défausses automatiques restent immédiates.

Le [bestiaire](BESTIAIRE.md) détaille les cycles et les cas particuliers des élites et des boss. Les [modèles à cycles](../../data/bestiary_v1.json) sont communs à la galerie et à l’aventure. La [distribution v4](../../src/abbey_roster.gd) ajoute les [modèles du Chœur](../../data/bestiary_v2.json) aux [groupes de la v3](../../data/abbey_encounters.json). L’affichage repose sur les acteurs de la formation sauvegardée. Il présente les indications propres aux élites et au boss et répartit les intentions des groupes mixtes sur les emplacements de leurs cibles. Les cinq duels de la galerie issus de l’aventure sont dérivés dans [les rencontres](../../src/encounters.gd), avec un identifiant `study_` par modèle. Ils gardent l’affichage des intentions du modèle historique, y compris le Guetteur sans état d’IA. Chaque duel conserve son propre dossier de test. Le [moteur](../../src/combat.gd) distingue l’intention en cours et la projection d’une fin de tour immédiate. La seconde tient compte du silence volontaire face au Grand Sonneur et de l’énergie restante face au Prieur. Ces lectures ne changent ni l’état ni les tirages. Les [compteurs](../../src/enemy_cycles.gd) appartiennent à chaque apparition. Les pertes volontaires de PV ne comptent pas comme dégâts ou éliminations du joueur.

Complément à ROADMAP.md. Préserver le duel déjà réalisé dans le dépôt local. Les décisions ci-dessous remplacent les anciennes pistes de combat contradictoires.

## Finales · 3a.4

Les [règles du bestiaire](BESTIAIRE.md#arbitrages-des-finales--3a4) sont jouables dans les duels et la v6. L’Abbé retire les exemplaires du circuit jusqu’à restitution en main par tranche de 25 PV perdus, déchirure du registre ou fin de combat. **Oubli** coûte 0 énergie et exige de défausser une autre carte au choix avant de s’épuiser. La demande peut être annulée ou reprise. La Veuve et les trois cierges ont des intentions séparées. Toute attaque de zone se termine avant le décompte des pertes. Voir [la recette et les limites du lot](Veille-3a4.md).

Le [réglage validé du registre de l’Abbé](BESTIAIRE.md#registre-de-labbé--réglage-validé) s’applique en v8. Les valeurs ci-dessus décrivent la v7, conservée en reprise.

## Vols du Dévoreur de noms

En v7, [le compteur](../../src/enemy_theft.gd) avance même sans vol actif. Le [réglage validé pour un essai isolé](BESTIAIRE.md#dévoreur-de-noms--restitution-validée) commencera le décompte au premier vol et le remettra à zéro à la restitution du dernier. Le seuil de 25 PV et l’ordre de retour du plus ancien vol restent inchangés. Cette règle concerne uniquement le Dévoreur.

## Dernière action et reliques · 3a.3b

Les [reliques de victoire](Veille-3a3b.md) appartiennent à l’incarnation. Les [usages en combat](../../src/event_relics.gd) survivent à la reprise. Le [raccord visuel](../../src/impact_bridge.gd) observe les frappes résolues et les variations d’état. Il ne lance aucun dé. Le profil est enregistré avant la chute du vaincu. Le [dialogue de résultat](../../src/combat_result_view.gd) attend la fin des gestes et conserve la scène derrière le panneau. La reprise d’une offre reconstruit directement le dialogue, sans rejouer la dernière attaque.

## Bestiaire · 3a.2

Les [règles par adversaire](BESTIAIRE.md#lot-3a2) s’appliquent en galerie et en aventure. Les soutiens retirent les options sans destinataire ou en récupération avant le tirage. Une protection reçue avant son action survit au renouvellement de l’armure de l’allié. Le retour des points volés suit l’auteur du prélèvement. Le Copiste et le Raturier passent à la suite du cycle si leur vol est déjà actif.

**Culpabilité** coûte 1 énergie pour l’épuiser. Chaque exemplaire encore en main en fin de tour retire 3 PV hors armure. Les PV temporaires peuvent absorber la perte. Une défausse volontaire évite ce contrôle pour cet exemplaire. Le Confesseur et le Scribe l’envoient dans la défausse. Le modèle ne rejoint le catalogue qu’en combat, disparaît à la fin et ne modifie aucun tirage de récompense ou du Pilleur. La chronique garde la cause d’une défaite même après le nettoyage du deck.

## Guerrier · 2c.2c

Les attaques jouées et les PV réellement sacrifiés sont comptés jusqu’au prochain début de tour. Le plan précède la consommation des charges. Une vague compte une seule fois et reçoit le bonus des Serments sur le premier coup de chaque cible. Le roi sans voix applique Faiblesse avant le contrôle de Combat déloyal. À 10 CHA, cela donne 15 de base et 18 avec le passif. Les nouvelles cartes ne déclenchent aucun critique implicite.

Conventions d’essai de la [fiche 2c.2c](Veille-2c2c.md) — après tous les coups de l’acteur, si le Guerrier survit, résoudre ses réactions dans l’ordre de pose. Arrêter si l’auteur meurt. Une défense ou le Poison ne consomme rien. À découvert teste uniquement la première attaque, même bloquée, et exige une perte de PV réels. La cloche assiégée additionne uniquement l’armure absorbée pendant cette action. Pied ferme programme deux cartes une fois par exemplaire au premier blocage intégral par armure. Les PV temporaires ne comptent dans aucun de ces deux montants. Les réactions expirent au début du tour suivant. Les statuts sans durée explicite durent un tour.

## Décisions validées

- Le joueur commence chaque tour avec 3 énergies de base. Le surplus du tour précédent est perdu. Appliquer ensuite les éventuels bonus explicites.
- Défausser toute la main à la fin du tour, sauf effet explicite. Conserver la pioche de base de 5 cartes et les exceptions du duel existant.
- Les cartes définissent les défenses. Aucune affinité défensive propre aux classes. À caractéristiques, effets et cible identiques, la même carte donne le même résultat pour tous.
- Une seule catégorie de dégâts. Le thème de la carte peut rester visible dans le nom et les illustrations. Une flamme ou une lame suit le même calcul.
- Une attaque ne peut être critique que si la carte le précise. La Chance seule ne rend aucune autre attaque éligible. Une carte peut indiquer une probabilité de base et un modificateur de Chance.
- Les intentions ordinaires affichent immédiatement l’action et ses valeurs recalculées. La dissimulation des intentions reste en discussion.
- Maintenir une liste initiale courte de statuts. Une esquive éventuelle doit être décrite par un effet explicite.

- Toutes les cibles ennemies vivantes sont accessibles indépendamment de leur position. Aucune ligne ni interception automatique.
- Un coup critique double les dégâts par défaut. Une spécialisation en Chance doit permettre un taux de 100 % pendant une partie. Une Chance basse pénalise légèrement les cartes avec un taux de base.

## Armure et quatre statuts initiaux

Conserver le blocage du duel sous le nom affiché « Armure ». Un point absorbe un dégât. Retirer le reliquat au début du prochain tour du joueur, avant les nouveaux gains. Ne pas ajouter de deuxième jauge de protection.

| Effet | Règle |
| --- | --- |
| Résistance | Réduire de 25 % les dégâts reçus jusqu’au prochain tour du bénéficiaire. |
| Faiblesse | Réduire de 25 % les dégâts des attaques de la cible pendant son prochain tour d’action. |
| Vulnérabilité | Augmenter de 50 % les dégâts reçus jusqu’au début du tour du porteur, après son poison et avant son action. |
| Poison | Au début du tour du porteur, subir X dégâts puis retirer une charge. |

Le Poison additionne ses charges. Pour les autres statuts, conserver la durée la plus longue sans modifier l’intensité. Le poison ignore la Faiblesse de sa source, ne peut pas être critique et utilise les multiplicateurs de la cible puis son armure disponible. Il se déclenche avant l’expiration de Résistance et Vulnérabilité et avant le retrait de l’armure. Faiblesse diminue après la phase d’action complète du porteur.

Le [lot 2b.2](STATUSES.md) applique la formule de carte, les bonus fixes, puis les coefficients de Faiblesse, Vulnérabilité et Résistance avec un seul arrondi inférieur pour les multiplicateurs. L’armure absorbe ensuite les dégâts, puis les PV temporaires, avant le décompte des PV réellement retirés. Le [lot 2b.3](POWERS.md) insère le multiplicateur critique entre les bonus fixes et les statuts, sans arrondi intermédiaire.

## Critiques · Barème du lot 2b.3

Pour les cartes à probabilité de critique, calculer l’écart entre la Chance effective et 10. Ajouter 7 points de pourcentage par point au-dessus de 10 ou soustraire 1 point par point manquant. Borner le résultat entre 0 et 100 %. Une carte sans critique ne passe jamais par cette formule. Un critique explicitement garanti par une condition reste garanti quand la condition est satisfaite. Ce barème concerne uniquement le combat.

Un critique double les dégâts par défaut. Afficher sur la carte la probabilité finale et les deux résultats possibles. Les aperçus ne consomment aucun tirage.

Ordre retenu — valeur de la carte avec bonus de caractéristiques, critique éventuel, multiplicateurs applicables, arrondi inférieur unique, absorption par l’armure, PV temporaires, puis PV réels. Exemple avec Résistance et 6 d’armure contre 12 dégâts : 9 après réduction, puis 3 PV perdus.

Le [lot 2b.4 bis](MODIFIERS.md) recalcule les six caractéristiques du joueur, avec un plancher de zéro. Les ennemis n’ont aucune caractéristique propre. Les points volés restent rattachés à leur propriétaire et à la capacité concernée.

## Vérifications pour Codex

1. Finir avec 2 énergies et deux cartes en main. Sans bonus, repartir avec 3 énergies et une nouvelle pioche après défausse.
2. Jouer la même carte de défense avec les trois classes. Vérifier les mêmes gains sans condition de classe.
3. Avec 20 en Chance, une carte sans clause critique ne lance aucun tirage de critique. Avec 14 en Chance, la carte exemple affiche 58 % et 5 ou 10 dégâts avant défense.
4. Vérifier qu’un échange de Force et d’Intelligence ne masque aucune intention visible.
5. Vérifier que le calcul de prévisualisation correspond aux PV réellement perdus et que le chargement d’une partie ne change pas une intention déjà choisie.

6. Vérifier que le joueur peut cibler directement chacun des trois ennemis vivants puis que la cible vaincue disparaît des options.
7. Retirer toute armure résiduelle au début du tour avant les nouveaux gains. Vérifier séparément les quatre statuts.

## Tableau de contrôle du barème proposé

| Chance | Base 10 % | Base 20 % | Base 30 % |
| ---: | ---: | ---: | ---: |
| 5 | 5 % | 15 % | 25 % |
| 8 | 8 % | 18 % | 28 % |
| 10 | 10 % | 20 % | 30 % |
| 12 | 24 % | 34 % | 44 % |
| 14 | 38 % | 48 % | 58 % |
| 16 | 52 % | 62 % | 72 % |
| 18 | 66 % | 76 % | 86 % |
| 19 | 73 % | 83 % | 93 % |
| 20 | 80 % | 90 % | 100 % |
| 22 | 94 % | 100 % | 100 % |
| 23 | 100 % | 100 % | 100 % |

Exemple de progression à tester — 14 de Chance au départ, deux mini-boss à +1 et deux boss de monde à +2 donnent 20 avant le dernier monde si ces options apparaissent et sont choisies. Mesurer en partie la fréquence réelle du seuil et la valeur des effets déclenchés par les critiques.

## Cartes · Épuisement, doublons et sacrifices

- **Épuisement** — après utilisation, retirer l’exemplaire joué jusqu’au prochain combat. Il ne rejoint pas la défausse et ne revient pas au mélange. Les autres exemplaires restent utilisables. Les souvenirs consommés restent soumis à leur règle de disparition pour toute la partie.
- **Doublons** — une carte légendaire possédée reste éligible aux récompenses. Chaque exemplaire a sa propre amélioration et son propre état d’épuisement.
- **Sacrifice** — le joueur peut jouer une carte même si le sacrifice atteint ou dépasse ses PV. L’armure, les PV temporaires et la Résistance ne réduisent pas ce coût. Un avertissement visuel peut signaler le danger sans bloquer l’action.

### Ordre proposé pour les sacrifices mortels

Après validation de la cible et de l’énergie, payer les coûts et ramener les PV à zéro au minimum. Résoudre immédiatement les effets empêchant la mort ou ressuscitant le personnage. Si le personnage est mort définitivement, interrompre la carte et enregistrer une seule défaite. Sinon, poursuivre la résolution une seule fois. Pour les bonus de sacrifice, compter les PV réellement payés avant résurrection.

### Cas de test

- Dîme du bourreau coûte 5 PV. Tester avec 6, 5 et 4 PV. Sans résurrection, les trois actions sont autorisées et seule la première inflige les dégâts.
- Avec 4 PV et une résurrection disponible, vérifier que la résurrection se déclenche une fois et que les dégâts de Dîme du bourreau sont appliqués une seule fois.
- Jouer l’une de deux Dîmes du bourreau. Mélanger la défausse, puis vérifier que le second exemplaire est toujours accessible et que les deux reviennent au prochain combat.

## Aventure · 2c.1

Le [parcours de test](EXPLORATION.md) utilise le catalogue de groupes et les trois classes. Le Sonneur noyé est réservé au beffroi après réponse au puits. Les anciennes cartes v1 à v4 gardent le glas à deux coups de 5. Sur la v5, le [Glas des profondeurs](BESTIAIRE.md#sonneur-noyé) frappe quatre fois pour 3 dégâts par impact avant Rage. Les [deux autres combats événementiels](Veille-3a3.md) peuvent être évités. Chaque salle de combat repart du deck de l’incarnation avec ses exemplaires, sa vie et son or. Les statuts, armures, Pactes, crédits et incantations du combat précédent ne sont pas transférés. Le journal n’avance aucune phase.

## Rencontres · 2b.8

Les [modèles](../../data/enemies.json) portent les PV et les actions. Les [compositions](../../data/encounters.json) portent l’ordre, la catégorie, le poids, les faits requis et les zones. [Encounters](../../src/encounters.gd) valide les données et filtre par intersection des restrictions de la composition et de chaque membre, sans historique implicite. Au monde 1, le début autorise Le dernier office, le milieu les quatre premières compositions et la fin Les fidèles, Cortège silencieux et La dernière procession. Poids provisoires égaux. Le tirage de lieu est isolé de celui des acteurs.

[EnemyBehavior](../../src/enemy_behavior.gd) engage une action et une cible à l’ouverture puis après la dernière action ennemie, avant les incantations du nouveau tour. L’ouverture imposée précède les priorités, puis vient le cycle ou un unique tirage parmi les actions légales avec repli. Les réactions de test modifient seulement la prochaine annonce. Pour la Sœur, le plus faible rapport PV/max parmi les alliés admissibles l’emporte, avec priorité à gauche en cas d’égalité. Un soin engagé échoue si la cible meurt. La projection joue les mêmes effets sur des copies, notamment les soins et la purification avant le Poison de la cible.

La sauvegarde conserve `formation.encounter` et les états `ai` des nouveaux acteurs, dont la cible, la phase, le seuil en attente, les corps libérés, le curseur, les délais, les réactions et le tirage 64 bits en texte. La graine par apparition dérive de la graine du combat, de la rencontre et de l’identifiant d’instance. Les anciens groupes et le duel conservent leur format.

Le Porte-cercueil vivant à 24 PV ou moins engage sa transformation, même après Poison. Elle occupe son prochain créneau et ne frappe pas. Un soin n’annule ni le seuil franchi ni la phase II. L’intention inconnue affiche « ??? » uniquement sur son panneau. La connaissance est [simulée](../../README.md#essayer-les-rencontres). Le signal `Formation.bodies_released(actor, count)` distingue le corps contenu de l’élimination du porteur. Deux corps à la mort si la chute n’a pas eu lieu, sinon un à la chute puis un à la mort. Seul le porteur est une cible et peut rapporter une prime. Aucun registre permanent ni utilisation des corps.

## Groupes · 2b.7

Le [scénario de test](../../README.md#essayer-les-combats-multiples) utilise [Formation](../../src/formation.gd). Un modèle fixe le maximum de PV et le cycle. L’instance conserve un identifiant croissant, un emplacement, ses PV, son armure, ses statuts, sa provenance et l’indice de la prochaine action. Aucun attribut de personnage. Cinq emplacements au maximum, invocations incluses. Une arrivée remplace une place libre avec un nouvel identifiant.

- Le moteur projette les actions dans l’ordre sur des copies des statuts du joueur. Il tient compte du Poison létal, des effets précédents, de l’armure et des PV temporaires déjà absorbés. L’intention affiche la valeur avant absorption. Le survol détaille la perte prévue pour cet acteur. Aucun total de groupe, aucune intention cachée.
- Terminer le tour fige les identifiants de gauche à droite. Une arrivée ultérieure attend le tour suivant. Chaque appel à `advance_enemy` termine une action ou la transition de tour. Le jeu enregistre le résultat avant de présenter l’animation. La phase bloque les commandes. Une défaite l’arrête immédiatement.
- Le Poison, l’armure et les durées propres à un ennemi suivent sa phase. Tous les Contrats expirent ensemble après le dernier acteur. Les effets du joueur, le renouvellement de l’énergie avec les primes différées, les incantations puis la pioche se produisent une fois par tour.
- Une mort libère les prélèvements de cette instance. La prime est versée une fois par cible admissible. Chaque vague traite toutes ses victimes avant le bilan. Dès la disparition du dernier ennemi naturel, les invocations restantes disparaissent sans élimination ni prime. La mort d’un invocateur seul ne suffit pas.
- Les modèles de laboratoire illustrent attaque, coups multiples, armure et Vulnérabilité. Les rencontres 2b.8 ont leur propre scénario. Les cartes de zone générales du Guerrier sont disponibles depuis le lot 2c.2c.

## Pilleur de tombes · 2b.6

[Feinte](PILLEUR.md#copies-cadavres-et-attaques) coûte 0 énergie, fait piocher 1 avant de rejoindre la défausse et ajoute 3 dégâts à la prochaine attaque effectivement jouée ce tour. Le bonus se cumule avant le multiplicateur critique. La technique et les aperçus ne consomment pas ce bonus. Une attaque de peuple le consomme. Seul le premier impact reçoit le bonus lors de frappes successives, même sur des cibles différentes. Pour une attaque de zone, chaque cible de la première vague reçoit le bonus.

Mort ou vif pose [Contrat](STATUSES.md) avant ses dégâts. Une mort éligible sous Contrat verse 10 PO (15 pour le Nain) et 1 énergie. La marque est retirée au paiement. L’or figure au bilan de l’incarnation, sans monnaie permanente.

## Incantations du Reliquaire

Trois places indépendantes de l’Intelligence. Le lancement paie une seule fois et sort l’exemplaire des piles. Les coups reçus ne l’interrompent pas. Au début du tour, après renouvellement de l’armure et de l’énergie, résoudre les sorts arrivés à zéro dans l’ordre de lancement avant de piocher. Recalculer les valeurs au moment de chaque résolution. Une victoire met immédiatement fin à cette phase. [Concentration](MAGE.md) avance un sort choisi ou, sans sort, fait piocher puis défausser manuellement une carte.

Les [récompenses du Reliquaire](MAGE.md#suite-de-la-conception) ouvrent la Dualité et la Surcharge. La Dualité laisse le mode immédiat disponible lorsque les trois places sont prises. Une carte marquée Surcharge consomme l’énergie disponible après les remises, puis sacrifie 3 PV par énergie manquante. L’aperçu montre ce coût, même mortel. Le sacrifice létal interrompt la suite des effets.

Mémoire fragmentée exige une défausse non vide. Elle restitue le même exemplaire. Sa gratuité et l’Épuisement ajouté le suivent jusqu’à son utilisation ou la fin du tour, même en cas de défausse intermédiaire. Un sort récupéré puis lancé ce tour s’épuise à sa résolution.

## Pacte et Épuisement

Un Pacte payé active son pouvoir et épuise l’exemplaire. Le mode par défaut `stack` cumule les contributions. Le mode `unique` bloque les doublons du même modèle avant paiement. Les pouvoirs expirent à la fin du combat. Pour le Reliquaire, les [essais avec deux exemplaires](MAGE.md#contrôles-du-catalogue) mesurent l’effet du cumul. Une carte avec Épuisement seul ne crée aucun pouvoir. La pile épuisée est consultable et exclue du remélange. Voir [POWERS.md](POWERS.md) pour les déclencheurs et le scénario isolé.
