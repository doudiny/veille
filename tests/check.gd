extends SceneTree
const Rules = preload("res://src/departure.gd")
const Combat = preload("res://src/combat.gd")
const CardButton = preload("res://src/card_button.gd")
const Store = preload("res://src/profile_store.gd")
const SaveChecks = preload("res://tests/save_checks.gd")

func snapshot(fight: Combat) -> Array:
	return [fight.hp, fight.enemy_hp, fight.block, fight.energy, fight.turn,
		fight.outcome, fight.hand.duplicate(), fight.draw_pile.duplicate(),
		fight.discard.duplicate(), fight._rng.state]

func conserved(fight: Combat) -> bool:
	var all := fight.hand + fight.discard + fight.draw_pile
	all.sort()
	return all == range(10)

func find_card(fight: Combat, id: String) -> int:
	for card in fight.hand:
		if fight.model_for(card).id == id:
			return card
	return -1

func action(page: Control, caption: String) -> Button:
	for button in page.find_children("*", "Button", true, false):
		if button.text == caption:
			return button
	return null

func wait_duel_result(page: Control) -> Control:
	# Le dernier geste, la chute et le fondu avancent à la cadence du moteur.
	var timeout := create_timer(5.0)
	while timeout.time_left > 0.0:
		var dialog := page.get_node_or_null("CombatResult") as Control
		if dialog and dialog.is_visible_in_tree() and is_equal_approx(dialog.modulate.a, 1.0):
			return dialog
		await process_frame
	return null

func _initialize() -> void:
	if not OS.is_debug_build():
		printerr("Les tests nécessitent une version de Godot avec assertions.")
		quit(1)
		return
	create_timer(45.0).timeout.connect(func(): quit(1))
	call_deferred("check")

