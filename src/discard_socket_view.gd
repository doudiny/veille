extends Control
## Prévisualisation seule. Le combat conserve la main jusqu’à la confirmation.
const Folio = preload("res://veille_visuals/folio/folio.gd")
const FACE = preload("res://veille_visuals/Lora_700Bold.ttf")
const CARD := Rect2(536,131,208,248)
const GOLD := Color("e9bd78")
const INK := Color("0e1c29")
const MIST := Color("c4d6db")
const BRASS := Color("946e43")

var selected_id := -1
var _selection := BaseButton.new()
var _face := Folio.new()
var _confirm := Button.new()
var _source: Vector2
var _reduced := false
var _motion: Tween
var _echo: Control

func _init() -> void:
	name = "DiscardSocket"
	size = Vector2(1280,720)
	mouse_filter = MOUSE_FILTER_IGNORE
	z_index = 6
	_selection.name = "DiscardSelection"
	_selection.hide()
	_selection.position = CARD.position
	_selection.size = CARD.size
	_selection.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	_selection.mouse_entered.connect(_highlight)
	_selection.mouse_exited.connect(_highlight)
	_selection.focus_entered.connect(_highlight)
	_selection.focus_exited.connect(_highlight)
	add_child(_selection)
	_selection.add_child(_face)
	_face.size = CARD.size
	_face.pivot_offset = CARD.size*.5
	_confirm.name = "ConfirmDiscard"
	_confirm.text = "Confirmer la défausse"
	_confirm.position = Vector2(507,402)
	_confirm.size = Vector2(266,44)
	_confirm.disabled = true
	_confirm.add_theme_font_override("font",FACE)
	_confirm.add_theme_font_size_override("font_size",18)
	_confirm.add_theme_color_override("font_color",Color("ffedc9"))
	_confirm.add_theme_color_override("font_disabled_color",Color("a1aab2"))
	for state in ["normal","hover","pressed","disabled","focus"]:
		var skin := StyleBoxFlat.new()
		skin.set_corner_radius_all(6)
		skin.set_border_width_all(2 if state in ["focus","pressed"] else 1)
		skin.bg_color = Color("294451") if state in ["hover","pressed"] else INK
		skin.border_color = GOLD if state != "disabled" else Color("687681")
		if state == "focus": skin.draw_center = false
		_confirm.add_theme_stylebox_override(state,skin)
	add_child(_confirm)

func setup(reduced: bool, on_return: Callable, on_confirm: Callable) -> void:
	_reduced = reduced
	if on_return.is_valid(): _selection.pressed.connect(on_return)
	if on_confirm.is_valid(): _confirm.pressed.connect(on_confirm)

func card_rect() -> Rect2:
	return _face.get_global_rect()

func card_center() -> Vector2:
	return card_rect().get_center()

func is_moving() -> bool:
	return _motion != null and _motion.is_running()

func set_reduced(value: bool) -> void:
	_reduced = value
	if value: _stop()

func _highlight() -> void:
	_face.set_marked(_selection.is_hovered() or _selection.has_focus())

func select_card(instance_id: int, summary: Dictionary, global_source: Vector2) -> void:
	if instance_id == selected_id: return
	_transition()
	selected_id = instance_id
	_source = global_source
	_selection.accessibility_name = "Reprendre en main · "+summary.title
	_selection.tooltip_text = _selection.accessibility_name
	_face.present_card(summary)
	_selection.show()
	_confirm.disabled = false
	_face.modulate.a = .35 if _reduced else 1.0
	if not _reduced:
		_face.position = get_global_transform().affine_inverse()*_source-CARD.get_center()
		_face.scale = Vector2.ONE*.62
		_motion.tween_property(_face,"position",Vector2.ZERO,.18)
		_motion.tween_property(_face,"scale",Vector2.ONE,.18)
	else:
		_motion.tween_property(_face,"modulate:a",1.0,.09)
	queue_redraw()

