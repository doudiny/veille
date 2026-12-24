extends "res://tests/artifact_bar_visuals.gd"

const QA = preload("res://tests/incarnation_checks.gd")
const Arenas = preload("res://tests/arena_cases.gd")

# Détecter une sauvegarde superflue même lorsque les octets sont identiques.
class CountingStore:
	extends "res://src/profile_store.gd"
	var writes := 0

	func save(book: Chronicle) -> bool:
		writes += 1
		return super.save(book)

func check() -> void:
	# _initialize hérité exige une fenêtre, les assertions et --test-profile.
	isolate_pointer()
	var sizes := SIZES.duplicate()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--size="):
			sizes = sizes.filter(func(s): return arg == "--size=%dx%d" % [s.x,s.y])
	assert(not sizes.is_empty(),"Formats attendus : 1280x720, 1600x900 ou 1920x1080")
	folder = "user://tests/incarnation_ui_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	print("Captures Mon incarnation · ",ProjectSettings.globalize_path(folder))
	var human := 1
	while human < 100 and Tests.Rules.generate(human).classes[0].race_id != "human": human += 1
	assert(Tests.Rules.generate(human).classes[0].race_id == "human")
	var ritual := QA.Events.sample("offer",13,2)
	var fight := Arenas.finale("chapel")
	var offer := Samples.elite("wax")
	print("Graines · carte 2, Pilleur humain ",human,", événement ",ritual.run.seed,", combat ",fight.run.seed,", élite ",offer.run.seed)
	for size in sizes:
		root.size = size
		await process_frame
		for i in 3: assert(await map_sheet(i))
		assert(await resume_case("humain",Tests.start(human,0,9),false))
		assert(await tap("OpenIncarnation") and await inspect_sheet())
		await capture("pilleur_humain")
		assert(await tap("CloseIncarnation"))
		assert(await event_sheet(ritual))
		assert(await battle_sheet(fight))
		assert(await reward_sheet(offer))
		assert(root.size == size)
		print("OK / Mon incarnation 3a.8b.1 · ",size," · trois corps, carte, événement, visée, choix, reprise, souris et clavier")
	scene.free()
	quit(0)

func resume_case(key: String, j: Tests.J, reduced: bool) -> bool:
	assert(await open_profile(key,j.book))
	scene.stage.reduce_effects(reduced)
	assert(not visible_node("OpenIncarnation"))
	press_key(KEY_P)
	assert(not scene.has_node("IncarnationView"))
	await click("Reprendre l’aventure")
	await layout()
	assert(unchanged(j.book.document()))
	scene.store = CountingStore.new(scene.store.path.get_base_dir())
	return available()

func available() -> bool:
	var opener := scene.find_child("OpenIncarnation",true,false) as Button
	assert(opener and opener.is_visible_in_tree() and not opener.disabled)
	assert("Personnage" in opener.text and VIEW.encloses(control_bounds(opener)))
	assert(point(opener))
	return true

func stamp() -> Array:
	var path: String = scene.store.path
	assert(path.begins_with("user://tests/"))
	return [QA.state_of(scene.journey),scene.store.writes,FileAccess.get_file_as_bytes(path),
		FileAccess.get_file_as_bytes(path+".bak")]

