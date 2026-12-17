extends SceneTree
const Rules = preload("res://src/departure.gd")

func _initialize() -> void:
	call_deferred("check")

func check() -> void:
	for i in 1000:
		var choices := Rules.generate(i)
		assert(choices == Rules.generate(i))
		assert(choices.classes.size() == 3)
		for h in choices.classes:
			var sum := 0
			for j in 5:
				sum += int(h.stats[j])
				assert(abs(h.stats[j] - h.base[j]) <= 2)
			assert(sum == 50 and h.stats[h.stat] == h.stats.max())
	var scene = load("res://main.tscn").instantiate()
	root.add_child(scene)
	for i in 3:
		for j in 3:
			scene.show_classes()
			scene.page.find_children("*","Button",true,false)[i].pressed.emit()
			scene.page.find_children("*","Button",true,false)[j].pressed.emit()
			var state: Dictionary = scene.run
			assert(state.hero == scene.options.classes[i])
			assert(state.artifact == scene.options.artifacts[j])
			assert(state.max_hp == 30 + 2 * state.hero.stats[1] + (8 if j == 0 else 0))
			assert(state.first_hand == (6 if j == 1 else 5))
			assert(state.dialogue_bonus == (2 if j == 2 else 0))
			await process_frame
			await process_frame
			assert(scene.page.size.x <= 1121 and scene.page.size.y <= 631)
	scene.new_seed()
	assert(scene.run.is_empty() and scene.run_seed == 2)
	print("OK / 1000 seeds, 9 combinations, restart")
	quit()
