extends RefCounted

const Combat = preload("res://src/combat.gd")
const Rules = preload("res://src/departure.gd")
const Store = preload("res://src/profile_store.gd")
const Effects = Combat.Effects
const S = Combat.Statuses

static func fixture() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/powers_scenario.json"))

static func scenario() -> Dictionary:
	var sample := fixture()
	return Combat.Catalog.parse(sample.catalog, sample.deck, 1, "test.powers")

static func run() -> Dictionary:
	var choices := Rules.generate(4)
	return Rules.start(4, choices.classes[2], choices.artifacts[1])

static func fight() -> Combat:
	return Combat.new(run(), 4, {}, scenario())

static func _hand(f: Combat, ids: Array) -> void:
	f.hand.assign(ids)
	f.draw_pile.assign(range(12))
	for id in ids:
		f.draw_pile.erase(id)

static func _conserved(f: Combat) -> bool:
	var ids := f.hand + f.discard + f.draw_pile + f.exhausted
	ids.sort()
	return ids == range(12)

static func _critical() -> bool:
	var rule := {"base_chance":20,"use_luck":true}
	for pair in [[1,11],[9,19],[10,20],[12,34],[14,48],[22,100]]:
		assert(Effects.critical(rule, pair[0]).chance == pair[1])
	assert(Effects.critical(rule, 1, -20).chance == 0)
	assert(Effects.critical(rule, 10, 10).chance == 30)
	assert(Effects.critical({"base_chance":20}, 24).chance == 20)
	assert(Effects.critical(rule, 1, 0, {}, true).chance == 100)
	var plain := Combat.new(run(), 4)
	plain._start.hero.stats.luck = 99
	var rng_state := plain._crit_rng.state
	var attack: int = plain.hand.filter(func(id): return plain.preview(id).attack).front()
	assert(not plain.preview(attack).has("critical") and plain.play(attack))
	assert(not plain.last_damage.critical and plain._crit_rng.state == rng_state)
	var f := fight()
	_hand(f, [2, 11])
	var before := f.snapshot()
	for i in 1000:
		assert(f.preview(2).critical.chance == 20 and f.preview(11).critical_damage == 20)
	assert(f.snapshot() == before and not f.play(0) and f.snapshot() == before)
	f.energy = 0
	assert(not f.play(2) and f._crit_rng.state == rng_state)
	f.energy = 3
	f.model_for(2).critical.base_chance = 0
	assert(f.play(2) and not f.last_damage.critical and f._crit_rng.state == rng_state)
	assert(f.play(11) and f.last_damage.critical and f._crit_rng.state == rng_state)
	assert(f.resolved_hits.size() == 1 and f.last_damage.amount == 20)
	f = fight()
	_hand(f, [11])
	f.model_for(11).critical = {"base_chance":100, "factor":5, "divisor":2}
	S.apply(f.player_statuses, "weakness", 1, S.ENEMY)
	S.apply(f.enemy_statuses, "vulnerable", 1, S.PLAYER)
	S.apply(f.enemy_statuses, "resistance", 1, S.ENEMY)
	f.enemy_block = 5
	# (10 + 3) × 5/2 × 3/4 × 3/2 × 3/4 = 27,421875 avant armure.
	assert(f.preview(11).damage == 10 and f.preview(11).critical_damage == 27)
	assert(f.play(11) and f.metrics.damage_dealt == 22 and f.last_damage.critical)
	f = fight()
	assert(f.play(5) and f.preview(2).damage == 16 and f.preview(2).critical_damage == 33)
	var control := fight()
	f = fight()
	var independent := RandomNumberGenerator.new()
	independent.seed = 4 ^ Combat.CRIT_SALT
	for i in 40:
		assert(f._roll(34) == (independent.randi_range(1, 100) <= 34))
	assert(f._crit_rng.state == independent.state and f._rng.state == control._rng.state)
	assert(f.end_turn() and control.end_turn() and f.hand == control.hand)
	var saved := f._crit_rng.state
	f._shuffle()
	assert(f._crit_rng.state == saved)
	f = fight()
	f.model_for(2).effects.append({"op":"damage", "value":{"base":1}})
	assert(f.play(2) and f.resolved_hits.size() == 2)
	independent.seed = 4 ^ Combat.CRIT_SALT
	for hit in f.resolved_hits:
		assert(hit.critical == (independent.randi_range(1, 100) <= 20))
	return true