func press_key(code: Key) -> void:
	for down in [true,false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.pressed = down
		if code == KEY_P and down: event.unicode = 112
		root.push_input(event,true)

# Cliquer au point de la scène couverte, sans chercher à atteindre son bouton
# par code. Le contrôle visible au-dessus doit intercepter tout le geste.
func pointer(at: Vector2, index := MOUSE_BUTTON_LEFT) -> void:
	var motion := InputEventMouseMotion.new()
	motion.position = at
	root.push_input(motion,true)
	for down in [true,false]:
		var event := InputEventMouseButton.new()
		event.position = at
		event.button_index = index
		event.pressed = down
		root.push_input(event,true)

func labels(node: Node) -> String:
	var result := PackedStringArray()
	for item in node.find_children("*","Control",true,false):
		if not item.is_visible_in_tree(): continue
		if item is Label or item is Button: result.append(item.text)
		elif item is RichTextLabel: result.append(item.get_parsed_text())
	return " ".join(result).replace("\n"," ")

# Une chaîne complète en mémoire peut être masquée par le panneau voisin.
# Contrôler la largeur réellement attribuée et chaque ligne après la mise en page.
func passive_fits(panel: Control, description: String) -> bool:
	var effect := panel.find_child("PassiveText",true,false) as Label
	assert(effect and effect.is_visible_in_tree() and effect.text == description)
	var rect := control_bounds(effect)
	var deck := control_bounds(panel.find_child("IncarnationDeck",true,false))
	var inventory_area := control_bounds(panel.find_child("IncarnationArtifacts",true,false))
	assert(rect.has_area() and rect.position.x >= deck.position.x and rect.end.x <= inventory_area.end.x,str(description,rect))
	assert(rect.end.y <= minf(deck.position.y,inventory_area.position.y),str(description,rect))
	var font := effect.get_theme_font("font")
	var width := font.get_string_size(description,HORIZONTAL_ALIGNMENT_LEFT,-1,effect.get_theme_font_size("font_size")).x
	var lines := effect.get_line_count()
	assert(lines > 0 and lines == effect.get_visible_line_count(),str(description,lines,rect))
	if width > effect.size.x: assert(lines >= 2,str(description,width,rect))
	return true

func inspect_sheet() -> bool:
	var panel := scene.get_node("IncarnationView") as Control
	assert(panel.is_visible_in_tree() and panel.get("selected") == "strength")
	assert(root.gui_get_focus_owner() == panel.find_child("Stat_strength",true,false))
	var expected := QA.read(scene.journey)
	assert(passive_fits(panel,expected.passive_text))
	var text := labels(panel)
	for word in [expected.race_name,expected["class_name"],expected.passive_name,expected.passive_text]:
		assert(word in text,word)
	for word in ["PV","PO",str(expected.max_hp),str(expected.hp),str(expected.gold)]: assert(word in text,word)
	var bounds := []
	for key in Tests.Rules.STAT_KEYS:
		var tile := panel.find_child("Stat_"+key,true,false) as BaseButton
		assert(tile and tile.is_visible_in_tree() and not tile.disabled)
		var area := control_bounds(tile)
		assert(VIEW.encloses(area) and area.has_area())
		for previous in bounds: assert(not area.intersects(previous),key)
		bounds.append(area)
		var value := labels(tile)
		assert(expected.stats[key].label in value and str(expected.stats[key].value) in value,value)
	assert(visible_node("StatDetail") and visible_node("PendingEffects"))
	if expected.pending.is_empty(): assert("Aucun effet en attente" in text)
	var portrait = panel.find_child("IncarnationPortrait",true,false)
	assert(portrait and portrait.is_visible_in_tree() and portrait.phase == "ready")
	assert(portrait.motion != scene.stage.impacts.reduced)
	var before: float = portrait.time
	await create_timer(.15).timeout
	assert(portrait.time > before if portrait.motion else portrait.time == before)
	return true

func subviews(key: String) -> bool:
	var panel = scene.get_node("IncarnationView")
	var selected: String = panel.selected
	assert(await tap("IncarnationDeck"))
	var deck = scene.get_node("DeckView")
	assert(deck.is_visible_in_tree() and deck.pile == "deck")
	var cards: Array = scene.book.active.deck.instances.filter(func(item): return not item.get("temporary",false))
	assert(deck.inventory.piles.deck.size() == cards.size())
	assert(point(deck.search,true))
	press_key(KEY_P)
	await layout()
	assert(scene.has_node("DeckView") and deck.search.text == "p")
	await capture(key+"_deck")
	press_key(KEY_ESCAPE)
	await layout()
	assert(not scene.has_node("DeckView") and panel.is_visible_in_tree() and panel.selected == selected)
	assert(root.gui_get_focus_owner() == panel.find_child("IncarnationDeck",true,false))
	assert(await tap("IncarnationArtifacts"))
	assert(await inventory(scene.artifacts.owned(scene),key+"_artefacts"))
	assert(panel.is_visible_in_tree() and panel.selected == selected)
	return root.gui_get_focus_owner() == panel.find_child("IncarnationArtifacts",true,false)

func map_sheet(hero: int) -> bool:
	var j := Tests.start(2,hero,9)
	var key: String = "carte_"+j.run.hero.id
	assert(await resume_case(key,j,hero == 1))
	var board: Board = scene.page.get_child(0)
	assert(not visible_node("ArtifactBar") and board.chart.zoom)
	pointer(Vector2(380,272),MOUSE_BUTTON_WHEEL_UP)
	await layout()
	var offset: float = board.chart.camera.offset
	var origin: Button = board.chart.targets["1c"]
	assert(offset > 0 and origin.is_visible_in_tree() and point(origin))
	origin.grab_focus()
	var before := stamp()
	press_key(KEY_P)
	await layout()
	assert(await inspect_sheet() and not visible_node("ArtifactBar"))
	pointer(control_center(origin))
	pointer(Vector2(380,272),MOUSE_BUTTON_WHEEL_UP)
	press_key(KEY_PAGEUP)
	assert(board.chart.camera.offset == offset)
	assert(await tap("Stat_strength"))
	for code in [KEY_RIGHT,KEY_DOWN,KEY_DOWN]:
		press_key(code)
		await layout()
	assert(scene.get_node("IncarnationView").selected == "charisma")
	assert(root.gui_get_focus_owner().name == "Stat_charisma")
	await capture(key)
	if hero == 2: assert(await subviews(key))
	press_key(KEY_ESCAPE)
	await layout()
	assert(not scene.has_node("IncarnationView") and origin.has_focus())
	assert(board == scene.page.get_child(0) and board.chart.camera.offset == offset and board.chart.zoom)
	assert(not visible_node("ArtifactBar") and before == stamp())
	return take_exit("1c")

func event_sheet(j: Tests.J) -> bool:
	assert(await resume_case("scene",j,false))
	var choice := scene.find_child("Event_offer",true,false) as Button
	assert(point(choice))
	choice.grab_focus()
	var before := stamp()
	press_key(KEY_P)
	await layout()
	assert(await inspect_sheet())
	pointer(control_center(choice))
	assert(await tap("Stat_charisma"))
	assert(scene.get_node("IncarnationView").selected == "charisma")
	assert("Fil d’argent" in labels(scene.get_node("IncarnationView")))
	await capture("dialogue")
	press_key(KEY_P)
	await layout()
	assert(choice.has_focus() and not scene.has_node("IncarnationView") and stamp() == before)
	assert(point(choice,true))
	return scene.journey.state.gold == j.state.gold-10 and scene.journey.visit.success

func battle_sheet(j: Tests.J) -> bool:
	assert(await resume_case("combat",j,false))
	await click("Terminer le tour")
	var f: Tests.C = scene.combat
	assert(f.formation.phase)
	press_key(KEY_P)
	assert(not scene.has_node("IncarnationView"))
	for frame in 540:
		if not f.formation.phase: break
		await process_frame
	await layout()
	assert(f.turn == 2 and f.living_targets().size() == 4 and available())
	var selected := -1
	for card_id in f.hand:
		if f.model_for(card_id).target == "single_enemy" and not scene.aim.buttons[card_id].disabled:
			selected = card_id
			break
	assert(selected >= 0 and point(scene.aim.buttons[selected],true) and scene.aim.selected == selected)
	var before := stamp()
	var area: Rect2 = scene.aim.zones.foe_1
	assert(await tap("OpenIncarnation") and await inspect_sheet())
	pointer(area.get_center())
	assert(await tap("Stat_vitality"))
	await capture("combat")
	press_key(KEY_ESCAPE)
	await layout()
	assert(not scene.has_node("IncarnationView") and scene.aim.selected == selected and stamp() == before)
	pointer(area.get_center())
	return scene.aim.selected == -1 and selected not in f.hand and scene.book.document() != before[0][0]

func reward_sheet(j: Tests.J) -> bool:
	assert(await resume_case("offre",j,true))
	assert(await tap("TakeRelic") and await tap("Offer0"))
	var offer = scene.page.get_node("SpecialReward")
	assert(offer.chosen_card == 0 and offer.chosen_relic == 1 and not offer.confirm.disabled)
	var before := stamp()
	assert(await tap("OpenIncarnation") and await inspect_sheet())
	pointer(control_center(offer.confirm))
	assert(await subviews("offre"))
	await capture("offre")
	assert(await tap("CloseIncarnation") and not scene.has_node("IncarnationView"))
	assert(offer.chosen_card == 0 and offer.chosen_relic == 1 and stamp() == before)
	assert(await tap("ConfirmReward"))
	assert(scene.journey.state.mode == "map" and scene.journey.state.relics.count("wax") == 1)
	assert(scene.journey.visit.reward == j.visit.offers.front() and not scene.journey.claim_elite("",true))
	var paid: Dictionary = scene.book.document().duplicate(true)
	assert(await open_profile("offre"))
	await click("Reprendre l’aventure")
	await layout()
	return unchanged(paid) and not visible_node("ArtifactBar")
