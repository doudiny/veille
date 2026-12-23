extends "res://tests/event_visuals.gd"

# Profil isolé de la ronde des tombes. Les deux ennemis permettent de
# distinguer une cible oubliée, le choix du premier ennemi et la zone.
const C = Tests.C
const SEED := 5
const MODELS := ["mage.c08","mage.c12","mage.l01"]

func check() -> void:
	var base := "user://tests/duality_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	print("Dualité · graine 5 · 3a · ",ProjectSettings.globalize_path(base))
	for size in SIZES:
		root.size = size
		for model in MODELS:
			folder = base.path_join(model)
			assert(await scenario(model,false))
			assert(await scenario(model,true))
		folder = base.path_join("file")
		assert(await scenario("mage.c08",false,true))
		folder = base.path_join("d20")
		assert(await automatic_die())
		print("OK / Dualité ",size," · trois modèles, glisser et clics, annulation, reprise, file pleine, ciblage, paiement et D20 automatique")
	scene.free()
	quit(0)

func prepare(model: String, full: bool) -> int:
	var j := Tests.start(SEED,1,5)
	assert(World.reach(j,"3a") and j.travel("3a") and j.visit.encounter == "watch_dog")
	var f := j.fight
	var id := C.Instance.create(f.deck,model)
	f.hand.append(id)
	if full:
		for i in 3:
			f.casting.launch(C.Instance.create(f.deck,"mage.c08"),1,"foe_1")
		f.mage.launched = true
	assert(f.casting.full() == full and j.record())
	await restore(j)
	return id

func pointer(at: Vector2, down := -1, key := MOUSE_BUTTON_LEFT) -> void:
	if down < 0:
		var motion := InputEventMouseMotion.new()
		motion.position = at
		root.push_input(motion,true)
	else:
		var event := InputEventMouseButton.new()
		event.button_index = key
		event.position = at
		event.pressed = down == 1
		root.push_input(event,true)

func select_target(id: int, drag: bool, photo: bool, dual := true) -> void:
	var before: Dictionary = scene.combat.snapshot().duplicate(true)
	var item: Button = scene.aim.buttons[id]
	var zone: Rect2 = scene.aim.zones.foe_2
	var other: Rect2 = scene.aim.zones.foe_1
	var pos := zone.get_center()
	if drag:
		var origin := control_center(item)
		pointer(origin)
		pointer(origin,1)
		pointer(other.get_center())
		assert(scene.aim.dragging and scene.aim.highlighted() == ["foe_1"])
		pointer(pos)
		assert(scene.aim.dragging and scene.aim.highlighted() == ["foe_2"])
		if photo: await capture("ciblage")
	else:
		assert(point(item,true) and scene.aim.selected == id)
		pointer(pos)
	assert(scene.combat.snapshot() == before)
	if not drag: pointer(pos,1)
	pointer(pos,0)
	await layout()
	if dual:
		assert(scene.combat.casting.choice == {"kind":"duality","card":id,"target":"foe_2"})
	assert(scene.aim.selected == -1 and not scene.aim.dragging)

func automatic_die() -> bool:
	var id := await prepare("mage.c10",false)
	var f: C = scene.combat
	var item: Card = scene.aim.buttons[id]
	var face := item._folio.model
	var lines := "%s · %s · %s" % [face.value,face.hint,face.get("extra","")]
	assert("D20" in lines and "Dans 1 tour" in lines,lines)
	assert("D20" in item.tooltip_text and "automatique" in item.tooltip_text.to_lower(),item.tooltip_text)
	var energy := f.energy
	var count: int = f.metrics.cards_played
	assert(point(item))
	await create_timer(.21).timeout
	await capture("face")
	await select_target(id,true,false,false)
	assert(not scene.page.find_child("DualityChoice",true,false) and f.casting.choice.is_empty())
	assert(f.energy == energy-1 and f.metrics.cards_played == count+1)
	var entry := f.casting.find(id)
	assert(entry.target == "foe_2" and entry.remaining == 1 and f.casting.entries.size() == 1)
	assert(not f.mage.rolled and f.dice_log.since(0).is_empty())
	assert(not scene.page.find_child("DiceOverlay",true,false))
	return true

