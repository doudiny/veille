extends "res://tests/map_visuals.gd"

const Browser = preload("res://src/deck_view.gd")
const Mage = preload("res://tests/mage_checks.gd")

func browse(count: int, tab := "deck", capture_key := "") -> void:
	await layout()
	var before: Dictionary = scene.book.document().duplicate(true)
	var screen: Control = scene.page.get_child(0)
	var state: Dictionary = scene.combat.snapshot().duplicate(true) if scene.stage.visible else {}
	var shortcut := button("Deck · %d " % count)
	assert(shortcut and point(shortcut,true))
	await layout()
	var panel: Browser = scene.get_node("DeckView")
	assert(panel.inventory.piles.deck.size()==count)
	if scene.stage.visible and scene.combat.formation.phase:
		var wait_left: float = scene.actor_wait
		for frame in 72: await process_frame
		assert(scene.actor_wait == wait_left and scene.combat.snapshot()==state)
	if tab != "deck":
		assert(point(panel.tabs[tab],true))
		await layout()
	assert(panel.pile==tab)
	if not capture_key.is_empty(): await capture(capture_key)
	if panel.grid.get_child_count() > 1:
		assert(point(panel.grid.get_child(1),true))
		assert(panel.selected == panel.grid.get_child(1))
		panel.search.text = "introuvable"
		panel.search.text_changed.emit(panel.search.text)
		assert(panel.grid.get_child_count()==0)
		panel.search.clear()
		panel.search.text_changed.emit("")
		await layout()
		assert(point(panel.direction,true))
		await layout()
		if panel.filter.item_count > 1:
			panel.filter.select(1)
			panel.filter.item_selected.emit(1)
			assert(panel.grid.get_child_count()>0)
			panel.filter.select(0)
			panel.filter.item_selected.emit(0)
			await layout()
		panel.scroll.scroll_vertical = 99999
		await layout()
		if count > 20: assert(panel.scroll.scroll_vertical > 0)
	var escape := InputEventKey.new()
	escape.keycode = KEY_ESCAPE
	escape.pressed = true
	root.push_input(escape,true)
	await layout()
	assert(not scene.has_node("DeckView") and screen==scene.page.get_child(0))
	assert(before == scene.book.document())
	if not state.is_empty(): assert(state==scene.combat.snapshot())

func travel(id: String) -> void:
	var board: Board = scene.page.get_child(0)
	var before: Dictionary = scene.book.document().duplicate(true)
	assert(point(board.chart.targets[id]))
	await browse(10)
	assert(scene.book.document() == before and take_exit(id))

func check() -> void:
	folder = "user://tests/deck_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	print(ProjectSettings.globalize_path(folder))
	for size in SIZES:
		if windowed: root.size = size
		await open_map(0)
		await travel("1a")
		await browse(10)
		await click(scene.journey.visit.options[0].label)
		await layout()
		await travel("2a")
		await browse(10,"deck","puits")
		await open_map(2)
		await travel("1c")
		await browse(10,"draw","pioche")
		await browse(10,"exhausted","vide")
		scene.end_turn()
		await browse(10)
		var j: Tests.J = scene.journey
		for i in 100:
			if j.state.mode != "combat": break
			assert(Tests.turn(j.fight))
			scene.after_action()
		assert(j.state.mode=="reward")
		var offer: Button = scene.page.get_child(0).get_node("Offer1")
		offer.grab_focus()
		assert("Rare" in offer.tooltip_text and "Rare" in offer.accessibility_name)
		await browse(10)
		assert(offer.has_focus())
		assert(point(scene.page.get_child(0).get_node("Offer0"),true))
		await browse(11,"deck","recompense")
		for i in 89: Tests.C.Instance.create(scene.book.active.deck,"warrior.sword")
		scene.show_journey()
		await browse(100)
		await open_map(1)
		await travel("1c")
		Mage.hand(scene.combat,[7,8,6])
		scene.play_card(7,scene.combat.living_targets().front())
		scene.play_card(8)
		assert(scene.combat.casting.choice.kind=="accelerate")
		await browse(10,"casting","sort")
		scene.cancel_choice()
		scene.end_turn()
		while scene.combat.formation.phase: await process_frame
		Mage.hand(scene.combat,[8,6])
		scene.combat.discard.clear()
		scene.play_card(8)
		assert(scene.combat.casting.choice.kind=="discard")
		await browse(10,"discard")
		start(4,"pacts_"+str(size.x),false,true)
		for id in [9,3,0]: scene.play_card(id)
		await browse(12,"pacts","pactes")
		print("OK / Consultation ",size," · aventure, décisions, piles, récompense et défilement")
		if not windowed: break
	quit()
