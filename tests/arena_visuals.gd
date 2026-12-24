extends "res://tests/abbey_world_visuals.gd"

const Cases = preload("res://tests/arena_cases.gd")
const Widow = preload("res://tests/widow_checks.gd")
const Impacts = preload("res://src/impact_bridge.gd")

func _initialize() -> void:
	if not OS.is_debug_build() or not windowed or "--test-profile" not in OS.get_cmdline_user_args():
		printerr("Les arènes demandent Godot en fenêtre avec assertions et --test-profile.")
		quit(1)
		return
	isolate_pointer()
	create_timer(300).timeout.connect(func(): quit(1))
	call_deferred("check")

func check() -> void:
	var base := "user://tests/arenes_ui_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	print("Arènes · ",ProjectSettings.globalize_path(base))
	var runs := Cases.groups()
	for id in Cases.EVENTS: runs[id] = Cases.event(id)
	for id in Cases.BOSSES: runs[id] = Cases.finale(id)
	assert(runs.size() == 12)
	for key in runs:
		var j: J = runs[key]
		print("Arène ",key," · graine ",j.run.seed," · ",j.state.path.back()," · ",j.visit.encounter)
	for size in SIZES:
		root.size = size
		await process_frame
		for key in runs:
			folder = base.path_join(key)
			if not await inspect_room(runs[key],key):
				printerr("Arène interrompue ",key," · ",size)
				quit(1)
				return
		folder = base.path_join("bestiaire")
		assert(await gallery())
		assert(root.size == size)
		print("OK / Arènes 3a.8a · ",size," · neuf lieux, trois élites, effets fixes et animés, visée et reprise")
	scene.free()
	quit(0)

func location(id: String, special := false) -> bool:
	var stage = scene.stage
	assert(stage.is_visible_in_tree() and stage.position.y == 32)
	assert(stage.view.arena_id == id and stage.view.arena_elite == special,
		str(id," · ",stage.view.arena_id," · élite ",stage.view.arena_elite))
	var image: Texture2D = stage.view.arena.texture
	return image != null and image.resource_path == "res://veille_visuals/arenas/"+id+".png"

func cursor(at: Vector2) -> void:
	var movement := InputEventMouseMotion.new()
	movement.position = at
	root.push_input(movement,true)

func inspect_room(j: J, key: String) -> bool:
	var id := key.trim_suffix("_elite")
	var special := key.ends_with("_elite")
	var disk := Store.new(folder.path_join("2_"+str(root.size.x)))
	assert(disk.save(j.book))
	await open_map(2,true,j.run.seed,9)
	assert(location(id,special) and scene.combat.snapshot() == j.fight.snapshot())
	assert(scene.book.document() == j.book.document() and inspect_panels(scene.combat))
	var f: C = scene.combat
	assert(scene.page.find_child("HeroVitals",true,false).is_visible_in_tree())
	assert(scene.fan.is_visible_in_tree() and scene.aim.buttons.size() == f.hand.size())
	if Cases.SIZES.has(key):
		assert(f.living_targets().size() == Cases.SIZES[key])
	cursor(Vector2(14,340))
	await capture("combat")
	if key == "cemetery": assert(await motion_check())
	if key == "chapel":
		var anchor: Transform2D = scene.stage.view.figures.foe_1.transform
		assert(chapel_layout(anchor))
		var intent: Control = scene.page.find_child("Intent_foe_1",true,false)
		assert("Allumer les derniers cierges" in intent.tooltip_text)
		for label in intent.find_child("Bubble",true,false).find_children("*","Label",true,false):
			var font: Font = label.get_theme_font("font")
			assert(font.get_string_size(label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,label.get_theme_font_size("font_size")).x <= label.size.x)
		await click("Terminer le tour")
		for frame in 540:
			assert(scene.stage.view.figures.foe_1.transform == anchor)
			if not f.formation.phase: break
			await process_frame
		await layout()
		assert(f.turn == 2 and f.living_targets() == Widow.ACTORS and inspect_panels(f))
		assert(location(id) and chapel_layout(anchor))
		assert(await aiming(f))
		var after := f.snapshot().duplicate(true)
		await open_map(2,true,j.run.seed,9)
		assert(location(id) and scene.combat.snapshot() == after and chapel_layout(anchor))
		await capture("invocation")
	elif key == "nave":
		assert(await aiming(f))
	elif key == "confessional":
		# Rouvrir le dialogue de victoire sans combat actif. L’offre et
		# l’identité du lieu doivent provenir de la même visite sauvegardée.
		var current: J = scene.journey
		assert(World.clear_fight(current) and current.state.mode == "reward")
		var before: Dictionary = current.book.document().duplicate(true)
		assert(disk.save(current.book))
		await open_map(2,true,j.run.seed,9)
		assert(scene.journey.fight == null and scene.book.document() == before)
		assert(location(id) and scene.page.has_node("CombatResult"))
		await create_timer(.25).timeout
		await capture("butin")
	return true

