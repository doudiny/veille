extends Control

const Formation = preload("res://src/formation.gd")
const Board = preload("res://src/group_view.gd")
const Glyph = preload("res://src/intent_icons_view.gd")
const LORA = preload("res://veille_visuals/Lora_700Bold.ttf")
const INK := Color("241b1b")
const HONEY := Color("ffd38d")
const PAPER := Color("f9eac1")
const EDGE := Color("100f13")

var side_tail := false

# Même information sur la silhouette et le cartouche, avant la première mort.
# La zone de survol laisse la visée et les clics au système de ciblage.
class TwinHint extends PanelContainer:
	var aim

	func _init(targeting) -> void:
		aim = targeting
		add_theme_stylebox_override("panel", StyleBoxEmpty.new())

	func _get_tooltip(_at_position: Vector2) -> String:
		return "" if aim.selected >= 0 or aim.redirect else tooltip_text

	func _make_custom_tooltip(for_text: String) -> Object:
		if for_text.is_empty():
			return null
		var box := PanelContainer.new()
		var skin := StyleBoxFlat.new()
		skin.bg_color = Color("0b1922")
		skin.border_color = Color("c5935c")
		skin.set_border_width_all(1)
		skin.set_corner_radius_all(5)
		skin.set_content_margin_all(8)
		box.add_theme_stylebox_override("panel", skin)
		var column := VBoxContainer.new()
		column.add_theme_constant_override("separation", 6)
		box.add_child(column)
		for section in for_text.split("\n\n", false):
			var label := Label.new()
			label.add_theme_font_size_override("font_size", 15)
			label.add_theme_constant_override("line_spacing", 1)
			label.add_theme_color_override("font_color", HONEY if section.begins_with("Si le ") else Color("f2f4ed"))
			label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			label.custom_minimum_size.x = 376
			label.size.x = label.custom_minimum_size.x
			label.text = section
			column.add_child(label)
		return box

static func _twin_hint(model: String, models: Dictionary) -> String:
	if model == "scribe":
		return "Si le Scribe tombe, le Raturier déchire le registre.\n+2 Rage et 10 armure, puis Entaille · %d dégâts." % [models.eraser.actions.cleave.damage + 2]
	var sentence: Dictionary = models.scribe.actions.sentence
	return "Si le Raturier tombe, le Scribe déchire le registre.\n+2 Rage et 10 armure, puis Accusation.\nUne Malédiction rejoint ta défausse.\nEnsuite, Sentence · %d dégâts et %d armure." % [sentence.damage + 2, sentence.block]

