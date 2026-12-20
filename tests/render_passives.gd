extends SceneTree

# Contrôle en fenêtre facultatif. Sauvegardes et rendus dans un dossier isolé.
func _initialize() -> void:
	call_deferred("capture")

func capture() -> void:
	var scene = load("res://main.tscn").instantiate()
	var folder := "user://tests/passives_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	scene.scenario = scene.Combat.Catalog.revision(1)
	scene.store = preload("res://src/profile_store.gd").new(folder)
	preload("res://tests/save_checks.gd").prepare_empty_v1(scene.store)
	root.add_child(scene)
	assert(not scene.store.locked)
	print(ProjectSettings.globalize_path(folder))
	var seeds := {}
	for i in range(1, 100):
		var options: Dictionary = scene.Rules.generate(i)
		var warrior: Dictionary = options.classes[2]
		if seeds.has(warrior.race_id):
			continue
		var run: Dictionary = scene.Rules.start(i, warrior, options.artifacts[1])
		var fight = scene.Combat.new(run, i, {}, scene.scenario)
		var hand: Array = fight.hand.map(func(card): return fight.model_for(card).id)
		if warrior.race_id == "orc" and hand.count("bash") < 3:
			continue
		if warrior.race_id == "dwarf" and hand.count("guard") < 2:
			continue
		if warrior.race_id == "human" and (hand.count("bash") < 2 or not "guard" in hand):
			continue
		seeds[warrior.race_id] = i
		print(warrior.race_id, " ", i, " ", hand)
	print(seeds)
	var covered := {}
	for i in range(1, 100):
		scene.run_seed = i
		scene.show_classes()
		for hero in scene.options.classes:
			covered[hero.id + "." + hero.race_id] = true
		for frame in 4:
			await RenderingServer.frame_post_draw
		if scene.page.size.y > 630 or scene.page.size.x > 1120:
			printerr("Sélection trop grande à la graine ", i, " ", scene.page.size)
			quit(1)
			return
		if covered.size() == 15:
			break
	print("Couples affichés ", covered.size())
	if covered.size() != 15 or seeds.size() != 5:
		quit(1)
		return
	scene.run_seed = 1
	scene.show_classes()
	for resolution in [Vector2i(1280,720), Vector2i(1600,900), Vector2i(1920,1080)]:
		root.size = resolution
		await render(scene, folder, "selection")
	root.size = Vector2i(1280,720)
	scene.run_seed = seeds.goblin
	scene.show_classes()
	scene.show_artifacts(scene.options.classes[2])
	scene.confirm(scene.options.artifacts[1])
	await render(scene, folder, "recap")
	scene.enter_combat()
	await render(scene, folder, "duel")
	scene.abandon()
	scene.show_statistics()
	await render(scene, folder, "history")
	scene.run_seed = seeds.orc
	scene.show_classes()
	scene.show_artifacts(scene.options.classes[2])
	scene.confirm(scene.options.artifacts[1])
	scene.enter_combat()
	var guard: int = scene.combat.hand.filter(func(id): return scene.combat.model_for(id).id == "guard").front()
	var counter: int = scene.combat.hand.filter(func(id): return scene.combat.model_for(id).id == "counter").front()
	assert(scene.combat.preview(counter).damage == 6)
	scene.play_card(guard)
	assert(scene.combat.preview(counter).damage == 6 + scene.combat.block)
	await render(scene, folder, "counter")
	scene.queue_free()
	await process_frame
	scene = load("res://main.tscn").instantiate()
	scene.store = preload("res://src/profile_store.gd").new(folder.path_join("statuses"))
	scene.sandbox = true
	scene.scenario = preload("res://tests/status_checks.gd").scenario()
	scene.run_seed = 4
	root.add_child(scene)
	scene.show_artifacts(scene.options.classes[2])
	scene.confirm(scene.options.artifacts[1])
	scene.enter_combat()
	await render(scene, folder, "status_hand")
	for id in [2, 3, 4, 0]:
		scene.play_card(id)
	assert(scene.combat.intention() == 3 and scene.combat.preview(1).damage == 12)
	for resolution in [Vector2i(1280,720), Vector2i(1600,900), Vector2i(1920,1080)]:
		root.size = resolution
		await render(scene, folder, "statuses")
		assert(scene.page.size.x <= 1120 and scene.page.size.y <= 630)
	scene.show_classes()
	scene.resume_combat()
	scene.end_turn()
	assert(scene.combat.enemy_statuses.poison.value == 2)
	await render(scene, folder, "after_poison")
	scene.queue_free()
	await process_frame
	scene = load("res://main.tscn").instantiate()
	scene.store = preload("res://src/profile_store.gd").new(folder.path_join("powers"))
	scene.sandbox = true
	scene.scenario = preload("res://tests/power_checks.gd").scenario()
	scene.run_seed = 4
	root.add_child(scene)
	scene.show_artifacts(scene.options.classes[2])
	scene.confirm(scene.options.artifacts[1])
	scene.enter_combat()
	await power_views(scene, folder, "opening")
	scene.play_card(5)
	assert(scene.combat.preview(2).critical_damage == 33)
	await power_views(scene, folder, "breach")
	for id in [9,3,0]:
		scene.play_card(id)
	scene.end_turn()
	scene.play_card(1)
	await power_views(scene, folder, "pacts")
	scene.show_exhausted()
	await process_frame
	var dialog = scene.get_node("DeckView")
	assert(dialog.visible and dialog.pile == "exhausted" and dialog.inventory.piles.exhausted.any(func(r): return r.name == "Pacte du rempart"))
	dialog.close()
	scene.play_card(11)
	await power_views(scene, folder, "critical")
	quit()

func power_views(scene: Control, folder: String, name_prefix: String) -> void:
	for resolution in [Vector2i(1280,720), Vector2i(1600,900), Vector2i(1920,1080)]:
		root.size = resolution
		await render(scene, folder, name_prefix)
		if scene.page.size.x > 1120 or scene.page.size.y > 630:
			push_error("Débordement " + name_prefix)
			quit(1)
			return

func render(scene: Control, folder: String, screen: String) -> void:
	for frame in 6:
		await RenderingServer.frame_post_draw
	var picture := root.get_texture().get_image()
	print(screen, " ", picture.get_size(), " page ", scene.page.size, " min ", scene.page.get_combined_minimum_size())
	if picture.save_png(folder.path_join(screen + str(root.size.x) + ".png")) != OK:
		push_error("Échec de la capture " + screen)
