extends RefCounted

const Instance = preload("res://src/card_instance.gd")

# Le registre est une pile d’identifiants. Aucun exemplaire n’est recréé.
static func eligible(item: Dictionary, model: Dictionary) -> bool:
	return not item.get("quest",false) and not model.get("quest",false) \
		and not model.get("curse",false) and model.get("type") != "quest" \
		and not item.card_id.begins_with("quest.") and not item.card_id.begins_with("curse.")

static func erase_one(fight, ai: Dictionary, capacity: int) -> void:
	if ai.phase != 1 or ai.erased.size() >= capacity: return
	for pile in [fight.discard,fight.draw_pile]:
		var options: Array = pile.filter(func(id):
			return eligible(Instance.find(fight.deck,id),fight.model_for(id)))
		if options.is_empty(): continue
		# Le tirage appartient à l'apparition de l'Abbé, pas à la pioche.
		var rng := RandomNumberGenerator.new()
		rng.state = ai.rng.to_int()
		var selected: int = options[rng.randi_range(0,options.size()-1)]
		ai.rng = str(rng.state)
		pile.erase(selected)
		ai.erased.append(selected)
		return

static func wounded(fight, ai: Dictionary, loss: int, interval: int) -> void:
	var returned := restitutions(ai,loss,interval)
	fight.hand.append_array(returned)
	if fight.formation.phase: ai.returned += returned.size()

# Également sur la copie de prévision si le poison franchit un palier.
static func restitutions(ai: Dictionary, loss: int, interval: int) -> Array:
	var returned := []
	if ai.erased.is_empty(): return returned
	ai.progress += loss
	while ai.progress >= interval and not ai.erased.is_empty():
		ai.progress -= interval
		returned.append(ai.erased.pop_front())
	if ai.erased.is_empty(): ai.progress = 0
	return returned

static func release(ai: Dictionary, discard: Array) -> void:
	discard.append_array(ai.erased)
	ai.erased.clear()
	ai.progress = 0

static func resolve(fight, unit: Dictionary, model: Dictionary, plan: Dictionary) -> void:
	if plan.has("erase"):
		for i in mini(plan.get("erase_count",1),model.capacity-unit.ai.erased.size()):
			erase_one(fight,unit.ai,model.capacity)
	elif plan.has("effects"):
		release(unit.ai,fight.discard)
	elif plan.has("oblivion"):
		for i in plan.oblivion:
			var id := Instance.create(fight.deck,"curse.oblivion")
			fight.deck.instances.back().temporary = true
			fight.discard.append(id)
