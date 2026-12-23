extends "res://tests/dice_ui_checks.gd"

func check() -> void:
	folder = "user://tests/dice_ui_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	assert(DirAccess.make_dir_recursive_absolute(folder) == OK)
	print("Captures du D20 · ",ProjectSettings.globalize_path(folder))
	for size in SIZES:
		root.size = size
		await frames()
		for sample in [["vingt","c07",20,5],["un","r04",1,12],["plafond","c07",19,24],
				["plancher","c07",2,5],["seuil","c08",10,12]]:
			var full := await single(sample,false)
			assert(await single(sample,true) == full)
		var ordinary := await fast_action(false)
		assert(await fast_action(true) == ordinary)
		for equal in [false,true]:
			var result := await pick(equal,false)
			assert(await pick(equal,true) == result)
		var multiple := await series(false)
		assert(await series(true) == multiple)
		assert(await redirect() and await victory())
		assert(root.size == size)
		print("OK / D20 3a.6c · ",size," · extrêmes, seuil, accélération, clic, clavier, reprise, série, cible et victoire")
	scene.free()
	print("OK / D20 3a.6c · ",pictures.size()," captures")
	quit(0)

func single(sample: Array, reduced: bool) -> Array:
	var key: String = sample[0]+("_reduit" if reduced else "")
	var f := Q.battle([sample[1]],15,sample[3])
	Dice.position_rolls(f,[sample[2]])
	await study(f,key,reduced)
	var before := Checks.state(f)
	var item := card("rogue."+sample[1])
	assert(point(item))
	await frames(14)
	assert(Checks.state(f) == before and f.dice_log.serial == 0)
	closed(f)
	assert(point(item,true))
	var entry := Dice.event(f,0,10,"")
	assert(entry.rolls[0].natural == sample[2] and f.energy == 2)
	var after := Checks.state(f)
	await frames(3)
	if reduced:
		overlay(entry,false,true)
	else:
		await rotating(entry)
		if sample[0] == "vingt": await photo("rotation")
		await frames(17)
		overlay(entry,true)
		await frames(7)
	await read_faces(entry,reduced)
	await photo(key)
	await frames(8)
	overlay(entry,false,reduced)
	await frames(10)
	closed(f)
	assert(Checks.state(f) == after)
	return after

# Le clic qui interrompt la rotation tombe exactement sur la carte suivante.
# Il faut un second geste pour la jouer. Sans rotation, le premier suffit.
func fast_action(reduced: bool) -> Array:
	var f := Q.battle(["c08","c08"],15,12)
	Dice.position_rolls(f,[9,10])
	await study(f,"vite_%d" % int(reduced),reduced)
	assert(point(scene.aim.buttons[10],true))
	await frames(5)
	var entry := Dice.event(f,0,10,"")
	overlay(entry,not reduced,reduced)
	var item := card("rogue.c08")
	var pos := control_center(item)
	var paid := Checks.state(f)
	tap(pos)
	await frames(3)
	if not reduced:
		overlay(entry,false)
		assert(Checks.state(f) == paid and f.dice_log.serial == 1)
		await frames(22)
		closed(f)
		assert(point(card("rogue.c08"),true))
		await frames(3)
		overlay(Dice.event(f,1,11,""),true)
		key_event(KEY_SPACE)
		await frames(3)
	assert(f.dice_log.serial == 2 and f.metrics.cards_played == 2 and f.energy == 1 and f.block == 18)
	await read_faces(Dice.event(f,1,11,""),reduced)
	await frames(21)
	closed(f)
	return Checks.state(f)

