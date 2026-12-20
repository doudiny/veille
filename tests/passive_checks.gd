extends RefCounted

const Rules = preload("res://src/departure.gd")
const Combat = preload("res://src/combat.gd")
const Passives = preload("res://src/passives.gd")
const Chronicle = preload("res://src/chronicle.gd")
const Store = preload("res://src/profile_store.gd")

# Les graines de référence couvrent les cinq couples du Guerrier.
static func _run(seed_value: int, artifact := 1) -> Dictionary:
	var choices := Rules.generate(seed_value)
	return Rules.start(seed_value, choices.classes[2], choices.artifacts[artifact])

static func _hand(fight: Combat, cards: Array) -> void:
	fight.hand.assign(cards)
	fight.discard.clear()
	fight.draw_pile.assign(range(10))
	for card in cards:
		fight.draw_pile.erase(card)

static func _catalog_checks() -> bool:
	var choices := Rules.generate(1)
	var rows: Array = JSON.parse_string(FileAccess.get_file_as_string("res://data/passives.json"))
	var catalog := Passives.index(rows, choices.classes, choices.races)
	assert(catalog.size() == 15)
	var active := []
	for hero in choices.classes:
		for race in choices.races.values():
			var id: String = hero.id + "." + race.id
			assert(catalog.has(id) == race.initial)
			if race.initial:
				assert(not "{" in Passives.description(catalog[id]))
				if not catalog[id].has("requires"):
					active.append(id)
	active.sort()
	assert(active == ["mage.dwarf", "mage.elf", "mage.goblin", "mage.human", "mage.orc", "rogue.dwarf", "rogue.elf", "rogue.goblin", "rogue.orc", "warrior.dwarf", "warrior.elf", "warrior.goblin", "warrior.human", "warrior.orc"])
	assert(Passives.index(rows + [rows[0]], choices.classes, choices.races).is_empty())
	var last: Dictionary = rows.pop_back()
	assert(Passives.index(rows, choices.classes, choices.races).is_empty())
	last.id = "mage.unknown"
	assert(Passives.index(rows + [last], choices.classes, choices.races).is_empty())
	for i in 100:
		for hero in Rules.generate(i, ["race.vampire"]).classes:
			var definition := Passives.for_hero(hero)
			if hero.race_id == "vampire":
				assert(definition.is_empty())
			else:
				assert(definition.id == hero.id + "." + hero.race_id)
	return true

