extends SceneTree

# Même parcours avec ou sans fenêtre. Les poses sont avancées explicitement
# pour contrôler l'instant de capture sans temporiser les règles du duel.
const Store = preload("res://src/profile_store.gd")
const Card = preload("res://src/card_button.gd")
const StatusChecks = preload("res://tests/status_checks.gd")
const SIZES = [Vector2i(1280,720), Vector2i(1600,900), Vector2i(1920,1080)]
var scene
var view
var folder: String
var layout_failed := false
var windowed := DisplayServer.get_name() != "headless"

func _initialize() -> void:
	if not OS.is_debug_build():
		quit(1)
		return
	create_timer(60).timeout.connect(func(): quit(1))
	call_deferred("check")

func start(n: int, key: String, statuses := false, powers := false, current := false, modifiers := false) -> void:
	if is_instance_valid(scene):
		scene.free()
	scene = load("res://main.tscn").instantiate()
	scene.store = Store.new(folder.path_join(key))
	if not current:
		scene.scenario = scene.Combat.Catalog.revision(1)
	if modifiers:
		scene.sandbox = true
		scene.scenario = scene.Lab.scenario()
	if statuses:
		scene.sandbox = true
		scene.scenario = StatusChecks.scenario()
	if powers:
		scene.sandbox = true
		scene.scenario = preload("res://tests/power_checks.gd").scenario()
	scene.run_seed = n
	root.add_child(scene)
	if current:
		var labels: Array = scene.page.find_children("*", "Label", true, false)
		var id: String = scene.options.races[scene.options.classes[2].race_id].card_id
		var name_text: String = scene.Combat.Catalog.current().models[id].name
		assert(labels.any(func(l): return l.text.begins_with("Coup d’épée") and name_text in l.tooltip_text))
	scene.show_artifacts(scene.options.classes[2])
	scene.confirm(scene.options.artifacts[1])
	scene.enter_combat()
	view = scene.stage.view
	view.set_process(false)
	assert(scene.stage.visible and view.phase == "ready" and not scene.store.locked)

func advance(frames: int) -> void:
	for i in frames:
		view._process(1.0 / 60)
		scene.stage._process(1.0 / 60)

func button(caption: String) -> Button:
	for item in scene.page.find_children("*", "Button", true, false):
		if item.text == caption:
			return item
	return null

func card(id: String) -> Button:
	var cards: Array = scene.page.find_children("*", "Button", true, false).filter(func(item): return item is Card)
	for i in cards.size():
		if scene.combat.model_for(scene.combat.hand[i]).id == id:
			return cards[i]
	return null

# Le rectangle local tourne avec la carte. Vérifier son emprise réelle et
# viser son centre transformé, y compris après un agrandissement au survol.
func control_bounds(item: Control) -> Rect2:
	return item.get_global_transform() * Rect2(Vector2.ZERO,item.size)

func control_center(item: Control) -> Vector2:
	return item.get_global_transform() * (item.size * 0.5)

var settled_fan_id := 0

func settled_hand() -> void:
	var fan := scene.page.find_child("HandFan",true,false) as Control
	if fan and fan.is_visible_in_tree() and fan.get_instance_id() != settled_fan_id:
		settled_fan_id = fan.get_instance_id()
		await create_timer(0.32).timeout
		# Les images historiques sont prises au repos. Les nouveaux tests
		# mesurent aussi le mouvement et les clics pendant la pioche.
		var limit := create_timer(2.0)
		while is_instance_valid(fan) and fan.find_child("Flight_*",false,false):
			assert(limit.time_left > 0.0,"Trajet de carte inachevé")
			await process_frame

func point(item: Control, click := false) -> bool:
	var position := control_center(item)
	var motion := InputEventMouseMotion.new()
	motion.position = position
	root.push_input(motion, true)
	if root.gui_get_hovered_control() != item:
		printerr("Survol incorrect ", position, " ", root.gui_get_hovered_control(), " attendu ", item)
		return false
	if click:
		for down in [true, false]:
			var event := InputEventMouseButton.new()
			event.position = position
			event.button_index = MOUSE_BUTTON_LEFT
			event.pressed = down
			root.push_input(event, true)
	return true

