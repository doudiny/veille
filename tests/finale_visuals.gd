extends "res://tests/abbey_world_visuals.gd"

const Routes = preload("res://tests/finale_world_checks.gd")
const Abbot = preload("res://tests/abbot_checks.gd")
const Widow = preload("res://tests/widow_checks.gd")
const HINTS = {"great_ringer":"Glas","faceless_abbot":"25 PV","candle_widow":"Rage"}
const TITLES = {"great_ringer":"SOMMET DU BEFFROI","faceless_abbot":"SALLE DES NOMS","candle_widow":"CHAPELLE DES ABSENTS"}

func _initialize() -> void:
	if not OS.is_debug_build() or not windowed or "--test-profile" not in OS.get_cmdline_user_args():
		quit(1)
		return
	create_timer(240).timeout.connect(func(): quit(1))
	call_deferred("check")

func check() -> void:
	var base := "user://tests/finales_ui_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	print("Captures des finales · ",ProjectSettings.globalize_path(base))
	for size in SIZES:
		root.size = size
		for key in Routes.KEYS:
			# Une erreur dans une coroutine ne doit pas laisser le parcours
			# suivant produire le marqueur de réussite de cette résolution.
			if not await scenario(base,key):
				printerr("Finale interrompue ",key," · ",size)
				quit(1)
				return
		print("OK / Finales 3a.4 ",size," · ",("secours" if fallback else "gravure"),
			" · trois annonces, un clic, entrées, reprise, registre et cierges")
	scene.free()
	quit(0)

func scenario(base: String, key: String) -> bool:
	var n := Routes.seed_for(key)
	folder = base.path_join(key)
	await open_map(2,false,n,6)
	assert(await sanctuary(key,n))
	assert(await arrival(key,n))
	if key == Abbot.KEY: assert(await register(n))
	if key == Widow.KEY: assert(await candles(n))
	return true

func sanctuary(key: String, n: int) -> bool:
	var board: Board = scene.page.get_child(0)
	var before: Dictionary = scene.book.document().duplicate(true)
	assert((board.chart is Board.Preview) == fallback and board.snapshot.boss_id == key)
	assert(board.snapshot.boss_label == Map.E.group(key).name and Tests.projection(scene.journey))
	var portrait := board.get_node("BossPortrait") as Control
	var hint := board.get_node("BossHint") as Label
	assert(portrait.is_visible_in_tree() and portrait.get_child(0).model_id == key)
	assert(hint.is_visible_in_tree() and HINTS[key] in hint.text and not control_bounds(hint).intersects(control_bounds(portrait)))
	assert(hint.get_visible_line_count() == hint.get_line_count())
	assert(board.chart.zoom and not board.chart.targets[Map.END].is_visible_in_tree())
	await click("Vue complète")
	await layout()
	assert(not board.chart.zoom)
	var crown: Button = board.chart.targets[Map.END]
	assert(crown.focus_mode == Control.FOCUS_NONE and point(crown,true))
	assert(board.hover_label.text.begins_with(board.snapshot.boss_label))
	await capture("sanctuaire")
	await click("Agrandir")
	await layout()
	assert(board.chart.zoom and point(board.chart.targets["1a"]))
	await capture("zoom")
	await click("Vue complète")
	await layout()
	assert(not board.chart.zoom and point(board.chart.targets["1a"]))
	await click("Deck · 10 ")
	await layout()
	assert(scene.get_node("DeckView").inventory.piles.deck.size() == 10)
	scene.get_node("DeckView").close()
	await layout()
	assert(scene.book.document() == before and scene.journey.state.path == [Map.START])
	assert(take_exit("1a"))
	await layout()
	# La nouvelle scène est déjà affichée quand arrive le second appui.
	# Cibler le bouton de don pour détecter un paiement ou choix involontaire.
	var j: J = scene.journey
	var offer := button(j.visit.options[1].label)
	assert(offer and point(offer))
	var frozen: Dictionary = scene.book.document().duplicate(true)
	for down in [true,false]:
		var event := InputEventMouseButton.new()
		event.position = control_center(offer)
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		event.double_click = down
		root.push_input(event,true)
	assert(scene.book.document() == frozen and j.state.mode == "scene")
	assert(point(offer,true))
	await layout()
	assert(j.state.mode == "map" and j.state.gold == frozen.active.journey.gold+10)
	assert(j.state.path == [Map.START,"1a"])
	var saved: Dictionary = scene.book.document().duplicate(true)
	await open_map(2,true,n,6)
	assert(scene.book.document() == saved)
	return true

