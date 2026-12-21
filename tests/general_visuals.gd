extends "res://tests/deck_visuals.gd"

func check() -> void:
	folder = "user://tests/general_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	print(ProjectSettings.globalize_path(folder))
	for size in SIZES:
		if windowed: root.size = size
		await open_map(2,false,84)
		await travel("1c")
		var j: Tests.J = scene.journey
		assert(Tests.finish_room(j))
		scene.save_progress()
		await layout()
		var offer: Button = scene.page.get_child(0).get_node("Offer1")
		assert(j.visit.offers[1]=="warrior.l01" and "Légendaire" in offer.tooltip_text)
		await capture("cloche")
		await browse(10)
		assert(point(offer,true))
		await layout()
		await click("Deck · 11 ")
		await layout()
		var panel: Browser = scene.get_node("DeckView")
		panel.search.text = "assiégée"
		panel.search.text_changed.emit(panel.search.text)
		await layout()
		assert(panel.grid.get_child_count()==1 and "absorbés" in panel.body.text)
		await capture("detail")
		panel.close()
		await layout()
		var board: Board = scene.page.get_child(0)
		assert(point(board.chart.targets["2b"],true))
		await click("Confirmer le déplacement")
		var f := j.fight
		assert(f and f.deck.instances[10].card_id=="warrior.l01")
		if 10 not in f.hand:
			scene.end_turn()
			while f.formation.phase: await process_frame
		assert(10 in f.hand)
		await layout()
		assert(point(card("warrior.l01"),true))
		await capture("riposte")
		assert(f.block==15 and f.effects.reactions.size()==1)
		await browse(11,"discard","defausse")
		# Isoler la mise en page d'une grande main après les contrôles du parcours.
		f._draw(9-f.hand.size())
		assert(f.hand.size()==9)
		scene.show_journey()
		await capture("main")
		print("OK / Légendaire ",size," · offre, recherche, détail, jeu, prévision et défausse")
		if not windowed: break
	quit()
