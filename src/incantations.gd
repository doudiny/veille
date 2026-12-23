extends RefCounted

const Instance = preload("res://src/card_instance.gd")
const CAPACITY = 3
const RelicState = preload("res://src/combat_relics.gd")

const MotionLog = preload("res://src/card_motion_log.gd")
var capacity := CAPACITY
var motion: MotionLog

static func slots(owned: Array) -> int:
	return CAPACITY + int(RelicState.SEAL in owned)

# L'ordre du tableau est l'ordre de lancement, indépendamment des délais.
var entries := []
var choice := {}
var draw_due := 0
var extra_draw := false

func full() -> bool:
	return entries.size() >= capacity

func find(id: int) -> Dictionary:
	for spell in entries:
		if spell.instance_id == id:
			return spell
	return {}

func launch(id: int, delay: int, target: String) -> void:
	entries.append({"instance_id": id, "remaining": delay, "target": target})
	if motion != null: motion.spell("cast",entries.back())

func set_remaining(spell: Dictionary, remaining: int) -> void:
	var before: int = spell.remaining
	spell.remaining = remaining
	if motion != null and remaining < before: motion.spell("tick",spell)

func tick(amount := 1) -> void:
	for spell in entries:
		set_remaining(spell,maxi(0, spell.remaining - amount))

func distort() -> void:
	for spell in entries:
		if not spell.get("amplified", false):
			spell.amplified = true
			spell.remaining += 1

func advance_next() -> void:
	for spell in entries:
		if spell.remaining > 0:
			set_remaining(spell,spell.remaining - 1)
			return

func ready() -> Dictionary:
	for spell in entries:
		if spell.remaining == 0:
			return spell
	return {}

func check_target(spell: Dictionary, living: Array) -> bool:
	if spell.target in living:
		return true
	if living.size() == 1:
		spell.target = living.front()
		return true
	if not living.is_empty():
		choice = {"kind":"target", "card":spell.instance_id}
	return false

func save_into(state: Dictionary) -> void:
	if not entries.is_empty() or not choice.is_empty():
		state.casting = {"entries":entries.duplicate(true), "choice":choice.duplicate(), "draw_due":draw_due}
		if extra_draw: state.casting.extra_draw = true

func restore(state: Dictionary) -> void:
	capacity = slots(state.get("relics", []))
	var saved: Dictionary = state.get("casting", {})
	entries = saved.get("entries", []).duplicate(true)
	choice = saved.get("choice", {}).duplicate()
	draw_due = saved.get("draw_due", 0)
	extra_draw = saved.get("extra_draw", false)

static func valid(state: Dictionary, deck: Dictionary, catalog: Dictionary) -> bool:
	if not preload("res://src/mage_state.gd").valid(state, deck, catalog):
		return false
	if not state.has("casting"):
		return true
	var saved = state.casting
	var owned = state.get("relics", [])
	if not owned is Array or (RelicState.SEAL in owned and catalog.deck_id != Instance.Catalog.MAGE_DECK):
		return false
	if not saved is Dictionary or not saved.get("entries") is Array or saved.entries.size() > slots(owned):
		return false
	if not saved.get("choice") is Dictionary or not saved.get("draw_due") is int or saved.draw_due < 0 or saved.draw_due > 10:
		return false
	if not saved.get("extra_draw", false) is bool or (saved.get("extra_draw", false) and saved.draw_due == 0):
		return false
	var first_ready := -1
	var seen := []
	var bronze := false
	for spell in saved.entries:
		if not spell is Dictionary or not spell.get("instance_id") is int or not spell.get("remaining") is int:
			return false
		if spell.instance_id in seen: return false
		seen.append(spell.instance_id)
		var item := Instance.find(deck, spell.instance_id)
		if item.is_empty() or not spell.get("target") is String or spell.target.is_empty():
			return false
		var model: Dictionary = catalog.models[item.card_id]
		if model.id == Instance.Catalog.MASTERY.mage and spell.target != Instance.Catalog.Statuses.PLAYER:
			return false
		if spell.has("bronze"):
			if bronze or spell.bronze != true or model.type != "attack": return false
			if state.get("bronze_attacks") != 3: return false
			bronze = true
		if not spell.get("amplified", false) is bool or not spell.get("exhaust", false) is bool:
			return false
		var maximum: int = model.get("duality", model).get("delay", 0)
		if maximum < 1 or spell.remaining < 0 or spell.remaining > maximum + int(spell.get("amplified", false)):
			return false
		if spell.remaining == 0 and first_ready == -1:
			first_ready = spell.instance_id
	var pending: Dictionary = saved.choice
	if pending.get("kind") == "target":
		return first_ready >= 0 and pending.get("card") == first_ready
	if first_ready != -1 or saved.draw_due != 0:
		return false
	if pending.is_empty():
		return true
	if not pending.get("card") is int or not state.get("hand") is Array:
		return false
	var origin := Instance.find(deck, pending.card)
	if origin.is_empty(): return false
	var model: Dictionary = catalog.models[origin.card_id]
	var focus: bool = model.effects.any(func(e): return e.op == "focus")
	match pending.get("kind"):
		"oblivion":
			return model.id == "curse.oblivion" and pending.card in state.hand and state.hand.size() > 1 and pending.size() == 2
		"duality":
			return model.has("duality") and pending.card in state.hand and pending.get("target") is String
		"memory":
			return model.id == "mage.r12" and pending.card in state.hand and state.get("discard") is Array and not state.discard.is_empty()
		"accelerate":
			return (focus or model.id in ["mage.c03","mage.r08"]) and pending.card in state.hand and not saved.entries.is_empty()
		"discard":
			return focus and not state.hand.is_empty() and saved.entries.is_empty() and state.get("discard") is Array and (pending.card in state.discard or pending.card in state.get("exhausted", []))
	return false
