extends RefCounted

const S = preload("res://src/statuses.gd")
const Relics = preload("res://src/event_relics.gd")
const Data = preload("res://data/duel.gd")
const LIMIT := 5
# Les variantes sont réservées au laboratoire. Le Guetteur conserve son cycle.
const Behavior = preload("res://src/enemy_behavior.gd")
const Encounters = Behavior.E
const Cycles = Behavior.Cycles
const Abbey = Behavior.Abbey
const Events = Behavior.Events
const Finals = Behavior.Finals
const Theft = preload("res://src/enemy_theft.gd")
const Register = preload("res://src/boss_register.gd")
signal bodies_released(actor: String, count: int)
var encounter := ""
var combat_seed := 0
static var MODELS := Encounters.models.merged({
	"watcher": Data.WATCHER,
	"weakened": {"name":"Affaibli", "max_hp":18, "attacks":[4]},
	"helper": {"name":"Auxiliaire", "max_hp":15, "attacks":[3]},
	"mark": {"name":"Marqueur", "max_hp":12, "attacks":[{"status":"vulnerable", "duration":1}]},
	"guard": {"name":"Sentinelle", "max_hp":14, "attacks":[{"block":5},{"damage":4,"hits":3}]}
})
# La formation porte sa révision même hors carte, notamment à la reprise
# d'un essai du bestiaire ou d'une revanche. L'absence de clé reste historique.
static var _models_v8 := Encounters.balanced_models(MODELS)
var encounter_version := 7
var models: Dictionary = MODELS
var initial := []
var units := []
var serial := 0
var phase := false
var bound := false
var pending := []
var start_hp := 0
var random := RandomNumberGenerator.new()

static func models_for(version: int) -> Dictionary:
	return _models_v8 if version >= 8 else MODELS

func select_version(version: int) -> void:
	encounter_version = 8 if version >= 8 else 7
	models = models_for(encounter_version)

static func scenario(count: int) -> Array:
	match count:
		1: return ["watcher"]
		2: return ["weakened","watcher"]
		3: return ["weakened","watcher","helper"]
		4: return ["mark","watcher","guard","helper"]
		5: return ["weakened","mark","watcher","guard","weakened"]
	return []

func reset(starting_models: Array, seed_value: int) -> void:
	combat_seed = seed_value
	initial = starting_models.duplicate()
	units.clear()
	pending.clear()
	serial = 0
	phase = false
	bound = false
	start_hp = 0
	random.seed = seed_value ^ 0x544152474554
	for model in initial:
		spawn(model)
	announce()

func announce() -> void:
	for unit in units:
		if unit.hp > 0 and unit.has("ai"):
			Behavior.announce(unit,units,models)

func remember(event: String, actor := "") -> void:
	for unit in units:
		if unit.has("ai") and unit.hp > 0 and unit.id != actor:
			if event == "card":
				Cycles.card_played(unit, MODELS[unit.model])
			elif event == "attack":
				unit.ai.attacks += 1
			elif event == "death":
				unit.ai.ally_dead = true

func damaged(unit: Dictionary, player_loss := 0, wave := false) -> void:
	if unit.hp == 0:
		remember("death",unit.id)
		Cycles.died(unit, MODELS[unit.model], units)
		Abbey.died(unit, units, models)
		var bodies: int = MODELS[unit.model].get("bodies", 1)
		if unit.has("ai") and MODELS[unit.model].has("transition"):
			var carried := Behavior.carried(MODELS[unit.model])
			bodies += carried-unit.ai.released
			unit.ai.released = carried
			unit.ai.pending = false
		if not encounter.is_empty() and bodies > 0 and unit.summoned_by.is_empty():
			bodies_released.emit(unit.id,bodies)
	elif unit.has("ai"):
		Cycles.wounded(unit, MODELS[unit.model], player_loss)
		if not wave or unit.model != Finals.WIDOW: Behavior.threshold(unit)

func close_wave() -> void:
	if encounter == Finals.WIDOW: Finals.count_losses(units,MODELS[Finals.WIDOW])