func arrival(key: String, n: int) -> bool:
	var j := Routes.summit(n,6,true)
	var disk := Store.new(folder.path_join("2_"+str(root.size.x)))
	assert(disk.save(j.book))
	await open_map(2,true,n,6)
	assert(take_exit(Map.END))
	var before: Dictionary = scene.book.document().duplicate(true)
	var opening: Dictionary = scene.combat.snapshot().duplicate(true)
	var intro := scene.page.get_node("BossIntro") as Control
	var skip := intro.get_node("SkipIntro") as Button
	assert(skip.text == "Passer" and not button("Terminer le tour"))
	var labels := intro.find_children("*","Label",true,false)
	var texts := labels.map(func(line): return line.text)
	var quote: String = Routes.LINES[Routes.KEYS.find(key)]
	assert(Map.E.group(key).name in texts and TITLES[key] in texts and quote in texts)
	assert(scene.stage.view.figures.foe_1.is_visible_in_tree())
	await create_timer(.45).timeout
	await capture("entree")
	# Une réplique longue peut rester dans la fenêtre tout en sortant du
	# cartouche et en recouvrant le boss. Vérifier sa propre zone de lecture.
	var line := labels[texts.find(quote)] as Label
	assert(Rect2(0,0,650,470).encloses(control_bounds(line)),str(key," ",control_bounds(line)))
	assert(line.is_visible_in_tree() and line.get_visible_line_count() == line.get_line_count())
	if key == "great_ringer":
		# Observer la sortie automatique à cadence fixe.
		await create_timer(1.2).timeout
		assert(is_instance_valid(intro) and intro.is_visible_in_tree())
		await create_timer(.6).timeout
	else:
		assert(point(skip,true))
	await layout()
	assert(not scene.page.has_node("BossIntro") and button("Terminer le tour"))
	assert(scene.book.document() == before and scene.combat.snapshot() == opening)
	assert(inspect_panels(scene.combat))
	await capture("combat")
	await open_map(2,true,n,6)
	assert(scene.book.document() == before and scene.combat.snapshot() == opening)
	assert(not scene.page.has_node("BossIntro") and button("Terminer le tour"))
	return true

func pass_turn() -> bool:
	var start_turn: int = scene.combat.turn
	await click("Terminer le tour")
	for tick in 540:
		if not scene.combat.formation.phase: break
		await process_frame
	await layout()
	assert(scene.combat.turn == start_turn+1 and not scene.combat.formation.phase)
	return true

