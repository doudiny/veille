extends RefCounted

const Rules = preload("res://src/departure.gd")
const Effects = preload("res://src/combat_effects.gd")

static var _catalog := {}

# L’identifiant classe.race est aussi la clé du couple. Aucun tirage ici.
static func index(rows: Array, classes: Array, races: Dictionary) -> Dictionary:
	var expected := {}
	for hero in classes:
		for race in races.values():
			if race.initial:
				expected[hero.id + "." + race.id] = true
	var result := {}
	for row in rows:
		if not row is Dictionary or not expected.erase(row.get("id")):
			return {}
		for field in ["name", "effect", "text"]:
			if not row.get(field) is String or row[field].is_empty():
				return {}
		if row.has("requires"):
			if not row.requires is String or row.requires.is_empty():
				return {}
		elif not row.effect in Effects.SUPPORTED:
			return {}
		var definition: Dictionary = row.duplicate()
		for field in ["amount", "threshold"]:
			if field == "threshold" and not "{threshold}" in row.text:
				continue
			var value = row.get(field)
			if typeof(value) not in [TYPE_INT, TYPE_FLOAT] or value != floori(value) or value <= 0:
				return {}
			definition[field] = int(value)
		if not "{amount}" in row.text:
			return {}
		result[row.id] = definition
	return result if expected.is_empty() else {}

static func catalog() -> Dictionary:
	if _catalog.is_empty():
		var rows = JSON.parse_string(FileAccess.get_file_as_string("res://data/passives.json"))
		var classes: Array = JSON.parse_string(FileAccess.get_file_as_string("res://data/start.json")).classes
		if rows is Array:
			_catalog = index(rows, classes, Rules.Races.catalog(Rules.STAT_KEYS))
		if _catalog.is_empty():
			push_error("Catalogue des passifs incomplet ou invalide.")
	return _catalog

static func for_hero(hero: Dictionary) -> Dictionary:
	return catalog().get(hero.id + "." + hero.get("race_id", ""), {})

static func description(definition: Dictionary) -> String:
	return definition.text.format(definition)

static func status(definition: Dictionary) -> String:
	return "Prévu · " + definition.requires if definition.has("requires") else "Actif"
