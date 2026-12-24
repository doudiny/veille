extends Control

const Portrait = preload("res://veille_visuals/incarnation_portrait.gd")
const TITLE = preload("res://veille_visuals/Lora_700Bold.ttf")
const GOLD := Color("f4cb89")
const PAPER := Color("fff1d6")
const TEXT := Color("d6e6e9")
const EDGE := Color("405664")
const MINT := Color("88d8c4")
const TILE := Color("182b38")

var selected := ""
var _stats: Dictionary
var _choices: Array[Button] = []
var _close: Button
var _deck: Button
var _artifacts: Button
var _sources: ScrollContainer
var _pending: ScrollContainer
var _source_hint: Label
var _pending_hint: Label
var _heading: Label
var _value: Label

func open(host: Control, data: Dictionary, reduced: bool, on_close: Callable,
		on_deck: Callable, on_artifacts: Callable) -> void:
	name = "IncarnationView"
	process_mode = Node.PROCESS_MODE_ALWAYS
	z_index = 15
	size = Vector2(1280, 720)
	mouse_force_pass_scroll_events = false
	host.add_child(self)
	_label(self, "V E I L L E", Rect2(106, 39, 90, 20), 13, GOLD)
	_label(self, "A B B A Y E", Rect2(213, 39, 160, 20), 13, GOLD)
	_label(self, "Mon incarnation", Rect2(104, 57, 570, 40), 30, PAPER, true)
	_label(self, "Fermer avec P ou Échap", Rect2(840, 46, 273, 42), 15, TEXT).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_close = _button("CloseIncarnation", "×", Rect2(1130, 46, 44, 42), on_close)
	_close.add_theme_font_size_override("font_size", 26)
	_close.accessibility_name = "Fermer la fiche"
	_identity(data, reduced)
	_deck = _button("IncarnationDeck", "Deck", Rect2(121, 615, 152, 42), on_deck)
	_artifacts = _button("IncarnationArtifacts", "Artefacts  ·  %d" % data.artifacts.size(),
		Rect2(283, 615, 172, 42), on_artifacts)
	_stats = data.stats
	_characteristics()
	_effects(data.pending)
	_navigation()
	_choices[0].grab_focus()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("03090dd6"))
	var frame := _style(Color("0e1b26"), Color("617585"))
	frame.shadow_color = Color("03090ec0")
	frame.shadow_size = 14
	draw_style_box(frame, Rect2(80, 27, 1120, 666))
	draw_style_box(_style(Color("132430"), EDGE), Rect2(106, 121, 364, 550))
	draw_colored_polygon(PackedVector2Array([Vector2(189, 43), Vector2(191, 47), Vector2(195, 49),
		Vector2(191, 51), Vector2(189, 55), Vector2(187, 51), Vector2(183, 49), Vector2(187, 47)]), GOLD)
	draw_line(Vector2(106, 106), Vector2(1174, 106), EDGE, 1)

func _identity(data: Dictionary, reduced: bool) -> void:
	var portrait := Portrait.new()
	add_child(portrait)
	portrait.setup(data.race_id, data.class_id, reduced, Vector2(288, 378))
	_centered(data.class_name, 400, 33, 24, PAPER, true)
	_centered("%s   ·   %d PO" % [data.race_name, data.gold], 434, 24, 17, GOLD)
	var health := ProgressBar.new()
	health.show_percentage = false
	health.max_value = data.max_hp
	health.value = data.hp
	health.add_theme_stylebox_override("background", _style(Color("2e454f")))
	health.add_theme_stylebox_override("fill", _style(Color("65bda7")))
	_place(self, health, Rect2(164, 467, 248, 9))
	_centered("%d / %d PV" % [data.hp, data.max_hp], 480, 24, 17, PAPER, true)
	_centered("Passif   ·   " + data.passive_name, 514, 25, 17, GOLD, true)
	var effect := _paragraph(data.passive_text)
	effect.name = "PassiveText"
	effect.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	effect.size = Vector2(332, 64)
	effect.position = Vector2(122, 541)
	add_child(effect)

