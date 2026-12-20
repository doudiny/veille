extends RefCounted

const Combat = preload("res://src/combat.gd")
const Rules = preload("res://src/departure.gd")
const Store = preload("res://src/profile_store.gd")
const S = Combat.Statuses

# Relais de test uniquement. Une deuxième cible prend la place de la première.
class Relay extends Combat:
	var replacement := {}
	func is_summoned() -> bool:
		return metrics.kills == 2
	func living_targets() -> Array:
		if enemy_hp == 0 and metrics.kills == 1:
			enemy_statuses = replacement
			enemy_hp = 38
		return super.living_targets()

static func start(n: int, artifact := 1) -> Dictionary:
	var options := Rules.generate(n)
	return Rules.start(n, options.classes[0], options.artifacts[artifact])

static func fixed(n := 15, luck := 12) -> Combat:
	var run := start(n)
	run.hero.stats.dexterity = 14
	run.hero.stats.luck = luck
	var f := Combat.new(run, n)
	f.hand.assign([0,1,4,7,8,9])
	f.draw_pile.assign([2,3,5,6])
	return f

static func starts() -> bool:
	var races := {}
	for n in 100:
		for a in 3:
			var run := start(n,a)
			var f := Combat.new(run,n)
			races[run.hero.race_id] = true
			assert(f.deck.catalog_version == 4 and f.deck.deck_id == "prototype.rogue")
			assert(f.hand.size() == (6 if a == 1 else 5) and f.hp == run.max_hp)
			assert(f.gold == (40 if run.hero.race_id == "goblin" else 0))
			assert(f.deck.instances.size() == 10 and f.model_for(9) == Combat.Catalog.current().models[f.catalog.race_cards[run.hero.race_id]])
			var expected := ["rogue.precise","rogue.precise","rogue.precise","rogue.precise",
				"rogue.dodge","rogue.dodge","rogue.dodge","rogue.bounty","rogue.feint"]
			for i in 9:
				assert(f.deck.instances[i].instance_id == i)
				assert(f.model_for(i).id == expected[i])
			f.deck.instances[0].upgrade_id = "test"
			assert(f.deck.instances[1].upgrade_id == null)
			assert(f.end_turn() and f.end_turn())
			var cards := f.hand + f.discard + f.draw_pile
			cards.sort()
			assert(cards == range(10))
	return races.size() == 5

static func cards() -> bool:
	var f := fixed()
	assert(f.preview(0).damage == 6 and f.preview(0).critical_damage == 12 and f.preview(0).critical.chance == 34)
	assert(f.preview(4).block == 6 and f.play(8) and f.hand.size() == 6 and 6 in f.hand)
	assert(f.play(4) and f.block == 6)
	var before := f.snapshot()
	for i in 100:
		assert(f.preview(0).damage == 9 and f.preview(0).critical_damage == 18)
	assert(not f.play(8) and f.snapshot() == before)
	f.energy = 0
	assert(not f.play(0) and f.effects.next_attack == 3)
	f.energy = 2
	assert(f.play(0) and f.last_damage.amount in [9,18] and f.preview(1).damage == 6)
	f = fixed()
	f.hand.append(Combat.Instance.create(f.deck,"rogue.feint"))
	assert(f.play(8) and f.play(10) and f.preview(0).damage == 12 and f.preview(0).critical_damage == 24)
	assert(f.end_turn() and f.effects.next_attack == 0)
	f = fixed(8)
	assert(f.preview(0).critical.chance == 44 and f.preview(9).critical.chance == 44 and not f.preview(7).has("critical"))
	assert(f.play(8) and f.preview(9).damage == 9)
	var rng := RandomNumberGenerator.new()
	rng.state = f._crit_rng.state
	var crit := rng.randi_range(1,100) <= 44
	assert(f.play(9) and f.last_damage.critical == crit and f._crit_rng.state == rng.state)
	assert(f.hand.size() == (6 if crit else 5) and f.effects.next_attack == 0)
	f = fixed(8,22)
	assert(f.preview(9).critical.chance == 100 and f.play(9) and f.hand.size() == 6)
	f = fixed(4)
	assert(f.preview(0).critical_damage == 15 and f.play(8) and f.preview(0).critical_damage == 22)
	var dynamic := fixed()
	assert(dynamic.steal("dexterity", 4, "A", "Drain") == 4)
	assert(dynamic.preview(0).damage == 5 and dynamic.preview(4).block == 5)
	assert(fixed(15,5).preview(0).critical.chance == 15 and fixed(15,22).preview(0).critical.chance == 100)
	f = fixed(4,22)
	assert(f.play(8) and f.play(0) and f.last_damage.amount == 22)
	f = fixed()
	f.discard.assign(f.draw_pile)
	f.draw_pile.clear()
	assert(f.play(8) and f.hand.size() == 6 and f.discard == [8])
	return true

