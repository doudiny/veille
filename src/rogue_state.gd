extends RefCounted

const Instance = preload("res://src/card_instance.gd")
const Plan = preload("res://src/rogue_plan.gd")
const CURSES = ["curse.numb", "curse.omen", "curse.greed"]
const DIE_SALT = 0x524F475545443230
const RANDOM_SALT = 0x524F475545524E47

static func fresh() -> Dictionary:
	return {
		"corpses":0, "searched":false, "free":false, "debt":false, "reflex":false,
		"insurance":0, "interest":0, "bonus_dex":0, "extra_energy":0,
		"mercenaries":[], "copies":[], "free_cards":[], "greed":[],
		"die_state":"", "random_state":"", "last_die":0
	}

static func save_into(state: Dictionary, rogue: Dictionary, choice: Dictionary) -> void:
	var saved := {}
	var base := fresh()
	for key in base:
		if rogue[key] != base[key]:
			saved[key] = rogue[key]
	if not saved.is_empty(): state.rogue = saved.duplicate(true)
	if not choice.is_empty(): state.rogue_choice = choice.duplicate(true)

static func restore(state: Dictionary) -> Dictionary:
	var rogue := fresh()
	rogue.merge(state.get("rogue", {}).duplicate(true), true)
	return rogue

# L'état signé est une chaîne décimale, comme pour la pioche et les critiques.
static func draw(rogue: Dictionary, seed_value: int, low: int, high: int, die := false) -> int:
	var rng := RandomNumberGenerator.new()
	var key := "die_state" if die else "random_state"
	rng.seed = seed_value ^ (DIE_SALT if die else RANDOM_SALT)
	if not rogue[key].is_empty(): rng.state = rogue[key].to_int()
	var value := rng.randi_range(low, high)
	rogue[key] = str(rng.state)
	return value

static func copy_cost(rogue: Dictionary, card: int, normal: int) -> int:
	if card in rogue.free_cards: return 0
	for item in rogue.copies:
		if item.id == card: return item.cost
	return normal

static func eligible(kind: String, card: int, deck: Dictionary, hand: Array) -> Array:
	var options := []
	for id in hand:
		if id == card: continue
		if kind == "copy" and Instance.find(deck, id).card_id == "rogue.r21": continue
		options.append(id)
	return options

static func _integer_string(value: Variant) -> bool:
	return value is String and str(value.to_int()) == value

static func valid(state: Dictionary, deck: Dictionary, catalog: Dictionary) -> bool:
	var saved = state.get("rogue", {})
	var choice = state.get("rogue_choice", {})
	if not saved is Dictionary or not choice is Dictionary: return false
	var base := fresh()
	for key in saved:
		if not base.has(key) or typeof(saved[key]) != typeof(base[key]): return false
		if saved[key] is int and saved[key] < 0: return false
		if saved[key] is String and not _integer_string(saved[key]): return false
	var rogue := restore(state)
	if rogue.last_die > 20 or (rogue.last_die > 0 and rogue.die_state.is_empty()): return false
	if rogue.interest > 0 and not state.get("pacts", []).any(func(p): return p.trigger == "interest"):
		return false
	if rogue.bonus_dex > 0 and not state.get("pacts", []).any(func(p): return p.trigger in ["purse", "last_contract"]):
		return false
	if rogue.insurance % 15 != 0: return false
	for key in ["free_cards", "greed"]:
		for id in rogue[key]:
			if not id is int or rogue[key].count(id) != 1: return false
			var item := Instance.find(deck, id)
			if item.is_empty() or (key == "greed" and item.card_id != "curse.greed"): return false
	var hired := []
	for item in rogue.mercenaries:
		if not item is Dictionary or not item.get("card") is int or item.card in hired: return false
		if not item.get("remaining") is int or item.remaining < 1 or item.remaining > 3: return false
		if item.card not in state.get("exhausted", []) or Instance.find(deck, item.card).get("card_id") != "rogue.r14":
			return false
		hired.append(item.card)
	if not _valid_instances(rogue, deck, catalog): return false
	return choice.is_empty() or _valid_choice(choice, state, rogue, deck, catalog)

static func _valid_instances(rogue: Dictionary, deck: Dictionary, catalog: Dictionary) -> bool:
	var copies := []
	for row in rogue.copies:
		if not row is Dictionary or not row.get("id") is int or row.id in copies: return false
		if not row.get("cost") is int or row.cost < 0 or not row.get("source") is int or row.source >= row.id:
			return false
		var item := Instance.find(deck, row.id)
		var original := Instance.find(deck, row.source)
		if original.is_empty() or not item.get("temporary", false) or item.card_id != original.card_id:
			return false
		var cost: int = catalog.models[item.card_id].cost
		if item.card_id == "rogue.r21" or row.cost > maxi(0, cost - 1): return false
		copies.append(row.id)
	for item in deck.instances:
		if item.get("temporary", false):
			if item.card_id in Instance.Catalog.ENEMY_CURSES: continue
			if item.instance_id not in copies and (item.card_id not in CURSES or rogue.random_state.is_empty()):
				return false
		elif item.card_id in Instance.Catalog.COMBAT_CURSES:
			return false
	return true

static func _valid_choice(p: Dictionary, state: Dictionary, r: Dictionary, deck: Dictionary, catalog: Dictionary) -> bool:
	if state.get("formation", {}).get("phase", false) or state.has("casting"): return false
	if not p.get("card") is int or p.card not in state.hand or not p.get("target") is String: return false
	if not p.get("options") is Array or p.options.is_empty(): return false
	for option in p.options:
		if not option is int: return false
	var model: Dictionary = catalog.models[Instance.find(deck, p.card).card_id]
	if copy_cost(r, p.card, model.cost) > state.energy: return false
	if model.target == "single_enemy":
		if state.has("formation"):
			if not state.formation.units.any(func(u): return u.id == p.target and u.hp > 0): return false
		elif p.target not in ["", "watcher"]: return false
	elif not p.target.is_empty(): return false
	match p.get("kind"):
		"copy", "heritage":
			var expected := "rogue.r21" if p.kind == "copy" else "rogue.l09"
			return model.id == expected and p.options == eligible(p.kind, p.card, deck, state.hand)
		"corpses":
			if r.corpses == 0: return false
			if model.id == "rogue.c10": return p.options == [0, 1]
			return model.id == "rogue.r16" and p.options == range(1, mini(3, r.corpses) + 1)
		"debt":
			if not model.has("gold_cost") or not r.debt or r.free or p.options != [1]: return false
			var price := Plan.price(model, state.gold, r)
			return price.sacrifice > 0 and p.get("sacrifice") == price.sacrifice and p.get("gold_cost") == price.gold_cost
		"die":
			if not model.has("d20") or p.options != [0, 1] or r.die_state.is_empty(): return false
			if not state.get("pacts", []).any(func(a): return a.trigger == "fate"): return false
			if not p.get("luck") is int or p.luck < 0 or not _integer_string(p.get("before")): return false
			if not p.get("dice") is Array or p.dice.size() != 2 or not p.get("values") is Array or p.values.size() != 2:
				return false
			var rng := RandomNumberGenerator.new()
			rng.state = p.before.to_int()
			for i in 2:
				if not p.dice[i] is int or p.dice[i] != rng.randi_range(1, 20): return false
				if not p.values[i] is int or p.values[i] != Plan.die_value(p.dice[i], p.luck): return false
			return str(rng.state) == r.die_state
	return false
