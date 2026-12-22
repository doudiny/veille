extends "res://tests/map_visuals.gd"

const World = preload("res://tests/abbey_world_checks.gd")
const J = Tests.J
const C = Tests.C

var fallback := "--fallback-map" in OS.get_cmdline_user_args()

func _initialize() -> void:
	if not OS.is_debug_build():
		quit(1)
		return
	# Les trois résolutions et leurs reprises dépassent ensemble les 60 s
	# du duel. Les délais par action restent vérifiés dans chaque scénario.
	create_timer(120).timeout.connect(func(): quit(1))
	call_deferred("check")

func check() -> void:
	if not windowed or "--test-profile" not in OS.get_cmdline_user_args():
		printerr("Utiliser une fenêtre et --test-profile pour les contrôles de l’abbaye.")
		quit(1)
		return
	var base := "user://tests/abbaye_3a1_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	print(ProjectSettings.globalize_path(base))
	var five := World.locate("",5)
	var executioner := World.locate("executioner")
	var prior := World.locate("prior")
	print("Groupe de cinq ",five," · Bourreau ",executioner," · Prieur ",prior)
	for size in SIZES:
		root.size = size
		folder = base.path_join("depart")
		assert(await introduction())
		folder = base.path_join("depart_v4")
		# La v4 reste une vraie partie sauvegardée depuis l’arrivée de la v5.
		var legacy := Store.new(folder.path_join("2_"+str(root.size.x)))
		assert(legacy.save(Tests.start(2,2,4).book))
		await open_map(2,true,2,4)
		assert(Tests.projection(scene.journey) and scene.journey.state.world.catalog == 3)
		await capture("depart")
		for key in ["matron","name_devourer","twins"]:
			folder = base.path_join(key)
			assert(await new_elite(key))
		folder = base.path_join("groupe")
		assert(await group_target(five))
		folder = base.path_join("bourreau")
		assert(await elite(executioner,"executioner"))
		folder = base.path_join("prieur")
		assert(await elite(prior,"prior"))
		folder = base.path_join("finale")
		assert(await boss())
		print("OK / Abbaye 3a.2 ",size," · ",("secours" if fallback else "gravure"),
			" · v3 et v4, survol, légende, zoom, offre, cible 5, cinq élites, transformation et reprises")
	quit(0)

# Le survol ne déplace pas le héros et ne dévoile pas l’identité d’une élite.
func enter(id: String, expected: String) -> bool:
	var board: Board = scene.page.get_child(0)
	var before: Dictionary = scene.book.document().duplicate(true)
	var hit: Button = board.chart.targets[id]
	assert(hit.focus_mode != Control.FOCUS_NONE and hit.accessibility_name == expected)
	assert(point(hit) and board.hover_label.text.begins_with(expected))
	assert(scene.book.document() == before)
	if expected == "Élite": await capture("categorie")
	assert(take_exit(id))
	await layout()
	assert(scene.journey.state.path.back() == id and scene.stage.visible)
	return true

func introduction() -> bool:
	await open_map(2,false,2,3)
	var board: Board = scene.page.get_child(0)
	var j: J = scene.journey
	var before: Dictionary = j.book.document().duplicate(true)
	assert(Tests.projection(j) and j.state.world.version == 3)
	assert((board.chart is Board.Preview) == fallback)
	assert(board.snapshot.boss_label == "Grand Sonneur" and not board.snapshot.legend.has("miniboss"))
	var summit: Button = board.chart.targets[Map.END]
	assert(summit.accessibility_name == "Grand Sonneur" and summit.focus_mode == Control.FOCUS_NONE)
	assert(point(summit,true) and board.hover_label.text == "Grand Sonneur" and j.book.document() == before)
	await capture("annonce")
	await click("Légende" if fallback else "Légende    −")
	assert(not (board.legend.visible if fallback else board.chart.legend))
	await click("Légende" if fallback else "Légende    +")
	assert(board.legend.visible if fallback else board.chart.legend)
	await click("Zoom" if fallback else "Agrandir")
	await layout()
	assert(board.chart.zoom and point(board.chart.targets["1c"]))
	await capture("zoom")
	await click("Zoom" if fallback else "Vue complète")
	await layout()
	assert(not board.chart.zoom and j.book.document() == before)
	assert(await enter("1c","Combat"))
	# Résoudre ce combat normalement, avec les options réelles de la main.
	for step in 150:
		if j.state.mode != "combat": break
		assert(Tests.turn(j.fight))
		scene.after_action()
	assert(j.state.mode == "reward" and j.visit.offers.size() == 3)
	var frozen: Dictionary = j.book.document().duplicate(true)
	var offer: Button = scene.page.get_child(0).get_node("Offer0")
	await layout()
	assert(point(offer) and j.book.document() == frozen)
	await open_map(2,true,2,3)
	assert(scene.book.document() == frozen and point(scene.page.get_child(0).get_node("Offer0"),true))
	await layout()
	assert(scene.book.active.deck.instances.size() == 11 and scene.journey.state.mode == "map")
	return true

# Les longues traversées sont préparées en mémoire par les mêmes aides que
# les tests de reprise. Le dernier déplacement se fait toujours dans la vue.
func prepare(found: Dictionary, caption: String, version := 3) -> bool:
	var j := Tests.start(found.seed,2,version)
	assert(World.reach(j,found.id) and Tests.projection(j))
	var disk := Store.new(folder.path_join("2_"+str(root.size.x)))
	assert(disk.save(j.book))
	await open_map(2,true,found.seed,version)
	assert(scene.journey.state == j.state)
	assert(await enter(found.id,caption))
	return true

