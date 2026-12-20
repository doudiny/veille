extends SceneTree

const Multi = preload("res://tests/multi_checks.gd")
const C = Multi.C
const E = C.Formation.Encounters
const S = C.Statuses
const B = C.Formation.Behavior

func _initialize() -> void:
	call_deferred("run_suite")

func run_suite() -> void:
	quit(0 if check("user://tests/ai_%d" % Time.get_ticks_usec()) else 1)

static func fight(id: String, n := 5, hero := 2) -> C:
	var options := Multi.Rules.generate(n)
	var run := Multi.Rules.start(n,options.classes[hero],options.artifacts[1])
	run.encounter = id
	run.formation = E.catalog.groups[id].positions
	return C.new(run,n)

static func step(f: C) -> bool:
	return f.end_turn() and Multi.finish(f)

static func check(path: String) -> bool:
	assert(E.valid(E.catalog))
	var f := fight("dernier_office")
	for turn in 6:
		var plan: Dictionary = f.formation.intentions({},0,0).foe_1
		assert(plan.name == ["Lever le battant","Glas funèbre","Reprendre son souffle"][turn%3])
		assert(step(f))
		assert(f.enemy_block == (5 if turn%3 == 0 else 0))
	assert(f.metrics.damage_taken == 24)
	for hero in 3:
		for id in E.catalog.groups:
			f = fight(id,5,hero)
			var before := f.snapshot()
			assert(C.Formation.valid(before.formation) and step(f))
			f.restart()
			assert(f.snapshot() == before)
	f = fight("le_fardeau",2)
	for card in f.hand.duplicate():
		if f.metrics.cards_played < 3 and f.model_for(card).id == "warrior.sword":
			assert(f.play(card))
	assert(f.enemy_hp == 24 and f.focus.ai.pending and step(f) and f.focus.ai.intent == "frenzy")
	assert(f.focus.ai.attacks == 0 and f.metrics.damage_taken == 0)
	assert(sister(path))
	assert(bearer(path))
	assert(filters())
	assert(randomness())
	assert(reactions())
	print("OK / Rencontres, 1 000 graines, priorités, Rage, seuils, corps et reprises")
	return true

static func sister(path: String) -> bool:
	var f := fight("derniere_procession")
	var field := f.formation
	var bell: Dictionary = field.units[0]
	var nun: Dictionary = field.units[1]
	var carrier: Dictionary = field.units[2]
	assert(nun.ai.intent == "weaken")
	var rescue: Dictionary = E.models.ash_sister.phases[0].priority[0]
	bell.hp = 7
	carrier.hp = 12
	assert(B.candidate(rescue,nun,field.units,field.MODELS).target == bell.id)
	carrier.hp = 11
	assert(B.candidate(rescue,nun,field.units,field.MODELS).target == carrier.id)
	bell.hp = 9
	carrier.hp = 15
	assert(B.candidate(rescue,nun,field.units,field.MODELS).is_empty())
	bell.hp = 7
	carrier.hp = 12
	S.apply(bell.statuses,"poison",1,S.PLAYER)
	assert(nun.ai.intent == "weaken" and step(f))
	assert(f.player_statuses.has("weakness") and nun.ai.intent == "rescue" and nun.ai.target == bell.id)
	S.apply(carrier.statuses,"poison",3,S.PLAYER)
	assert(step(f) and bell.hp == 16 and nun.ai.cooldowns.rescue == 2)
	assert(nun.ai.intent == "purify" and nun.ai.target == carrier.id)
	var hp: int = carrier.hp
	var restored := Multi.save(f,path.path_join("heal"))
	assert(step(f) and step(restored) and f.snapshot() == restored.snapshot())
	assert(carrier.hp == hp and not carrier.statuses.has("poison") and nun.ai.intent == "mend")
	assert(step(f) and carrier.hp == hp+5 and nun.ai.intent == "rescue")
	f.focus = carrier
	f._hit(S.ENEMY,100,S.CARD,S.PLAYER)
	assert(field.intentions({},0,0).foe_2.failed)
	assert(step(f) and carrier.hp == 0 and not f.player_statuses.has("weakness"))
	f.focus = bell
	f._hit(S.ENEMY,100,S.CARD,S.PLAYER)
	assert(step(f) and nun.ai.intent == "strike")
	hp = f.hp
	assert(step(f) and f.hp == hp-5)
	return true

