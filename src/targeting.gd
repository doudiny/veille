extends Control

const Combat = preload("res://src/combat.gd")
const View = preload("res://src/group_view.gd")
const HERO = Rect2(106,115,320,321)
const IVORY = Color("fff0c8")
const TEAL = Color("80ffe1")
const INK = Color("0a131f")
signal play_requested(card: int, target: String)
signal redirect_requested(target: String)
var fight: Combat
var buttons := {}
var selected := -1
var held := false
var dragging := false
var press := Vector2.ZERO
var cursor := Vector2.ZERO
var anchor := Vector2.ZERO
var redirect := false
var zones := {}

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 5

func reset() -> void:
	cancel()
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
		zones[Combat.Data.WATCHER.id] = Rect2(775,111,409,326)
	queue_redraw()

func cancel() -> void:
	selected = -1
	held = false
	dragging = false
	queue_redraw()

func _notification(what: int) -> void:
	if what in [NOTIFICATION_WM_MOUSE_EXIT,NOTIFICATION_WM_WINDOW_FOCUS_OUT]:
		cancel()

func over(point: Vector2) -> String:
	for id in zones:
		if zones[id].has_point(point):
			return id
	return ""

func _input(event: InputEvent) -> void:
	if fight == null or not is_visible_in_tree():
		return
	if event.is_action_pressed("ui_cancel") or (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed):
		if selected >= 0:
			cancel()
			get_viewport().set_input_as_handled()
		return
	if not event is InputEventMouse:
		return
	cursor = event.position
	if selected >= 0 or redirect:
		queue_redraw()
	if event is InputEventMouseMotion:
		if held and press.distance_to(cursor) >= 9:
			dragging = true
		return
	if not event is InputEventMouseButton or event.button_index != MOUSE_BUTTON_LEFT:
		return
	# Ouvrir le deck conserve la cible en cours de sélection.
	var hovered := get_viewport().gui_get_hovered_control()
	if not held and hovered != null and hovered.is_in_group("deck_shortcuts") and hovered.get_global_rect().has_point(cursor):
		return
	var id := over(cursor)
	if redirect:
		if event.pressed and id != "":
			get_viewport().set_input_as_handled()
			redirect_requested.emit(id)
		return
	if event.pressed:
		if selected >= 0:
			var card := selected
			cancel()
			get_viewport().set_input_as_handled()
			if id != "":
				play_requested.emit(card,id)
			return
		for key in buttons:
			var button: Button = buttons[key]
			var viewport := button.get_parent().get_parent()
			if viewport is ScrollContainer and not viewport.get_global_rect().has_point(cursor): continue
			if not button.disabled and button.get_global_rect().has_point(cursor):
				selected = key
				press = cursor
				anchor = button.get_global_rect().get_center()
				held = true
				get_viewport().set_input_as_handled()
				return
	elif held:
		held = false
		get_viewport().set_input_as_handled()
		var card := selected
		var mode: String = fight.model_for(card).target
		var moved := dragging or cursor.distance_to(press) >= 9
		if not moved and mode == "single_enemy" and zones.size() > 1:
			return
		cancel()
		if moved and ((mode == "self" and not HERO.has_point(cursor)) or (mode != "self" and id == "")):
			return
		play_requested.emit(card,id if moved and mode == "single_enemy" and fight.group else "")

func _draw() -> void:
	if fight == null or (selected < 0 and not redirect) or (held and not dragging):
		return
	var mode: String = "single_enemy" if redirect else fight.model_for(selected).target
	var hover := over(cursor)
	var own := mode == "self"
	var valid := HERO.has_point(cursor) if own else hover != ""
	var areas := {"self":HERO} if own else zones
	for key in areas:
		var area: Rect2 = areas[key]
		var lit: bool = valid and (own or key == hover or mode != "single_enemy")
		var x := area.get_center().x
		var half := minf(area.size.x*0.4,96)
		var tint := TEAL if lit else IVORY
		draw_line(Vector2(x-half,429),Vector2(x+half,429),INK,8)
		draw_line(Vector2(x-half,429),Vector2(x+half,429),tint,4 if lit else 2)
		if lit:
			draw_rect(area.grow(-2),Color(TEAL,0.08))
			draw_rect(area.grow(-2),tint,false,2)
			draw_colored_polygon(PackedVector2Array([Vector2(x-8,211),Vector2(x+8,211),Vector2(x,220)]),tint)
	if selected >= 0:
		draw_rect(buttons[selected].get_global_rect().grow(-1),IVORY,false,3)
	if valid and not own:
		var plan := fight.spell_preview(fight.casting.choice.card,hover) if redirect else fight.preview(selected,hover)
		var text: String = "%d dégâts" % plan.damage if plan.attack else plan.name
		if plan.has("damage_min"):
			text = "%d–%d dégâts" % [plan.damage_min,plan.damage_max]
		if plan.has("critical"):
			text += " · crit. %d" % plan.critical_damage
		var x := clampf(zones[hover].get_center().x,98,1182)
		draw_rect(Rect2(x-96,222,192,26),INK)
		draw_string(ThemeDB.fallback_font,Vector2(x-96,241),text,HORIZONTAL_ALIGNMENT_CENTER,192,15,TEAL)
	if dragging:
		_arrow(TEAL if valid else IVORY,valid)

func _arrow(tint: Color, valid: bool) -> void:
	var mid := (cursor+anchor)*0.5 + Vector2(0,-minf(112,anchor.distance_to(cursor)*0.32))
	var points := PackedVector2Array()
	for i in 33:
		var t := i/32.0
		points.append(anchor.lerp(mid,t).lerp(mid.lerp(cursor,t),t))
	var direction := mid.direction_to(cursor)
	var wing := direction.orthogonal()
	for outline in [true,false]:
		var color := INK if outline else tint
		var width := (13 if valid else 9) + (3 if outline else 0)
		var tip := cursor + direction * (4 if outline else 0)
		draw_polyline(points,color,8 if outline else 4,true)
		draw_colored_polygon(PackedVector2Array([tip,cursor-direction*23+wing*width,cursor-direction*23-wing*width]),color)
	draw_circle(anchor,6,tint)
