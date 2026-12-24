extends "res://tests/vertical_map_ui.gd"

const Paths = preload("res://tests/path_replays.gd")

func check() -> void:
	folder = "user://tests/chemins_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	assert(DirAccess.make_dir_recursive_absolute(folder) == OK)
	print("Chemins · ",ProjectSettings.globalize_path(folder))
	var crossing := select_crossing()
	assert(not crossing.is_empty(),"Aucun croisement sur les graines examinées")
	print("Croisement · graine ",crossing.number," · ",crossing.source," → ",crossing.to," croise ",crossing.other," → ",crossing.dest)
	for size in SIZES:
		root.size = size
		await process_frame
		if not await scenario(crossing):
			quit(1)
			return
		assert(root.size == size)
		print("OK / Chemins 3a.7b · ",size," · ",("secours" if fallback else "gravure"),
			" · v8/v9, navigation, embranchement, croisement et sommet")
	scene.free()
	quit(0)

# Préférer le croisement d'une bifurcation dont les deux départs sont visibles
# ensemble juste avant le choix. Ne pas confondre un croisement et une jonction.
func select_crossing() -> Dictionary:
	var selected := {}
	for n in [2,1,3,4,5,6,7,8,9,10]:
		var j := Tests.start(n,2,9)
		var rooms: Dictionary = j.state.world.rooms
		for id in rooms:
			var depth: int = rooms[id].depth
			if id == Map.SECRET or depth not in range(4,13): continue
			for other in rooms:
				if other == Map.SECRET or rooms[other].depth != depth or other == id: continue
				for to in Map.exits(j.state.world,id,[]):
					for dest in Map.exits(j.state.world,other,[]):
						var dx: int = rooms[id].lane-rooms[other].lane
						if dx*(rooms[to].lane-rooms[dest].lane) >= 0: continue
						var candidate := {"number":n,"source":id,"to":to,"other":other,"dest":dest}
						for parent in rooms:
							if parent == Map.SECRET or rooms[parent].depth != depth-1: continue
							if id in rooms[parent].edges and other in rooms[parent].edges:
								candidate.parent = parent
								return candidate
						if selected.is_empty():
							var route := Paths.route(j,id)
							for parent in route.slice(0,-1):
								if Map.exits(j.state.world,parent,[]).size() > 1: candidate.parent = parent
							if candidate.has("parent"): selected = candidate
	return selected

func links(board: Board) -> bool:
	assert(not board.chart.has_node("RouteBridges"))
	var nodes := Vertical.nodes(board.snapshot)
	for id in board.chart.targets: assert(nodes.has(id))
	var current: String = scene.journey.state.path.back()
	var exits := []
	for edge in board.snapshot.edges:
		assert(nodes.has(edge.from) and nodes.has(edge.to))
		if edge.from == current:
			assert(edge.state == "available")
			exits.append(edge.to)
	return exits == scene.journey.exits()

func try_crossing(board: Board, crossing: Dictionary) -> bool:
	var coords: Dictionary = board.chart.coords
	var at = Geometry2D.segment_intersects_segment(coords[crossing.source],coords[crossing.to],
		coords[crossing.other],coords[crossing.dest])
	assert(at is Vector2 and board.chart.zoom)
	var frozen: Dictionary = scene.book.document().duplicate(true)
	var choices: Array = scene.journey.exits()
	# Cliquer sur le croisement lui-même ne permet pas de changer de voie.
	gesture(board.chart.get_global_transform()*at,Vector2.ZERO)
	await layout()
	assert(scene.book.document() == frozen and choices == scene.journey.exits())
	return scene.store.load_profile().document() == frozen

func both_views(board: Board, label: String) -> bool:
	var frozen: Dictionary = scene.book.document().duplicate(true)
	assert(board.chart.zoom and destinations(board) and Tests.projection(scene.journey))
	if scene.journey.state.world.version == 9: assert(links(board))
	move_to(Vector2(10,710))
	await capture(label+"_proche")
	await click("Vue complète")
	await layout()
	assert(not board.chart.zoom and destinations(board))
	if scene.journey.state.world.version == 9: assert(links(board))
	move_to(Vector2(10,710))
	await capture(label+"_ensemble")
	await click("Agrandir")
	await layout()
	assert(board.chart.zoom and destinations(board) and scene.book.document() == frozen)
	return scene.store.load_profile().document() == frozen

func scenario(crossing: Dictionary) -> bool:
	var n: int = crossing.number
	var board := await read_map(Tests.start(n,2,8),true,"temoin")
	assert(await both_views(board,"v8_depart"))
	var positions: Dictionary = board.chart.coords.duplicate()
	board = await read_map(Tests.start(n,2,9),true,"depart")
	assert(board.chart.coords == positions)
	assert(await both_views(board,"v9_depart") and await scroll(board))
	var rope := Tests.start(n,2,9)
	assert(Paths.approach(rope,Map.WELL) and rope.travel(Map.WELL) and rope.choose(1))
	board = await read_map(rope,true,"sacristie")
	assert(Vertical.nodes(board.snapshot).has(Map.SECRET) and links(board))
	for id in positions: assert(positions[id].x == board.chart.coords[id].x,str("Décalage après révélation de la corde ",id))
	var j := Tests.start(n,2,9)
	assert(Paths.approach(j,crossing.parent) and Paths.Cases.advance(j,crossing.parent))
	assert(j.exits().size() > 1)
	board = await read_map(j,true,"choix")
	assert(await both_views(board,"v9_choix"))
	var steps := Paths.route(j,crossing.source)
	assert(not steps.is_empty() and take_exit(steps.front()))
	assert(Paths.approach(j,crossing.source) and Paths.Cases.advance(j,crossing.source))
	board = await read_map(j,true,"croisement")
	assert(await both_views(board,"v9_croisement"))
	assert(await try_crossing(board,crossing))
	assert(scene.journey.exits() == j.exits())
	assert(take_exit(crossing.to))
	assert(scene.journey.state.path.back() == crossing.to)
	assert(Paths.Cases.advance(j,crossing.to) and Paths.approach(j,Map.END))
	board = await read_map(j,true,"sommet")
	assert(is_equal_approx(board.chart.camera.offset,board.chart.camera.limit))
	assert(await both_views(board,"v9_sommet"))
	assert(take_exit(Map.END))
	await layout()
	assert(scene.journey.state.path.size() == 16 and scene.page.has_node("BossIntro"))
	return true
