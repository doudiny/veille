extends PanelContainer
## Infobulle instantanée au survol et au focus clavier. Aucun contrôle ne capte la souris.
const FACE = preload("res://veille_visuals/Lora_700Bold.ttf")
const TITLES := {"common":"Commun", "rare":"Rare", "legendary":"Légendaire", "event":"Événement"}
const TINTS := {"common":Color("d2e6dc"), "rare":Color("94c6ff"), "legendary":Color("ffcf7b"), "event":Color("f3cf8b")}

var plate := StyleBoxFlat.new()
var fields: Array[Label] = []

func _init() -> void:
	name = "ArtifactTip"
	mouse_filter = MOUSE_FILTER_IGNORE
	z_index = 12
	plate.bg_color = Color("0b1922")
	plate.set_border_width_all(1)
	plate.border_width_top = 3
	plate.set_corner_radius_all(5)
	plate.set_content_margin_all(12)
	plate.shadow_color = Color("05091199")
	plate.shadow_size = 5
	add_theme_stylebox_override("panel",plate)
	var column := VBoxContainer.new()
	column.mouse_filter = MOUSE_FILTER_IGNORE
	column.add_theme_constant_override("separation",4)
	add_child(column)
	for i in 4:
		var label := Label.new()
		label.mouse_filter = MOUSE_FILTER_IGNORE
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.custom_minimum_size.x = 310
		label.size.x = 310
		label.add_theme_font_size_override("font_size",[19,13,16,14][i])
		label.add_theme_constant_override("line_spacing",0)
		if i == 0: label.add_theme_font_override("font",FACE)
		fields.append(label)
		column.add_child(label)

func present(lines: PackedStringArray, tint: Color, anchor: Rect2, combat: bool) -> void:
	plate.border_color = tint.darkened(.32)
	var palette := [Color("fff3d7"),tint,Color("ecf0e8"),Color("b8cecb")]
	for i in fields.size():
		fields[i].text = lines[i]
		fields[i].add_theme_color_override("font_color",palette[i])
	show()
	place(anchor,combat)

func place(anchor: Rect2, combat: bool) -> void:
	reset_size()
	var area := get_viewport_rect().grow(-8)
	if combat:
		# À 1 280 × 720 logiques, la plus basse des jauges atteint y = 263
		# et les intentions des groupes y = 253. Le centre dégage les deux camps.
		global_position = Vector2(area.get_center().x-size.x*.5,274).round()
		return
	var left := clampf(anchor.get_center().x-size.x*.5,area.position.x,area.end.x-size.x)
	var top := anchor.end.y+6
	if top+size.y > area.end.y:
		top = anchor.position.y-size.y-6
	global_position = Vector2(left,top).round()