func controls(full: bool) -> Array:
	var veil := scene.page.find_child("DualityChoice",true,false) as Control
	assert(veil and veil.is_visible_in_tree())
	var now := veil.find_child("DualityNow",true,false) as Button
	var later := veil.find_child("DualityLater",true,false) as Button
	var cancel := button("Annuler le choix")
	assert(now and later and cancel and veil.is_ancestor_of(cancel))
	assert(not now.disabled and later.disabled == full and not cancel.disabled)
	var occupied := []
	for item in [now,later,cancel]:
		var bounds := control_bounds(item)
		assert(item.is_visible_in_tree() and control_bounds(veil).grow(1).encloses(bounds))
		assert(Rect2(-1,-1,1282,722).encloses(bounds),str(item.name,bounds))
		if item != cancel:
			assert(bounds.size.x >= 180 and bounds.size.y >= 235,str(item.name,bounds))
		for used in occupied: assert(not bounds.intersects(used),str(item.name,bounds,used))
		occupied.append(bounds)
	return [now,later]

func scenario(model: String, delayed: bool, full := false) -> bool:
	var id := await prepare(model,full)
	var f: C = scene.combat
	var before := f.snapshot().duplicate(true)
	var played: int = f.metrics.cards_played
	var queue := f.casting.entries.duplicate(true)
	var cost := 1 if model == "mage.c08" else 2
	var sample := model == "mage.c08" and not full
	await select_target(id,true,sample and not delayed)
	if not delayed:
		var choices := controls(full)
		await capture("file-pleine" if full else "choix")
		match model:
			"mage.c12":
				var escape := InputEventKey.new()
				escape.keycode = KEY_ESCAPE
				escape.pressed = true
				root.push_input(escape,true)
				escape.pressed = false
				root.push_input(escape,true)
			"mage.l01":
				var at := control_center(choices[1])
				pointer(at)
				pointer(at,1,MOUSE_BUTTON_RIGHT)
				pointer(at,0,MOUSE_BUTTON_RIGHT)
			_:
				await click("Annuler le choix")
		await layout()
		assert(f.snapshot() == before and f.metrics.cards_played == played)
		assert(not scene.page.find_child("DualityChoice",true,false))
		await select_target(id,false,false)
	var pending := f.snapshot().duplicate(true)
	assert(f.energy == before.energy and f.hand == before.hand and f.metrics.cards_played == played)
	await open_map(1,true,SEED,5)
	f = scene.combat
	assert(f.snapshot() == pending and f.metrics.cards_played == played)
	var options := controls(full)
	assert(f.duality_preview(0).cost == cost and f.duality_preview(1).cost == cost)
	if full:
		assert(f.duality_preview(1).reason == "File complète")
		var pos := control_center(options[1])
		pointer(pos)
		pointer(pos,1)
		pointer(pos,0)
		await layout()
		assert(f.snapshot() == pending and f.metrics.cards_played == played)
		options = controls(true)
	if delayed: await capture("reprise")
	assert(point(options[int(delayed)],true))
	await layout()
	assert(not scene.page.find_child("DualityChoice",true,false) and f.casting.choice.is_empty())
	assert(f.metrics.cards_played == played+1 and f.energy == before.energy-cost and id not in f.hand)
	var paid := f.snapshot().duplicate(true)
	await open_map(1,true,SEED,5)
	f = scene.combat
	assert(f.snapshot() == paid and f.metrics.cards_played == played+1)
	var a: int = before.formation.units[0].hp
	var b: int = before.formation.units[1].hp
	if not delayed:
		var damage: int = {"mage.c08":6,"mage.c12":f.stats().charisma,"mage.l01":14}[model]
		assert(f.discard.count(id) == 1 and f.casting.entries == queue)
		assert(f.formation.units[0].hp == a and f.formation.units[1].hp == b-damage)
		return true
	assert(id not in f.discard and f.casting.entries.size() == 1)
	assert(f.formation.units[0].hp == a and f.formation.units[1].hp == b)
	var spell := f.casting.find(id)
	assert(spell.remaining == (2 if model == "mage.l01" else 1))
	assert(spell.target == (C.Statuses.PLAYER if model == "mage.c12" else "foe_2"))
	await capture("incantation")
	if sample:
		assert(f.draw_pile.size() == 4)
		await click("Terminer le tour")
		for frame in 420:
			if not f.formation.phase: break
			await process_frame
		assert(f.turn == 2 and not f.formation.phase and f.casting.entries.is_empty())
		# Le sort est défaussé avant les cinq pioches. La cinquième
		# remélange la défausse et laisse cet exemplaire dans la pioche.
		assert(f.discard.is_empty() and f.hand.size() == 5 and f.draw_pile.size() == 6)
		assert(f.draw_pile.count(id) == 1 and id not in f.hand and id not in f.exhausted)
		assert(f.formation.units[0].hp == a and f.formation.units[1].hp == b-18)
		assert(f.energy == 3 and f.metrics.cards_played == played+1)
	return true