static func contracts() -> bool:
	for n in [15,3]:
		var f := fixed(n)
		f.enemy_hp = 5
		assert(f.play(7) and f.outcome == Combat.Outcome.VICTORY)
		assert(f.energy == 3 and f.gold == (15 if n == 3 else 10) and f.metrics.kills == 1)
		var final := f.snapshot()
		assert(not f.play(0) and not f.end_turn() and f.snapshot() == final)
	var f := fixed()
	# Un bonus de test sur cible affaiblie prouve l’ordre statut puis dégâts.
	f.effects = Combat.Effects.new(Combat.Passives.catalog()["warrior.goblin"])
	assert(f.preview(7).damage == 8 and f.enemy_statuses.is_empty())
	assert(f.play(7) and f.enemy_hp == 30 and S.negative(f.enemy_statuses))
	f = fixed()
	f.enemy_hp = 6
	assert(f.play(7) and f.enemy_hp == 1 and f.gold == 0 and S.negative(f.enemy_statuses))
	assert(f.end_turn() and f.enemy_statuses.contract.value == 1)
	var strike := f.hand.filter(func(i): return i < 4)
	assert(f.play(strike.front()) and f.gold == 10)
	f = fixed(3)
	assert(f.play(7) and f.end_turn() and f.end_turn() and not f.enemy_statuses.has("contract"))
	f._hit(S.ENEMY, 50, S.CARD, S.PLAYER)
	assert(f.gold == 0)
	f = fixed()
	assert(f.play(7) and f.end_turn())
	f.hand.append(Combat.Instance.create(f.deck,"rogue.bounty"))
	assert(f.play(10) and f.enemy_statuses.size() == 1 and f.enemy_statuses.contract.value == 2 and f.gold == 0)
	assert(f.end_turn() and f.enemy_statuses.contract.value == 1 and f.end_turn() and f.enemy_statuses.is_empty())
	f = fixed(3)
	assert(f.play(7) and f.end_turn())
	S.apply(f.enemy_statuses,"poison",40,S.PLAYER)
	assert(f.end_turn() and f.gold == 15 and f.energy_credit == 0 and f.metrics.kills == 1 and f.hp == f.max_hp()-6)
	return true

static func relay(directory: String) -> bool:
	var f := Relay.new(start(9),9)
	assert(f.play(7))
	S.apply(f.enemy_statuses,"poison",40,S.PLAYER)
	S.apply(f.replacement,"contract",1,S.PLAYER)
	assert(f.end_turn() and f.energy == 4 and f.gold == 50 and f.enemy_statuses.is_empty())
	assert(f.end_turn() and f.energy == 3 and f.gold == 50)
	S.apply(f.enemy_statuses,"contract",2,S.PLAYER)
	assert(S.negative(f.enemy_statuses))
	f._hit(S.ENEMY,38,S.CARD,S.PLAYER)
	assert(f.enemy_statuses.is_empty() and f.gold == 50 and f.energy == 3 and f.metrics.kills == 2)
	var g := fixed(3)
	var marked := {}
	S.apply(marked,"contract",2,S.PLAYER)
	g.settle_contract(marked,false,true)
	g.settle_contract(marked,false,true)
	assert(g.gold == 15 and g.energy_credit == 1)
	var copy := preload("res://tests/mage_checks.gd").saved(g,directory.path_join("credit"))
	assert(copy.end_turn() and copy.energy == 4 and copy.energy_credit == 0 and copy.gold == 15)
	assert(copy.end_turn() and copy.energy == 3)
	return true

static func history(directory: String) -> bool:
	var run := start(9)
	var f := Combat.new(run,9)
	var control := Combat.new(run,9)
	var store := Store.new(directory.path_join("purse"))
	var book := store.load_profile()
	assert(book.begin(run,f) and f.gold == 40 and not book.profile.has("gold"))
	for id in [8,7,0,1,-1,2,3]:
		if id == -1:
			assert(f.end_turn() and control.end_turn())
		else:
			assert(f.play(id) and control.play(id))
		assert(f.snapshot() == control.snapshot() and f.metrics == control.metrics)
		assert(book.record(f) and store.save(book))
		book = store.load_profile()
		assert(not store.locked)
		if f.outcome == Combat.Outcome.ACTIVE:
			f = book.resume().combat
			assert(f.snapshot() == control.snapshot())
	assert(book.history.size() == 1 and book.history[0].gold == 50 and book.history[0].bounty_gold == 10)
	assert(book.profile.duel_wins == 1 and book.profile.kills == 1 and not book.record(f))
	var frozen := book.document().duplicate(true)
	book.replay(f)
	assert(f.gold == 40 and f.bounty_gold == 0 and not book.record(f) and book.document() == frozen)
	assert(book.begin(run,f) and book.abandon() and book.profile.abandons == 1)
	f.restart()
	assert(book.begin(run,f))
	while f.outcome == Combat.Outcome.ACTIVE:
		assert(f.end_turn())
	assert(book.record(f) and book.profile.deaths == 1 and store.save(book))
	assert(store.load_profile().history.back().gold == 40)
	return true

static func check(directory: String) -> bool:
	assert(starts() and cards() and contracts() and relay(directory) and history(directory))
	print("OK / Pilleur, 300 départs, critiques, Feinte, Contrat, Poison, bourse, reprise et revanche")
	return true
