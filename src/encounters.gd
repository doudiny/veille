extends RefCounted

const Roster = preload("res://src/abbey_roster.gd")
const S = preload("res://src/statuses.gd")
const WATCHER = preload("res://data/duel.gd").WATCHER
const STUDIES = ["watcher", "bell_ringer", "ash_sister", "bearer", "drowned_ringer"]
static var bestiary := read("bestiary_v1")
static var choir := read("bestiary_v2")
static var events := read("bestiary_v3")
static var finals := read("bestiary_v4")
static var models := read("enemies").merged(bestiary.get("models", {})).merged(choir.get("models", {})).merged(events.get("models", {})).merged(finals.get("models", {}))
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
	groups.merge(choir.get("groups", {}))
	groups.merge(events.get("groups", {}))
	groups.merge(finals.get("groups", {}))
	return groups

static func group(id: String) -> Dictionary:
	if catalog.groups.has(id): return catalog.groups[id]
	if trials.has(id): return trials[id]
	if abbey.get("groups", {}).has(id): return abbey.groups[id]
	return Roster.GROUPS.get(id, {})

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

# Les modèles de référence restent intacts pour les parties et essais antérieurs.
static func valid_balance() -> bool:
	var choir_rules = choir.get("balance_v8")
	var final_rules = finals.get("balance_v8")
	if not choir_rules is Dictionary or not final_rules is Dictionary: return false
	if not choir_rules.get("name_devourer") is Dictionary or choir_rules.name_devourer.get("active_only") != true: return false
	if not choir_rules.get("matron") is Dictionary or not positive(choir_rules.matron.get("flurry_damage")): return false
	if not choir_rules.get("scribe") is Dictionary or not positive(choir_rules.scribe.get("sentence_damage")): return false
	var abbot = final_rules.get("faceless_abbot")
	return abbot is Dictionary and positive(abbot.get("erase_count")) and abbot.erase_count <= 3 \
		and positive(abbot.get("return_every")) and positive(abbot.get("block_per_erased"))

static func balanced_models(legacy: Dictionary) -> Dictionary:
	if not valid_balance(): return {}
	var current := legacy.duplicate()
	for key in ["matron","scribe","name_devourer","faceless_abbot"]:
		if not legacy.has(key): return {}
		current[key] = legacy[key].duplicate(true)
	var abbot: Dictionary = finals.balance_v8.faceless_abbot
	current.faceless_abbot.return_every = abbot.return_every
	current.faceless_abbot.actions["erase"].erase_count = abbot.erase_count
	current.faceless_abbot.actions.missing_page.block_per_erased = abbot.block_per_erased
	current.name_devourer.active_only = choir.balance_v8.name_devourer.active_only
	current.matron.actions.flurry.damage = choir.balance_v8.matron.flurry_damage
	current.scribe.actions.sentence.damage = choir.balance_v8.scribe.sentence_damage
	return current

