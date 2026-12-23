extends RefCounted

const S = preload("res://src/statuses.gd")
const ABBOT = "faceless_abbot"
const WIDOW = "candle_widow"

static func initialize(u: Dictionary) -> void:
	match u.model:
		ABBOT:
			u.ai.erased = []
			u.ai.progress = 0
			u.ai.returned = 0
			u.ai.parasites = 0
		WIDOW:
			u.ai.destroyed = 0
			u.ai.pending_rage = 0

static func announce(u: Dictionary) -> void:
	if u.model == ABBOT:
		u.ai.returned = 0
	if u.model == WIDOW and u.ai.pending_rage > 0:
		S.apply(u.statuses,"rage",u.ai.pending_rage,S.ENEMY)
		u.ai.pending_rage = 0

# Après une attaque de zone, comparer les survivants une seule fois. L'absorption
# en phase 2 et l'extinction après victoire ne comptent jamais comme destructions.
static func count_losses(units: Array, model: Dictionary) -> void:
	var widow: Dictionary = units.front()
	if widow.hp <= 0 or widow.ai.phase != 1: return
	var ai: Dictionary = widow.ai
	var destroyed := units.size() - 1 - units.filter(func(u): return u.hp > 0 and u.id != widow.id).size()
	ai.pending_rage += destroyed - ai.destroyed
	ai.destroyed = destroyed
	if widow.hp <= model.transition.hp or (destroyed > 0 and destroyed == units.size()-1):
		ai.intent = model.transition.action
		ai.target = widow.id
		ai.pending = true

# Même groupe et mêmes effets pour la copie d'aperçu et l'action réelle.
static func resolve(u: Dictionary, actors: Array, plan: Dictionary, model: Dictionary) -> void:
	plan.intent = u.ai.intent
	# Le registre contient encore les seules cartes non restituées. Les vider
	# plus tard dans BossRegister donne le même montant au survol et en jeu.
	if u.model == ABBOT and plan.has("block_per_erased"):
		plan.block = plan.block_per_erased * u.ai.erased.size()
	if u.model == ABBOT and plan.has("oblivion"):
		u.ai.parasites += 1
	if not plan.has("heal_per_candle"): return
	plan.absorb = []
	for candle in actors:
		if candle.summoned_by != u.id or candle.hp <= 0: continue
		plan.absorb.append(candle.id)
		candle.hp = 0
		candle.statuses.clear()
		candle.erase("support_block")
	plan.heal = mini(model.max_hp-u.hp,plan.absorb.size()*plan.heal_per_candle)
	u.hp += plan.heal

static func valid(state: Dictionary, models: Dictionary) -> bool:
	var boss: Dictionary = state.units.front()
	if state.initial != [boss.model] or not boss.summoned_by.is_empty() or boss.hp == 0: return false
	if state.serial != state.units.size() or boss.id != "foe_1": return false
	var acted: bool = state.phase and boss.id not in state.pending
	var model: Dictionary = models[boss.model]
	var ai: Dictionary = boss.ai
	if ai.cursor != 0 or not ai.cooldowns.is_empty(): return false
	if ai.phase == 1 and boss.hp <= model.transition.hp and not ai.pending: return false
	if ai.intent == model.transition.action:
		if not ai.pending and not (acted and ai.phase == 2): return false
	else:
		var stage: Dictionary = model.phases[ai.phase-1]
		var index := int(boss.action)-int(acted)
		if index < 0: return false
		if index < stage.get("script",[]).size():
			if ai.intent != stage.script[index]: return false
		elif not stage.weighted.any(func(row): return row.action == ai.intent):
			return false
	if boss.model == WIDOW:
		return _valid_widow(state,boss,model,models,acted)
	if boss.model != ABBOT or state.units.size() != 1: return false
	if not ai.get("erased") is Array or ai.erased.size() > model.capacity: return false
	for id in ai.erased:
		if not id is int or id < 0 or ai.erased.count(id) != 1: return false
	if not ai.get("progress") is int or ai.progress < 0 or ai.progress >= model.return_every: return false
	if ai.progress > model.max_hp - boss.hp or (ai.erased.is_empty() and ai.progress != 0): return false
	if not ai.get("returned") is int or ai.returned not in range(model.capacity+1): return false
	if ai.returned > 0 and not state.phase: return false
	if not ai.get("parasites") is int or ai.parasites < 0 or ai.parasites > boss.action: return false
	if ai.phase == 1:
		if not acted and ai.intent == "erase" and ai.erased.size() >= model.capacity: return false
		return ai.parasites == 0 and ai.pending == (boss.hp <= model.transition.hp)
	return ai.erased.is_empty() and boss.hp <= model.transition.hp and boss.statuses.get("rage",{}).get("value") == 2

static func _valid_widow(state: Dictionary, boss: Dictionary, model: Dictionary, models: Dictionary, acted: bool) -> bool:
	var ai: Dictionary = boss.ai
	if not ai.get("destroyed") is int or ai.destroyed not in range(4): return false
	if not ai.get("pending_rage") is int or ai.pending_rage not in range(ai.destroyed+1): return false
	if boss.statuses.get("rage",{}).get("value",0) + ai.pending_rage != ai.destroyed: return false
	# Un seuil franchi avant le premier geste peut supprimer l'invocation.
	if state.units.size() == 1:
		if ai.destroyed != 0: return false
		if ai.phase == 2: return boss.hp <= model.transition.hp
		return boss.action == 0 and ai.pending == (boss.hp <= model.transition.hp) and not acted
	var expected: Array = model.actions.light.summon
	if state.units.size() != expected.size()+1 or boss.action < 1: return false
	var deaths := 0
	var waiting := false
	for i in expected.size():
		var candle: Dictionary = state.units[i+1]
		if candle.model != expected[i] or candle.summoned_by != boss.id or candle.id != "foe_%d" % (i+2): return false
		if candle.ai.intent != models[candle.model].phases[0].cycle[0] or candle.ai.cursor != 0: return false
		if candle.hp == 0:
			deaths += 1
			continue
		if ai.phase == 2: return false
		var waits: bool = candle.id in state.pending
		if waiting and not waits: return false
		waiting = waits
		if state.phase and (not acted or boss.action == 1) and waits != (not acted): return false
		if candle.action != boss.action-1-int(acted and waits): return false
	if ai.phase == 1:
		if ai.destroyed != deaths or (deaths == expected.size() and not ai.pending): return false
		# Le soin de la Mère ne peut annuler un seuil déjà franchi.
		if ai.pending and deaths < expected.size() and boss.hp > model.transition.hp + models.candle_mother.actions.mend.heal:
			return false
	elif ai.destroyed < expected.size():
		var absorbed_heal: int = (expected.size()-ai.destroyed)*model.actions.last_grief.heal_per_candle
		if boss.hp > model.transition.hp + models.candle_mother.actions.mend.heal + absorbed_heal: return false
	return true