# Les suites en fenêtre injectent leurs gestes dans le Viewport. Un mouvement
# de la souris du bureau ne doit pas changer une cible entre deux images.
func isolate_pointer() -> void:
	if windowed and "--test-profile" in OS.get_cmdline_user_args() and not root.mouse_passthrough:
		root.mouse_passthrough = true
		DisplayServer.window_set_input_event_callback(Callable())

# Chaque exemplaire possède son propre cercle, même pour deux sorts identiques.
func point_spell(id: int, click := false) -> bool:
	var ring := scene.page.find_child("CastingRing",true,false) as Control
	assert(ring and ring.is_visible_in_tree())
	var glyph := ring.find_child("CastGlyph_%d" % id,true,false) as Control
	assert(glyph and glyph.is_visible_in_tree(),str(id))
	var at := control_center(glyph)
	var slot: Vector2 = ring.call("slot_center",id)
	assert(at.distance_to(slot) < 1 and ring.call("spell_at",at) == id,str(id,slot,at))
	if click:
		assert(scene.combat.casting.choice.get("kind") == "accelerate" and ring.get("targeting"))
		assert(button("Annuler le choix"))
		for spell in scene.combat.casting.entries:
			var old := "%s n°%d" % [scene.combat.model_for(spell.instance_id).name,spell.instance_id]
			assert(not button(old),old)
	return point(glyph,click)

func casting_list_fits(list: Control) -> bool:
	var ring := list.find_parent("CastingRing") as Control
	if not ring or not ring.is_visible_in_tree(): return false
	var top := control_bounds(ring).end.y
	var area := control_bounds(list)
	if not Rect2(10,top,414,466-top).encloses(area): return false
	var reserved: Array = scene.page.find_children("Intent_*","Control",true,false)
	for key in ["HeroVitals","DuelVitals","CastingRing"]:
		var item := scene.page.find_child(key,true,false) as Control
		if item: reserved.append(item)
	for item in reserved:
		if item.is_visible_in_tree() and area.intersects(control_bounds(item)): return false
	for zone in scene.aim.zones.values():
		if area.intersects(zone): return false
	return true

func layout() -> void:
	await settled_hand()
	for i in 5:
		await process_frame
	for node in scene.page.find_children("*", "Control", true, false):
		if node is Button or node is Label or node is ProgressBar:
			var rect := control_bounds(node)
			var in_stage := rect.end.y > 148 and rect.position.y < 437
			var vitals := node.find_parent("HeroVitals") as Control
			if not vitals: vitals = node.find_parent("DuelVitals") as Control
			if vitals:
				var panel := control_bounds(vitals)
				# Le panneau du joueur suit la hauteur du peuple. Le Guetteur
				# conserve son emplacement, y compris avec ses statuts.
				var bottom := 267 if vitals.name == "HeroVitals" else 206
				in_stage = not Rect2(-1,89,1282,bottom-89).encloses(panel) or not panel.grow(1).encloses(rect)
			elif node.find_parent("CastingList"):
				var spell_list := node.find_parent("CastingList") as Control
				if not spell_list.is_visible_in_tree(): continue
				var panel := control_bounds(spell_list)
				in_stage = not casting_list_fits(spell_list) or not panel.grow(1).encloses(rect)
			elif node.find_parent("DiscardSocket"):
				# Le socle occupe volontairement le centre de la scène.
				in_stage = node.is_visible_in_tree() and not Rect2(0,0,1280,720).encloses(rect)
			elif node.find_parent("LeftPiles"):
				in_stage = not Rect2(9,-1,126,722).encloses(rect)
			elif node.find_parent("RightPiles"):
				in_stage = not Rect2(1145,-1,126,722).encloses(rect)
			elif node.find_parent("Intent_watcher"):
				in_stage = not control_bounds(node.find_parent("Intent_watcher")).grow(1).encloses(rect)
			if not Rect2(-1,-1,1282,722).encloses(rect) or in_stage:
				layout_failed = true
				push_error("Contrôle hors zone " + str(rect))

