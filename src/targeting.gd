extends Control

const Combat = preload("res://src/combat.gd")
const View = preload("res://src/group_view.gd")
const Ring = preload("res://src/casting_ring_view.gd")
const HERO = Rect2(106,115+View.FIELD_SHIFT,320,321)
const IVORY = Color("fff0c8")
const TEAL = Color("80ffe1")
const INK = Color("0a131f")
signal play_requested(card: int, target: String)
signal redirect_requested(target: String)
signal spell_requested(card: int, instance_id: int)
signal spell_cancelled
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
var spell_targets := []
var spell_scope: Ring
var spell_notice: Control
var spell_summary := Rect2(432,94,416,48)
var _hovered_spell := -1
var _pressed_spell := -1
var zones := {}
var _badge := StyleBoxFlat.new()

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 5
	_badge.bg_color = INK
	_badge.set_corner_radius_all(13)

func reset() -> void:
	spell_scope = null
	spell_notice = null
	cancel()
	fan = null
	fight = null
	buttons.clear()
	zones.clear()
	redirect = false
	spell_targets = []

func bind_combat(combat: Combat) -> void:
	fight = combat
	redirect = fight.casting.choice.get("kind") == "target"
	if _choosing_spell(): _mark_spell(-1)
	if fight.group:
		for unit in fight.formation.units:
			if unit.hp > 0:
				zones[unit.id] = View.unit_zone(unit,fight.formation.units.size())
	else:
		zones[Combat.Data.WATCHER.id] = View.DUEL_ZONE
	queue_redraw()

func cancel() -> void:
	if is_instance_valid(spell_scope):
		spell_scope.set_targeting(_choosing_spell())
	if is_instance_valid(spell_notice): spell_notice.show()
	_pressed_spell = -1
	_hovered_spell = -1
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
	if fight.needs_spell_target(selected): return "spell"
	return fight.model_for(selected).target

# La surface de prise reste généreuse. La scène éclaire uniquement les
# silhouettes visées, sans tirage pour départager les cibles aléatoires.
func highlighted() -> Array:
	if can_process() and selected < 0 and not spell_targets.is_empty():
		return spell_targets
	return _play_targets()

func _play_targets() -> Array:
	if (selected < 0 and not redirect) or (held and not dragging) or not can_process():
		return []
	var mode := _mode()
	if mode in ["","spell"]:
		return []
	if mode == "self":
		return ["self"] if HERO.has_point(cursor) and fight.hp > 0 else []
	var id := over(cursor)
	if id == "":
		return []
	return [id] if mode == "single_enemy" else fight.living_targets()

func _choosing_spell() -> bool:
	return fight != null and fight.casting.choice.get("kind") == "accelerate"

func _spell_at(point: Vector2) -> int:
	if not is_instance_valid(spell_scope) or not spell_scope.is_visible_in_tree(): return -1
	return spell_scope.spell_at(point)

func _mark_spell(id: int) -> void:
	_hovered_spell = id
	if is_instance_valid(spell_notice): spell_notice.visible = id < 0
	if is_instance_valid(spell_scope):
		spell_scope.set_targeting(true,id)
	queue_redraw()

func _cancel_action(event: InputEvent) -> bool:
	return event.is_action_pressed("ui_cancel") or (event is InputEventMouseButton and
			event.button_index == MOUSE_BUTTON_RIGHT and event.pressed)

# Le premier clic a ouvert un choix sauvegardable. Seuls les cercles valident
# le sort, les autres commandes (deck, retour et annulation) restent accessibles.
func _spell_input(event: InputEvent) -> void:
	if _cancel_action(event):
		get_viewport().set_input_as_handled()
		spell_cancelled.emit()
		return
	if event is InputEventMouse:
		var id := _spell_at(event.position)
		if id != _hovered_spell: _mark_spell(id)
		if not event is InputEventMouseButton or event.button_index != MOUSE_BUTTON_LEFT: return
		if event.pressed:
			_pressed_spell = id
			if id >= 0: get_viewport().set_input_as_handled()
		elif _pressed_spell >= 0:
			get_viewport().set_input_as_handled()
			var same := id == _pressed_spell
			_pressed_spell = -1
			if same: spell_requested.emit(fight.casting.choice.card,id)
		return
	if not event is InputEventKey or not event.pressed: return
	var entries := fight.casting.entries
	if entries.is_empty(): return
	var index := 0
	for i in entries.size():
		if entries[i].instance_id == _hovered_spell: index = i
	if event.is_action_pressed("ui_accept"):
		var focus := get_viewport().gui_get_focus_owner()
		if focus is Button and not focus.disabled: return
		get_viewport().set_input_as_handled()
		spell_requested.emit(fight.casting.choice.card, entries[index].instance_id)
		return
	var stride := 0
	if event.is_action_pressed("ui_right"): stride = 1
	elif event.is_action_pressed("ui_left"): stride = -1
	elif event.is_action_pressed("ui_down"): stride = 2
	elif event.is_action_pressed("ui_up"): stride = -2
	if stride == 0: return
	# Après Tab, Entrée doit confirmer le cercle indiqué par les flèches.
	get_viewport().gui_release_focus()
	get_viewport().set_input_as_handled()
	if absi(stride) == 2 and entries.size() < 3: stride = signi(stride)
	var next := posmod(index + stride,entries.size())
	_mark_spell(entries[next].instance_id)

