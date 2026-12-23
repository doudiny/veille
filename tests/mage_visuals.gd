extends "res://tests/duel_visuals.gd"

func open_mage(n: int) -> void:
	if is_instance_valid(scene):
		scene.free()
	scene = load("res://main.tscn").instantiate()
	scene.store = Store.new(folder.path_join("%d_%d" % [root.size.x, n]))
	scene.run_seed = n
	root.add_child(scene)
	scene.show_artifacts(scene.options.classes[1])
	scene.confirm(scene.options.artifacts[1])
	button("Entrer en combat").pressed.emit()
	view = scene.stage.view
	view.set_process(false)
	assert(view.show_mage and view.mage_actor.visible and view.RACES[view.race] == scene.hero.race_id)

func reopen() -> void:
	var state: Dictionary = scene.combat.snapshot()
	scene.show_classes()
	scene.book = scene.store.load_profile()
	scene.resume_combat()
	view.set_process(false)
	assert(not scene.store.locked and scene.combat.snapshot() == state and view.show_mage)

func check() -> void:
	isolate_pointer()
	folder = "user://tests/mage_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	print(ProjectSettings.globalize_path(folder))
	for size in SIZES:
		if windowed:
			root.size = size
		open_mage(16)
		assert(scene.combat.hand.size() == 8)
		await capture("humain")
		for item in scene.page.find_children("*", "Button", true, false):
			if item is Card:
				assert(point(item))
				for line in item.find_children("*", "Label", true, false):
					assert(control_bounds(item).grow(1).encloses(control_bounds(line)), line.text)
		assert(point(card("mage.focus"), true))
		reopen()
		assert(scene.combat.casting.choice.kind == "discard")
		await capture("defausse")
		var drawn: int = scene.combat.hand.back()
		var confirm := button("Confirmer la défausse")
		assert(confirm and confirm.disabled)
		var frozen: Dictionary = scene.combat.snapshot().duplicate(true)
		assert(point(scene.fan._buttons[drawn],true))
		await create_timer(.35).timeout
		assert(scene.spells.selected == drawn and scene.combat.snapshot() == frozen)
		confirm = button("Confirmer la défausse")
		assert(confirm and not confirm.disabled and point(confirm,true))
		assert(scene.combat.discard.back() == drawn and scene.combat.hand.size() == 7)
		open_mage(19)
		await layout()
		assert(scene.combat.preview(6).cost == 0 and point(card("mage.explosion"), true))
		await capture("attente")
		assert(scene.combat.preview(6).block == 3 and point(card("mage.focus"),true))
		reopen()
		await capture("choix")
		assert(point(button("Annuler le choix"),true))
		await layout()
		assert(point(card("mage.focus"),true))
		await layout()
		assert(point_spell(7,true))
		assert(scene.combat.enemy_hp == 22 and view.phase == "strike" and scene.combat.preview(6).block == 0)
		advance(26)
		await capture("acceleration")
		scene.replay()
		assert(view.show_mage and scene.combat.enemy_hp == 38)
		open_mage(10)
		for i in 2:
			var copy := Store.Chronicle.Combat.Instance.create(scene.combat.deck,"mage.explosion")
			scene.combat.hand.append(copy)
			scene.play_card(copy)
		scene.play_card(7)
		scene.play_card(8)
		reopen()
		await capture("trois_sorts")
		assert(point_spell(11,true))
		assert(scene.combat.casting.find(11).is_empty())
		assert(not scene.combat.casting.find(10).is_empty() and not scene.combat.casting.find(7).is_empty())
		assert(scene.combat.casting.entries.size() == 2 and scene.combat.enemy_hp == 22)
		open_mage(4)
		scene.play_card(7)
		scene.play_card(6)
		assert(view.phase == "strike" and scene.stage.pending == "guard")
		scene.end_turn()
		assert(scene.stage.pending == "spell")
		advance(75)
		assert(view.phase == "strike" and scene.combat.enemy_hp == 15)
		await capture("resolution")
		scene.replay()
		for id in [7,6,0]:
			scene.play_card(id)
		scene.end_turn()
		assert(scene.combat.enemy_hp == 7)
		for id in scene.combat.hand:
			if scene.combat.preview(id).attack and not scene.combat.preview(id).has("delay"):
				scene.play_card(id)
				break
		advance(90)
		assert(view.phase == "won")
		await capture("victoire")
		open_mage(15)
		await capture("orc")
		open_mage(9)
		await capture("elfe")
		while scene.combat.hp > 0:
			scene.end_turn()
		advance(101)
		assert(view.phase == "lost")
		await capture("defaite")
		assert(not layout_failed)
		print("OK / Reliquaire ", size, " — cinq peuples, huit cartes, choix, animation et reprise")
		if not windowed:
			break
	quit(1 if layout_failed else 0)
