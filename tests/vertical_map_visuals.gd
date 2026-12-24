extends "res://tests/vertical_map_ui.gd"

func check() -> void:
	folder = "user://tests/vertical_map_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	assert(DirAccess.make_dir_recursive_absolute(folder) == OK)
	print("Carte verticale · ",ProjectSettings.globalize_path(folder))
	for size in SIZES:
		root.size = size
		await process_frame
		if not await scenario():
			quit(1)
			return
		assert(root.size == size)
		print("OK / Carte verticale 3a.7a · ",size," · ",("secours" if fallback else "gravure"),
			" · molette, glissement 8/9, double clic, clavier, brume, secrets et reprise")
	scene.free()
	quit(0)

func scenario() -> bool:
	var board := await read_map(Tests.start(2,2,Map.VERSION),false,"depart")
	assert(await scroll(board))
	assert(await first_step(board,false))
	board = await read_map(Tests.start(2,2,Map.VERSION),true,"reduit")
	assert(await first_step(board,true))
	assert(await inspect_bell())
	var summit := Summit.summit(2,6)
	board = await read_map(summit,true,"sommet")
	assert(destinations(board) and board.chart.targets[Map.END].is_visible_in_tree())
	assert(is_equal_approx(board.chart.camera.offset,board.chart.camera.limit))
	await capture("sommet")
	assert(take_exit(Map.END))
	await layout()
	assert(scene.journey.state.path.size() == 16)
	assert(scene.page.has_node("BossIntro"))
	return true

func first_step(board: Board, quiet: bool) -> bool:
	var first: Button = board.chart.targets["1a"]
	# Voyager depuis la vue complète vérifie aussi le recadrage après la salle.
	if quiet:
		await click("Vue complète")
		await layout()
		assert(not board.chart.zoom)
	gesture(control_center(first),Vector2(8,0))
	await layout()
	var j: Tests.J = scene.journey
	assert(j.state.path == [Map.START,"1a"] and j.state.mode == "scene")
	var offer := button(j.visit.options[1].label)
	assert(offer and point(offer))
	var paid: Dictionary = j.book.document().duplicate(true)
	mouse(control_center(offer),true,MOUSE_BUTTON_LEFT,true)
	mouse(control_center(offer),false)
	assert(j.book.document() == paid and j.state.mode == "scene")
	assert(point(offer,true))
	await layout()
	assert(j.state.mode == "map" and j.state.gold == paid.active.journey.gold+10)
	assert(j.state.path == [Map.START,"1a"])
	var next_board: Board = scene.page.get_child(0)
	var chart := next_board.chart
	assert(chart.zoom and chart.reduced == quiet and destinations(next_board))
	var initial: float = chart.mist_time
	var progress: float = chart.reveal
	var positions: Dictionary = chart.coords.duplicate()
	var saved: Dictionary = scene.book.document().duplicate(true)
	assert(not chart.targets.has(Map.SECRET) and not chart.model.legend.has("secret"))
	if quiet:
		assert(progress == 1)
	else:
		assert(progress > 0 and progress < 1)
		await capture("dissipation")
	await create_timer(.67).timeout
	assert(chart.coords == positions and chart.reveal == 1)
	assert(chart.mist_time == initial if quiet else chart.mist_time > initial)
	assert(scene.book.document() == saved and scene.store.load_profile().document() == saved)
	if quiet: await capture("immobile")
	var well: Button = chart.targets[Map.WELL]
	well.grab_focus()
	await process_frame
	assert(well.has_focus() and chart.hot == Map.WELL and scene.book.document() == saved)
	for down in [true,false]:
		var key := InputEventKey.new()
		key.keycode = KEY_ENTER
		key.pressed = down
		root.push_input(key,true)
	await layout()
	assert(j.state.path == [Map.START,"1a",Map.WELL] and j.state.mode == "scene")
	await click(j.visit.options[1].label)
	await layout()
	next_board = scene.page.get_child(0)
	assert(j.state.mode == "map" and Tests.projection(j) and next_board.snapshot.legend.has("secret"))
	var secret: Button = next_board.chart.targets[Map.SECRET]
	assert(secret.focus_mode == Control.FOCUS_NONE and point(secret,true))
	assert(Map.SECRET not in j.exits() and j.state.path.size() == 3)
	if quiet: await capture("sacristie")
	return true

func inspect_bell() -> bool:
	var board := await read_map(Vertical.bell_path(),false,"beffroi")
	var chart := board.chart
	var saved: Dictionary = scene.book.document().duplicate(true)
	var bell: Button = chart.targets[Map.BELL]
	assert(destinations(board) and chart.reveal == 1 and chart.camera.offset > 0)
	assert(chart.coords["4a"].y >= chart.size.y*.75-1)
	assert(bell.focus_mode == Control.FOCUS_NONE and bell.accessibility_name == "Combat")
	assert(point(bell,true) and board.hover_label.text == "Combat")
	assert(scene.book.document() == saved and Tests.projection(scene.journey))
	await capture("quatrieme")
	var home: Dictionary = chart.coords.duplicate()
	wheel(control_center(bell),MOUSE_BUTTON_WHEEL_DOWN)
	await layout()
	assert(home != chart.coords)
	await click("Recentrer sur moi")
	await layout()
	assert(home == chart.coords and scene.book.document() == saved)
	return true