static func valid_action(a: Variant) -> bool:
	if not a is Dictionary or not a.get("name") is String or a.name.is_empty():
		return false
	if not positive(a.get("cooldown",1)) or not positive(a.get("hits",1)):
		return false
	if a.has("self_loss") and (not positive(a.self_loss) or not a.has("rage")): return false
	if a.has("hold") and (a.hold != true or a.get("status") != "vulnerable"): return false
	for flag in ["bell", "suicide"]:
		if a.has(flag) and (a[flag] != true or not a.has("damage")): return false
	if a.has("support"):
		if a.support not in ["allies","dogs","twins","widow"] or a.get("target") != "self": return false
		if not (a.has("rage") or a.has("block") or (a.has("heal") and a.support in ["dogs","widow"])): return false
	if a.has("steal_gold") and (not a.has("damage") or not positive(a.steal_gold)): return false
	if a.has("cleanse") and (a.cleanse != true or not a.has("block")): return false
	if a.has("reduced") and (not positive(a.reduced) or not positive(a.get("steal")) or a.reduced > a.steal): return false
	if a.has("first_rage") or a.has("later_rage"):
		if not a.has("block") or not positive(a.get("first_rage")) or not positive(a.get("later_rage")): return false
	if a.has("restore") and (a.restore != true or not a.has("damage")): return false
	if a.has("resistance") and (not positive(a.resistance) or not a.has("block")): return false
	if a.has("erase") and (a["erase"] != true or not a.has("damage")): return false
	if a.has("heal_per_candle") and (not a.has("effects") or not positive(a.heal_per_candle)): return false
	var ops := ["steal","guilt","damage","block","pass","status","remove","heal","effects","rage","bind","oblivion","summon"].filter(func(k): return a.has(k))
	if a.has("damage") and a.has("status"):
		if not S.catalog().has(a.status) or not positive(a.get("duration")): return false
		ops.erase("status")
	if (a.has("damage") or a.has("status")) and a.has("block"):
		if not positive(a.block): return false
		ops.erase("block")
	if ops.size() != 1:
		return false
	match ops[0]:
		"summon": return a.get("target") == "self" and a.summon == ["candle_father","candle_mother","candle_child"]
		"oblivion": return a.get("target") == "player" and positive(a.oblivion)
		"steal": return a.get("target") == "player" and positive(a.steal)
		"guilt": return a.get("target") == "player" and a.guilt == true
		"rage": return a.get("target") == "self" and positive(a.rage)
		"bind": return a.get("target") == "player" and a.bind == true
		"damage": return a.get("target") == "player" and positive(a.damage)
		"block": return a.get("target") == "self" and positive(a.block)
		"pass": return a.get("target") == "self" and a["pass"] == true
		"status": return a.get("target") == "player" and S.catalog().has(a.status) and positive(a.get("duration"))
		"remove": return a.get("target") == "ally" and S.catalog().has(a.remove)
		"heal": return a.get("target") in ["self","ally"] and positive(a.heal)
		"effects":
			if a.get("target") != "self" or not a.effects is Array or a.effects.is_empty():
				return false
			for step in a.effects:
				if not step is Dictionary:
					return false
				if step.has("status") and S.catalog().has(step.status) and positive(step.get("amount")):
					continue
				if step.size() == 1 and positive(step.get("block")): continue
				if step != {"release":1} and step != {"phase":2}:
					return false
			return a.effects.back() == {"phase":2} and a.effects.count({"phase":2}) == 1 and a.effects.count({"release":1}) <= 1
	return false

static func valid_model(m: Variant) -> bool:
	if not m is Dictionary or not m.get("name") is String or not positive(m.get("max_hp")):
		return false
	if not m.get("actions") is Dictionary or not m.get("phases") is Array or m.phases.size() != (2 if m.has("transition") else 1):
		return false
	for key in ["pack_rage","interrupt","unused_energy_loss","max_charges","per_charge","break_vulnerable","release_every","grief_rage"]:
		if m.has(key) and not positive(m[key]): return false
	if m.has("bodies") and (not m.bodies is int or m.bodies < 0): return false
	if m.has("max_charges") != m.has("per_charge"): return false
	for id in m.actions:
		if not id is String or not id.is_valid_ascii_identifier() or not valid_action(m.actions[id]):
			return false
	if m.has("transition"):
		var t = m.transition
		if not t is Dictionary or not m.actions.get(t.get("action"),{}).has("effects"):
			return false
		if t.has("alone"):
			if t.alone != true or t.has("hp"): return false
		elif not positive(t.get("hp")) or t.hp >= m.max_hp:
			return false
	for phase in m.phases:
		if not phase is Dictionary:
			return false
		var fixed := []
		if phase.has("script"):
			if not phase.script is Array or phase.script.is_empty() or not phase.has("weighted"): return false
			fixed.append_array(phase.script)
		if phase.has("opening"):
			fixed.append(phase.opening)
		if phase.has("cycle"):
			if not phase.cycle is Array or phase.cycle.is_empty() or phase.has("weighted"):
				return false
			for move in phase.cycle:
				if move == "mimic":
					fixed.append_array(["warrior","mage","rogue"])
				else:
					fixed.append(move)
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
				if rule.get("condition","") not in ["","has_ally","ally_dead","three_attacks","alone"]:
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

