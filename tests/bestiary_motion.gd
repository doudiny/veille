extends SceneTree

# Le Guetteur utilise directement le plateau et reste couvert par bestiary_visuals.
# Les vingt-cinq scènes articulées sont observées ici seules, à horloge figée.
const Board = preload("res://src/group_view.gd")
const Field = preload("res://src/formation.gd")
const TILE = Vector2i(464,428)
const TIMES = [0.0,0.24,0.49,0.68,0.87]

var canvas := SubViewport.new()
var caption := Label.new()
var folder: String
var clips := 0
const TRANSITIONS = ["free","cracked","mourn","command","rip","imitate","extinguish"]
const PHASE_TWO = {
	"bearer":["claws","frenzy","howl"],
	"great_ringer":["volley","second_bell","swing_ii","last_bell"],
	"matron":["flurry","maul","cover"],
	"headless_saint":["behead","frenzy","blind_march"],
	"scribe":["sentence","finish"], "eraser":["cleave","advance"],
	"faceless_brother":["warrior","mage","rogue","defend"],
	"last_faithful":["despair","frenzy","oath"]
}
const SIDES = [true,false]
# Transition du Porte-cercueil et frappes des deux Sonneurs aux angles serrés.
const EXTRA_TIMES = [0.13,0.14,0.31,0.44,0.54,0.67,0.81,0.92]
const CROP = Vector2i(106,96)
const NEIGHBORS = [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT,
	Vector2i(-1,-1),Vector2i(1,-1),Vector2i(-1,1),Vector2i(1,1)]
var arms := {}
var hands := {}
var faults := PackedStringArray()
var hand_poses := 0
var second_passes := 0
var biped_ids := PackedStringArray()
var idle_hands := Image.create(CROP.x*2,CROP.y*24,false,Image.FORMAT_RGBA8)

func _initialize() -> void:
	if not OS.is_debug_build() or DisplayServer.get_name() == "headless" or "--test-profile" not in OS.get_cmdline_user_args():
		quit(1)
		return
	create_timer(180).timeout.connect(func(): quit(1))
	call_deferred("check")

func check() -> void:
	folder = "user://tests/motion_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	assert(DirAccess.make_dir_recursive_absolute(folder) == OK)
	print("Planches des animations · ",ProjectSettings.globalize_path(folder))
	var holder := SubViewportContainer.new()
	holder.position = Vector2(408,145)
	root.add_child(holder)
	canvas.size = TILE
	canvas.transparent_bg = true
	holder.add_child(canvas)
	canvas.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	caption.position = Vector2(440,75)
	root.add_child(caption)
	var models: Array = Board.ENEMIES.keys() + Field.Encounters.bestiary.models.keys()
	assert(models.size() == 12)
	models.append_array(Field.Encounters.choir.models.keys())
	assert(models.size() == 22)
	var events_only := "--events-only" in OS.get_cmdline_user_args()
	if events_only: models.clear()
	models.append_array(Field.Encounters.events.models.keys())
	assert(models.size() == (3 if events_only else 25))
	idle_hands.fill(Color("172e39"))
	for model in models:
		await sheet(model)
	assert(biped_ids.size() == (3 if events_only else 24))
	print("Mains au repos, par ligne · ",biped_ids)
	print("Chaque paire montre la main gauche puis la droite. Les prises restent à vérifier visuellement.")
	save_details(idle_hands,"repos")
	if not faults.is_empty():
		for fault in faults: printerr(fault)
		push_error("%d écarts sur les attaches des mains" % faults.size())
		quit(1)
		return
	assert(second_passes == (4 if events_only else 18))
	print("OK / Bestiaire · ",biped_ids.size()," bipèdes, ",hand_poses," poses · raccords et continuité alpha, dont ",second_passes," gestes rejoués en phase II")
	print("OK / Bestiaire · ",models.size()," acteurs, ",clips," animations à ",TIMES.size()," instants, poses fixes et ancrages")
	quit()

func frame() -> Image:
	await process_frame
	await RenderingServer.frame_post_draw
	var result := canvas.get_texture().get_image()
	assert(result.get_size() == TILE)
	result.convert(Image.FORMAT_RGBA8)
	return result

# Les deux signaux sont émis au dessin. Une entrée par côté et par image.
func mark_arm(near: bool, shoulder: Vector2, elbow: Vector2, wrist: Vector2) -> void:
	if arms.has(near): faults.append(caption.text+" · deux bras déclarés du même côté")
	arms[near] = {"shoulder":shoulder,"elbow":elbow,"wrist":wrist}

