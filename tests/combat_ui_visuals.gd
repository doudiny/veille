extends "res://tests/multi_visuals.gd"

# Recette du lot 3a.2b. Les événements passent par le Viewport du jeu.
# Les mains de taille imposée ne sont jamais utilisées comme sauvegardes de référence.
const Hand = preload("res://tests/mage_checks.gd")
const SCREEN := Rect2(-1,-1,1282,722)
const EMPTY := Vector2(36,258)
var pictures := {}

func _initialize() -> void:
	if not OS.is_debug_build() or not windowed or "--test-profile" not in OS.get_cmdline_user_args():
		printerr("La recette du combat demande Godot avec assertions, en fenêtre et avec --test-profile.")
		quit(1)
		return
	isolate_pointer()
	create_timer(300).timeout.connect(func(): quit(1))
	call_deferred("check")

func settle() -> void:
	await create_timer(0.21).timeout
	await process_frame

# Les fichiers distinguent formation, étape du geste et résolution physique.
func photo(key: String) -> void:
	await RenderingServer.frame_post_draw
	var picture := root.get_texture().get_image()
	var name := "%s-%d.png" % [key,root.size.x]
	assert(not pictures.has(name) and picture.get_size() == root.size,name)
	assert(picture.save_png(folder.path_join(name)) == OK,name)
	pictures[name] = true

func expect_halo(ids: Array) -> void:
	for i in 3: await process_frame
	assert(scene.aim.highlighted() == ids,str(scene.aim.highlighted()," attendu ",ids))
	assert(scene.halo.is_visible_in_tree() == (not ids.is_empty()))
	if not ids.is_empty():
		assert(scene.halo.mask_view.targets == ids,str(scene.halo.mask_view.targets))

func inspect_bubbles(ids: Array) -> void:
	var panels: Array = scene.page.find_children("Intent_*","PanelContainer",true,false)
	assert(panels.size() == ids.size())
	var occupied := []
	for id in ids:
		var panel := scene.page.find_child("Intent_"+id,true,false) as PanelContainer
		assert(panel and panel.is_visible_in_tree() and point(panel),id)
		assert(not panel.tooltip_text.is_empty(),id)
		var bubble := panel.find_child("Bubble",true,false) as Control
		assert(bubble and bubble.is_visible_in_tree() and bubble.size.x > 0,id)
		var glyph := bubble.find_child("Glyph",true,false) as Control
		assert(glyph and glyph.is_visible_in_tree() and glyph.size.x > 0,id)
		var rect := control_bounds(panel)
		assert(SCREEN.encloses(rect) and rect.grow(1).encloses(control_bounds(bubble)),id)
		assert(control_bounds(bubble).grow(1).encloses(control_bounds(glyph)),id)
		for other in occupied: assert(not rect.intersects(other),id)
		occupied.append(rect)
		for line in panel.find_children("*","Label",true,false):
			assert(rect.grow(1).encloses(control_bounds(line)),line.text)

func inspect_bar(panel: Control, hp: int, maximum: int) -> void:
	assert(panel and panel.is_visible_in_tree())
	var bar := panel.find_child("LifeBar",true,false) as ProgressBar
	assert(bar and bar.is_visible_in_tree() and control_bounds(bar).has_area())
	assert(control_bounds(panel).grow(1).encloses(control_bounds(bar)),str(panel.name))
	assert(bar.min_value == 0 and bar.max_value == maximum and bar.value == hp,str(panel.name))
	assert(is_equal_approx(bar.ratio,float(hp)/maximum),str(panel.name))
	var caption := "%d / %d PV" % [hp,maximum]
	var shown := false
	for label in bar.find_children("*","Label",true,false):
		if label.is_visible_in_tree() and label.text == caption:
			assert(control_bounds(bar).grow(1).has_point(control_center(label)),caption)
			shown = true
	assert(shown,caption)

func inspect_life() -> void:
	var f: Store.Chronicle.Combat = scene.combat
	var hero := scene.page.find_child("HeroVitals",true,false) as Control
	inspect_bar(hero,f.hp,f.max_hp())
	var block := hero.find_child("Block",true,false) as Label
	assert(block and block.is_visible_in_tree() and block.text == str(f.block))
	if not f.group:
		var enemy := scene.page.find_child("DuelVitals",true,false) as Control
		inspect_bar(enemy,f.enemy_hp,Store.Chronicle.Combat.Data.WATCHER.max_hp)
		return
	for unit in f.formation.units:
		var panel := scene.page.find_child("Intent_"+unit.id,true,false) as PanelContainer
		if unit.hp <= 0:
			assert(panel == null or not panel.is_visible_in_tree())
			continue
		inspect_bar(panel,unit.hp,Store.Chronicle.Combat.Formation.MODELS[unit.model].max_hp)
		var armor := panel.find_child("Armor",true,false) as Label
		if unit.block > 0:
			assert(armor and armor.is_visible_in_tree() and armor.text == "Arm. %d" % unit.block)
			var bar := panel.find_child("LifeBar",true,false) as Control
			assert(not control_bounds(armor).intersects(control_bounds(bar)))
		else:
			assert(not armor or not armor.is_visible_in_tree())

