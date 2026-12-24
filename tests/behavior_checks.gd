extends SceneTree

const Sim = preload("res://tests/behavior_sim.gd")
const Pilot = Sim.Pilot
const T = Sim.T
const World = preload("res://tests/abbey_world_checks.gd")
const Bestiary = World.Bestiary
const Cases = preload("res://tests/special_reward_checks.gd")
const RelicCases = preload("res://tests/relic_combat_checks.gd")

func _initialize() -> void:
	var directory := "user://tests/behavior_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	quit(0 if OS.is_debug_build() and check(directory) else 1)

static func check(directory: String) -> bool:
	assert(Pilot.PROFILES == ["beginner","intermediate","experienced"])
	assert(Sim.parse(PackedStringArray(["10","1","all","mage","trace"])).count == 10)
	for bad in [["0"],["1","-1"],["1","1","other"],["1","1","all","rogue","no"]]:
		assert(Sim.parse(PackedStringArray(bad)).is_empty())
	assert(Sim.parse(PackedStringArray()).version == 4)
	assert(Sim.parse(PackedStringArray(["1","1","all","all","runs","6"])).version == 6)
	assert(Sim.parse(PackedStringArray(["1","1","all","all","runs","9"])).is_empty())
	for mode in ["legacy","special"]:
		var options := Sim.parse(PackedStringArray(["1","1","all","all","runs","7",mode]))
		assert(options.version == 7 and options.special == (mode == "special"))
	assert(Sim.parse(PackedStringArray(["1","1","all","all","runs","5"])).version == 5)
	assert(Sim.parse(PackedStringArray(["1","1","all","all","runs","3"])).version == 3)
	assert(Sim.parse(PackedStringArray(["1","1","all","all","runs","2"])).is_empty())
	assert(visible_information() and opening() and accounting(3) and accounting(4))
	assert(accounting(5) and accounting(6) and accounting(7) and accounting(8))
	assert(diagnostic(directory.path_join("diagnostic")))
	for hero in Sim.HEROES.size():
		assert(replay(hero,directory.path_join(Sim.HEROES[hero])))
	print("OK / 3a.1b · trois profils, choix visibles, reprise des trois classes et décompte des arrêts")
	return true

static func diagnostic(path: String) -> bool:
	var args := ["1","2","all","all","runs","6"]
	var defaults := Sim.parse(PackedStringArray(args))
	assert(not defaults.special and defaults == Sim.parse(PackedStringArray(args+["legacy"])))
	assert(Sim.parse(PackedStringArray(args+["special"])).special)
	assert(Sim.parse(PackedStringArray(args+["other"])).is_empty())
	for version in ["3","4","5"]:
		args[5] = version
		assert(Sim.parse(PackedStringArray(args+["special"])).is_empty())
	assert(Sim.run_one(2,0,"intermediate",false,0,5,true).result == "invalid")
	assert(Sim.run_one(2,0,"intermediate",false,0,6,true).result == "limit")
	for hero in Sim.HEROES.size():
		var limit := Sim.Witness.ACTION_LIMIT
		var witness := Sim.run_one(2,hero,"intermediate",false,limit,6)
		var row := Sim.run_one(2,hero,"intermediate",false,limit,6,true)
		assert(not witness.special and witness.effects.is_empty() and witness.boss_choice.is_empty())
		var next := Sim.run_one(2,hero,"intermediate",false,limit,7,true)
		assert(next.special and next.boss == row.boss and next.result in ["death","complete"])
		assert(next == Sim.run_one(2,hero,"intermediate",false,limit,7,true))
		assert(row.special and row.boss == witness.boss and row.result in ["death","complete"])
		assert(row == Sim.run_one(2,hero,"intermediate",false,limit,6,true))
		assert(row.rooms.size() == row.fights and row.fights > 0)
		var offers := 0
		var elites := 0
		for room in row.rooms:
			assert(room.kind in ["combat","elite","event","boss"] and room.depth in range(1,row.depth+1))
			assert(room.hp_in > 0 and not room.encounter.is_empty())
			if room.kind == "elite": elites += 1
			if room.won and room.kind != "boss": offers += 1
			if T.J.Events.FACTS.has(room.encounter): assert(room.kind == "event")
		assert(row.offers == offers and row.elites == elites and row.skips <= offers)
		var last: Dictionary = row.rooms.back()
		assert(last.won == row.won and last.depth == row.depth and last.encounter == row.encounter)
		if row.won:
			assert(last.kind == "boss" and row.result == "complete" and row.hp == last.hp_out)
			assert(T.J.Special.valid_choice(row.boss_choice) and row.boss_choice.get("relic") not in row.artifacts)
		else:
			assert(row.result == "death" and row.boss_choice.is_empty())
		# Mêmes décisions et même parcours sans l’instrumentation.
		row.effects = {}
		assert(row == Sim.simulate(2,hero,"intermediate",false,limit,6,true,null))
	assert(measured_rewards(path) and measured_combat())
	print("OK / Diagnostic 3a.5b.1 · variantes v6, observateur neutre, offres, reprise et contributions")
	return true

