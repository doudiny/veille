extends "res://tests/map_visuals.gd"

const Vertical = preload("res://tests/vertical_map_checks.gd")
const Summit = preload("res://tests/finale_world_checks.gd")
var fallback := "--fallback-map" in OS.get_cmdline_user_args()

func _initialize() -> void:
	if not OS.is_debug_build() or not windowed or "--test-profile" not in OS.get_cmdline_user_args():
		quit(1)
		return
	isolate_pointer()
	create_timer(150).timeout.connect(func(): quit(1))
	call_deferred("check")

func read_map(j: Tests.J, reduced: bool, key: String) -> Board:
	if is_instance_valid(scene): scene.free()
	var disk := Store.new(folder.path_join("%s_%d" % [key,root.size.x]))
	var saved: Dictionary = j.book.document().duplicate(true)
	assert(disk.save(j.book))
	scene = load("res://main.tscn").instantiate()
	scene.store = disk
	scene.map_mode = true
	scene.sandbox = true
	scene.run_seed = 2
	root.add_child(scene)
	scene.stage.reduce_effects(reduced)
	await click("Reprendre l’aventure")
	await layout()
	assert(scene.book.document() == saved and not disk.locked)
	var board: Board = scene.page.get_child(0)
	assert((board.chart is Board.Preview) == fallback and board.chart.reduced == reduced)
	assert(board.chart.zoom and Tests.projection(scene.journey))
	return board

func move_to(at: Vector2, relative := Vector2.ZERO, held := false) -> void:
	var event := InputEventMouseMotion.new()
	event.position = at
	event.relative = relative
	if held: event.button_mask = MOUSE_BUTTON_MASK_LEFT
	root.push_input(event,true)

func mouse(at: Vector2, down: bool, index := MOUSE_BUTTON_LEFT, twice := false) -> void:
	var event := InputEventMouseButton.new()
	event.position = at
	event.button_index = index
	event.pressed = down
	event.double_click = twice
	if index == MOUSE_BUTTON_LEFT and down: event.button_mask = MOUSE_BUTTON_MASK_LEFT
	root.push_input(event,true)

func wheel(at: Vector2, direction: MouseButton) -> void:
	move_to(at)
	mouse(at,true,direction)
	mouse(at,false,direction)

func gesture(start_at: Vector2, delta: Vector2, back := false) -> void:
	move_to(start_at)
	mouse(start_at,true)
	move_to(start_at+delta,delta,true)
	if back: move_to(start_at,-delta,true)
	mouse(start_at if back else start_at+delta,false)

func fixed_controls(board: Board) -> Array:
	var result := []
	for item in [board.get_node("BossPortrait"),board.get_node("BossHint"),
			button("Recentrer sur moi"),button("Journal"),button("Deck · 10 ")]:
		assert(item and item.is_visible_in_tree())
		result.append(control_bounds(item))
	return result

func destinations(board: Board) -> bool:
	var exits: Array = scene.journey.exits()
	var areas := []
	for node in board.snapshot.nodes:
		var target: Button = board.chart.targets.get(node.id)
		if node.icon == "unknown":
			assert(not target)
		elif node.id in exits:
			assert(target and target.is_visible_in_tree() and target.focus_mode != Control.FOCUS_NONE)
			var rect := control_bounds(target)
			assert(rect.size.x >= 32 and rect.size.y >= 32 and rect.end.y <= board.chart.size.y)
			for previous in areas: assert(not rect.intersects(previous))
			areas.append(rect)
		else:
			assert(not target or target.focus_mode == Control.FOCUS_NONE)
	return areas.size() == exits.size()

func scroll(board: Board) -> bool:
	var chart := board.chart
	var first: Button = chart.targets["1a"]
	var start_at := control_center(first)
	var fixed := fixed_controls(board)
	var saved: Dictionary = scene.book.document().duplicate(true)
	var camera = chart.camera
	var distance: float = chart.gap
	assert(camera.offset == 0 and destinations(board))
	assert(not chart.targets[Map.END].is_visible_in_tree() and point(first))
	assert(chart.hot == "1a" and board.hover_label.text == "Sanctuaire")
	await capture("depart")
	# Un mouvement horizontal seul ou annulé reste un geste sans voyage.
	gesture(start_at,Vector2(9,0))
	gesture(start_at,Vector2(9,0),true)
	gesture(start_at,Vector2(0,-9))
	assert(scene.book.document() == saved and camera.offset == 0)
	gesture(start_at,Vector2(0,120))
	await layout()
	assert(camera.offset > 0 and scene.book.document() == saved)
	await click("Recentrer sur moi")
	await layout()
	assert(camera.offset == 0 and control_center(first).is_equal_approx(start_at))
	await click("Deck · 10 ")
	await layout()
	assert(scene.has_node("DeckView"))
	var at := Vector2(380,272)
	wheel(at,MOUSE_BUTTON_WHEEL_UP)
	await layout()
	assert(camera.offset == 0 and scene.book.document() == saved)
	scene.get_node("DeckView").close()
	await layout()
	wheel(start_at,MOUSE_BUTTON_WHEEL_UP)
	await layout()
	assert(camera.offset > 0)
	for i in 40: wheel(at,MOUSE_BUTTON_WHEEL_UP)
	await layout()
	assert(camera.offset == camera.limit and not first.is_visible_in_tree())
	assert(fixed_controls(board) == fixed and point(chart.targets[Map.END],true))
	assert(board.hover_label.text == board.snapshot.boss_label)
	await capture("brume")
	for i in 40: wheel(at,MOUSE_BUTTON_WHEEL_DOWN)
	await layout()
	assert(camera.offset == 0 and scene.book.document() == saved)
	await click("Vue complète")
	await layout()
	assert(not chart.zoom and is_equal_approx(distance,chart.gap*3) and destinations(board))
	assert(chart.targets[Map.END].is_visible_in_tree() and control_center(chart.targets[Map.END]).y < start_at.y)
	wheel(at,MOUSE_BUTTON_WHEEL_UP)
	assert(camera.offset == 0 and fixed_controls(board) == fixed)
	await capture("ensemble")
	await click("Agrandir")
	await layout()
	assert(chart.zoom and control_center(first).is_equal_approx(start_at))
	assert(scene.book.document() == saved and scene.store.load_profile().document() == saved)
	return true
