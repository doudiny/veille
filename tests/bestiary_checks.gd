extends RefCounted

const Multi = preload("res://tests/multi_checks.gd")
const C = Multi.C
const E = C.Formation.Encounters
const S = C.Statuses
const LIFE = {"pit_hound":20,"penitent":32,"undertaker":42,"chain_monk":36,
	"wax_child":18,"executioner":78,"prior":82,"great_ringer":190}
const HISTORY = {"watcher":38,"bell_ringer":28,"ash_sister":22,"bearer":48,"drowned_ringer":28}
const CYCLES = {
	"pit_hound":["bite","rend","growl"], "penitent":["scourge","punish","punish"],
	"undertaker":["dig","earth","shovel"], "chain_monk":["bind","whip","strangle"],
	"wax_child":["flicker","melt","combustion"], "executioner":["sharpen","sentence","execute","recover"],
	"prior":["silence","prayer","weak_vow","punish","meditate"],
	"great_ringer":["swing","clapper","first_bell","silence"]
}

static func battle(id: String, n := 5, hero := 2) -> C:
	var options := Multi.Rules.generate(n)
	var run := Multi.Rules.start(n,options.classes[hero],options.artifacts[1])
	run.encounter = id
	run.formation = E.group(id).positions
	return C.new(run,n)

static func step(f: C) -> bool:
	return f.end_turn() and Multi.finish(f)

static func prediction(f: C) -> Dictionary:
	var before := f.snapshot().duplicate(true)
	var metrics := f.metrics.duplicate(true)
	var shown := f.intentions()
	var projected := f.intentions(true)
	for i in 3:
		assert(f.intentions() == shown and f.intentions(true) == projected)
		for id in f.hand: f.preview(id)
	assert(f.snapshot() == before and metrics == f.metrics)
	return projected.foe_1

static func check() -> bool:
	assert(catalogs() and historical() and cycles() and pack() and sacrifices())
	assert(restraint() and execution() and prior() and bells() and bell_statuses())
	print("OK / Bestiaire · 5 duels historiques, 8 cycles, meute, corps, seuils, Entrave et projections")
	return true

static func catalogs() -> bool:
	var legacy := E.read("encounters")
	assert(legacy == E.catalog and legacy.groups.size() == 6 and E.valid(E.catalog))
	for id in legacy.groups: assert(E.group(id) == legacy.groups[id] and not E.trials.has(id))
	var older := E.read("enemies")
	for id in older: assert(older[id] == E.models[id])
	assert(E.bestiary.groups.size() == 9 and E.trials.size() == 26 and E.group("missing").is_empty())
	for id in E.bestiary.groups: assert(E.group(id) == E.bestiary.groups[id])
	assert(E.group("pit_pack").positions == ["pit_hound","pit_hound"])
	for id in LIFE:
		assert(E.group(id).positions == [id] and E.models[id].max_hp == LIFE[id])
		assert(not E.catalog.limits.has(id) and E.valid_model(E.models[id]))
		assert(E.models[id].phases[0].cycle == CYCLES[id])
	for id in E.trials:
		for hero in 3:
			var f := battle(id,5,hero)
			var start := f.snapshot()
			assert(C.Formation.valid(start.formation) and step(f))
			f.restart()
			assert(f.snapshot() == start)
		for area in ["early","middle","late"]:
			assert(id not in E.eligible(1,area,[]))
			assert(id not in E.eligible(1,area,["appel_repondu"],"quest"))
	return true

