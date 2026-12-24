extends Control

# Un même espace logique pour le registre illustré et le tracé de secours.
# La seule donnée de jeu reçue est la projection publique en lecture seule.
signal node_requested(id: String)
signal node_hovered(id: String)

const Camera = preload("res://src/route_camera.gd")
const PanelArt = preload("res://src/route_panel.gd")
const DRAG_THRESHOLD := 8.0
const REVEAL_TIME := 0.60

var camera := Camera.new()
var model := {}
var coords := {}
var places := {}
var targets := {}
var field := 1032.0
var gap := 0.0
var zoom := true
var legend := true
var hot := ""
var reduced := false
var mist_time := 0.0
var reveal := 1.0
var _panel := PanelArt.new()
var _memory := {}
var _press := Vector2.ZERO
var _origin := 0.0
var _tracking := false
var _dragging := false
var _candidate := ""
var _xs := {}

func _ready() -> void:
	clip_contents = true
	mouse_filter = MOUSE_FILTER_STOP
	mouse_force_pass_scroll_events = false
	_panel.setup(self)
	resized.connect(_configure)

func present_map(value: Dictionary, quiet := false, memory := {}) -> void:
	_cancel_gesture()
	_inspect("")
	for button in targets.values():
		remove_child(button)
		button.queue_free()
	targets.clear()
	places.clear()
	model = value
	reduced = quiet
	_memory = memory
	var same_step: bool = _memory.get("step",-1) == model.step
	zoom = _memory.get("zoom",true) if same_step else true
	legend = _memory.get("legend",true)
	reveal = 0.0 if not reduced and _memory.get("step",-1) == model.step-1 and model.step > 0 else 1.0
	var saved_offset: float = _memory.get("offset",0.0)
	for n in model.nodes:
		places[n.id] = n
		if n.icon == "unknown" or (n.state in ["fog","closed"] and n.icon != "boss"): continue
		var b := Button.new()
		b.name = "Route_"+n.id
		b.accessibility_name = n.label
		b.flat = true
		for style in ["normal","pressed","hover","hover_pressed","focus","disabled"]:
			b.add_theme_stylebox_override(style,StyleBoxEmpty.new())
		b.mouse_entered.connect(_inspect.bind(n.id))
		b.mouse_exited.connect(_leave.bind(n.id))
		if n.state == "available":
			b.mouse_default_cursor_shape = CURSOR_POINTING_HAND
			b.focus_entered.connect(_inspect.bind(n.id))
			b.focus_exited.connect(_leave.bind(n.id))
			b.pressed.connect(_activate.bind(n.id))
		else:
			b.focus_mode = FOCUS_NONE
		targets[n.id] = b
		add_child(b)
	_configure()
	if same_step and zoom:
		_scroll(saved_offset-camera.offset)
	set_process(not reduced)

func _process(delta: float) -> void:
	if model.is_empty(): return
	mist_time += delta
	reveal = minf(1.0,reveal + delta / REVEAL_TIME)
	queue_redraw()

func _configure() -> void:
	if not is_node_ready() or model.is_empty() or size.y < 100: return
	field = size.x - 248.0
	camera.configure(size.y,model.total_steps,model.step,zoom)
	gap = camera.gap
	# Un même axe X dans les deux vues. Le décalage de chaque rang est
	# indépendant de la brume et du contenu encore caché.
	var rows := {}
	for n in model.nodes:
		if not rows.has(n.rank): rows[n.rank] = []
		rows[n.rank].append(n)
	_xs.clear()
	for row in rows.values():
		row.sort_custom(func(a,b): return a.x < b.x)
		var left := 60.0
		for i in row.size():
			var x: float = field * lerpf(.113,.887,row[i].x)
			_xs[row[i].id] = clampf(x,left,field-60-(row.size()-1-i)*64)
			left = _xs[row[i].id]+64
	_panel.layout(self)
	_position_nodes()

func _position_nodes() -> void:
	coords.clear()
	for n in model.nodes:
		var p := Vector2(_xs[n.id],camera.y(n.rank))
		coords[n.id] = p
		if not targets.has(n.id): continue
		var b: Button = targets[n.id]
		var side := 54.0 if zoom else 34.0
		b.size = Vector2(side,side)
		b.position = p - b.size*.5
		b.visible = p.y >= side*.5 and p.y <= size.y-side*.5
		if not b.visible and n.id == hot: _inspect("")
	_memory.merge({"step":model.step,"legend":legend,"zoom":zoom,"offset":camera.offset},true)
	queue_redraw()

