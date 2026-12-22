extends RefCounted

const SHORT = {"strength":"FOR", "dexterity":"DEX", "vitality":"VIT", "intelligence":"INT", "luck":"CHC", "charisma":"CHA"}
const DURATIONS = {"next":"prochaine carte éligible", "turn":"jusqu’au prochain tour", "combat":"combat", "run":"incarnation"}
var sources := []
var swap := {}

# Les valeurs de départ incluent déjà le peuple. On ne modifie jamais ce référentiel.
func _totals(base: Dictionary) -> Dictionary:
	var values := base.duplicate()
	for s in sources:
		values[s.stat] += delta(s)
	return values

func effective(base: Dictionary) -> Dictionary:
	var values := _totals(base)
	if not swap.is_empty():
		# Écart figé au déclenchement. Les nouveaux gains restent sur leur attribut.
		values[swap.a] += swap.gain_a - swap.loss_a
		values[swap.b] += swap.gain_b - swap.loss_b
	for key in values:
		values[key] = maxi(0, values[key])
	return values

static func delta(s: Dictionary) -> int:
	return -s.amount if s.get("negative", false) else s.amount

func add(stat: String, amount: int, duration: String, source: String) -> Dictionary:
	if stat not in SHORT or duration not in DURATIONS or amount == 0 or source.is_empty():
		return {}
	var entry := {"stat":stat, "amount":absi(amount), "duration":duration, "source":source}
	if amount < 0:
		entry.negative = true
	if stat == "vitality" and amount > 0 and duration != "run":
		entry.reserve = 2 * amount
	sources.append(entry)
	return entry

func pact(model: Dictionary, id: int) -> void:
	var entry := add(model.pact.stat, model.pact.amount, "combat", model.name)
	entry.instance_id = id

func knowledge(model: Dictionary, id: int) -> void:
	add("intelligence", model.pact.amount, "combat", model.name).knowledge_id = id
	add("vitality", -3, "combat", model.name).knowledge_id = id

func curse(model: Dictionary, id: int) -> void:
	if not sources.any(func(s): return s.get("curse_id") == id):
		var stat: String = {"curse.numb":"dexterity", "curse.omen":"luck"}.get(model.id, "intelligence")
		add(stat, -model.effects[0].value.base, "combat", model.name).curse_id = id

func neutralize(id: int) -> void:
	sources = sources.filter(func(s): return s.get("curse_id") != id)

func grow(pact_id: int, amount: int) -> void:
	for s in sources:
		if s.get("instance_id") == pact_id:
			s.amount += amount
			if s.has("reserve"):
				s.reserve += 2 * amount
			return

func temporary_hp() -> int:
	var total := 0
	for s in sources:
		total += s.get("reserve", 0)
	return total

# Consommer les réserves dans l’ordre d’obtention.
func absorb(damage: int) -> int:
	var left := damage
	for s in sources:
		if s.has("reserve") and left > 0:
			var used := mini(left, s.reserve)
			s.reserve -= used
			left -= used
	return damage - left

func max_hp(initial: int) -> int:
	var result := initial
	for s in sources:
		if s.stat == "vitality" and (s.has("owner") or s.has("knowledge_id") or s.duration == "run"):
			result += 2 * delta(s)
	return maxi(1, result)

func steal(base: Dictionary, stat: String, amount: int, owner: String, ability: String) -> int:
	if stat not in SHORT or amount <= 0 or owner.is_empty() or ability.is_empty():
		return 0
	var taken := mini(amount, effective(base)[stat])
	if taken > 0:
		var entry := add(stat, -taken, "combat", ability)
		entry.owner = owner
	return taken

func held(owner: String, ability: String, stat: String) -> int:
	var total := 0
	for s in sources:
		if s.get("owner") == owner and s.source == ability and s.stat == stat:
			total += s.amount
	return total

# L'ordre d'insertion des sources est aussi celui des prélèvements.
func release_oldest(owner: String) -> bool:
	for i in sources.size():
		if sources[i].get("owner") == owner:
			sources.remove_at(i)
			return true
	return false

func release(owner: String) -> void:
	sources = sources.filter(func(s): return s.get("owner") != owner)
	if swap.get("owner") == owner:
		swap.clear()