static func _pacts() -> bool:
	var f := fight()
	assert(f.play(10) and f.block == 12 and f.exhausted == [10] and _conserved(f))
	for i in 4:
		assert(f.end_turn() and 10 not in f.hand and _conserved(f))
	f.restart()
	assert(10 in f.hand and f.exhausted.is_empty())
	assert(f.play(9) and f.play(3) and f.play(0) and f.block == 0)
	assert(f.energy == 0 and f.exhausted == [9,3,0] and f.end_turn() and f.block == 6)
	assert(f.play(1) and f.preview(11).critical_damage == 24)
	var before := f.snapshot()
	assert(f.preview(7).reason == "Pacte déjà actif" and not f.play(7) and before == f.snapshot())
	assert(f.play(11) and f.block == 10 and f.metrics.cards_played == 5)
	assert(_conserved(f) and f.end_turn() and f.block == 6)
	f = fight()
	_hand(f, [0,8,11,10,4])
	assert(f.play(0) and f.play(8) and f.play(10) and f.play(4))
	assert(f.end_turn() and _conserved(f))
	# Simuler une zone recyclable plus petite que la main de base.
	f = fight()
	f.exhausted.assign([0,1,3,4,7,8,9,10])
	f.hand.assign([2,5,6,11])
	f.draw_pile.clear()
	assert(f.end_turn() and f.hand.size() == 4 and _conserved(f))
	f = fight()
	_hand(f, [0,8,11])
	assert(f.play(0) and f.play(8))
	f.energy = 2
	assert(f.play(11) and f.block == 8 and f.metrics.cards_played == 3)
	assert(f.end_turn())
	f.enemy_hp = 1
	S.apply(f.enemy_statuses, "poison", 1, S.PLAYER)
	assert(f.end_turn() and f.effects.pacts.is_empty())
	f.restart()
	assert(f.play(9))
	f.hp = 1
	assert(f.end_turn() and f.effects.pacts.is_empty())
	f.restart()
	assert(f.play(0))
	f.enemy_hp = 1
	assert(f.play(2) and f.effects.pacts.is_empty() and f.outcome == Combat.Outcome.VICTORY)
	return true

static func _save(directory: String) -> bool:
	var store := Store.new(directory.path_join("powers"))
	store.scenario = scenario()
	var book := store.load_profile()
	var f := fight()
	assert(book.begin(run(), f) and f.play(9) and f.play(0) and f.play(2))
	assert(f.end_turn() and f.block == 3 and f.play(1))
	assert(book.record(f) and store.save(book))
	var loaded := store.load_profile()
	var other: Combat = loaded.resume(store.scenario).combat
	assert(f.snapshot() == other.snapshot() and other.block == 3 and other.effects.pacts.size() == 3)
	assert(other.preview(7).reason == "Pacte déjà actif")
	assert(other.end_turn() and f.end_turn() and f.snapshot() == other.snapshot())
	assert(6 in f.hand and f.play(6) and other.play(6))
	assert(f.last_damage == other.last_damage and f.snapshot() == other.snapshot())
	var state: Dictionary = book.active.combat
	for field in ["crit_rng_state", "pacts", "exhausted"]:
		var bad := state.duplicate(true)
		bad.erase(field)
		assert(not Store._valid_powers(bad, book.active.deck, store.scenario))
	var duplicate := state.duplicate(true)
	duplicate.hand.append(9)
	assert(not Store._valid_combat(duplicate, book.active.deck.instances))
	var corrupted := state.duplicate(true)
	corrupted.pacts[0].amount = 300
	assert(not Store._valid_powers(corrupted, book.active.deck, store.scenario))
	corrupted = state.duplicate(true)
	corrupted.exhausted.append(2)
	assert(not Store._valid_powers(corrupted, book.active.deck, store.scenario))
	var original := FileAccess.get_file_as_string(store.path)
	var bad_document: Dictionary = JSON.parse_string(original)
	assert(Store._normalize(bad_document))
	bad_document.active.combat.pacts[0].mode = "unique"
	bad_document.erase("checksum")
	bad_document.checksum = JSON.stringify(bad_document).sha256_text()
	preload("res://tests/save_checks.gd")._write(store.path, JSON.stringify(bad_document))
	var recovered := store.load_profile()
	assert(not store.locked and recovered.active == book.active)
	assert(FileAccess.get_file_as_string(store.path) == original)
	assert(loaded.abandon() and other.effects.pacts.is_empty())
	var normal := Store.new(store.path.get_base_dir())
	normal.load_profile()
	assert(normal.locked and FileAccess.get_file_as_string(store.path) == original)
	return true

static func check(directory: String) -> bool:
	var sample := fixture()
	assert(not Combat.Catalog.current().models.has("test.precise"))
	for change in [{"critical":{"base_chance":101}}, {"critical":{"base_chance":50,"factor":5,"divisor":0}},
			{"keywords":["unknown"]}, {"keywords":["pact"]}]:
		var copy: Dictionary = sample.catalog.duplicate(true)
		copy.cards[0].merge(change, true)
		assert(Combat.Catalog.parse(copy, sample.deck, 1, "test.powers").has("error"))
	for change in [{"trigger":"unknown"},{"mode":"twice"},{"amount":1.5}]:
		var copy: Dictionary = sample.catalog.duplicate(true)
		copy.cards[3].pact.merge(change, true)
		assert(Combat.Catalog.parse(copy, sample.deck, 1, "test.powers").has("error"))
	assert(_critical() and _pacts() and _save(directory))
	print("OK / critiques déterministes, épuisement, pactes et reprise")
	return true
