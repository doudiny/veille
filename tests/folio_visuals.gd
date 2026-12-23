extends "res://tests/deck_visuals.gd"

const Checks = preload("res://tests/folio_checks.gd")
const Folio = preload("res://veille_visuals/folio/folio.gd")
const FORMATS = [Vector2(106,202),Vector2(134,184),Vector2(134,202),Vector2(172,202),
	Vector2(202,208),Vector2(210,202),Vector2(210,260)]
const SCREEN = Rect2(-1,-1,1282,722)

func frame_ok(frame: Folio, model: Dictionary) -> bool:
	var ref := "%s %s" % [model.id,frame.size]
	assert(frame.is_visible_in_tree() and frame.mouse_filter == Control.MOUSE_FILTER_IGNORE,ref)
	assert(frame.layout_ok and frame.minimum >= 11 and frame.minimum < 100,ref)
	assert(SCREEN.encloses(control_bounds(frame)) and frame.size.x > 0 and frame.size.y > 0,ref)
	assert(frame.model.id == model.id and frame.model.title == model.name,ref)
	assert(frame.art_kind == Checks.kind(model),ref)
	if frame.art_kind in ["depart","guerrier"]:
		var picture: Texture2D = frame.model.art
		assert(picture.resource_path == "res://veille_visuals/folio/%s/%s.png" % [frame.art_kind,model.id],ref)
		assert(frame.model.region == Rect2(Vector2.ZERO,picture.get_size()),ref)
	return true

func textures() -> bool:
	var images := Checks.Starts.IMAGES.values() + Checks.Warrior.IMAGES.values() + [Checks.Warrior.FALLBACK]
	var seen := {}
	assert(images.size() == 43)
	for texture in images:
		var pixels: Image = texture.get_image()
		var metadata := ConfigFile.new()
		assert(metadata.load(texture.resource_path+".import") == OK and metadata.get_value("params","mipmaps/generate",false))
		assert(pixels and pixels.get_width() == pixels.get_height(),texture.resource_path)
		assert(pixels.detect_alpha() != Image.ALPHA_NONE and pixels.get_used_rect().has_area(),texture.resource_path)
		assert(not seen.has(texture))
		seen[texture] = true
	return true

# Exposer tous les modèles au vrai moteur de texte, y compris le format de dix cartes.
func gallery() -> void:
	var models := Checks.models().values()
	models.append_array(Tests.C.Catalog.revision(1).models.values())
	var snapshots := models.map(Checks.project)
	for format in FORMATS:
		var columns := floori(1280.0 / (format.x+4))
		var capacity := columns * floori(720.0 / (format.y+4))
		for first in range(0,models.size(),capacity):
			var panel := ColorRect.new()
			panel.color = Color("101923")
			root.add_child(panel)
			panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			for i in mini(capacity,models.size()-first):
				var frame := Folio.new()
				panel.add_child(frame)
				frame.position = Vector2(2,2) + (format+Vector2(4,4))*Vector2(i%columns,floori(float(i)/columns))
				frame.size = format
				frame.present_card(snapshots[first+i],1)
			await process_frame
			await RenderingServer.frame_post_draw
			for i in panel.get_child_count():
				var frame: Folio = panel.get_child(i)
				assert(frame.size == format and frame_ok(frame,models[first+i]))
				for other in i:
					assert(not frame.get_rect().intersects(panel.get_child(other).get_rect()))
			if format == Vector2(172,202):
				var picture := root.get_texture().get_image()
				assert(picture.get_size() == root.size)
				assert(picture.save_png(folder.path_join("planche-%02d-%d.png" % [first,root.size.x])) == OK)
			panel.free()

func check_button(item: Button, model: Dictionary, plan: Dictionary) -> bool:
	assert(item.has_node("Folio") and item.get_node("Folio") is Folio,model.id)
	var frame: Folio = item.get_node("Folio")
	assert(frame_ok(frame,model))
	assert(control_bounds(item).grow(1).encloses(control_bounds(frame)),model.id)
	var snapshot := Checks.Summary.build(plan,model)
	for key in ["value","cost","source","rarity","disabled","upgraded"]:
		assert(frame.model[key] == snapshot[key],str(model.id," · ",key," · ",frame.model[key]," / ",snapshot[key]))
	assert(item.disabled == snapshot.disabled and model.name in item.accessibility_name,model.id)
	return true

func hand() -> void:
	await layout()
	await RenderingServer.frame_post_draw
	var fight: Tests.C = scene.combat
	var before := fight.snapshot()
	var buttons: Array = scene.page.find_children("*","Button",true,false).filter(func(b): return b is Card)
	assert(buttons.size() == fight.hand.size() and not buttons.is_empty())
	for i in buttons.size():
		var instance: int = fight.hand[i]
		var item: Button = buttons[i]
		assert(check_button(item,fight.model_for(instance),fight.preview(instance)))
		var center := control_center(item)
		assert(point(item) and scene.fan.card_at(center) == instance)
		# Les bords peuvent se superposer. Les centres doivent rester dégagés,
		# accessibles à la souris et dans le même ordre que les exemplaires.
		for other in i:
			var previous: Button = buttons[other]
			var left := control_center(previous)
			assert(left.x < center.x)
			assert(not Rect2(Vector2.ZERO,previous.size).has_point(previous.get_global_transform().affine_inverse() * center))
			assert(not Rect2(Vector2.ZERO,item.size).has_point(item.get_global_transform().affine_inverse() * left))
	assert(fight.snapshot() == before)

