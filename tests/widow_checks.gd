extends RefCounted

const Q = preload("res://tests/bestiary_checks.gd")
const Choir = preload("res://tests/choir_checks.gd")
const C = Q.C
const S = Q.S
const Multi = Q.Multi
const KEY = "candle_widow"
const MODELS = ["candle_father","candle_mother","candle_child"]
const ACTORS = ["foe_1","foe_2","foe_3","foe_4"]

static func check(path: String) -> bool:
	assert(opening(path) and actions(path) and delayed_rage(path))
	for destroyed in 4: assert(grief(destroyed,path.path_join(str(destroyed))))
	assert(wave() and deaths(path.path_join("mort")))
	print("OK / Veuve · quatre intentions et reprises, Rage différée, quatre absorptions, zone et morts")
	return true

static func opening(path: String) -> bool:
	var f := Q.battle(KEY,16)
	var hp := f.hp
	var plan := Q.prediction(f)
	assert(f.living_targets() == ["foe_1"] and plan.intent == "light" and plan.summon == MODELS)
	assert(f.end_turn() and f.advance_enemy() and f.formation.pending.is_empty())
	assert(f.living_targets() == ACTORS and f.hp == hp)
	f = Multi.save(f,path.path_join("invoques"))
	assert(Multi.finish(f) and f.hp == hp and f.turn == 2)
	for i in 3:
		var u: Dictionary = f.formation.units[i+1]
		assert(u.model == MODELS[i] and u.hp == 14 and u.action == 0 and u.summoned_by == "foe_1")
	Choir.hit(f,0,10)
	var plans := f.intentions(true)
	assert(plans.keys() == ACTORS and plans.foe_1.intent == "embrace" and plans.foe_1.damage == 10)
	assert(plans.foe_2.intent == "shield" and plans.foe_2.block == 6 and plans.foe_2.targets == ["foe_1"])
	assert(plans.foe_3.intent == "mend" and plans.foe_3.heal == 4 and plans.foe_3.targets == ["foe_1"])
	assert(plans.foe_4.intent == "strike" and plans.foe_4.damage == 4)
	assert(f.end_turn() and f.formation.pending == ACTORS)
	var witness := Multi.save(f,path.path_join("ensemble"))
	assert(Multi.finish(witness))
	for i in 4:
		assert(f.advance_enemy() and f.formation.pending == ACTORS.slice(i+1))
		var mother: Dictionary = f.formation.units.front()
		assert(f.hp == hp-10-(4 if i == 3 else 0))
		assert(mother.block == (6 if i >= 1 else 0) and mother.hp == (139 if i >= 2 else 135))
		f = Multi.save(f,path.path_join("acteur_"+str(i)))
	assert(Multi.finish(f) and f.snapshot() == witness.snapshot() and f.metrics == witness.metrics)
	return true

static func actions(path: String) -> bool:
	var f := Q.battle(KEY,16)
	assert(Q.step(f) and Q.step(f))
	var seen := {}
	for turn in 64:
		var plan: Dictionary = f.intentions().foe_1
		assert(f.formation.serial == 4 and f.living_targets() == ACTORS)
		match plan.intent:
			"embrace": assert(plan.damage == 10 and plan.hits == 1)
			"tears": assert(plan.damage == 3 and plan.hits == 3)
			"protect": assert(plan.block == 6 and plan.targets == ACTORS.slice(1))
			"lament": assert(plan.block == 8 and plan.status == "weakness" and plan.duration == 1)
			_: return false
		f.block = 100
		assert(f.end_turn() and f.advance_enemy())
		if plan.intent == "protect" and not seen.has("protect"):
			f = Multi.save(f,path.path_join("abri"))
		assert(Multi.finish(f))
		var armor := 6 if plan.intent == "protect" else 0
		for unit in f.formation.units.slice(1): assert(unit.block == armor)
		seen[plan.intent] = true
		if seen.size() == 4: break
	assert(seen.size() == 4)
	f = Q.battle(KEY,16)
	# Passer le seuil avant l’invocation initiale supprime cette dernière.
	Choir.hit(f,0,85)
	assert(Q.prediction(f).intent == "last_grief" and Q.step(f))
	seen.clear()
	for turn in 64:
		assert(f.formation.serial == 1 and f.focus.ai.phase == 2 and f.enemy_hp == 60)
		var plan: Dictionary = f.intentions().foe_1
		match plan.intent:
			"howl": assert(plan.damage == 14)
			"hands": assert(plan.damage == 4 and plan.hits == 3)
			"ashes": assert(plan.damage == 8 and plan.block == 10)
			"despair": assert(plan.status == "vulnerable" and plan.duration == 1)
			_: return false
		seen[plan.intent] = true
		if seen.size() == 4: break
		f.block = 100
		assert(Q.step(f))
		f.player_statuses.clear()
	return seen.size() == 4

