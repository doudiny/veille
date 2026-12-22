extends "res://tests/duel_visuals.gd"

func open_group(key: String, n: int, hero: int, count: int, resume := false, encounter := "") -> void:
	if is_instance_valid(scene):
		scene.free()
	scene = load("res://main.tscn").instantiate()
	scene.store = Store.new(folder.path_join("%s_%d" % [key,root.size.x]))
	scene.run_seed = n
	scene.encounter = encounter
	scene.group_size = count if encounter.is_empty() else 0
	scene.sandbox = true
	root.add_child(scene)
	assert(not scene.store.locked)
	if resume:
		button("Reprendre le duel").pressed.emit()
	else:
		scene.page.find_children("*","Button",true,false)[hero].pressed.emit()
		scene.page.find_children("*","Button",true,false)[1].pressed.emit()
		button("Entrer en combat").pressed.emit()
	view = scene.stage.view
	assert(scene.combat.formation.units.size() == count)
	assert(view.lineup.size() == count)
	await layout()

func layout() -> void:
	await settled_hand()
	for i in 4:
		await process_frame
	for node in scene.page.find_children("*","Control",true,false):
		if node is Label or node is Button:
			assert(Rect2(-1,-1,1282,722).encloses(control_bounds(node)),str(control_bounds(node)))
		if node is Card:
			for line in node.find_children("*","Label",true,false):
				assert(control_bounds(node).grow(1).encloses(control_bounds(line)),line.text)

func move(pos: Vector2) -> void:
	var motion := InputEventMouseMotion.new()
	motion.position = pos
	root.push_input(motion,true)

func press(pos: Vector2, down: bool, key := MOUSE_BUTTON_LEFT) -> void:
	var event := InputEventMouseButton.new()
	event.position = pos
	event.button_index = key
	event.pressed = down
	root.push_input(event,true)

func target(slot: int) -> Vector2:
	return scene.aim.zones["foe_%d" % slot].get_center()

func click_target(slot: int) -> void:
	var pos := target(slot)
	move(pos)
	press(pos,true)
	press(pos,false)

func use_card(name: String, slot: int) -> void:
	assert(point(card(name),true))
	if slot:
		click_target(slot)
	await layout()

func test_gestures() -> void:
	await open_group("click",9,0,5)
	assert(view.rogue_actor.visible)
	await capture("cinq")
	await use_card("rogue.feint",0)
	assert(point(card("rogue.bounty"),true))
	var selected: int = scene.aim.selected
	var untouched: Dictionary = scene.combat.snapshot().duplicate(true)
	assert(selected >= 0 and point(button("Deck · 10 "),true))
	await layout()
	var panel = scene.get_node("DeckView")
	assert(point(panel.grid.get_child(2),true))
	assert(point(panel.get_node("Close"),true))
	await layout()
	assert(scene.aim.selected == selected and scene.combat.snapshot() == untouched)
	click_target(5)
	await layout()
	var expected: Dictionary = scene.combat.snapshot()
	assert(expected.energy == 2 and expected.formation.units[4].hp == 10)
	await open_group("drag",9,0,5)
	var own: Vector2 = control_center(card("rogue.feint"))
	press(own,true)
	move(Vector2(280,326))
	assert(scene.aim.dragging)
	await capture("personnelle")
	press(Vector2(280,326),false)
	await layout()
	var before: Dictionary = scene.combat.snapshot()
	var origin: Vector2 = control_center(card("rogue.bounty"))
	for method in ["vide","main","droit","sortie","echap"]:
		press(origin,true)
		move(target(5))
		assert(scene.aim.dragging)
		match method:
			"vide": press(Vector2(410,212),false)
			"main": press(origin,false)
			"droit": press(target(5),true,MOUSE_BUTTON_RIGHT)
			"sortie": scene.aim.notification(Node.NOTIFICATION_WM_MOUSE_EXIT)
			"echap":
				var esc := InputEventKey.new()
				esc.keycode = KEY_ESCAPE
				esc.pressed = true
				root.push_input(esc,true)
		press(origin,false)
		assert(scene.aim.selected == -1 and scene.aim.highlighted().is_empty() and scene.combat.snapshot() == before)
	press(origin,true)
	move(Vector2(700,310))
	move(target(5))
	await capture("visee")
	assert(scene.aim.dragging and scene.aim.anchor == origin)
	press(target(5),false)
	assert(scene.combat.snapshot() == expected)
	for i in 30:
		await process_frame
	await capture("contrat")
	assert(point(button("Terminer le tour"),true))
	assert(scene.combat.formation.phase and not button("Terminer le tour"))
	while scene.combat.formation.pending.size() > 3:
		scene.actor_wait = 0.0
		await process_frame
	var checkpoint: Dictionary = scene.combat.snapshot()
	await open_group("drag",9,0,5,true)
	assert(scene.combat.snapshot() == checkpoint)
	while scene.combat.formation.phase:
		scene.actor_wait = 0.0
		await process_frame
	assert(scene.combat.turn == 2 and scene.combat.metrics.damage_taken == 19)
	await capture("tour2")

