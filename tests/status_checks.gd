extends RefCounted

const Combat = preload("res://src/combat.gd")
const Rules = preload("res://src/departure.gd")
const Store = preload("res://src/profile_store.gd")
const S = Combat.Statuses

static func fixture() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/status_scenario.json"))

static func scenario() -> Dictionary:
	var sample := fixture()
	return Combat.Catalog.parse(sample.catalog, sample.deck, 1, "test.statuses")

static func _run() -> Dictionary:
	var choices := Rules.generate(4)
	return Rules.start(4, choices.classes[2], choices.artifacts[1])

static func _fight() -> Combat:
	return Combat.new(_run(), 4, {}, scenario())

static func _catalog() -> bool:
	var rows: Array = JSON.parse_string(FileAccess.get_file_as_string("res://data/statuses.json"))
	assert(S.catalog().size() == 6 and S.index(rows + [rows[0]]).is_empty())
	for change in [{"factor":0.5}, {"divisor":0}, {"trigger":"unknown"}, {"expiry":"unknown"}, {"kind":"neutral"}]:
		var copy := rows.duplicate(true)
		copy[0].merge(change, true)
		assert(S.index(copy).is_empty())
	var sample := fixture()
	assert(Combat.Catalog.parse(sample.catalog, sample.deck).has("error"))
	for change in [{"status_id":"unknown"}, {"target":"everyone"}, {"value":{"base":1.1}}]:
		var copy: Dictionary = sample.catalog.duplicate(true)
		copy.cards[0].effects[1].merge(change, true)
		assert(Combat.Catalog.parse(copy, sample.deck, 1, "test.statuses").has("error"))
	assert(not Combat.Catalog.current().models.has("test.blade"))
	assert(not S.valid({"poison":{"source":"player","value":0}}))
	assert(not S.valid({"weakness":{"source":"unknown","value":1}}))
	return true

static func _phases() -> bool:
	var f := _fight()
	for id in ["weakness", "vulnerable", "resistance"]:
		var states := {}
		for n in [1, 3, 2, 3]:
			S.apply(states, id, n, S.PLAYER)
		assert(states[id].value == 3)
		S.expire(states, "action_end" if id == "weakness" else "after_poison")
		assert(states[id].value == 2)
		S.apply(states, id, 1, S.PLAYER)
		assert(states[id].value == 2)
	assert(f.play(2) and f.intention() == 4 and f.preview(0).damage == 8)
	assert(f.play(3) and f.preview(0).damage == 12)
	assert(f.play(4) and f.intention() == 3)
	assert(f.play(0) and f.play(1))
	assert(f.enemy_statuses.poison.value == 6 and f.metrics.damage_dealt == 24)
	assert(f.end_turn() and f.enemy_hp == 5 and f.hp == f._start.max_hp - 3)
	assert(f.enemy_statuses == {"poison":{"source":"player","value":5}})
	assert(f.player_statuses.is_empty() and f.intention() == 10)
	var hp := f.hp
	assert(f.end_turn() and f.outcome == Combat.Outcome.VICTORY)
	assert(f.turn == 2 and f.hp == hp and f.metrics.kills == 1 and not f.end_turn())
	assert(f.metrics.damage_dealt == 38 and f.metrics.cards_played == 5)
	f.restart()
	assert(f.player_statuses.is_empty() and f.enemy_statuses.is_empty())
	S.apply(f.enemy_statuses, "poison", 3, S.PLAYER)
	for remaining in [2, 1, 0]:
		assert(f.end_turn())
		assert(f.enemy_statuses.get("poison", {}).get("value", 0) == remaining)
	assert(f.enemy_statuses.is_empty() and f.player_statuses.is_empty())
	assert(f.enemy_hp == 32 and f.enemy_statuses.is_empty() and f.metrics.cards_played == 0)
	return true

