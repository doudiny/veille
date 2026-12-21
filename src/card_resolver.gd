extends RefCounted

const Statuses = preload("res://src/statuses.gd")
const Effects = preload("res://src/combat_effects.gd")

static func amount(formula: Dictionary, stats: Dictionary, block: int, effects: Effects = null) -> int:
	if not formula.has("source"):
		return formula.base
	var source: int = block if formula.source == "state" else stats[formula.key]
	if formula.source == "state" and formula.key != "block":
		source = effects.get(formula.key) if effects else 0
	var numerator: int = source * formula.factor
	var divisor: int = formula.divisor
	@warning_ignore("integer_division")
	var extra: int = numerator / divisor
	return formula.base + mini(extra,formula.get("cap",extra))

# Le mode différé remplace seulement la cible, les effets et le délai.
# Ne jamais muter le modèle partagé lors d'un aperçu.
static func delayed(model: Dictionary) -> Dictionary:
	if not model.has("duality"):
		return model
	var spell := model.duplicate()
	spell.merge(model.duality, true)
	return spell

static func die_value(natural: int, luck: int) -> int:
	var adjustment := -1 if luck < 6 else clampi(floori(luck / 4.0) - 2, 0, 4)
	return clampi(natural + adjustment, 1, 20)

# Projection locale. Le bonus de série ne porte que sur le premier coup de la carte.
static func plan(model: Dictionary, stats: Dictionary, block: int, effects: Effects,
		player := {}, enemy := {}, casting := false, card := -1, resolving := false, any_weak := false,
		context := {}) -> Dictionary:
	var own := player.duplicate(true)
	var target := enemy.duplicate(true)
	var attack: bool = model.type == "attack"
	var base_cost: int = context.get("cost", model.cost)
	var bonus := effects.preview(attack, base_cost, 0, card)
	var result := {
		"id": model.id, "name": model.name, "cost": bonus.cost, "attack": attack, "target": model.target,
		"damage": 0, "block": 0, "reason": "", "steps": [],
		"bonus_damage": bonus.damage, "discount": model.cost - bonus.cost,
		"hint": model.get("hint", ""), "icon": model.get("icon", "strike" if attack else "shield")
	}
	if model.has("duality"):
		result.duality = true
	if model.get("curse", false):
		result.curse = true
	if model.get("overload", false):
		var paid := mini(bonus.cost, context.get("energy", bonus.cost))
		result.cost = paid
		result.sacrifice = 3 * (bonus.cost - paid)
		if result.sacrifice > 0:
			result.steps.append({"op":"sacrifice","amount":result.sacrifice})
	if model.has("description"):
		result.description = model.description
	if model.has("delay"):
		result.delay = model.delay
	result.keywords = model.get("keywords", [])
	if context.get("exhaust", false) and "exhaust" not in result.keywords:
		result.keywords = result.keywords + ["exhaust"]
	if model.has("pact"):
		result.pact = model.pact
		if not effects.can_activate(model):
			result.reason = "Pacte déjà actif"
	if model.has("critical"):
		result.critical = Effects.critical(model.critical, stats.luck, effects.critical_bonus(), effects.critical_ratio())
		result.critical_damage = 0
	var first := true
	for effect in model.effects:
		var value := amount(effect.value, stats, block, effects)
		match effect.op:
			"reaction","attack_boost":
				var step := {"op":effect.op,"amount":value}
				if effect.has("mode"): step.mode = effect.mode
				if effect.has("charges"): step.charges = effect.charges
				result.steps.append(step)
				continue
			"sacrifice","energy":
				result[effect.op] = value
			"next_attack":
				result.next_attack = value
			"focus":
				result.focus = true
				result.hint = "Avance un sort de 1" if casting else "Pioche et défausse"
				continue
			"draw":
				if effect.get("when") == "after_attack" and effects.attacks == 0: continue
				if effect.get("when") == "any_weak" and not any_weak and not target.has("weakness"): continue
				if effects.attacks >= 2: value += effect.get("after_two_bonus",0)
				result.draw = value
				if effect.get("before_discard",false): result.before_discard = true
				result.steps.append({"op": "draw", "amount": value, "on_critical": effect.get("when") == "critical"})
				continue
			"gain_block":
				if effect.get("when") == "casting" and not casting:
					continue
				block += value
				result.block += value
			"apply_status":
				if effect.get("when") == "weak" and not target.has("weakness"): continue
				var recipient: String = effect.get("target", model.target)
				Statuses.apply(own if recipient == "self" else target, effect.status_id, value, Statuses.PLAYER)
				result.steps.append({"op": effect.op, "status_id": effect.status_id, "amount": value, "target": recipient})
				continue
			"damage":
				if effect.has("double_if") and target.has(effect.double_if): value *= 2
				if model.has("pending_bonus"):
					value += model.pending_bonus * context.get("pending", 0)
				if result.get("sacrifice", 0) > 0:
					value += model.get("paid_bonus", 0)
				var spread := 0
				if model.get("die", false):
					var roll := die_value(context.get("die", 1), stats.luck)
					value += roll >> 1
					if not context.has("die"):
						spread = (die_value(20, stats.luck) >> 1) - (roll >> 1)
					else:
						result.die = roll
				if context.get("amplified", false):
					value *= 2
					spread *= 2
				if effect.has("unarmored_bonus"):
					result.unarmored_bonus = effect.unarmored_bonus
				if block == 0:
					value += effect.get("unarmored_bonus", 0) + effects.unarmored_bonus()
				if first:
					result.bonus_damage += effects.target_bonus(Statuses.negative(target))
					value += result.bonus_damage
					first = false
				var hit := {"op": "damage", "amount": Statuses.damage(value, Statuses.CARD, own, target)}
				if spread > 0:
					result.damage_min = hit.amount
					result.damage_max = Statuses.damage(value + spread, Statuses.CARD, own, target)
				if effect.has("kill_energy"): hit.kill_energy = effect.kill_energy
				if result.has("critical"):
					var crit: Dictionary = result.critical
					hit.critical_damage = Statuses.damage(value, Statuses.CARD, own, target, crit.factor, crit.divisor)
					result.critical_damage += hit.critical_damage
				result.damage += hit.amount
				result.steps.append(hit)
				continue
		result.steps.append({"op": effect.op, "amount": value})
	var extra := 0 if resolving else effects.after_card_block(bonus.cost)
	result.on_play_block = extra
	if extra > 0:
		result.block += extra
		result.steps.append({"op": "gain_block", "amount": extra})
	return result
