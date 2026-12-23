extends "res://tests/discard_visuals.gd"

func check() -> void:
	folder = "user://tests/casting_ui_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	assert(DirAccess.make_dir_recursive_absolute(folder) == OK)
	print("Captures des incantations · ",ProjectSettings.globalize_path(folder))
	for size in SIZES:
		root.size = size
		await frames()
		assert(await opening())
		var renewed := await renewal(false)
		assert(await renewal(true) == renewed)
		var fast := await rapid_cast(false)
		assert(await rapid_cast(true) == fast)
		var refund := await recovered(false)
		assert(await recovered(true) == refund)
		var picked := await mandatory(false)
		assert(await mandatory(true) == picked)
		assert(await optional() and await large_hand())
		assert(await four_spells() and await redirected() and await pulses())
		assert(await click_choice())
		var advanced := await drag_choice(false)
		assert(await drag_choice(true) == advanced)
		assert(await keyboard_choice())
		assert(root.size == size)
		print("OK / Incantations 3a.6b · ",size," · cercles, clic, flèche, clavier, cibles, défausse, reprises, trajets et effets réduits")
	scene.free()
	quit(0)

func circle(count: int, capacity := 3) -> void:
	var text := display("CastCapacity") as Label
	assert("%d / %d" % [count,capacity] in text.text,text.text)
	assert(visible("CastingRing") == (count > 0))
	assert(not visible("CastingList"))
	var f: C = scene.combat
	for sibling in text.get_parent().get_children():
		if sibling is Label and sibling.is_visible_in_tree():
			assert("Aucun sort en attente" not in sibling.text)
			for spell in f.casting.entries: assert(f.model_for(spell.instance_id).name not in sibling.text)
	if count == 0: return
	var ring := display("CastingRing")
	var area := control_bounds(ring)
	assert(area.get_center().x < 520 and area.get_center().y < 340)
	for name in ["HeroVitals","DuelVitals","ReduceEffects","CastCapacity"]:
		if visible(name): assert(not area.intersects(control_bounds(display(name))),name)
	for item in scene.find_children("Artifact_*","BaseButton",true,false):
		if item.is_visible_in_tree(): assert(not area.intersects(control_bounds(item)))
	var seen := []
	for spell in f.casting.entries:
		var center: Vector2 = ring.call("slot_center",spell.instance_id)
		assert(area.has_point(center) and ring.call("spell_at",center) == spell.instance_id)
		var glyph := display("CastGlyph_%d" % spell.instance_id)
		var rect := control_bounds(glyph)
		assert(area.grow(1).encloses(rect) and rect.has_point(center))
		for earlier in seen: assert(not earlier.intersects(rect))
		seen.append(rect)
	assert(seen.size() == count)
	assert(ring.find_children("CastGlyph_*","Control",true,false).size() == count)

# Les deux pastilles portent le délai de cet exemplaire, même si sa ligne
# est masquée pendant la visée. L’ordre de lancement reste indépendant.
func delay_badges(id: int, turns: int) -> bool:
	var spell: Dictionary = scene.combat.casting.find(id)
	assert(not spell.is_empty() and spell.remaining == turns,str(id,spell))
	var glyph := display("CastGlyph_%d" % id)
	var row := display("CastingRing").find_child("CastRow_%d" % id,true,false) as BaseButton
	assert(row)
	var text := "Prêt" if turns == 0 else "%d tour%s" % [turns,"s" if turns > 1 else ""]
	for node in [glyph,row]:
		assert(node.get("badge_text") == str(turns),str(node.name," · ",node.get("badge_text")," attendu ",turns))
		assert(text in node.accessibility_name,node.accessibility_name)
	assert(row.get_node("Delay").text == text,text)
	return true

