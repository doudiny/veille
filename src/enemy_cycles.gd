extends RefCounted

const S = preload("res://src/statuses.gd")

# Les compteurs sont attachés à l'apparition, jamais au modèle partagé.
static func initialize(u: Dictionary) -> void:
	match u.model:
		"pit_hound": u.ai.deferred_rage = 0
		"executioner": u.ai.execution_damage = 0
		"great_ringer":
			u.ai.charges = 0
			u.ai.played = false
			u.ai.phase_start = 0

static func announce(u: Dictionary) -> void:
	match u.model:
		"pit_hound": u.ai.deferred_rage = 0
		"executioner": u.ai.execution_damage = 0
		"great_ringer": u.ai.played = false

static func card_played(u: Dictionary, model: Dictionary) -> void:
	if u.model == "great_ringer":
		u.ai.played = true
		u.ai.charges = mini(u.ai.charges + 1, model.max_charges)

static func wounded(u: Dictionary, model: Dictionary, player_loss: int) -> void:
	if u.model == "executioner" and u.ai.intent in ["execute","stagger"]:
		u.ai.execution_damage += player_loss
		if u.ai.execution_damage >= model.interrupt:
			u.ai.intent = "stagger"
			u.ai.target = u.id

static func died(u: Dictionary, model: Dictionary, actors: Array) -> void:
	if u.model != "pit_hound": return
	for other in actors:
		if other.model == u.model and other.id != u.id and other.hp > 0:
			S.apply(other.statuses, "rage", model.pack_rage, S.ENEMY)
			other.ai.deferred_rage += model.pack_rage

# La meute gagne sa Rage dès la mort. Le coup déjà annoncé reste inchangé.
static func attacker(u: Dictionary) -> Dictionary:
	if u.model != "pit_hound" or u.ai.deferred_rage == 0: return u.statuses
	var current: Dictionary = u.statuses.duplicate(true)
	current.rage.value -= u.ai.deferred_rage
	return current

# L'appelant applique la perte de PV par la voie commune de règlement des morts.
static func end_player(u: Dictionary, model: Dictionary, energy: int) -> int:
	if u.model == "great_ringer" and not u.ai.played:
		u.ai.charges = 0
	if u.model == "prior" and energy > 0:
		return mini(u.hp, model.unused_energy_loss)
	return 0

static func resolve(u: Dictionary, model: Dictionary, plan: Dictionary) -> void:
	plan.intent = u.ai.intent
	if u.model == "executioner":
		plan.execution_damage = u.ai.execution_damage
	if u.model != "great_ringer": return
	plan.charges = u.ai.charges
	if plan.get("bell", false):
		plan.damage += model.per_charge * u.ai.charges
		u.ai.charges = 0
	elif plan.has("effects"):
		u.ai.charges = 0
		u.ai.phase_start = u.action + 1

static func next_bell(u: Dictionary, model: Dictionary, player: Dictionary, acted: bool) -> Dictionary:
	var ai: Dictionary = u.ai
	var phases: Array = model.phases
	var cycle: Array = phases[1 if ai.pending else ai.phase - 1].cycle
	var cursor: int = 0 if ai.pending else ai.cursor
	# Le curseur désigne l'action suivante. Simuler aussi l'action annoncée,
	# sauf si elle est déjà jouée ou remplacée par la transition hors cycle.
	if not acted and not ai.pending:
		cursor = (cursor + cycle.size() - 1) % cycle.size()
	var charges: int = 0 if ai.pending else ai.charges
	var statuses: Dictionary = u.statuses.duplicate(true)
	var recipient := player.duplicate(true)
	if acted: S.expire(recipient, "after_poison")
	if ai.pending:
		S.expire(statuses, "action_end")
		S.expire(recipient, "after_poison")
		for step in model.actions[model.transition.action].effects:
			if step.has("status"): S.apply(statuses, step.status, step.amount, S.ENEMY)
	for i in cycle.size():
		var id: String = cycle[(cursor + i) % cycle.size()]
		var action: Dictionary = model.actions[id]
		if action.get("bell", false):
			var amount: int = action.damage + charges * model.per_charge
			return {"name":action.name, "intent":id, "base":action.damage, "charges":charges,
				"damage":S.damage(amount, S.ATTACK, statuses, recipient)}
		# Les statuts brefs cessent à leur échéance avant un Glas ultérieur.
		S.expire(statuses, "action_end")
		S.expire(recipient, "after_poison")
	return {}

# Contrôles supplémentaires aux frontières de sauvegarde, y compris entre deux acteurs.
static func valid(u: Dictionary, model: Dictionary, acted: bool) -> bool:
	var ai: Dictionary = u.ai
	var phase_start := 0
	match u.model:
		"pit_hound":
			if not ai.get("deferred_rage") is int or ai.deferred_rage < 0 or ai.deferred_rage > u.statuses.get("rage",{}).get("value",0):
				return false
		"executioner":
			if not ai.get("execution_damage") is int or ai.execution_damage < 0 or ai.execution_damage > model.max_hp - u.hp:
				return false
			if (ai.intent == "stagger") != (ai.execution_damage >= model.interrupt): return false
			if ai.execution_damage > 0 and ai.intent not in ["execute","stagger"]: return false
		"great_ringer":
			if not ai.get("charges") is int or ai.charges < 0 or ai.charges > model.max_charges: return false
			if not ai.get("played") is bool or not ai.get("phase_start") is int: return false
			phase_start = ai.phase_start
			if phase_start < 0 or phase_start > u.action or (phase_start == 0) != (ai.phase == 1): return false
			if u.hp > 0 and ai.phase == 1 and ai.pending != (u.hp <= model.transition.hp): return false
			if ai.phase == 2 and (u.hp > model.transition.hp or not u.statuses.has("rage")): return false
			if acted and (model.actions[ai.intent].get("bell", false) or ai.phase == 2 and ai.intent == "cracked") and ai.charges != 0:
				return false
			if ai.intent == "cracked":
				return ai.pending or (acted and ai.phase == 2 and ai.cursor == 0 and phase_start == u.action)
	var cycle: Array = model.phases[ai.phase - 1].cycle
	var index: int = u.action - phase_start - int(acted)
	# Une mort par poison peut précéder l'action de cette apparition.
	if u.hp > 0 and (index < 0 or ai.cursor != (index + 1) % cycle.size()): return false
	var expected: String = cycle[(ai.cursor + cycle.size() - 1) % cycle.size()]
	return ai.intent == expected or (expected == "execute" and ai.intent == "stagger")
