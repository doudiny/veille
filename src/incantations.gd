extends RefCounted

const Instance = preload("res://src/card_instance.gd")
const CAPACITY = 3

# L'ordre du tableau est l'ordre de lancement, indépendamment des délais.
var entries := []
var choice := {}
var draw_due := 0

func full() -> bool:
	return entries.size() >= CAPACITY

func find(id: int) -> Dictionary:
	for spell in entries:
		if spell.instance_id == id:
			return spell
	return {}

func launch(id: int, delay: int, target: String) -> void:
	entries.append({"instance_id": id, "remaining": delay, "target": target})

func tick() -> void:
	for spell in entries:
		spell.remaining = maxi(0, spell.remaining - 1)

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

func restore(state: Dictionary) -> void:
	var saved: Dictionary = state.get("casting", {})
	entries = saved.get("entries", []).duplicate(true)
	choice = saved.get("choice", {}).duplicate()
	draw_due = saved.get("draw_due", 0)

static func valid(state: Dictionary, deck: Dictionary, catalog: Dictionary) -> bool:
	if not state.has("casting"):
		return true
	var saved = state.casting
	if not saved is Dictionary or not saved.get("entries") is Array or saved.entries.size() > CAPACITY:
		return false
	if not saved.get("choice") is Dictionary or not saved.get("draw_due") is int or saved.draw_due < 0 or saved.draw_due > 10:
		return false
	var first_ready := -1
	for spell in saved.entries:
		if not spell is Dictionary or not spell.get("instance_id") is int or not spell.get("remaining") is int:
			return false
		var item := Instance.find(deck, spell.instance_id)
		if item.is_empty() or not spell.get("target") is String or spell.target.is_empty():
			return false
		var model: Dictionary = catalog.models[item.card_id]
		if not model.has("delay") or spell.remaining < 0 or spell.remaining > model.delay:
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
	if origin.is_empty() or not catalog.models[origin.card_id].effects.any(func(e): return e.op == "focus"):
		return false
	match pending.get("kind"):
		"accelerate":
			return pending.card in state.hand and not saved.entries.is_empty()
		"discard":
			return not state.hand.is_empty() and saved.entries.is_empty() and state.get("discard") is Array and pending.card in state.discard
	return false