func exchange(base: Dictionary, a: String, b: String, owner: String) -> bool:
	if not swap.is_empty() or owner.is_empty() or not valid_pair(a,b):
		return false
	var values := _totals(base)
	var shift_a: int = maxi(values[b], 0) - values[a]
	var shift_b: int = maxi(values[a], 0) - values[b]
	swap = {"a":a, "b":b, "owner":owner, "gain_a":maxi(shift_a,0), "loss_a":maxi(-shift_a,0),
		"gain_b":maxi(shift_b,0), "loss_b":maxi(-shift_b,0)}
	return true

static func valid_pair(a: Variant, b: Variant) -> bool:
	return a != b and a in SHORT and b in SHORT and "vitality" not in [a,b]

static func eligible(model: Dictionary, stat: String) -> bool:
	if stat == "luck" and model.get("critical", {}).get("use_luck", false):
		return true
	for effect in model.effects:
		if effect.value.get("source") == "stat" and effect.value.key == stat:
			return true
	return false

func consume(model: Dictionary) -> void:
	sources = sources.filter(func(s): return s.duration != "next" or not eligible(model, s.stat))

func next_turn() -> void:
	sources = sources.filter(func(s): return s.duration != "turn")
	swap.clear()

func finish() -> void:
	sources = sources.filter(func(s): return s.duration == "run")
	swap.clear()

func snapshot() -> Dictionary:
	if sources.is_empty() and swap.is_empty():
		return {}
	return {"sources":sources.duplicate(true), "swap":swap.duplicate()}

func restore(state: Dictionary) -> void:
	sources = state.get("sources", []).duplicate(true)
	swap = state.get("swap", {}).duplicate()

static func valid(state: Variant, pacts: Array, turn: int) -> bool:
	if not state is Dictionary or not state.get("sources", []) is Array or not state.get("swap", {}) is Dictionary:
		return false
	var pair: Dictionary = state.get("swap", {})
	if not pair.is_empty():
		for key in ["gain_a","loss_a","gain_b","loss_b"]:
			if not pair.get(key) is int:
				return false
		if not valid_pair(pair.get("a"), pair.get("b")) or not pair.get("owner") is String or pair.owner.is_empty():
			return false
	var expected := {}
	var knowledge_sources := {}
	var curses := []
	for pact_data in pacts:
		if pact_data.trigger == "knowledge":
			knowledge_sources[pact_data.instance_id] = {"intelligence":pact_data.amount, "vitality":-3}
		if pact_data.has("stat"):
			expected[pact_data.instance_id] = pact_data
	for s in state.get("sources", []):
		if not s is Dictionary or s.get("stat") not in SHORT or s.get("duration") not in DURATIONS:
			return false
		if not s.get("source") is String or s.source.is_empty() or not s.get("amount") is int or s.amount <= 0 or not s.get("negative", false) is bool:
			return false
		if s.has("owner") and (not s.owner is String or s.owner.is_empty() or delta(s) >= 0 or s.duration != "combat"):
			return false
		if s.stat == "vitality" and delta(s) > 0 and s.duration != "run":
			if not s.get("reserve") is int or s.reserve < 0 or s.reserve > 2 * s.amount:
				return false
		elif s.has("reserve"):
			return false
		if s.has("knowledge_id"):
			if not s.knowledge_id is int or not knowledge_sources.has(s.knowledge_id) or s.duration != "combat" or s.has("owner") or s.has("instance_id") or s.has("curse_id"):
				return false
			var parts: Dictionary = knowledge_sources[s.knowledge_id]
			if parts.get(s.stat) != delta(s): return false
			parts.erase(s.stat)
			if parts.is_empty(): knowledge_sources.erase(s.knowledge_id)
		if s.has("curse_id"):
			if not s.curse_id is int or s.curse_id in curses or s.duration != "combat" or s.stat not in ["intelligence", "dexterity", "luck"] or delta(s) != -2 or s.has("owner") or s.has("instance_id"):
				return false
			curses.append(s.curse_id)
		if s.has("instance_id"):
			if not s.instance_id is int or not expected.has(s.instance_id):
				return false
			var pact_data: Dictionary = expected[s.instance_id]
			if s.stat != pact_data.stat or s.duration != "combat" or delta(s) < 1:
				return false
			if pact_data.trigger == "stat" and s.amount != pact_data.amount:
				return false
			if s.amount % pact_data.amount != 0 or s.amount > turn * pact_data.amount:
				return false
			expected.erase(s.instance_id)
	return expected.is_empty() and knowledge_sources.is_empty()
