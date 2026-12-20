extends "res://tests/duel_visuals.gd"

func open_rogue(n: int, resume := false) -> void:
	if is_instance_valid(scene):
		scene.free()
	scene = load("res://main.tscn").instantiate()
	scene.store = Store.new(folder.path_join("%d_%d" % [root.size.x,n]))
	scene.run_seed = n
	scene.sandbox = true
	root.add_child(scene)
	assert(not scene.store.locked)
	if resume:
		button("Reprendre le duel").pressed.emit()
	else:
		assert(scene.book.profile.started == 0)
		button("Choisir").pressed.emit()
		scene.page.find_children("*","Button",true,false)[1].pressed.emit()
		button("Entrer en combat").pressed.emit()
	view = scene.stage.view
	view.set_process(false)
	assert(scene.hero.id == "rogue" and view.rogue_actor.visible and view.rogue_actor.race == view.race and not view.show_mage)
	assert(scene.book.profile.started == 1 and scene.combat.deck.catalog_version == 4)

func label_with(part: String) -> Label:
	for item in scene.page.find_children("*","Label",true,false):
		if part in item.text:
			return item
	return null

func play(id: String) -> void:
	await layout()
	assert(point(card("rogue." + id),true))
	assert(not scene.store.locked)

func check() -> void:
	folder = "user://tests/rogue_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	var args := OS.get_cmdline_user_args()
	# Deux processus distincts peuvent partager exclusivement ce profil de test.
	for arg in args:
		if arg.begins_with("--restart-id="):
			var key := arg.trim_prefix("--restart-id=")
			assert(key.is_valid_int() and key.length() < 22)
			folder = "user://tests/rogue_restart_" + key
	print(ProjectSettings.globalize_path(folder))
	for size in SIZES:
		if windowed:
			root.size = size
		if "--resume-rogue" in args:
			open_rogue(9,true)
			assert(scene.combat.enemy_statuses.contract.value == 2 and scene.combat.gold == 40)
			assert(scene.combat.enemy_hp == 30 and scene.combat.energy == 2)
			await play("precise")
			assert(scene.combat.enemy_hp == 24)
			print("OK / Relance Godot, Contrat et tirage conservés")
			quit()
			return
		open_rogue(9)
		await capture("ouverture")
		for item in scene.page.find_children("*","Button",true,false):
			if item is Card:
				assert(point(item))
				for line in item.find_children("*","Label",true,false):
					assert(item.get_global_rect().grow(1).encloses(line.get_global_rect()))
		assert("Critique à 55 %" in card("rogue.precise").tooltip_text)
		assert("Contrat" in card("rogue.bounty").tooltip_text)
		await play("feint")
		await capture("feinte")
		assert(label_with("Feinte · +3") and scene.combat.preview(7).damage == 8)
		open_rogue(9,true)
		assert(scene.combat.effects.next_attack == 3)
		await play("bounty")
		advance(50)
		await capture("contrat")
		var badge := label_with("Contrat 2 t")
		assert(point(badge) and "négatif" in badge.tooltip_text)
		assert(scene.combat.enemy_hp == 30 and scene.combat.effects.next_attack == 0)
		if "--pause-rogue" in args:
			print("OK / Fermeture avec Contrat actif")
			quit()
			return
		for i in 2:
			await play("precise")
		assert(scene.combat.enemy_hp == 18)
		await layout()
		assert(point(button("Terminer le tour"),true))
		advance(80)
		await capture("dernier_tour")
		assert(label_with("Contrat 1 t"))
		await play("precise")
		advance(25)
		await capture("critique")
		assert(scene.combat.enemy_hp == 6)
		await play("precise")
		advance(100)
		await capture("victoire")
		assert(label_with("Bourse · 50 PO") and label_with("Primes reçues · +10 PO"))
		assert(button("Terminer le tour") == null and view.phase == "won")
		assert(point(button("Rejouer · même graine"),true))
		assert(scene.combat.gold == 40 and scene.book.history[0].gold == 50)
		await capture("revanche")
		for n in [8,10,15,70]:
			open_rogue(n)
			await capture(scene.hero.race_id)
			if n == 15:
				assert(label_with("Prévu · Marchand"))
			if n == 70:
				assert(label_with("Prime · 15 PO"))
		await play("bounty")
		scene.end_turn()
		scene.end_turn()
		assert(scene.combat.enemy_statuses.is_empty() and scene.combat.gold == 0)
		while scene.combat.hp > 0:
			scene.end_turn()
		advance(100)
		await capture("defaite")
		assert(view.phase == "lost" and not layout_failed)
		print("OK / Pilleur ",size," — cinq peuples, survols, clics, Feinte, prime, reprise, revanche et défaite")
		if not windowed:
			break
	quit(1 if layout_failed else 0)
