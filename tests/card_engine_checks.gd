extends RefCounted

const Combat = preload("res://src/combat.gd")
const Rules = preload("res://src/departure.gd")
const Catalog = Combat.Catalog
const Store = preload("res://src/profile_store.gd")
const Saves = preload("res://tests/save_checks.gd")

static func _catalog() -> bool:
	var cards: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/cards/prototype_v1.json"))
	var deck: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/decks/prototype_v1.json"))
	var current := Catalog.revision(1)
	assert(current.models.size() == 3 and current.models.bash.effects.is_read_only())
	assert(current.order == ["bash","bash","bash","bash","guard","guard","guard","guard","counter","counter"])
	for invalid in [-1, 0.5, "2", true, null, INF, NAN]:
		var copy := cards.duplicate(true)
		copy.cards[0].cost = invalid
		assert(Catalog.parse(copy, deck).has("error"))
	for field in ["factor", "base", "divisor"]:
		var copy := cards.duplicate(true)
		copy.cards[0].effects[0].value[field] = 1.25
		assert(Catalog.parse(copy, deck).has("error"))
	for change in [{"divisor": 0}, {"key":"unknown"}, {"source":"call"}, {"script":"invalid"}]:
		var copy := cards.duplicate(true)
		copy.cards[0].effects[0].value.merge(change, true)
		assert(Catalog.parse(copy, deck).has("error"))
	for change in [{"id":"guard"}, {"target":"self"}, {"type":"unknown"}, {"effects":[]},
			{"effects":[{"op":"unknown","value":{"base":1}}]}, {"unexpected":true}]:
		var copy := cards.duplicate(true)
		copy.cards[0].merge(change, true)
		assert(Catalog.parse(copy, deck).has("error"))
	for change in [{"count":0}, {"count":2.5}, {"card_id":"unknown"}]:
		var copy := deck.duplicate(true)
		copy.cards[0].merge(change, true)
		assert(Catalog.parse(cards, copy).has("error"))
	cards.schema_version = 2
	assert(Catalog.parse(cards, deck).has("error"))
	cards.schema_version = 1
	cards.catalog_version = 2
	assert(Catalog.parse(cards, deck).has("error"))
	deck.catalog_version = 2
	cards.cards.append({
		"id":"test.combo", "name":"Essai", "cost":1.0, "type":"attack", "target":"single_enemy",
		"effects":[{"op":"gain_block", "value":{"base":5}},
			{"op":"damage", "value":{"base":2, "source":"state", "key":"block", "factor":1, "divisor":1}}]})
	deck.cards[0].card_id = "test.combo"
	var parsed := Catalog.parse(cards, deck, 2)
	assert(parsed.models["test.combo"].cost is int and not current.models.has("test.combo"))
	var options := Rules.generate(7)
	var start := Rules.start(7, options.classes[2], options.artifacts[1])
	var fight := Combat.new(start, 7)
	fight.catalog = parsed
	fight.deck = Combat.Instance.initial(parsed)
	fight.block = 3
	var before := fight.snapshot()
	var view := fight.preview(3)
	assert(view.damage == 10 and view.block == 5 and fight.snapshot() == before)
	assert(fight.play(3) and fight.block == 8 and fight.enemy_hp == 28)
	assert(fight.metrics.cards_played == 1 and fight.effects.streak == 1)
	assert(fight.preview(1).damage == 17)
	assert(fight.play(1) and fight.block == 13 and fight.enemy_hp == 11)
	assert(Combat.Instance.create(fight.deck, "guard") == 10 and fight.deck.next_instance_id == 11)
	return true

static func _pure() -> bool:
	for n in [2, 7]:
		var options := Rules.generate(n)
		var start := Rules.start(n, options.classes[2], options.artifacts[1])
		var fight := Combat.new(start, n)
		var control := Combat.new(start, n)
		var before := fight.snapshot()
		for i in 1000:
			for card in fight.hand:
				fight.preview(card)
		assert(fight.snapshot() == before and fight.metrics == control.metrics and fight.deck == control.deck)
		assert(fight.play(fight.hand[0]) and control.play(control.hand[0]))
		assert(fight.snapshot() == control.snapshot() and fight.metrics == control.metrics)
	return true

static func _migration(directory: String) -> bool:
	for n in [1, 2, 7]:
		var store := Store.new(directory.path_join("legacy_%d" % n))
		store.load_profile()
		var original := FileAccess.get_file_as_string("res://tests/fixtures/v1_%d.json" % n)
		Saves._write(store.path, original)
		var book := store.load_profile()
		assert(not store.locked and FileAccess.get_file_as_string(store.path + ".v1") == original)
		var old: Dictionary = JSON.parse_string(original)
		assert(Store._normalize(old))
		assert(book.profile == old.profile and book.history == old.history)
		var fight: Combat = book.resume().combat
		assert(fight.snapshot() == old.active.combat and fight.metrics == old.history[0].metrics)
		assert(fight.deck == Combat.Instance.initial(Catalog.revision(1)))
		assert(JSON.parse_string(FileAccess.get_file_as_string(store.path)).version == 2)
		assert(FileAccess.get_file_as_string(store.path) == FileAccess.get_file_as_string(store.path + ".bak"))
		if n == 1:
			assert(fight.passive_id.is_empty())
		elif n == 2:
			assert(fight.effects.discount_used)
		else:
			assert(fight.effects.streak == 1)
		fight.deck.instances[0].upgrade_id = "spectral_blade"
		fight.deck.instances[1].erase("upgrade_id")
		assert(book.record(fight) and store.save(book))
		var resumed: Combat = store.load_profile().resume().combat
		assert(resumed.deck == fight.deck and resumed.deck.instances[2].upgrade_id == null)
		for i in 3:
			assert(fight.end_turn() and resumed.end_turn() and fight.snapshot() == resumed.snapshot())
		var valid := FileAccess.get_file_as_string(store.path)
		for change in ["catalog_version", "deck_id", "card_id", "instance_id", "pile"]:
			var data: Dictionary = JSON.parse_string(valid)
			assert(Store._normalize(data))
			var deck: Dictionary = data.active.deck
			match change:
				"catalog_version": deck.catalog_version = 999999
				"deck_id": deck.deck_id = "missing"
				"card_id": deck.instances[0].card_id = "missing"
				"instance_id": deck.instances[0].instance_id = 1
				"pile": data.active.combat.hand[0] = data.active.combat.hand[1]
			data.erase("checksum")
			data.checksum = JSON.stringify(data).sha256_text()
			var text := JSON.stringify(data)
			Saves._write(store.path, text)
			var reader := Store.new(store.path.get_base_dir())
			var loaded := reader.load_profile()
			if change in ["instance_id", "pile"]:
				assert(not reader.locked and loaded.active == book.active)
			else:
				assert(reader.locked and not reader.save(loaded))
				assert(FileAccess.get_file_as_string(store.path) == text)
			assert(FileAccess.get_file_as_string(store.path + ".bak") == valid)
	return true

static func check(directory: String) -> bool:
	assert(_catalog() and _pure() and _migration(directory))
	print("OK / catalogue, effets ordonnés, 1 000 aperçus par main, migration v1 → v2 et références inconnues")
	return true
