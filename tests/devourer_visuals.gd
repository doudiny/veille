extends SceneTree

# Inspecter les appels de dessin de l'acteur réel, sans toucher à ses réglages.
const Actor = preload("res://veille_visuals/enemies/abbey_cycles.tscn")
const SIZES = [Vector2i(1280,720),Vector2i(1600,900),Vector2i(1920,1080)]

class Witness extends "res://veille_visuals/enemies/choir_elites.gd":
	var front := false
	var rear_y: Array[float] = []
	var front_y: Array[float] = []

	func paint(model: String):
		front = false
		rear_y.clear()
		front_y.clear()
		super.paint(model)

	func robe(n: int, shoulder: Vector2, width: float, foot := Vector2.ZERO):
		front = true
		super.robe(n,shoulder,width,foot)

	func parchment(p: Vector2, angle: float, size: float):
		if front: front_y.append(p.y)
		else: rear_y.append(p.y)
		super.parchment(p,angle,size)

func _initialize():
	if not OS.is_debug_build() or not "--test-profile" in OS.get_cmdline_user_args() or DisplayServer.get_name() == "headless":
		quit(1)
		return
	create_timer(30).timeout.connect(func(): quit(1))
	call_deferred("check")

func check():
	var folder := "user://tests/devoreur_%s_%s" % [OS.get_process_id(),Time.get_ticks_usec()]
	assert(DirAccess.make_dir_recursive_absolute(folder) == OK)
	print("Captures · ", ProjectSettings.globalize_path(folder))
	var cast := []
	var bg := ColorRect.new()
	bg.color = Color("30404a")
	bg.size = Vector2(1280,720)
	root.add_child(bg)
	for i in 8:
		var actor = Actor.instantiate()
		actor.configure("name_devourer")
		actor.painter = Witness.new()
		actor.position = Vector2(160+320*(i%4),336+354*floori(i/4.0))
		root.add_child(actor)
		actor.set_process(false)
		cast.append(actor)
	for resolution in SIZES:
		root.size = resolution
		await process_frame
		await process_frame
		for action in ["","steal","drain","restore","armor","hit"]:
			for i in cast.size():
				var actor = cast[i]
				actor.sync_state({})
				actor.clock = i * .67 # Huit phases distinctes de l’orbite, sans attendre en temps réel.
				if action != "":
					assert(actor.play_action(action,actor.position-Vector2(220,160),1.0))
					actor.seek_action(.14+.115*i)
				actor.queue_redraw()
			await RenderingServer.frame_post_draw
			var capture := root.get_texture().get_image()
			assert(capture.get_size() == resolution)
			var caption: String = action if action != "" else "repos"
			assert(capture.save_png(folder.path_join("%s-%d.png" % [caption,resolution.x])) == OK)
			for actor in cast:
				var state: Witness = actor.painter
				assert(state.rear_y.size()+state.front_y.size() == 5,caption)
				if action == "":
					# Au repos, le haut de l’ellipse doit être peint avant la robe.
					assert(state.rear_y.size() in [2,3],str("Arrière ",state.rear_y))
					assert(state.rear_y.max() < state.front_y.min())
		print("Contrôle ",resolution," · 48 poses · 5 parchemins chacune")
	print("OK / Dévoreur · deux plans de dessin, cinq parchemins, 144 poses")
	quit(0)
