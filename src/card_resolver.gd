extends RefCounted

const Statuses = preload("res://src/statuses.gd")
const Effects = preload("res://src/combat_effects.gd")

static func amount(formula: Dictionary, stats: Dictionary, block: int) -> int:
	if not formula.has("source"):
		return formula.base
	var source: int = block if formula.source == "state" else stats[formula.key]
	var numerator: int = source * formula.factor
	var divisor: int = formula.divisor
	@warning_ignore("integer_division")
	return formula.base + numerator / divisor

# Projection locale. Le bonus de série ne porte que sur le premier coup de la carte.
static func plan(model: Dictionary, stats: Dictionary, block: int, effects: Effects,
		player := {}, enemy := {}) -> Dictionary:
	var own := player.duplicate(true)
	var target := enemy.duplicate(true)
	var attack: bool = model.type == "attack"
	var bonus := effects.preview(attack, model.cost, 0)
	var result := {
		"id": model.id, "name": model.name, "cost": bonus.cost, "attack": attack,
		"damage": 0, "block": 0, "reason": "", "steps": [],
		"bonus_damage": bonus.damage, "discount": model.cost - bonus.cost,
		"hint": model.get("hint", ""), "icon": model.get("icon", "strike" if attack else "shield")
	}
	var first := true
	for effect in model.effects:
		var value := amount(effect.value, stats, block)
		match effect.op:
			"gain_block":
				block += value
				result.block += value
			"apply_status":
				var recipient: String = effect.get("target", model.target)
				Statuses.apply(own if recipient == "self" else target, effect.status_id, value, Statuses.PLAYER)
				result.steps.append({"op": effect.op, "status_id": effect.status_id, "amount": value, "target": recipient})
				continue
			"damage":
				if first:
					result.bonus_damage += effects.target_bonus(Statuses.negative(target))
					value += result.bonus_damage
					first = false
				value = Statuses.damage(value, Statuses.CARD, own, target)
				result.damage += value
		result.steps.append({"op": effect.op, "amount": value})
	return result
