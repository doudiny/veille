extends Control
## Une cible circulaire par exemplaire. Le raccord de combat décide des actions.
## La consultation ne transmet que le sort inspecté et sa cible déjà projetée.
const Glyphs = preload("res://veille_visuals/spell_glyphs.gd")
const List = preload("res://src/casting_list_view.gd")
const GOLD := Color("f7cf80")
const LILAC := Color("d1b0ff")
const CENTER := Vector2(32,32)
const RADIUS := 32.0

class Glyph extends Control:
	var model: String
	var delay: int
	var badge_text: String
	var angle := 0.0
	var glow := 0.0
	var burst := false
	var reduced := false
	var aiming := false
	var marked := false

	func _init(entry: Dictionary, index: int) -> void:
		model = entry.id
		delay = entry.delay
		badge_text = str(delay)
		name = "CastGlyph_%d" % entry.instance_id
		mouse_filter = MOUSE_FILTER_STOP
		mouse_default_cursor_shape = CURSOR_HELP
		size = Vector2.ONE*RADIUS*2
		pivot_offset = CENTER
		position = Vector2(2+72*(index%2),2 if index < 2 else 74)

	func _has_point(point: Vector2) -> bool:
		return point.distance_squared_to(CENTER) <= RADIUS*RADIUS

	func _draw() -> void:
		var hue := Glyphs.tint(model)
		var rim := Color.WHITE if marked else GOLD if aiming else LILAC
		draw_circle(CENTER,31,Color("171329f5"),true,-1,true)
		draw_circle(CENTER,29,Color(rim,.32 if marked else .16 if aiming else .06),true,-1,true)
		draw_circle(CENTER,30,rim,false,3 if marked else 1.5,true)
		draw_circle(CENTER,24,Color(hue,.64 if aiming else .47),false,1.2,true)
		# Chaque pourtour tourne autour de son propre glyphe immobile.
		for i in 16:
			var v := Vector2.from_angle(angle+TAU*i/16.0)
			if i%4 == 0:
				var p := CENTER+v*27
				var tangent := v.orthogonal()*2
				draw_colored_polygon(PackedVector2Array([p+v*4,p+tangent,p-v*4,p-tangent]),rim if marked else GOLD)
			else:
				draw_line(CENTER+v*25,CENTER+v*28,Color(rim,.78),1.3,true)
		if marked or glow > 0:
			draw_circle(CENTER,24,Color(hue,.25 if marked else .38*glow),true,-1,true)
		# Le dessin grossit sans agrandir la surface de ciblage.
		var half := 20.0 if reduced else 20.0+glow*(6 if burst else 3)
		Glyphs.paint(self,Rect2(CENTER-Vector2.ONE*half,Vector2.ONE*half*2),model)
		if glow > 0:
			draw_circle(CENTER,half,Color(Color.WHITE,.42*glow),true,-1,true)
			if burst and not reduced:
				for i in 8:
					var v := Vector2.from_angle(i*PI/4)
					var ray := v*(half+glow*(10 if i%2 else 16))
					draw_line(CENTER+v*11,CENTER+ray,Color(GOLD,glow),2,true)
		if burst: return
		var badge := Vector2(15,15)
		draw_circle(badge,8.5,GOLD if marked else Color("101622"),true,-1,true)
		draw_circle(badge,8.5,GOLD,false,1.2,true)
		draw_string(ThemeDB.fallback_font,Vector2(4,20),badge_text,HORIZONTAL_ALIGNMENT_CENTER,22,13,
				Color("101622") if marked else GOLD)

var angle := 0.0
var spells: Array = []
var targeting := false
var targeted_id := -1
var inspected_id := -1
var _glyphs := {}
var _pulses := {}
var _flashes := {}
var _elapsed := 0.0
var _reduced := false
var _list: List
var _away := 0.0
var _pointer := Vector2(-1,-1)

func _init() -> void:
	name = "CastingRing"
	size = Vector2(140,144)
	mouse_filter = MOUSE_FILTER_IGNORE
	focus_entered.connect(_open)
	visibility_changed.connect(_visibility)

func setup(entries: Array, capacity: int, reduced: bool, on_target: Callable) -> void:
	_close()
	for child in get_children():
		remove_child(child)
		child.queue_free()
	_list = null
	_glyphs.clear()
	_pulses.clear()
	_flashes.clear()
	modulate.a = 1
	_reduced = reduced
	if reduced: angle = 0.0
	spells = entries.duplicate(true)
	targeting = false
	targeted_id = -1
	inspected_id = -1
	focus_mode = FOCUS_NONE if spells.is_empty() else FOCUS_ALL
	visible = not spells.is_empty()
	accessibility_name = "Incantations · %d / %d" % [spells.size(),capacity]
	if visible: _list = List.new(spells,capacity)
	for i in spells.size():
		var spell: Dictionary = spells[i]
		var glyph := Glyph.new(spell,i)
		glyph.accessibility_name = _list.rows[i].accessibility_name
		glyph.mouse_entered.connect(_open.bind(spell.instance_id))
		_glyphs[spell.instance_id] = glyph
		add_child(glyph)
	if _list:
		_list.z_index = 8
		_list.hide()
		_list.inspected.connect(_inspected)
		if on_target.is_valid(): _list.inspected.connect(on_target)
		add_child(_list)
	queue_redraw()

func slot_center(instance_id: int) -> Vector2:
	var icon: Glyph = _glyphs.get(instance_id,_flashes.get(instance_id))
	return icon.get_global_rect().get_center() if icon else get_global_rect().get_center()

# Le même test de disque sert au survol et au lâcher, y compris entre deux sorts identiques.
func spell_at(point: Vector2) -> int:
	if not is_visible_in_tree(): return -1
	var local := get_global_transform().affine_inverse()*point
	for key in _glyphs:
		var glyph: Glyph = _glyphs[key]
		if glyph._has_point(local-glyph.position): return key
	return -1

