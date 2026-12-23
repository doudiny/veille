extends "res://tests/unlock_visuals.gd"

# Réutiliser le lanceur de progression, ses injections de profils privés,
# ses clics via le viewport et les duels libres à main aménagée de 3a.5c.2.
const Samples = preload("res://tests/artifact_cases.gd")
const Items = Samples.R
const VIEW = Rect2(-1,-1,1282,722)
const GRADE = {"common":"commun","rare":"rare","legendary":"légendaire","event":"événement"}

func bar() -> Control:
	return scene.find_child("ArtifactBar",true,false) as Control

func visible_node(id: String) -> bool:
	var node := scene.find_child(id,true,false) as Control
	return node != null and node.is_visible_in_tree()

func icon(id: String) -> BaseButton:
	return bar().find_child("Artifact_"+id,true,false) as BaseButton

func ribbon(expected: Array) -> bool:
	assert(visible_node("ArtifactBar") and not expected.is_empty(),str(expected))
	var buttons := bar().find_children("Artifact_*","BaseButton",true,false)
	assert(buttons.size() == expected.size(),str(buttons,expected))
	var previous := Rect2()
	for id in expected:
		var b := icon(id)
		assert(b and b.is_visible_in_tree() and not b.disabled,id)
		var art := b.get_node("Art") as Control
		assert(art and art.is_visible_in_tree() and art.size.x > 0 and art.size.y > 0,id)
		var rect := control_bounds(b)
		assert(VIEW.encloses(rect) and rect.position.y < 130 and rect.has_area(),str(id,rect))
		if previous.has_area():
			assert(is_equal_approx(previous.get_center().y,rect.get_center().y),id)
			assert(previous.end.x <= rect.position.x+.1,str(id,previous,rect))
		previous = rect
		assert(Items.name_of(id) in b.tooltip_text and Items.effect(id) in b.tooltip_text,b.tooltip_text)
		assert(GRADE[Items.rarity(id)] in b.tooltip_text.to_lower(),b.tooltip_text)
	return true

func on_map(expected: Array) -> bool:
	assert(scene.journey.state.mode == "map" and scene.journey.state.relics == expected)
	assert(not visible_node("ArtifactBar") and not visible_node("ArtifactFlight"))
	assert(visible_node("RelicInventoryButton") and button("Journal") and point(button("Journal")))
	return true

func unchanged(saved: Dictionary) -> bool:
	assert(scene.store.path.begins_with("user://tests/"))
	assert(scene.book.document() == saved)
	assert(scene.store.load_profile().document() == saved and not scene.store.locked)
	return true

func tip(id: String, source := "") -> bool:
	var b := icon(id)
	var saved: Dictionary = scene.book.document().duplicate(true)
	assert(point(b),id)
	await create_timer(.2).timeout
	var panel := bar().find_child("ArtifactTip",true,false) as Control
	assert(panel and panel.is_visible_in_tree() and VIEW.encloses(control_bounds(panel)),id)
	if not source.is_empty(): assert(source in b.tooltip_text,b.tooltip_text)
	assert(scene.book.document() == saved)
	return true

func inventory(expected: Array, key: String) -> bool:
	var saved: Dictionary = scene.book.document().duplicate(true)
	var panel := scene.get_node("RelicInventory") as Control
	assert(panel and panel.is_visible_in_tree())
	var ids := []
	for node in panel.find_children("*","Control",true,false):
		if node.get("relic_id") in expected: ids.append(node.relic_id)
	assert(ids == expected,str(ids,expected))
	var labels := panel.find_children("*","Label",true,false)
	for id in expected:
		assert(labels.any(func(l): return l.text == Items.name_of(id)),id)
		assert(labels.any(func(l): return l.text == Items.effect(id)),id)
	await capture(key)
	assert(await tap("Close") and not visible_node("RelicInventory"))
	return unchanged(saved)

func frame_capture(key: String) -> void:
	# Ne pas attendre le déploiement de la main pendant une courte impulsion.
	await RenderingServer.frame_post_draw
	var picture := root.get_texture().get_image()
	assert(picture.get_size() == root.size)
	assert(picture.save_png(folder.path_join("%s-%d.png" % [key,root.size.x])) == OK)