static func delayed_rage(path: String) -> bool:
	var f := Q.battle(KEY,16,0)
	var bodies := []
	f.formation.bodies_released.connect(func(actor,count): bodies.append([actor,count]))
	var wallet := f.gold
	assert(Q.step(f))
	var energy := f.energy
	var corpses: int = f.rogue.corpses
	S.apply(f.formation.units[1].statuses,"contract",2,S.PLAYER)
	Choir.hit(f,1,14)
	assert(f.gold == wallet and f.bounty_gold == 0 and f.energy == energy and f.rogue.corpses == corpses)
	assert(bodies.is_empty() and f.formation.units[0].ai.pending_rage == 1)
	assert(not f.formation.units[0].statuses.has("rage") and Q.prediction(f).damage == 10)
	f = Multi.save(f,path.path_join("attente"))
	var hp := f.hp
	assert(f.end_turn() and f.advance_enemy() and f.hp == hp-10)
	assert(Multi.finish(f) and f.hp == hp-14 and f.formation.units[0].block == 0)
	var widow: Dictionary = f.formation.units[0]
	assert(widow.ai.destroyed == 1 and widow.ai.pending_rage == 0 and widow.statuses.rage.value == 1)
	S.apply(f.formation.units[2].statuses,"poison",14,S.PLAYER)
	assert(f.intentions().foe_3.fatal and Q.step(f) and widow.statuses.rage.value == 2)
	assert(f.living_targets() == ["foe_1","foe_4"] and widow.ai.destroyed == 2)
	f = Multi.save(f,path.path_join("deux"))
	assert(f.formation.units[0].statuses.rage.value == 2)
	return true

static func grief(destroyed: int, path: String) -> bool:
	var f := Q.battle(KEY,16)
	assert(Q.step(f))
	var hp := f.hp
	var bodies := []
	f.formation.bodies_released.connect(func(actor,count): bodies.append([actor,count]))
	for i in destroyed: Choir.hit(f,i+1,14)
	var widow: Dictionary = f.formation.units[0]
	if destroyed < 3:
		Choir.hit(f,0,84)
		assert(widow.hp == 61 and not widow.ai.pending and Q.prediction(f).damage == 10)
		Choir.hit(f,0,1)
	else:
		assert(widow.hp == 145)
	assert(widow.ai.pending and widow.ai.destroyed == destroyed and bodies.is_empty())
	var plan := Q.prediction(f)
	var amount := (3-destroyed)*8
	assert(plan.intent == "last_grief" and plan.heal == amount and plan.absorb == ACTORS.slice(1+destroyed))
	f = Multi.save(f,path.path_join("seuil"))
	assert(f.end_turn() and f.advance_enemy() and f.formation.pending.is_empty())
	assert(f.living_targets() == ["foe_1"] and f.hp == hp)
	assert(f.formation.units.slice(1).all(func(u): return u.action == 0 and u.hp == 0))
	f = Multi.save(f,path.path_join("absorbes"))
	assert(Multi.finish(f) and f.formation.units[0].hp == (145 if destroyed == 3 else 60+amount))
	widow = f.formation.units[0]
	assert(widow.ai.phase == 2 and widow.ai.destroyed == destroyed and widow.ai.pending_rage == 0)
	assert(widow.statuses.get("rage",{}).get("value",0) == destroyed)
	assert(widow.block == 0 and f.hp == hp and f.bounty_gold == 0)
	return true

# Une vraie attaque de zone franchit le seuil et frappe les trois cierges.
# Les survivants sont absorbés uniquement pendant l’action suivante.
static func wave() -> bool:
	for lethal in [false,true]:
		var f := Q.battle(KEY,16)
		assert(Q.step(f))
		var card := C.Instance.create(f.deck,"warrior.c08")
		f.hand.append(card)
		var bodies := []
		f.formation.bodies_released.connect(func(actor,count): bodies.append([actor,count]))
		Choir.hit(f,0,144 if lethal else 84)
		Choir.hit(f,1,13)
		Choir.hit(f,2,13)
		f.formation.units[3].block = 100
		assert(f.play(card) and f.resolved_hits.map(func(h): return h.target_id) == ACTORS)
		if lethal:
			assert(f.outcome == C.Outcome.VICTORY and bodies == [["foe_1",1]])
			assert(f.living_targets().is_empty() and f.formation.units[0].ai.pending_rage == 0)
			continue
		assert(bodies.is_empty() and f.living_targets() == ["foe_1","foe_4"])
		var widow: Dictionary = f.formation.units[0]
		assert(widow.ai.pending and widow.ai.destroyed == 2 and widow.ai.pending_rage == 2)
		var before: int = widow.hp
		assert(Q.prediction(f).heal == 8 and Q.step(f) and widow.hp == before+8)
		assert(widow.statuses.rage.value == 2 and bodies.is_empty())
	return true

static func deaths(path: String) -> bool:
	var f := Q.battle(KEY,16)
	var start := f.snapshot().duplicate(true)
	assert(Q.step(f))
	S.apply(f.formation.units[0].statuses,"poison",145,S.PLAYER)
	var hp := f.hp
	assert(f.intentions().foe_1.fatal and f.end_turn())
	f = Multi.save(f,path)
	var bodies := []
	f.formation.bodies_released.connect(func(actor,count): bodies.append([actor,count]))
	assert(f.advance_enemy() and f.outcome == C.Outcome.VICTORY and bodies == [["foe_1",1]])
	assert(f.hp == hp and f.living_targets().is_empty() and not f.advance_enemy())
	assert(f.formation.units.slice(1).all(func(u): return u.action == 0))
	f.restart()
	assert(f.snapshot() == start and Q.step(f))
	f.hp = 11
	assert(Q.step(f) and f.outcome == C.Outcome.DEFEAT and f.last_enemy_hit.actor == "foe_4")
	return true
