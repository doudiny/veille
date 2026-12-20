extends RefCounted

const Combat = preload("res://src/combat.gd")
const Rules = preload("res://src/departure.gd")
const Store = preload("res://src/profile_store.gd")
const S = Combat.Statuses
const Effects = Combat.Effects
const Instance = Combat.Instance
const CLASS_CARDS = ["warrior.sword", "warrior.sword", "warrior.sword", "warrior.sword",
	"warrior.guard", "warrior.guard", "warrior.guard", "warrior.heavy", "warrior.taunt"]

static func run(n: int) -> Dictionary:
	var choices := Rules.generate(n)
	return Rules.start(n, choices.classes[2], choices.artifacts[1])

static func _validation() -> bool:
	var cards: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/cards/prototype_v2.json"))
	var deck: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/decks/prototype_v2.json"))
	assert(not Combat.Catalog.parse(cards, deck, 2).has("error"))
	for change in ["race", "draw", "condition", "bonus", "count"]:
		var models := cards.duplicate(true)
		var template := deck.duplicate(true)
		match change:
			"race": models.cards.pop_back()
			"draw": models.cards[4].effects[1].when = "critical"
			"condition": models.cards[5].effects[1].when = "unknown"
			"bonus": models.cards[7].effects[0].unarmored_bonus = 1.5
			"count": template.cards[0].count = 5
		assert(Combat.Catalog.parse(models, template, 2).has("error"))
	return true

static func _starts() -> bool:
	var counts := {}
	for n in range(1, 101):
		var start := run(n)
		var f := Combat.new(start, n)
		var race: String = start.hero.race_id
		var id: String = Rules.generate(n).races[race].card_id
		counts[race] = counts.get(race, 0) + 1
		assert(f.deck.catalog_version == 2 and f.deck.next_instance_id == 10)
		assert(f.deck.instances.map(func(item): return item.card_id) == CLASS_CARDS + [id])
		assert(f.deck.instances.map(func(item): return item.instance_id) == range(10))
		assert(f.hand.size() == 6 and Instance.valid(f.deck, f.catalog))
		var opening := f.snapshot()
		assert(f.play(f.hand.front()) and f.end_turn())
		f.restart()
		assert(f.snapshot() == opening)
	assert(counts.size() == 5 and counts.values().min() > 1)
	var f := Combat.new(run(5), 5)
	f._start.hero.stats = { "strength":15, "vitality":14, "charisma":12, "luck":9 }
	f.hand.assign([0,4,7,8,9])
	f.draw_pile.assign([1,2,3,5,6])
	assert(f.preview(0).damage == 9 and f.preview(0).cost == 1)
	assert(f.preview(4).block == 7 and f.preview(4).cost == 1)
	assert(f.preview(7).damage == 16 and f.preview(7).cost == 2)
	assert(f.preview(8).block == 2 and f.preview(8).cost == 1)
	assert(f.play(8) and f.block == 2 and f.intention() == 4 and f.preview(0).damage == 12)
	assert(f.play(7) and f.enemy_hp == 19 and f.energy == 0)
	return true

# Activation locale de trois définitions en attente, sans rendre ces classes jouables.
static func _profiles() -> bool:
	var expected := {"human":[5,6,5], "elf":[6,5,6], "dwarf":[13,11,11],
		"orc":[9,7,7], "goblin":[3,4,4]}
	var choices := Rules.generate(1)
	var catalog := Combat.Catalog.current()
	var classes := ["warrior","mage","rogue"]
	for hero in choices.classes:
		for race in expected:
			var origin: Dictionary = choices.races[race]
			var stats := Rules.Races.final_stats(hero.base, origin.modifiers)
			var model: Dictionary = catalog.models[origin.card_id]
			assert(not model.has("class_id") and model.is_read_only())
			assert(model.cost == (2 if race == "dwarf" else 1))
			assert(model.type == ("skill" if race in ["human","dwarf"] else "attack"))
			var plan := Combat.Resolver.plan(model, stats, 1, Effects.new({}))
			assert(plan.has("critical") == (race == "elf"))
			assert(plan.damage + plan.block == expected[race][classes.find(hero.id)])
			if race == "orc":
				assert(Combat.Resolver.plan(model, stats, 0, Effects.new({})).damage == plan.damage + 4)
			var id: String = hero.id + "." + race
			if id in ["mage.orc", "mage.dwarf", "rogue.elf"]:
				var def: Dictionary = Combat.Passives.catalog()[id].duplicate()
				if id == "rogue.elf":
					assert(def.erase("requires"))
				else:
					assert(not def.has("requires"))
				var active := Combat.Resolver.plan(model, stats, 0, Effects.new(def))
				match id:
					"mage.orc": assert(active.damage == 13)
					"mage.dwarf": assert(active.block == 15)
					"rogue.elf": assert(active.critical.chance == plan.critical.chance + 10)
	return true