func _characteristics() -> void:
	_label(self, "CARACTÉRISTIQUES", Rect2(492, 120, 204, 24), 15, GOLD)
	var tip := _label(self, "Sélectionne une valeur pour voir son calcul.", Rect2(702, 120, 472, 24), 16, TEXT)
	tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var group := ButtonGroup.new()
	for key in _stats:
		var stat: Dictionary = _stats[key]
		var i := _choices.size()
		var rect := Rect2(492 + (i % 2) * 346, 153 + floori(i / 2.0) * 55, 336, 47)
		var choice := _button("Stat_" + key, "", rect, _select.bind(key))
		choice.toggle_mode = true
		choice.button_group = group
		choice.focus_entered.connect(_select.bind(key))
		choice.accessibility_name = "%s %d" % [stat.label, stat.value]
		_label(choice, stat.label, Rect2(17, 0, 230, 47), 18, TEXT)
		var number := _label(choice, str(stat.value), Rect2(248, 0, 70, 47), 22, PAPER, true)
		number.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		_choices.append(choice)
	var detail := Panel.new()
	detail.name = "StatDetail"
	var inset := _style(Color("1c303e"))
	inset.border_color = GOLD
	inset.border_width_left = 3
	detail.add_theme_stylebox_override("panel", inset)
	_place(self, detail, Rect2(492, 326, 682, 205))
	_heading = _label(detail, "", Rect2(19, 9, 226, 32), 20, PAPER, true)
	_source_hint = _label(detail, "Défilement  ·  Page haut / bas", Rect2(249, 11, 218, 30), 14, MINT)
	var total := _label(detail, "Total actuel", Rect2(472, 10, 124, 32), 16, GOLD)
	total.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_value = _label(detail, "", Rect2(599, 9, 62, 32), 21, PAPER, true)
	_value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_sources = _scroll(detail, Rect2(19, 49, 642, 143), "Sources")

	for choice in _choices:
		choice.gui_input.connect(_scroll_key.bind(_sources))

func _select(key: String) -> void:
	if key == selected:
		return
	selected = key
	var choice := _choices[_stats.keys().find(key)]
	choice.button_pressed = true
	_artifacts.focus_neighbor_right = _artifacts.get_path_to(choice)
	var stat: Dictionary = _stats[key]
	_heading.text = "Détail · " + stat.label
	_value.text = str(stat.value)
	var rows := _rows(_sources)
	for source in stat.lines:
		var row := HBoxContainer.new()
		rows.add_child(row)
		var origin: String = source.label
		if origin == "Tirage du corps · incarnation":
			origin = "Valeur de départ (tirage)"
		elif origin.begins_with("Peuple · "):
			origin = origin.trim_suffix(" · incarnation")
		row.add_child(_paragraph(origin))
		var amount := _label(row, source.value, Rect2(), 17, PAPER, true)
		amount.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		amount.custom_minimum_size.x = 65

func _effects(pending: Array) -> void:
	var panel := Panel.new()
	panel.name = "PendingEffects"
	panel.add_theme_stylebox_override("panel", _style(Color("101f2b"), EDGE))
	_place(self, panel, Rect2(492, 545, 682, 126))
	_label(panel, "EFFETS EN ATTENTE", Rect2(19, 10, 240, 24), 15, GOLD)
	_pending_hint = _label(panel, "Défilement  ·  Page haut / bas", Rect2(280, 10, 285, 24), 14, MINT)
	_pending = _scroll(panel, Rect2(19, 40, 643, 75), "Effects")
	var rows := _rows(_pending)
	if pending.is_empty():
		rows.add_child(_paragraph("Aucun effet en attente."))
		rows.add_child(_paragraph("Si un effet s’applique plus tard, tu verras ici sa source et le moment prévu."))
	for effect in pending:
		rows.add_child(_paragraph(effect))

# Les zones défilables ne reçoivent le focus que si le texte dépasse le cadre.
func _scroll(parent: Control, rect: Rect2, key: String) -> ScrollContainer:
	var area := ScrollContainer.new()
	area.name = key
	area.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	area.get_v_scroll_bar().focus_mode = FOCUS_NONE
	area.get_v_scroll_bar().visibility_changed.connect(_navigation)
	area.gui_input.connect(_scroll_key.bind(area))
	area.focus_entered.connect(area.queue_redraw)
	area.focus_exited.connect(area.queue_redraw)
	area.draw.connect(func():
		if area.has_focus():
			area.draw_rect(Rect2(Vector2.ZERO, area.size), MINT, false, 2))
	_place(parent, area, rect)
	return area

func _scroll_key(event: InputEvent, area: ScrollContainer) -> void:
	if not event is InputEventKey or not event.pressed or not area.get_v_scroll_bar().visible:
		return
	match event.keycode:
		KEY_PAGEUP: area.scroll_vertical -= int(area.size.y) - 22
		KEY_PAGEDOWN: area.scroll_vertical += int(area.size.y) - 22
		KEY_HOME: area.scroll_vertical = 0
		KEY_END: area.scroll_vertical = int(area.get_v_scroll_bar().max_value)
		_: return
	area.accept_event()

