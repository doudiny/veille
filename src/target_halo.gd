extends Sprite2D

const Silhouette = preload("res://src/target_silhouette.gd")
const Outline = preload("res://veille_visuals/target_halo.gdshader")

var source: Node2D
var aim: Control
var buffer: SubViewport
var mask_view: Silhouette

func _init(board: Node2D, targeting: Control) -> void:
	name = "TargetHalo"
	source = board
	aim = targeting
	centered = false
	process_priority = 10
	hide()

func _build() -> void:
	buffer = SubViewport.new()
	buffer.size = Vector2i(1280,464)
	buffer.disable_3d = true
	buffer.transparent_bg = true
	buffer.gui_disable_input = true
	add_child(buffer)
	mask_view = Silhouette.new()
	buffer.add_child(mask_view)
	mask_view.set_process(false)
	texture = buffer.get_texture()
	var paint := ShaderMaterial.new()
	paint.shader = Outline
	material = paint

func _process(_delta: float) -> void:
	if not source.is_visible_in_tree() or not aim.fight:
		clear()
		return
	var ids: Array = aim.highlighted()
	if ids.is_empty():
		clear()
		return
	if not buffer: _build()
	buffer.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	mask_view.sample(source,ids)
	show()

func clear() -> void:
	if not visible: return
	hide()
	if buffer: buffer.render_target_update_mode = SubViewport.UPDATE_DISABLED