static func valid_choir(data: Dictionary) -> bool:
	if data.get("schema_version") != 2 or not data.get("models") is Dictionary or not data.get("groups") is Dictionary:
		return false
	var required := {
		"mourner":[], "blind_copyist":[], "choir_knight":["break_vulnerable","bodies"],
		"dissonant_cantor":[], "confessor":[], "headless_saint":["transition"],
		"matron":["grief_rage","transition"], "name_devourer":["release_every","bodies"],
		"scribe":["transition"], "eraser":["transition"]
	}
	if data.models.size() != required.size() or data.groups.size() != 9: return false
	for id in required:
		var m = data.models.get(id)
		if not valid_model(m) or not m.has_all(required[id]): return false
		if m.has("transition") and m.transition.has("alone") != (id in ["matron","scribe","eraser"]): return false
		if id in ["choir_knight","name_devourer"] and m.bodies != 0: return false
		if id in ["confessor","scribe"] and not m.actions.get("accuse",{}).get("guilt",false): return false
		if id in ["blind_copyist","eraser","name_devourer"]:
			var theft: String = "strike_out" if id == "blind_copyist" else "steal"
			if not m.actions.get(theft,{}).has("steal"): return false
		if id == "name_devourer" and (not m.actions.get("drain",{}).has("steal") or not m.actions.get("restore",{}).has("restore")): return false
		if id == "eraser": continue
		var key: String = "twins" if id == "scribe" else id
		var g = data.groups.get(key)
		if not g is Dictionary or catalog.groups.has(key) or bestiary.groups.has(key) or abbey.groups.has(key): return false
		if not g.get("name") is String or g.name.is_empty(): return false
		if g.get("category") != ("elite" if key in ["matron","name_devourer","twins"] else "ordinary"): return false
		var expected: Array = {"matron":["pit_hound","matron","pit_hound"],"twins":["scribe","eraser"]}.get(key,[id])
		if g.get("positions") != expected: return false
	return true

static func valid_events(data: Dictionary) -> bool:
	if data.get("schema_version") != 3 or not data.get("models") is Dictionary or not data.get("groups") is Dictionary:
		return false
	var required := {
		"drowned_bell":["flow","inhale","toll","reflux","listen"],
		"faceless_brother":["confess","judgement","testimony","absolve","imitate","warrior","mage","rogue","defend"],
		"last_faithful":["rampart","lance","prayer","extinguish","despair","frenzy","oath"]
	}
	if data.models.size() != required.size() or data.groups.size() != required.size(): return false
	for id in required:
		var model = data.models.get(id)
		var g = data.groups.get(id)
		if not valid_model(model) or not model.actions.has_all(required[id]) or model.get("bodies",1) != 1: return false
		if not g is Dictionary or g.get("category") != "quest" or g.get("positions") != [id] or g.get("name") != model.name:
			return false
		if id != "drowned_bell" and model.get("transition",{}).get("hp",0) * 2 != model.max_hp: return false
	var bell: Dictionary = data.models.drowned_bell
	var brother: Dictionary = data.models.faceless_brother
	var knight: Dictionary = data.models.last_faithful
	return not bell.has("transition") and bell.phases[0].get("cycle") == ["flow","inhale","toll","reflux"] \
		and bell.actions.reflux.has("first_rage") and bell.actions.listen.get("pass") == true \
		and brother.transition.action == "imitate" and brother.phases[0].get("opening") == "confess" \
		and brother.phases[0].get("cycle") == ["judgement","testimony","absolve"] \
		and brother.phases[1].get("cycle") == ["mimic","defend"] and brother.actions.confess.has("reduced") \
		and brother.actions.rogue.has("steal_gold") and brother.actions.absolve.has("cleanse") \
		and brother.actions.testimony.get("guilt") == true and knight.transition.action == "extinguish" \
		and knight.actions.prayer.has("heal") and knight.actions.prayer.target == "self" \
		and knight.phases.all(func(p): return p.get("weighted",[]).size() == 3)