func pick(equal: bool, reduced: bool) -> Array:
	var key := ("egalite" if equal else "paire")+("_reduit" if reduced else "")
	var f := Q.battle(["l08","c07"],15,12)
	var faces := [10,10] if equal else [1,20]
	Dice.position_rolls(f,faces)
	await recorded(f,key,reduced)
	assert(point(card("rogue.l08"),true))
	await layout()
	closed(f)
	assert(f.energy == 1 and f.dice_log.serial == 0)
	assert(point(card("rogue.c07"),true))
	var entry := Dice.event(f,0,11,"",2)
	var pending := f.pending_dice()
	var locked := Checks.state(f)
	assert(f.choice.dice == faces and f.energy == 1 and f.metrics.cards_played == 1)
	await frames(4)
	if not reduced:
		await rotating(entry)
		await photo(key+"_rotation")
		if equal: key_event(KEY_SPACE)
		else: tap(control_center(display("DieFace_1")))
		await frames(4)
	assert(Checks.state(f) == locked and not button("Annuler le choix"))
	await read_faces(entry,reduced)
	await photo(key)
	tap(Vector2(640,94))
	key_event(KEY_ESCAPE)
	await frames(28)
	assert(Checks.state(f) == locked and f.dice_log.serial == 1)
	overlay(entry,false,reduced)
	if not equal:
		f = await pickup(pending,reduced)
		await read_faces(pending,reduced)
		await photo(key+"_reprise")
	var index := 0 if equal else 1
	if equal:
		assert(point(display("RogueOption_0")))
		tap(control_center(display("DieFace_0")))
	else:
		key_event(KEY_RIGHT)
		await frames()
		assert(display("RogueOption_1").has_focus() and Checks.state(f) == locked)
		key_event(KEY_ENTER)
	await frames(4)
	closed(f)
	assert(f.metrics.cards_played == 2 and f.energy == 0 and f.discard.count(11) == 1)
	assert(f.enemy_hp == 38-entry.rolls[index].amount and f.rogue.die_state == locked[0].rogue.die_state)
	assert(f.dice_log.since(0).size() == (1 if equal else 0))
	f = await pickup({},reduced)
	await frames(50)
	closed(f)
	return Checks.state(f)

func series(reduced: bool) -> Array:
	var key := "serie_reduit" if reduced else "serie"
	var f := Dice.sequence()
	await study(f,key,reduced)
	closed(f)
	assert(point(button("Terminer le tour"),true))
	var first := Dice.event(f,0,11,C.Data.WATCHER.id)
	var second := Dice.event(f,1,10,C.Data.WATCHER.id)
	var paid := Checks.state(f)
	await frames(4)
	if not reduced:
		await rotating(first)
		await frames(24)
	await read_faces(first,reduced)
	await photo(key+"_1")
	for i in 22:
		if display("DiceOverlay").get("current").card == 10: break
		await process_frame
	overlay(second,not reduced,reduced)
	if not reduced:
		await rotating(second)
		await frames(6)
		overlay(second,true)
		await frames(7)
	else:
		await frames(3)
	await read_faces(second,reduced)
	await photo(key+"_2")
	await frames(20)
	closed(f)
	assert(Checks.state(f) == paid and f.dice_log.serial == 2)
	return paid

func redirect() -> bool:
	var f := Dice.deferred()
	await recorded(f,"redirection",false)
	var before := Checks.state(f)
	f = await pickup({},false)
	move(target(3))
	await expect_halo(["foe_3"])
	assert(f.casting.choice.kind == "target" and Checks.state(f) == before and not f.mage.rolled)
	closed(f)
	await photo("attente")
	click_target(3)
	await frames(4)
	var entry := Dice.event(f,0,10,"foe_3")
	await rotating(entry)
	assert(f.metrics.cards_played == 2 and f.energy == 3 and f.hand.size() == 5)
	assert(f.formation.find("foe_3").hp == 38-entry.rolls[0].amount)
	key_event(KEY_SPACE)
	await frames(3)
	await read_faces(entry)
	await photo("redirige")
	await frames(20)
	closed(f)
	return true

func victory() -> bool:
	var f := Q.battle(["c07"])
	f.enemy_hp = 1
	await recorded(f,"victoire",false)
	assert(point(card("rogue.c07"),true))
	await frames(4)
	assert(f.outcome == C.Outcome.VICTORY and not visible("CombatResult"))
	var entry := Dice.event(f,0,10,"")
	await rotating(entry)
	await frames(24)
	await read_faces(entry)
	assert(not visible("CombatResult") and scene.book.active.is_empty())
	await photo("dernier")
	for i in 300:
		if visible("CombatResult") and is_equal_approx(display("CombatResult").modulate.a,1.0): break
		await process_frame
	assert(visible("CombatResult"))
	closed(f)
	assert(point(button("Rejouer · même graine"),true))
	await layout()
	assert(f.outcome == C.Outcome.ACTIVE and f.dice_log.since(0).is_empty())
	closed(f)
	return true
