extends RefCounted

const STREAM = 0x52414345

static func catalog(stat_keys: Array) -> Dictionary:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/races.json"))
	var by_id := {}
	for race in data.races:
		if not _valid(race, stat_keys) or by_id.has(race.id):
			push_error("Définition de race invalide ou dupliquée.")
			return {}
		for key in race.modifiers:
			race.modifiers[key] = int(race.modifiers[key])
		by_id[race.id] = race
	return by_id

static func _valid(race: Variant, stat_keys: Array) -> bool:
	if not race is Dictionary or not race.get("initial") is bool or not race.get("modifiers") is Dictionary:
		return false
	for field in ["id", "name", "description", "card_id"]:
		if not race.get(field) is String or race[field].strip_edges().is_empty():
			return false
	for key in race.modifiers:
		var value = race.modifiers[key]
		if not key in stat_keys or typeof(value) not in [TYPE_INT, TYPE_FLOAT] or value != floori(value):
			return false
	return true

static func available(catalogue: Dictionary, unlocks: Array) -> Array:
	var pool := []
	for race in catalogue.values():
		if race.initial or "race." + race.id in unlocks:
			pool.append(race)
	return pool

static func assign_races(classes: Array, pool: Array, run_seed: int, distinct := false) -> void:
	if pool.is_empty() or (distinct and pool.size() < classes.size()):
		push_error("Pas assez de peuples disponibles pour les corps proposés.")
		classes.clear()
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = run_seed ^ STREAM
	var remaining := pool.duplicate() if distinct else pool
	for hero in classes:
		var index := rng.randi_range(0, remaining.size() - 1)
		var race: Dictionary = remaining[index]
		if distinct:
			remaining.remove_at(index)
		hero.race_id = race.id
		hero.race_modifiers = race.modifiers.duplicate()
		hero.stats = final_stats(hero.generated_stats, hero.race_modifiers)

static func final_stats(generated: Dictionary, modifiers: Dictionary) -> Dictionary:
	var result := generated.duplicate()
	for key in modifiers:
		result[key] += modifiers[key]
	return result

static func display_name(catalogue: Dictionary, race_id: String) -> String:
	return catalogue.get(race_id, {}).get("name", "Race inconnue")