static func valid_finals(data: Dictionary) -> bool:
	if data.get("schema_version") != 4 or not data.get("models") is Dictionary or not data.get("groups") is Dictionary:
		return false
	var required := {
		"faceless_abbot":[["read","erase","quill","correction"],["erase","quill","sentence","correction"],["parasites","ink","tear","last_correction"]],
		"candle_widow":[["light","embrace"],["embrace","tears","protect","lament"],["howl","hands","despair","ashes"]]
	}
	var candles := {"candle_father":"shield","candle_mother":"mend","candle_child":"strike"}
	if data.models.size() != 5 or data.groups.size() != 2: return false
	for id in required:
		var m = data.models.get(id)
		var group_data = data.groups.get(id)
		if not valid_model(m) or m.get("bodies") != 1 or not m.has("transition") or not m.transition.has("hp"): return false
		if not group_data is Dictionary or group_data.get("positions") != [id] or group_data.get("category") != "boss" or group_data.get("name") != m.name: return false
		if m.phases[0].get("script") != required[id][0] or m.phases[1].has("script"): return false
		for i in 2:
			var options: Array = m.phases[i].get("weighted",[])
			if options.map(func(row): return row.action) != required[id][i+1]: return false
			if options.reduce(func(total,row): return total + row.weight,0) != 100: return false
	for id in candles:
		var m = data.models.get(id)
		if not valid_model(m) or m.get("bodies") != 0 or m.has("transition") or m.phases[0].get("cycle") != [candles[id]]: return false
		if m.max_hp != 14 or m.actions.size() != 1: return false
	var abbot: Dictionary = data.models.faceless_abbot
	var widow: Dictionary = data.models.candle_widow
	return abbot.get("capacity") == 3 and abbot.get("return_every") == 25 and abbot.transition.action == "missing_page" \
		and abbot.actions["erase"].get("erase") == true and abbot.actions.parasites.get("oblivion") == 2 \
		and widow.transition.action == "last_grief" and widow.actions.light.get("summon") == candles.keys() \
		and widow.actions.last_grief.has("heal_per_candle") and widow.actions.protect.get("support") == "allies" \
		and data.models.candle_father.actions.shield.get("support") == "widow" \
		and data.models.candle_father.actions.shield.has("block") and data.models.candle_child.actions.strike.has("damage") \
		and data.models.candle_mother.actions.mend.get("support") == "widow" and data.models.candle_mother.actions.mend.has("heal")

static func valid(data: Dictionary) -> bool:
	if not valid_trials(bestiary) or not valid_choir(choir) or not valid_events(events) or not valid_finals(finals): return false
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

static func choose_abbey(area: String, seed_value: int, location: String, extra := {}) -> String:
	var weights: Dictionary = abbey.pools[area].merged(extra)
	var options := weights.keys().map(func(id): return {"id":id,"weight":weights[id]})
	return _choose(options,seed_value,location)

# La catégorie et les deux compositions sont fixées à la création de la carte.
# Le second choix garde les poids relatifs après exclusion du premier groupe.
static func choose_progression(area: String, depth: int, seed_value: int, location: String) -> Dictionary:
	var rng := _encounter_rng(seed_value,location)
	var weights: Dictionary = abbey.pools[area].merged(Roster.EXTRA[area])
	if depth in Roster.DUO_CHANCE:
		var size := 2 if rng.randi_range(1,100) <= Roster.DUO_CHANCE[depth] else 1
		for id in weights.keys():
			if group(id).positions.size() != size: weights.erase(id)
	elif depth in Roster.HARD_CHANCE:
		var hard: bool = rng.randi_range(1,100) <= Roster.HARD_CHANCE[depth]
		for id in weights.keys():
			if (id in Roster.HARD) != hard: weights.erase(id)
	elif depth == 11:
		for id in Roster.DELAYED: weights.erase(id)
	var options := weights.keys().map(func(id): return {"id":id,"weight":weights[id]})
	if options.size() < 2: return {}
	var first := weighted(options,rng)
	options.erase(first)
	return {"base":first.id,"alternate":weighted(options,rng).id}

static func _encounter_rng(seed_value: int, location: String) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = ("%d/encounter/%s" % [seed_value,location]).hash()
	return rng

static func _choose(options: Array, seed_value: int, location: String) -> String:
	return weighted(options,_encounter_rng(seed_value,location)).get("id","")