# La formation fournit le texte et le détail déjà calculés. Le dessin ne
# consulte ni les intentions suivantes ni les tirages du combat.
static func present(ui, frame: Control, id: String, zone: Rect2, title: String,
		life: String, marks: String, intent: String, guide: String, tooltip: String,
		plan: Dictionary, active := false) -> void:
	var unit: Dictionary = ui.combat.formation.find(id) if ui.combat.group else {}
	# Les colonnes réservées aux invocations existent dès le premier tour.
	var count := Board.placement(unit,ui.combat.formation.units.size()).y if ui.combat.group else 1
	var limit := 390.0 if count == 1 else minf(326, floorf(828.0 / count) - 10)
	var twins: bool = ui.combat.group and ui.combat.formation.encounter == "twins"
	var hint := ""
	if twins and ui.combat.living_targets().size() == 2:
		var field = ui.combat.formation
		hint = _twin_hint(field.find(id).model, field.models)
		if not field.phase and ui.combat.hp > 0:
			var hover := TwinHint.new(ui.aim)
			hover.name = "TwinHint_" + id
			hover.tooltip_text = hint
			hover.accessibility_name = hint
			hover.mouse_filter = MOUSE_FILTER_PASS
			hover.position = zone.position + Vector2(0, 108) - ui.page.position
			hover.size = Vector2(zone.size.x, zone.size.y - 108)
			frame.add_child(hover)
	var panel: PanelContainer = TwinHint.new(ui.aim) if twins else PanelContainer.new()
	panel.name = "Intent_" + id
	if not twins:
		panel.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	frame.add_child(panel)

	var font := panel.get_theme_default_font()
	var width := minf(limit, maxf(164, _length(LORA, title, 16) + 30))
	var identity := Control.new()
	identity.name = "Identity"
	identity.mouse_filter = MOUSE_FILTER_IGNORE
	panel.add_child(identity)

	var stacked := not marks.is_empty()
	var heading := 0.0
	if not title.is_empty():
		heading = 56 if stacked else 42
		width = minf(limit, maxf(width, _length(font, marks, 13) + 22))
		tooltip += "\n" + life + ("  ·  " + marks if stacked else "")
	if not hint.is_empty():
		tooltip += "\n\n" + hint
	panel.tooltip_text = tooltip
	panel.accessibility_name = tooltip

	var lines := _lines(intent, guide, limit - 49)
	var main_px := 18 if lines[1].is_empty() else 15
	var needed := maxf(_length(LORA, lines[0], main_px), _length(font, lines[1], 13))
	var paper_width := minf(limit, maxf(150, needed + 55))
	var body := 40.0 if stacked else 46.0 if title.is_empty() else 43.0
	var bubble := new()
	bubble.name = "Bubble"
	bubble.mouse_filter = MOUSE_FILTER_IGNORE
	bubble.size = Vector2(paper_width, body + 11)
	identity.add_child(bubble)
	width = maxf(width, paper_width)
	panel.size = Vector2(width, heading + bubble.size.y)
	panel.position = Vector2(roundf(zone.get_center().x - width * .5), zone.position.y - 1) - ui.page.position
	if title.is_empty():
		# Le Guetteur du duel occupe toute la hauteur, coiffe comprise.
		bubble.side_tail = true
		panel.position = Vector2(zone.position.x + 62 - width, zone.position.y + 31) - ui.page.position
	if heading > 0:
		identity.draw.connect(_ribbon.bind(identity, heading - 2, active))
		_label(identity, title, Rect2(12, 0, width - 24, 19), 16, HONEY if active else Color("fff0ce"), LORA)
		_group_life(identity, unit, width, font)
		if stacked:
			_label(identity, marks, Rect2(8, 36, width - 16, 16), 13, Color("ffbeb2"), font)

	bubble.position = Vector2(roundf((width - paper_width) * .5), heading)
	var icon := Glyph.new()
	icon.name = "Glyph"
	icon.symbol = Glyph.key(intent, plan)
	icon.mouse_filter = MOUSE_FILTER_IGNORE
	bubble.add_child(icon)
	icon.size = Vector2(28, 28)
	icon.position = Vector2(9, roundf(body * .5 - 14))
	var first := Rect2(39, 0, paper_width - 49, body)
	if not lines[1].is_empty():
		first.position.y = (body - 38) * .5
		first.size.y = 21
		var second := Rect2(first.position.x, first.position.y + 20, first.size.x, 17)
		_label(bubble, lines[1], second, 13, Color("583320"), font)
	_label(bubble, lines[0], first, main_px, INK, LORA)

# Même repère pour le héros, le duel et les groupes. Le texte suit les
# dimensions données par chaque cartouche, même quand la jauge est vide.
static func life_bar(parent: Control, current: int, maximum: int, friendly := false) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.name = "LifeBar"
	bar.mouse_filter = MOUSE_FILTER_IGNORE
	bar.show_percentage = false
	bar.max_value = maximum
	bar.value = current
	var color := Color("358e82") if friendly else Color("bd5843")
	bar.add_theme_stylebox_override("background", _gauge_skin(Color("263843")))
	bar.add_theme_stylebox_override("fill", _gauge_skin(color))
	parent.add_child(bar)
	var text := Label.new()
	text.text = "%d / %d PV" % [current, maximum]
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	text.mouse_filter = MOUSE_FILTER_IGNORE
	text.add_theme_font_size_override("font_size", 13)
	text.add_theme_color_override("font_color", Color("fff7de"))
	text.add_theme_color_override("font_outline_color", Color("151421"))
	text.add_theme_constant_override("outline_size", 3)
	bar.add_child(text)
	text.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	bar.accessibility_name = text.text
	return bar

static func _gauge_skin(color: Color) -> StyleBoxFlat:
	var skin := StyleBoxFlat.new()
	skin.bg_color = color
	skin.set_corner_radius_all(4)
	return skin

static func _group_life(parent: Control, unit: Dictionary, width: float, font: Font) -> void:
	var bar := life_bar(parent, unit.hp, Formation.MODELS[unit.model].max_hp)
	var available := width - 16
	bar.position = Vector2(8, 19)
	if unit.block > 0:
		var caption := "Arm. %d" % unit.block
		var badge := _length(font, caption, 12) + 8
		var armor := _label(parent, caption, Rect2(width - 8 - badge, 19, badge, 18),
				12, Color("d7edff"), font)
		armor.name = "Armor"
		armor.add_theme_stylebox_override("normal", _gauge_skin(Color("315474")))
		available -= badge + 4
	bar.size = Vector2(available, 18)

