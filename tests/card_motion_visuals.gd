extends "res://tests/combat_ui_visuals.gd"

# Hérite des vrais gestes de souris, des bornes de l’écran, du contrôle du
# halo et du lanceur 3a.2b qui exige une fenêtre isolée et les assertions.
const Checks = preload("res://tests/casting_ui_checks.gd")
const C = Checks.C
const F = preload("res://tests/unlock_combat.gd")
const LENGTHS = {"draw":.25,"discard":.22,"exhaust":.35,"cast":.35,"shuffle":.40}

func visible(id: String) -> bool:
	var item := scene.page.find_child(id,true,false) as Control
	return item != null and item.is_visible_in_tree()

func display(id: String) -> Control:
	var item := scene.page.find_child(id,true,false) as Control
	assert(item and item.is_visible_in_tree() and SCREEN.encloses(control_bounds(item)),id)
	return item

func frames(count := 2) -> void:
	for i in count: await process_frame

func fresh(key: String, reduced: bool, seed_value := 16) -> void:
	if is_instance_valid(scene): scene.free()
	scene = load("res://main.tscn").instantiate()
	scene.store = Store.new(folder.path_join("%s_%d" % [key,root.size.x]))
	scene.run_seed = seed_value
	scene.sandbox = true
	root.add_child(scene)
	assert(not scene.store.locked and scene.store.path.begins_with("user://tests/"))
	scene.stage.reduce_effects(reduced)
	move(EMPTY)

func duel(key: String, reduced: bool, seed_value := 16) -> void:
	fresh(key,reduced,seed_value)
	scene.show_artifacts(scene.options.classes[1])
	scene.confirm(scene.options.artifacts[1])
	button("Entrer en combat").pressed.emit()
	assert(not scene.combat.group and scene.stage.impacts.reduced == reduced)

# Les mains aménagées restent hors de toute progression. Restaurer le combat
# supprime les notifications d’ouverture antérieures à la mise en place.
func study(f: C, key: String, reduced := false) -> void:
	fresh(key,reduced)
	f.restore(f.snapshot(),f.metrics.duplicate(true))
	scene.trial_active = true
	scene.run = f._start.duplicate(true)
	scene.run.deck = f.deck.duplicate(true)
	scene.hero = scene.run.hero
	scene.combat = f
	scene.stage.sync(f,scene.hero.race_id,scene.hero.id)
	scene.show_combat()
	await frames()
	assert(flights().is_empty())
	await layout()

func flights(kind := "*") -> Array:
	if not is_instance_valid(scene.fan): return []
	return scene.fan.find_children("Flight_"+kind+"_*","Control",false,false)

func flight(kind: String, id: int, reduced := false):
	var found := flights(kind).filter(func(item): return item.card == id)
	assert(found.size() == 1,str(kind," #",id," ",flights()))
	var item = found.front()
	assert(item.kind == kind and item.reduced == reduced and item.mouse_filter == Control.MOUSE_FILTER_IGNORE)
	if kind != "shuffle": assert(is_instance_valid(item._face),str(kind," #",id))
	if reduced:
		assert(item.duration <= .12 and is_zero_approx(item.rotation) and item.particles == 0)
		assert(is_zero_approx(item.delay))
		if item._face: assert(is_zero_approx(item._face.rotation))
		near(center_now(item),item.end if kind == "draw" else item.start)
	else:
		assert(is_equal_approx(item.duration,LENGTHS[kind]))
	return item

func center_now(item: Control) -> Vector2:
	return item.get_global_transform()*item.pivot_offset

func near(actual: Vector2, expected: Vector2) -> void:
	assert(actual.distance_to(expected) < 3.0,str(actual," attendu ",expected))

func same_on_disk(saved: Dictionary) -> void:
	assert(scene.book.document() == saved)
	assert(scene.store.load_profile().document() == saved and not scene.store.locked)

func restored(saved: Dictionary) -> void:
	var before := Checks.state(scene.combat)
	var disk: String = scene.store.path
	assert(point(button("Retour aux profils"),true))
	await frames(4)
	assert(scene.combat == null)
	scene.book = scene.store.load_profile()
	assert(scene.store.path == disk and scene.book.document() == saved and not scene.store.locked)
	assert(point(button("Reprendre le duel"),true))
	await frames()
	assert(flights().is_empty() and scene.combat.card_motion.since(0).is_empty())
	await layout()
	assert(Checks.state(scene.combat) == before)
	same_on_disk(saved)