func inspect_fan() -> void:
	var ids: Array = scene.combat.hand
	assert(scene.fan.is_visible_in_tree() and scene.fan.hovered == -1)
	assert(scene.aim.buttons.size() == ids.size())
	clear_counters()
	var previous: Button
	for id in ids:
		var item: Button = scene.aim.buttons[id]
		var center := control_center(item)
		assert(SCREEN.encloses(control_bounds(item)),str(id," ",control_bounds(item)))
		assert(scene.fan.card_at(center) == id)
		if previous:
			assert(center.x > control_center(previous).x and item.rotation >= previous.rotation)
		previous = item
	var first: Button = scene.aim.buttons[ids.front()]
	if ids.size() == 1:
		assert(is_zero_approx(first.rotation))
	elif ids.size() >= 3:
		var middle: Button = scene.aim.buttons[ids[ids.size()/2]]
		assert(first.rotation < 0 and previous.rotation > 0)
		assert(control_center(middle).y < minf(control_center(first).y,control_center(previous).y))

func clear_counters() -> void:
	var left := scene.page.find_child("LeftPiles",true,false) as VBoxContainer
	var right := scene.page.find_child("RightPiles",true,false) as VBoxContainer
	assert(left and right and left.is_visible_in_tree() and right.is_visible_in_tree())
	assert(Rect2(9,-1,126,722).encloses(control_bounds(left)))
	assert(Rect2(1145,-1,126,722).encloses(control_bounds(right)))
	for side in [left,right]:
		var expected := ["Deck","Pioche","Énergie"] if side == left else ["Défausse","Épuisées"]
		var occupied := []
		for item in side.find_children("*","Control",true,false):
			if not item is Label and not item is Button: continue
			var rect := control_bounds(item)
			assert(item.is_visible_in_tree() and rect.has_area())
			assert(control_bounds(side).grow(1).encloses(rect),item.text)
			if item is Label:
				assert("Énergie" in expected and item.text.begins_with("Énergie"))
				assert("%d / 3" % scene.combat.energy in item.text)
				expected.erase("Énergie")
			else:
				var caption: String = item.text.get_slice(" · ",0)
				assert(caption in expected and item.is_in_group("deck_shortcuts") and not item.disabled,item.text)
				expected.erase(caption)
			for other in occupied: assert(not rect.intersects(other),item.text)
			occupied.append(rect)
			for card_node in scene.aim.buttons.values():
				if card_node.is_visible_in_tree():
					assert(not rect.intersects(control_bounds(card_node)),str(item.text," ",rect," ",control_bounds(card_node)))
		assert(expected.is_empty(),str(expected))

func piles() -> void:
	var f: Store.Chronicle.Combat = scene.combat
	var captions := {
		"Deck · 10 ":"deck",
		"Pioche · %d" % f.draw_pile.size():"draw",
		"Défausse · %d" % f.discard.size():"discard",
		"Épuisées · %d" % f.exhausted.size():"exhausted"
	}
	for caption in captions:
		assert(point(button(caption),true))
		await layout()
		var panel = scene.get_node("DeckView")
		assert(panel.visible and panel.pile == captions[caption])
		assert(point(panel.get_node("Close"),true))
		await layout()
		assert(not scene.has_node("DeckView"))

func inspect_hover(index: int, key: String) -> void:
	var ids: Array = scene.combat.hand
	var id: int = ids[index]
	var item: Button = scene.aim.buttons[id]
	var home := control_center(item)
	var scale_at_rest := item.scale
	var left: Button = scene.aim.buttons[ids[index-1]] if index > 0 else null
	var right: Button = scene.aim.buttons[ids[index+1]] if index+1 < ids.size() else null
	var before_left := control_center(left).x if left else 0.0
	var before_right := control_center(right).x if right else 0.0
	assert(point(item))
	await settle()
	assert(scene.fan.hovered == id and scene.fan.card_at(home) == id)
	assert(item.scale.is_equal_approx(scale_at_rest * 1.25) and is_zero_approx(item.rotation))
	assert(control_center(item).y < home.y and SCREEN.encloses(control_bounds(item)))
	clear_counters()
	var raised := item.get_global_transform() * Vector2(item.size.x*0.5,5)
	move(raised)
	await process_frame
	assert(scene.fan.hovered == id and root.gui_get_hovered_control() == item)
	if left and right:
		assert(control_center(left).x < before_left and control_center(right).x > before_right)
	for i in 6:
		move(home)
		await process_frame
		assert(scene.fan.hovered == id and root.gui_get_hovered_control() == item)
	if not key.is_empty(): await photo(key)
	move(EMPTY)
	await settle()
	assert(scene.fan.hovered == -1 and control_center(item).is_equal_approx(home))

