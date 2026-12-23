extends Button

# Un seul bouton englobe l’objet et sa conséquence. Le libellé accessible
# reste identique en reprise, même si les deux dés donnent le même résultat.
const Face = preload("res://src/die_face_view.gd")
const LORA = preload("res://veille_visuals/Lora_700Bold.ttf")
const GOLD := Color("ecc578")
const PALE := Color("fff2d3")
const CENTER := Vector2(151,111)
var model: Face
var _result := Control.new()
var _edge := GOLD
var _plaque := StyleBoxFlat.new()
var _choice := false
var _landed := false
var _announcement := ""

func _label(key: String, value: String, color: Color, rect: Rect2, font_size: int, serif := false) -> Label:
	var line := Label.new()
	line.name = key
	line.text = value
	line.position = rect.position
	line.size = rect.size
	line.mouse_filter = MOUSE_FILTER_IGNORE
	line.add_theme_color_override("font_color",color)
	line.add_theme_font_size_override("font_size",font_size)
	if serif: line.add_theme_font_override("font",LORA)
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	line.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_result.add_child(line)
	return line

func setup(roll: Dictionary, slot: int, pair: bool) -> void:
	_choice = pair
	name = ("RogueOption_%d" if pair else "DiePanel_%d") % slot
	size = Vector2(302,304)
	flat = true
	disabled = true
	focus_mode = FOCUS_NONE
	mouse_filter = MOUSE_FILTER_IGNORE
	for state in ["normal","hover","pressed","focus","disabled","hover_pressed"]:
		add_theme_stylebox_override(state,StyleBoxEmpty.new())
	for changed in [mouse_entered,mouse_exited,focus_entered,focus_exited,button_down,button_up]:
		changed.connect(queue_redraw)
	_edge = Color("ff7662") if roll.natural == 1 else (Color("ffdc7d") if roll.natural == 20 else GOLD)
	_plaque.bg_color = Color("0c1420fa")
	_plaque.set_corner_radius_all(9)
	_plaque.set_border_width_all(1)
	_plaque.shadow_color = Color("020710ad")
	_plaque.shadow_size = 5
	model = Face.new()
	model.name = "DieFace_%d" % slot
	model.size = Vector2(208,208)
	model.position = CENTER - model.size*.5
	model.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(model)
	model.setup(roll.natural,slot)
	_result.name = "Result"
	_result.mouse_filter = MOUSE_FILTER_IGNORE
	_result.hide()
	add_child(_result)
	var correction := "%d  %s %d Chance" % [roll.natural,"+" if roll.adjustment >= 0 else "−",absi(roll.adjustment)]
	var effect := ("%d dégâts" if roll.attack else "+%d armure") % roll.amount
	_label("DieChance_%d" % slot,correction,PALE,Rect2(17,230,160,30),17)
	_label("Arrow","→",_edge,Rect2(177,227,32,32),22)
	var capped: bool = roll.natural + roll.adjustment != roll.value
	_label("DieValue_%d" % slot,str(roll.value),_edge,Rect2(207,223,40 if capped else 62,39),26,true)
	if capped:
		_label("Limit","max." if roll.value == 20 else "min.",PALE,Rect2(247,229,42,30),14)
	_label("DieEffect_%d" % slot,effect,Color("ffb490") if roll.attack else Color("92e1d9"),Rect2(4,262,294,32),20,true)
	accessibility_name = "Dé %d" % (slot+1)
	_announcement = "%s, résultat %d, %s" % [correction,roll.value,effect]

func sample(progress: float, settled_for: float, reduced: bool) -> void:
	model.sample(progress,settled_for,reduced)
	if _landed or progress < 1.0: return
	_landed = true
	accessibility_description = _announcement
	_result.show()
	if _choice:
		disabled = false
		mouse_filter = MOUSE_FILTER_STOP
		mouse_default_cursor_shape = CURSOR_POINTING_HAND
		focus_mode = FOCUS_ALL
	queue_redraw()

func _has_point(point: Vector2) -> bool:
	return point.distance_squared_to(CENTER) < 114*114 or Rect2(4,222,294,78).has_point(point)

func _draw() -> void:
	var active := _choice and _landed and (is_hovered() or has_focus())
	var hue := PALE if active else (_edge if _landed else GOLD)
	draw_circle(CENTER,108,Color("060e1ab8"),true,-1,true)
	draw_circle(CENTER,107,Color(hue,.95 if active else .56),false,2.5 if active else 1.1,true)
	for i in 40:
		var spoke := Vector2.from_angle(i*TAU/40)
		var long_mark := i % 5 == 0
		draw_line(CENTER+spoke*101,CENTER+spoke*(113 if long_mark else 104),Color(hue,.96 if active else .62),2 if long_mark else 1,true)
	if not _landed: return
	_plaque.border_color = Color(hue,1 if active else .68)
	_plaque.bg_color = Color("293341") if active else Color("0c1420fa")
	draw_style_box(_plaque,Rect2(4,225,294,76))
	draw_line(Vector2(36,261),Vector2(266,261),Color(hue,.34),1)
	if active:
		draw_circle(CENTER,112,Color(hue,.85),false,1.0,true)
		for side in [-1,1]:
			var tip := CENTER+Vector2(side*117,0)
			draw_colored_polygon(PackedVector2Array([tip,tip+Vector2(10*side,6),tip+Vector2(10*side,-6)]),hue)