func opening() -> bool:
	duel("ouverture",false)
	var f: C = scene.combat
	var opened := Checks.state(f)
	var first: int = f.hand.front()
	await frames()
	assert(f.hand.size() == 8 and flights("draw").size() == 8 and not visible("CastingRing"))
	for i in 8:
		var item = flight("draw",f.hand[i])
		near(item.start,control_center(scene.fan.draw_stack))
		assert(is_equal_approx(item.delay,i*.05) and not item.face_up)
	var lead = flight("draw",first)
	var initial := center_now(lead)
	await create_timer(.13).timeout
	assert(lead.face_up and not flight("draw",f.hand.back()).face_up)
	assert(center_now(lead).distance_to(lead.end) < initial.distance_to(lead.end))
	await photo("pioche")
	await layout()
	assert(flights().is_empty() and Checks.state(f) == opened)
	scene.show_combat()
	await frames()
	assert(flights().is_empty() and Checks.state(f) == opened)
	await layout()
	var previous := f.hand.duplicate()
	assert(point(button("Terminer le tour"),true))
	await frames()
	assert(f.turn == 2 and not visible("DiscardSocket") and flights("discard").size() == previous.size())
	for id in previous:
		var item = flight("discard",id)
		assert(is_zero_approx(item.delay))
		near(item.end,control_center(scene.fan.discard_pile))
	var discard = flight("discard",first)
	# Le conteneur transporte la carte. Sa face seule tourne et rétrécit.
	var face := discard._face as Control
	var start_scale := face.scale
	var start_angle := face.rotation
	await frames(4)
	assert(face.scale.x < start_scale.x and face.scale.y < start_scale.y)
	assert(not is_equal_approx(start_angle,face.rotation) and center_now(discard).x > discard.start.x)
	await photo("defausse_automatique")
	var mix = flight("shuffle",-1)
	assert(flights("draw").size() == 5)
	for id in f.hand:
		var draw = flight("draw",id)
		near(draw.start,control_center(scene.fan.draw_stack))
		if id in previous: assert(draw.delay >= mix.delay + mix.duration - .01)
	near(mix.start,control_center(scene.fan.discard_pile))
	near(mix.end,control_center(scene.fan.draw_stack))
	var wait := create_timer(1.5)
	while not mix.visible or center_now(mix).x > mix.start.x-60:
		assert(wait.time_left > 0)
		await process_frame
	assert(center_now(mix).x < mix.start.x and center_now(mix).x > mix.end.x)
	await photo("melange")
	await layout()
	assert(flights().is_empty())
	var dealt := Checks.state(f)
	await restored(scene.book.document().duplicate(true))
	assert(dealt == Checks.state(scene.combat))
	return true