func new_elite(key: String) -> bool:
	var found := World.locate(key,0,4)
	assert(await prepare(found,"Élite",4))
	var f: C = scene.combat
	assert(f.formation.initial == Map.E.group(key).positions and inspect_panels(f))
	await capture(key)
	await click("Terminer le tour")
	for tick in 360:
		if not f.formation.phase: break
		await process_frame
	await layout()
	assert(f.turn == 2 and inspect_panels(f))
	var before := f.snapshot().duplicate(true)
	await open_map(2,true,found.seed,4)
	assert(scene.combat.snapshot() == before and inspect_panels(scene.combat))
	await capture("reprise-"+key)
	return true

func inspect_panels(f: C) -> bool:
	var panels := []
	for unit in f.formation.units:
		if unit.hp <= 0: continue
		var panel: PanelContainer = scene.page.find_child("Intent_"+unit.id,true,false)
		assert(panel and panel.is_visible_in_tree() and point(panel))
		assert(C.Formation.MODELS[unit.model].name in panel.tooltip_text)
		var rect := panel.get_global_rect()
		assert(Rect2(0,0,1280,720).encloses(rect))
		for other in panels: assert(not rect.intersects(other),str(rect," ",other))
		panels.append(rect)
		for label in panel.find_children("*","Label",true,false):
			assert(rect.grow(1).encloses(label.get_global_rect()),label.text)
	return panels.size() == f.living_targets().size()

func guide() -> String:
	return scene.page.find_child("Intent_foe_1",true,false).tooltip_text

func group_target(found: Dictionary) -> bool:
	assert(await prepare(found,"Combat"))
	var f: C = scene.combat
	assert(f.formation.units.size() == 5 and inspect_panels(f))
	var before := f.snapshot().duplicate(true)
	await capture("cinq")
	# Attaque directe en main, avec le dernier acteur comme cible.
	var attack := -1
	for id in f.hand:
		if f.model_for(id).target == "single_enemy" and f.preview(id,"foe_5").damage > 0:
			attack = id
			break
	assert(attack >= 0 and point(scene.aim.buttons[attack],true))
	assert(scene.aim.selected == attack and f.snapshot() == before)
	var cancel := InputEventKey.new()
	cancel.keycode = KEY_ESCAPE
	cancel.pressed = true
	root.push_input(cancel,true)
	assert(scene.aim.selected == -1 and f.snapshot() == before)
	assert(point(scene.aim.buttons[attack],true))
	var pos: Vector2 = scene.aim.zones.foe_5.get_center()
	var motion := InputEventMouseMotion.new()
	motion.position = pos
	root.push_input(motion,true)
	await capture("visee")
	for down in [true,false]:
		var event := InputEventMouseButton.new()
		event.position = pos
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		root.push_input(event,true)
	await layout()
	for index in 4: assert(f.formation.units[index].hp == before.formation.units[index].hp)
	assert(f.formation.units[4].hp < before.formation.units[4].hp)
	var after := f.snapshot().duplicate(true)
	await open_map(2,true,found.seed,3)
	assert(scene.combat.snapshot() == after and inspect_panels(scene.combat))
	return true

func elite(found: Dictionary, key: String) -> bool:
	assert(await prepare(found,"Élite"))
	var f: C = scene.combat
	assert(f.focus.model == key and inspect_panels(f))
	if key == "executioner":
		assert(World.Bestiary.step(f) and World.Bestiary.step(f))
		f._hit(C.Statuses.ENEMY,19,C.Statuses.CARD,C.Statuses.PLAYER)
		scene.after_action()
		await layout()
		assert("Interruption  ·  19 / 20 PV" in guide())
		await capture("interruption")
		f._hit(C.Statuses.ENEMY,1,C.Statuses.CARD,C.Statuses.PLAYER)
		scene.after_action()
		await layout()
		assert("Interruption  ·  20 / 20 PV" in guide() and f.focus.ai.intent == "stagger")
	else:
		assert("−6 PV au Prieur" in guide())
		await capture("energie")
		await click("Terminer le tour")
		for frame in 240:
			if not f.formation.phase: break
			await process_frame
		await layout()
		assert(f.turn == 2 and f.energy == 2 and f.enemy_hp == 76)
	var after := f.snapshot().duplicate(true)
	await open_map(2,true,found.seed,3)
	assert(scene.combat.snapshot() == after and inspect_panels(scene.combat))
	return true

func boss() -> bool:
	assert(await prepare({"seed":2,"id":Map.END},"Grand Sonneur"))
	var f: C = scene.combat
	assert(inspect_panels(f) and "Résonance 0/10  ·  Glas 6" in guide())
	assert(point(scene.aim.buttons[f.hand.front()],true))
	await layout()
	assert("Résonance 1/10  ·  Glas 8" in guide())
	await capture("resonance")
	f._hit(C.Statuses.ENEMY,f.enemy_hp-95,C.Statuses.CARD,C.Statuses.PLAYER)
	scene.after_action()
	await layout()
	var transformation: String = f.intentions().foe_1.name
	assert("???" in guide() and transformation not in guide())
	await capture("inconnu")
	var before := f.snapshot().duplicate(true)
	await open_map(2,true,2,3)
	assert(scene.combat.snapshot() == before and "???" in guide())
	await click("Terminer le tour")
	for frame in 240:
		if not scene.combat.formation.phase: break
		await process_frame
	await layout()
	assert(scene.combat.focus.ai.phase == 2 and "Résonance 0/10  ·  Glas 9" in guide())
	await capture("phase-ii")
	return true
