extends RefCounted

const Combat = preload("res://src/combat.gd")
const Rules = preload("res://src/departure.gd")
const Store = preload("res://src/profile_store.gd")
const S = Combat.Statuses

static func _run() -> Dictionary:
	var options := Rules.generate(5)
	return Rules.start(5, options.classes[2], options.artifacts[1])

static func _fight() -> Combat:
	return Combat.new(_run(), 5, {}, preload("res://tests/fixtures/modifier_actions.gd").scenario())

static func _save(directory: String, f: Combat) -> Combat:
	var store := Store.new(directory)
	store.scenario = f.catalog
	var book := store.load_profile()
	var live := Combat.new(f._start, 5, {}, f.catalog)
	assert(book.begin(f._start, live))
	live.restore(f.snapshot(), f.metrics)
	assert(book.record(live) and store.save(book))
	var reader := Store.new(directory)
	reader.scenario = f.catalog
	var loaded := reader.load_profile()
	assert(not reader.locked and not loaded.active.is_empty())
	var other: Combat = loaded.resume(reader.scenario).combat
	assert(other.snapshot() == f.snapshot() and other.stats() == f.stats())
	assert(other.metrics == f.metrics and other.deck == f.deck)
	preload("res://tests/save_checks.gd").clean(store.path)
	return other

static func _theft(directory: String) -> bool:
	for first in ["watcher.1","watcher.2"]:
		var f := _fight()
		f._start.hero.stats.strength = 5
		assert(f.steal("strength", 4, "watcher.1", "Drain") == 4)
		assert(f.intention() == 9 and f.stats().strength == 1)
		f = _save(directory.path_join("one_" + first), f)
		assert(f.steal("strength", 4, "watcher.2", "Drain") == 1)
		assert(f.steal("strength", 4, "watcher.1", "Drain") == 0)
		assert(f.stats().strength == 0 and f.intention() == 9)
		assert(f.modifiers.held("watcher.1","Autre","strength") == 0)
		f = _save(directory.path_join("two_" + first), f)
		f.modifiers.release(first)
		var second := "watcher.2" if first == "watcher.1" else "watcher.1"
		assert(f.stats().strength == (4 if first == "watcher.1" else 1))
		assert(f.intention() == (5 if first == "watcher.1" else 9))
		assert(f.modifiers.held(second,"Drain","strength") == 5 - f.stats().strength)
		f.modifiers.release(second)
		assert(f.stats().strength == 5 and f.intention() == 5)
	return true

static func _health(directory: String) -> bool:
	var start := _run()
	start.hero.stats.vitality = 10
	start.max_hp = 50
	var f := Combat.new(start, 5)
	for sample in [[48,0,44], [48,10,34], [30,0,30]]:
		f.restart()
		f.hp = sample[0]
		assert(f.steal("vitality", 3, "A", "Drain") == 3)
		assert(f.max_hp() == 44 and f.hp == mini(sample[0],44) and f.stats().vitality == 7)
		assert(f.last_damage.is_empty() and f.metrics.damage_taken == 0)
		if sample[1]:
			f._hit(S.PLAYER, sample[1], S.ATTACK, S.ENEMY)
		f.modifiers.release("A")
		assert(f.max_hp() == 50 and f.hp == sample[2])
	f.hp = 30
	f.block = 3
	f.modifiers.add("vitality",3,"combat","Protection")
	assert(f.modifiers.temporary_hp() == 6 and f.hp == 30 and f.max_hp() == 50)
	f._hit(S.PLAYER,11,S.ATTACK,S.ENEMY)
	assert(f.hp == 28 and f.block == 0 and f.modifiers.temporary_hp() == 0)
	assert(f.last_damage.temporary == 6 and f.metrics.blocked == 3 and f.metrics.damage_taken == 2)
	f.restart()
	f.hp = 30
	f.modifiers.add("vitality",3,"combat","Protection")
	f.block = 3
	f.sacrifice(3)
	assert(f.hp == 27 and f.modifiers.temporary_hp() == 6 and f.block == 3)
	f.sacrifice(27)
	assert(f.outcome == Combat.Outcome.DEFEAT and f.modifiers.temporary_hp() == 0)
	f = _fight()
	f.modifiers.add("vitality",1,"turn","Éphémère")
	assert(f.play(4) and f.modifiers.temporary_hp() == 8 and f.incoming_damage() == 0)
	assert(f.end_turn() and f.modifiers.temporary_hp() == 3)
	f = _save(directory.path_join("reserve"),f)
	assert(f.modifiers.temporary_hp() == 3 and f.incoming_damage() == 2)
	assert(f.end_turn() and f.hp == 56 and f.modifiers.temporary_hp() == 0)
	return true

