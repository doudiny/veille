extends RefCounted

const S = preload("res://src/statuses.gd")
const THIEVES = ["blind_copyist","eraser","name_devourer","faceless_brother"]

static func initialize(u: Dictionary) -> void:
	if u.model in THIEVES: u.ai.held = 0
	if u.model == "name_devourer": u.ai.theft_loss = 0
	if u.model in ["headless_saint","matron","scribe","eraser"]: u.ai.phase_start = 0
	if u.model in ["confessor","scribe"]: u.ai.accusations = 0

# Un vol déjà actif ne se cumule pas. L'action indisponible ne coûte pas un tour.
static func cycle_action(u: Dictionary, cycle: Array) -> String:
	var ai: Dictionary = u.ai
	for i in cycle.size():
		var key: String = cycle[ai.cursor]
		ai.cursor = (ai.cursor + 1) % cycle.size()
		if u.model in ["blind_copyist","eraser"]:
			if ai.held > 0 and key in ["steal","strike_out"]: continue
			if ai.held == 0 and key == "tear": continue
		return key
	return ""

static func recipients(u: Dictionary, actors: Array, support: String) -> Array:
	return actors.filter(func(other):
		if other.hp <= 0: return false
		match support:
			"allies": return other.id != u.id
			"twins": return other.model in ["scribe","eraser"]
			"dogs": return other.model == "pit_hound"
			"widow": return other.id == u.summoned_by and other.model == "candle_widow"
		return false)

static func available(u: Dictionary, actors: Array, models: Dictionary, action: Dictionary) -> bool:
	if action.has("heal") and action.target == "self" and not action.has("support"):
		return u.hp < models[u.model].max_hp
	if not action.has("support"): return true
	var targets := recipients(u,actors,action.support)
	if action.has("heal") and action.support != "widow":
		return targets.any(func(t): return t.hp < models[t.model].max_hp)
	return not targets.is_empty()

# L'armure donnée à un allié qui doit encore agir survit au renouvellement
# de sa propre garde. Le poison peut déjà la consommer au début de son action.
static func renew_block(u: Dictionary) -> void:
	u.block = mini(u.block,u.get("support_block",0))
	u.erase("support_block")

static func support(u: Dictionary, actors: Array, models: Dictionary, plan: Dictionary) -> void:
	var targets := recipients(u,actors,plan.support)
	plan.targets = targets.map(func(t): return t.id)
	plan.failed = targets.is_empty()
	for t in targets:
		if plan.has("heal"):
			t.hp = mini(models[t.model].max_hp,t.hp + plan.heal)
		elif plan.has("block"):
			t.block += plan.block
			if t.slot > u.slot:
				t.support_block = t.get("support_block",0) + plan.block
		elif plan.has("rage"):
			S.apply(t.statuses,"rage",plan.rage,S.ENEMY)
			if u.model == "matron":
				t.ai.matron_rage = t.ai.get("matron_rage",0) + plan.rage

static func died(dead: Dictionary, actors: Array, models: Dictionary) -> void:
	if dead.model in THIEVES: dead.ai.held = 0
	if models[dead.model].get("active_only",false): dead.ai.theft_loss = 0
	dead.erase("support_block")
	for other in actors:
		if other.hp <= 0 or not other.has("ai"): continue
		if dead.model == "matron" and other.model == "pit_hound" and other.ai.has("matron_rage"):
			other.statuses.rage.value -= other.ai.matron_rage
			if other.statuses.rage.value == 0: other.statuses.erase("rage")
			other.ai.erase("matron_rage")
		if dead.model == "pit_hound" and other.model == "matron":
			S.apply(other.statuses,"rage",models.matron.grief_rage,S.ENEMY)
		var transition: Dictionary = models[other.model].get("transition",{})
		if other.ai.phase != 1 or not transition.get("alone",false): continue
		if actors.any(func(t): return t.id != other.id and t.hp > 0): continue
		other.ai.intent = transition.action
		other.ai.target = other.id
		other.ai.pending = true

static func valid_support(u: Dictionary, state: Dictionary) -> bool:
	if u.has("support_block"):
		if not state.phase or u.id not in state.pending or not u.support_block is int or u.support_block <= 0 or u.support_block > u.block:
			return false
		if not state.units.any(func(t): return t.slot < u.slot and t.model in ["matron","dissonant_cantor","scribe","candle_widow"]):
			return false
	if u.get("ai",{}).has("matron_rage"):
		if u.model != "pit_hound" or not state.initial.has("matron"): return false
		if not u.ai.matron_rage is int or u.ai.matron_rage <= 0 or u.ai.matron_rage + u.ai.deferred_rage > u.statuses.get("rage",{}).get("value",0):
			return false
	return true

static func valid(u: Dictionary, model: Dictionary, actors: Array, acted: bool) -> bool:
	var ai: Dictionary = u.ai
	if not u.summoned_by.is_empty(): return false
	if u.model in THIEVES:
		if not ai.get("held") is int or ai.held < 0 or ai.held > (2 if u.model == "name_devourer" else 1): return false
		if u.hp == 0 and ai.held != 0: return false
	if u.model == "name_devourer":
		if model.get("active_only",false) and ai.held == 0 and ai.get("theft_loss") != 0: return false
		if not ai.get("theft_loss") is int or ai.theft_loss < 0 or ai.theft_loss >= model.release_every or ai.theft_loss > model.max_hp-u.hp:
			return false
	if u.model in ["confessor","scribe"]:
		if not ai.get("accusations") is int or ai.accusations < 0 or ai.accusations > u.action: return false
	var start := 0
	if model.has("transition"):
		if not ai.get("phase_start") is int: return false
		start = ai.phase_start
		if start < 0 or start > u.action or (ai.phase == 1) != (start == 0): return false
		var alone := not actors.any(func(t): return t.id != u.id and t.hp > 0)
		var committed: bool = ai.pending or ai.phase == 2
		if u.hp > 0:
			if model.transition.has("alone"):
				if committed != alone: return false
			elif u.hp <= model.transition.hp:
				if not committed: return false
			# Un soin allié ne peut annuler un seuil franchi.
			elif committed and not actors.any(func(t): return t.model == "ash_sister" and t.action > 0):
				return false
		if ai.intent == model.transition.action:
			return u.hp == 0 or ai.pending or (acted and ai.phase == 2 and start == u.action and ai.cursor == 0)
	var phase: Dictionary = model.phases[ai.phase-1]
	if phase.has("cycle"):
		if phase.cycle[(ai.cursor+phase.cycle.size()-1) % phase.cycle.size()] != ai.intent: return false
		if u.hp > 0 and u.model not in ["blind_copyist","eraser"] and ai.cursor != (u.action-start+int(not acted)) % phase.cycle.size():
			return false
		return true
	if ai.intent == phase.get("opening") or ai.intent == phase.fallback: return true
	return phase.weighted.any(func(rule): return rule.action == ai.intent) or phase.get("priority",[]).any(func(rule): return rule.action == ai.intent)