# Les versions déjà jouées restent celles de l’aventure, dont le Sonneur noyé à 28 PV.
static func historical() -> bool:
	for model in HISTORY:
		var id: String = "study_"+model
		var group := E.group(id)
		assert(E.trials[id] == group and group.positions == [model])
		assert(group.name == C.Formation.MODELS[model].name and not E.catalog.groups.has(id))
		var f := battle(id)
		assert(f.group and f.formation.encounter == id and f.formation.initial == [model])
		assert(f.focus.model == model and f.enemy_hp == HISTORY[model])
		assert(f.focus.has("ai") == (model != "watcher"))
		match model:
			"watcher","ash_sister":
				for damage in ([6,10,4,6] if model == "watcher" else [5,5,5]):
					var plan := prediction(f)
					assert(plan.damage == damage and plan.hits == 1 and plan.loss == damage)
					if model == "ash_sister": assert(f.focus.ai.intent == "strike")
					var hp := f.hp
					assert(step(f) and hp-f.hp == damage)
			"bell_ringer","drowned_ringer":
				assert(prediction(f).block == 5 and step(f) and f.enemy_block == 5)
				var plan := prediction(f)
				assert(plan.hits == (2 if model == "drowned_ringer" else 1))
				assert(plan.damage == (5 if model == "drowned_ringer" else 12))
				var hp := f.hp
				assert(step(f) and hp-f.hp == plan.damage*plan.hits)
				assert(prediction(f)["pass"] and step(f) and prediction(f).block == 5)
			"bearer":
				assert(prediction(f).damage == 6 and f.focus.ai.intent == "march")
				f._hit(S.ENEMY,24,S.CARD,S.PLAYER)
				assert(f.focus.ai.pending and prediction(f).has("effects"))
				assert(step(f) and f.focus.ai.phase == 2 and f.focus.ai.released == 1)
				assert(f.enemy_statuses.rage.value == 2)
	return true

# Les dégâts de chaque impact sont comparés au total effectivement encaissé.
static func cycles() -> bool:
	var damage := {"pit_hound":[6,9,0],"penitent":[0,7,7],"undertaker":[0,4,14],"chain_monk":[0,8,10],
		"wax_child":[3,5,16],"executioner":[0,0,27,0],"prior":[0,12,0,15,0],"great_ringer":[0,10,6,0]}
	for id in CYCLES:
		var f := battle(id)
		for i in CYCLES[id].size():
			var before := f.hp
			var intent: String = CYCLES[id][i]
			if id == "prior": f.energy = 0
			var p := prediction(f)
			assert(p.intent == intent and f.focus.ai.intent == intent and not p.name.is_empty(),str(id," ",p))
			if p.has("damage"): assert(p.damage*p.hits == damage[id][i] and p.loss == damage[id][i],str(id," ",p))
			match intent:
				"rend": assert(p.damage == 3 and p.hits == 3)
				"growl": assert(p.rage == 1)
				"scourge": assert(p.self_loss == 4 and p.rage == 2)
				"dig","sharpen": assert(p.block == 8)
				"earth": assert(p.status == "weakness" and p.duration == 1)
				"bind": assert(p.bind)
				"whip": assert(p.damage == 2 and p.hits == 4)
				"combustion": assert(p.suicide)
				"sentence": assert(p.status == "vulnerable")
				"weak_vow": assert(p.status == "weakness" and p.duration == 2)
				"meditate","swing": assert(p.block == 10)
				"punish":
					if id == "prior": assert(p.hits == 5 and p.damage == 3)
			assert(step(f) and before-f.hp == damage[id][i],str(id," ",intent," ",before-f.hp))
			if p.has("block"): assert(f.enemy_block == p.block)
			if intent == "earth": assert(f.player_statuses.weakness.value == 1)
			if intent == "shovel": assert(not f.player_statuses.has("weakness"))
			if intent == "weak_vow": assert(f.player_statuses.weakness.value == 2)
			if intent == "scourge": assert(f.enemy_hp == 28 and f.enemy_statuses.rage.value == 2)
		if id == "wax_child":
			assert(f.outcome == C.Outcome.VICTORY)
		else:
			assert(f.focus.ai.intent == CYCLES[id].front())
			if id == "pit_hound": assert(prediction(f).damage == 7)
		var events := []
		f = battle(id)
		f.formation.bodies_released.connect(func(actor,count): events.append([actor,count]))
		f._hit(S.ENEMY,999,S.CARD,S.PLAYER)
		assert(f.outcome == C.Outcome.VICTORY and f.metrics.kills == 1)
		assert(events == ([] if id == "wax_child" else [["foe_1",1]]),id)
	return true