static func _pacts(directory: String) -> bool:
	var f := _fight()
	var opening := f.snapshot()
	assert(f.stats().luck == 12 and f.preview(1).critical.chance == 34)
	assert(f.play(5) and not f.play(5) and f.preview(1).critical.chance == 48)
	f = _save(directory.path_join("favor"), f)
	assert(f.play(7) and f.stats().luck == 16 and f.exhausted == [5,7])
	assert(f.energy == 1 and not f.preview(0).has("critical"))
	f = _save(directory.path_join("both"), f)
	var before := f.snapshot()
	for i in 100:
		assert(f.preview(1).critical.chance == 62)
	assert(f.snapshot() == before)
	var rng := RandomNumberGenerator.new()
	rng.state = f._crit_rng.state
	var crit := rng.randi_range(1,100) <= 62
	assert(f.play(1) and f.last_damage.critical == crit and f._crit_rng.state == rng.state)
	assert(f.hand.size() == (4 if crit else 3))
	f.restart()
	assert(f.snapshot() == opening and f.stats().luck == 12)
	assert(f.play(6) and f.stats().strength == 18 and f.preview(0).damage == 10)
	assert(f.end_turn() and f.play(10) and f.stats().strength == 19)
	assert(f.play(9) and f.stats().dexterity == 12 and f.play(3) and f.stats().intelligence == 7)
	assert(f.end_turn() and f.stats().strength == 20)
	f = _save(directory.path_join("growth"),f)
	assert(f.end_turn() and f.stats().strength == 21)
	f.steal("strength",3,"watcher.1","Drain")
	f.enemy_hp = 1
	S.apply(f.enemy_statuses, "poison", 2, S.PLAYER)
	assert(f.end_turn() and f.outcome == Combat.Outcome.VICTORY)
	assert(f.stats().strength == 15 and f.stats().luck == 12 and f.effects.pacts.is_empty())
	var next := _run()
	next.run_modifiers = f.modifiers.snapshot()
	var following := Combat.new(next, 5)
	assert(following.stats().luck == 12 and following.stats().strength == 15)
	return true

static func _durations(directory: String) -> bool:
	var f := _fight()
	f.modifiers.add("strength", 5, "next", "Impulsion")
	f.modifiers.add("strength", -4, "turn", "Entrave")
	assert(f.stats().strength == 16)
	assert(f.exchange("strength","intelligence","A"))
	assert(f.preview(0).damage == 5 and f.stats().intelligence == 16)
	assert(not f.exchange("dexterity","luck","B"))
	f = _save(directory.path_join("swap"), f)
	assert(f.play(6) and f.stats().strength == 8 and f.stats().intelligence == 16)
	assert(f.end_turn() and f.stats().strength == 23 and f.stats().intelligence == 5)
	assert(f.play(8) and f.stats().charisma == 12)
	assert(f.end_turn() and f.stats().strength == 23)
	if 0 not in f.hand:
		assert(f.end_turn())
	assert(0 in f.hand)
	var energy := f.energy
	f.energy = 0
	var before := f.snapshot()
	assert(not f.play(0) and f.snapshot() == before)
	f.energy = energy
	assert(f.preview(0).damage == 12 and f.play(0) and f.stats().strength == 18)
	f.modifiers.add("strength",-99,"turn","Malus")
	assert(f.stats().strength == 0 and f.end_turn() and f.stats().strength == 18)
	f.modifiers.add("luck",100,"combat","Chance")
	assert(f.stats().luck == 112)
	f.restart()
	assert(f.stats().luck == 12 and f.stats().strength == 15 and f.stats().charisma == 9)
	f.modifiers.add("luck",100,"combat","Chance")
	assert(f.preview(1).critical.chance == 100 and not f.preview(0).has("critical"))
	assert(f.play(4) and f.steal("strength",4,"A","Drain") == 4)
	f.sacrifice(f.hp)
	assert(f.stats().strength == 15 and f.stats().luck == 12 and f.effects.pacts.is_empty())
	return true

static func _stacking() -> bool:
	var f := _fight()
	var copy := Combat.Instance.create(f.deck, "test.growth")
	f.hand.assign([10,copy,0])
	f.draw_pile.assign([1,2,3,4,5,6,7,8,9,11])
	assert(f.play(10) and f.play(copy))
	assert(f.stats().strength == 17 and f.end_turn() and f.stats().strength == 19)
	assert(f.end_turn() and f.stats().strength == 21)
	f.restart()
	assert(f.stats().strength == 15)
	f.modifiers.add("strength",-30,"turn","Entrave")
	assert(f.exchange("strength","intelligence","A"))
	assert(f.stats().strength == 5 and f.stats().intelligence == 0)
	assert(f.steal("strength",7,"B","Drain") == 5 and f.stats().strength == 0)
	f.modifiers.release("B")
	assert(f.stats().strength == 5 and f.end_turn() and f.stats().strength == 15)
	var book := Store.Chronicle.new()
	assert(book.begin(f._start,f))
	f.modifiers.add("vitality",3,"turn","Protection")
	f.sacrifice(f.hp)
	assert(book.record(f) and book.profile.deaths == 1 and book.history[0].death_cause == S.SACRIFICE)
	assert(not book.record(f))
	return true

static func _validation() -> bool:
	var f := _fight()
	assert(not Combat.Catalog.current().models.has("neutral.luck"))
	assert(not Combat.Catalog.revision(1).models.has("neutral.luck"))
	for model in f.catalog.models.values():
		if model.id.begins_with("neutral."):
			assert(model.cost == 1 and model.pact.forge_amount == model.pact.amount + 1)
	assert(f.play(4))
	var state := f.snapshot()
	assert(Store._valid_powers(state, f.deck, f.catalog))
	for change in [{"reserve":7},{"amount":4},{"stat":"luck"},{"instance_id":0},{"duration":"run"}]:
		var bad := state.duplicate(true)
		bad.modifiers.sources.back().merge(change,true)
		assert(not Store._valid_powers(bad, f.deck, f.catalog))
	state.erase("modifiers")
	assert(not Store._valid_powers(state, f.deck, f.catalog))
	return true

static func check(directory: String) -> bool:
	assert(_theft(directory) and _health(directory) and _pacts(directory) and _durations(directory) and _stacking() and _validation())
	print("OK / caractéristiques, six Pactes, durées, vols, échange, PV temporaires et reprise")
	return true
