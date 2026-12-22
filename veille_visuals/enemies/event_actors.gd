extends SceneTree

# Atelier d'animation autonome. N'ouvre aucun profil ni fichier de jeu.
# godot --fixed-fps 60 --script veille_visuals/enemies/event_actors.gd -- --test-profile
const ACTOR = preload("abbey_cycles.tscn")
const TILE = Vector2i(460,376)
const POSES = [
	["drowned_bell", "", 1], ["drowned_bell", "toll", 1], ["drowned_bell", "listen", 1],
	["faceless_brother", "", 1], ["faceless_brother", "imitate", 1], ["faceless_brother", "warrior", 2],
	["faceless_brother", "mage", 2], ["faceless_brother", "rogue", 2], ["faceless_brother", "absolve", 1],
	["last_faithful", "", 1], ["last_faithful", "extinguish", 1], ["last_faithful", "lance", 1],
	["last_faithful", "", 2], ["last_faithful", "frenzy", 2], ["last_faithful", "oath", 2]
]

func _initialize():
	if "--test-profile" not in OS.get_cmdline_user_args() or DisplayServer.get_name() == "headless":
		quit(1)
		return
	call_deferred("sheet")

func sheet():
	var path := "user://tests/atelier_3a3_%d" % OS.get_process_id()
	assert(DirAccess.make_dir_recursive_absolute(path) == OK)
	print(ProjectSettings.globalize_path(path))
	var stage := SubViewport.new()
	root.add_child(stage)
	stage.size = TILE
	stage.transparent_bg = true
	stage.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var board := Image.create(TILE.x*3,TILE.y*5,false,Image.FORMAT_RGBA8)
	board.fill(Color("33414a"))
	for i in POSES.size():
		var actor = ACTOR.instantiate()
		var pose: Array = POSES[i]
		stage.add_child(actor)
		actor.configure(pose[0])
		actor.position = Vector2(288,348)
		actor.motion = false
		actor.set_process(false)
		actor.sync_state({"ai":{"phase":pose[2]}})
		if pose[1] != "":
			assert(actor.play_action(pose[1],Vector2.ZERO,1))
			actor.seek_action(.44 if pose[1] in ["extinguish","imitate"] else .55 if pose[1]=="toll" else .49)
		await process_frame
		await RenderingServer.frame_post_draw
		var image := stage.get_texture().get_image()
		image.convert(Image.FORMAT_RGBA8)
		board.blend_rect(image,Rect2i(Vector2i.ZERO,TILE),Vector2i(i%3,floori(i/3.0))*TILE)
		actor.free()
	assert(board.save_png(path.path_join("gestes.png")) == OK)
	print("OK / Atelier des trois rencontres")
	quit()