func spawn(model: String, summoned_by := "") -> Dictionary:
	if not MODELS.has(model):
		return {}
	var slot := 0
	while slot < units.size() and units[slot].hp > 0:
		slot += 1
	if slot == LIMIT:
		return {}
	serial += 1
	var unit := {"id":"foe_%d" % serial, "slot":slot, "model":model,
		"hp":MODELS[model].max_hp, "block":0, "statuses":{}, "action":0, "summoned_by":summoned_by}
	if Encounters.models.has(model):
		Behavior.initialize(unit,combat_seed,encounter)
	if slot == units.size():
		units.append(unit)
	else:
		units[slot] = unit
	return unit

func find(id: String) -> Dictionary:
	for unit in units:
		if unit.id == id:
			return unit
	return {}

func living() -> Array:
	var ids := []
	for unit in units:
		if unit.hp > 0:
			ids.append(unit.id)
	return ids

func has_natural() -> bool:
	return units.any(func(u): return u.hp > 0 and u.summoned_by.is_empty())

func resolve(unit: Dictionary, player: Dictionary, actors: Array, projecting := false) -> Dictionary:
	var plan: Dictionary
	Abbey.renew_block(unit)
	if unit.has("ai"):
		var before: int = unit.ai.released
		plan = Behavior.resolve(unit,actors,models)
		if not projecting:
			# La file de la phase en cours reste figée avant l’invocation.
			for model in plan.get("summon",[]):
				var candle := spawn(model,unit.id)
				Behavior.announce(candle,units,models)
			for id in plan.get("absorb",[]): pending.erase(id)
		if not projecting and unit.ai.released > before:
			bodies_released.emit(unit.id,unit.ai.released-before)
	else:
		var cycle: Array = MODELS[unit.model].attacks
		var raw = cycle[unit.action % cycle.size()]
		plan = {"damage":raw} if raw is int else raw.duplicate()
	if not plan.has("support"):
		unit.block += plan.get("block",0)
		if plan.has("resistance"): S.apply(unit.statuses,"resistance",plan.resistance,S.ENEMY)
	if plan.has("damage"):
		plan.damage = S.damage(plan.damage, S.ATTACK, Cycles.attacker(unit), player)
		plan.hits = plan.get("hits",1)
	return plan

func next_bell(unit: Dictionary, player: Dictionary) -> Dictionary:
	if unit.get("model") != "great_ringer" or unit.hp <= 0: return {}
	return Cycles.next_bell(unit, MODELS[unit.model], player, phase and unit.id not in pending)

func holds_vulnerability() -> bool:
	for unit in units:
		if unit.hp > 0 and unit.has("ai") and MODELS[unit.model].actions[unit.ai.intent].get("hold", false):
			return true
	return false