func acquired(id: String, hero: int) -> void:
	var before: Dictionary = scene.book.document().duplicate(true)
	await click("Deck · 11 ")
	await layout()
	var panel: Browser = scene.get_node("DeckView")
	assert(panel.grid.get_child_count() == 11 and point(panel.grid.get_child(1),true))
	assert(panel.selected == panel.grid.get_child(1))
	panel.search.text = "#10"
	panel.search.text_changed.emit(panel.search.text)
	await capture("fiche-%d" % hero)
	var row: Dictionary = panel.inventory.piles.deck[10]
	assert(row.model.id == id and panel.heading.text == row.model.name and "n°10" in panel.body.text)
	assert(panel.grid.get_child_count() == 1 and panel.selected == panel.grid.get_child(0))
	assert(check_button(panel.selected,row.model,row.plan) and check_button(panel.preview,row.model,row.plan))
	var escape := InputEventKey.new()
	escape.keycode = KEY_ESCAPE
	escape.pressed = true
	root.push_input(escape,true)
	await layout()
	assert(not scene.has_node("DeckView") and before == scene.book.document())

func reward(hero: int) -> void:
	await open_map(hero)
	await travel("1c")
	await hand()
	await capture("main-%d" % hero)
	var j: Tests.J = scene.journey
	assert(Tests.finish_room(j))
	scene.save_progress()
	await layout()
	var frozen: Dictionary = j.visit.duplicate(true)
	var wallet: int = j.state.gold
	assert(frozen.loot.paid and frozen.loot.gold == 14 and wallet >= frozen.loot.gold)
	await open_map(hero,true)
	j = scene.journey
	assert(j.visit == frozen and j.state.gold == wallet)
	await capture("offres-%d" % hero)
	var catalogue := Tests.C.Catalog.revision(j.book.active.deck.catalog_version)
	for i in 3:
		var offer: Button = scene.page.get_child(0).get_node("Offer"+str(i))
		var model: Dictionary = catalogue.models[frozen.offers[i]]
		var plan := Tests.C.Resolver.plan(model,j.run.hero.stats,0,Tests.C.Effects.new({}),
			{},{},false,-1,false,false,{"gold":wallet})
		assert(check_button(offer,model,plan) and point(offer))
		assert(offer.get_node("Folio").model.rarity == 1+frozen.loot.slots[i].rank)
		assert(Tests.J.Rewards.LABELS[frozen.loot.slots[i].rank] in offer.tooltip_text)
	var choice: Button = scene.page.get_child(0).get_node("Offer1")
	choice.grab_focus()
	await browse(10)
	assert(choice.has_focus() and j.visit == frozen and j.state.gold == wallet)
	assert(point(choice,true))
	await layout()
	assert(j.state.mode == "map" and j.book.active.deck.instances.size() == 11)
	assert(j.book.active.deck.instances.back().card_id == frozen.offers[1] and j.state.gold == wallet)
	await acquired(frozen.offers[1],hero)
	await open_map(hero,true)
	assert(scene.journey.state.gold == wallet and scene.book.active.deck.instances.size() == 11)
	assert(scene.book.active.deck.instances.back().card_id == frozen.offers[1])

# Reliquaire elfe, coût réduit de 2 à 1. La Surcharge doit donc coûter 3 PV sans énergie.
func overload() -> void:
	var base := folder
	folder = base.path_join("surcharge")
	await open_map(1)
	await travel("1c")
	var f: Tests.C = scene.combat
	Mage.hand(f,[0,1,2,3,4,5,6,7])
	f.hand.append(Tests.C.Instance.create(f.deck,"mage.r03"))
	f.hand.append(Tests.C.Instance.create(f.deck,"mage.r10"))
	f.energy = 0
	scene.after_action()
	var saved := f.snapshot()
	await open_map(1,true)
	folder = base
	f = scene.combat
	assert(f.snapshot() == saved and f.hand.size() == 10)
	await hand()
	var item := card("mage.r03")
	var frame: Folio = item.get_node("Folio")
	assert(frame.model.cost == 0 and "3 PV" in frame.model.hint and "3 PV" in item.tooltip_text)
	await capture("surcharge")
	var health := f.hp
	assert(point(item,true))
	await layout()
	assert(f.hp == health-3 and f.energy == 0 and 10 in f.discard)
	await hand()
	await capture("apres-surcharge")

func check() -> void:
	if not windowed:
		printerr("Le contrôle du Reliquaire nécessite une fenêtre.")
		quit(1)
		return
	folder = "user://tests/folio_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	print(ProjectSettings.globalize_path(folder))
	assert(DirAccess.make_dir_recursive_absolute(folder) == OK)
	assert(textures())
	for size in SIZES:
		root.size = size
		await gallery()
		for hero in 3: await reward(hero)
		await overload()
		scene.free()
		print("OK / Reliquaire ",size," · 112 modèles et duel historique, sept formats, trois classes, reprises et Surcharge")
	quit()
