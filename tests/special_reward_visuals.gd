extends "res://tests/map_visuals.gd"

# Traverser une vraie offre sauvegardée avec la souris. Le test abrège les
# combats préparatoires dans une chronique privée puis reprend après victoire.
const Cases = preload("res://tests/special_reward_checks.gd")

func _initialize() -> void:
	if not OS.is_debug_build() or not windowed or "--test-profile" not in OS.get_cmdline_user_args():
		quit(1)
		return
	create_timer(135).timeout.connect(func(): quit(1))
	call_deferred("check")

func check() -> void:
	var base := "user://tests/butin_ui_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	print("Captures du butin · ",ProjectSettings.globalize_path(base))
	for size in SIZES:
		root.size = size
		folder = base.path_join("elite")
		if not await elite():
			quit(1)
			return
		folder = base.path_join("boss")
		if not await boss():
			quit(1)
			return
		print("OK / Butin en fenêtre 3a.5a · ",size," · élite, inventaire, boss et essai")
	scene.free()
	quit(0)

func open_reward(j: Tests.J) -> bool:
	assert(Cases.World.clear_fight(j) and j.state.mode == "reward")
	var disk := Store.new(folder.path_join("2_"+str(root.size.x)))
	assert(disk.save(j.book))
	await open_map(2,true,j.run.seed,6)
	await create_timer(.25).timeout
	assert(scene.page.has_node("SpecialReward"))
	assert(scene.journey.visit == j.visit)
	return true

func action_button(id: String) -> Button:
	return scene.page.get_node("SpecialReward").get_node(id) as Button

func press_action(id: String) -> bool:
	var item := action_button(id)
	assert(is_instance_valid(item) and item.is_visible_in_tree() and not item.disabled,id)
	assert(point(item,true),id)
	await layout()
	return true

func consult(before: Dictionary) -> bool:
	var board: Control = scene.page.get_node("SpecialReward")
	var controls := board.find_children("*","Button",true,false)
	var targets := []
	var deck: Button
	for item in controls:
		if not item.is_visible_in_tree(): continue
		if item.is_in_group("deck_shortcuts"): deck = item
		if item.disabled: continue
		var rect := control_bounds(item)
		for target in targets: assert(not rect.intersects(target),str(item.name," ",rect," ",target))
		targets.append(rect)
	assert(deck and point(deck,true))
	await layout()
	assert(scene.has_node("DeckView") and scene.book.document() == before)
	scene.get_node("DeckView").close()
	await layout()
	assert(await press_action("RewardJournal"))
	await click("Retour")
	await layout()
	assert(scene.page.has_node("SpecialReward") and not action_button("ConfirmReward").disabled)
	assert(scene.book.document() == before)
	return true

func elite() -> bool:
	var source := Cases.first_elite()
	assert(await open_reward(source))
	var j: Tests.J = scene.journey
	var wallet: int = j.state.gold
	assert(j.visit.loot.relic == "beggar_coin" and action_button("ConfirmReward").disabled)
	var before: Dictionary = scene.book.document().duplicate(true)
	await capture("choix")
	assert(await press_action("Offer0"))
	assert(action_button("ConfirmReward").disabled)
	assert(await press_action("LeaveRelic"))
	assert(not action_button("ConfirmReward").disabled)
	assert(await press_action("TakeRelic"))
	assert(await press_action("SkipCard"))
	assert(await consult(before))
	await create_timer(.25).timeout
	await capture("obole")
	assert(await press_action("ConfirmReward"))
	assert(j.state.mode == "map" and j.state.gold == wallet+4)
	assert(j.state.relics == ["beggar_coin"] and j.visit.reward.is_empty())
	assert(not j.claim_elite("",true))
	await open_map(2,true,j.run.seed,6)
	assert(scene.journey.state.gold == wallet+4 and scene.journey.state.relics == ["beggar_coin"])
	var inventory := scene.find_child("RelicInventoryButton",true,false) as Button
	assert(inventory and point(inventory,true))
	await layout()
	var collection := scene.get_node("RelicInventory") as Control
	assert(collection and collection.is_visible_in_tree())
	await capture("inventaire")
	var close := collection.find_child("Close",true,false) as Button
	assert(close and point(close,true))
	await layout()
	assert(not scene.has_node("RelicInventory"))
	return await pendulum_inventory(scene.journey.run.seed)

