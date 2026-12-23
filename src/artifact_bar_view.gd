extends Control
## Présente l’ordre, les origines et les déclenchements transmis par l’écran.
## Ni le survol ni les animations ne consultent la traversée ou sa sauvegarde.
const Art = preload("res://veille_visuals/relics/relic_art.gd")
const Relics = preload("res://src/event_relics.gd")
const Tip = preload("res://src/artifact_tip_view.gd")
const Flight = preload("res://src/artifact_flight_view.gd")
const GOLD := Color("f3cf8b")
const MAX_SIDE := 44.0
const MAX_GAP := 6.0

class Slot extends BaseButton:
	var art := Art.new()
	var badge := Label.new()
	var lines: PackedStringArray
	var tint: Color
	var pulse_tween: Tween
	var intensity := 0.0
	var reduced: bool

	func _init(id: String, origin: String, simple: bool) -> void:
		name = "Artifact_"+id
		reduced = simple
		mouse_default_cursor_shape = CURSOR_POINTING_HAND
		var rank := Relics.rarity(id)
		tint = Tip.TINTS.get(rank,GOLD)
		lines = PackedStringArray([Relics.name_of(id),Tip.TITLES.get(rank,"Événement"),
				Relics.effect(id),"Origine · "+origin])
		accessibility_name = lines[0]
		art.name = "Art"
		art.relic_id = id
		add_child(art)
		badge.name = "Count"
		badge.mouse_filter = MOUSE_FILTER_IGNORE
		badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		badge.add_theme_color_override("font_color",Color("fff0bc"))
		var disk := StyleBoxFlat.new()
		disk.bg_color = Color("0a1620")
		disk.border_color = GOLD
		disk.set_border_width_all(1)
		disk.set_corner_radius_all(8)
		badge.add_theme_stylebox_override("normal",disk)
		add_child(badge)
		resized.connect(_layout)
		mouse_entered.connect(queue_redraw)
		mouse_exited.connect(queue_redraw)
		focus_entered.connect(queue_redraw)
		focus_exited.connect(queue_redraw)

	func sync(state: Dictionary) -> void:
		var spent: bool = state.get("spent",false)
		var count: int = state.get("count",-1)
		set_meta("is_spent",spent)
		badge.visible = count >= 0
		badge.text = str(count) if count >= 0 else ""
		lines[1] = Tip.TITLES.get(Relics.rarity(art.relic_id),"Événement")
		if spent: lines[1] += "   ·   Utilisé"
		if count >= 0: lines[1] += "   ·   Compteur %d" % count
		tooltip_text = "\n".join(lines)
		accessibility_description = tooltip_text
		_layout()
		_glow(intensity)

	func _layout() -> void:
		# Les graduations du balancier dépassent son carré de référence.
		art.size = size*(.72 if art.relic_id=="belfry_pendulum" else 1.0)
		art.position = (size-art.size)*.5
		art.pivot_offset = art.size*.5
		if badge.visible:
			badge.add_theme_font_size_override("font_size",clampi(floori(size.x*.4),10,13))
			badge.reset_size()
			badge.size.x = maxf(badge.size.x+4,badge.size.y)
			badge.position = (size-badge.size).round()

	func flash() -> void:
		if pulse_tween: pulse_tween.kill()
		pulse_tween = create_tween().set_trans(Tween.TRANS_SINE)
		pulse_tween.tween_method(_glow,intensity,1.0,.09)
		pulse_tween.tween_method(_glow,1.0,0.0,.24)

	func _glow(value: float) -> void:
		intensity = value
		var idle := Color("707980") if get_meta("is_spent",false) else Color.WHITE
		art.modulate = idle.lerp(Color(1.4,1.24,1.09),value*(.64 if reduced else 1.0))
		art.scale = Vector2.ONE if reduced else Vector2.ONE*(1.0+value*.12)
		queue_redraw()

	func _draw() -> void:
		var box := Rect2(Vector2.ZERO,size)
		var active := is_hovered() or has_focus()
		draw_rect(box,Color("30434d") if active else Color("172632"))
		draw_rect(box.grow(-.5),GOLD if active else Color("58616a"),false,1)
		if intensity > 0:
			draw_rect(box,Color(GOLD,.23*intensity))
			draw_rect(box.grow(-1),Color(GOLD,intensity),false,2,true)
			if not reduced:
				draw_circle(size*.5,size.x*(.48+intensity*.12),Color(GOLD,.53*intensity),false,2,true)

	# La bulle interne s’affiche immédiatement, sans seconde fenêtre native.
	func _get_tooltip(_at_position: Vector2) -> String:
		return ""

var combat_layout := false
var _icons := {}
var _tip: Tip
var _hovered: Slot
var _reduced := false

func _init() -> void:
	name = "ArtifactBar"
	mouse_filter = MOUSE_FILTER_IGNORE
	resized.connect(_layout)
	visibility_changed.connect(_dismiss)

func setup(owned: Array, origins: Dictionary, states: Dictionary, reduced: bool, on_click: Callable) -> void:
	_dismiss()
	_icons.clear()
	_tip = null
	for child in get_children():
		remove_child(child)
		child.queue_free()
	_reduced = reduced
	for id in owned:
		var slot := Slot.new(id,origins.get(id,"Non renseignée"),reduced)
		_icons[id] = slot
		slot.mouse_entered.connect(_inspect.bind(slot))
		slot.mouse_exited.connect(_leave.bind(slot))
		slot.focus_entered.connect(_inspect.bind(slot))
		slot.focus_exited.connect(_leave.bind(slot))
		slot.pressed.connect(_dismiss)
		if on_click.is_valid(): slot.pressed.connect(on_click)
		add_child(slot)
	update_states(states)
	_layout()

func _layout() -> void:
	var n := _icons.size()
	if n == 0: return
	var side := minf(MAX_SIDE,minf(size.y,size.x/n))
	var gap := clampf((size.x-side*n)/maxi(1,n-1),0,MAX_GAP)
	var x := 0.0
	for slot in _icons.values():
		slot.size = Vector2.ONE*side
		slot.position = Vector2(x,(size.y-side)*.5)
		x += side+gap
	if _hovered: _tip.place(_hovered.get_global_rect(),combat_layout)

func update_states(states: Dictionary) -> void:
	for id in _icons:
		_icons[id].sync(states.get(id,{}))
	if _hovered: _inspect(_hovered)

func pulse(id: String) -> void:
	if _icons.has(id): _icons[id].flash()

func is_pulsing(id: String) -> bool:
	var slot: Slot = _icons.get(id)
	return slot != null and slot.pulse_tween != null and slot.pulse_tween.is_running()

func arrive(id: String, global_source: Vector2) -> void:
	if not _icons.has(id): return
	if _reduced:
		pulse(id)
		return
	var flight := Flight.new()
	add_child(flight)
	flight.play(id,global_source,_icons[id].art)

func _inspect(slot: Slot) -> void:
	_hovered = slot
	if not _tip:
		_tip = Tip.new()
		add_child(_tip)
	_tip.present(slot.lines,slot.tint,slot.get_global_rect(),combat_layout)

func _leave(slot: Slot) -> void:
	if _hovered == slot: _dismiss()

func _dismiss() -> void:
	if is_instance_valid(_tip): _tip.hide()
	_hovered = null
