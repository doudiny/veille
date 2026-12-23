extends RefCounted

const C = preload("res://src/combat.gd")
const Rules = preload("res://src/departure.gd")
const Summary = preload("res://src/card_summary.gd")

# Les plans sont évalués à froid, sans lancer le combat, mélanger le deck ou tirer un dé.
static func description(model: Dictionary, stats: Dictionary, gold: int) -> PackedStringArray:
	var plan := C.Resolver.plan(model,stats,0,C.Effects.new({}),{},{},false,-1,false,false,{"gold":gold})
	var summary := Summary.build(plan,model)
	var parts := PackedStringArray()
	for key in ["value","hint","extra"]:
		if not summary[key].is_empty(): parts.append(summary[key])
	if plan.has("critical") and not "Crit." in " ".join(parts):
		parts.append("Crit. %d %%" % plan.critical.chance)
	return parts

static func difference(old: PackedStringArray, projected: PackedStringArray) -> String:
	var result := PackedStringArray()
	if old.size() == projected.size():
		for i in old.size():
			if old[i] != projected[i]:
				result.append(old[i]+" → "+projected[i])
	else:
		result.append(" · ".join(old)+" → "+" · ".join(projected))
	return "\n".join(result)

static func describe(j, offer: Dictionary, compact := false) -> String:
	if offer.has("relic"): return C.Relics.effect(offer.relic)
	var before: Dictionary = j.effective_stats()
	var after := before.duplicate()
	var key: String = offer.stat
	after[key] += offer.amount
	var lines := PackedStringArray(["%s   %d → %d" % [Rules.STAT_LABELS[key],before[key],after[key]]])
	if key == "vitality":
		lines.append("PV max   %d → %d" % [j.state.max_hp,j.state.max_hp + 2 * offer.amount])
	if key == "charisma":
		lines.append("Dialogue   +%d" % offer.amount)
	var deck: Dictionary = j.book.active.deck
	var models: Dictionary = preload("res://src/class_unlocks.gd").apply_to(C.Catalog.revision(deck.catalog_version),j.state.get("content",{})).models
	var considered := {}
	var changes := PackedStringArray()
	for item in deck.instances:
		if considered.has(item.card_id): continue
		considered[item.card_id] = true
		var model: Dictionary = models[item.card_id]
		var old := description(model,before,j.state.gold)
		var projected := description(model,after,j.state.gold)
		if old != projected:
			var delta := difference(old,projected) if compact else " · ".join(old)+" → "+" · ".join(projected)
			changes.append("%s · %d énergie\n%s" % [model.name,model.cost,delta])
	if changes.is_empty():
		lines.append("Aucun seuil de carte franchi")
	else:
		lines.append("%d modèle%s amélioré%s" % [changes.size(),"" if changes.size()==1 else "s","" if changes.size()==1 else "s"])
		if compact and (changes.size() > 1 or changes[0].length() > 83 or lines.size() > 2):
			lines.append("Survole ce don pour voir\nles valeurs avant et après.")
		else:
			lines.append_array(changes)
	return "\n".join(lines)
