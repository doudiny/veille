extends RefCounted

# Utilisé uniquement par les simulations. Les méthodes de choix ne modifient pas
# l'aventure. decide() valide exactement une action avec le moteur de combat.
const MapProjection = preload("res://src/abbey_projection.gd")
const Rewards = preload("res://src/behavior_rewards.gd")
const Tactics = preload("res://src/behavior_combat.gd")
const PROFILES = ["beginner", "intermediate", "experienced"]
const SALT := 0x50494C4F545F5631
const TRAVEL_TIE_SALT := 0x524F5554455F5631

# Les trois arbitrages ont des flux indépendants du risque et du jeu.
const PAIR_CHANCES := [25,60,90]
const CHILD_TRIAL := [15,35,65]
const INTERRUPTION_TRIAL := 50

var modern := false
var profile: String
var capture := false
var last := {}
var trace := []
var _seed: int
var _step := 0

func _init(selected: String, policy_seed: int, use_new_rules := false) -> void:
	assert(selected in PROFILES)
	profile = selected
	_seed = policy_seed
	modern = use_new_rules

# Le hasard du pilote dépend uniquement de sa propre graine et du numéro
# de la décision validée. Relire un plan ne consomme aucun tirage.
func _roll() -> int:
	var rng := RandomNumberGenerator.new()
	rng.seed = _seed ^ SALT ^ (_step * 0x1F123BB5)
	return rng.randi_range(0, 99)

func snapshot() -> Dictionary:
	var state := {"profile":profile, "seed":str(_seed), "step":_step}
	if modern: state.modern = true
	return state

func restore(state: Dictionary) -> bool:
	if state.get("profile") not in PROFILES or not state.get("step") is int or state.step < 0:
		return false
	if not state.get("seed") is String or str(state.seed.to_int()) != state.seed:
		return false
	if not state.get("modern",false) is bool: return false
	modern = state.get("modern",false)
	profile = state.profile
	_seed = state.seed.to_int()
	_step = state.step
	last = {}
	trace.clear()
	return true

func _record(action: Dictionary) -> void:
	_step += 1
	action.step = _step
	last = action
	if capture:
		trace.append(action)

func destination(j) -> String:
	# Limiter le regard à la projection publique, sans lire la rencontre,
	# l'identité de l'élite, le contenu de la scène ou les salles sous la brume.
	var view := MapProjection.snapshot(j.state)
	var nodes := {}
	for node in view.nodes:
		if node.state in ["available","visible"]:
			nodes[node.id] = node.icon
	var injury: int = j.state.max_hp - j.state.hp
	var critical: bool = j.state.hp * 2 < j.state.max_hp
	var tempted: bool = _roll() < [46, 28, 12][PROFILES.find(profile)]
	var scores := {
		"rest":mini(26, injury), "shrine":maxi(8, mini(injury, 15)),
		"shop":mini(32, injury) - 4 if j.state.gold >= 6 else 0,
		"combat":2 if critical else 7, "elite":-2 if critical else 3,
		"event":8, "secret":10, "boss":1
	}
	if tempted and (not critical or profile != "experienced"):
		scores.elite = 16
		scores.combat += 4
	var finalists := {}
	var value := -100
	for node in view.nodes:
		if node.state != "available": continue
		var score: int = scores.get(node.icon, 0)
		var recovery := false
		if profile != "beginner" and node.icon in ["combat","elite"]:
			for edge in view.edges:
				if edge.from == node.id and nodes.get(edge.to) in ["shrine","rest","shop"]:
					recovery = true
					score += 4
					break
		if score < value: continue
		if score > value:
			finalists.clear()
			value = score
		var reason := ""
		var risk: bool = node.icon == "elite" or (node.icon == "combat" and critical)
		match node.icon:
			"elite": reason = "Tenter un gain d’or supérieur malgré le danger."
			"combat": reason = "Combattre avant un service visible." if recovery else "Chercher une récompense de combat."
			"shop","rest","shrine": reason = "Se soigner ou préserver ses ressources."
			"boss": reason = "Rejoindre la finale."
			_: reason = "Explorer une occasion sur le trajet."
		finalists[node.id] = {"reason":reason, "risk":risk}
	# À score égal, départager les seules meilleures sorties sur un flux
	# propre au rang de carte. La tentation et les tirages du jeu restent intacts.
	var ids := finalists.keys()
	if ids.is_empty(): return ""
	ids.sort()
	var index := 0
	if ids.size() > 1:
		var tie := RandomNumberGenerator.new()
		tie.seed = _seed ^ TRAVEL_TIE_SALT ^ (int(view.step) * 0x45D9F3B)
		index = tie.randi_range(0, ids.size() - 1)
	var best: String = ids[index]
	var selected: Dictionary = finalists[best]
	_record({"kind":"travel", "choice":best, "reason":selected.reason, "risk":selected.risk,
		"context":{"hp":j.state.hp, "gold":j.state.gold, "icon":nodes.get(best, ""), "rank":view.step + 1}})
	return best

