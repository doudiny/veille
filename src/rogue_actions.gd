extends RefCounted

const State = preload("res://src/rogue_state.gd")
const Plan = preload("res://src/rogue_plan.gd")
const Instance = preload("res://src/card_instance.gd")

static func show_fouille(f) -> bool:
	if f.deck.deck_id != f.Catalog.ROGUE_DECK: return false
	for item in f.deck.instances:
		if not item.get("temporary", false) and f.catalog.models[item.card_id].has("consumption"):
			return true
	return false

static func ready(f) -> bool:
	return f.outcome == f.Outcome.ACTIVE and not f.formation.phase and f.casting.choice.is_empty()

static func check_hand(f, model: Dictionary, card: int, result: Dictionary) -> void:
	if model.id not in ["rogue.r21", "rogue.l09"]: return
	var kind := "copy" if model.id == "rogue.r21" else "heritage"
	if State.eligible(kind, card, f.deck, f.hand).is_empty():
		result.reason = "Aucune carte éligible"

# Tous les choix précèdent le débit. La paire de dés est engagée et non annulable.
static func request(f, card: int, model: Dictionary, effect: Dictionary, target: String) -> bool:
	var pending := {"card":card, "target":target}
	if model.has("gold_cost") and effect.sacrifice > 0:
		pending.merge({"kind":"debt", "options":[1], "gold_cost":effect.gold_cost, "sacrifice":effect.sacrifice})
	elif model.id in ["rogue.r21", "rogue.l09"]:
		pending.kind = "copy" if model.id == "rogue.r21" else "heritage"
		pending.options = State.eligible(pending.kind, card, f.deck, f.hand)
	elif model.id == "rogue.r16":
		pending.merge({"kind":"corpses", "options":range(1, mini(3, f.rogue.corpses) + 1)})
	elif model.id == "rogue.c10" and f.rogue.corpses > 0:
		pending.merge({"kind":"corpses", "options":[0, 1]})
	elif model.has("d20"):
		if f.effects.total("fate") == 0:
			var face := State.draw(f.rogue, f._seed, 1, 20, true)
			var plan: Dictionary = f.plan_instance(model, card, false, target, face)
			f.dice_log.single(card, target, face, f.stats().luck, plan)
			f._commit(card, plan, target)
			return true
		var rng := RandomNumberGenerator.new()
		rng.seed = f._seed ^ State.DIE_SALT
		if not f.rogue.die_state.is_empty(): rng.state = f.rogue.die_state.to_int()
		pending.merge({"kind":"die", "options":[0, 1], "dice":[], "values":[],
			"luck":f.stats().luck, "before":str(rng.state)})
		for i in 2:
			var face := rng.randi_range(1, 20)
			pending.dice.append(face)
			pending.values.append(Plan.die_value(face, pending.luck))
		f.rogue.die_state = str(rng.state)
	else:
		return false
	f.choice = pending
	if pending.kind == "die": f.dice_log.record(f.pending_dice())
	return true

static func preview(f, id: int) -> Dictionary:
	var pending: Dictionary = f.choice
	if pending.is_empty() or id not in pending.options or not ready(f) or pending.card not in f.hand: return {}
	var model: Dictionary = f.model_for(pending.card)
	if model.target == "single_enemy" and f.group and pending.target not in f.living_targets(): return {}
	var die: int = pending.dice[id] if pending.kind == "die" else 0
	var result: Dictionary = f.plan_instance(model, pending.card, false, pending.target, die, id)
	if result.cost > f.energy: result.reason = "Énergie insuffisante"
	match pending.kind:
		"debt":
			if result.sacrifice != pending.sacrifice or result.gold_cost != pending.gold_cost: return {}
		"copy", "heritage":
			if id not in State.eligible(pending.kind, pending.card, f.deck, f.hand): return {}
			result.selected = id
			result.selected_cost = maxi(0, f._base_cost(f.model_for(id), id) - 1) if pending.kind == "copy" else 0
		"corpses":
			if id > f.rogue.corpses: return {}
	return result

static func choose(f, id: int) -> bool:
	var plan := preview(f, id)
	if plan.is_empty() or not plan.reason.is_empty(): return false
	var card: int = f.choice.card
	var target: String = f.choice.target
	f.choice.clear()
	f._commit(card, plan, target, id)
	return true

static func pay(f, effect: Dictionary) -> void:
	f.rogue.debt = false
	if effect.get("gold_cost", 0) > 0:
		f.gold -= effect.gold_cost
		f.rogue.bonus_dex += f.effects.total("purse")
	if effect.get("corpses", 0) > 0:
		f.rogue.corpses -= effect.corpses
		f.relic_state.consume_corpses(f)
	if effect.has("die"): f.rogue.last_die = effect.die

static func step(f, card: int, op: Dictionary, selected: int, plan: Dictionary) -> void:
	match op.op:
		"debt": f.rogue.debt = true
		"free": f.rogue.free = true
		"break_block": f.break_guard(op.amount)
		"corpses": f.rogue.corpses += op.amount
		"loot": f.gold += State.draw(f.rogue, f._seed, op.amount, op.maximum)
		"insurance":
			f.rogue.insurance += op.amount
		"mercenary":
			f.rogue.mercenaries.append({"card":card, "remaining":3})
		"copy":
			var item := Instance.find(f.deck, selected)
			var id := Instance.create(f.deck, item.card_id)
			f.deck.instances.back().temporary = true
			f.deck.instances.back().upgrade_id = item.upgrade_id
			f.rogue.copies.append({"id":id, "cost":plan.selected_cost, "source":selected})
			f.hand.append(id)
		"heritage":
			if selected not in f.rogue.free_cards: f.rogue.free_cards.append(selected)
			var curse: String = State.CURSES[State.draw(f.rogue, f._seed, 0, State.CURSES.size() - 1)]
			var id := Instance.create(f.deck, curse)
			f.deck.instances.back().temporary = true
			f.discard.append(id)