func test_spells() -> void:
	await open_group("human",16,1,5)
	assert(scene.combat.hand.size() == 8)
	await capture("huit")
	await open_group("spell",4,1,5)
	await use_card("mage.explosion",2)
	await use_card("mage.word",2)
	await use_card("mage.projectile",2)
	assert(scene.combat.formation.units[1].hp == 0)
	assert("foe_2" not in scene.aim.zones and scene.aim.highlighted().is_empty())
	assert(point(button("Terminer le tour"),true))
	while scene.combat.formation.phase:
		scene.actor_wait = 0.0
		await process_frame
	assert(scene.combat.casting.choice.kind == "target")
	await open_group("spell",4,1,5,true)
	move(target(3))
	await capture("redirection")
	assert(scene.aim.highlighted() == ["foe_3"] and scene.halo.is_visible_in_tree())
	assert("foe_2" not in scene.aim.zones)
	click_target(3)
	assert(scene.combat.formation.units[2].hp == 22 and scene.combat.hand.size() == 5)
	await capture("resolution")
	assert(scene.aim.highlighted().is_empty() and not scene.halo.is_visible_in_tree())

func restart_check(resume: bool) -> void:
	if windowed:
		root.size = SIZES[0]
	await open_group("cross_process",9,0,5,resume)
	var f: Store.Chronicle.Combat = scene.combat
	if not resume:
		await use_card("rogue.bounty",5)
		assert(point(button("Terminer le tour"),true))
		while f.formation.pending.size() > 3:
			await process_frame
	assert(f.formation.pending == ["foe_3","foe_4","foe_5"])
	assert(f.metrics.damage_taken == 4 and f.player_statuses.vulnerable.value == 1)
	assert(f.formation.units[4].statuses.contract.value == 2)
	if resume:
		while f.formation.phase:
			await process_frame
		var control := preload("res://tests/multi_checks.gd").fight(9,5)
		assert(control.play(7,"foe_5") and control.end_turn())
		assert(preload("res://tests/multi_checks.gd").finish(control))
		assert(f.snapshot() == control.snapshot() and f.metrics == control.metrics)
		assert(scene.book.history.size() == 1 and scene.book.profile.damage_taken == 19)
		print("OK / Relance au troisième acteur, 19 PV perdus, bilan et position identiques")
	else:
		print("OK / Fermeture après deux acteurs sur cinq")
	quit()

func check() -> void:
	folder = "user://tests/multi_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--restart-id="):
			var key := arg.trim_prefix("--restart-id=")
			assert(key.is_valid_int() and key.length() < 22)
			folder = "user://tests/multi_restart_" + key
			await restart_check("--resume-multi" in OS.get_cmdline_user_args())
			return
	print(ProjectSettings.globalize_path(folder))
	for size in SIZES:
		if windowed:
			root.size = size
		await test_gestures()
		await test_spells()
		await open_group("trio",5,2,3)
		await capture("trio")
		await use_card("warrior.sword",2)
		assert(scene.combat.formation.units[1].hp < 38)
		await open_group("single",5,2,1)
		await use_card("warrior.sword",0)
		assert(scene.combat.formation.units[0].hp < 38)
		for n in [2,4]:
			await open_group(str(n),5,2,n)
			await use_card("warrior.sword",n)
			assert(scene.combat.metrics.cards_played == 1)
		print("OK / Groupe ",size," — clic, glissement, annulations, 1–5, reprise et redirection")
		if not windowed:
			break
	quit()
