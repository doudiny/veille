extends RefCounted

const Catalog = preload("res://src/card_catalog.gd")

# Compter des propriétés lisibles dans le deck. Les piles de combat et les
# probabilités internes d'apparition des offres ne sont jamais consultées.
static func traits(model: Dictionary) -> Array:
	var tags := []
	for key in ["critical","consumption","gold_cost","delay","d20","curse","overload"]:
		if model.has(key): tags.append(key)
	if model.has("duality"): tags.append("delay")
	if model.has("pact"): tags.append(model.pact.trigger)
	for effect in model.effects:
		tags.append(effect.get("status_id", effect.op))
	return tags

static func deck_tags(deck: Dictionary, models: Dictionary) -> Dictionary:
	var tags := {}
	for item in deck.instances:
		var model: Dictionary = models[item.card_id]
		tags[model.id] = tags.get(model.id, 0) + 1
		for tag in traits(model):
			tags[tag] = tags.get(tag, 0) + 1
	return tags

# Un pacte est intéressant si sa condition peut se produire avec le deck
# actuel. Le même critère sert pour le choix de récompense et pour la pose.
static func pact_fit(trigger: String, tags: Dictionary, gold: int) -> int:
	match trigger:
		"wealth": return 1 if gold >= 100 else -1
		"interest": return 1 if gold >= 60 else -1
		"purse": return 1 if tags.has("gold_cost") else -1
		"overdue","ledger": return 1 if tags.has("contract") or tags.has("last_contract") else -1
		"reflex": return 1 if tags.has("critical") else -1
		"fate": return 1 if tags.has("d20") else -1
		"last_contract": return 1 if tags.has("ledger") or tags.has("overdue") else 0
		"clock": return 1 if tags.has("delay") else -1
		"catalyst": return 1 if tags.has("curse") else -1
		"cathedral": return 1 if tags.has("sacrifice") or tags.has("overload") else -1
		"knowledge","grimoire": return 1
	return 0

static func _fit(model: Dictionary, tags: Dictionary, gold: int) -> int:
	var fit := 0
	var skills := traits(model)
	if model.has("pact"):
		fit += 2 * pact_fit(model.pact.trigger, tags, gold)
		if model.pact.get("mode") == "unique" and tags.has(model.id): fit -= 4
	if model.has("gold_cost"):
		if model.gold_cost > gold and not tags.has("debt"): fit -= 2
		if tags.has("purse") or tags.has("free"): fit += 1
	if model.has("consumption"):
		if tags.has("corpses"): fit += 2
		elif model.consumption != "optional": fit -= 1
	if "corpses" in skills: fit += 2 if tags.has("consumption") else -2
	if "debt" in skills or "free" in skills: fit += 1 if tags.has("gold_cost") else -2
	if "critical" in skills and tags.has("reflex"): fit += 1
	if "d20" in skills and tags.has("fate"): fit += 1
	if "contract" in skills and (tags.has("overdue") or tags.has("ledger")): fit += 1
	if "sacrifice" in skills and (tags.has("cathedral") or tags.has("warrior.r02")): fit += 1
	if "delay" in skills and (tags.has("focus") or tags.has("clock")): fit += 1
	if "reaction" in skills and tags.has("gain_block"): fit += 1
	if model.id == "warrior.c01" and tags.has("gain_block"): fit += 1
	if model.id in ["warrior.r02","warrior.r06","rogue.c02"]:
		var need: String = {"warrior.r02":"sacrifice","warrior.r06":"weakness","rogue.c02":"contract"}[model.id]
		fit += 1 if tags.has(need) else -1
	if model.id in ["mage.c03","mage.r02","mage.r08","mage.r11"]:
		fit += 1 if tags.get("delay", 0) >= 2 else -1
	return fit

static func select_offer(j, profile: String, roll: int) -> Dictionary:
	var deck: Dictionary = j.book.active.deck
	var models: Dictionary = Catalog.revision(deck.catalog_version).models
	var tags := deck_tags(deck, models)
	var tempted := profile == "beginner" or (profile == "intermediate" and roll < 22)
	var scores := {}
	var best := ""
	var value := -1 if tempted else (5 if profile == "experienced" else 3)
	var affinity := 0
	for slot in j.visit.loot.slots:
		var model: Dictionary = models[slot.id]
		var fit := _fit(model, tags, j.state.gold)
		var score: int = slot.rank * (10 if tempted else 2)
		if not tempted:
			var direct: bool = model.type in ["attack","defense"]
			score += (6 if direct else 3) + fit * 3
			if model.target == "all_enemies": score += 3
			if model.cost == 0: score += 1
			if model.has("gold_cost") and j.state.gold >= model.gold_cost: score += 2
			if tags.has(model.id): score -= 2
		scores[slot.id] = score
		if score > value:
			value = score
			best = slot.id
			affinity = fit
	var reason := "Renforcer le deck avec un effet utile."
	if best.is_empty(): reason = "Passer pour garder un deck cohérent."
	elif tempted: reason = "Privilégier la rareté de l’offre."
	elif affinity > 0: reason = "Compléter une synergie du deck."
	return {"kind":"reward", "choice":best, "reason":reason, "risk":affinity < 0,
		"context":{"gold":j.state.gold, "cards":deck.instances.size(), "scores":scores, "fit":affinity}}
