extends RefCounted

const Catalog = preload("res://src/card_catalog.gd")

static func scenario() -> Dictionary:
	var fixture: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/modifiers_scenario.json"))
	var neutral: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/cards/stat_pacts.json"))
	fixture.catalog.cards.append_array(neutral.cards)
	for id in fixture.imports:
		fixture.catalog.cards.append(Catalog.revision(2).models[id])
	var result := Catalog.parse(fixture.catalog, fixture.deck, 1, "test.modifiers")
	result.theft_attack = {"owner":"watcher.1", "ability":"Drain", "stat":"strength", "base":5}
	result.run_modifiers = {"sources":[{"stat":"luck", "duration":"run", "amount":2, "source":"Essai de Chance"}]}
	return result

# Actions de laboratoire uniquement. Les vols sont attribués à l'instance du Guetteur.
const LABELS = ["Vol FOR", "Vol VIT", "Restituer", "FOR ↔ INT", "+5 FOR", "−4 FOR", "Sacrifice"]
const HELP = [
	"Le Guetteur vole 4 FOR. Son attaque vaut 5 + la Force détenue.",
	"Le Guetteur vole 3 VIT. Max. −2 PV par point, sans soin à la restitution.",
	"Rendre les points détenus et lever l’échange.",
	"Échanger Force et Intelligence jusqu’au prochain tour.",
	"+5 FOR pour la prochaine carte utilisant la Force.",
	"−4 FOR jusqu’au prochain tour.",
	"Sacrifier 3 PV réels, même avec protection. Peut tuer."
]

static func apply(fight: RefCounted, index: int) -> void:
	var rule: Dictionary = fight.catalog.theft_attack
	fight.resolved_hits.clear()
	match index:
		0: fight.steal("strength", 4, rule.owner, rule.ability)
		1: fight.steal("vitality", 3, rule.owner, "Vol de Vitalité")
		2: fight.modifiers.release(rule.owner)
		3: fight.exchange("strength", "intelligence", rule.owner)
		4: fight.modifiers.add("strength", 5, "next", "Impulsion")
		5: fight.modifiers.add("strength", -4, "turn", "Entrave")
		6: fight.sacrifice(3)
