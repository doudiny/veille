extends RefCounted

const State = preload("res://src/rogue_state.gd")
const Statuses = preload("res://src/statuses.gd")

static func adjusted_stats(f, base: Dictionary, life := -1, maximum := -1, balance := -1) -> Dictionary:
	if balance < 0: balance = f.gold
	if life < 0: life = f.hp
	if maximum < 0: maximum = f.max_hp()
	var stats := base.duplicate()
	stats.dexterity += f.rogue.bonus_dex
	for pact in f.effects.pacts:
		match pact.trigger:
			"wealth":
				@warning_ignore("integer_division")
				stats.strength += balance / pact.amount
			"cornered":
				if life * 100 < 30 * maximum:
					stats.dexterity += pact.amount
					stats.luck += pact.amount
	return stats

static func curse_drawn(f, card: int, model: Dictionary) -> void:
	if model.id in State.Instance.Catalog.ENEMY_CURSES: return
	if model.id != "curse.greed":
		f.modifiers.curse(model, card)
	elif card not in f.rogue.greed:
		f.rogue.greed.append(card)
		f.gold = maxi(0, f.gold - model.effects[0].value.base)

static func critical(f) -> void:
	if f.rogue.reflex: return
	f.rogue.reflex = true
	for pact in f.effects.pacts:
		if pact.trigger == "reflex":
			@warning_ignore("integer_division")
			f.gain_block(f.stats().dexterity * pact.amount / 100)

static func honored(f) -> void:
	f.rogue.bonus_dex += f.effects.total("last_contract")
	for pact in f.effects.pacts:
		if pact.trigger == "ledger":
			f.gain_block(pact.amount)
			f._draw(2)

static func reimburse(f, victory := false) -> void:
	f.gold += f.rogue.insurance
	f.rogue.insurance = 0
	if victory:
		f.gold += f.rogue.interest
		f.rogue.interest = 0

static func begin(f) -> void:
	reimburse(f)
	f.rogue.searched = false
	f.rogue.extra_energy = 0
	f.rogue.reflex = false
	if f.effects.total("last_contract") == 0: return
	var candidates: Array = f.formation.units if f.group else [f.focus]
	var available := candidates.filter(func(u): return u.hp > 0 and not u.statuses.has("contract"))
	if not available.is_empty():
		var selected: Dictionary = available[State.draw(f.rogue, f._seed, 0, available.size() - 1)]
		Statuses.apply(selected.statuses, "contract", 2, Statuses.PLAYER)

static func end_player(f) -> void:
	f.rogue.debt = false
	f.rogue.free = false
	for hire in f.rogue.mercenaries:
		var value: int = f.model_for(hire.card).effects[0].value.base
		hire.remaining -= 1
		f.retaliation_wave(value, hire.card)
		if f.outcome != f.Outcome.ACTIVE: return
	f.rogue.mercenaries = f.rogue.mercenaries.filter(func(h): return h.remaining > 0)

static func expire(f, unit: Dictionary) -> void:
	var marked: bool = unit.statuses.has("contract")
	Statuses.expire(unit.statuses, "enemy_end")
	if not marked or unit.statuses.has("contract"): return
	for pact in f.effects.pacts:
		if pact.trigger == "overdue":
			f.focus = unit
			f.retaliate(pact.amount, pact.instance_id)
			if unit.hp == 0: return
