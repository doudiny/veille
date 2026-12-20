extends RefCounted

const C = preload("res://src/combat.gd")
const S = C.Statuses
const Store = preload("res://src/profile_store.gd")
const Rules = preload("res://src/departure.gd")

static func fight(n := 9, count := 3, hero := 0) -> C:
	var choices := Rules.generate(n)
	var run := Rules.start(n,choices.classes[hero],choices.artifacts[1])
	run.formation = C.Formation.scenario(count)
	return C.new(run,n)

static func finish(f: C) -> bool:
	for i in 6:
		if not f.formation.phase:
			return true
		assert(f.advance_enemy())
	return not f.formation.phase

static func save(f: C, path: String) -> C:
	var store := Store.new(path)
	var book := store.load_profile()
	var initial := C.new(f._start,f._seed,f.deck)
	assert(book.begin(f._start,initial))
	initial.restore(f.snapshot(),f.metrics)
	assert(book.record(initial) and store.save(book))
	var loaded := Store.new(path).load_profile()
	assert(not loaded.active.is_empty())
	var copy: C = loaded.resume().combat
	assert(copy.snapshot() == f.snapshot() and book.document() == loaded.document())
	return copy

static func positions() -> bool:
	for hero in 3:
		for count in range(1,6):
			var f := fight(9,count,hero)
			var before := f.snapshot()
			assert(f.living_targets().size() == count)
			for card in f.hand:
				for target in f.living_targets():
					f.preview(card,target)
			assert(f.snapshot() == before and f.end_turn() and finish(f))
			f.restart()
			assert(f.snapshot() == before)
	var f := fight(9,5)
	var field := f.formation
	var before := f.snapshot()
	assert(field.spawn("watcher").is_empty() and f.snapshot() == before)
	assert(not f.play(7) and not f.play(7,"absent") and f.snapshot() == before)
	assert(f.play(7,"foe_5"))
	var a: Dictionary = field.units[0]
	var b: Dictionary = field.units[4]
	assert(a.model == b.model and a.hp == 18 and a.statuses.is_empty() and b.hp == 13)
	S.apply(b.statuses,"poison",2,S.PLAYER)
	var dex: int = f.stats().dexterity
	assert(f.steal("dexterity",2,a.id,"Drain") == 2 and f.steal("dexterity",3,b.id,"Drain") == 3)
	b.hp = 1
	assert(f.play(0,b.id) and f.stats().dexterity == dex-2 and f.gold == 50)
	assert(a.statuses.is_empty() and not f.play(1,b.id))
	var replacement := field.spawn("helper",a.id)
	assert(replacement.slot == 4 and replacement.id != b.id and replacement.statuses.is_empty())
	assert(f.living_targets() == ["foe_1","foe_2","foe_3","foe_4","foe_6"])
	return true

static func phases(path: String) -> bool:
	var f := fight(9,5)
	var field := f.formation
	var preview := field.intentions({},5,0)
	assert(preview.foe_1.loss == 0 and preview.foe_3.damage == 9 and preview.foe_3.loss == 8)
	assert(preview.foe_4.block == 5 and preview.foe_5.damage == 6)
	field.units[1].hp = 1
	assert(f.play(0,"foe_2") and field.intentions({},0,0).foe_3.damage == 6)
	f = fight(9,5)
	field = f.formation
	S.apply(f.player_statuses,"resistance",2,S.PLAYER)
	assert(f.play(7,"foe_5") and f.end_turn())
	assert(f.advance_enemy() and f.advance_enemy() and not f.end_turn() and not f.play(1,"foe_5"))
	assert(field.pending == ["foe_3","foe_4","foe_5"])
	var other := save(f,path.path_join("phase"))
	assert(other.advance_enemy() and other.last_enemy_hit.actor == "foe_3")
	assert(finish(f) and finish(other) and f.snapshot() == other.snapshot() and f.metrics == other.metrics)
	assert(f.player_statuses.resistance.value == 1 and field.units[4].statuses.contract.value == 1)
	assert(field.units[3].block == 5 and field.intentions({},0,0).foe_4.hits == 3)
	assert(f.end_turn() and finish(f) and not field.units[4].statuses.has("contract"))
	f = fight()
	var victim: Dictionary = f.formation.units[0]
	assert(f.play(7,victim.id))
	S.apply(victim.statuses,"poison",13,S.PLAYER)
	assert(f.end_turn() and f.advance_enemy() and f.metrics.damage_taken == 0 and f.energy_credit == 1)
	assert(f.formation.spawn("helper").slot == 0)
	other = save(f,path.path_join("poison"))
	assert(finish(other) and other.metrics.damage_taken == 9 and other.energy == 4 and other.gold == 50)
	assert(other.end_turn() and finish(other) and other.energy == 3 and other.metrics.kills == 1)
	f = fight(9,5)
	f.hp = 1
	assert(f.end_turn() and f.advance_enemy() and f.outcome == C.Outcome.DEFEAT and not f.advance_enemy())
	assert(f.formation.units[1].action == 0)
	return true

# Modèles de laboratoire privés. Aucun ajout aux catalogues de départ.
static func series(mode: String, n := 9) -> C:
	var f := fight(n,2)
	f.catalog = f.catalog.duplicate(true)
	var model: Dictionary = f.catalog.models["rogue.precise"]
	model.erase("critical")
	model.target = mode
	model.effects = []
	for i in 3:
		model.effects.append({"op":"damage","value":{"base":5}})
	f.hand.assign([8,0])
	f.draw_pile.assign([1,2,3,4,5,6,7,9])
	return f