func register(n: int) -> bool:
	var f: C = scene.combat
	var slots := scene.page.find_child("BossRegister",true,false) as Control
	for i in 3: assert(slots.get_node("Erased%d" % i).disabled)
	assert(await pass_turn())
	assert("Efface une carte" in guide())
	assert(await pass_turn())
	assert(f.register_remaining() == 25)
	# Arriver aux trois emplacements remplis sans changer le tirage de l’IA.
	for turn in 80:
		if f.focus.ai.erased.size() == 3: break
		f.block = 100
		assert(World.Bestiary.step(f))
	assert(f.focus.ai.erased.size() == 3)
	f._hit(C.Statuses.ENEMY,f.enemy_block+12,C.Statuses.CARD,C.Statuses.PLAYER)
	scene.after_action()
	await layout()
	var before := f.snapshot().duplicate(true)
	await open_map(2,true,n,6)
	f = scene.combat
	assert(f.snapshot() == before and f.register_remaining() == 13)
	slots = scene.page.find_child("BossRegister",true,false) as Control
	assert(slots.find_children("*","Label",true,false).any(func(l): return "13 PV" in l.text))
	for i in 3:
		var slot := slots.get_node("Erased%d" % i) as Button
		var id: int = f.focus.ai.erased[i]
		assert(not slot.disabled and slot.text == f.model_for(id).name and point(slot))
		await capture("effacement"+str(i))
		assert(slots.get_node("ErasedPreview").is_visible_in_tree() and f.snapshot() == before)
	# Atteindre le seuil et déclencher la première paire de Malédictions.
	var curse := Abbot.draw_curse(f)
	scene.stage.sync(f,scene.hero.race_id,scene.hero.id)
	scene.after_action()
	await capture("phase-ii")
	assert(f.focus.ai.phase == 2 and not scene.page.find_child("Erased0",true,false))
	before = f.snapshot().duplicate(true)
	assert(point(scene.aim.buttons[curse],true))
	await capture("choix")
	assert(f.casting.choice.kind == "oblivion" and not button("Terminer le tour"))
	await click("Annuler le choix")
	await layout()
	assert(f.snapshot() == before and point(scene.aim.buttons[curse],true))
	var pending := f.snapshot().duplicate(true)
	await open_map(2,true,n,6)
	f = scene.combat
	assert(f.snapshot() == pending and f.casting.choice.kind == "oblivion")
	var other: int = f.hand[1] if f.hand[0] == curse else f.hand[0]
	assert(point(scene.fan._buttons[other],true))
	while scene.spells.socket.is_moving():
		await process_frame
	await capture("socle")
	assert(f.snapshot() == pending and not button("Confirmer la défausse").disabled)
	await click("Confirmer la défausse")
	await layout()
	await capture("defausse")
	assert(other in f.discard and curse in f.exhausted and f.energy == before.energy)
	assert(f.casting.choice.is_empty() and not f.choose_card(other))
	return true

func candles(n: int) -> bool:
	var f: C = scene.combat
	var anchor: Transform2D = scene.stage.view.figures.foe_1.transform
	assert("3 cierges à 14 PV" in guide())
	assert(await pass_turn())
	assert(scene.stage.view.figures.foe_1.transform == anchor)
	assert(f.living_targets() == Widow.ACTORS and inspect_panels(f))
	for id in Widow.ACTORS:
		assert(scene.stage.view.figures[id].is_visible_in_tree() and scene.aim.zones.has(id))
	await capture("invocation")
	var before := f.snapshot().duplicate(true)
	await open_map(2,true,n,6)
	f = scene.combat
	assert(f.snapshot() == before and inspect_panels(f))
	Widow.Choir.hit(f,1,14)
	Widow.Choir.hit(f,0,85)
	# Les dégâts de préparation ont sauté les animations. Reconstituer les
	# acteurs visibles comme après une reprise, avant de photographier la scène.
	scene.stage.sync(f,scene.hero.race_id,scene.hero.id)
	scene.after_action()
	await layout()
	assert("2 cierges absorbés" in guide() and "+16 PV" in guide() and "+1 Rage" in guide())
	assert(scene.stage.view.figures.foe_1.transform == anchor)
	for id in ["foe_3","foe_4"]:
		var panel := scene.page.find_child("Intent_"+id,true,false) as Control
		assert(panel and "Absorption" in panel.tooltip_text and "Action résolue" not in panel.tooltip_text)
	await capture("deuil")
	assert(await pass_turn())
	assert(f.living_targets() == ["foe_1"] and f.enemy_hp == 76 and f.enemy_statuses.rage.value == 1)
	assert(scene.stage.view.figures.foe_1.transform == anchor and scene.aim.zones.keys() == ["foe_1"])
	assert(inspect_panels(f))
	await capture("phase-ii")
	return true