# La Veuve reste au fond, même seule. Les identifiants suivent le tour de jeu.
func chapel_layout(anchor: Transform2D) -> bool:
	var view = scene.stage.view
	assert(view.figures.foe_1.transform == anchor)
	var last := 0.0
	for id in ["foe_2","foe_3","foe_4","foe_1"]:
		if not view.figures.has(id): continue
		var x: float = view.figures[id].position.x
		var area: Rect2 = scene.aim.zones[id]
		var panel: Control = scene.page.find_child("Intent_"+id,true,false)
		assert(area.position.x > last and area.get_center().x == x)
		assert(absf(panel.get_global_rect().get_center().x - x) <= 1)
		assert(Impacts.center(view,id).x == x)
		last = area.end.x
	return scene.aim.zones.size() == view.figures.size()

# Une attaque en cours de visée doit isoler chaque silhouette, y compris
# les trois cierges invoqués. Sortir de la visée conserve le combat exact.
func aiming(f: C) -> bool:
	var before := f.snapshot().duplicate(true)
	var attack: Button
	for index in f.hand:
		if f.model_for(index).target == "single_enemy" and not scene.aim.buttons[index].disabled:
			attack = scene.aim.buttons[index]
			break
	assert(attack and point(attack,true) and scene.aim.selected >= 0)
	for actor in f.living_targets():
		var area: Rect2 = scene.aim.zones[actor]
		cursor(area.get_center())
		for tick in 3: await process_frame
		assert(scene.aim.highlighted() == [actor] and scene.halo.is_visible_in_tree())
		assert(scene.halo.mask_view.targets == [actor])
		if actor == f.living_targets().back(): await capture("visee")
	scene.aim.cancel()
	cursor(Vector2(14,340))
	await layout()
	return not scene.halo.is_visible_in_tree() and before == f.snapshot()

# Le bord gauche à hauteur du sol ne contient ni acteur ni interface.
# Contrôler les pixels rendus plutôt que la valeur du réglage seule.
func mist() -> PackedByteArray:
	await RenderingServer.frame_post_draw
	var ratio := root.size.x / 1280.0
	var region := Rect2i(Vector2(12,370)*ratio,Vector2(120,50)*ratio)
	return root.get_texture().get_image().get_region(region).get_data()

func motion_check() -> bool:
	var before: Dictionary = scene.book.document().duplicate(true)
	var toggle: CheckButton = scene.page.find_child("ReduceEffects",true,false)
	assert(toggle and scene.stage.view.motion and not toggle.button_pressed)
	for reduced in [false,true]:
		if reduced:
			assert(point(toggle,true))
			cursor(Vector2(14,340))
			await layout()
			assert(toggle.button_pressed and not scene.stage.view.motion)
			await capture("immobile")
		var first := await mist()
		await create_timer(.6).timeout
		var second := await mist()
		assert(not first.is_empty() and (first == second) == reduced,str("Effets réduits ",reduced))
	assert(point(toggle,true) and scene.stage.view.motion)
	return scene.book.document() == before

# Changer de contexte sur la même scène. Le combat isolé a sa propre
# sauvegarde et son décor de finale, y compris durant l’introduction.
func gallery() -> bool:
	if is_instance_valid(scene): scene.free()
	scene = load("res://main.tscn").instantiate()
	scene.store = Store.new(folder.path_join(str(root.size.x)))
	scene.map_mode = true
	scene.sandbox = true
	scene.run_seed = 2
	var pending := Cases.event("flooded")
	assert(scene.store.save(pending.book))
	root.add_child(scene)
	await click("Reprendre l’aventure")
	await layout()
	assert(location("flooded"))
	await click("Retour aux profils")
	await click("Bestiaire")
	await layout()
	var panel = scene.page.get_node("Bestiary")
	assert(point(panel.get_node("Tab_boss"),true))
	await layout()
	assert(point(panel.get_node("Trial_faceless_abbot"),true))
	await click("Choisir mon personnage")
	await layout()
	assert(scene.store.path.begins_with("user://tests/") and scene.encounter == "faceless_abbot")
	scene.show_artifacts(scene.options.classes[2])
	scene.confirm(scene.options.artifacts[1])
	await click("Entrer en combat")
	await layout()
	assert(location("archive") and scene.page.has_node("BossIntro"))
	await capture("ouverture")
	await click("Passer")
	await layout()
	assert(location("archive") and inspect_panels(scene.combat))
	await click("Retour aux profils")
	await click("Bestiaire")
	await click("Retour à l’aventure")
	await click("Reprendre l’aventure")
	await layout()
	return location("flooded") and scene.book.document() == pending.book.document()