# Observer chaque rendu d'un changement de tour, y compris le tout premier.
# Un bouton de la nouvelle main reste cliquable pendant sa pioche, mais
# l’exemplaire ne doit jamais apparaître à la fois sur le tapis et en vol.
func renewal(reduced: bool) -> Array:
	var suffix := "_reduit" if reduced else ""
	duel("renouvellement"+suffix,reduced)
	await layout()
	var f: C = scene.combat
	var previous := f.hand.duplicate()
	var old: Array = scene.fan._buttons.values()
	assert(point(button("Terminer le tour"),true))
	var after := Checks.state(f)
	assert(f.turn == 2 and f.hand.size() == 5)
	for item in old:
		assert(not is_instance_valid(item) or not item.is_inside_tree())
	for id in f.hand:
		assert(is_zero_approx(scene.fan._buttons[id].modulate.a),str("Main anticipée ",id))
	var observed := {}
	var first := true
	var timeout := create_timer(2.0)
	while true:
		if first:
			await photo("renouvellement"+suffix)
		else:
			await RenderingServer.frame_post_draw
		var moving := {}
		var active := flights()
		var buttons: Array = scene.page.find_children("*","Button",true,false).filter(func(b): return b is Card)
		assert(buttons.size() == f.hand.size())
		if first:
			assert(flights("discard").size() == previous.size() and flights("draw").size() == f.hand.size())
			var gap: float = flight("discard",previous.front(),reduced).duration
			var mixes := flights("shuffle")
			assert(mixes.size() == 1)
			var mix = mixes.front()
			assert(mix.reduced == reduced and mix.delay >= gap-.001)
			assert(mix.duration <= .12 if reduced else is_equal_approx(mix.duration,LENGTHS.shuffle))
			for draw in flights("draw"):
				assert(draw.delay >= gap-.001 and draw.reduced == reduced)
				assert(draw.duration <= .12 if reduced else is_equal_approx(draw.duration,LENGTHS.draw))
				if draw.card in previous: assert(draw.delay >= mix.delay+mix.duration-.001)
			first = false
		for motion in active:
			if motion.card < 0 or not motion.is_visible_in_tree() or is_zero_approx(motion.modulate.a): continue
			assert(not moving.has(motion.card),str("Deux vols pour ",motion.card))
			moving[motion.card] = motion.kind
			if motion.kind == "draw": observed[motion.card] = true
		for id in f.hand:
			var item: Button = scene.fan._buttons[id]
			assert(item in buttons)
			if scene.fan.awaiting_draw(id) or moving.has(id) or not observed.has(id):
				assert(is_zero_approx(item.modulate.a),str("Double visuel ",id,moving))
		if active.is_empty(): break
		assert(timeout.time_left > 0.0)
	assert(observed.size() == f.hand.size() and after == Checks.state(f))
	for id in f.hand:
		var item: Button = scene.fan._buttons[id]
		assert(observed.has(id) and not scene.fan.awaiting_draw(id))
		assert(item.is_visible_in_tree() and is_equal_approx(item.modulate.a,1.0))
	return after

func rapid_cast(reduced: bool) -> Array:
	var suffix := "_reduit" if reduced else ""
	duel("rapide"+suffix,reduced,4)
	var f: C = scene.combat
	await frames()
	assert(not flights("draw").is_empty() and not scene.aim.buttons[7].disabled)
	if reduced:
		for id in f.hand:
			assert(flight("draw",id,true).face_up and is_zero_approx(scene.aim.buttons[id].rotation))
	assert(point(scene.aim.buttons[7],true))
	assert(f.casting.find(7).remaining == 1 and f.energy == 2)
	await frames()
	var travel = flight("cast",7,reduced)
	var ring := display("CastingRing")
	near(travel.end,ring.call("slot_center",7))
	if not reduced:
		assert(control_bounds(ring).grow(2).has_point(travel.end))
		var previous := center_now(travel)
		await frames(6)
		assert(center_now(travel).distance_to(travel.end) < previous.distance_to(travel.end))
		await photo("vers_cercle")
	assert(7 not in f.hand and 7 not in f.discard and 7 not in f.exhausted)
	await layout()
	assert(flights().is_empty() and visible("CastingRing"))
	var ring_after = display("CastingRing")
	var angle: float = ring_after.get("angle")
	await create_timer(.23).timeout
	assert(is_equal_approx(angle,ring_after.get("angle")) == reduced)
	if reduced: await photo("cercle_reduit")
	return Checks.state(f)

func recovered(reduced: bool) -> Array:
	var suffix := "_reduit" if reduced else ""
	var f := Checks.General.battle(["projectile","r12"])
	await study(f,"memoire"+suffix,reduced)
	assert(point(scene.aim.buttons[10],true))
	await layout()
	assert(point(scene.aim.buttons[11],true))
	await frames(4)
	assert(point(display("Memory_10"),true))
	await frames()
	var back = flight("draw",10,reduced)
	assert(back.source == "discard" and f.preview(10).cost == 0)
	if not reduced: near(back.start,control_center(scene.fan.discard_pile))
	await layout()
	assert(point(scene.aim.buttons[10],true))
	await frames()
	var gone = flight("exhaust",10,reduced)
	assert(f.exhausted == [11,10] and f.discard.is_empty())
	if not reduced:
		near(gone.end,control_center(scene.fan.exhausted_pile))
		await frames(7)
		assert(gone.particles > 0)
	await photo("epuisement"+suffix)
	await layout()
	assert(flights().is_empty())
	return Checks.state(f)
