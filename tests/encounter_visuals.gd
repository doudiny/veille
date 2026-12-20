extends "res://tests/multi_visuals.gd"

func threshold(resume := false) -> void:
	await open_group("bearer",2,2,1,resume,"le_fardeau")
	if not resume:
		for i in 3:
			await use_card("warrior.sword",0)
	assert(scene.combat.enemy_hp == 24 and scene.combat.focus.ai.pending)
	assert(scene.page.find_children("*","Label",true,false).any(func(l): return l.text == "???"))
	await capture("seuil")
	scene.known_transformation = true
	scene.show_combat()
	await layout()
	assert(scene.page.find_children("*","Label",true,false).any(func(l): return l.text == "Enfin libre"))
	await capture("connu")

func transformed(resume := false) -> void:
	if resume:
		await open_group("bearer",2,2,1,true,"le_fardeau")
	else:
		assert(point(button("Terminer le tour"),true))
		while scene.combat.formation.phase:
			await process_frame
	assert(scene.combat.turn == 2 and scene.combat.focus.ai.phase == 2)
	assert(scene.combat.focus.ai.intent == "frenzy" and scene.combat.enemy_statuses.rage.value == 2)
	assert(scene.combat.metrics.damage_taken == 0 and scene.combat.focus.ai.released == 1)
	await capture("libre")

func check() -> void:
	folder = "user://tests/encounters_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	var args := OS.get_cmdline_user_args()
	for arg in args:
		if arg.begins_with("--restart-id="):
			var key := arg.trim_prefix("--restart-id=")
			assert(key.is_valid_int() and key.length() < 22)
			folder = "user://tests/encounters_restart_" + key
			if windowed:
				root.size = SIZES[0]
			if "--before" in args:
				await threshold()
			elif "--after" in args:
				await threshold(true)
				await transformed()
			else:
				await transformed(true)
				assert(point(button("Terminer le tour"),true))
				while scene.combat.formation.phase:
					await process_frame
				assert(scene.combat.metrics.damage_taken == 12)
			print("OK / Relance porteur ",args)
			quit()
			return
	print(ProjectSettings.globalize_path(folder))
	for size in SIZES:
		if windowed:
			root.size = size
		for hero in 3:
			var model: String = ["rogue.bounty","mage.projectile","warrior.sword"][hero]
			for drag in [false,true]:
				await open_group("group%d%s" % [hero,drag],[9,4,5][hero],hero,3,false,"derniere_procession")
				if drag:
					var origin := card(model).get_global_rect().get_center()
					press(origin,true)
					move(target(3))
					assert(scene.aim.dragging)
					press(target(3),false)
					await layout()
				else:
					if hero == 1:
						await capture("procession")
					await use_card(model,3)
				assert(scene.combat.formation.units[2].hp < 48 and scene.combat.metrics.cards_played == 1)
		await threshold()
		await transformed()
		print("OK / Rencontres ",size," · trois classes, clic, glissement, seuil et phase II")
		if not windowed: break
	quit()