func check() -> void:
	var directory := "user://tests/%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	assert(preload("res://tests/duel_regression_checks.gd").check())
	assert(preload("res://tests/card_engine_checks.gd").check(directory))
	assert(preload("res://tests/status_checks.gd").check(directory))
	assert(preload("res://tests/power_checks.gd").check(directory))
	assert(preload("res://tests/warrior_checks.gd").check(directory))
	assert(preload("res://tests/modifier_checks.gd").check(directory))
	assert(preload("res://tests/mage_checks.gd").check(directory))
	assert(preload("res://tests/rogue_checks.gd").check(directory))
	assert(preload("res://tests/multi_checks.gd").check(directory))
	assert(preload("res://tests/encounter_checks.gd").check(directory))
	assert(preload("res://tests/bestiary_checks.gd").check())
	assert(preload("res://tests/bestiary_save_checks.gd").check(directory.path_join("bestiary")))
	assert(preload("res://tests/map_checks.gd").check(directory.path_join("map")))
	assert(preload("res://tests/vertical_map_checks.gd").check(directory.path_join("vertical_map")))
	assert(preload("res://tests/path_checks.gd").check(directory.path_join("paths")))
	assert(preload("res://tests/arena_checks.gd").check(directory.path_join("arenas")))
	assert(preload("res://tests/incarnation_checks.gd").check(directory.path_join("incarnation")))
	assert(preload("res://tests/abbey_world_checks.gd").check(directory.path_join("abbey")))
	assert(preload("res://tests/choir_checks.gd").check(directory.path_join("choir")))
	assert(preload("res://tests/abbey_v4_checks.gd").check(directory.path_join("abbey_v4")))
	assert(preload("res://tests/event_checks.gd").check(directory.path_join("events")))
	assert(preload("res://tests/relic_checks.gd").check(directory.path_join("reliques")))
	assert(preload("res://tests/finale_checks.gd").check(directory.path_join("finales")))
	assert(preload("res://tests/special_reward_checks.gd").check(directory.path_join("special")))
	assert(preload("res://tests/abbey_progression_checks.gd").check(directory.path_join("progression")))
	assert(preload("res://tests/behavior_checks.gd").check(directory.path_join("behavior")))
	assert(preload("res://tests/balance_checks.gd").check(directory.path_join("balance")))
	assert(preload("res://tests/progression_checks.gd").check(directory.path_join("class_xp")))
	assert(preload("res://tests/unlock_checks.gd").check(directory.path_join("unlocks")))
	assert(preload("res://tests/artifact_checks.gd").check(directory.path_join("artefacts")))
	assert(preload("res://tests/casting_ui_checks.gd").check(directory.path_join("incantations")))
	assert(preload("res://tests/dice_checks.gd").check(directory.path_join("dice")))
	assert(preload("res://tests/deck_checks.gd").check())
	assert(preload("res://tests/folio_checks.gd").check())
	assert(preload("res://tests/general_checks.gd").check(directory.path_join("general")))
	assert(preload("res://tests/reward_checks.gd").check(directory.path_join("rewards")))
	assert(preload("res://tests/mage_general_checks.gd").check(directory.path_join("mage_general")))
	assert(preload("res://tests/mage_reward_checks.gd").check(directory.path_join("mage_rewards")))
	assert(preload("res://tests/rogue_general_checks.gd").check(directory.path_join("rogue_general")))
	assert(preload("res://tests/rogue_reward_checks.gd").check(directory.path_join("rogue_rewards")))
	assert(SaveChecks.run_checks(directory))
	assert(preload("res://tests/race_checks.gd").run_checks(directory))
	assert(preload("res://tests/passive_checks.gd").run_checks(directory))
	var sample: Dictionary = Rules.generate(1).classes[2].duplicate(true)
	assert(sample.id == "warrior" and sample.stat == "strength")
	assert(sample.base.vitality == 14 and sample.base.strength == 15)
	sample.damage.divisor = 0
	assert(not Rules.valid_profile(sample))
	sample.damage.divisor = 3
	sample.stat = 3
	assert(not Rules.valid_profile(sample))
	sample.stat = "strength"
	sample.base.erase("vitality")
	sample.base["unknown"] = 13
	assert(not Rules.valid_profile(sample))
	assert(Rules.STAT_LABELS.size() == Rules.STAT_KEYS.size())
	for key in Rules.STAT_KEYS:
		assert(Rules.STAT_LABELS.has(key))
	var primary := {"rogue": "dexterity", "mage": "intelligence", "warrior": "strength"}
	var bases := {
		"rogue": [8, 14, 8, 8, 12, 10],
		"mage": [6, 9, 8, 15, 11, 11],
		"warrior": [15, 10, 14, 6, 7, 8],
	}
	var totals := {"rogue": {}, "mage": {}, "warrior": {}}
	var varied := {}
	var rows := PackedStringArray()
	var pairs := {}
	var repeated := false
	var overtaken := false
	var rogue: Dictionary = Rules.generate(1).classes[0]
	assert(rogue.id == "rogue" and rogue.name == "Pilleur de tombes" and rogue.card == "Coup précis")
	rogue.stats = rogue.base.duplicate()
	assert(Rules.damage(rogue) == 6)
	rogue.stats.dexterity = 13
	assert(Rules.damage(rogue) == 5)
	for i in 1000:
		var choices := Rules.generate(i)
		assert(choices == Rules.generate(i))
		assert(choices.classes.size() == 3)
		var seen := {}
		for h in choices.classes:
			assert(h.race_id in ["human", "elf", "dwarf", "orc", "goblin"])
			pairs[h.id + "." + h.race_id] = true
			repeated = repeated or seen.has(h.race_id)
			seen[h.race_id] = true
			overtaken = overtaken or h.stats[h.stat] < h.stats.values().max()
			rows.append(h.id + JSON.stringify(h.generated_stats))
			assert(h.stat == primary[h.id] and Rules.valid_profile(h))
			var b: Dictionary = h.base
			assert([b.strength, b.dexterity, b.vitality, b.intelligence, b.luck, b.charisma] == bases[h.id])
			assert(h.stats.size() == 6 and h.generated_stats.size() == 6)
			var sum := 0
			for key in Rules.STAT_KEYS:
				sum += int(h.generated_stats[key])
				assert(abs(h.generated_stats[key] - h.base[key]) <= 2)
				assert(h.stats[key] == h.generated_stats[key] + choices.races[h.race_id].modifiers.get(key, 0))
			assert(sum >= 57 and sum <= 63 and Rules.total(h.generated_stats) == sum)
			assert(h.generated_stats[h.stat] == h.generated_stats.values().max())
			assert(Rules.start(i, h, {}).max_hp == 30 + 2 * h.stats.vitality)
			totals[h.id][sum] = true
			if sum == 60 and h.generated_stats != h.base:
				varied[h.id] = true
			var expected := 4 + floori(h.stats[h.stat] / 3.0)
			if h.id == "rogue":
				expected = 2 + floori(0.30 * h.stats.dexterity)
			assert(Rules.damage(h) == expected)
	assert(pairs.size() == 15 and repeated and overtaken)
	# Empreinte des 3 000 profils du lot 2a.2, relevée avant ajout des races.
	assert("\n".join(rows).sha256_text() == "9e7b850afd600ab014659ffbbcbcb697631dd3e50180eff7d26580e889a92cba")
	print("OK / 10 races, 15 couples, 3 000 profils de base inchangés et reprise")
	for id in primary:
		assert(totals[id].size() == 7 and varied.has(id))
	var scene = load("res://main.tscn").instantiate()
	scene.scenario = Combat.Catalog.revision(1)
	scene.store = Store.new(directory.path_join("ui"))
	SaveChecks.prepare_empty_v1(scene.store)
	root.add_child(scene)
	assert(not scene.store.locked)
	assert(FileAccess.get_file_as_string(scene.store.path + ".v1") == SaveChecks.empty_v1())
	assert(JSON.parse_string(FileAccess.get_file_as_string(scene.store.path)).version == 2)
	var reopened := Store.new(directory.path_join("ui"))
	assert(reopened.load_profile().profile.started == 0 and not reopened.locked)
	print("OK / ancien profil vierge sans somme de contrôle, archive et reprise v2")
	await process_frame
	await process_frame
	assert(scene.page.size.x <= 1121 and scene.page.size.y <= 631)
	var initial_choices: Dictionary = scene.options
	action(scene.page, "Statistiques").pressed.emit()
	action(scene.page, "Retour aux profils").pressed.emit()
	assert(scene.book.profile.started == 0)
	for button in scene.page.find_children("*", "Button", true, false):
		if button.text != "Choisir":
			continue
		var panel = button.get_parent()
		var candidate: Dictionary = scene.options.classes[panel.get_parent().get_index()]
		var captions := []
		for item in panel.find_children("*", "Label", true, false):
			captions.append(item.text)
		assert(candidate.name in captions)
		var passive := Combat.Passives.for_hero(candidate)
		assert(passive.name in captions and Combat.Passives.description(passive) in captions)
		assert(Combat.Passives.status(passive) in captions)
		assert(scene.options.races[candidate.race_id].name in captions)
		for key in Rules.STAT_KEYS:
			var pos := captions.find(Rules.STAT_LABELS[key])
			assert(pos >= 0 and captions[pos + 1] == str(candidate.stats[key]))
			var delta: int = candidate.race_modifiers.get(key, 0)
			assert(captions[pos + 2] == ("(%+d)" % delta if delta else ""))
		assert(("Total %d    ·    %d PV max." % [Rules.total(candidate.stats), Rules.max_hp(candidate)]) in captions)
		assert(("%s  ·  %d dégâts" % [candidate.card, Rules.damage(candidate)]) in captions)
	action(scene.page, "Choisir").pressed.emit()
	action(scene.page, "Retour aux profils").pressed.emit()
	assert(scene.options == initial_choices)
	for i in 3:
		for j in 3:
			scene.show_classes()
			scene.page.find_children("*","Button",true,false)[i].pressed.emit()
			scene.page.find_children("*","Button",true,false)[j].pressed.emit()
			var state: Dictionary = scene.run
			assert(state.hero == scene.options.classes[i])
			assert(state.artifact == scene.options.artifacts[j])
			var labels: Array = scene.page.find_children("*", "Label", true, false).map(func(item): return item.text)
			assert(scene.options.races[state.hero.race_id].name in labels)
			var definition := Combat.Passives.for_hero(state.hero)
			assert(definition.name in labels and Combat.Passives.description(definition) in labels)
			assert(state.max_hp == 30 + 2 * state.hero.stats.vitality + (8 if j == 0 else 0))
			assert(state.first_hand == (6 if j == 1 else 5))
			assert(state.dialogue_bonus == (2 if j == 2 else 0))
			await process_frame
			await process_frame
			assert(scene.page.size.x <= 1121 and scene.page.size.y <= 631)
			var enter := action(scene.page, "Entrer en combat")
			assert((enter != null) == (state.hero.id == "warrior"))
			if enter:
				assert(scene.book.profile.started == j)
				enter.pressed.emit()
				assert(scene.book.profile.started == j + 1)
				await process_frame
				await process_frame
				assert(scene.page.size.x <= 1121 and scene.page.size.y <= 631)
				var duel: Combat = scene.combat
				assert(duel.hp == state.max_hp and duel.hand.size() == state.first_hand)
				var initial := snapshot(duel)
				var cards: Array = scene.page.find_children("*", "Button", true, false).filter(func(b): return b is CardButton)
				assert(cards[0] is CardButton)
				cards[0].pressed.emit()
				assert(duel.hand.size() == state.first_hand - 1)
				action(scene.page, "Terminer le tour").pressed.emit()
				assert(duel.turn == 2)
				var paused := snapshot(duel)
				var before_replay: String = JSON.stringify(scene.book.document())
				action(scene.page, "Rejouer · même graine").pressed.emit()
				assert(snapshot(duel) == initial)
				if state.first_hand == 6:
					for win in [true, false]:
						while duel.outcome == Combat.Outcome.ACTIVE:
							var bash := find_card(duel, "bash")
							if win and bash >= 0 and duel.energy > 0:
								var index := duel.hand.find(bash)
								scene.page.find_children("*", "Button", true, false).filter(func(b): return b is CardButton)[index].pressed.emit()
							else:
								action(scene.page, "Terminer le tour").pressed.emit()
							await process_frame
						assert(duel.outcome == (Combat.Outcome.VICTORY if win else Combat.Outcome.DEFEAT))
						assert(action(scene.page, "Terminer le tour") == null)
						assert(not scene.page.has_node("CombatResult"))
						var dialog := await wait_duel_result(scene.page)
						assert(dialog != null, "Le résultat du duel n’est pas apparu en 5 secondes.")
						var replay := action(dialog, "Rejouer · même graine")
						assert(replay and replay.is_visible_in_tree() and not replay.disabled)
						replay.pressed.emit()
						assert(snapshot(duel) == initial)
				action(scene.page, "Retour aux profils").pressed.emit()
				assert(scene.combat == null and scene.run.is_empty() and scene.run_seed == 1)
				assert(JSON.stringify(scene.book.document()) == before_replay)
				action(scene.page, "Reprendre le duel").pressed.emit()
				assert(snapshot(scene.combat) == paused)
				action(scene.page, "Abandonner").pressed.emit()
				action(scene.page, "Continuer le duel").pressed.emit()
				assert(scene.book.profile.abandons == j)
				action(scene.page, "Abandonner").pressed.emit()
				action(scene.page, "Confirmer l’abandon").pressed.emit()
				assert(scene.book.profile.abandons == j + 1)
	action(scene.page, "Statistiques").pressed.emit()
	await process_frame
	await process_frame
	assert(scene.page.size.x <= 1121 and scene.page.size.y <= 631)
	assert(scene.book.history.size() == 3 and scene.book.profile.deaths == 0)
	var history_labels: Array = scene.page.find_children("*", "Label", true, false)
	var race_name: String = scene.options.races[scene.book.history[0].race_id].name
	assert(history_labels.any(func(item): return item.text.begins_with(race_name + "    ·")))
	assert(history_labels.any(func(item): return item.text.contains("Discipline martiale")))
	action(scene.page, "Retour aux profils").pressed.emit()
	action(scene.page, "Nouvelle graine").pressed.emit()
	assert(scene.run.is_empty() and scene.run_seed == 2 and scene.options != initial_choices)
	assert(scene.book.profile.started == 3)
	SaveChecks.clean(scene.store.path)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(directory))

	var options := Rules.generate_base(1)
	var hero: Dictionary = options.classes[2]
	hero.stats = hero.base.duplicate()
	assert(Rules.start(1, hero, {}).max_hp == 58)
	# Rejouer le cas du lot 1 à 13 en Vitalité, indépendamment de la Dextérité.
	var reordered := {"dexterity": 12, "vitality": 13}
	reordered.merge(hero.stats)
	hero.stats = reordered
	assert(Rules.damage(hero) == 9)
	var start := Rules.start(1, hero, options.artifacts[1])
	var fight := Combat.new(start, start.seed)
	assert(fight.hp == 56 and fight.enemy_hp == 38 and fight.intention() == 6)
	assert(fight.hand.size() == 6 and fight.draw_pile.size() == 4 and conserved(fight))
	var opening := snapshot(fight)
	assert(not fight.play(-1) and not fight.play(fight.draw_pile[0]))
	assert(snapshot(fight) == opening)
	var remaining := fight.draw_pile.duplicate()
	remaining.reverse()
	assert(fight.end_turn())
	assert(fight.hp == 50 and fight.hand.size() == 5 and fight.intention() == 10)
	assert(fight.hand.slice(0, 4) == remaining and fight.draw_pile.size() == 5)
	assert(fight.discard.is_empty() and conserved(fight))
	var shuffled := snapshot(fight)
	fight.restart()
	assert(fight.end_turn() and snapshot(fight) == shuffled)

	# Main contrôlée au deuxième tour : Garde, Contre, Heurt, Garde, Contre.
	fight.hand.assign([4, 8, 0, 5, 9])
	fight.draw_pile.assign([1, 2, 3, 6, 7])
	assert(fight.preview(8).damage == 6 and fight.preview(4).block == 7)
	assert(fight.play(4) and fight.block == 7 and fight.energy == 2)
	assert(fight.preview(8).damage == 13 and fight.incoming_damage() == 3)
	assert(fight.play(8) and fight.enemy_hp == 25 and fight.block == 7)
	assert(fight.energy == 0 and fight.discard == [4, 8] and conserved(fight))
	var exhausted := snapshot(fight)
	assert(not fight.preview(0).reason.is_empty() and not fight.play(0))
	assert(not fight.play(4) and snapshot(fight) == exhausted)
	assert(fight.end_turn() and fight.hp == 47 and fight.intention() == 4)
	assert(fight.block == 0 and fight.energy == 3 and fight.discard.size() == 5)
	assert(fight.play(6) and fight.incoming_damage() == 0)
	assert(fight.end_turn() and fight.hp == 47 and fight.intention() == 6)

	fight.restart()
	while fight.outcome == Combat.Outcome.ACTIVE:
		var previous_turn := fight.turn
		assert(fight.end_turn() and conserved(fight))
		if fight.hp == 0:
			assert(fight.turn == previous_turn and fight.hand.is_empty())
	assert(fight.outcome == Combat.Outcome.DEFEAT and fight.hp == 0)
	var lost := snapshot(fight)
	assert(not fight.end_turn() and not fight.play(0) and snapshot(fight) == lost)
	fight.restart()
	assert(snapshot(fight) == opening)
	while fight.outcome == Combat.Outcome.ACTIVE:
		var bash := find_card(fight, "bash")
		if bash >= 0 and fight.energy > 0:
			var before := fight.enemy_hp
			var damage: int = fight.preview(bash).damage
			assert(damage == Rules.damage(hero))
			assert(fight.play(bash) and fight.enemy_hp == maxi(0, before - damage))
		else:
			assert(fight.end_turn())
		assert(conserved(fight))
	assert(fight.outcome == Combat.Outcome.VICTORY and fight.enemy_hp == 0)
	var won := snapshot(fight)
	assert(not fight.play(fight.hand[0]) and not fight.end_turn() and snapshot(fight) == won)
	fight.restart()
	assert(snapshot(fight) == opening)
	print("OK / 1 000 graines, 9 combinaisons, duel, victoire, défaite et revanche")
	quit()