func set_targeting(enabled: bool, hovered: int = -1) -> void:
	var next := hovered if enabled and _glyphs.has(hovered) else -1
	if targeting == enabled and targeted_id == next: return
	targeting = enabled
	targeted_id = next
	if targeting:
		_close()
		focus_mode = FOCUS_NONE
	elif not spells.is_empty():
		focus_mode = FOCUS_ALL
	_refresh()

func _inspected(spell: Dictionary) -> void:
	inspected_id = spell.get("instance_id",-1)
	_refresh()

func _refresh() -> void:
	for key in _glyphs:
		var glyph: Glyph = _glyphs[key]
		glyph.aiming = targeting
		glyph.marked = key == (targeted_id if targeting else inspected_id)
		glyph.mouse_default_cursor_shape = CURSOR_CROSS if targeting else CURSOR_HELP
		glyph.angle = angle
		glyph.queue_redraw()

func set_reduced(value: bool) -> void:
	_reduced = value
	if value:
		angle = 0.0
		_end_motion()
	_refresh()

func is_pulsing(instance_id: int) -> bool:
	return _pulses.has(instance_id)

func is_flashing(instance_id: int) -> bool:
	return _flashes.has(instance_id)

# Appel explicite après résolution. La reprise se contente de setup.
func animate(previous: Array) -> void:
	_end_motion()
	_elapsed = 0.0
	for i in previous.size():
		var old: Dictionary = previous[i]
		var key: int = old.instance_id
		if not _glyphs.has(key):
			var ghost := Glyph.new(old,i)
			ghost.mouse_filter = MOUSE_FILTER_IGNORE
			ghost.angle = angle
			ghost.burst = true
			_flashes[key] = ghost
			add_child(ghost)
			# L’éclat ne doit jamais masquer un autre exemplaire encore sélectionnable.
			if i < spells.size(): move_child(ghost,0)
		elif _glyphs[key].delay < old.delay:
			_pulses[key] = _glyphs[key]
	if not _flashes.is_empty(): show()

func _end_motion() -> void:
	for node in _flashes.values():
		node.hide()
		node.queue_free()
	for node in _pulses.values():
		node.glow = 0.0
		node.queue_redraw()
	_flashes.clear()
	_pulses.clear()
	if spells.is_empty(): hide()
	modulate.a = 1.0

func _motion(delta: float) -> void:
	if _flashes.is_empty() and _pulses.is_empty(): return
	_elapsed += delta
	var t := minf(1,_elapsed/(.14 if _reduced else .34))
	var power := sin(PI*sqrt(t))
	for node in _flashes.values()+_pulses.values():
		node.reduced = _reduced
		node.glow = power
		if node.burst: node.modulate.a = 1-smoothstep(.4,1,t)
		node.queue_redraw()
	if spells.is_empty(): modulate.a = 1.0-smoothstep(.6,1,t)
	if t >= 1.0: _end_motion()

func _process(delta: float) -> void:
	if not is_visible_in_tree(): return
	_motion(delta)
	if not _reduced:
		angle = fposmod(angle+delta*.25,TAU)
		for glyph in _glyphs.values():
			glyph.angle = angle
			glyph.queue_redraw()
	if not _list or not _list.visible: return
	# Couloir de traversée sans panneau invisible qui bloquerait les commandes.
	var hovered := get_viewport().gui_get_hovered_control()
	var origin := get_global_rect().grow(6)
	var dest := _list.get_global_rect().grow(5)
	var bridge := Rect2(dest.position.x,origin.position.y,dest.size.x,dest.end.y-origin.position.y)
	var focused := get_viewport().gui_get_focus_owner()
	if _owns_control(hovered) or _owns_control(focused) or origin.has_point(_pointer) \
			or dest.has_point(_pointer) or bridge.has_point(_pointer):
		_away = 0
	else:
		_away += delta
		if _away > .12: _close()

func _open(key := -1) -> void:
	if targeting or not _list or not is_visible_in_tree(): return
	_away = 0
	if not _list.visible:
		_list.show()
		_list.place_below(get_global_rect())
	_list.inspect(key if _glyphs.has(key) else spells[0].instance_id)

func _close() -> void:
	if not is_instance_valid(_list): return
	_list.clear_highlight()
	_list.hide()

func _visibility() -> void:
	if not is_visible_in_tree(): _close()

func _owns_control(control: Control) -> bool:
	return control == self or (control != null and is_ancestor_of(control))

func _input(event: InputEvent) -> void:
	if targeting or not _list or not is_visible_in_tree(): return
	# Les événements du viewport sont déjà exprimés à l’échelle du jeu.
	# Garder le dernier point reçu, même si la souris n’a pas bougé depuis.
	if event is InputEventMouse:
		_pointer = get_canvas_transform().affine_inverse()*event.position
	elif _list.visible and event.is_action_pressed("ui_cancel"):
		var focused := get_viewport().gui_get_focus_owner()
		if _owns_control(focused): focused.release_focus()
		_close()
		get_viewport().set_input_as_handled()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_MOUSE_EXIT:
		_pointer = Vector2(-1,-1)

func _gui_input(event: InputEvent) -> void:
	if targeting or not _list: return
	var selected := maxi(0,_glyphs.keys().find(inspected_id))
	if event.is_action_pressed("ui_right") or event.is_action_pressed("ui_left"):
		var step := 1 if event.is_action_pressed("ui_right") else -1
		_open(spells[clampi(selected+step,0,spells.size()-1)].instance_id)
		accept_event()
	elif event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_down"):
		_open(spells[selected].instance_id)
		_list.rows[selected].grab_focus()
		accept_event()