func formation(count: int) -> void:
	var key := "duel" if count == 0 else "groupe-%d" % count
	if count == 0:
		start(5,"duel_%d" % root.size.x,false,false,true)
		await layout()
	else:
		var encounter: String = {1:"le_fardeau",3:"derniere_procession",5:"last_rites"}[count]
		await open_group(key,5,2,count,false,encounter)
	move(EMPTY)
	await settle()
	var f: Store.Chronicle.Combat = scene.combat
	var untouched := f.snapshot().duplicate(true)
	var saved := FileAccess.get_file_as_string(scene.store.path)
	assert(not saved.is_empty() and f.hand.size() == 6)
	var ids := f.living_targets()
	assert(ids.size() == maxi(1,count))
	inspect_bubbles(ids)
	inspect_life()
	inspect_fan()
	await expect_halo([])
	await photo(key+"-01-repos")
	await inspect_hover(2,key+"-02-survol")
	await photo(key+"-03-retour")
	var item := card("warrior.sword")
	assert(item and not item.disabled)
	var origin := control_center(item)
	var zone: Rect2 = scene.aim.zones[ids.back()]
	# La ligne du sol est à 463. Le bas de la silhouette reste une cible
	# de jeu, sans interception par les commandes ni par l’éventail.
	var feet := Vector2(zone.get_center().x,457)
	assert(zone.has_point(feet))
	move(origin)
	press(origin,true)
	move(zone.get_center())
	assert(scene.aim.dragging)
	await expect_halo([ids.back()])
	await photo(key+"-04-ciblage")
	move(feet)
	await expect_halo([ids.back()])
	if count > 1:
		move(target(1))
		await expect_halo([ids.front()])
	move(EMPTY)
	await expect_halo([])
	move(zone.get_center())
	await expect_halo([ids.back()])
	press(zone.get_center(),true,MOUSE_BUTTON_RIGHT)
	press(zone.get_center(),false,MOUSE_BUTTON_RIGHT)
	press(zone.get_center(),false)
	await settle()
	assert(scene.aim.selected == -1 and not scene.aim.dragging)
	await expect_halo([])
	await photo(key+"-05-annule")
	if count == 0: await piles()
	assert(f.snapshot() == untouched and saved == FileAccess.get_file_as_string(scene.store.path))
	if count > 1:
		assert(point(item,true) and f.snapshot() == untouched)
		move(feet)
		await expect_halo([ids.back()])
		press(feet,true)
	else:
		move(origin)
		press(origin,true)
		move(feet)
		await expect_halo([ids.back()])
	press(feet,false)
	assert(f.metrics.cards_played == 1 and f.hand.size() == 5)
	await layout()
	if count:
		assert(f.formation.units.back().hp < untouched.formation.units.back().hp)
	else:
		assert(f.enemy_hp < untouched.enemy_hp)
	inspect_life()
	await expect_halo([])
	await photo(key+"-06-joue")
	if count == 0:
		assert(point(card("warrior.guard"),true) and f.block > 0)
		await layout()
		inspect_life()
		await photo(key+"-07-blocage")