func capture(key: String) -> void:
	await layout()
	if windowed:
		await RenderingServer.frame_post_draw
		var picture := root.get_texture().get_image()
		assert(picture.get_size() == root.size)
		assert(picture.save_png(folder.path_join("%s-%d.png" % [key, root.size.x])) == OK)

func check_starters(size: Vector2i) -> void:
	for n in [3, 5, 10, 11, 16, 90]:
		start(n, "starter_%d_%d" % [n, size.x], false, false, true)
		var fight: Store.Chronicle.Combat = scene.combat
		var race: String = scene.hero.race_id
		assert(fight.catalog.version == 2 and fight.hand.size() == 6 and 9 in fight.hand)
		var opening := fight.snapshot()
		var model := fight.model_for(9)
		var key := "depart_%s_%d" % [race, n]
		await capture(key)
		for item in scene.page.find_children("*", "Button", true, false):
			if item is Card:
				assert(point(item))
				for line in item.find_children("*", "Label", true, false):
					assert(control_bounds(item).grow(1).encloses(control_bounds(line)), line.text)
		assert(fight.snapshot() == opening)
		assert(model.hint in card(model.id).tooltip_text)
		if n == 3:
			assert(fight.preview(9).damage == 13)
			assert(point(card("warrior.guard"), true))
			assert(fight.preview(9).damage == 9)
			await layout()
		var plan := fight.preview(9)
		assert(point(card(model.id), true))
		assert(view.phase == ("strike" if plan.attack else "guard"))
		assert(fight.enemy_hp == 38 - (plan.critical_damage if n == 90 else plan.damage))
		assert(fight.hand.size() == (6 if n in [16,90] else (4 if n == 3 else 5)))
		assert(view.critical_pop == (n == 90))
		if n in [5,11]:
			assert(fight.intention() == 4)
		advance(25)
		await capture(key + "_effet")
		var after := fight.snapshot()
		scene.show_classes()
		scene.book = scene.store.load_profile()
		scene.resume_combat()
		assert(scene.combat.snapshot() == after and scene.combat.deck == fight.deck)
		scene.replay()
		assert(scene.combat.snapshot() == opening)
	print("OK / ", size, " — départs 2b.4, six cartes, clics, critique, reprise et revanche")

func check_modifiers(size: Vector2i) -> void:
	start(5, "modifiers_%d" % size.x, false, false, false, true)
	var f: Store.Chronicle.Combat = scene.combat
	assert(f.hand == [5,7,1,0,4,6] and f.preview(1).critical.chance == 34)
	await capture("modificateurs")
	assert(point(card("neutral.luck"), true))
	assert(f.preview(1).critical.chance == 48)
	await layout()
	assert(point(card("neutral.luck"), true))
	assert(f.preview(1).critical.chance == 62)
	await layout()
	assert(point(button("Vol FOR"), true))
	assert(f.intention() == 9 and f.preview(0).damage == 7)
	await layout()
	assert(point(button("FOR ↔ INT"), true))
	assert(f.stats().strength == 5 and f.stats().intelligence == 11)
	await capture("echange")
	var saved := f.snapshot()
	scene.show_classes()
	scene.book = scene.store.load_profile()
	scene.resume_combat()
	f = scene.combat
	assert(f.snapshot() == saved)
	await layout()
	assert(point(button("Restituer"), true))
	assert(f.intention() == 5 and f.preview(0).damage == 9)
	await layout()
	assert(point(button("Vol VIT"), true))
	assert(f.max_hp() == 52 and f.hp == 52)
	await layout()
	assert(point(button("Restituer"), true))
	assert(f.max_hp() == 58 and f.hp == 52)
	await layout()
	assert(point(card("neutral.vitality"), true))
	assert(f.incoming_damage() == 0 and f.modifiers.temporary_hp() == 6)
	await capture("reserve")
	var badges := 0
	for label in scene.page.find_children("*", "Label", true, false):
		if label.text == "CHC 16":
			assert(point(label) and label.tooltip_text.count("Faveur du destin") == 2)
			badges += 1
		if label.text.begins_with("VIT "):
			assert(point(label) and "6 PV temp." in label.tooltip_text)
			badges += 1
	assert(badges == 2)
	assert(point(button("Sacrifice"), true))
	assert(f.hp == 49 and f.modifiers.temporary_hp() == 6)
	await layout()
	assert(point(button("Terminer le tour"), true))
	assert(f.modifiers.temporary_hp() == 1 and f.hp == 49)
	await layout()
	assert(point(card("test.growth"), true))
	assert(f.stats().strength == 16)
	await capture("progressif")
	scene.replay()
	assert(scene.combat.stats().strength == 15 and scene.combat.stats().luck == 12)
	assert(scene.combat.modifiers.temporary_hp() == 0 and scene.combat.effects.pacts.is_empty())
	print("OK / ", size, " — modificateurs, vol, restitution, échange, Pactes et réserve")