static func run_checks(directory: String) -> bool:
	assert(_catalog_checks())
	var store := Store.new(directory.path_join("passives"))
	var book := store.load_profile()
	var human := _run(2)
	var fight := Combat.new(human, 2, {}, Combat.Catalog.revision(1))
	assert(fight.passive_id == "warrior.human")
	_hand(fight, [4, 0, 1, 8, 5])
	assert(book.begin(human, fight))
	var before := fight.snapshot()
	assert(fight.preview(8).cost == 1 and fight.preview(0).cost == 0)
	assert(not fight.play(-1) and not fight.play(9) and fight.snapshot() == before)
	assert(fight.play(4) and fight.energy == 2)
	assert(fight.preview(0).cost == 0 and fight.play(0) and fight.energy == 2)
	assert(fight.preview(1).cost == 1 and book.record(fight) and store.save(book))
	book = store.load_profile()
	fight = book.resume().combat
	assert(fight.preview(1).cost == 1 and fight.play(1) and fight.energy == 1)
	assert(fight.end_turn())
	for card in fight.hand:
		assert(fight.preview(card).cost == fight.model_for(card).cost)
	assert(book.abandon())

	var elf := _run(1, 0)
	fight = Combat.new(elf, 1, {}, Combat.Catalog.revision(1))
	assert(fight.passive_id == "warrior.elf" and fight.hand.size() == 5)
	fight.block = 6
	assert(fight.end_turn() and fight.hand.size() == 6 and fight.block == 0)
	fight.restart()
	fight.block = 5
	assert(fight.end_turn() and fight.hand.size() == 5 and fight.hp == elf.max_hp - 1)
	elf = _run(1)
	fight = Combat.new(elf, 1, {}, Combat.Catalog.revision(1))
	assert(book.begin(elf, fight) and fight.hand.size() == 6)
	for card in fight.hand.duplicate():
		if fight.preview(card).id == "bash":
			assert(fight.play(card))
	assert(fight.end_turn() and fight.hand.size() == 5)
	assert(fight.play(fight.hand[0]) and fight.block == 7)
	assert(fight.hp == 52 and fight.energy == 2 and fight.enemy_hp == 11)
	assert(book.record(fight) and store.save(book))
	book = store.load_profile()
	var restored: Combat = book.resume().combat
	assert(restored.snapshot() == fight.snapshot() and restored.passive_id == "warrior.elf")
	assert(book.abandon())

	for remainder in [7, 2, 0]:
		fight = Combat.new(_run(6), 6, {}, Combat.Catalog.revision(1))
		assert(fight.passive_id == "warrior.dwarf" and fight.block == 0)
		fight.block = 6 + remainder
		assert(fight.end_turn() and fight.block == mini(4, remainder))
		assert(fight.metrics.blocked == 6 and fight.end_turn() and fight.block == 0)

	var orc := _run(3)
	fight = Combat.new(orc, 3, {}, Combat.Catalog.revision(1))
	assert(fight.passive_id == "warrior.orc")
	var reference := orc.duplicate(true)
	reference.passive_id = ""
	var plain := Combat.new(reference, 3, {}, Combat.Catalog.revision(1))
	assert(plain.hand == fight.hand)
	_hand(plain, [0, 1, 2, 4, 8])
	assert(plain.play(0) and plain.play(1) and plain.play(2))
	_hand(fight, [0, 1, 2, 4, 8])
	assert(book.begin(orc, fight))
	var damage := Rules.damage(orc.hero)
	assert(fight.preview(0).damage == damage and fight.play(0))
	assert(fight.preview(8).damage == 8)
	assert(book.record(fight) and store.save(book))
	book = store.load_profile()
	fight = book.resume().combat
	assert(fight.preview(1).damage == damage + 2 and fight.play(1))
	assert(not fight.play(8) and fight.preview(2).damage == damage + 4)
	assert(fight.play(2) and fight.enemy_hp == 38 - 3 * damage - 6)
	assert(plain.enemy_hp - fight.enemy_hp == 6)
	assert(fight.end_turn() and fight.effects.streak == 0)
	var permanent := JSON.stringify(book.document())
	book.replay(fight)
	_hand(fight, [0, 4, 1, 2, 8])
	assert(fight.preview(0).damage == damage and fight.play(0) and fight.play(4))
	assert(fight.preview(1).damage == damage and not book.record(fight))
	assert(JSON.stringify(book.document()) == permanent)
	var original: Combat = book.resume().combat
	assert(original.preview(1).damage == damage + 2 and book.abandon())

	var goblin := _run(4)
	fight = Combat.new(goblin, 4, {}, Combat.Catalog.revision(1))
	assert(fight.passive_id == "warrior.goblin" and fight.effects.effect == "debuff_damage")
	assert("Actif" == Passives.status(Passives.for_hero(goblin.hero)))
	_hand(fight, [0, 1])
	assert(fight.play(0) and fight.preview(1).damage == Rules.damage(goblin.hero))

	# Une entrée v1 avec race, créée avant les passifs, reste strictement inchangée.
	var old := Chronicle.new()
	fight = Combat.new(human, 2, {}, Combat.Catalog.revision(1))
	assert(old.begin(human, fight))
	old.history[0].erase("passive_id")
	old.active.combat.erase("passive_state")
	var legacy := JSON.stringify(old.history)
	assert(store.save(old))
	old = store.load_profile()
	fight = old.resume().combat
	assert(fight.passive_id.is_empty() and not fight.snapshot().has("passive_state"))
	_hand(fight, [0, 1])
	assert(fight.preview(0).cost == 1)
	old.replay(fight)
	assert(fight.passive_id.is_empty() and JSON.stringify(old.history) == legacy)
	preload("res://tests/save_checks.gd").clean(store.path)
	print("OK / 15 passifs, 14 effets actifs, reprise et anciens duels")
	return true