static func bearer(path: String) -> bool:
	for damage in [25,1,0]:
		var f := fight("le_fardeau")
		var events := []
		f.formation.bodies_released.connect(func(id,n): events.append(n))
		f.enemy_hp = 25
		if damage:
			f._hit(S.ENEMY,damage,S.CARD,S.PLAYER)
		if damage == 1:
			assert(f.focus.ai.pending)
			f = Multi.save(f,path.path_join("before"))
			f.formation.bodies_released.connect(func(id,n): events.append(n))
			f._hit(S.ENEMY,24,S.CARD,S.PLAYER)
		if damage == 0:
			S.apply(f.enemy_statuses,"poison",1,S.PLAYER)
			assert(f.formation.intentions({},0,0).foe_1.has("effects") and not f.focus.ai.pending)
			assert(f.end_turn() and f.advance_enemy())
			f = Multi.save(f,path.path_join("between"))
			assert(f.formation.phase and f.formation.pending.is_empty())
			assert(Multi.finish(f) and f.enemy_hp == 24 and f.metrics.damage_taken == 0 and events == [1])
			f = Multi.save(f,path.path_join("after"))
			f.formation.bodies_released.connect(func(id,n): events.append(n))
			f.enemy_hp = 48
			assert(step(f) and f.focus.ai.phase == 2 and f.enemy_statuses.rage.value == 2)
			f._hit(S.ENEMY,48,S.CARD,S.PLAYER)
		assert(events == ([1,1] if damage == 0 else [2]) and f.metrics.kills == 1)
	var f := fight("le_fardeau")
	S.apply(f.enemy_statuses,"poison",48,S.PLAYER)
	assert(step(f) and f.metrics.kills == 1 and f.metrics.damage_taken == 0 and f.focus.action == 0)
	f = fight("le_fardeau",9,0)
	f.enemy_hp = 5
	assert(f.play(7) and f.metrics.kills == 1 and f.bounty_gold == 10)
	f = fight("derniere_procession",2)
	for card in f.hand.duplicate():
		if f.metrics.cards_played < 3 and f.model_for(card).id == "warrior.sword":
			assert(f.play(card,"foe_3"))
	assert(f.focus.ai.attacks == 3 and f.formation.units[1].ai.intent == "weaken")
	var state := f.snapshot()
	state.formation.units[2].ai.target = "foe_1"
	assert(not C.Formation.valid(state.formation))
	f._hit(S.ENEMY,24,S.CARD,S.PLAYER)
	assert(f.formation.units[1].ai.ally_dead)
	f = Multi.save(f,path.path_join("dead"))
	assert(f.metrics.kills == 1 and step(f))
	var fixture := preload("res://tests/status_checks.gd").fixture()
	fixture.catalog.cards[3].effects[0] = {"op":"apply_status","status_id":"rage","value":{"base":2}}
	var lab := C.Catalog.parse(fixture.catalog,fixture.deck,1,"test.statuses")
	var player := C.new(preload("res://tests/status_checks.gd")._run(),4,{},lab)
	assert(player.play(4) and player.preview(0).damage == 7 and player.play(0) and player.enemy_hp == 31)
	S.apply(player.player_statuses,"rage",2,S.PLAYER)
	assert(S.damage(5,S.CARD,player.player_statuses,{"vulnerable":{}},2) == 27)
	for kind in [S.POISON,S.SACRIFICE]:
		assert(S.damage(5,kind,player.player_statuses,{}) == 5)
	return true