func toggle_legend() -> void:
	legend = not legend
	_memory.legend = legend
	_panel.layout(self)
	queue_redraw()

func toggle_zoom() -> void:
	_switch_view(not zoom)

func recenter() -> void:
	_switch_view(true)

func _switch_view(detail: bool) -> void:
	_cancel_gesture()
	_inspect("")
	zoom = detail
	_configure()

func _scroll(delta: float) -> void:
	if not zoom: return
	camera.scroll_by(delta)
	_position_nodes()

func _inspect(id: String) -> void:
	if id == hot or (_dragging and not id.is_empty()): return
	hot = id
	queue_redraw()
	node_hovered.emit(hot)

func _leave(id: String) -> void:
	if id == hot: _inspect("")

func _activate(id: String) -> void:
	if not _tracking and targets.has(id) and targets[id].visible and places[id].state == "available":
		node_requested.emit(id)

func _at(p: Vector2) -> String:
	for id in targets:
		var b: Button = targets[id]
		if b.visible and b.get_rect().has_point(p): return id
	return ""

func _cancel_gesture() -> void:
	_tracking = false
	_dragging = false
	_candidate = ""
	mouse_default_cursor_shape = CURSOR_ARROW

func _notification(what: int) -> void:
	if what in [NOTIFICATION_WM_WINDOW_FOCUS_OUT, NOTIFICATION_DISABLED]:
		_cancel_gesture()

func _drag_to(p: Vector2) -> void:
	if not _dragging and p.distance_to(_press) > DRAG_THRESHOLD:
		_dragging = true
		_candidate = ""
		_inspect("")
		mouse_default_cursor_shape = CURSOR_DRAG
	if _dragging and zoom:
		_scroll(_origin + p.y - _press.y - camera.offset)

func _input(event: InputEvent) -> void:
	if model.is_empty() or not is_visible_in_tree() or not can_process(): return
	if event is InputEventKey:
		if event.pressed and event.keycode in [KEY_PAGEUP,KEY_PAGEDOWN] and zoom:
			_cancel_gesture()
			_inspect("")
			_scroll(gap * (4 if event.keycode == KEY_PAGEUP else -4))
			get_viewport().set_input_as_handled()
		return
	if not (event is InputEventMouse or event is InputEventPanGesture): return
	var p: Vector2 = get_global_transform_with_canvas().affine_inverse() * event.position
	var inside := Rect2(0,0,field,size.y).has_point(p)
	if event is InputEventMouseMotion:
		if _tracking:
			_drag_to(p)
			get_viewport().set_input_as_handled()
		return
	if not inside and not _tracking: return
	if event is InputEventPanGesture or event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		get_viewport().set_input_as_handled()
		_cancel_gesture()
		_inspect("")
		if event is InputEventPanGesture:
			_scroll(-event.delta.y * gap*.4)
		elif event.pressed:
			var amount := maxf(.01,event.factor) * gap
			_scroll(amount if event.button_index == MOUSE_BUTTON_WHEEL_UP else -amount)
		if inside: _inspect(_at(p))
		return
	if event.button_index != MOUSE_BUTTON_LEFT: return
	# Capturer le geste avant les boutons natifs. Un glissement peut sortir
	# du champ, revenir sur le même sceau ou atteindre une butée sans voyage.
	if event.pressed:
		get_viewport().set_input_as_handled()
		_cancel_gesture()
		if event.double_click: return
		_tracking = true
		_press = p
		_candidate = _at(p)
		_origin = camera.offset
		var focused := get_viewport().gui_get_focus_owner()
		if focused: focused.release_focus()
	elif _tracking:
		get_viewport().set_input_as_handled()
		_drag_to(p)
		var id := _candidate
		_cancel_gesture()
		var under := _at(p) if inside else ""
		_inspect(under)
		if id != "" and under == id: _activate(id)

func _draw() -> void:
	if model.is_empty(): return
	_draw_map()
	_panel.paint(self)
	if hot != "" and targets.has(hot) and targets[hot].visible:
		_panel.caption(self,coords[hot],places[hot].label)

func _draw_map() -> void:
	pass

func _draw_symbol(_icon: String, _p: Vector2, _side: float, _tint: Color) -> void:
	pass
