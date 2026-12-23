extends RefCounted

const SUPPORTED = ["critical_percent", "critical_chance", "starting_gold", "contract_gold", "opening_draw", "first_heavy_discount", "heavy_card_block", "unarmored_damage", "random_turn_discount", "first_attack_discount", "attack_streak", "retain_block", "unhurt_draw", "debuff_damage"]

var pacts := []
var effect := ""
var amount := 0
var threshold := 0
var discount_used := false
var discounted: Variant = null
var streak := 0
var next_attack := 0
var attacks := 0
var sacrificed := 0
var boosts := []
var reactions := []
var extra_draw := 0

func turn_state() -> Dictionary:
	return {"attacks":attacks,"sacrificed":sacrificed,"boosts":boosts.duplicate(true),
		"reactions":reactions.duplicate(true),"extra_draw":extra_draw}

func restore_turn(state: Dictionary) -> void:
	attacks = state.get("attacks",0)
	sacrificed = state.get("sacrificed",0)
	boosts = state.get("boosts",[]).duplicate(true)
	reactions = state.get("reactions",[]).duplicate(true)
	extra_draw = state.get("extra_draw",0)

# La même file est exécutée sur une copie pour les intentions. Une entrée par pose.
func respond(total: int, absorbed: int, loss: int, statuses: Dictionary) -> Array:
	var hits := []
	var kept := []
	for item in reactions:
		var amount: int = item.amount
		match item.mode:
			"siege":
				# Reste en attente pendant toute la phase ennemie.
				kept.append(item)
				continue
			"blocked_draw":
				if total > 0 and total == absorbed:
					extra_draw += amount
				else:
					kept.append(item)
				continue
			"wounded":
				if loss == 0: continue
			"each": kept.append(item)
			"reflect":
				kept.append(item)
				amount = absorbed
		if amount > 0:
			var rules = preload("res://src/statuses.gd")
			hits.append({"card":item.card,"amount":rules.damage(amount,rules.RETALIATION,{},statuses)})
	reactions = kept
	return hits

func _init(definition: Dictionary) -> void:
	if not definition.has("requires"):
		effect = definition.get("effect", "")
		amount = definition.get("amount", 0)
		threshold = definition.get("threshold", 0)

# Lecture pure, commune à l’affichage et à la validation de l’action.
func preview(attack: bool, cost: int, damage: int, card := -1) -> Dictionary:
	if (effect == "first_heavy_discount" and not discount_used and cost >= threshold) or (effect == "random_turn_discount" and discounted == card):
		cost = maxi(0, cost - amount)
	if attack:
		damage += next_attack
		for boost in boosts: damage += boost.amount
		match effect:
			"first_attack_discount":
				if not discount_used:
					cost = maxi(0, cost - amount)
			"attack_streak":
				damage += streak * amount
	return {"cost": cost, "damage": damage}

# Les sources sont conservées dans l'ordre d'activation. Aucun événement ne rejoue une carte.
static func pact_source(model: Dictionary, instance_id: int) -> Dictionary:
	var source := {"card_id": model.id, "instance_id": instance_id, "mode": model.pact.get("mode", "stack"),
		"trigger": model.pact.trigger, "amount": model.pact.amount}
	if model.pact.has("stat"):
		source.stat = model.pact.stat
	return source

func can_activate(model: Dictionary) -> bool:
	return model.pact.get("mode", "stack") != "unique" or not pacts.any(func(p): return p.card_id == model.id)

func total(trigger: String) -> int:
	var value := 0
	for pact in pacts:
		if pact.trigger == trigger:
			value += pact.amount
	return value

static func luck_modifier(luck: int) -> int:
	var delta := luck - 10
	return delta * 7 if delta >= 0 else delta

# Point de calcul partagé par le plan normal et le plan critique.
static func critical(rule: Dictionary, luck: int, extra := 0, override_ratio := {}, guaranteed := false) -> Dictionary:
	var chance: int = rule.base_chance + extra
	if rule.get("use_luck", false):
		chance += luck_modifier(luck)
	var ratio := rule if override_ratio.is_empty() else override_ratio
	return {"chance": 100 if guaranteed else clampi(chance, 0, 100),
		"factor": ratio.get("factor", 2), "divisor": ratio.get("divisor", 1)}

func critical_ratio() -> Dictionary:
	return {"factor":amount, "divisor":100} if effect == "critical_percent" else {}

func starting_gold() -> int:
	return amount if effect == "starting_gold" else 0

func contract_gold() -> int:
	return 10 + (amount if effect == "contract_gold" else 0)

func critical_bonus() -> int:
	return amount if effect == "critical_chance" else 0

func unarmored_bonus() -> int:
	return amount if effect == "unarmored_damage" else 0

func after_card_block(cost: int) -> int:
	return amount if effect == "heavy_card_block" and cost >= threshold else 0

func target_bonus(negative: bool) -> int:
	return total("attack_bonus") + (amount if effect == "debuff_damage" and negative else 0)

func on_card_played(attack: bool, cost := 0, card := -1) -> void:
	if attack:
		attacks += 1
		for boost in boosts: boost.charges -= 1
		boosts = boosts.filter(func(item): return item.charges > 0)
		next_attack = 0
	match effect:
		"random_turn_discount":
			if discounted == card:
				discounted = null
		"first_heavy_discount":
			if cost >= threshold:
				discount_used = true
		"first_attack_discount":
			if attack:
				discount_used = true
		"attack_streak":
			streak = streak + 1 if attack else 0

func on_turn_start(remaining_block: int, unhurt: bool) -> Dictionary:
	streak = 0
	var pending := extra_draw
	restore_turn({})
	return {
		"block": (mini(remaining_block, amount) if effect == "retain_block" else 0) + total("turn_started"),
		"draw": pending + (amount if effect == "unhurt_draw" and unhurt else 0),
	}

func opening_draw() -> int:
	return amount if effect == "opening_draw" else 0

func snapshot() -> Dictionary:
	match effect:
		"random_turn_discount":
			return {"discounted":discounted}
		"first_heavy_discount", "first_attack_discount":
			return {"discount_used": discount_used}
		"attack_streak":
			return {"streak": streak}
	return {}

func restore(state: Dictionary) -> void:
	discounted = state.get("discounted")
	discount_used = state.get("discount_used", false)
	streak = state.get("streak", 0)

func valid_state(state: Variant) -> bool:
	if not state is Dictionary:
		return false
	match effect:
		"random_turn_discount":
			return state.has("discounted") and (state.discounted == null or state.discounted is int)
		"first_heavy_discount", "first_attack_discount":
			return state.get("discount_used") is bool
		"attack_streak":
			return state.get("streak") is int and state.streak >= 0
	return state.is_empty()