static func _length(font: Font, text: String, px: int) -> float:
	return ceilf(font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x)

static func _lines(intent: String, guide: String, space: float) -> PackedStringArray:
	var lines := PackedStringArray([intent, guide])
	if _length(LORA, intent, 15) <= space:
		return lines
	# Sur une rangée serrée, mettre l’effet secondaire sous la frappe.
	# S’il existe déjà une consigne, conserver les valeurs, le nom du
	# geste restant disponible en entier dans l’infobulle.
	var split := intent.find(" · ")
	if split > 0:
		var left := intent.left(split).strip_edges()
		var right := intent.substr(split + 3).strip_edges()
		if guide.is_empty():
			lines[0] = left
			lines[1] = right
		elif "  ·  " in intent and not intent.begins_with("???"):
			lines[0] = right
	elif guide.is_empty() and " → " in intent:
		lines[0] = intent.get_slice(" → ", 0)
		lines[1] = "→ " + intent.get_slice(" → ", 1)
	return lines

static func _label(parent: Control, text: String, box: Rect2, px: int, tint: Color, font: Font) -> Label:
	var item := Label.new()
	item.text = text
	item.mouse_filter = MOUSE_FILTER_IGNORE
	item.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	item.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	item.add_theme_color_override("font_color", tint)
	item.add_theme_font_override("font", font)
	while px > 12 and _length(font, text, px) > box.size.x:
		px -= 1
	item.add_theme_font_size_override("font_size", px)
	item.clip_text = true
	item.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	parent.add_child(item)
	item.size = box.size
	item.position = box.position.round()
	return item

static func _ribbon(node: Control, h: float, active: bool) -> void:
	var w := node.size.x
	var rim := HONEY if active else Color("689197")
	var path := PackedVector2Array([Vector2(1, 6), Vector2(8, 0), Vector2(w-8, 0), Vector2(w-1, 6),
			Vector2(w-1, h-6), Vector2(w-8, h), Vector2(8, h), Vector2(1, h-6), Vector2(1, 6)])
	node.draw_colored_polygon(path.slice(0, -1), Color("0a1722ed"))
	node.draw_polyline(path, rim, 2 if active else 1, true)
	for x in [8, w-8]:
		node.draw_circle(Vector2(x, 8), 1.6, rim)

func _draw() -> void:
	var w := size.x
	var h := size.y - 11
	var c := w - 42 if side_tail else roundf(w * .5)
	# Contour encré à main levée. Les irrégularités restent fixes au survol.
	var outline := PackedVector2Array([
		Vector2(2, 13), Vector2(5, 7), Vector2(11, 4), Vector2(23, 2),
		Vector2(.32*w, 2.6), Vector2(.66*w, 1.6), Vector2(w-22, 2.5),
		Vector2(w-10, 4), Vector2(w-5, 8), Vector2(w-2, 16), Vector2(w-2.5, h-14),
		Vector2(w-5, h-8), Vector2(w-11, h-4), Vector2(w-23, h-2),
		Vector2(c+14 if side_tail else c+10, h-1), Vector2(c+17 if side_tail else c+5, h+4),
		Vector2(c+24 if side_tail else c-4, h+9),
		Vector2(c+5 if side_tail else c-1, h+5), Vector2(c-4, h-1), Vector2(.28*w, h-2),
		Vector2(18, h-1.5), Vector2(9, h-4), Vector2(4, h-9), Vector2(1.5, h-18)
	])
	draw_set_transform(Vector2(0, 3))
	draw_colored_polygon(outline, Color("08061280"))
	draw_set_transform(Vector2.ZERO)
	draw_colored_polygon(outline, PAPER)
	var worn := Color("cfac74")
	draw_polyline([Vector2(6, h-10), Vector2(12, h-6), Vector2(21, h-4), Vector2(c-6, h-4)], worn, 2.4, true)
	draw_polyline([Vector2(w-6, h-12), Vector2(w-12, h-7), Vector2(w-25, h-4), Vector2(c+14 if side_tail else c+10, h-4)], worn, 2, true)
	draw_line(Vector2(19, 5), Vector2(.57*w, 4), Color("fffae6"), 1.8, true)
	for i in 3:
		draw_line(Vector2(w-19+i*3, 4), Vector2(w-21+i*3, 8-i*.5), worn, 1, true)
		draw_line(Vector2(12+i*3, h-9), Vector2(10+i*3, h-5), Color("9c713d"), 1, true)
	outline.append(outline[0])
	draw_polyline(outline, EDGE, 2.7, true)