static func measured_rewards(path: String) -> bool:
	# Une même offre figée, avec et sans observation après reprise.
	var j := Cases.first_elite()
	assert(World.clear_fight(j) and j.visit.loot.relic == "beggar_coin")
	var copy := T.reload_run(j,path)
	var meter := Sim.Meter.new()
	meter.attach(copy)
	assert(copy.reward_gold("",true) == 4 and meter.result().is_empty())
	assert(j.claim_elite("",true) and copy.claim_elite("",true))
	assert(not copy.claim_elite("",true) and copy.book.document() == j.book.document())
	var obol: Dictionary = meter.result().beggar_coin
	assert(obol.triggers == 1 and obol.amount == 4)
	return true

static func measured_combat() -> bool:
	var meter := Sim.Meter.new()
	var original := RelicCases.battle(["coffin_nail","hound_fang"],"combat",60,["watcher","watcher"])
	var f := T.C.new(original._start,16,{},{},meter)
	for combat in [f,original]:
		RelicCases.given(combat,["c07","c04"])
		for unit in combat.formation.units: unit.hp = 19
		assert(not combat.formation.spawn("helper","foe_1").is_empty())
	for target in f.living_targets(): f.preview(10,target)
	assert(meter.result().is_empty() and f.play(10) and original.play(10))
	assert(f.snapshot() == original.snapshot() and random_states(f) == random_states(original))
	var hits := meter.result()
	assert(hits.coffin_nail.triggers == 2 and hits.coffin_nail.amount == 4)
	assert(hits.hound_fang.triggers == 1 and hits.hound_fang.amount == 4)
	# Deux PV réellement obtenus sur les cinq proposés.
	meter = Sim.Meter.new()
	original = RelicCases.battle(["hospice_chalice"],"elite",58)
	f = T.C.new(original._start,16,{},{},meter)
	var heal: Dictionary = meter.result().hospice_chalice
	assert(f.hp == 60 and heal.gross == 5 and heal.amount == 2)
	# La quatrième énergie est accordée au tour pair, dépensée au quatrième geste.
	meter = Sim.Meter.new()
	original = RelicCases.battle(["belfry_pendulum"])
	f = T.C.new(original._start,16,{},{},meter)
	assert(Bestiary.step(f) and f.energy == 4)
	RelicCases.given(f,["c03","c03","c03","c03"])
	f.energy = 4
	for id in [10,11,12]: assert(f.play(id))
	var bonus: Dictionary = meter.result().belfry_pendulum
	assert(bonus.amount == 1 and bonus.get("used",0) == 0)
	assert(f.play(13) and f.energy == 0 and meter.result().belfry_pendulum.used == 1)
	return true

