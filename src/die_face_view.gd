extends Control
## Présentation d’une valeur naturelle fournie par le combat. Aucun tirage.
const Geometry = preload("res://veille_visuals/d20_geometry.gd")
const Numbers = preload("res://veille_visuals/d20_numbers.gd")
const FINISH = preload("res://veille_visuals/d20.gdshader")
const CENTER := Vector2(104,104)
const GOLD := Color("ffbc3f")
const RED := Color("ff382a")
static var _halo: GradientTexture2D
var natural_face: int
var settled := false
var accent := ""
var _side := 1.0
var _viewport: SubViewport
var _model: MeshInstance3D
var _finish: ShaderMaterial
var _last_progress := -1.0
var _light := -1.0

func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	size = CENTER*2.0

func setup(face: int, slot: int) -> void:
	assert(face >= 1 and face <= 20)
	natural_face = face
	_side = 1.0 if slot == 0 else -1.0
	_last_progress = -1.0
	_light = -1.0
	if DisplayServer.get_name() != "headless" and not _viewport:
		_build_viewport()
	sample(0.0,0.0,false)

func _build_viewport() -> void:
	if not _halo:
		var ramp := Gradient.new()
		ramp.offsets = PackedFloat32Array([0.0,.62,.74,.83,.94,1.0])
		ramp.colors = PackedColorArray([Color.WHITE,Color.WHITE,Color(1,1,1,.87),
				Color(1,1,1,.56),Color(1,1,1,.12),Color.TRANSPARENT])
		_halo = GradientTexture2D.new()
		_halo.gradient = ramp
		_halo.width = 208
		_halo.height = 208
		_halo.fill = GradientTexture2D.FILL_RADIAL
		_halo.fill_from = Vector2(.5,.5)
		_halo.fill_to = Vector2(.5,0)
	_viewport = SubViewport.new()
	_viewport.name = "DieViewport"
	_viewport.size = Vector2i(416,416)
	_viewport.transparent_bg = true
	_viewport.own_world_3d = true
	_viewport.gui_disable_input = true
	_viewport.physics_object_picking = false
	add_child(_viewport)
	var camera := Camera3D.new()
	camera.fov = 40.5
	camera.position.z = 3.2
	_viewport.add_child(camera)
	_model = MeshInstance3D.new()
	_model.name = "Icosahedron"
	_model.mesh = Geometry.build()
	_finish = ShaderMaterial.new()
	_finish.shader = FINISH
	_finish.set_shader_parameter("inscriptions",Numbers.build())
	_model.material_override = _finish
	_viewport.add_child(_model)
	var image := TextureRect.new()
	image.name = "DieImage"
	image.mouse_filter = MOUSE_FILTER_IGNORE
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.texture_filter = TEXTURE_FILTER_LINEAR
	image.texture = _viewport.get_texture()
	image.size = CENTER*2.0
	add_child(image)

func sample(progress: float, settled_for: float, reduced: bool) -> void:
	var t := 1.0 if reduced else clampf(progress,0.0,1.0)
	if t != _last_progress:
		_last_progress = t
		settled = t == 1.0
		accent = ""
		if settled and natural_face == 20: accent = "gold"
		if settled and natural_face == 1: accent = "red"
		accessibility_name = "Dé à vingt faces · %d" % natural_face if settled else "Lancer du dé"
		if _viewport: _pose(t)
		if settled or t == 0.0: queue_redraw()
	# Le halo vit sur le canevas. La pose 3D est gelée pendant la lecture.
	var pulse := 0.0
	if settled and not reduced and settled_for < .29:
		pulse = sin(PI*sqrt(maxf(settled_for,0.0)/.29))
	if _light != pulse:
		_light = pulse
		queue_redraw()

func _pose(t: float) -> void:
	var remaining := (1.0-t)*(1.0-t)*(1.0+.65*t)
	var turn := Basis(Vector3(-.76,.63*_side,.34).normalized(),remaining*TAU*1.31)
	var twist := Basis(Vector3.BACK,_side*remaining*2.9)
	var landing := sin(PI*clampf((t-.79)/.21,0.0,1.0))
	var rock := Basis(Vector3.RIGHT,-.23*landing*landing)
	_model.basis = rock*turn*twist*Geometry.face_pose(natural_face)
	_model.position = Vector3(-.09*_side*remaining,.092*sin(PI*t)+.036*landing,-.30*remaining)
	var color := RED if accent == "red" else GOLD if accent == "gold" else Color.BLACK
	_finish.set_shader_parameter("accent",Vector3(color.r,color.g,color.b))
	_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	if settled and not RenderingServer.frame_post_draw.is_connected(_freeze):
		RenderingServer.frame_post_draw.connect(_freeze,CONNECT_ONE_SHOT)

func _freeze() -> void:
	if settled: _viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED

func _draw() -> void:
	if _light < 0.0 or not _halo: return
	var special := not accent.is_empty()
	var hue := RED if accent == "red" else GOLD
	draw_texture_rect(_halo,Rect2(Vector2(0,4),CENTER*2.0),false,Color(.02,.02,.05,.56))
	if not settled: return
	var strength := .44+.50*_light if special else .065+.145*_light
	draw_texture_rect(_halo,Rect2(Vector2.ZERO,CENTER*2.0),false,Color(hue,strength))
	if accent != "gold": return
	# Courtes étincelles dans les creux du contour, sans couvrir le chiffre.
	for i in 6:
		var point := CENTER+Vector2.from_angle(TAU*i/6.0)*(85.0+5*_light)
		var span := (3.0 if i%2 else 5.0)+4*_light
		var sparkle := PackedVector2Array()
		for j in 8:
			var radius := span if j%2 == 0 else span*.25
			sparkle.append(point+Vector2.from_angle(PI*j/4.0)*Vector2(.68,1.0)*radius)
		draw_colored_polygon(sparkle,Color(1,.94,.72,strength))
