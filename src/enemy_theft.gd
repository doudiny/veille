extends RefCounted

const Modifiers = preload("res://src/stat_modifiers.gd")
const Abbey = preload("res://src/abbey_ai.gd")

# Un voleur dispose déjà de son propre flux sauvegardé. L'ordre de départage
# ne dépend ni de l'ordre des champs du profil, ni de celui de la sauvegarde.
static func highest(values: Dictionary, ai: Dictionary) -> String:
	var best := 0
	var tied := []
	for stat in Modifiers.SHORT:
		if values[stat] > best:
			best = values[stat]
			tied.clear()
		if values[stat] == best: tied.append(stat)
	if best == 0: return ""
	if tied.size() == 1: return tied[0]
	var rng := RandomNumberGenerator.new()
	rng.state = ai.rng.to_int()
	var key: String = tied[rng.randi_range(0,tied.size()-1)]
	ai.rng = str(rng.state)
	return key

# La prévision fournit des copies de l'acteur et des modificateurs.
static func take(unit: Dictionary, plan: Dictionary, modifiers: Modifiers, base: Dictionary) -> void:
	plan.stat = highest(modifiers.effective(base),unit.ai)
	plan.steal = modifiers.steal(base,plan.stat,plan.steal,unit.id,plan.name)
	if plan.steal > 0: unit.ai.held += 1

static func wounded(unit: Dictionary, model: Dictionary, loss: int, modifiers: Modifiers) -> void:
	if unit.model != "name_devourer" or unit.hp == 0: return
	var active_only: bool = model.get("active_only",false)
	if active_only and unit.ai.held == 0: return
	unit.ai.theft_loss += loss
	while unit.ai.theft_loss >= model.release_every:
		unit.ai.theft_loss -= model.release_every
		if modifiers.release_oldest(unit.id): unit.ai.held -= 1
		if active_only and unit.ai.held == 0:
			unit.ai.theft_loss = 0
			break

# Les anciens essais permettent des sources fictives. En présence d'un voleur
# de l'abbaye, contrôler propriétaire vivant, capacité, plafond et nombre de vols.
static func valid(state: Dictionary, models: Dictionary) -> bool:
	var actors: Array = state.formation.units
	var owners := {}
	for u in actors:
		if u.model in Abbey.THIEVES: owners[u.id] = u
	if owners.is_empty(): return true
	var counts := {}
	for entry in state.get("modifiers",{}).get("sources",[]):
		if not entry.has("owner"): continue
		if not owners.has(entry.owner): return false
		var u: Dictionary = owners[entry.owner]
		if u.hp <= 0: return false
		var actions: Dictionary = models[u.model].actions
		if u.model == "faceless_brother" and u.ai.reduced_theft and entry.amount > actions.confess.reduced: return false
		if not actions.values().any(func(a): return a.name == entry.source and entry.amount <= a.get("steal",0)):
			return false
		counts[u.id] = counts.get(u.id,0) + 1
	for id in owners:
		if counts.get(id,0) != owners[id].ai.held: return false
	return true