# Contrefactuels de test seulement. Le moteur complet est utilisé sans intervention
# pour tous les parcours servant aux mesures dans behavior_sim.gd.
static func visible_information() -> bool:
	var j := T.start(2,0,3)
	# Même carte, mêmes PV et deux combats qui donnent accès à la halte 2d.
	# Seule varie la graine du pilote, distincte de celle du monde.
	var before_ties: Dictionary = j.book.document().duplicate(true)
	var seen := {}
	for policy_seed in range(1,33):
		var first := Pilot.new("intermediate",policy_seed)
		var again := Pilot.new("intermediate",policy_seed)
		var exit_id := first.destination(j)
		assert(exit_id == again.destination(j) and first.last == again.last)
		seen[exit_id] = true
	assert(seen.has_all(["1c","1e"]) and j.book.document() == before_ties)
	var altered := T.start(2,0,3)
	for room in altered.state.world.rooms.values():
		if room.has("base") and room.depth != 15: room.base = "study_watcher"
		# Le quatrième rang divulgue la catégorie, jamais la scène.
		if room.depth == 4: room.scene = "confessional"
		if room.depth > 4 and room.depth < 15:
			room.kind = "rest" if room.kind != "rest" else "combat"
	assert(World.MapProjection.snapshot(j.state) == World.MapProjection.snapshot(altered.state))
	for profile in Pilot.PROFILES:
		var a := Pilot.new(profile,2)
		var b := Pilot.new(profile,2)
		var before: Dictionary = j.book.document().duplicate(true)
		var route := a.destination(j)
		assert(route in j.exits() and route == b.destination(altered) and a.last == b.last)
		assert(j.book.document() == before)
	# La barque a déjà un jet de dialogue, invisible jusqu’à la décision.
	var ferry := ""
	for id in j.state.world.rooms:
		if j.state.world.rooms[id].get("scene") == "ferry":
			ferry = id
			break
	assert(not ferry.is_empty() and World.reach(j,ferry) and j.travel(ferry))
	for profile in Pilot.PROFILES:
		var a := Pilot.new(profile,2)
		var b := Pilot.new(profile,2)
		j.visit.roll = 1
		var option := a.scene_choice(j)
		j.visit.roll = 6
		assert(option >= 0 and option < j.visit.options.size())
		assert(option == b.scene_choice(j) and a.last == b.last)
	return true

# Une préparation gratuite, des attaques payables et aucun danger immédiat.
# Après le même départ, le premier glas chargé impose un autre arbitrage.
static func opening() -> bool:
	var f := Bestiary.battle("great_ringer",9,0)
	f.hand.assign([0,1,2,4,5,8])
	f.draw_pile.assign([3,6,7,9])
	var initial := f.snapshot().duplicate(true)
	var decisions := {}
	for profile in Pilot.PROFILES:
		var p := Pilot.new(profile,9)
		var state := p.snapshot().duplicate(true)
		var plan := p.plan(f)
		assert(plan == p.plan(f) and f.snapshot() == initial and p.snapshot() == state)
		assert(p.last.is_empty() and p.trace.is_empty() and not plan.reason.is_empty())
		decisions[profile] = plan.choice
	assert(decisions.experienced == "rogue.feint")
	assert(decisions.beginner != decisions.experienced)
	# Garder les charges du premier tour en jouant aussi au deuxième.
	for i in 5: assert(Bestiary.free_play(f))
	assert(Bestiary.step(f) and Bestiary.free_play(f) and Bestiary.step(f))
	assert(f.turn == 3 and f.focus.ai.charges == 6 and not f.focus.ai.played)
	assert(f.intentions().foe_1.loss > f.intentions(true).foe_1.loss)
	var expert := Pilot.new("experienced",9)
	assert(expert.plan(f).kind == "pass" and expert.decide(f) and f.formation.phase)
	return true

static func random_states(f: T.C) -> Array:
	return [f._rng.state, f._crit_rng.state, f.formation.random.state, f.mage.die_rng.state,
		f.mage.book_rng.state, f.rogue.die_state, f.rogue.random_state]