func hand_sizes() -> void:
	await open_group("formats",5,2,3)
	var f: Store.Chronicle.Combat = scene.combat
	for count in range(1,11):
		move(EMPTY)
		Hand.hand(f,range(count))
		scene.show_combat()
		var before := f.snapshot().duplicate(true)
		await layout()
		inspect_fan()
		if count in [1,10]:
			await photo("main-%02d" % count)
			await inspect_hover(0,"main-%02d-gauche" % count)
			if count == 10:
				var keys := {1:"voisine-gauche",5:"centre",8:"voisine-droite",9:"droite"}
				for i in range(1,10):
					await inspect_hover(i,"main-10-"+keys[i] if i in keys else "")
		assert(f.snapshot() == before)
	for i in 4: f.hand.append(Store.Instance.create(f.deck,"warrior.guard"))
	scene.show_combat()
	# Dès la onzième carte, seules les cartes de la portion visible sont dans l'écran.
	await settled_hand()
	await settle()
	assert(f.hand.size() == 14 and scene.aim.buttons.size() == 14)
	var state := f.snapshot().duplicate(true)
	var first: Button = scene.aim.buttons[f.hand.front()]
	var last: Button = scene.aim.buttons[f.hand.back()]
	assert(point(first))
	await photo("main-14-debut")
	for direction in [MOUSE_BUTTON_WHEEL_DOWN,MOUSE_BUTTON_WHEEL_UP]:
		var pos := control_center(scene.fan)
		move(pos)
		for step in 16:
			press(pos,true,direction)
			press(pos,false,direction)
		move(EMPTY)
		await settle()
		if direction == MOUSE_BUTTON_WHEEL_DOWN:
			assert(scene.fan.offset > 0 and point(last))
			await photo("main-14-fin")
		else:
			assert(is_zero_approx(scene.fan.offset) and point(first))
		assert(f.snapshot() == state and scene.aim.selected == -1)

	# Une flèche depuis le dernier emplacement visible rend la carte suivante
	# accessible. Les touches de page conservent le focus sur une carte visible.
	move(EMPTY)
	var edge: Button = scene.aim.buttons[f.hand[9]]
	edge.grab_focus()
	assert(edge.has_focus())
	for entry in [[KEY_RIGHT,10],[KEY_PAGEDOWN,13],[KEY_PAGEUP,9]]:
		var key := InputEventKey.new()
		key.keycode = entry[0]
		key.pressed = true
		root.push_input(key,true)
		await settle()
		var focused: Button = scene.aim.buttons[f.hand[entry[1]]]
		assert(focused.is_visible_in_tree() and focused.has_focus())
		assert(scene.fan.hovered == f.hand[entry[1]] and f.snapshot() == state)
		clear_counters()

func area_and_self() -> void:
	await open_group("zone",5,2,5,false,"last_rites")
	var f: Store.Chronicle.Combat = scene.combat
	f.hand.append(Store.Instance.create(f.deck,"warrior.c08"))
	scene.show_combat()
	await layout()
	var before := f.snapshot().duplicate(true)
	for action in ["warrior.c08","warrior.guard"]:
		var item := card(action)
		assert(item and not item.disabled)
		var own: bool = action == "warrior.guard"
		var hero := Vector2(280,457)
		var valid := hero if own else target(2)
		var invalid := target(2) if own else hero
		var origin := control_center(item)
		move(origin)
		press(origin,true)
		move(valid)
		await expect_halo(["self"] if own else f.living_targets())
		await photo("ciblage-soi" if own else "ciblage-zone")
		move(invalid)
		await expect_halo([])
		press(invalid,false)
		assert(scene.aim.selected == -1 and f.snapshot() == before)

func required_choice() -> void:
	await open_group("defausse",16,1,5)
	assert(scene.combat.hand.size() == 8 and point(card("mage.focus"),true))
	var before: Dictionary = scene.combat.snapshot().duplicate(true)
	await open_group("defausse",16,1,5,true)
	var f: Store.Chronicle.Combat = scene.combat
	assert(f.casting.choice.kind == "discard" and f.snapshot() == before)
	assert(not button("Terminer le tour") and not button("Annuler le choix"))
	var cards: Array = scene.page.find_children("*","Button",true,false).filter(func(b): return b is Card)
	assert(cards.size() == f.hand.size() and scene.aim.buttons.is_empty())
	var drawn: int = f.hand.back()
	assert(point(cards.back()))
	await settle()
	assert(scene.fan.hovered == drawn and f.snapshot() == before)
	await photo("defausse-imposee")
	var confirm := button("Confirmer la défausse")
	assert(confirm and confirm.disabled and point(cards.back(),true))
	await create_timer(.35).timeout
	assert(f.snapshot() == before and scene.spells.selected == drawn)
	await photo("defausse-selection")
	confirm = button("Confirmer la défausse")
	assert(confirm and not confirm.disabled and point(confirm,true))
	await layout()
	assert(f.casting.choice.is_empty() and f.discard.back() == drawn and f.hand.size() == 7)
	await expect_halo([])

func check() -> void:
	folder = "user://tests/combat_ui_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	assert(DirAccess.make_dir_recursive_absolute(folder) == OK)
	print(ProjectSettings.globalize_path(folder))
	for size in SIZES:
		root.size = size
		for count in [0,1,3,5]: await formation(count)
		await hand_sizes()
		await area_and_self()
		await required_choice()
		# Rejouer les gestes de référence, l'interruption de la phase ennemie
		# et la redirection obligatoire après disparition de la première cible.
		await test_gestures()
		await test_spells()
		inspect_life()
		print("OK / Combat 3a.2b ",size," · duel et groupes 1/3/5, mains 1–10 et 14, contrôles, choix et reprise")
	print("OK / Combat 3a.2b · trois résolutions · ",pictures.size()," captures spécifiques et scénarios de groupe")
	quit(0)
