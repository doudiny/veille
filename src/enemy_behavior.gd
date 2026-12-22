extends RefCounted

const E = preload("res://src/encounters.gd")
const S = E.S
const Abbey = preload("res://src/abbey_ai.gd")
const Events = preload("res://src/event_ai.gd")
const Cycles = preload("res://src/enemy_cycles.gd")
const Finals = preload("res://src/finale_ai.gd")

static func initialize(unit: Dictionary, seed_value: int, encounter: String) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = ("%d/%s/%s" % [seed_value,encounter,unit.id]).hash()
	unit.ai = {"phase":1,"pending":false,"released":0,"cursor":0,"cooldowns":{},
		"attacks":0,"ally_dead":false,"rng":str(rng.state),"intent":"","target":""}
	Cycles.initialize(unit)
	Abbey.initialize(unit)
	Events.initialize(unit)
	Finals.initialize(unit)

static func carried(model: Dictionary) -> int:
	if not model.has("transition"):
		return 0
	var steps: Array = model.actions[model.transition.action].effects
	return steps.count({"release":1})

static func valid(u: Dictionary, ids: Array) -> bool:
	var m: Dictionary = E.models[u.model]
	var a = u.get("ai")
	if not a is Dictionary or not m.actions.has(a.get("intent")) or a.get("phase") not in range(1,m.phases.size()+1):
		return false
	if not a.phase is int or a.get("cursor",0) not in range(m.phases[a.phase-1].get("cycle",[0]).size()):
		return false
	for key in ["cursor","attacks","released"]:
		if not a.get(key) is int or a[key] < 0:
			return false
	if not a.get("pending") is bool or not a.get("ally_dead") is bool or not a.get("cooldowns") is Dictionary:
		return false
	for key in a.cooldowns:
		if not E.positive(a.cooldowns[key]) or a.cooldowns[key] > m.actions.get(key,{}).get("cooldown",0):
			return false
	if not a.get("rng") is String or str(a.rng.to_int()) != a.rng:
		return false
	var act: Dictionary = m.actions[a.intent]
	# Entre deux acteurs, l’intention exécutée reste mémorisée jusqu’à la prochaine annonce.
	if a.pending != (act.has("effects") and a.phase == 1 and u.hp > 0):
		return false
	if a.released != (carried(m) if a.phase == 2 or u.hp == 0 else 0):
		return false
	match act.target:
		"self": return a.get("target") == u.id
		"player": return a.get("target") == S.PLAYER
		"ally": return a.get("target") in ids and a.target != u.id
	return false

static func threshold(u: Dictionary) -> void:
	var model: Dictionary = E.models[u.model]
	if model.has("transition") and u.ai.phase == 1 and u.hp > 0 and u.hp <= model.transition.get("hp",0):
		u.ai.intent = model.transition.action
		u.ai.target = u.id
		u.ai.pending = true

static func candidate(rule: Dictionary, u: Dictionary, units: Array, models: Dictionary) -> Dictionary:
	var ai: Dictionary = u.ai
	if ai.cooldowns.has(rule.action) or (rule.get("no_repeat",false) and ai.intent == rule.action):
		return {}
	if rule.get("no_opening",false) and u.action == 0:
		return {}
	var allies := units.filter(func(other): return other.hp > 0 and other.id != u.id)
	match rule.get("condition",""):
		"alone":
			if not allies.is_empty(): return {}
		"has_ally":
			if allies.is_empty(): return {}
		"ally_dead":
			if not ai.ally_dead: return {}
		"three_attacks":
			if ai.attacks < 3: return {}
	var action: Dictionary = models[u.model].actions[rule.action]
	if action.has("erase") and ai.erased.size() >= models[u.model].capacity: return {}
	if not Abbey.available(u,units,models,action): return {}
	var target: String = u.id if action.target == "self" else S.PLAYER
	if action.target == "ally":
		var best := {}
		for other in allies:
			var maximum: int = models[other.model].max_hp
			if other.hp*100 >= maximum*rule.get("below",101):
				continue
			if rule.has("requires") and not other.statuses.has(rule.requires):
				continue
			if best.is_empty() or other.hp*models[best.model].max_hp < best.hp*maximum:
				best = other
		if best.is_empty():
			return {}
		target = best.id
	return {"intent":rule.action,"target":target,"weight":rule.get("weight",1)}

static func announce(u: Dictionary, units: Array, models: Dictionary) -> void:
	Cycles.announce(u)
	Finals.announce(u)
	if u.model == "drowned_bell": u.ai.knocks = 0
	threshold(u)
	var ai: Dictionary = u.ai
	if ai.pending:
		return
	var phase: Dictionary = models[u.model].phases[ai.phase-1]
	var chosen := {}
	if u.action < phase.get("script",[]).size():
		chosen = candidate({"action":phase.script[u.action]},u,units,models)
	if u.action == 0 and phase.has("opening"):
		chosen = candidate({"action":phase.opening},u,units,models)
	for rule in phase.get("priority",[]):
		if not chosen.is_empty(): break
		chosen = candidate(rule,u,units,models)
	if chosen.is_empty() and phase.has("cycle"):
		var action := Abbey.cycle_action(u,phase.cycle)
		if action == "mimic": action = ai.mimic
		chosen = candidate({"action":action},u,units,models)
	if chosen.is_empty():
		var options := []
		for rule in phase.get("weighted",[]):
			var option := candidate(rule,u,units,models)
			if not option.is_empty():
				options.append(option)
		var rng := RandomNumberGenerator.new()
		rng.state = ai.rng.to_int()
		chosen = E.weighted(options,rng)
		ai.rng = str(rng.state)
		if chosen.is_empty():
			chosen = candidate({"action":phase.fallback},u,units,models)
	ai.intent = chosen.intent
	ai.target = chosen.target
	ai.attacks = 0
	ai.ally_dead = false

# Même résolution sur les copies de prévision et les instances réelles.
static func resolve(u: Dictionary, units: Array, models: Dictionary) -> Dictionary:
	var ai: Dictionary = u.ai
	var plan: Dictionary = models[u.model].actions[ai.intent].duplicate(true)
	plan.target = ai.target
	if E.bestiary.models.has(u.model): Cycles.resolve(u, models[u.model], plan)
	for key in ai.cooldowns.keys():
		ai.cooldowns[key] -= 1
		if ai.cooldowns[key] == 0:
			ai.cooldowns.erase(key)
	if plan.has("cooldown"):
		ai.cooldowns[ai.intent] = plan.cooldown
	if E.choir.models.has(u.model): plan.intent = ai.intent
	if E.events.models.has(u.model): Events.resolve(u,plan)
	if plan.has("guilt"): ai.accusations += 1
	if plan.has("support"):
		Abbey.support(u,units,models,plan)
	elif plan.has("heal") or plan.has("remove"):
		plan.failed = true
		for other in units:
			if other.id == ai.target and other.hp > 0:
				plan.failed = false
				if plan.has("heal"):
					other.hp = mini(models[other.model].max_hp,other.hp+plan.heal)
				else:
					other.statuses.erase(plan.remove)
				break
	for step in plan.get("effects",[]):
		if step.has("release"):
			ai.released += step.release
		elif step.has("status"):
			S.apply(u.statuses,step.status,step.amount,S.ENEMY)
		elif step.has("block"):
			u.block += step.block
		elif step.has("phase"):
			if E.choir.models.has(u.model) or E.events.models.has(u.model): ai.phase_start = u.action + 1
			ai.phase = step.phase
			ai.pending = false
			ai.cursor = 0
	if E.finals.models.has(u.model): Finals.resolve(u,units,plan,models[u.model])
	return plan