func _input(event: InputEvent) -> void:
	if fight == null or not is_visible_in_tree():
		return
	if _choosing_spell():
		_spell_input(event)
		return
	if event is InputEventKey and is_instance_valid(spell_scope):
		var focused := get_viewport().gui_get_focus_owner()
		if focused == spell_scope or (focused and spell_scope.is_ancestor_of(focused)): return
	if _cancel_action(event):
		if selected >= 0 or redirect:
			cancel()
			get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and selected < 0 and not redirect and fan != null:
		fan.handle_key(event)
		return
	if not event is InputEventMouse:
		return
	# Le survol explicatif ne doit jamais valider un reciblage en attente.
	if is_instance_valid(spell_scope) and spell_scope.is_visible_in_tree() and not held:
		var list := spell_scope.get_node_or_null("CastingList") as Control
		if list and (spell_scope.get_global_rect().has_point(event.position) or (
				list.is_visible_in_tree() and list.get_global_rect().has_point(event.position))):
			# Un saut direct depuis un ennemi ne traverse pas forcément le sol.
			# Seule la ligne inspectée peut encore éclairer une cible.
			cursor = Vector2.ZERO
			queue_redraw()
			return
	cursor = event.position
	if selected >= 0 or redirect:
		queue_redraw()
	elif fan != null:
		fan.handle_mouse(event)
	if event is InputEventMouseMotion:
		if held and press.distance_to(cursor) >= 9:
			dragging = true
		if dragging and _mode() == "spell":
			_mark_spell(_spell_at(cursor))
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
		if event.pressed and not _play_targets().is_empty():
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
		if moved and mode == "spell":
			var spell := _spell_at(cursor)
			cancel()
			if spell >= 0: spell_requested.emit(card,spell)
			return
		if not moved and mode == "single_enemy" and fight.living_targets().size() > 1:
			return
		var valid := mode != "" and (not moved or not highlighted().is_empty())
		cancel()
		if valid:
			play_requested.emit(card,id if moved and mode == "single_enemy" and fight.group else "")

func _draw_spell() -> void:
	if _hovered_spell >= 0 and is_instance_valid(spell_scope):
		for row in spell_scope.spells:
			if row.instance_id != _hovered_spell: continue
			var font := ThemeDB.fallback_font
			var title := "%s · %d tour%s" % [row.name,row.delay,"s" if row.delay > 1 else ""]
			var detail := "%s · %s" % [row.effect,row.target]
			# Entre la barre des artefacts et les intentions, hors de la flèche.
			draw_style_box(_badge,spell_summary)
			var width := spell_summary.size.x - 20
			if font.get_string_size(detail,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x > width:
				detail = detail.replace("D20 automatique","D20")
			draw_string(font,spell_summary.position+Vector2(10,20),title,HORIZONTAL_ALIGNMENT_CENTER,width,16,IVORY)
			draw_string(font,spell_summary.position+Vector2(10,39),detail,HORIZONTAL_ALIGNMENT_CENTER,width,14,TEAL)
			break
	if dragging:
		_arrow(TEAL if _hovered_spell >= 0 else IVORY)

func _draw() -> void:
	if _choosing_spell() or (dragging and _mode() == "spell"):
		_draw_spell()
		return
	if (selected < 0 and not redirect) or (held and not dragging) or _mode() == "":
		return
	if redirect and not spell_targets.is_empty(): return
	var targets := _play_targets()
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