# La prévision ne touche ni aux acteurs ni aux tirages du combat.
# ending simule la décision de finir maintenant, avec l'énergie encore disponible.
func intentions(player: Dictionary, armor: int, reserve: int, turn_state := {}, hp := 2147483647,
		energy := 0, ending := false, fight = null, oath := false) -> Dictionary:
	var effects := preload("res://src/combat_effects.gd").new({})
	effects.restore_turn(turn_state)
	var relic_state := preload("res://src/combat_relics.gd").new()
	var owned: Array = []
	if fight != null:
		owned = fight.relics
		relic_state.spent = fight.relic_state.spent.duplicate()
	var projected := player.duplicate(true)
	var plans := {}
	var actors := units.duplicate(true)
	var modifiers: Theft.Modifiers
	if fight != null and actors.any(func(u): return u.model in Abbey.THIEVES):
		modifiers = Theft.Modifiers.new()
		modifiers.restore(fight.modifiers.snapshot())
	for unit in actors:
		if unit.hp <= 0 or (phase and unit.id not in pending):
			continue
		if hp <= 0 or not actors.any(func(a): return a.hp > 0 and a.summoned_by.is_empty()):
			plans[unit.id] = {"cancelled":true}
			continue
		var end_loss := 0
		if ending and not phase:
			end_loss = Cycles.end_player(unit, MODELS[unit.model], energy)
			unit.hp -= end_loss
			if unit.hp == 0:
				_project_death(unit,actors,modifiers)
				plans[unit.id] = {"fatal":true,"end_loss":end_loss}
				continue
		var tick := S.tick(unit.statuses)
		var poison: int = tick.get("amount",0)
		var poison_loss := mini(unit.hp,maxi(0,poison-unit.block))
		unit.hp -= poison_loss
		unit.block = maxi(0,unit.block-poison)
		if unit.hp == 0:
			_project_death(unit,actors,modifiers)
			plans[unit.id] = {"fatal":true}
			if end_loss > 0: plans[unit.id].end_loss = end_loss
			continue
		if unit.has("ai"):
			Behavior.threshold(unit)
			if unit.model == Finals.ABBOT and poison_loss > 0:
				Register.restitutions(unit.ai,poison_loss,models[unit.model].return_every)
			elif unit.model == "name_devourer" and models[unit.model].get("active_only",false) \
					and modifiers != null and poison_loss > 0 and tick.source == S.PLAYER:
				# La restitution peut changer la caractéristique visée par le prochain vol.
				Theft.wounded(unit,models[unit.model],poison_loss,modifiers)
		S.expire(unit.statuses,"after_tick")
		S.expire(unit.statuses,"after_poison")
		var plan := resolve(unit,projected,actors,true)
		if plan.has("steal") and modifiers != null:
			var base: Dictionary = fight.base_stats(hp,modifiers.max_hp(fight._start.max_hp))
			Theft.take(unit,plan,modifiers,base)
			var capped := mini(hp,modifiers.max_hp(fight._start.max_hp))
			plan.hp_cap_loss = hp - capped
			hp = capped
		if end_loss > 0: plan.end_loss = end_loss
		if plan.has("self_loss"):
			unit.hp = maxi(0, unit.hp - plan.self_loss)
			if unit.hp == 0: plan.removed = true
		if plan.has("status"):
			S.apply(projected,plan.status,plan.duration,S.ENEMY)
		if plan.has("damage"):
			var total: int = plan.hits * plan.damage
			var absorbed := mini(total,armor)
			armor -= absorbed
			var temporary := mini(total-absorbed,reserve)
			reserve -= temporary
			plan.loss = total-absorbed-temporary
			if oath and plan.loss > 0:
				plan.oath = Relics.prevented(plan.damage, absorbed + temporary, plan.hits)
				plan.loss -= plan.oath
				oath = false
			hp -= plan.loss
			if plan.has("steal_gold") and fight != null:
				plan.steal_gold = Events.gold_taken(plan,plan.loss,fight.gold)
			if hp > 0:
				for hit in relic_state.respond(effects,owned,total,absorbed,plan.loss,unit.statuses):
					var blocked := mini(unit.block,hit.amount)
					unit.block -= blocked
					var lost := mini(unit.hp,hit.amount-blocked)
					unit.hp -= lost
					plan.returned = plan.get("returned",0) + lost
					if unit.hp == 0:
						plan.removed = true
						break
		if plan.get("suicide", false) and hp > 0:
			unit.hp = 0
			plan.removed = true
		if unit.hp == 0:
			_project_death(unit,actors,modifiers)
		elif modifiers != null and plan.get("restore",false):
			modifiers.release(unit.id)
		plans[unit.id] = plan
	return plans

static func _project_death(unit: Dictionary, actors: Array, modifiers: Theft.Modifiers) -> void:
	Cycles.died(unit, MODELS[unit.model], actors)
	Abbey.died(unit, actors, MODELS)
	if modifiers != null: modifiers.release(unit.id)

func snapshot() -> Dictionary:
	var state := {"initial":initial.duplicate(),"units":units.duplicate(true),"serial":serial,
		"phase":phase,"pending":pending.duplicate(),"start_hp":start_hp,"target_rng":str(random.state)}
	if bound: state.bound = true
	if not encounter.is_empty():
		state.encounter = encounter
	if encounter_version >= 8: state.encounter_version = encounter_version
	return state

func restore(state: Dictionary) -> void:
	select_version(state.get("encounter_version",7))
	encounter = state.get("encounter","")
	initial = state.initial.duplicate()
	units = state.units.duplicate(true)
	serial = state.serial
	phase = state.phase
	bound = state.get("bound", false)
	pending = state.pending.duplicate()
	start_hp = state.start_hp
	random.state = state.target_rng.to_int()