func mark_hand(near: bool, wrist: Vector2, contact: Vector2) -> void:
	if hands.has(near): faults.append(caption.text+" · deux mains déclarées du même côté")
	hands[near] = {"wrist":wrist,"contact":contact}

# Ramener chaque articulation au pixel peint le plus proche, à 3 px au maximum.
func ink(pose: Image, point: Vector2, threshold: float) -> Vector2i:
	var center := Vector2i(point.round())
	var closest := Vector2i(-1,-1)
	var distance := 10
	for y in range(-3,4):
		for x in range(-3,4):
			var p := center+Vector2i(x,y)
			if x*x+y*y >= distance or not Rect2i(Vector2i.ZERO,TILE).has_point(p): continue
			if pose.get_pixelv(p).a >= threshold:
				closest = p
				distance = x*x+y*y
	return closest

# Un trajet de huit voisins dans une bande de 5 px de part et d’autre du segment.
# Un simple contrôle de l’alpha aux deux extrémités manquerait une main détachée.
func connected(pose: Image, start: Vector2i, finish: Vector2i, threshold: float) -> bool:
	if start.x < 0 or finish.x < 0: return false
	var pending: Array[Vector2i] = [start]
	var visited := {}
	visited[start] = true
	while not pending.is_empty():
		var here: Vector2i = pending.pop_back()
		if here == finish: return true
		for step in NEIGHBORS:
			var pixel: Vector2i = here+step
			if visited.has(pixel): continue
			visited[pixel] = true
			if not Rect2i(Vector2i.ZERO,TILE).has_point(pixel) or pose.get_pixelv(pixel).a < threshold: continue
			var nearest := Geometry2D.get_closest_point_to_segment(Vector2(pixel),Vector2(start),Vector2(finish))
			if Vector2(pixel).distance_squared_to(nearest) <= 25.0:
				pending.append(pixel)
	return false

func verify_hands(actor: Node2D, pose: Image, label: String) -> void:
	if not arms.has_all(SIDES) or not hands.has_all(SIDES):
		faults.append(label+" · côté absent")
		return
	var front_wrist: Vector2 = hands[true].wrist
	if front_wrist.distance_to(hands[false].wrist) < 2.0:
		faults.append(label+" · poignets confondus")
	var contact: Vector2 = hands[true].contact
	if contact.distance_to(hands[false].contact) < 3.0:
		faults.append(label+" · paumes confondues")
	# L’acteur s’estompe à la mort. Les faibles halos ne valent pas un avant-bras.
	var threshold := actor.modulate.a*.40
	for near in SIDES:
		var side := label+(" · gauche" if near else " · droite")
		var arm: Dictionary = arms[near]
		var hand: Dictionary = hands[near]
		if not arm.shoulder.is_finite() or not arm.elbow.is_finite() or not arm.wrist.is_finite() \
				or not hand.wrist.is_finite() or not hand.contact.is_finite():
			faults.append(side+" · repère non fini")
			continue
		if arm.wrist.distance_to(hand.wrist) > 1.5:
			faults.append(side+" · poignets désaccordés "+str(arm.wrist," / ",hand.wrist))
		var elbow := ink(pose,actor.transform*arm.elbow,threshold)
		var wrist := ink(pose,actor.transform*arm.wrist,threshold)
		var palm := ink(pose,actor.transform*hand.contact,threshold)
		if not connected(pose,elbow,wrist,threshold):
			faults.append(side+" · avant-bras discontinu "+str(elbow," → ",wrist))
		if not connected(pose,wrist,palm,threshold):
			faults.append(side+" · main discontinue "+str(wrist," → ",palm))
	hand_poses += 1

# Les occultations peuvent cacher une discontinuité sous une manche ou un outil.
# Relire les pouces et les paumes à l’œil, chaque paire montre gauche puis droite.
func detail(sheet_image: Image, pose: Image, actor: Node2D, row: int, col: int) -> void:
	for i in SIDES.size():
		if not hands.has(SIDES[i]): continue
		var hand: Dictionary = hands[SIDES[i]]
		var center: Vector2 = actor.transform*hand.wrist.lerp(hand.contact,.5)
		var origin := (Vector2i(center.round())-Vector2i(Vector2(CROP)*.5)).clamp(Vector2i.ZERO,TILE-CROP)
		var target := Vector2i((col*2+i)*CROP.x,row*CROP.y)
		sheet_image.blend_rect(pose,Rect2i(origin,CROP),target)

func save_details(details: Image, model: String) -> void:
	details.resize(details.get_width()*2,details.get_height()*2,Image.INTERPOLATE_NEAREST)
	assert(details.save_png(folder.path_join("mains-"+model+".png")) == OK)

