extends RefCounted

const Store = preload("res://src/profile_store.gd")
const Rules = preload("res://src/departure.gd")
const Combat = preload("res://src/combat.gd")

static func clean(path: String) -> void:
	assert(path.begins_with("user://tests/"))
	for suffix in ["", ".bak", ".tmp", ".bak.tmp"]:
		if FileAccess.file_exists(path + suffix):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path + suffix))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path.get_base_dir()))

static func _write(path: String, text: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()

static func empty_v1() -> String:
	var data := Store.Chronicle.new().document()
	data.version = 1
	return JSON.stringify(data)

static func prepare_empty_v1(store: Store) -> void:
	assert(store.path.begins_with("user://tests/"))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(store.path.get_base_dir()))
	for suffix in ["", ".bak"]:
		_write(store.path + suffix, empty_v1())

static func run_checks(directory: String) -> bool:
	var token := str(Time.get_ticks_usec() + OS.get_process_id() * 1000000000)
	var store := Store.new("user://tests/reload-" + token)
	var book := store.load_profile()
	assert(FileAccess.file_exists(store.path) and FileAccess.file_exists(store.path + ".bak"))
	assert(book.history.is_empty() and book.profile.started == 0)
	# Ces sauvegardes conservent le profil de référence du lot 2a.2, sans race.
	var choices := Rules.generate_base(1)
	var run := Rules.start(1, choices.classes[2], choices.artifacts[1])
	var fight := Combat.new(run, 1)
	assert(book.begin(run, fight) and not book.begin(run, fight))
	assert(store.save(book))
	assert(store.load_profile().history[0].stats == run.hero.stats)
	assert(fight.end_turn() and book.record(fight) and book.record(fight))
	assert(book.profile.damage_taken == 6 and store.save(book))
	var output := []
	var status := OS.execute(OS.get_executable_path(), ["--headless", "--path",
		ProjectSettings.globalize_path("res://"), "--script", "tests/reload.gd", "--", token], output, true)
	assert(status == 0 and "RELOAD_OK" in str(output) and not "ERROR" in str(output), str(output))
	var loaded := store.load_profile()
	var resumed: Combat = loaded.resume().combat
	assert(not loaded.history[0].has("race_id"))
	assert(resumed._start.hero.race_id.is_empty() and resumed._start.hero.race_modifiers.is_empty())
	assert(resumed._start.hero.stats == run.hero.stats and resumed._start.max_hp == 60)
	assert(fight.snapshot() == resumed.snapshot() and fight.metrics == resumed.metrics)
	for i in 2:
		assert(fight.end_turn() and resumed.end_turn())
		assert(fight.snapshot() == resumed.snapshot())
	assert(loaded.record(resumed) and loaded.abandon() and not loaded.abandon())
	assert(loaded.profile.deaths == 0 and loaded.profile.abandons == 1)
	assert(store.save(loaded) and store.load_profile().profile.abandons == 1)
	# Préserver une graine au-delà de la précision entière des flottants JSON.
	var large_seed := 9007199254740993
	var large_run := Rules.start(large_seed, choices.classes[2], choices.artifacts[1])
	var large_fight := Combat.new(large_run, large_seed)
	assert(loaded.begin(large_run, large_fight) and store.save(loaded))
	var restored := store.load_profile().resume()
	assert(restored.run.seed == large_seed and restored.combat.snapshot() == large_fight.snapshot())
	clean(store.path)

	store = Store.new(directory.path_join("normal"))
	book = store.load_profile()
	var guard_fight := Combat.new(run, 1)
	assert(guard_fight.play(guard_fight.hand[0]) and guard_fight.end_turn())
	assert(guard_fight.metrics.blocked == 6 and guard_fight.metrics.damage_taken == 0)
	guard_fight.restart()
	assert(guard_fight.metrics.blocked == 0 and guard_fight.metrics.cards_played == 0)
	for i in 2:
		fight = Combat.new(run, 1)
		assert(book.begin(run, fight))
		while fight.outcome == Combat.Outcome.ACTIVE:
			var played := false
			for card in fight.hand:
				if fight.preview(card).id == "bash" and fight.play(card):
					played = true
					break
			if not played:
				assert(fight.end_turn())
			assert(book.record(fight))
		assert(not book.record(fight))
		assert(book.profile.duel_wins == i + 1 and book.profile.victories == 0)
		assert(book.profile.kills == i + 1 and book.profile.damage_dealt == 38 * (i + 1))
		assert(book.profile.largest_hit == 9 and book.history.back().result == "duel_win")
		var previous := JSON.stringify(book.document())
		book.replay(fight)
		while fight.outcome == Combat.Outcome.ACTIVE:
			assert(fight.end_turn() and not book.record(fight))
		assert(JSON.stringify(book.document()) == previous)
	for i in 6:
		fight = Combat.new(run, 1)
		assert(book.begin(run, fight))
		# Une perte de PV suivie d’une survie ne clôt jamais l’incarnation.
		fight.hp = 0
		assert(book.record(fight) and book.profile.deaths == i)
		fight.hp = run.max_hp
		while fight.outcome == Combat.Outcome.ACTIVE:
			assert(fight.end_turn() and book.record(fight))
		assert(not book.record(fight) and not book.abandon())
		assert(book.history.back().death_cause == "watcher")
		assert(book.history.back().metrics.damage_taken == run.max_hp)
		assert(book.history.back().id == i + 3 and book.profile.deaths == i + 1)
		assert(store.save(book))
		book = store.load_profile()
		assert(not book.record(fight) and book.profile.deaths == i + 1)
		assert(book.profile.unlocks.is_empty())
		if i < 4:
			assert(book.profile.events.is_empty())
		else:
			assert(book.profile.events.gravedigger == "pending")
	var saved := FileAccess.get_file_as_string(store.path)
	# Un secours vérifié avec progression est prioritaire sur un ancien profil vierge.
	_write(store.path, empty_v1())
	assert(store.load_profile().profile.deaths == 6)
	assert(FileAccess.get_file_as_string(store.path) == saved)
	var unsigned: Dictionary = JSON.parse_string(saved)
	assert(Store._normalize(unsigned))
	unsigned.erase("checksum")
	unsigned.version = 1
	for text in [JSON.stringify(unsigned), empty_v1().replace('"version":1', '"version":2'),
			empty_v1().replace('"version":1', '"version":1,"checksum":"incorrect"')]:
		var rejected := Store.new(directory.path_join("unsigned"))
		prepare_empty_v1(rejected)
		_write(rejected.path, text)
		rejected.load_profile()
		assert(rejected.locked and FileAccess.get_file_as_string(rejected.path) == text)
	# Interruption après écriture du temporaire, avant le remplacement.
	_write(store.path + ".tmp", "{")
	assert(store.load_profile().profile.deaths == 6)
	assert(store.save(book))
	# Une seule copie temporaire complète au premier démarrage.
	var recovery := Store.new(directory.path_join("recovery"))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(recovery.path.get_base_dir()))
	_write(recovery.path + ".tmp", saved)
	assert(recovery.load_profile().profile.deaths == 6)
	assert(FileAccess.get_file_as_string(recovery.path + ".bak") == saved)
	clean(recovery.path)
	# Un répertoire à la place du temporaire simule une écriture impossible.
	var blocked := ProjectSettings.globalize_path(store.path + ".tmp")
	assert(DirAccess.make_dir_absolute(blocked) == OK)
	assert(not store.save(book) and not store.notice.is_empty())
	assert(FileAccess.get_file_as_string(store.path) == saved)
	assert(DirAccess.remove_absolute(blocked) == OK)
	assert(store.save(book))
	for broken in ["{", "{}", '{"version":1,"profile":[]}', saved.replace('"deaths":6', '"deaths":99')]:
		_write(store.path, broken)
		assert(store.load_profile().profile.deaths == 6 and not store.locked)
		assert(FileAccess.get_file_as_string(store.path) == saved)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(store.path))
	assert(store.load_profile().profile.deaths == 6)
	_write(store.path, '{"version":999}')
	store.load_profile()
	assert(store.locked and not store.save(book))
	assert(FileAccess.get_file_as_string(store.path) == '{"version":999}')
	_write(store.path, "{")
	_write(store.path + ".bak", "{")
	var damaged := Store.new(directory.path_join("normal"))
	damaged.load_profile()
	assert(damaged.locked and not damaged.save(book))
	clean(store.path)
	print("OK / profil isolé, redémarrage, reprise, secours, seuil et revanches")
	return true