func arrival(id: String, key: String) -> bool:
	var saved: Dictionary = scene.book.document().duplicate(true)
	# La sauvegarde doit être lisible pendant le mouvement, dès le clic.
	assert(unchanged(saved))
	await create_timer(.06).timeout
	assert(visible_node("ArtifactFlight") and bar().get_meta("last_arrival","") == id,key)
	var flight := bar().find_child("ArtifactFlight",true,false) as Control
	var before := control_center(flight)
	var target := control_center(icon(id))
	await create_timer(.14).timeout
	var middle := control_center(flight)
	await frame_capture(key)
	await create_timer(.13).timeout
	assert(is_instance_valid(flight) and flight.is_visible_in_tree())
	var late := control_center(flight)
	assert(before.distance_to(middle) > 2 and middle.distance_to(late) > 2,key)
	assert(late.distance_to(target) < before.distance_to(target),str(key,before,middle,late,target))
	await create_timer(.25).timeout
	assert(not visible_node("ArtifactFlight"))
	return unchanged(saved)

func combat_layout(expected: Array) -> bool:
	assert(ribbon(expected))
	var important: Array = scene.page.find_children("Intent_*","Control",true,false)
	assert(not important.is_empty() and visible_node("HeroVitals"))
	important.append(scene.page.find_child("HeroVitals",true,false))
	if visible_node("CastCapacity"):
		important.append(scene.page.find_child("CastCapacity",true,false).get_parent())
		important.append(scene.page.find_child("CastCapacity",true,false))
		if not scene.combat.casting.entries.is_empty():
			assert(visible_node("CastingRing"))
			important.append(scene.page.find_child("CastingRing",true,false))
	for b in scene.page.find_children("*","Button",true,false):
		if b.is_visible_in_tree() and not b.disabled and not b is Card: important.append(b)
	for element in important:
		var rect := control_bounds(element)
		assert(VIEW.encloses(rect),str(element.name,rect))
		for id in expected:
			assert(not rect.intersects(control_bounds(icon(id))),str(element.name," et ",id))
	assert(button("Terminer le tour") and point(button("Terminer le tour")))
	return true

func full_row() -> bool:
	# Cas de charge graphique seulement. Les 25 objets ne sont pas accordés
	# au profil et aucune classe réelle n’a accès à tous les modèles.
	var saved: Dictionary = scene.book.document().duplicate(true)
	var ids := Samples.all_ids()
	var f := F.battle("mage",["l07","r07","r07","r07","r07"],ids,[])
	f.energy = 5
	for i in 4: assert(f.play(10+i))
	await trial(f)
	await create_timer(.55).timeout
	assert(combat_layout(ids) and "4 / 4" in content(scene.page,"CastCapacity"))
	var ring := scene.page.find_child("CastingRing",true,false) as Control
	assert(ring and point_spell(10))
	await create_timer(.25).timeout
	assert(ring.get("inspected_id") == 10)
	assert(visible_node("CastingList"))
	assert(scene.page.find_children("CastRow_*","BaseButton",true,false).size() == 4)
	for id in ids: assert(point(icon(id)),id)
	assert(point(button("Terminer le tour")))
	await create_timer(.25).timeout
	assert(not visible_node("CastingList"))
	await capture("rangee_25")
	assert(await tip(ids[0]) and await tip(ids.back()))
	await capture("survol_bord")
	assert(f.casting.entries.size() == 4)
	return unchanged(saved)

func activation(reduced: bool) -> bool:
	var saved: Dictionary = scene.book.document().duplicate(true)
	var ids := ["wax","hound_fang","bronze_shard"]
	var f := F.battle("mage",["c04"],ids,[])
	f.enemy_hp = 19
	f.enemy_block = 15
	scene.stage.reduce_effects(reduced)
	await trial(f)
	assert(combat_layout(ids) and not icon("wax").get_meta("is_spent"))
	var frozen := f.snapshot().duplicate(true)
	assert(f.preview(10).damage == 13 and f.snapshot() == frozen)
	assert(not bar().call("is_pulsing","hound_fang"))
	scene.play_card(10)
	await process_frame
	assert(f.relic_state.fang_spent and f.bronze_attacks == 1)
	assert(bar().get_meta("last_pulse","") == "hound_fang")
	assert(bar().call("is_pulsing","hound_fang") and not visible_node("ArtifactFlight"))
	assert(content(icon("bronze_shard"),"Count") == "1")
	await frame_capture("activation_reduite" if reduced else "activation")
	await create_timer(.65).timeout
	assert(icon("hound_fang").get_meta("is_spent") and not icon("wax").get_meta("is_spent"))
	assert(not bar().call("is_pulsing","hound_fang"))
	var used := icon("hound_fang").get_node("Art") as Control
	var tint := used.modulate
	await click("Terminer le tour")
	await layout()
	assert(f.turn == 2 and not f.relic_state.fang_spent and not icon("hound_fang").get_meta("is_spent"))
	var ready := icon("hound_fang").get_node("Art") as Control
	assert(tint != ready.modulate)
	await click("Rejouer · même graine")
	await layout()
	assert(scene.combat.bronze_attacks == 0 and not visible_node("ArtifactFlight"))
	return unchanged(saved)