func pendulum_inventory(run_seed: int) -> bool:
	# Deuxième colonne pour voir également un débordement sur la gauche.
	# Ouvrir la vue avec une liste locale, sans accorder la relique au joueur.
	var before: Dictionary = scene.book.document().duplicate(true)
	var inventory = scene.Inventory.new()
	inventory.open(scene,["beggar_coin","belfry_pendulum"],scene.journey.state.gold)
	await layout()
	var icon: Control
	var detail: Label
	for node in inventory.find_children("*","Control",true,false):
		if node.get("relic_id") == "belfry_pendulum": icon = node
		if node is Label and node.text == Tests.J.Relics.effect("belfry_pendulum"): detail = node
	if not icon or not detail:
		print("ÉCHEC / Balancier introuvable · ",root.size," · graine ",run_seed)
		inventory.close()
		return false
	var scale_px := root.size.x / 1280.0
	var panel_x := roundi(control_bounds(icon.get_parent()).position.x * scale_px)
	var text_x := roundi(control_bounds(detail).position.x * scale_px)
	var bounds := control_bounds(icon)
	# L’arc peut sortir du Control. Mesurer l’encre sur le fond réel, avec
	# une bande supplémentaire de chaque côté et sans inclure les autres tuiles.
	await RenderingServer.frame_post_draw
	var shown := root.get_texture().get_image()
	var saved := shown.save_png(folder.path_join("balancier-%d.png" % root.size.x))
	icon.hide()
	await RenderingServer.frame_post_draw
	var hidden := root.get_texture().get_image()
	inventory.close()
	if saved != OK or shown.get_size() != root.size or hidden.get_size() != root.size or scene.book.document() != before:
		print("ÉCHEC / Capture ou profil du Balancier · ",root.size," · graine ",run_seed)
		return false
	var first := root.size.x
	var last := -1
	var pad := ceili(12 * scale_px)
	for y in range(floori(bounds.position.y*scale_px),ceili(bounds.end.y*scale_px)):
		for x in range(panel_x-pad,text_x+pad):
			if shown.get_pixel(x,y) != hidden.get_pixel(x,y):
				first = mini(first,x)
				last = maxi(last,x)
	var left := first-panel_x
	var gap := text_x-last-1
	var width := last-first+1
	var ok := width >= 50*scale_px and left >= 3*scale_px and gap >= 4*scale_px
	print("OK" if ok else "ÉCHEC"," / Balancier · graine ",run_seed," · ",root.size,
		" · dessin ",width," px · marge gauche ",left," px · marge au texte ",gap," px")
	return ok

func boss() -> bool:
	# Graine réelle avec les deux familles d’offres visibles simultanément.
	var index := -1
	var other := -1
	var source: Tests.J
	for n in range(1,41):
		var j := Cases.start(n,2)
		var pool := Tests.J.Rewards.new(Tests.C.Catalog.starting(j.run.hero.id),j.run.hero.id)
		var draw := pool.generate(n,1,Map.END,"boss",j.run.hero.stats.luck,[j.state.world.boss],[],true)
		index = draw.boss_offers.find_custom(func(item): return item.has("stat"))
		other = draw.boss_offers.find_custom(func(item): return item.has("relic"))
		if index >= 0 and other >= 0:
			source = Cases.before_boss(n,2)
			break
	assert(source and await open_reward(source))
	print("Offre mixte · graine ",source.run.seed," · ",source.visit.loot.boss_offers)
	assert(action_button("ConfirmReward").disabled)
	var before: Dictionary = scene.book.document().duplicate(true)
	for i in 3:
		assert(await press_action("BossOffer%d" % i))
		assert(not action_button("ConfirmReward").disabled and scene.book.document() == before)
	assert(await press_action("BossOffer%d" % other))
	await capture("relique")
	assert(await press_action("BossOffer%d" % index))
	assert(await consult(before))
	await create_timer(.25).timeout
	await capture("caracteristique")
	var offer: Dictionary = source.visit.loot.boss_offers[index]
	var expected: int = source.run.hero.stats[offer.stat]+offer.amount
	assert(await press_action("ConfirmReward"))
	assert(scene.book.active.is_empty() and scene.book.history.back().boss_choice == offer)
	var finished: Dictionary = scene.book.document().duplicate(true)
	var trial := scene.page.find_child("TrialButton",true,false) as Button
	assert(trial and point(trial,true))
	await layout()
	assert(scene.combat and not scene.journey and scene.combat.stats()[offer.stat] == expected)
	await capture("essai")
	var initial: Dictionary = scene.combat.snapshot()
	await click("Terminer le tour")
	await layout()
	assert(scene.combat.turn == 2 and scene.book.document() == finished)
	await click("Rejouer · même graine")
	await layout()
	assert(scene.combat.snapshot() == initial and scene.combat.stats()[offer.stat] == expected)
	assert(scene.book.document() == finished)
	var disk := Store.new(folder.path_join("2_"+str(root.size.x)))
	assert(disk.load_profile().document() == finished)
	return true
