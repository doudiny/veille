extends Control

const Combat = preload("res://src/combat.gd")
const View = preload("res://src/group_view.gd")
const HERO = Rect2(106,115+View.FIELD_SHIFT,320,321)
const IVORY = Color("fff0c8")
const TEAL = Color("80ffe1")
const INK = Color("0a131f")
signal play_requested(card: int, target: String)
signal redirect_requested(target: String)
var fight: Combat
var fan
var buttons := {}
var selected := -1
var held := false
var dragging := false
var press := Vector2.ZERO
var cursor := Vector2.ZERO
var anchor := Vector2.ZERO
var redirect := false
var zones := {}
var _badge := StyleBoxFlat.new()

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 5
	_badge.bg_color = INK
	_badge.set_corner_radius_all(13)

func reset() -> void:
	cancel()
	fan = null
	fight = null
	buttons.clear()
	zones.clear()
	redirect = false

func bind_combat(combat: Combat) -> void:
	fight = combat
	redirect = fight.casting.choice.get("kind") == "target"
	if fight.group:
		for unit in fight.formation.units:
			if unit.hp > 0:
				zones[unit.id] = View.zone(unit.slot,fight.formation.units.size())
	else:
		zones[Combat.Data.WATCHER.id] = View.DUEL_ZONE
	queue_redraw()

func cancel() -> void:
	selected = -1
	held = false
	dragging = false
	cursor = Vector2.ZERO
	if is_instance_valid(fan):
		fan.clear_hover()
	queue_redraw()

func _notification(what: int) -> void:
	if what in [NOTIFICATION_WM_MOUSE_EXIT,NOTIFICATION_WM_WINDOW_FOCUS_OUT]:
		cancel()

func over(point: Vector2) -> String:
	for id in zones:
		if zones[id].has_point(point) and id in fight.living_targets():
			return id
	return ""

func _mode() -> String:
	if fight == null or fight.outcome != Combat.Outcome.ACTIVE or fight.formation.phase:
		return ""
	if redirect:
		return "single_enemy" if fight.casting.choice.get("kind") == "target" else ""
	if selected not in fight.hand or not buttons.has(selected) or buttons[selected].disabled:
		return ""
	return fight.model_for(selected).target

# La surface de prise reste généreuse. La scène éclaire uniquement les
# silhouettes visées, sans tirage pour départager les cibles aléatoires.
func highlighted() -> Array:
	if (selected < 0 and not redirect) or (held and not dragging) or not can_process():
		return []
	var mode := _mode()
	if mode == "":
		return []
	if mode == "self":
		return ["self"] if HERO.has_point(cursor) and fight.hp > 0 else []
	var id := over(cursor)
	if id == "":
		return []
	return [id] if mode == "single_enemy" else fight.living_targets()

func _input(event: InputEvent) -> void:
	if fight == null or not is_visible_in_tree():
		return
	if event.is_action_pressed("ui_cancel") or (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed):
		if selected >= 0 or redirect:
			cancel()
			get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and selected < 0 and not redirect and fan != null:
		fan.handle_key(event)
		return
	if not event is InputEventMouse:
		return
	cursor = event.position
	if selected >= 0 or redirect:
		queue_redraw()
	elif fan != null:
		fan.handle_mouse(event)
	if event is InputEventMouseMotion:
		if held and press.distance_to(cursor) >= 9:
			dragging = true
		return
	if not event is InputEventMouseButton or event.button_index != MOUSE_BUTTON_LEFT:
		return
	# Ouvrir le deck conserve la cible en cours de sélection.
	if not held:
		for shortcut in get_tree().get_nodes_in_group("deck_shortcuts"):
			if shortcut.is_visible_in_tree() and shortcut.get_global_rect().has_point(cursor):
				return
	var id := over(cursor)
	if redirect:
		if event.pressed and not highlighted().is_empty():
			get_viewport().set_input_as_handled()
			redirect_requested.emit(id)
		return
	if event.pressed:
		if selected >= 0:
			var card := selected
			var valid := not highlighted().is_empty()
			cancel()
			get_viewport().set_input_as_handled()
			if valid:
				play_requested.emit(card,id)
			return
		if fan == null:
			return
		var key: int = fan.card_at(cursor)
		if buttons.has(key) and not buttons[key].disabled:
			selected = key
			press = cursor
			anchor = press
			held = true
			fan.focus_card(key)
			get_viewport().set_input_as_handled()
	elif held:
		held = false
		get_viewport().set_input_as_handled()
		var card := selected
		var mode := _mode()
		var moved := dragging or cursor.distance_to(press) >= 9
		if not moved and mode == "single_enemy" and fight.living_targets().size() > 1:
			return
		var valid := mode != "" and (not moved or not highlighted().is_empty())
		cancel()
		if valid:
			play_requested.emit(card,id if moved and mode == "single_enemy" and fight.group else "")

func _draw() -> void:
	if (selected < 0 and not redirect) or (held and not dragging) or _mode() == "":
		return
	var targets := highlighted()
	if not targets.is_empty() and targets[0] != "self":
		var hover := over(cursor)
		var plan := fight.spell_preview(fight.casting.choice.card,hover) if redirect else fight.preview(selected,hover)
		if not plan.is_empty():
			_preview(plan,zones[hover].get_center().x)
	if dragging:
		_arrow(IVORY if targets.is_empty() else TEAL)

func _preview(plan: Dictionary, x: float) -> void:
	var text: String = "%d dégâts" % plan.damage if plan.attack else plan.name
	if plan.has("damage_min"):
		text = "%d–%d dégâts" % [plan.damage_min,plan.damage_max]
	if plan.has("critical"):
		text += " · crit. %d" % plan.critical_damage
	var font := ThemeDB.fallback_font
	var width := ceilf(font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x)+26
	var left := clampf(x-width*0.5,2,1278-width)
	draw_style_box(_badge,Rect2(left,222+View.FIELD_SHIFT,width,26))
	draw_string(font,Vector2(left,241+View.FIELD_SHIFT),text,HORIZONTAL_ALIGNMENT_CENTER,width,15,TEAL)

func _arrow(tint: Color) -> void:
	var mid := (cursor+anchor)*0.5 + Vector2(0,-minf(112,anchor.distance_to(cursor)*0.32))
	var points := PackedVector2Array()
	for i in 33:
		var t := i/32.0
		points.append(anchor.lerp(mid,t).lerp(mid.lerp(cursor,t),t))
	var direction := mid.direction_to(cursor)
	var wing := direction.orthogonal()
	for outline in [true,false]:
		var color := INK if outline else tint
		var width := 9 if outline else 7
		var tip := cursor + direction * (3 if outline else 0)
		draw_polyline(points,color,4.5 if outline else 2.3,true)
		draw_colored_polygon(PackedVector2Array([tip,cursor-direction*16+wing*width,cursor-direction*16-wing*width]),color)
	draw_circle(anchor,4,tint)
