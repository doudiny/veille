extends RefCounted

const S = preload("res://src/statuses.gd")
const CLASSES = ["warrior", "mage", "rogue"]

# Chaque option appartient au combat en cours. La galerie démarre sans bonus.
static func initialize(u: Dictionary) -> void:
	match u.model:
		"drowned_bell":
			u.ai.merge({"knocks":0, "heard":false, "listen_at":0, "known_secret":false, "refluxes":0})
		"faceless_brother":
			u.ai.merge({"reduced_theft":false, "mimic":"warrior", "stolen_gold":0, "accusations":0, "phase_start":0})
		"last_faithful":
			u.ai.merge({"extra_energy":false, "phase_start":0})

static func configure(u: Dictionary, options: Dictionary, hero: String) -> int:
	match u.model:
		"drowned_bell":
			u.ai.known_secret = options.get("known_secret",false)
		"faceless_brother":
			u.ai.mimic = hero
			u.ai.reduced_theft = options.get("reduced_theft",false)
		"last_faithful":
			var previous: bool = u.ai.extra_energy
			u.ai.extra_energy = options.get("extra_energy",false)
			return int(u.ai.extra_energy) - int(previous)
	return 0

static func knock(u: Dictionary, model: Dictionary) -> void:
	var ai: Dictionary = u.ai
	if ai.heard or ai.knocks >= 4: return
	ai.knocks += 1
	if ai.knocks == 3:
		ai.intent = "listen"
		ai.target = u.id
	elif ai.knocks == 4:
		# Le curseur a déjà avancé à l’annonce. Le restaurer coûterait un tour.
		ai.intent = model.phases[0].cycle[ai.cursor - 1]
		ai.target = u.id if model.actions[ai.intent].target == "self" else S.PLAYER

# Sur une projection, u et plan sont des copies. Les seuls changements durables
# arrivent quand le moteur consomme effectivement l’action annoncée.
static func resolve(u: Dictionary, plan: Dictionary) -> void:
	var ai: Dictionary = u.ai
	plan.intent = ai.intent
	match ai.intent:
		"listen":
			ai.heard = true
			ai.listen_at = u.action + 1
		"reflux":
			plan.rage = plan.first_rage if ai.refluxes == 0 else plan.later_rage
			ai.refluxes += 1
		"confess":
			if ai.reduced_theft: plan.steal = plan.reduced
		"absolve":
			for key in u.statuses.keys():
				if S.catalog()[key].kind == "negative": u.statuses.erase(key)

static func gold_taken(plan: Dictionary, loss: int, gold: int) -> int:
	return mini(plan.steal_gold, gold) if loss > 0 else 0

# Vérification y compris durant la sauvegarde intermédiaire entre l’action
# ennemie et le renouvellement de la main. Le décompte suit les actions jouées.
static func valid_bell(u: Dictionary, model: Dictionary, acted: bool) -> bool:
	var ai: Dictionary = u.ai
	if not ai.get("known_secret") is bool or not ai.get("heard") is bool: return false
	if not ai.get("knocks") is int or ai.knocks < 0 or ai.knocks > 4: return false
	if not ai.get("listen_at") is int or ai.listen_at < 0 or ai.listen_at > u.action: return false
	if ai.heard != (ai.listen_at > 0) or (acted and u.action == 0): return false
	var cycle: Array = model.phases[0].cycle
	if ai.cursor != (u.action + int(not acted)) % cycle.size(): return false
	if ai.heard:
		var just_heard: bool = acted and ai.listen_at == u.action
		if ai.knocks != (3 if just_heard else 0): return false
	elif acted and ai.knocks == 3:
		return false
	var expected: String = "listen" if ai.knocks == 3 else cycle[ai.cursor - 1]
	if ai.intent != expected: return false
	@warning_ignore("integer_division")
	var refluxes: int = u.action / cycle.size()
	if ai.heard and cycle[(ai.listen_at - 1) % cycle.size()] == "reflux": refluxes -= 1
	if not ai.get("refluxes") is int or ai.refluxes != refluxes: return false
	var reflux: Dictionary = model.actions.reflux
	var rage: int = 0 if refluxes == 0 else reflux.first_rage + (refluxes - 1) * reflux.later_rage
	return u.statuses.get("rage",{}).get("value",0) == rage

static func valid_brother(u: Dictionary, model: Dictionary, acted: bool) -> bool:
	var ai: Dictionary = u.ai
	if not ai.get("reduced_theft") is bool or ai.get("mimic") not in CLASSES: return false
	if not ai.get("held") is int or ai.held < 0 or ai.held > 1: return false
	if not ai.get("stolen_gold") is int or ai.stolen_gold < 0: return false
	if not ai.get("phase_start") is int or ai.phase_start < 0 or ai.phase_start > u.action: return false
	if (ai.phase == 1) != (ai.phase_start == 0) or (acted and u.action == 0): return false
	if (ai.phase == 2 or ai.pending) != (u.hp <= model.transition.hp): return false
	var before: int = u.action if ai.phase == 1 else ai.phase_start - 1
	@warning_ignore("integer_division")
	var accusations: int = before / model.phases[0].cycle.size()
	if not ai.get("accusations") is int or ai.accusations != accusations: return false
	if before == 0 and ai.held != 0: return false
	var attacks := 0
	if ai.phase == 2 and ai.mimic == "rogue":
		@warning_ignore("integer_division")
		attacks = (u.action - ai.phase_start + 1) / 2
	if ai.stolen_gold > attacks * model.actions.rogue.steal_gold: return false
	if ai.pending: return true
	var phase: Dictionary = model.phases[ai.phase - 1]
	var index: int = u.action - ai.phase_start - int(acted)
	if ai.phase == 1: index -= 1 # L’ouverture précède le cycle.
	if index < 0:
		return ai.cursor == 0 and ai.intent == (phase.opening if ai.phase == 1 else model.transition.action)
	var key: String = phase.cycle[index % phase.cycle.size()]
	return ai.cursor == (index + 1) % phase.cycle.size() and ai.intent == (ai.mimic if key == "mimic" else key)