static func impacts() -> bool:
	var f := series("single_enemy")
	assert(f.play(8) and f.play(0,"foe_2"))
	assert(f.resolved_hits.map(func(h): return h.amount) == [8,5,5])
	f = series("single_enemy")
	f.formation.units[0].hp = 7
	assert(f.play(8) and f.play(0,"foe_1"))
	assert(f.metrics.damage_dealt == 7 and f.resolved_hits.size() == 1 and f.formation.units[1].hp == 38)
	f = series("random_enemy")
	for unit in f.formation.units:
		unit.hp = 5
	assert(f.play(0) and f.metrics.kills == 2 and f.resolved_hits[0].target_id != f.resolved_hits[1].target_id)
	f = series("all_enemies")
	assert(f.play(8) and f.play(0))
	assert(f.resolved_hits.map(func(h): return h.amount) == [8,8,5,5,5,5])
	for n in [15,3]:
		f = series("all_enemies",n)
		for unit in f.formation.units:
			unit.hp = 5
			S.apply(unit.statuses,"contract",2,S.PLAYER)
		var extra := f.formation.spawn("helper","foe_1")
		S.apply(extra.statuses,"contract",2,S.PLAYER)
		var book := Store.Chronicle.new()
		assert(book.begin(f._start,f) and f.play(0))
		assert(f.outcome == C.Outcome.VICTORY and f.gold == (30 if n == 3 else 20) and f.energy == 4)
		assert(f.metrics.kills == 2 and f.living_targets().is_empty() and book.record(f) and not book.record(f))
		assert(book.profile.kills == 2 and book.profile.duel_wins == 1)
	f = fight(9,1)
	for i in 2:
		var summon := f.formation.spawn("helper","foe_1")
		S.apply(summon.statuses,"contract",2,S.PLAYER)
	f.formation.units[0].hp = 1
	assert(f.play(0,"foe_1") and f.living_targets().is_empty() and f.metrics.kills == 1 and f.gold == 40)
	f = fight(9,2)
	var pet := f.formation.spawn("helper","foe_1")
	pet.hp = 5
	f.formation.units[0].hp = 1
	assert(f.play(0,"foe_1") and pet.hp == 5 and f.play(7,pet.id) and f.gold == 40 and f.energy == 1)
	return true

static func spells(path: String) -> bool:
	for count in [1,2,3]:
		var f := fight(4,count,1)
		f.formation.units[0].hp = 5
		assert(f.play(7,"foe_1") and f.play(0,"foe_1"))
		if count == 1:
			assert(f.outcome == C.Outcome.VICTORY and not f.end_turn() and f.casting.choice.is_empty())
			continue
		if count == 3:
			assert(f.formation.spawn("helper").slot == 0)
		assert(f.end_turn() and finish(f))
		if count == 2:
			assert(f.formation.units[1].hp == 22 and f.hand.size() == 5)
		else:
			assert(f.casting.choice.kind == "target" and f.hand.is_empty() and f.formation.units[0].hp == 15)
			var other := save(f,path.path_join("redirect"))
			assert(not other.choose_target("foe_1") and other.choose_target("foe_2"))
			assert(other.formation.units[1].hp == 22 and other.energy == 3 and other.metrics.cards_played == 2)
			assert(other.hand.size() == 5 and not other.choose_target("foe_3"))
	return true

static func more_cases(path: String) -> bool:
	# Cinq exemplaires d'un même modèle, sans dépendance entre position et identité.
	var f := fight(9,5)
	f.formation.reset(["helper","helper","helper","helper","helper"],9)
	for unit in f.formation.units:
		assert(f.preview(7,unit.id).damage == 5)
	assert(f.play(7,"foe_5") and f.formation.units[4].hp == 10)
	assert(f.formation.units.slice(0,4).all(func(u): return u.hp == 15 and u.statuses.is_empty()))
	var state := f.snapshot()
	assert(C.Formation.valid(state.formation))
	state.formation.units[3].id = "foe_2"
	assert(not C.Formation.valid(state.formation))
	var book := Store.Chronicle.new()
	f = fight(9,3)
	assert(book.begin(f._start,f) and f.play(7,"foe_1") and book.record(f))
	var previous := book.document().duplicate(true)
	book.replay(f)
	assert(f.gold == 40 and f.formation.units[0].statuses.is_empty() and f.play(7,"foe_3"))
	assert(not book.record(f) and previous == book.document())
	f = fight(4,3,1)
	var extra := C.Instance.create(f.deck,"mage.explosion")
	f.hand.append(extra)
	f.formation.units[0].hp = 1
	assert(f.play(7,"foe_1") and f.play(extra,"foe_2") and f.play(0,"foe_1"))
	assert(f.end_turn() and finish(f) and f.casting.choice.kind == "target")
	f = save(f,path.path_join("queue"))
	assert(f.choose_target("foe_3") and f.resolved_hits.size() == 2)
	assert(f.resolved_hits[0].target_id == "foe_3" and f.resolved_hits[1].target_id == "foe_2")
	assert(f.formation.units[1].hp == 22 and f.hand.size() == 5 and f.metrics.cards_played == 3)
	return true

static func check(directory: String) -> bool:
	assert(positions() and phases(directory) and impacts() and spells(directory) and more_cases(directory))
	print("OK / Groupes 1–5, trois classes, intentions, vagues, crédits, reprise par acteur et reciblage")
	return true