func check() -> void:
	folder = "user://tests/visuals_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	print(ProjectSettings.globalize_path(folder))
	var races := {2:"human", 1:"elf", 6:"dwarf", 7:"orc", 4:"goblin"}
	for n in races:
		start(n, races[n])
		assert(view.RACES[view.race] == races[n])
		var before: Dictionary = scene.combat.snapshot()
		advance(20)
		assert(view.time > 0 and scene.combat.snapshot() == before)
		await capture(races[n])
		if n == 6:
			card("guard").pressed.emit()
			card("guard").pressed.emit()
			scene.end_turn()
			assert(view.phase == "enemy" and scene.stage.pending == "guard")
			advance(70)
			assert(view.phase == "guard" and view.shield == 4)
			await capture("forteresse")
		scene.show_classes()
		assert(not scene.stage.visible and not view.is_processing())
	for size in SIZES:
		if windowed:
			root.size = size
		await check_modifiers(size)
		await check_starters(size)
		start(1, "guard_%d" % size.x)
		await layout()
		assert(point(card("guard"), true))
		assert(view.phase == "guard" and view.shield == 7)
		var saved: Dictionary = scene.combat.snapshot()
		scene.show_classes()
		scene.book = scene.store.load_profile()
		scene.resume_combat()
		view.set_process(false)
		assert(view == scene.stage.view and view.held and view.phase == "ready" and view.shield == 7)
		assert(saved == scene.combat.snapshot())
		await capture("garde")
		assert(point(button("Terminer le tour"), true))
		assert(view.phase == "enemy" and view.held and view.damage == 0)
		advance(36)
		assert(view.hit)
		await capture("blocage")
		scene.replay()
		view.set_process(false)
		scene.end_turn()
		assert(view.phase == "enemy" and view.damage == 6)
		advance(37)
		await capture("blessure")
		scene.replay()
		view.set_process(false)
		for i in 3:
			card("bash").pressed.emit()
		assert(view.phase == "strike" and not view.critical_pop and scene.combat.enemy_hp == 11)
		advance(26)
		await capture("frappe")
		scene.end_turn()
		card("guard").pressed.emit()
		card("counter").pressed.emit()
		assert(view.phase == "strike" and scene.stage.pending == "won")
		advance(61)
		assert(view.phase == "won")
		advance(44)
		await capture("victoire")
		scene.replay()
		view.set_process(false)
		while scene.combat.hp > 0:
			scene.end_turn()
		assert(view.phase == "enemy" and scene.stage.pending == "lost")
		advance(104)
		assert(view.phase == "lost")
		await capture("defaite")
		scene.replay()
		view.set_process(false)
		while scene.combat.hp > 0:
			scene.end_turn()
		scene.replay()
		assert(view.phase == "ready" and scene.stage.pending.is_empty())
		scene.end_turn()
		scene.show_classes()
		assert(not view.is_processing() and scene.stage.pending.is_empty())
		start(4, "status_%d" % size.x, true)
		for id in [2,3,4,0]:
			scene.play_card(id)
		advance(54)
		await capture("statuts")
		var count := 0
		var shields := 0
		for label in scene.page.find_children("*", "Label", true, false):
			if label.tooltip_text != "":
				assert(point(label))
				if label.name == "Block":
					var value: int = scene.combat.block if label.find_parent("HeroVitals") else scene.combat.enemy_block
					assert(label.text == str(value) and label.tooltip_text.begins_with("Blocage · %d " % value))
					shields += 1
				else:
					count += 1
		assert(shields == 1 + int(scene.combat.enemy_block > 0))
		assert(count == 4 and scene.combat.intention() == 3 and scene.combat.preview(1).damage == 12)
		scene.play_card(1)
		scene.end_turn()
		assert(scene.combat.enemy_hp == 5 and view.damage == 3)
		scene.end_turn()
		assert(view.phase == "won" and scene.stage.pending.is_empty() and scene.combat.last_enemy_hit.is_empty())
		assert(scene.store.load_profile().profile.duel_wins == 1)
		start(4, "powers_%d" % size.x, false, true)
		await capture("pouvoirs")
		assert(scene.combat.preview(2).critical.chance == 20)
		assert(scene.combat.preview(2).damage == 8 and scene.combat.preview(2).critical_damage == 16)
		assert(point(card("test.breach"), true))
		assert(scene.combat.preview(2).damage == 16 and scene.combat.preview(2).critical_damage == 33)
		for id in [3,9,0,10]:
			scene.play_card(id)
		scene.end_turn()
		assert(view.phase == "enemy" and view.damage == 0 and scene.stage.pending == "guard")
		advance(74)
		assert(view.phase == "guard" and view.shield == 6)
		scene.play_card(1)
		assert(scene.combat.preview(7).reason == "Pacte déjà actif")
		assert(scene.combat.effects.pacts.size() == 4 and scene.combat.exhausted.size() == 5)
		assert(scene.combat.preview(11).critical.chance == 100 and scene.combat.preview(11).critical_damage == 24)
		await capture("pactes")
		assert(card("test.veteran").disabled)
		var pacts := 0
		for label in scene.page.find_children("*", "Label", true, false):
			if "Sources" in label.tooltip_text:
				assert(point(label))
				pacts += 1
		assert(pacts == 3)
		assert(point(button("Épuisées · 5"), true))
		await process_frame
		var pile = scene.get_node("DeckView")
		var names: Array = pile.inventory.piles.exhausted.map(func(r): return r.name)
		assert(pile.visible and pile.pile == "exhausted" and pile.grid.get_child_count() == 5)
		assert("Pacte du rempart" in names and "Dernier effort" in names)
		pile.close()
		await layout()
		assert(point(card("test.perfect"), true))
		assert(view.phase == "strike" and view.critical_pop and view.pop == "−24 !")
		assert(scene.stage.pending == "guard" and view.shield == 10)
		advance(27)
		await capture("critique")
		advance(26)
		assert(view.phase == "guard" and view.shield == 10)
		await capture("predateur")
		print("OK / ", size, " — survol, clics, garde, reprise, impacts, issues, poison")
		if not windowed:
			break
	start(1, "legacy")
	var original := FileAccess.get_file_as_string("res://tests/fixtures/v1_1.json")
	preload("res://tests/save_checks.gd")._write(scene.store.path, original)
	scene.show_classes()
	scene.book = scene.store.load_profile()
	scene.resume_combat()
	assert(view.race == 0 and scene.hero.race_id.is_empty() and not scene.book.history[0].has("race_id"))
	assert(scene.page.find_children("*", "Label", true, false).any(func(l): return "Race inconnue" in l.text))
	if layout_failed:
		quit(1)
		return
	print("OK / décor, cinq races, profil historique, interruption et revanche")
	quit()