static func pack() -> bool:
	for index in 2:
		var f := battle("pit_pack")
		f.focus = f.formation.units[index]
		var other: Dictionary = f.formation.units[1-index]
		assert(f.intentions()[other.id].damage == 6)
		f._hit(S.ENEMY,20,S.CARD,S.PLAYER)
		assert(other.statuses.rage.value == 1 and f.intentions()[other.id].damage == 6)
		var hp := f.hp
		assert(step(f) and f.hp == hp-6)
		var p: Dictionary = f.intentions(true)[other.id]
		assert(p.damage == 4 and p.hits == 3 and step(f) and f.hp == hp-18)
		assert(step(f) and other.statuses.rage.value == 2 and f.intentions()[other.id].damage == 8)
	var simultaneous := battle("pit_pack")
	S.apply(simultaneous.enemy_statuses,"poison",20,S.PLAYER)
	assert(simultaneous.intentions(true).foe_1.fatal and simultaneous.intentions(true).foe_2.damage == 6)
	assert(step(simultaneous) and simultaneous.metrics.damage_taken == 6)
	return true

static func sacrifices() -> bool:
	for id in ["penitent","wax_child"]:
		var f := battle(id,9,0)
		if id == "penitent": f.enemy_hp = 4
		else: assert(step(f) and step(f))
		var signals := []
		f.formation.bodies_released.connect(func(actor,count): signals.append(count))
		S.apply(f.enemy_statuses,"contract",2,S.PLAYER)
		var gold := f.gold
		var p := prediction(f)
		assert(p.get("self_loss",0) == 4 if id == "penitent" else p.suicide)
		assert(step(f) and f.outcome == C.Outcome.VICTORY and f.enemy_hp == 0)
		assert(f.metrics.kills == 0 and f.metrics.damage_dealt == 0)
		assert(f.gold == gold+10 and f.bounty_gold == 10 and not f.end_turn() and f.gold == gold+10)
		assert(signals == ([1] if id == "penitent" else []))
	return true

static func restraint() -> bool:
	var options := Multi.Rules.generate(5)
	var run := Multi.Rules.start(5,options.classes[2],options.artifacts[1])
	run.formation = ["chain_monk","chain_monk"]
	var f := C.new(run,5)
	assert(f.energy == 3 and f.end_turn() and f.advance_enemy() and f.formation.bound)
	assert(Multi.finish(f) and f.energy == 2 and not f.formation.bound)
	f.block = 11
	assert(f.intentions(true).foe_1.loss == 0 and f.intentions(true).foe_2.loss == 5)
	assert(step(f) and f.energy == 3 and f.metrics.damage_taken == 5)
	return true

static func execution() -> bool:
	for threshold in [19,20]:
		var f := battle("executioner")
		assert(step(f) and step(f) and f.player_statuses.has("vulnerable"))
		assert(prediction(f).damage == 27 and f.focus.ai.execution_damage == 0)
		f.enemy_block = 8
		f._hit(S.ENEMY,27,S.CARD,S.PLAYER)
		assert(f.focus.ai.execution_damage == 19 and prediction(f).intent == "execute")
		if threshold == 20:
			f._hit(S.ENEMY,1,S.CARD,S.PLAYER)
			var p := prediction(f)
			assert(p.intent == "stagger" and not p.has("damage"))
		var health := f.hp
		assert(step(f) and health-f.hp == (27 if threshold == 19 else 0))
		assert(f.focus.ai.intent == "recover" and not f.player_statuses.has("vulnerable"))
		assert(step(f) and f.focus.ai.intent == "sharpen")
	return true

