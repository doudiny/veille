extends "res://tests/duel_visuals.gd"

const Tests = preload("res://tests/map_checks.gd")
const Map = Tests.M
const Board = preload("res://src/abbey_view.gd")

func layout() -> void:
	await settled_hand()
	for i in 3: await process_frame
	for item in scene.page.find_children("*","Control",true,false):
		if item.is_visible_in_tree() and (item is Label or item is Button):
			assert(Rect2(-1,-1,1282,722).encloses(control_bounds(item)),str(item.text,control_bounds(item)))

func click(label: String) -> void:
	await layout()
	assert(button(label) and point(button(label),true),label)

func open_map(hero: int, resume := false, seed_value := 2, version := 2) -> void:
	if is_instance_valid(scene): scene.free()
	scene = load("res://main.tscn").instantiate()
	scene.store = Store.new(folder.path_join("%s_%s" % [hero,root.size.x]))
	# Rejouer chaque trajet de référence et ses offres sur leur version.
	# Reprendre une vraie sauvegarde de cette version, sans option de jeu cachée.
	if not resume and version < Map.VERSION:
		var legacy := Tests.start(seed_value,hero,version)
		assert(scene.store.save(legacy.book))
		resume = true
	scene.map_mode = true
	scene.sandbox = true
	scene.run_seed = seed_value
	root.add_child(scene)
	assert(not scene.store.locked)
	if resume:
		await click("Reprendre l’aventure")
	else:
		scene.show_artifacts(scene.options.classes[hero])
		scene.confirm(scene.options.artifacts[1])
		await click("Entrer dans l’abbaye")
	await layout()
	assert(scene.journey.state.world.version == version)

# Le survol ne fait que renseigner. Un seul clic doit suffire, et un nouvel
# envoi de la même demande ne doit ni franchir une autre étape ni repayer.
func take_exit(id: String) -> bool:
	var board: Board = scene.page.get_child(0)
	var j: Tests.J = scene.journey
	var before: Dictionary = scene.book.document().duplicate(true)
	var path: Array = j.state.path.duplicate()
	var hit: Button = board.chart.targets[id]
	assert(id in j.exits() and not hit.disabled and point(hit))
	assert(scene.book.document() == before and not button("Confirmer le déplacement"))
	assert(point(hit,true) and j.state.path == path+[id] and j.state.mode in ["scene","combat"])
	var after: Dictionary = scene.book.document().duplicate(true)
	assert(not j.travel(id) and scene.book.document() == after)
	return true

func route(hero: int, bypass := false) -> void:
	await open_map(hero)
	for depth in range(1,16):
		var j: Tests.J = scene.journey
		var board: Board = scene.page.get_child(0)
		assert(j.state.mode == "map")
		assert(Tests.projection(j))
		if hero == 1 and depth == 8:
			var before: Dictionary = scene.book.document().duplicate(true)
			var zoom_button: Button = button("Zoom") if button("Zoom") else button("Agrandir")
			assert(point(zoom_button,true))
			await layout()
			assert(board.chart.zoom)
			await capture("zoom")
			assert(point(zoom_button,true))
			await layout()
			assert(not board.chart.zoom and scene.book.document() == before)
		var hits := []
		for node in board.snapshot.nodes:
			var hit: Button = board.chart.targets.get(node.id)
			if node.icon == "unknown": assert(not hit)
			if node.state != "available":
				assert(not hit or hit.focus_mode == Control.FOCUS_NONE)
				continue
			assert(hit and hit.focus_mode != Control.FOCUS_NONE)
			var area := hit.get_global_rect()
			assert(area.size.x >= 32 and area.size.y >= 32)
			for other in hits: assert(not area.intersects(other))
			hits.append(area)
		if hero == 1 and depth in [1,2,3,8,13,15]: await capture("carte%d" % depth)
		var dest := Tests.target(j,3 if bypass else hero)
		var known: Array = j.state.journal.duplicate()
		assert(take_exit(dest))
		if j.state.mode == "scene":
			if hero == 1 and depth == 2: await capture("puits")
			await click(j.visit.options[hero if depth == 2 and not bypass else 0].label)
		else:
			assert(j.state.mode == "combat")
			if depth == 8:
				await click("Journal")
				if bypass:
					assert(j.state.quest == "abandoned" and j.state.journal == known)
					await layout()
					var log: RichTextLabel = scene.page.find_children("*","RichTextLabel",true,false).front()
					assert(log.text == "\n\n".join(known) and "beffroi" not in log.text)
					assert(scene.page.find_children("*","Label",true,false).all(func(l): return "abandonnée" not in l.text))
					print("OK / Détour sans avertissement ni révélation ",root.size)
					return
				if hero == 1: await capture("journal")
				await click("Retour")
				assert(scene.stage.visible)
				await open_map(hero,true)
				j = scene.journey
				if hero == 0: await capture("noye")
			for i in 200:
				if j.state.mode != "combat": break
				assert(Tests.turn(j.fight))
				scene.after_action()
			if depth == 15:
				assert(j.state.mode == "complete")
				await capture("fin%d" % hero)
				break
			if j.room.kind in ["elite","mini"]:
				assert(j.state.mode == "map" and j.visit.loot.paid)
				await layout()
				continue
			assert(j.state.mode == "reward")
			if depth == 8:
				var frozen: Dictionary = j.visit.duplicate(true)
				await open_map(hero,true)
				j = scene.journey
				assert(j.visit == frozen and j.visit.loot.paid)
				await capture("butin%d" % hero)
				if hero == 1: await capture("butin")
			await layout()
			assert(point(scene.page.get_child(0).get_node("Offer0"),true))
		await layout()
	print("OK / Abbaye ",root.size," classe ",hero," · 15 étapes, journal, reprise et finale")

func check() -> void:
	folder = "user://tests/map_window_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	print(ProjectSettings.globalize_path(folder))
	for size in SIZES:
		if windowed: root.size = size
		for hero in 3:
			await route(hero)
		await route(2,true)
		if not windowed: break
	quit()