static func _damage() -> bool:
	var f := _fight()
	S.apply(f.player_statuses, "weakness", 1, S.ENEMY)
	S.apply(f.enemy_statuses, "vulnerable", 1, S.PLAYER)
	S.apply(f.enemy_statuses, "resistance", 1, S.ENEMY)
	var amount := S.damage(20, S.CARD, f.player_statuses, f.enemy_statuses)
	assert(amount == 16)
	assert(S.damage(20, S.SACRIFICE, f.player_statuses, f.enemy_statuses) == 20)
	f.enemy_block = 5
	f._hit(S.ENEMY, amount, S.CARD, S.PLAYER, 0)
	assert(f.enemy_hp == 27 and f.metrics.damage_dealt == 11 and f.metrics.largest_hit == 11)
	assert(f.last_damage.absorbed == 5 and f.last_damage.hp_lost == 11)
	assert(S.damage(20, S.POISON, f.player_statuses, f.enemy_statuses) == 22)
	f.restart()
	S.apply(f.enemy_statuses, "resistance", 1, S.ENEMY)
	assert(f.preview(0).bonus_damage == 0 and f.preview(0).damage == 3)
	for id in ["poison","weakness","vulnerable"]:
		f.enemy_statuses.clear()
		S.apply(f.enemy_statuses, id, 1, S.PLAYER)
		assert(f.preview(0).bonus_damage == 3)
	f.restart()
	f.block = 10
	S.apply(f.player_statuses, "poison", 8, S.ENEMY)
	S.apply(f.player_statuses, "resistance", 1, S.PLAYER)
	assert(f.incoming_damage() == 0 and f.end_turn())
	assert(f.metrics.blocked == 10 and f.metrics.damage_taken == 0)
	assert(f.player_statuses.poison.value == 7 and f.block == 0)
	f.restart()
	f.enemy_hp = 2
	S.apply(f.enemy_statuses, "poison", 9, S.PLAYER)
	assert(not f.enemy_survives_start() and f.incoming_damage() == 0)
	assert(f.end_turn() and f.last_damage.kind == S.POISON and f.last_damage.source == S.PLAYER)
	assert(f.metrics.damage_dealt == 2 and f.metrics.largest_hit == 2 and f.metrics.damage_taken == 0)
	f.restart()
	f.hp = 7
	S.apply(f.player_statuses, "poison", 4, S.ENEMY)
	assert(f.end_turn() and f.outcome == Combat.Outcome.DEFEAT and f.turn == 1)
	assert(f.last_damage.hp_lost == 1 and f.last_damage.source == S.ENEMY and f.metrics.damage_taken == 7)
	return true

static func _order() -> bool:
	var f := _fight()
	var model: Dictionary = f.model_for(0)
	var damage: Dictionary = model.effects[0]
	var breach: Dictionary = f.model_for(3).effects[0]
	model.effects = [breach, damage]
	var before := f.snapshot()
	for i in 1000:
		assert(f.preview(0).damage == 12 and f.intention() == 6)
	assert(f.snapshot() == before and f.enemy_statuses.is_empty())
	assert(f.play(0) and f.enemy_hp == 26 and f.enemy_statuses.vulnerable.value == 1)
	f.restart()
	model.effects = [damage, breach]
	assert(f.preview(0).damage == 5 and f.play(0) and f.enemy_hp == 33 and f.preview(1).damage == 12)
	f.restart()
	var status := {"op":"apply_status", "target":"self", "status_id":"weakness",
		"value":{"base":1,"source":"state","key":"block","factor":1,"divisor":2}}
	model.effects = [status, damage]
	f.block = 4
	assert(f.preview(0).damage == 3 and f.play(0) and f.player_statuses.weakness.value == 3)
	assert(f.end_turn() and f.player_statuses.weakness.value == 2)
	return true

static func _save(directory: String) -> bool:
	var store := Store.new(directory.path_join("statuses"))
	store.scenario = scenario()
	var book := store.load_profile()
	var f := _fight()
	assert(book.begin(_run(), f))
	assert(f.play(2) and f.play(3) and f.play(4) and f.play(0))
	assert(book.record(f) and store.save(book))
	var prior := f.snapshot()
	var loaded := store.load_profile()
	var other: Combat = loaded.resume(store.scenario).combat
	assert(other.snapshot() == prior and other.metrics == f.metrics)
	assert(other.end_turn() and f.end_turn() and f.snapshot() == other.snapshot())
	assert(other.enemy_statuses.poison.value == 2 and loaded.record(other) and store.save(loaded))
	loaded = store.load_profile()
	other = loaded.resume(store.scenario).combat
	assert(other.snapshot() == f.snapshot() and other.metrics == f.metrics)
	assert(other.end_turn() and f.end_turn() and f.snapshot() == other.snapshot())
	assert(other.enemy_statuses.poison.value == 1)
	var original := FileAccess.get_file_as_string(store.path)
	var invalid: Dictionary = JSON.parse_string(original)
	assert(Store._normalize(invalid))
	invalid.active.combat.enemy_statuses.unknown = {"value":1,"source":S.PLAYER}
	invalid.erase("checksum")
	invalid.checksum = JSON.stringify(invalid).sha256_text()
	var broken := JSON.stringify(invalid)
	var reader := Store.new(store.path.get_base_dir())
	reader.scenario = scenario()
	preload("res://tests/save_checks.gd")._write(reader.path, broken)
	reader.load_profile()
	assert(reader.locked and FileAccess.get_file_as_string(reader.path) == broken)
	preload("res://tests/save_checks.gd")._write(store.path, original)
	var normal := Store.new(store.path.get_base_dir())
	normal.load_profile()
	assert(normal.locked and FileAccess.get_file_as_string(store.path) == original)
	other.enemy_statuses.clear()
	other.hp = other.intention() + 1
	S.apply(other.player_statuses, "poison", 3, S.ENEMY)
	assert(other.end_turn() and loaded.record(other) and loaded.history.back().death_cause == "poison")
	assert(loaded.profile.deaths == 1 and not loaded.record(other))
	return true

static func check(directory: String) -> bool:
	assert(_catalog() and _phases() and _damage() and _order() and _save(directory))
	print("OK / 6 statuts, phases, dégâts, Gobelin, ordre, aperçus et reprise v2")
	return true