static func _effects() -> bool:
	var human := Combat.new(run(16), 16)
	human.discard.assign(human.draw_pile)
	human.draw_pile.clear()
	assert(human.play(9) and human.block == 5 and human.hand.size() == 6)
	assert(human.discard.is_empty() and human.draw_pile.size() == 4)
	assert(not human.effects.discount_used and human.preview(0).cost == 0)
	var orc := Combat.new(run(3), 3)
	orc.block = 1
	assert(orc.preview(9).damage == 9)
	orc.block = 0
	assert(orc.preview(9).damage == 13 and orc.play(0))
	assert(orc.preview(9).damage == 15 and orc.play(9) and orc.preview(3).bonus_damage == 4)
	assert(orc.play(4) and orc.effects.streak == 0)
	for luck in [9,10]:
		var goblin := Combat.new(run(5), 5)
		goblin._start.hero.stats.luck = luck
		var seed_before := goblin._crit_rng.state
		assert(goblin.preview(9).damage == luck - 3 and goblin.enemy_statuses.is_empty())
		S.apply(goblin.enemy_statuses, "poison", 2, S.PLAYER)
		assert(goblin.preview(9).bonus_damage == 3 and goblin.play(9))
		assert(goblin.last_damage.amount == luck - 3 and goblin.enemy_statuses.has("weakness"))
		assert(goblin._crit_rng.state == seed_before and not goblin.last_damage.critical)
	var dwarf := Combat.new(run(11), 11)
	dwarf._start.hero.stats.vitality = 16
	assert(dwarf.play(9) and dwarf.block == 13)
	var hit := S.damage(24, S.ATTACK, {}, dwarf.player_statuses)
	dwarf._hit(S.PLAYER, hit, S.ATTACK, S.ENEMY)
	assert(hit == 18 and dwarf.last_damage.hp_lost == 5)
	return true

static func _moon(directory: String) -> bool:
	for n in [10,90]:
		var start := run(n)
		var f := Combat.new(start, n)
		var store := Store.new(directory.path_join("moon_%d" % n))
		var book := store.load_profile()
		assert(book.begin(start, f) and store.save(book))
		var before := f.snapshot()
		for i in 100:
			assert(f.preview(9).critical.chance == (19 if n == 90 else 18))
		assert(f.snapshot() == before)
		var expected := RandomNumberGenerator.new()
		expected.state = f._crit_rng.state
		var critical: bool = expected.randi_range(1,100) <= f.preview(9).critical.chance
		assert(critical == (n == 90))
		var loaded := store.load_profile()
		var resumed: Combat = loaded.resume().combat
		assert(resumed.play(9) and f.play(9) and f.last_damage.critical == critical)
		assert(f._crit_rng.state == expected.state and resumed.snapshot() == f.snapshot())
		assert(f.hand.size() == (6 if critical else 5))
		assert(loaded.record(resumed) and store.save(loaded))
		var after: Combat = store.load_profile().resume().combat
		assert(after.snapshot() == f.snapshot() and after.end_turn() and f.end_turn())
		assert(after.snapshot() == f.snapshot())
		loaded.replay(resumed)
		assert(resumed.snapshot() == before and not loaded.record(resumed))
		preload("res://tests/save_checks.gd").clean(store.path)
	# Chance nulle simulée par une règle de test, hors catalogue de production.
	for chance in [0,100]:
		var sandbox := Combat.Catalog.current().duplicate(true)
		sandbox.models["race.ancestral_grace"].critical = {"base_chance":chance}
		var f := Combat.new(run(10), 10, {}, sandbox)
		var pacts := preload("res://tests/power_checks.gd").scenario()
		for id in [0,1]:
			var pact: Dictionary = pacts.models[pacts.order[id]]
			f.effects.pacts.append(Effects.pact_source(pact, id))
		var rng := f._crit_rng.state
		var plan := f.preview(9)
		assert(plan.critical.chance == chance and plan.damage == 8)
		assert(f.play(9) and f._crit_rng.state == rng)
		assert(f.block == (4 if chance else 0) and f.hand.size() == (6 if chance else 5))
		assert(f.last_damage.amount == (16 if chance else 8))
	return true

static func _copies(directory: String) -> bool:
	var start := run(11)
	var f := Combat.new(start, 11)
	var id := Instance.create(f.deck, f.model_for(9).id)
	assert(id == 10)
	f.hand.append(id)
	f.deck.instances[id].upgrade_id = "test.upgrade"
	assert(f.deck.instances[9].upgrade_id == null and f.model_for(id) == f.model_for(9))
	var store := Store.new(directory.path_join("copies"))
	var book := store.load_profile()
	assert(book.begin(start, f))
	assert(f.play(9))
	f.energy = 2
	assert(f.play(id) and f.block == 24 and f.player_statuses.resistance.value == 1)
	assert(f.intention() == 4 and S.damage(24, S.ATTACK, {}, f.player_statuses) == 18)
	assert(book.record(f) and store.save(book))
	var restored: Combat = store.load_profile().resume().combat
	assert(restored.deck == f.deck and restored.snapshot() == f.snapshot())
	f.deck.instances[id].card_id = "warrior.guard"
	assert(f.model_for(9).id == "race.stone_skin" and f.model_for(id).id == "warrior.guard")
	f.deck.instances.remove_at(9)
	f.discard.erase(9)
	assert(book.record(f) and store.save(book))
	restored = store.load_profile().resume().combat
	assert(restored.model_for(id).id == "warrior.guard" and restored.passive_id == "warrior.dwarf")
	restored.restart()
	assert(9 not in restored.hand + restored.draw_pile and id in restored.hand + restored.draw_pile)
	assert(Instance.create(restored.deck, "race.stone_skin") == 11)
	preload("res://tests/save_checks.gd").clean(store.path)
	return true

static func check(directory: String) -> bool:
	assert(_validation() and _starts() and _profiles() and _effects() and _moon(directory) and _copies(directory))
	print("OK / 100 départs Guerrier, 15 profils, pioche, critique unique, Pactes, copies et reprise")
	return true