func browse_spells(ids: Array) -> void:
	var ring := display("CastingRing")
	assert(point_spell(ids.front()))
	await create_timer(.26).timeout
	assert(ring.get("inspected_id") == ids.front())
	var list := display("CastingList")
	assert(casting_list_fits(list),str(control_bounds(list)))
	var rows := list.find_children("CastRow_*","BaseButton",true,false)
	assert(rows.size() == ids.size())
	var top := control_bounds(list).position.y
	for i in ids.size():
		var id: int = ids[i]
		var row := rows[i] as BaseButton
		var rect := control_bounds(row)
		assert(row.name == "CastRow_%d" % id and row.is_visible_in_tree())
		assert(rect.position.y >= top-.5 and control_bounds(list).grow(1).encloses(rect))
		top = rect.end.y
		var title: String = scene.combat.model_for(id).name
		assert(title in row.get_node("Title").text and title in row.accessibility_name)
		var remaining: int = scene.combat.casting.find(id).remaining
		var expected := "Prêt" if remaining == 0 else "%d tour%s" % [remaining,"s" if remaining > 1 else ""]
		assert(row.get_node("Delay").text == expected,expected)
		assert(visible("CastGlyph_%d" % id) and point_spell(id))
		assert(delay_badges(id,remaining))
		await frames()
		assert(ring.get("inspected_id") == id and row.get("highlighted"))
		for key in ["Title","Effect","Target","Delay"]:
			var line := row.get_node(key) as Label
			assert(line.is_visible_in_tree() and not line.text.is_empty() and rect.grow(1).encloses(control_bounds(line)),str(key,line.text))

func hover_spell(id: int, targets: Array, effect: String, key: String) -> void:
	var row := display("CastRow_%d" % id) as BaseButton
	assert(point(row) and effect in row.get_node("Effect").text,row.accessibility_name)
	await expect_halo(targets)
	if not key.is_empty(): await photo(key)

func leave_spells() -> void:
	# Le point de repos habituel de la main se trouve sous la liste.
	move(Vector2(466,70))
	await create_timer(.35).timeout
	assert(not visible("CastingList"))
	await expect_halo([])

func four_spells() -> bool:
	# Ordre de lancement volontairement distinct de l’ordre des identifiants.
	var f := F.battle("mage",["c10","r07","c12","explosion","r09","r07"],["fourth_seal"],["watcher","watcher","watcher"])
	f.energy = 7
	assert(f.play(12,"foe_1") and f.choose_card(1))
	assert(f.play(11) and f.play(10,"foe_2") and f.play(13,"foe_3"))
	assert(not f.play(15) and f.preview(15).reason == "File complète")
	await study(f,"quatre")
	circle(4,4)
	var order := [12,11,10,13]
	for id in order: assert(delay_badges(id,1))
	var snapshot := Checks.state(f)
	var first: int = f.spell_preview(13).damage
	await browse_spells(order)
	await hover_spell(12,f.living_targets(),str(4+f.stats().charisma),"zone")
	await hover_spell(11,["self"],"+2 énergie","soi")
	await hover_spell(10,["foe_2"],"8–18","plage")
	assert("D20" in display("CastRow_10").get_node("Effect").text)
	await hover_spell(13,["foe_3"],"%d dégâts" % first,"cible")
	await leave_spells()
	assert(Checks.state(f) == snapshot and f.card_motion.since(0).is_empty())
	assert(point(scene.aim.buttons[14],true))
	await layout()
	circle(4,4)
	var bonus: int = f.spell_preview(13).damage
	assert(bonus == first+2 and f.effects.pacts.size() == 1)
	var labels := display("CastCapacity").get_parent().find_children("*","Label",true,false)
	assert(labels.any(func(l): return "Pactes" in l.text and f.model_for(14).name in l.tooltip_text))
	snapshot = Checks.state(f)
	await browse_spells(order)
	await hover_spell(13,["foe_3"],"%d dégâts" % bonus,"valeur_actualisee")
	await leave_spells()
	assert(Checks.state(f) == snapshot)
	return true

