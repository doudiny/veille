extends RefCounted

const S = preload("res://src/statuses.gd")
const WATCHER = preload("res://data/duel.gd").WATCHER
const STUDIES = ["watcher", "bell_ringer", "ash_sister", "bearer", "drowned_ringer"]
static var bestiary := read("bestiary_v1")
static var models := read("enemies").merged(bestiary.get("models", {}))
static var catalog := read("encounters")
static var trials := _trials()
# Les poids de la carte v3 référencent aussi des groupes historiques et du bestiaire.
# Les compositions d’origine et les identifiants des duels ne changent pas.
static var abbey := read("abbey_encounters")

# Les duels isolés reprennent les modèles de l’aventure, y compris le cycle sans IA
# du Guetteur. Leurs clés de sauvegarde restent distinctes des groupes de la carte.
static func _trials() -> Dictionary:
	var groups: Dictionary = bestiary.get("groups", {}).duplicate()
	for id in STUDIES:
		var model: Dictionary = WATCHER if id == WATCHER.id else models.get(id, {})
		groups["study_"+id] = {"name":model.get("name", ""), "positions":[id],
			"category":"quest" if id == "drowned_ringer" else "ordinary"}
	return groups

static func group(id: String) -> Dictionary:
	if catalog.groups.has(id): return catalog.groups[id]
	if trials.has(id): return trials[id]
	return abbey.get("groups", {}).get(id, {})

static func read(file: String) -> Dictionary:
	var raw = JSON.parse_string(FileAccess.get_file_as_string("res://data/%s.json" % file))
	if not raw is Dictionary:
		return {}
	_normalize(raw)
	return raw

static func _normalize(data: Variant) -> void:
	for key in (data.keys() if data is Dictionary else range(data.size())):
		var value = data[key]
		if value is Dictionary or value is Array:
			_normalize(value)
		elif value is float and value == floor(value):
			data[key] = int(value)

static func positive(n: Variant) -> bool:
	return n is int and n > 0

static func valid_action(a: Variant) -> bool:
	if not a is Dictionary or not a.get("name") is String or a.name.is_empty():
		return false
	if not positive(a.get("cooldown",1)) or not positive(a.get("hits",1)):
		return false
	if a.has("self_loss") and (not positive(a.self_loss) or not a.has("rage")): return false
	if a.has("hold") and (a.hold != true or a.get("status") != "vulnerable"): return false
	for flag in ["bell", "suicide"]:
		if a.has(flag) and (a[flag] != true or not a.has("damage")): return false
	var ops := ["damage","block","pass","status","remove","heal","effects","rage","bind"].filter(func(k): return a.has(k))
	if a.has("damage") and a.has("status"):
		if not S.catalog().has(a.status) or not positive(a.get("duration")): return false
		ops.erase("status")
	if ops.size() != 1:
		return false
	match ops[0]:
		"rage": return a.get("target") == "self" and positive(a.rage)
		"bind": return a.get("target") == "player" and a.bind == true
		"damage": return a.get("target") == "player" and positive(a.damage)
		"block": return a.get("target") == "self" and positive(a.block)
		"pass": return a.get("target") == "self" and a["pass"] == true
		"status": return a.get("target") == "player" and S.catalog().has(a.status) and positive(a.get("duration"))
		"remove": return a.get("target") == "ally" and S.catalog().has(a.remove)
		"heal": return a.get("target") == "ally" and positive(a.heal)
		"effects":
			if a.get("target") != "self" or not a.effects is Array or a.effects.is_empty():
				return false
			for step in a.effects:
				if not step is Dictionary:
					return false
				if step.has("status") and S.catalog().has(step.status) and positive(step.get("amount")):
					continue
				if step != {"release":1} and step != {"phase":2}:
					return false
			return a.effects.back() == {"phase":2} and a.effects.count({"phase":2}) == 1 and a.effects.count({"release":1}) <= 1
	return false