func clear_selection() -> void:
	if selected_id < 0: return
	_transition()
	selected_id = -1
	_selection.hide()
	_confirm.disabled = true
	queue_redraw()

func _stop() -> void:
	if _motion: _motion.kill()
	if is_instance_valid(_echo):
		_echo.hide()
		_echo.queue_free()
		_echo = null
	_face.position = Vector2.ZERO
	_face.scale = Vector2.ONE
	_face.modulate.a = 1

func _transition() -> void:
	# Une seule transition, même si plusieurs remplacements se suivent.
	var from := _face.position
	var zoom := _face.scale
	_stop()
	_motion = create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if selected_id < 0: return
	var copy := Folio.new()
	copy.name = "DiscardReturn"
	copy.size = CARD.size
	copy.pivot_offset = CARD.size*.5
	copy.position = CARD.position+from
	copy.scale = zoom
	copy.present_card(_face.model)
	add_child(copy)
	move_child(copy,0)
	_echo = copy
	if not _reduced:
		var end := get_global_transform().affine_inverse()*_source-copy.pivot_offset
		_motion.tween_property(copy,"position",end,.16)
		_motion.tween_property(copy,"scale",Vector2.ONE*.6,.16)
	_motion.tween_property(copy,"modulate:a",0.0,.08).set_delay(0 if _reduced else .08)
	_motion.tween_callback(copy.queue_free).set_delay(.08 if _reduced else .16)

func _draw() -> void:
	# Le voile laisse intacts les raccourcis et la main, même agrandie.
	draw_rect(Rect2(0,90,1280,324),Color("040c19a6"))
	for i in 48:
		draw_rect(Rect2(0,414+i,1280,1),Color(Color("040c19"),.65*(1-i/48.)))
	var rim := CARD.grow(7)
	draw_rect(rim.grow(4),Color("080e19"))
	draw_rect(rim,INK)
	draw_rect(rim,BRASS,false,1)
	for x in [rim.position.x,rim.end.x]:
		for y in [rim.position.y,rim.end.y]:
			var corner := Vector2(x,y)
			var side := signf(640-x)
			var direction := signf(254-y)
			draw_line(corner,corner+Vector2(side*24,0),GOLD,2,true)
			draw_line(corner,corner+Vector2(0,direction*24),GOLD,2,true)
			draw_circle(corner,3,GOLD,true,-1,true)
	# Deux marches de bronze sous le folio.
	draw_colored_polygon(PackedVector2Array([Vector2(526,389),Vector2(754,389),Vector2(774,398),Vector2(506,398)]),BRASS)
	draw_line(Vector2(520,394),Vector2(760,394),GOLD,1.5,true)
	if selected_id >= 0: return
	var center := Vector2(640,213)
	draw_circle(center,39,Color("192c3e"),true,-1,true)
	draw_circle(center,39,BRASS,false,1,true)
	for i in 16:
		var vector := Vector2.from_angle(i*TAU/16)
		draw_line(center+vector*34,center+vector*42,BRASS,1,true)
	for side in [-1,1]:
		draw_line(center+Vector2(side*12,-15),center+Vector2(side*21,7),GOLD,2,true)
		draw_line(center+Vector2(side*21,7),center+Vector2(0,15),GOLD,2,true)
	draw_line(center-Vector2(0,22),center+Vector2(0,4),MIST,3,true)
	draw_polyline(PackedVector2Array([center+Vector2(-8,-4),center+Vector2(0,5),center+Vector2(8,-4)]),MIST,3,true)
	draw_string(FACE,Vector2(CARD.position.x,291),"Choisis une carte",HORIZONTAL_ALIGNMENT_CENTER,CARD.size.x,20,GOLD)
	draw_string(ThemeDB.fallback_font,Vector2(CARD.position.x,316),"dans ta main",HORIZONTAL_ALIGNMENT_CENTER,CARD.size.x,17,MIST)