func redirected() -> bool:
	await open_group("reciblage",4,1,5)
	await use_card("mage.explosion",2)
	await use_card("mage.word",2)
	await use_card("mage.projectile",2)
	var f: C = scene.combat
	assert("foe_2" not in f.living_targets() and f.casting.find(7).remaining == 1)
	var snapshot := Checks.state(f)
	await browse_spells([7])
	assert("rediriger" in display("CastRow_7").get_node("Target").text.to_lower())
	await hover_spell(7,[],"%d dégâts" % f.spell_preview(7).damage,"a_rediriger")
	await leave_spells()
	assert(Checks.state(f) == snapshot and point(button("Terminer le tour"),true))
	while f.formation.phase:
		scene.actor_wait = 0.0
		await process_frame
	assert(f.casting.choice.kind == "target" and f.hand.is_empty())
	await open_group("reciblage",4,1,5,true)
	f = scene.combat
	assert(f.card_motion.since(0).is_empty() and flights().is_empty())
	assert(f.casting.choice.kind == "target" and f.casting.find(7).remaining == 0)
	assert(delay_badges(7,0))
	move(target(3))
	await expect_halo(["foe_3"])
	await browse_spells([7])
	assert("rediriger" in display("CastRow_7").get_node("Target").text.to_lower())
	await hover_spell(7,[],"%d dégâts" % f.spell_preview(7).damage,"reprise_redirection")
	await leave_spells()
	move(target(3))
	await expect_halo(["foe_3"])
	click_target(3)
	await layout()
	assert(f.formation.find("foe_3").hp == 22 and f.hand.size() == 5 and f.casting.choice.is_empty())
	circle(0)
	return true