static func valid_model(m: Variant) -> bool:
	if not m is Dictionary or not m.get("name") is String or not positive(m.get("max_hp")):
		return false
	if not m.get("actions") is Dictionary or not m.get("phases") is Array or m.phases.size() != (2 if m.has("transition") else 1):
		return false
	for key in ["pack_rage","interrupt","unused_energy_loss","max_charges","per_charge"]:
		if m.has(key) and not positive(m[key]): return false
	if m.has("bodies") and (not m.bodies is int or m.bodies < 0): return false
	if m.has("max_charges") != m.has("per_charge"): return false
	for id in m.actions:
		if not id is String or not id.is_valid_ascii_identifier() or not valid_action(m.actions[id]):
			return false
	if m.has("transition"):
		var t = m.transition
		if not t is Dictionary or not positive(t.get("hp")) or t.hp >= m.max_hp or not m.actions.get(t.get("action"),{}).has("effects"):
			return false
	for phase in m.phases:
		if not phase is Dictionary:
			return false
		var fixed := []
		if phase.has("opening"):
			fixed.append(phase.opening)
		if phase.has("cycle"):
			if not phase.cycle is Array or phase.cycle.is_empty() or phase.has("weighted"):
				return false
			fixed.append_array(phase.cycle)
		else:
			fixed.append(phase.get("fallback"))
		for id in fixed:
			if not m.actions.has(id) or m.actions[id].target == "ally" or m.actions[id].has("effects") or m.actions[id].has("cooldown"):
				return false
		for key in ["priority","weighted"]:
			if not phase.get(key,[]) is Array:
				return false
			for rule in phase.get(key,[]):
				if not rule is Dictionary or not m.actions.has(rule.get("action")) or m.actions[rule.action].has("effects"):
					return false
				if key == "weighted" and not positive(rule.get("weight")):
					return false
				if not positive(rule.get("below",1)) or rule.get("below",1) > 100:
					return false
				if rule.has("requires") and not S.catalog().has(rule.requires):
					return false
				if rule.get("condition","") not in ["","has_ally","ally_dead","three_attacks"]:
					return false
				if not rule.get("no_repeat",false) is bool or not rule.get("no_opening",false) is bool:
					return false
	return true

static func valid_area(area: Variant) -> bool:
	return area is Dictionary and area.get("worlds") is Array and not area.worlds.is_empty() and area.worlds.all(positive) \
		and area.get("segments") is Array and not area.segments.is_empty() and area.segments.all(func(s): return s in ["early","middle","late"])

static func valid_trials(data: Dictionary) -> bool:
	if data.get("schema_version") != 1 or not data.get("models") is Dictionary or not data.get("groups") is Dictionary:
		return false
	for id in STUDIES:
		var key: String = "study_"+id
		if data.groups.has(key) or catalog.groups.has(key) or trials[key].name == "": return false
	var required := {"pit_hound":["pack_rage"], "penitent":[], "undertaker":[], "chain_monk":[],
		"wax_child":["bodies"], "executioner":["interrupt"], "prior":["unused_energy_loss"],
		"great_ringer":["transition","max_charges","per_charge"]}
	if not data.models.has_all(required.keys()) or not data.groups.get("pit_pack") is Dictionary: return false
	if data.groups.pit_pack.get("positions") != ["pit_hound","pit_hound"]: return false
	for id in data.models:
		if not required.has(id) or not valid_model(data.models[id]): return false
		var model: Dictionary = data.models[id]
		if not model.has_all(required[id]) or not model.phases.all(func(p): return p.has("cycle")): return false
		if id == "executioner" and not model.actions.has_all(["execute","stagger"]): return false
		if not data.groups.get(id) is Dictionary or data.groups[id].get("positions") != [id]: return false
	for id in data.groups:
		var g = data.groups[id]
		if not id is String or not id.is_valid_ascii_identifier() or not g is Dictionary or catalog.groups.has(id): return false
		if g.get("category") not in ["ordinary","elite","boss"] or not g.get("name") is String or g.name.is_empty(): return false
		if not g.get("positions") is Array or g.positions.size() not in range(1, 6): return false
		if not g.positions.all(func(key): return data.models.has(key)): return false
	return true

