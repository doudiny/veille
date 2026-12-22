extends RefCounted

# Pastilles indépendantes du décor. Les contrôles conservent leurs raccourcis,
# leurs textes, leurs infobulles et leurs tailles de sélection.
const GOLD := Color("ffcf7f")
const SILVER := Color("cae2df")
const BRONZE := Color("ac8150")
const SLATE := Color("52747c")
const NIGHT := Color("0b1b25ed")
const Card = preload("res://src/card_button.gd")
const Combat = preload("res://src/combat.gd")

# Le voile n'existe que pendant ce choix annulable. Son retrait rend aussitôt
# le clavier et le clic droit au ciblage normal.
class DualityChoice extends ColorRect:
	signal cancelled

	func _input(event: InputEvent) -> void:
		if event.is_action_pressed("ui_cancel") or (event is InputEventMouseButton \
			and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed):
			get_viewport().set_input_as_handled()
			cancelled.emit()

static func duality(frame: Control, ui) -> void:
	var fight: Combat = ui.combat
	var pending := fight.casting.choice
	var model := fight.model_for(pending.card)
	var target: String = Combat.Data.WATCHER.name
	var nameplate := target
	if fight.group:
		var unit := fight.formation.find(pending.target)
		if not unit.is_empty():
			target = "Cible %d" % (unit.slot+1)
			nameplate = target + "  ·  " + Combat.Formation.MODELS[unit.model].name
	var veil := DualityChoice.new()
	veil.name = "DualityChoice"
	veil.position = -ui.page.position
	veil.size = Vector2(1280,720)
	veil.color = Color("040919cc")
	veil.cancelled.connect(ui.cancel_choice)
	frame.add_child(veil)
	var header: Label = ui.label_at(veil,"Choisis l’effet",34,Color("fff0d4"))
	header.add_theme_font_override("font",preload("res://veille_visuals/Lora_700Bold.ttf"))
	header.position.y = 60
	header.size.x = 1280
	var subtitle: Label = ui.label_at(veil,nameplate,17,SILVER)
	subtitle.position.y = 113
	subtitle.size.x = 1280
	for mode in 2:
		var plan := fight.duality_preview(mode)
		var turns: int = plan.get("cast_delay",0)
		var timing := "Maintenant" if turns == 0 else "Dans 1 tour" if turns == 1 else "Dans %d tours" % turns
		var area: bool = plan.target == "all_enemies"
		var face := {"when_text":timing, "target":"Tous les ennemis" if area else target,
			"damage":"%d dégâts" % plan.damage,"header_height":38}
		# Une zone peut inclure plusieurs modificateurs individuels et un seul
		# bonus de bronze. Afficher les extrêmes des projections par ennemi.
		if area and fight.group:
			var hits := []
			for id in fight.living_targets():
				hits.append(fight.plan_instance(Combat.Resolver.delayed(model),pending.card,false,id).damage)
			if hits.size() > 1 and hits.min() != hits.max():
				face.damage = "%d à %d dégâts" % [hits.min(),hits.max()]
		var card := Card.new(plan,false,target,0,model,face)
		card.name = "DualityNow" if mode == 0 else "DualityLater"
		card.position = Vector2(369+294*mode,159)
		card.size = Vector2(248,326+face.header_height)
		card.mouse_default_cursor_shape = Control.CURSOR_ARROW if card.disabled else Control.CURSOR_POINTING_HAND
		card.pressed.connect(ui.choose_card.bind(mode))
		veil.add_child(card)
		var ink := GOLD if mode else Color("92ead5")
		var title := "Incantation" if mode else "Effet immédiat"
		# Le titre et l’illustration font partie de la même surface cliquable.
		var tag: Label = ui.label_at(card,title,18,ink)
		tag.size = Vector2(card.size.x,31)
		tag.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		tag.add_theme_stylebox_override("normal",_plate(NIGHT,ink,6))
		tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if card.disabled:
			var reason: Label = ui.label_at(veil,plan.reason,16,Color("ffb298"))
			reason.position = card.position + Vector2(0,card.size.y+8)
			reason.size.x = card.size.x
		elif mode == 0:
			card.grab_focus()
	var cancel := Button.new()
	cancel.text = "Annuler le choix"
	cancel.position = Vector2(525,590)
	cancel.size = Vector2(230,44)
	_button(cancel,false,10)
	cancel.pressed.connect(ui.cancel_choice)
	veil.add_child(cancel)
	var shortcut: Label = ui.label_at(veil,"Échap ou clic droit",14,SILVER)
	shortcut.position.y = 643
	shortcut.size.x = 1280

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
