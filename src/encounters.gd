extends RefCounted

const S = preload("res://src/statuses.gd")
static var models := read("enemies")
static var catalog := read("encounters")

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
	var ops := ["damage","block","pass","status","remove","heal","effects"].filter(func(k): return a.has(k))
	if ops.size() != 1:
		return false
	match ops[0]:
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

static func valid(data: Dictionary) -> bool:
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
	var rng := RandomNumberGenerator.new()
	rng.seed = ("%d/encounter/%s" % [seed_value,location]).hash()
	var options := ids.map(func(id): return {"id":id,"weight":data.groups[id].weight})
	return weighted(options,rng).get("id","")
