extends "res://tests/map_visuals.gd"

func check() -> void:
	folder = "user://tests/rewards_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	print(ProjectSettings.globalize_path(folder))
	for size in SIZES:
		if windowed: root.size = size
		for hero in 3:
			await open_map(hero)
			var board: Board = scene.page.get_child(0)
			assert(point(board.chart.targets["1c"],true))
			await click("Confirmer le déplacement")
			var j: Tests.J = scene.journey
			assert(Tests.finish_room(j))
			scene.save_progress()
			await layout()
			var frozen: Dictionary = j.visit.duplicate(true)
			var wallet: int = j.state.gold
			assert(frozen.loot.paid and frozen.loot.gold==14)
			assert(not frozen.loot.fragment)
			await open_map(hero,true)
			j = scene.journey
			assert(j.visit==frozen and j.state.gold==wallet)
			await capture("offre%d" % hero)
			assert(not button("Relancer"))
			for i in 3:
				var card_button: Button = scene.page.get_child(0).get_node("Offer"+str(i))
				assert(point(card_button) and Tests.J.Rewards.LABELS[frozen.loot.slots[i].rank] in card_button.tooltip_text)
			await click("Passer")
			await layout()
			assert(j.state.gold==wallet and j.state.mode=="map" and j.visit.reward=="")
			await open_map(hero,true)
			j = scene.journey
			assert(j.state.gold==wallet and j.book.active.deck.instances.size()==10)
			assert(j.visit.loot==frozen.loot and not j.reward(frozen.offers.front()))
			print("OK / Offre ",size," classe ",hero," · ",frozen.offers," · ",wallet," PO · ",frozen.loot.get("source","sans fragment"))
		if not windowed: break
	quit()
