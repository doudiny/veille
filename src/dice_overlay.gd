extends Control

const DiePanel = preload("res://src/die_panel.gd")
const LORA = preload("res://veille_visuals/Lora_700Bold.ttf")
const ROLL := 0.45
const READ := 0.30
const NEXT_ROLL := 0.22
const NEXT_READ := 0.24
const GOLD := Color("efca87")

signal chosen(index: int)
signal revealed
signal completed

var rolling := false
var pair := false
var reduced := false
var current := {}
var _events: Array
var _index := 0
var _panels: Array[DiePanel] = []
var _age := 0.0
var _title := Label.new()
var _done := false

func setup(events: Array, quiet: bool, restored: bool) -> void:
	name = "DiceOverlay"
	z_index = 15
	_events = events
	reduced = quiet
	_title.mouse_filter = MOUSE_FILTER_IGNORE
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_title.position = Vector2(418,100)
	_title.size = Vector2(444,43)
	_title.add_theme_font_override("font",LORA)
	_title.add_theme_font_size_override("font_size",23)
	_title.add_theme_color_override("font_color",Color("fff0cc"))
	_title.add_theme_color_override("font_outline_color",Color("08121e"))
	_title.add_theme_constant_override("outline_size",5)
	add_child(_title)
	_begin(restored)

func _begin(restored: bool) -> void:
	for panel in _panels:
		remove_child(panel)
		panel.queue_free()
	_panels.clear()
	current = _events[_index]
	pair = current.rolls.size() == 2
	rolling = not (restored or reduced)
	_age = 0.0
	size = Vector2(1280,720)
	mouse_filter = MOUSE_FILTER_IGNORE if reduced and not pair else MOUSE_FILTER_STOP
	for i in current.rolls.size():
		var panel := DiePanel.new()
		panel.position = Vector2(489+(i*308-154 if pair else 0),152)
		add_child(panel)
		panel.setup(current.rolls[i],i,pair)
		panel.pressed.connect(_select.bind(i))
		_panels.append(panel)
	if rolling:
		_paint(0.0)
	else:
		_land(restored)
	_title.text = "Lancer des dés" if pair and rolling else ("Choisis un dé" if pair else "Jet de combat")
	if _events.size() > 1: _title.text += "  ·  %d / %d" % [_index+1,_events.size()]
	queue_redraw()

func _paint(progress: float) -> void:
	for panel in _panels:
		panel.sample(progress,0.0 if rolling else _age,reduced)

func _land(restored := false) -> void:
	rolling = false
	_age = .8 if restored else 0.0
	_paint(1.0)
	if pair:
		# Les raccourcis de consultation et la sortie restent disponibles.
		size.y = 658
		_title.text = "Choisis un dé"
		if reduced or restored: set_process(false)
	elif _index == _events.size()-1:
		revealed.emit()

func blocks_actions() -> bool:
	return pair or not reduced

func _process(delta: float) -> void:
	if _done: return
	_age += delta
	if rolling:
		var duration := ROLL if _index == 0 else NEXT_ROLL
		if _age >= duration:
			_land()
		else:
			_paint(_age/duration)
	elif pair:
		if _age < .8:
			_paint(1.0)
		else:
			set_process(false)
	elif _age >= (READ if _index == 0 else NEXT_READ):
		_next()
	elif not reduced:
		_paint(1.0)

func _next() -> void:
	_index += 1
	if _index < _events.size():
		_begin(false)
	else:
		_done = true
		hide()
		completed.emit()

func _select(index: int) -> void:
	if _done or rolling or not pair: return
	_done = true
	chosen.emit(index)

func _input(event: InputEvent) -> void:
	if _done or not is_visible_in_tree() or not blocks_actions(): return
	if pair and not rolling:
		if event is InputEventKey and event.pressed and not event.echo:
			if event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right"):
				_panels[0 if event.is_action_pressed("ui_left") else 1].grab_focus()
				get_viewport().set_input_as_handled()
		return
	# Le geste qui pose un dé ne doit ni trancher la paire ni traverser le voile.
	if event is InputEventMouseButton or event is InputEventKey:
		get_viewport().set_input_as_handled()
		if event is InputEventKey and event.echo: return
		if event.is_action_pressed("ui_accept") or (event is InputEventMouseButton and
				event.button_index == MOUSE_BUTTON_LEFT and event.pressed):
			if rolling: _land()
			else: _next()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,Vector2(1280,720)),Color("0209167e") if blocks_actions() else Color("02091642"))
	var x := 171.0 if _events.size() > 1 else 125.0
	for side in [-1,1]:
		var a := Vector2(640+side*x,122)
		draw_line(a,a+Vector2(side*48,0),Color(GOLD,.82),1.2,true)
		draw_colored_polygon(PackedVector2Array([a+Vector2(0,-5),a+Vector2(5,0),a+Vector2(0,5),a+Vector2(-5,0)]),GOLD)
