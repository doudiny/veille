extends RefCounted

# Même correction pour les dés du Reliquaire, les dés du Pilleur et les choix déjà tirés.
static func die_adjustment(luck: int) -> int:
	return -1 if luck < 6 else clampi(floori(luck / 4.0) - 2, 0, 4)

static func die_value(natural: int, luck: int) -> int:
	return clampi(natural + die_adjustment(luck), 1, 20)

static func price(model: Dictionary, gold: int, rogue: Dictionary) -> Dictionary:
	var full: int = model.gold_cost
	var due := 0 if rogue.get("free", false) else full
	var missing := maxi(0, due - gold)
	var sacrifice := 0
	if missing > 0 and rogue.get("debt", false):
		@warning_ignore("integer_division")
		sacrifice = (missing + 4) / 5
	return {"gold_price":full, "gold_cost":due if sacrifice == 0 else gold, "sacrifice":sacrifice}

static func consumption(model: Dictionary, available: int, selected := -1) -> int:
	match model.consumption:
		"optional": return maxi(0, selected)
		"choice": return maxi(1, selected)
		"all": return available
	return 1

# Hors combat, seul le solde est connu. Aucun refus lié à la main ou aux corps.
static func prepare(result: Dictionary, model: Dictionary, stats: Dictionary, context: Dictionary) -> Array:
	var rogue: Dictionary = context.get("rogue", {})
	var gold: int = context.get("gold", 0)
	if model.get("unplayable", false):
		result.reason = "Injouable"
	if model.has("gold_cost"):
		result.merge(price(model, gold, rogue))
		if context.has("rogue") and result.gold_cost > gold:
			result.reason = "Or insuffisant"
		if result.sacrifice > 0:
			result.steps.append({"op":"sacrifice", "amount":result.sacrifice})
	if model.has("payout"):
		result.payout = model.payout - (model.get("gold_cost", 0) if rogue.get("free", false) else 0)
	if model.has("d20"):
		# Le seuil 11 est à l'intérieur du domaine pour les six tranches de Chance.
		result.chance_d20 = die_value(10, stats.luck) * 5
		if context.has("die"):
			result.natural_die = context.die
			result.die = die_value(context.die, stats.luck)
	if model.has("consumption"):
		var available: int = rogue.get("corpses", 1)
		result.corpses = consumption(model, available, context.get("selected", -1))
		if available == 0 and model.consumption != "optional":
			result.reason = "Aucun cadavre"
		if model.consumption == "all":
			var hits := []
			for i in available: hits.append(model.effects[0])
			return hits
	return model.effects

static func amount(effect: Dictionary, value: int, result: Dictionary, context: Dictionary, model: Dictionary) -> int:
	if effect.has("gold_step"):
		@warning_ignore("integer_division")
		value += int(context.get("gold", 0)) / int(effect.gold_step)
	if effect.has("corpse_bonus"):
		value += effect.corpse_bonus * result.corpses
	if model.get("consumption") == "choice":
		value *= result.corpses
	if effect.has("high") and result.get("die", 0) >= 11:
		value = effect.high
	if effect.op == "insurance":
		# Le sacrifice précède l’armure. Il invalide cette mise dès son paiement.
		if result.sacrifice > 0 or result.gold_cost == 0:
			value = 0
		result.insurance = value
	return value