static func filters() -> bool:
	var data := E.catalog.duplicate(true)
	var extra: Dictionary = data.groups.le_fardeau.duplicate(true)
	extra.facts = ["answered"]
	extra.segments.append("early")
	data.groups["test"] = extra
	assert(E.valid(data))
	assert("test" not in E.eligible(1,"middle",[],"ordinary",data))
	assert("test" in E.eligible(1,"middle",["answered"],"ordinary",data))
	assert(E.eligible(1,"early",["answered"],"ordinary",data) == ["dernier_office"])
	assert(E.eligible(2,"early",[]).is_empty() and E.eligible(1,"middle",[],"elite").is_empty())
	for hp in [-1,0,48,49]:
		var invalid: Dictionary = E.models.bearer.duplicate(true)
		invalid.transition.hp = hp
		assert(not E.valid_model(invalid))
	for bad in [{"cycle":[]},{"cycle":["unknown"]},{"fallback":"rescue"},{"weighted":[{"action":"march","weight":0}],"fallback":"march"}]:
		var model: Dictionary = E.models.bearer.duplicate(true)
		model.phases[0] = bad
		assert(not E.valid_model(model))
	return true

static func randomness() -> bool:
	var expected := [["dernier_office"],["dernier_office","le_fardeau","les_fideles","cortege_silencieux"],["les_fideles","cortege_silencieux","derniere_procession"]]
	var counts := {"march":0,"cover":0,"bash":0,"claws":0,"frenzy":0,"howl":0}
	for n in 1000:
		for i in 3:
			var ids := E.eligible(1,["early","middle","late"][i],[])
			assert(ids == expected[i] and E.choose(ids,n,"room") in ids and E.choose(ids,n,"room") == E.choose(ids,n,"room"))
		var field := C.Formation.new()
		field.encounter = "le_fardeau"
		field.reset(["bearer","bearer"],n)
		var u: Dictionary = field.units[0]
		assert(u.ai.intent == "march" and u.ai.rng != field.units[1].ai.rng)
		var before := field.snapshot()
		var other := C.Formation.new()
		other.restore(before)
		field.intentions({},0,0)
		assert(field.snapshot() == before)
		u.action = 1
		other.units[0].action = 1
		field.announce()
		other.announce()
		assert(field.snapshot() == other.snapshot())
		counts[u.ai.intent] += 1
		if u.ai.intent == "cover":
			B.announce(u,field.units,field.MODELS)
			assert(u.ai.intent != "cover")
		u.hp = 24
		B.threshold(u)
		field.resolve(u,{},field.units)
		field.announce()
		counts[u.ai.intent] += 1
		var plan: Dictionary = field.intentions({},0,0).foe_1
		if u.ai.intent == "claws": assert(plan.damage == 5 and plan.hits == 2)
		if u.ai.intent == "frenzy": assert(plan.damage == 4 and plan.hits == 3)
	print(counts)
	var weights := [40,35,25,45,30,25]
	var index := 0
	for phase in E.models.bearer.phases:
		for rule in phase.weighted:
			assert(rule.weight == weights[index] and absi(counts[rule.action]-rule.weight*10) < 60)
			index += 1
	return true

static func reactions() -> bool:
	var model: Dictionary = E.models.bell_ringer.duplicate(true)
	model.phases = [{"priority":[{"action":"lift","condition":"three_attacks"},{"action":"rest","condition":"ally_dead"}],"fallback":"knell"}]
	assert(E.valid_model(model))
	var field := C.Formation.new()
	field.reset(["bell_ringer","watcher"],5)
	var models := field.MODELS.duplicate()
	models.bell_ringer = model
	var u: Dictionary = field.units[0]
	B.announce(u,field.units,models)
	for i in 3:
		field.remember("attack")
	assert(u.ai.intent == "knell")
	B.announce(u,field.units,models)
	assert(u.ai.intent == "lift")
	field.units[1].hp = 0
	field.damaged(field.units[1])
	assert(u.ai.intent == "lift")
	B.announce(u,field.units,models)
	assert(u.ai.intent == "rest")
	model.phases = [{"weighted":[{"action":"rest","weight":1,"no_repeat":true}],"fallback":"knell"}]
	assert(E.valid_model(model))
	var previous: String = u.ai.rng
	B.announce(u,field.units,models)
	assert(u.ai.intent == "knell" and u.ai.rng == previous)
	return true