func sheet(model: String) -> void:
	var actor
	if Board.ENEMIES.has(model):
		actor = Board.ENEMIES[model].instantiate()
	else:
		actor = Board.TrialActor.instantiate()
		actor.configure(model)
	canvas.add_child(actor)
	actor.set_process(false)
	actor.sync_state({})
	for count in [1,3,5]:
		var slot := int(count/2.0)
		actor.place(slot,count)
		var box: Rect2 = actor.targeting
		var feet: Vector2 = actor.position
		for tick in 60: actor._process(1.0/60.0)
		assert(feet.is_equal_approx(Vector2(Board.center(slot,count),432)))
		assert(actor.targeting == box and actor.position == feet)
		assert(is_equal_approx(actor.get_node("Intent").global_position.y,200.0))
	actor.position = Vector2(232,386)
	actor.scale = Vector2.ONE
	actor.motion = false
	var biped := model != "pit_hound"
	var times := TIMES.duplicate()
	if biped:
		arms.clear()
		hands.clear()
		actor.arm_drawn.connect(mark_arm)
		actor.hand_drawn.connect(mark_hand)
		times.append_array(EXTRA_TIMES)
		times.sort()
	actor.sync_state({})
	var still := await frame()
	if biped:
		verify_hands(actor,still,model+" · repos")
		detail(idle_hands,still,actor,biped_ids.size(),0)
		biped_ids.append(model)
	actor._process(0.25)
	var again := await frame()
	assert(still.get_data() == again.get_data() and still.get_used_rect().has_area(),model)
	var actions: Array = actor.actions.duplicate()
	assert(actions.size() == Field.MODELS[model].actions.size())
	for action in Field.MODELS[model].actions:
		assert(action in actions,str(model," ",action))
	actions.append_array(["hurt","death"])
	var first_pass := actions.size()
	if model in PHASE_TWO:
		actions.append_array(["hurt","death"])
		# Les jumeaux rejouent chacun un geste du premier cycle après la transition.
		if model == "scribe": actions.append("accuse")
		if model == "eraser": actions.append("slash")
	var sheet_image := Image.create(TILE.x*TIMES.size(),TILE.y*actions.size(),false,Image.FORMAT_RGBA8)
	sheet_image.fill(Color("172e39"))
	var closeups: Image
	if biped:
		closeups = Image.create(CROP.x*TIMES.size()*2,CROP.y*actions.size(),false,Image.FORMAT_RGBA8)
		closeups.fill(Color("172e39"))
	for row in actions.size():
		var key: String = actions[row]
		caption.text = "%s · %s" % [Field.MODELS[model].name,key]
		var alternate := row >= first_pass
		var second: bool = alternate or key in PHASE_TWO.get(model,[])
		var turn := 1 if key == "knell" else 2 if key == "rest" else 0
		actor.sync_state({"action":turn,"ai":{"phase":2 if second else 1}})
		assert(actor.visible and actor.clip.is_empty())
		assert(actor.play_action(key,Vector2(35,246),1.0),str(model," ",key))
		var initial: PackedByteArray
		var moved := false
		for instant in times:
			arms.clear()
			hands.clear()
			actor.seek_action(instant)
			assert(actor.clip == key and actor.position == Vector2(232,386))
			var pose := await frame()
			assert(pose.get_used_rect().has_area(),str(model," ",key," ",instant))
			if biped: verify_hands(actor,pose,str(model," · ",key," II" if second else ""," · ",instant))
			var col := TIMES.find(instant)
			if col < 0: continue
			if biped: detail(closeups,pose,actor,row,col)
			if col == 0: initial = pose.get_data()
			elif not moved: moved = pose.get_data() != initial
			sheet_image.blend_rect(pose,Rect2i(Vector2i.ZERO,TILE),Vector2i(col*TILE.x,row*TILE.y))
		assert(moved,str("Pose figée ",model," ",key))
		actor.seek_action(1.0)
		assert(actor.clip.is_empty() and actor.visible == (key != "death"))
		if key in TRANSITIONS: assert(actor.phase == 2)
		if alternate: second_passes += 1
		else: clips += 1
	assert(sheet_image.save_png(folder.path_join(model+".png")) == OK)
	if biped: save_details(closeups,model)
	for index in range(first_pass,actions.size()): actions[index] += " II"
	print(model," · ",actions)
	if model == "bearer":
		# Une blessure interrompt la pose, sans rendre son cercueil au porteur.
		actor.sync_state({})
		assert(actor.play_action("free"))
		actor.seek_action(actor.length*.14)
		assert(actor.play_action("hurt") and actor.phase == 2)
		assert(actor.play_action("claws"))
	actor.free()
