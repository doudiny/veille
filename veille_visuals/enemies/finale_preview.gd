extends SceneTree

# Planche d’atelier en fenêtre, sur les mêmes acteurs que le combat.
# Aucun chargement de partie. Les coordonnées de prise sont celles du dessin.
const ACTOR = preload("abbey_cycles.tscn")
const TILE = Vector2i(412,364)
const CROP = Vector2i(96,86)
const SIDES = [true,false]
const PHASE_TWO = ["parasites","ink","tear","last_correction","howl","hands","despair","ashes"]
const MODELS = ["great_ringer","faceless_abbot","candle_widow","candle_father","candle_mother","candle_child"]
var canvas := SubViewport.new()
var folder: String
var arms := {}
var hands := {}
var poses := 0

func _initialize():
	if "--test-profile" not in OS.get_cmdline_user_args() or not OS.is_debug_build() or DisplayServer.get_name() == "headless":
		quit(1)
		return
	create_timer(60).timeout.connect(func(): quit(1))
	call_deferred("sheet")

func plate(w: int, h: int) -> Image:
	var image := Image.create(w,h,false,Image.FORMAT_RGBA8)
	image.fill(Color("30404a"))
	return image

func sheet():
	folder = "user://tests/atelier_3a4_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	assert(DirAccess.make_dir_recursive_absolute(folder) == OK)
	print(ProjectSettings.globalize_path(folder))
	root.add_child(canvas)
	canvas.size = TILE
	canvas.transparent_bg = true
	canvas.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var rest := plate(3*TILE.x,3*TILE.y)
	var family := plate(3*TILE.x,5*TILE.y)
	for i in MODELS.size():
		var model: String = MODELS[i]
		var actor = ACTOR.instantiate()
		canvas.add_child(actor)
		actor.configure(model)
		actor.position = Vector2(215,342)
		actor.motion = false
		actor.set_process(false)
		var boss := i < 3
		var clips := ["","entrance"] if boss else ["appear",""]
		if boss:
			actor.arm_drawn.connect(on_arm)
			actor.hand_drawn.connect(on_hand)
		if model != "great_ringer":
			clips.append_array(actor.actions)
			clips.append_array(["hurt","death"])
		if not boss: clips.append("absorb")
		if model == "candle_widow": clips.append("loss")
		var board := plate(4*TILE.x,4*TILE.y)
		var details := plate(10*CROP.x,clips.size()*CROP.y)
		for row in clips.size():
			var key: String = clips[row]
			var second := key in PHASE_TWO
			actor.sync_state({"ai":{"phase":2 if second else 1}})
			if not key.is_empty():
				assert(actor.play_action(key,Vector2(36,207),1))
			for n in 11:
				arms.clear()
				hands.clear()
				actor.clock = n*.791+row*.384 if n != 5 else 0
				actor.seek_action(n*.099)
				var pose := await frame()
				if boss:
					assert(arms.size()==2 and hands.size()==2)
					for side in SIDES:
						var hand: Array = hands[side]
						assert(arms[side][1].is_equal_approx(hand[0]))
						if n%2 == 1:
							var center: Vector2 = actor.transform*hand[0].lerp(hand[1],.5)
							var src := Rect2i(Vector2i(center.round())-CROP/2,CROP)
							details.blend_rect(pose,src,Vector2i(n-1+SIDES.find(side),row)*CROP)
					poses += 1
				if n != 5: continue
				if boss:
					board.blend_rect(pose,Rect2i(Vector2i.ZERO,TILE),Vector2i(row%4,floori(row/4.0))*TILE)
				else:
					var r := row if row < 3 else row-1
					if key != "hurt":
						family.blend_rect(pose,Rect2i(Vector2i.ZERO,TILE),Vector2i(i-3,r)*TILE)
				if key == "":
					print(model," · ",pose.get_used_rect())
					var index := i if boss else i+3
					rest.blend_rect(pose,Rect2i(Vector2i.ZERO,TILE),Vector2i(index%3,floori(index/3.0))*TILE)
			actor.seek_action(1)
			if key in ["missing_page","last_grief"]:
				assert(actor.phase == 2)
			if key in ["death","absorb"]: assert(not actor.visible)
		if boss:
			actor.sync_state({"ai":{"phase":2}})
			arms.clear()
			hands.clear()
			var phase := await frame()
			rest.blend_rect(phase,Rect2i(Vector2i.ZERO,TILE),Vector2i(i,1)*TILE)
			details.resize(details.get_width()*2,details.get_height()*2,Image.INTERPOLATE_NEAREST)
			assert(details.save_png(folder.path_join(model+"_mains.png")) == OK)
			assert(board.save_png(folder.path_join(model+".png")) == OK)
			print(model," · ",clips)
		actor.free()
	assert(rest.save_png(folder.path_join("portraits.png")) == OK)
	assert(family.save_png(folder.path_join("cierges.png")) == OK)
	print("OK / Atelier des finales · ",poses," poses avec deux mains et deux poignets raccordés")
	quit()

func frame() -> Image:
	await process_frame
	await RenderingServer.frame_post_draw
	var pose := canvas.get_texture().get_image()
	pose.convert(Image.FORMAT_RGBA8)
	return pose

func on_arm(near: bool, _shoulder: Vector2, elbow: Vector2, wrist: Vector2):
	assert(not arms.has(near))
	arms[near] = [elbow,wrist]

func on_hand(near: bool, wrist: Vector2, contact: Vector2):
	assert(not hands.has(near))
	hands[near] = [wrist,contact]