func _rows(area: ScrollContainer) -> VBoxContainer:
	var previous := area.get_node_or_null("Rows")
	if previous:
		area.remove_child(previous)
		previous.queue_free()
	area.scroll_vertical = 0
	var rows := VBoxContainer.new()
	rows.name = "Rows"
	rows.add_theme_constant_override("separation", 4)
	rows.size_flags_horizontal = SIZE_EXPAND_FILL
	area.add_child(rows)
	return rows

func _navigation() -> void:
	if not _pending or not is_visible_in_tree() or not _pending.is_inside_tree():
		return
	_source_hint.visible = _sources.get_v_scroll_bar().visible
	_pending_hint.visible = _pending.get_v_scroll_bar().visible
	var order: Array[Control] = []
	order.append_array(_choices)
	for area in [_sources, _pending]:
		var overflow: bool = area.get_v_scroll_bar().visible
		area.focus_mode = FOCUS_ALL if overflow else FOCUS_NONE
		if overflow:
			order.append(area)
	order.append_array([_deck, _artifacts, _close])
	for i in order.size():
		var item := order[i]
		item.focus_previous = item.get_path_to(order[i - 1])
		item.focus_next = item.get_path_to(order[(i + 1) % order.size()])
		item.focus_neighbor_top = item.focus_previous
		item.focus_neighbor_bottom = item.focus_next
		item.focus_neighbor_left = item.focus_previous
		item.focus_neighbor_right = item.focus_next
	# Les flèches suivent la grille et Tab parcourt les valeurs dans l’ordre du moteur.
	for i in _choices.size():
		var stat := _choices[i]
		var above := _choices[i - 2] if i >= 2 else _close
		var below := order[mini(i + 2, _choices.size())]
		stat.focus_neighbor_top = stat.get_path_to(above)
		stat.focus_neighbor_bottom = stat.get_path_to(below)
		stat.focus_neighbor_left = stat.get_path_to(_artifacts if i % 2 == 0 else _choices[i - 1])
		stat.focus_neighbor_right = stat.get_path_to(_close if i % 2 == 1 else _choices[i + 1])
	_close.focus_neighbor_bottom = _close.get_path_to(_choices[1])
	_artifacts.focus_neighbor_right = _artifacts.get_path_to(_choices[maxi(0, _stats.keys().find(selected))])

func _place(parent: Control, node: Control, rect: Rect2) -> void:
	parent.add_child(node)
	node.position = rect.position
	node.size = rect.size

func _style(fill: Color, stroke := Color.TRANSPARENT) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.set_corner_radius_all(5)
	if stroke.a > 0:
		box.set_border_width_all(1)
		box.border_color = stroke
	return box

func _button(key: String, text: String, rect: Rect2, callback: Callable) -> Button:
	var button := Button.new()
	button.name = key
	button.text = text
	button.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	button.add_theme_font_size_override("font_size", 17)
	button.add_theme_color_override("font_color", PAPER)
	button.add_theme_stylebox_override("normal", _style(TILE, Color("486575")))
	button.add_theme_stylebox_override("hover", _style(Color("273e4b"), GOLD))
	var active := _style(Color("493929"), GOLD)
	button.add_theme_stylebox_override("pressed", active)
	button.add_theme_stylebox_override("hover_pressed", active)
	var outline := _style(Color.TRANSPARENT, MINT)
	outline.set_expand_margin_all(3)
	button.add_theme_stylebox_override("focus", outline)
	button.pressed.connect(callback)
	_place(self, button, rect)
	return button

func _label(parent: Control, text: String, rect: Rect2, px: int, color: Color, title := false) -> Label:
	var label := Label.new()
	label.text = text
	label.mouse_filter = MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", px)
	label.add_theme_color_override("font_color", color)
	if title:
		label.add_theme_font_override("font", TITLE)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_place(parent, label, rect)
	return label

func _paragraph(text: String) -> Label:
	# Activer le retour à la ligne avant le texte et l’entrée dans l’arbre.
	# Le cadre du passif ou la colonne des sources fixe ainsi la largeur utile.
	var label := Label.new()
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = SIZE_EXPAND_FILL
	label.mouse_filter = MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", 16)
	label.add_theme_color_override("font_color", TEXT)
	label.add_theme_constant_override("line_spacing", 0)
	label.text = text
	return label

func _centered(text: String, y: float, height: float, px: int, color: Color, title := false) -> Label:
	var label := _label(self, text, Rect2(122, y, 332, height), px, color, title)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return label