func scene_choice(j) -> int:
	var missing: int = j.state.max_hp - j.state.hp
	var roll := _roll()
	var frugal: bool = roll < 25 and missing * 2 < j.state.max_hp
	var best := -1
	var value := -100
	var risk := false
	var reason := ""
	for i in j.visit.options.size():
		var item: Dictionary = j.visit.options[i]
		var price: int = item.get("price", 0)
		if price > j.state.gold: continue
		var heal := mini(missing, item.get("heal", 0))
		var score: int = heal * 2 + item.get("gold", 0) - price * (3 if frugal else 1)
		var wager := false
		var why := "Préserver son or." if price == 0 else "Acheter un soin utile."
		if heal > 0 and price == 0: why = "Récupérer des PV."
		if item.has("gold"): why = "Constituer une réserve d’or."
		if item.has("action"):
			# Seules les options visibles sont consultées. Les deux D6 restent secrets.
			match item.action:
				"inspect","confess":
					score = 18
					why = "Essayer le rituel." if item.action == "inspect" else "Tenter de purifier le deck."
				"offer":
					score = 12
					why = "Préserver sa vie avant le boss."
				"listen","snuff":
					wager = true
					score = 20 if roll < 25 or missing * 2 < j.state.max_hp else -1
					why = "Risquer le combat pour son butin."
		elif item.has("test"):
			# Le seuil et le Charisme sont publics. Le jet préparé reste inconnu.
			wager = true
			score = 9 if j.run.hero.stats.charisma + 3 >= item.test or roll < 24 else 2
			why = "Tenter la négociation."
		elif item.has("curse"):
			wager = true
			score -= 16 if roll < [44, 20, 8][PROFILES.find(profile)] else 36
			why = "Accepter une malédiction pour financer de futurs achats."
		elif j.room.get("scene") == "well":
			score = int(i == roll % j.visit.options.size())
			why = "Explorer un choix narratif sans connaître sa conséquence."
		if score > value:
			best = i
			value = score
			risk = wager or (item.has("gold") and missing * 3 > j.state.max_hp)
			reason = why
	_record({"kind":"scene", "choice":best, "reason":reason, "risk":risk,
		"context":{"hp":j.state.hp, "gold":j.state.gold, "missing":missing}})
	return best

func reward(j) -> String:
	var action := Rewards.select_offer(j, profile, _roll())
	_record(action)
	return action.choice

# La stratégie de ciblage reste fixe pendant le combat. Un aperçu répété
# n'offre pas une nouvelle chance de repérer la même paire ou interruption.
func _chance(encounter: String, purpose: String, turn: int) -> int:
	return hash([_seed,encounter,purpose,turn]) % 100

func options(f) -> Dictionary:
	if not modern: return {}
	var index := PROFILES.find(profile)
	var code: String = f.formation.encounter
	var priority := ""
	var route := _chance(code,"target",0)
	match code:
		"candle_widow":
			if route < CHILD_TRIAL[index]: priority = "child"
		"twins":
			if profile == "intermediate" and route < 50: priority = "eraser"
		"matron":
			if profile == "intermediate":
				priority = "pit_hound" if route < 50 else "one" if route < 85 else "matron"
	return {"priority":priority, "pair":_chance(code,"pair",f.turn) < PAIR_CHANCES[index],
		"interrupt":profile == "intermediate" and _chance(code,"interrupt",f.turn) < INTERRUPTION_TRIAL}

func plan(f) -> Dictionary:
	var action := Tactics.select_action(f, profile, _roll(), options(f))
	action.step = _step + 1
	return action

func decide(f) -> bool:
	var action := plan(f)
	var ok := false
	match action.kind:
		"enemy": ok = f.advance_enemy()
		"pass": ok = f.end_turn()
		"search": ok = f.fouille()
		"play": ok = f.play(action.context.card, action.context.target)
		"target": ok = f.choose_target(action.choice)
		"choice":
			if f.choice.is_empty(): ok = f.choose_card(action.choice)
			else: ok = f.choose_rogue(action.choice)
	if ok:
		_record(action)
	return ok