static func hidden_draws(hero: int) -> bool:
	var f := Bestiary.battle("great_ringer",9,hero)
	var other := Bestiary.battle("great_ringer",9,hero)
	other.draw_pile.reverse()
	for rng in [other._rng,other._crit_rng,other.formation.random,other.mage.die_rng,other.mage.book_rng]:
		rng.randi()
	other.rogue.die_state = "12345"
	other.rogue.random_state = "31011"
	assert(f.hand == other.hand and f.draw_pile != other.draw_pile)
	for profile in Pilot.PROFILES:
		var p := Pilot.new(profile,9)
		var before := f.snapshot().duplicate(true)
		var streams := random_states(f)
		var metrics := f.metrics.duplicate(true)
		var deck := f.deck.duplicate(true)
		var intended := p.plan(f)
		assert(intended == p.plan(other))
		assert(f.snapshot() == before and f.metrics == metrics and f.deck == deck and random_states(f) == streams)
		assert(p.trace.is_empty() and p.last.is_empty())
	return true

static func replay(hero: int, path: String) -> bool:
	assert(hidden_draws(hero))
	var j := T.start(219,hero,3)
	var a := Pilot.new("intermediate",219)
	assert(j.travel("1c"))
	var intended := a.plan(j.fight)
	assert(a.decide(j.fight) and a.last == intended and j.record() and j.state.mode == "combat")
	var loaded := T.reload_run(j,path)
	var b := Pilot.new("intermediate",219)
	assert(b.restore(a.snapshot()))
	b.capture = true
	for action in Sim.Witness.ACTION_LIMIT:
		if j.state.mode != "combat": break
		assert(a.decide(j.fight) and b.decide(loaded.fight))
		assert(a.last == b.last and a.snapshot() == b.snapshot())
		assert(j.record() and loaded.record() and j.state.mode == loaded.state.mode)
		assert(j.fight.snapshot() == loaded.fight.snapshot() and j.fight.metrics == loaded.fight.metrics)
	assert(j.state.mode == "reward" and not b.trace.is_empty() and a.trace.is_empty())
	var before: Dictionary = j.book.document().duplicate(true)
	var card := a.reward(j)
	assert(j.book.document() == before and loaded.visit.loot == j.visit.loot)
	assert(card == b.reward(loaded) and a.last == b.last)
	assert(j.reward(card) and loaded.reward(card) and j.book.document() == loaded.book.document())
	return true

static func accounting(version: int) -> bool:
	for profile in Pilot.PROFILES:
		var row := Sim.run_one(2,0,profile,false,Sim.Witness.ACTION_LIMIT,version)
		assert(row.result in ["death","complete"] and row.depth == row.path.size())
		assert(row.won == (row.result == "complete") and row.skips <= row.offers)
		assert(row.decisions >= row.risks and row.decisions > 0)
		assert(row == Sim.run_one(2,0,profile,false,Sim.Witness.ACTION_LIMIT,version))
	# Une limite technique, une défaite au seuil de la deuxième moitié et
	# une victoire ne doivent jamais partager la même catégorie de résultat.
	var limited := Sim.run_one(2,0,"intermediate",false,0,version)
	assert(limited.result == "limit" and not limited.won)
	var stats := Sim.cohort("intermediate","rogue")
	Sim.add_result(stats,limited)
	assert(stats.limits == 1 and stats.wins == 0 and stats.deaths.is_empty())
	var row := limited.duplicate(true)
	row.result = "death"
	row.depth = 8
	Sim.add_result(stats,row)
	row.result = "complete"
	row.won = true
	row.depth = 15
	Sim.add_result(stats,row)
	assert(stats.starts == 3 and stats.half == 2+int(limited.depth >= 8))
	assert(stats.arrivals == 1+int(limited.depth == 15) and stats.wins == 1 and stats.deaths == {8:1})
	assert(stats.finals == {limited.boss:{"starts":3,"arrivals":stats.arrivals,"wins":1}})
	return true