func send_spell_key(code: Key) -> void:
	for down in [true,false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.pressed = down
		root.push_input(event,true)
	await frames()

func spell_drag(card_id: int, slot: int, photo_key := "") -> void:
	var f: C = scene.combat
	var before := Checks.state(f)
	var ring := display("CastingRing")
	var start := control_center(scene.aim.buttons[card_id])
	var stop := Vector2(640,350)
	if slot >= 0: stop = ring.call("slot_center",slot)
	assert(ring.call("spell_at",stop) == slot)
	move(start)
	press(start,true)
	move(stop)
	await frames()
	assert(scene.aim.dragging and scene.aim.selected == card_id)
	assert(ring.get("targeting") and ring.get("targeted_id") == slot)
	assert(not visible("CastingList") and Checks.state(f) == before)
	if not photo_key.is_empty(): await photo(photo_key)
	press(stop,false)
	await frames()
	assert(not scene.aim.dragging and scene.aim.selected == -1)
	if slot < 0:
		assert(not ring.get("targeting") and Checks.state(f) == before)
		assert(f.casting.choice.is_empty() and flights().is_empty())

# Le premier clic ouvre un choix sauvegardé. Aucun autre geste que sa
# confirmation ne doit payer la carte ou diminuer le délai du sort.
func click_choice() -> bool:
	duel("choix_cercle",false,19)
	await layout()
	assert(point(scene.aim.buttons[7],true))
	await layout()
	var f: C = scene.combat
	var paid := Checks.state(f)
	var cursor: int = f.card_motion.serial
	var outside := Vector2(640,350)
	await spell_drag(8,-1)
	for cancel in ["escape","right","button","resume"]:
		assert(point(scene.aim.buttons[8],true))
		await layout()
		assert(f.casting.choice == {"kind":"accelerate","card":8})
		assert(button("Annuler le choix") and not button("Terminer le tour"))
		var pending := Checks.state(f)
		var ring := display("CastingRing")
		assert(ring.get("targeting") and ring.call("spell_at",outside) == -1)
		move(outside)
		press(outside,true)
		press(outside,false)
		await frames()
		assert(Checks.state(f) == pending and f.card_motion.since(cursor).is_empty())
		assert(button("Annuler le choix") and not visible("CastingList"))
		match cancel:
			"escape":
				await send_spell_key(KEY_ESCAPE)
			"right":
				press(outside,true,MOUSE_BUTTON_RIGHT)
				press(outside,false,MOUSE_BUTTON_RIGHT)
			"button":
				assert(point(button("Annuler le choix"),true))
			"resume":
				await restored(scene.book.document().duplicate(true))
				f = scene.combat
				assert(Checks.state(f) == pending and point_spell(7))
				await frames()
				assert(display("CastingRing").get("targeted_id") == 7 and not visible("CastingList"))
				assert(delay_badges(7,1))
				await photo("choix_cercle_repris")
				assert(point_spell(7,true))
				await layout()
				assert(f.casting.choice.is_empty() and f.casting.entries.is_empty())
				assert(f.energy == 2 and f.enemy_hp == 22 and f.discard == [8,7])
				assert(f.metrics.cards_played == 2 and not f.choose_card(7))
				return true
		await layout()
		assert(Checks.state(f) == paid and f.card_motion.since(cursor).is_empty())
	return false

# Deux exemplaires du même modèle. Avancer le premier d’un tour, puis
# résoudre immédiatement le second dont le délai est encore de deux tours.
func drag_choice(reduced: bool) -> Array:
	var suffix := "_reduit" if reduced else ""
	var f := Checks.paired()
	await study(f,"fleche"+suffix,reduced)
	circle(2)
	for id in [12,13]:
		assert(delay_badges(10,2 if id == 12 else 1) and delay_badges(11,2))
		await browse_spells([10,11])
		await leave_spells()
		assert(f.needs_spell_target(id))
		var before := Checks.state(f)
		var cursor: int = f.card_motion.serial
		await spell_drag(id,-1)
		assert(Checks.state(f) == before and f.card_motion.since(cursor).is_empty())
		var chosen: int = id-2
		var center: Vector2 = display("CastingRing").call("slot_center",chosen)
		await spell_drag(id,chosen,"fleche_%d%s" % [id,suffix])
		assert(f.casting.choice.is_empty() and f.metrics.cards_played == id-9)
		assert(f.energy == 0 and f.block == 5 and f.casting.find(10).remaining == 1)
		if id == 12:
			assert(f.hp == 50 and f.casting.find(11).remaining == 2 and f.enemy_hp == 38)
			assert(Checks.Motion.cards(f,cursor,"tick") == [10])
			assert(delay_badges(10,1) and delay_badges(11,2))
		else:
			assert(f.hp == 46 and f.casting.find(11).is_empty() and f.enemy_hp == 4)
			assert(Checks.Motion.cards(f,cursor,"resolve") == [11])
			var gone = flight("discard",11,reduced)
			assert(gone.source == "ring")
			near(gone.start,center)
		move(Vector2(466,70))
		await layout()
	return Checks.state(f)

func keyboard_choice() -> bool:
	var f := F.battle("mage",["explosion","explosion","explosion","explosion","focus"],["fourth_seal"],[])
	f.energy = 4
	var order := [12,10,13,11]
	for id in order: assert(f.play(id))
	await study(f,"clavier")
	circle(4,4)
	assert(point(scene.aim.buttons[14],true))
	await layout()
	var before := Checks.state(f)
	var ring := display("CastingRing")
	assert(point_spell(12))
	await frames()
	assert(ring.get("targeted_id") == 12)
	# Après une tabulation, Entrée doit suivre le dernier déplacement
	# des flèches et ne plus actionner le bouton précédemment focalisé.
	var cancel := button("Annuler le choix")
	cancel.grab_focus()
	assert(cancel.has_focus())
	await send_spell_key(KEY_RIGHT)
	assert(not cancel.has_focus() and ring.get("targeted_id") == 10)
	await send_spell_key(KEY_DOWN)
	assert(ring.get("targeted_id") == 11 and not visible("CastingList"))
	for id in order: assert(delay_badges(id,1))
	assert(Checks.state(f) == before)
	await photo("choix_clavier")
	assert(not cancel.has_focus() and ring.get("targeted_id") == 11)
	await send_spell_key(KEY_ENTER)
	await layout()
	assert(f.casting.choice.is_empty() and f.discard == [14,11] and f.metrics.cards_played == 5)
	assert(f.casting.entries.map(func(spell): return spell.instance_id) == [12,10,13])
	return true

func pulses() -> bool:
	var f := Checks.General.battle(["l01","c03","r08"])
	assert(f.play(10) and f.choose_card(1) and f.casting.find(10).remaining == 2)
	await study(f,"delai")
	circle(1)
	var center: Vector2 = display("CastingRing").call("slot_center",10)
	for id in [11,12]:
		assert(point(scene.aim.buttons[id],true))
		await layout()
		assert(f.casting.choice.kind == "accelerate" and point_spell(10,true))
		await frames(3)
		var ring := display("CastingRing")
		if id == 11:
			assert(f.casting.find(10).remaining == 1 and ring.call("is_pulsing",10))
			await photo("pulsation")
		else:
			assert(f.casting.entries.is_empty() and f.enemy_hp == 4)
			assert(ring.call("is_flashing",10))
			var transfer = flight("discard",10)
			assert(transfer.source == "ring")
			assert(control_bounds(ring).grow(2).has_point(transfer.start))
			near(transfer.start,center)
			near(transfer.end,control_center(scene.fan.discard_pile))
			await photo("eclat")
		await layout()
	await create_timer(.45).timeout
	circle(0)
	return true