static func valid(data: Dictionary) -> bool:
	if not valid_trials(bestiary): return false
	if not data.get("limits") is Dictionary or not data.get("groups") is Dictionary or data.groups.is_empty():
		return false
	for id in models:
		if not id is String or not id.is_valid_ascii_identifier() or not valid_model(models[id]):
			return false
	for id in data.limits:
		if (id != "watcher" and not models.has(id)) or not valid_area(data.limits[id]):
			return false
	for id in data.groups:
		var g = data.groups[id]
		if not id is String or not id.is_valid_ascii_identifier() or not valid_area(g) or not positive(g.get("weight")):
			return false
		if not g.get("positions") is Array or g.positions.size() not in range(1,6) or not g.positions.all(func(key): return data.limits.has(key)):
			return false
		if not g.get("name") is String or not g.get("category") is String or not g.get("facts",[]) is Array:
			return false
		if not g.get("facts",[]).all(func(f): return f is String and not f.is_empty()):
			return false
	return true

const CEMETERY = ["watcher","bell_ringer","pit_hound","penitent","undertaker"]
const CLOISTER = ["ash_sister","bearer","chain_monk","wax_child"]
const SIZES = {"first":[1,1],"early":[1,2],"middle":[2,3],"late":[2,5]}

static func valid_abbey(data: Dictionary) -> bool:
	if data.get("version") != 2 or not data.get("groups") is Dictionary or not data.get("pools") is Dictionary:
		return false
	for id in data.groups:
		if not id is String or not id.is_valid_ascii_identifier() or catalog.groups.has(id) or trials.has(id):
			return false
		var g = data.groups[id]
		if not g is Dictionary or g.get("category") != "ordinary" or not g.get("name") is String or g.name.is_empty():
			return false
		if not g.get("positions") is Array or g.positions.size() not in range(1,6):
			return false
		if not g.positions.all(func(key): return key in CEMETERY or key in CLOISTER):
			return false
	var belfry: Dictionary = data.groups.get(data.get("belfry"),{})
	if belfry.get("positions") != ["bell_ringer","wax_child"]: return false
	for area in SIZES:
		var weights = data.pools.get(area)
		if not weights is Dictionary or weights.is_empty(): return false
		for id in weights:
			if not id is String or not positive(weights[id]): return false
			var g: Dictionary = data.groups.get(id, catalog.groups.get(id, trials.get(id, {})))
			if g.get("category") != "ordinary" or not g.get("positions") is Array: return false
			if g.positions.size() < SIZES[area][0] or g.positions.size() > SIZES[area][1]: return false
			for model in g.positions:
				if model != WATCHER.id and not models.has(model): return false
				if model not in CEMETERY and not (area in ["middle","late"] and model in CLOISTER): return false
	for id in ["executioner","prior","great_ringer"]:
		if not models.has(id) or trials.get(id,{}).get("positions") != [id]: return false
		if trials[id].category != ("boss" if id == "great_ringer" else "elite"): return false
	return true

static func eligible(world: int, segment: String, facts: Array, category := "ordinary", source := {}) -> Array:
	var data := catalog if source.is_empty() else source
	var allowed := func(area): return world in area.worlds and segment in area.segments
	var result := []
	for id in data.groups:
		var g: Dictionary = data.groups[id]
		if g.category != category or not allowed.call(g) or not g.get("facts",[]).all(func(f): return facts.has(f)):
			continue
		if g.positions.all(func(key): return allowed.call(data.limits[key])):
			result.append(id)
	return result

static func weighted(options: Array, rng: RandomNumberGenerator) -> Dictionary:
	var total := 0
	for option in options:
		total += option.weight
	if total > 0:
		var roll := rng.randi_range(1,total)
		for option in options:
			roll -= option.weight
			if roll <= 0:
				return option
	return {}

static func choose(ids: Array, seed_value: int, location: String, source := {}) -> String:
	var data := catalog if source.is_empty() else source
	var options := ids.map(func(id): return {"id":id,"weight":data.groups[id].weight})
	return _choose(options,seed_value,location)

static func choose_abbey(area: String, seed_value: int, location: String) -> String:
	var weights: Dictionary = abbey.pools[area]
	var options := weights.keys().map(func(id): return {"id":id,"weight":weights[id]})
	return _choose(options,seed_value,location)

static func _choose(options: Array, seed_value: int, location: String) -> String:
	var rng := RandomNumberGenerator.new()
	rng.seed = ("%d/encounter/%s" % [seed_value,location]).hash()
	return weighted(options,rng).get("id","")