static func prior() -> bool:
	var f := battle("prior")
	f.enemy_block = 30
	for amount in [3,2,1,0]:
		f.energy = amount
		var p := prediction(f)
		var expected := 6 if amount > 0 else 0
		assert(p.get("end_loss",0) == expected)
		var hp := f.enemy_hp
		assert(f.end_turn() and f.enemy_hp == hp-expected)
		assert(Multi.finish(f))
		if f.turn == 2: assert(f.energy == 2)
	f = battle("prior")
	f.enemy_hp = 6
	f.enemy_block = 40
	assert(f.end_turn() and f.outcome == C.Outcome.VICTORY and f.enemy_hp == 0)
	assert(f.metrics.kills == 0 and f.metrics.damage_dealt == 0)
	return true

# Une carte gratuite compte autant qu'une carte payée. Le compteur plafonne à dix.
static func free_play(f: C) -> bool:
	var id := C.Instance.create(f.deck,"rogue.feint")
	f.hand.append(id)
	return f.play(id)

# Durées de Faiblesse et de Résistance, dégâts du Battant, dégâts du Glas.
# Le calcul anticipé doit aussi rester juste entre l’impact et le prochain tour.
static func bell_statuses() -> bool:
	for row in [[1,0,7,6],[0,1,7,6],[1,1,5,6],[2,0,7,4],
			[0,2,7,4],[2,1,5,4],[1,2,5,4],[2,2,5,3]]:
		var f := battle("great_ringer")
		assert(step(f) and f.focus.ai.intent == "clapper")
		if row[0] > 0: S.apply(f.enemy_statuses,"weakness",row[0],S.PLAYER)
		if row[1] > 0: S.apply(f.player_statuses,"resistance",row[1],S.PLAYER)
		var before := f.snapshot().duplicate(true)
		var hp := f.hp
		assert(prediction(f).damage == row[2])
		assert(f.next_bell(f.focus).damage == row[3] and f.snapshot() == before,str(row))
		assert(f.end_turn() and f.advance_enemy() and f.hp == hp-row[2])
		assert(f.formation.phase and f.next_bell(f.focus).damage == row[3],str(row))
		assert(Multi.finish(f) and f.focus.ai.intent == "first_bell")
		assert(prediction(f).damage == row[3] and f.next_bell(f.focus).damage == row[3])
		assert(step(f) and hp-f.hp == row[2]+row[3])
	return true

static func bells() -> bool:
	var f := battle("great_ringer",9,0)
	assert(f.play(8) and f.energy == 3 and f.focus.ai.charges == 1 and f.focus.ai.played)
	for i in 11: assert(free_play(f))
	assert(f.focus.ai.charges == 10 and f.next_bell(f.focus).damage == 26)
	assert(step(f) and f.focus.ai.charges == 10 and not f.focus.ai.played)
	assert(free_play(f) and step(f) and f.focus.ai.charges == 10)
	assert(f.intentions().foe_1.damage == 26 and prediction(f).damage == 6)
	var health := f.hp
	assert(step(f) and f.hp == health-6 and f.focus.ai.charges == 0)
	f = battle("great_ringer",9,0)
	assert(f.play(8))
	f._hit(S.ENEMY,94,S.CARD,S.PLAYER)
	assert(f.enemy_hp == 96 and f.focus.ai.intent == "swing")
	f._hit(S.ENEMY,1,S.CARD,S.PLAYER)
	assert(f.enemy_hp == 95 and prediction(f).intent == "cracked" and step(f))
	assert(f.focus.ai.phase == 2 and f.focus.ai.charges == 0 and f.enemy_statuses.rage.value == 1)
	var volley := prediction(f)
	assert(volley.intent == "volley" and volley.hits == 4 and volley.damage == 4)
	assert(free_play(f) and f.next_bell(f.focus).damage == 11 and step(f))
	assert(free_play(f) and prediction(f).intent == "second_bell" and prediction(f).damage == 13)
	assert(step(f) and f.focus.ai.charges == 0 and f.next_bell(f.focus).base == 10)
	assert(prediction(f).intent == "swing_ii" and step(f) and f.enemy_block == 12)
	assert(prediction(f).intent == "last_bell" and prediction(f).damage == 11)
	assert(step(f) and f.focus.ai.intent == "volley" and f.metrics.damage_taken == 40)
	return true
