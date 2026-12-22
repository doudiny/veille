extends RefCounted

# Pastilles indépendantes du décor. Les contrôles conservent leurs raccourcis,
# leurs textes, leurs infobulles et leurs tailles de sélection.
const GOLD := Color("ffcf7f")
const SILVER := Color("cae2df")
const BRONZE := Color("ac8150")
const SLATE := Color("52747c")
const NIGHT := Color("0b1b25ed")

# Deux colonnes sur les flancs de la main. Le deck porte déjà son emblème.
static func piles(row: VBoxContainer) -> void:
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	for item in row.get_children():
		if item is Label:
			item.text = "Énergie\n" + item.text.trim_prefix("Énergie").strip_edges()
			item.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			item.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			item.custom_minimum_size = Vector2(124, 62)
			item.add_theme_stylebox_override("normal", _plate(Color("271f19fa"), BRONZE, 5))
			item.add_theme_font_override("font", preload("res://veille_visuals/Lora_700Bold.ttf"))
			item.add_theme_font_size_override("font_size", 19)
			item.add_theme_color_override("font_color", GOLD)
			item.add_theme_constant_override("line_spacing", 0)
			item.draw.connect(_energy_pair.bind(item))
		elif item is Button:
			item.custom_minimum_size = Vector2(124, 48)
			item.alignment = HORIZONTAL_ALIGNMENT_RIGHT
			_button(item, false, 8)
			var px := 16
			var font: Font = item.get_theme_font("font")
			while px > 12 and font.get_string_size(item.text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > 88:
				px -= 1
			item.add_theme_font_size_override("font_size", px)
			if not item.text.begins_with("Deck"):
				item.add_theme_color_override("font_color", SILVER)
				item.draw.connect(_pile_icon.bind(item))

static func _pile_icon(button: Button) -> void:
	var center := Vector2(15, roundf(button.size.y * .5))
	button.draw_set_transform(center)
	var take := button.text.begins_with("Pioche")
	var ashes := button.text.begins_with("Épuisées")
	var ink := Color("87d9ca") if take else Color("c4acce") if ashes else Color("eda778")
	if ashes:
		# Une carte consumée, dont s’échappent trois fragments.
		button.draw_polyline([Vector2(-6,-4), Vector2(-6,9), Vector2(6,9), Vector2(6,-2),
			Vector2(1,2), Vector2(0,-3), Vector2(-3,-1), Vector2(-6,-4)], ink, 1.5, true)
		for p in [Vector2(-4,-9), Vector2(1,-7), Vector2(6,-10)]:
			button.draw_rect(Rect2(p, Vector2(2,2)), ink)
	else:
		button.draw_rect(Rect2(-6,-4,12,15), ink, false, 1.4)
		button.draw_rect(Rect2(-3,-1,6,9), Color("22404a"))
		var sign_y := -1 if take else 1
		var tip := Vector2(0, -4 + 7*sign_y)
		button.draw_line(Vector2(0, -4 - 7*sign_y), tip, ink, 2, true)
		button.draw_polyline([tip + Vector2(-4,-4*sign_y), tip, tip + Vector2(4,-4*sign_y)], ink, 2, true)
	button.draw_set_transform(Vector2.ZERO)

static func counters(row: Control) -> void:
	var dense := row.get_child_count() > 6
	for item in row.get_children():
		if item is Label:
			var energy: bool = item.text.begins_with("Énergie")
			var plate := _plate(Color("241d19f2") if energy else NIGHT, BRONZE, 6 if dense else 13)
			item.add_theme_stylebox_override("normal", plate)
			item.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			item.custom_minimum_size.y = 32
			if energy:
				item.add_theme_font_size_override("font_size", 19 if dense else 21)
				item.add_theme_color_override("font_color", GOLD)
				if not dense:
					plate.content_margin_left = 31
					plate.content_margin_right = 31
					item.draw.connect(_spark.bind(item))
		elif item is Button:
			_button(item, false, 5 if dense else 11)
			item.custom_minimum_size.y = maxf(item.custom_minimum_size.y, 32)

static func actions(row: Control) -> void:
	for item in row.get_children():
		if item is Button:
			_button(item, item.text == "Terminer le tour", 9)

static func _button(button: Button, primary: bool, padding: float) -> void:
	var edge := BRONZE if primary else SLATE
	button.add_theme_stylebox_override("normal", _plate(Color("42291bf7") if primary else NIGHT, edge, padding))
	button.add_theme_stylebox_override("hover", _plate(Color("614028") if primary else Color("1d4149"), GOLD if primary else SILVER, padding))
	button.add_theme_stylebox_override("pressed", _plate(Color("08121c"), GOLD, padding))
	button.add_theme_stylebox_override("disabled", _plate(Color("13191eef"), Color("394047"), padding))
	var ring := _plate(Color.TRANSPARENT, GOLD, 0)
	ring.shadow_size = 0
	ring.set_border_width_all(2)
	button.add_theme_stylebox_override("focus", ring)
	if not button.has_theme_color_override("font_color"):
		button.add_theme_color_override("font_color", GOLD if primary else SILVER)
	button.add_theme_color_override("font_hover_color", Color("ffedc4"))
	button.add_theme_color_override("font_focus_color", Color("ffedc4"))
	button.add_theme_color_override("font_disabled_color", Color("8c9fa3"))

static func _plate(fill: Color, edge: Color, padding: float) -> StyleBoxFlat:
	var shape := StyleBoxFlat.new()
	shape.bg_color = fill
	shape.border_color = edge
	shape.set_border_width_all(1)
	shape.set_corner_radius_all(7)
	shape.corner_radius_top_right = 2
	shape.corner_radius_bottom_left = 2
	shape.content_margin_left = padding
	shape.content_margin_right = padding
	shape.content_margin_top = 0
	shape.content_margin_bottom = 0
	shape.shadow_size = 3
	shape.shadow_offset = Vector2(0, 2)
	shape.shadow_color = Color("02060a88")
	return shape

static func _energy_pair(label: Label) -> void:
	_spark(label)
	_spark(label, true)

static func _spark(label: Label, right := false) -> void:
	var center := Vector2(label.size.x - 15 if right else 15, roundf(label.size.y * 0.5))
	var sun := PackedVector2Array()
	for i in 16:
		var radius := 9.5 if i % 4 == 0 else (7.0 if i % 2 == 0 else 4.0)
		sun.append(center + Vector2.UP.rotated(i * TAU / 16) * radius)
	label.draw_colored_polygon(sun, GOLD)
	label.draw_circle(center, 3.2, Color("985322"))
	label.draw_circle(center, 1.6, Color("fff5cd"))