static func valid(state: Variant) -> bool:
	if not state is Dictionary or not state.get("initial") is Array or not state.get("units") is Array:
		return false
	if state.has("encounter_version") and (not state.encounter_version is int or state.encounter_version != 8 or not state.has("encounter")):
		return false
	var rules := models_for(state.get("encounter_version",7))
	if rules.is_empty(): return false
	if state.initial.is_empty() or state.initial.size() > state.units.size() or state.units.size() > LIMIT:
		return false
	for model in state.initial:
		if not model is String or not MODELS.has(model):
			return false
	if not state.get("serial") is int or state.serial < state.units.size() or not state.get("phase") is bool:
		return false
	if not state.get("start_hp") is int or not state.get("pending") is Array or not state.get("target_rng") is String:
		return false
	if state.phase and state.start_hp <= 0:
		return false
	if str(state.target_rng.to_int()) != state.target_rng or (not state.phase and not state.pending.is_empty()):
		return false
	var ids := []
	var natural := false
	for unit in state.units:
		if not unit is Dictionary or not unit.get("model") is String or not MODELS.has(unit.model):
			return false
		if unit.get("slot") != ids.size() or not unit.get("id") is String or unit.id in ids or not unit.get("summoned_by") is String:
			return false
		var number: int = unit.id.trim_prefix("foe_").to_int()
		if number < 1 or number > state.serial or unit.id != "foe_%d" % number:
			return false
		for field in ["hp","block","action"]:
			if not unit.get(field) is int or unit[field] < 0:
				return false
		if unit.hp > MODELS[unit.model].max_hp or not S.valid(unit.get("statuses")) or unit.statuses.get("contract",{}).get("value",0) > 2:
			return false
		ids.append(unit.id)
		natural = natural or (unit.hp > 0 and unit.summoned_by.is_empty())
	if state.has("encounter"):
		if not state.encounter is String or state.initial != Encounters.group(state.encounter).get("positions"):
			return false
		if state.encounter != Finals.WIDOW and state.units.map(func(u): return u.model) != state.initial:
			return false
	var binds := false
	for unit in state.units:
		if Encounters.models.has(unit.model):
			if not state.has("encounter") or not Behavior.valid(unit,ids):
				return false
			if Encounters.bestiary.models.has(unit.model):
				var acted: bool = state.phase and unit.id not in state.pending
				var model: Dictionary = MODELS[unit.model]
				if not unit.summoned_by.is_empty() or not Cycles.valid(unit, model, acted): return false
				if acted and unit.hp > 0 and model.actions[unit.ai.intent].get("bind", false):
					binds = true
			elif Encounters.events.models.has(unit.model):
				if not unit.summoned_by.is_empty(): return false
				var acted: bool = state.phase and unit.id not in state.pending
				var model: Dictionary = MODELS[unit.model]
				match unit.model:
					"drowned_bell":
						if not Events.valid_bell(unit,model,acted): return false
					"faceless_brother":
						if not Events.valid_brother(unit,model,acted): return false
					"last_faithful":
						if not unit.ai.get("extra_energy") is bool or not Abbey.valid(unit,model,state.units,acted): return false
						if not acted and unit.ai.intent == "prayer" and unit.hp == model.max_hp: return false
						if unit.ai.phase == 2 and not unit.statuses.has("rage"): return false
			elif Encounters.choir.models.has(unit.model):
				if not Abbey.valid(unit,rules[unit.model],state.units,state.phase and unit.id not in state.pending):
					return false
		elif unit.has("ai"):
			return false
		if not Abbey.valid_support(unit,state): return false
	if Encounters.finals.groups.has(state.get("encounter")) and not Finals.valid(state,rules): return false
	if not state.get("bound", false) is bool or state.get("bound", false) != binds: return false
	var previous := -1
	for id in state.pending:
		var slot := ids.find(id)
		if slot <= previous or state.units[slot].hp <= 0:
			return false
		previous = slot
	return natural
