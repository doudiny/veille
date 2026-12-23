extends Control

const Combat = preload("res://src/combat.gd")
const Transitions = preload("res://src/card_transitions.gd")
const Flight = Transitions.Flight
const WIDTH := 1120.0
const WINDOW := 10
const STEP := 93.0
const SIDE := 60.0
const HOVER_TIME := 0.135

var fight: Combat
var reduced := false
var static_layout := false
var draw_stack: Control
var ring_center := Vector2.ZERO
var ring_slots := {}
var glyph_painter: Callable
var spell_views := {}
var _arrivals := {}
var _deferred_draws := []
var _piles := {}
var _generation := 0
var _discard_origins := {}
var discard_pile: Control
var exhausted_pile: Control
var hovered := -1
var offset := 0.0
var _turn: int
var _order: Array[int] = []
var _buttons := {}
var _slots := {}
var _motions := {}
var _scroll: HScrollBar

func _init() -> void:
	name = "HandFan"
	custom_minimum_size = Vector2(0,202)
	size_flags_horizontal = SIZE_EXPAND_FILL
	mouse_filter = MOUSE_FILTER_IGNORE

func add_card(card: int, button: Button) -> void:
	_order.append(card)
	_buttons[card] = button
	button.button_down.connect(finish_draw.bind(card))
	add_child(button)

func present(combat: Combat, aim, memory: Dictionary) -> void:
	fight = combat
	_turn = fight.turn
	aim.fan = self
	_generation = combat.card_motion.generation
	if memory.get("generation",_generation) != _generation: memory = {}
	_piles = memory.get("piles",{}).duplicate()
	var logbook := combat.card_motion
	# En revenant après plusieurs tours hors écran, seule la main actuelle
	# a encore un sens. Une seule transition de tour reste animée en entier.
	var previous_turn: int = memory.get("turn",logbook.presented_turn)
	var skipped := _turn > previous_turn + 1 or _turn < previous_turn
	var events := []
	if not static_layout and not skipped:
		# Une réaction peut piocher pendant la phase ennemie sans main visible.
		# Reporter uniquement ces arrivées, jamais les départs déjà montrés.
		events.append_array(memory.get("deferred_draws",[]))
		events.append_array(logbook.since(logbook.presented))
	logbook.presented = logbook.serial
	logbook.presented_turn = _turn
	var new_turn := previous_turn != _turn
	if fight.formation.phase and _order.is_empty():
		for event in events:
			if event.kind == "draw" and event.card in fight.hand:
				_deferred_draws.append(event)
	if not _order.is_empty():
		if _order.size() > WINDOW:
			_add_scroll(0.0 if new_turn else memory.get("offset",0.0))
		for event in events:
			if event.kind == "draw" and _buttons.has(event.card):
				_arrivals[event.card] = []
		_layout({} if new_turn or events.is_empty() else memory.get("cards",{}))
	# Les conteneurs doivent d'abord placer les boutons des piles. En phase
	# ennemie l'éventail sans cartes porte encore les départs de fin de tour.
	if not events.is_empty(): _animate.call_deferred(events,memory,new_turn)

# L'appel lié au nœud disparaît avec lui en cas de reconstruction immédiate.
func _animate(events: Array, memory: Dictionary, new_turn: bool) -> void:
	if is_inside_tree() and not is_queued_for_deletion():
		Transitions.play(self,events,memory,new_turn)

func pile_centers() -> Dictionary:
	var nodes := {"draw":draw_stack,"discard":discard_pile,"exhaust":exhausted_pile}
	var defaults := {"draw":Vector2(72,630),"discard":Vector2(1208,551),"exhaust":Vector2(1208,612)}
	for key in nodes:
		var pile: Control = nodes[key]
		if is_instance_valid(pile) and pile.is_visible_in_tree() and pile.size.x > 0:
			_piles[key] = pile.get_global_transform()*(pile.size*0.5)
		elif not _piles.has(key):
			_piles[key] = defaults[key]
	return _piles.duplicate()

func set_discard_origin(card: int, rect: Rect2) -> void:
	if not _buttons.has(card) or not rect.has_area(): return
	finish_draw(card)
	_discard_origins[card] = rect

func awaiting_draw(card: int) -> bool:
	return _slots.has(card) and _arrivals.has(card)

func landing(card: int) -> Dictionary:
	var slot: Dictionary = _slots[card]
	var button: Button = _buttons[card]
	return {"center":get_global_transform()*slot.center,"angle":slot.angle,
		"size":button.size,"model":button.get_node("Folio").model}

func track_draw(card: int, flight: Control) -> void:
	_arrivals[card].append(flight)

# Un même exemplaire peut arriver plusieurs fois dans la séquence. Un vol
# terminé ne retire que lui-même. Un geste du joueur les interrompt tous.
func finish_draw(card: int, completed: Control = null) -> void:
	if not _arrivals.has(card): return
	var arrivals: Array = _arrivals[card]
	if completed != null:
		arrivals.erase(completed)
		if not arrivals.is_empty(): return
	else:
		# Un clic immédiat sur une carte repiochée termine aussi l'ancien
		# départ éventuel du même exemplaire, avant de montrer le bouton.
		for flight in get_children():
			if flight is Flight and flight.card == card:
				flight.hide()
				flight.queue_free()
	_arrivals.erase(card)
	_buttons[card].modulate.a = 1.0
	if completed != null and hovered != -1: _move(card,HOVER_TIME)

# Le souvenir d'écran ne contient ni nœud ni référence au combat. Les cartes
# hors du défilement partent du bord correspondant en fin de tour.
func snapshot() -> Dictionary:
	var cards := {}
	var hidden := {}
	for i in _order.size():
		var card := _order[i]
		var b: Button = _buttons[card]
		var model: Dictionary = b.get_node("Folio").model
		if _discard_origins.has(card):
			var rect: Rect2 = _discard_origins[card]
			cards[card] = {"center":get_global_transform().affine_inverse()*rect.get_center(),
				"screen_center":rect.get_center(),"angle":0.0,"scale":Vector2.ONE,
				"alpha":1.0,"size":rect.size,"model":model}
		elif _slots.has(card):
			cards[card] = {
				"center": b.position + b.pivot_offset, "angle": b.rotation,
				"screen_center": b.get_global_transform()*b.pivot_offset,
				"size": b.size, "scale": b.scale, "alpha": 1.0, "model": model, "pending":_arrivals.has(card)
			}
		else:
			var x := SIDE if i < roundi(offset/STEP) else WIDTH-SIDE
			hidden[card] = {"screen_center":get_global_transform()*Vector2(x,95),
				"size":Vector2(106,146),"angle":0.0,"scale":Vector2.ONE*0.65,"model":{}}
	return {"turn":_turn,"offset":offset,"cards":cards,"hidden":hidden,"piles":pile_centers(),
		"generation":_generation,"spell_views":spell_views.duplicate(),"ring_center":ring_center,
		"ring_slots":ring_slots.duplicate(),"deferred_draws":_deferred_draws.duplicate()}

func _rail(fill: String, edge: String) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(fill)
	style.border_color = Color(edge)
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	return style

func _add_scroll(start: float) -> void:
	_scroll = HScrollBar.new()
	_scroll.name = "HandScroll"
	add_child(_scroll)
	_scroll.position = Vector2(SIDE,186)
	_scroll.size = Vector2(WIDTH-2*SIDE,14)
	_scroll.focus_mode = FOCUS_ALL
	_scroll.add_theme_stylebox_override("scroll",_rail("0b1b25ed","52747c"))
	_scroll.add_theme_stylebox_override("scroll_focus",_rail("0b1b25ed","ffcf7f"))
	_scroll.add_theme_stylebox_override("grabber",_rail("997749","b89d68"))
	for state in ["grabber_highlight","grabber_pressed"]:
		_scroll.add_theme_stylebox_override(state,_rail("ffcf7f","ffcf7f"))
	_scroll.max_value = STEP * _order.size()
	_scroll.page = STEP * WINDOW
	_scroll.step = STEP
	_scroll.value = start
	offset = _scroll.value
	_scroll.value_changed.connect(_scroll_to)

func _scroll_to(value: float) -> void:
	var previous: Dictionary = snapshot().cards
	offset = value
	hovered = -1
	_layout(previous)
	# Le défilement déplace les destinations visibles sans déclencher une
	# seconde pioche ni dévoiler une face dont le vol n'a pas commencé.
	for card in _arrivals:
		for flight in _arrivals[card]:
			flight.end = get_global_transform()*_slots[card].center

func _layout(previous: Dictionary) -> void:
	var count := mini(WINDOW,_order.size())
	var first := roundi(offset / STEP)
	var half := (count-1)*0.5
	# Réserver dès le repos toute la hauteur de la carte à 125 %. Les
	# compteurs, le défilement et les actions restent accessibles à la visée.
	var card_width := 148.0 if count <= 6 else 106.0+10*(WINDOW-count)
	var card_size := Vector2(card_width,160 if _scroll == null else 146)
	var baseline := 104.0 if _scroll == null else 95.0
	var step := floorf(minf(card_width+7,(943.0-card_width)/maxi(count-1,1)))
	_slots.clear()
	for i in _order.size():
		var card := _order[i]
		var b: Button = _buttons[card]
		b.visible = i >= first and i < first+count
		if not b.visible:
			# Hors de la fenêtre, l'exemplaire reste masqué jusqu'au défilement.
			finish_draw(card)
			b.modulate.a = 0.0
			continue
		b.custom_minimum_size = card_size
		b.size = card_size
		b.pivot_offset = card_size*0.5
		var distance := i-first-half
		var t := distance/maxf(half,2.5)
		var center := Vector2(WIDTH*0.5+step*distance,baseline+10*t*t)
		var angle := 0.0 if reduced else 0.11*t
		_slots[card] = {"center":center,"angle":angle,"index":i,"step":step}
		if previous.has(card) and not _arrivals.has(card) and not reduced:
			var old: Dictionary = previous[card]
			_restore(b,old)
			b.scale *= Vector2(old.size)/card_size
			_move(card,0.16)
		else:
			# Les vrais boutons gardent leurs emplacements, cliquables dès la
			# première image. La copie en vol ne reçoit jamais de clic.
			b.position = center-b.pivot_offset
			b.rotation = angle
			b.scale = Vector2.ONE
			b.modulate.a = 0.0 if _arrivals.has(card) else 1.0

func _restore(node: Control, old: Dictionary) -> void:
	node.position = old.center-node.pivot_offset
	node.rotation = old.angle
	node.scale = old.scale
	node.modulate.a = old.alpha

func _move(card: int, duration: float, delay := 0.0) -> void:
	var b: Button = _buttons[card]
	var slot: Dictionary = _slots[card]
	var center: Vector2 = slot.center
	var angle: float = slot.angle
	var zoom := 1.0
	if reduced:
		duration = minf(duration,0.075)
		angle = 0.0
	b.z_index = 0
	if hovered == card:
		center.y = ceilf(b.size.y*0.625)
		angle = 0
		zoom = 1.25
		b.z_index = 3
	elif hovered != -1:
		var distance: int = slot.index-_slots[hovered].index
		var space := b.size.x*0.125+maxf(0.0,b.size.x-slot.step)+3
		# Répartir l'écartement sur les voisines sans comprimer une seule
		# paire de plus de six pixels, y compris au bord de la fenêtre.
		center.x += signi(distance)*maxf(0,space-6*(absi(distance)-1))
		var index: int = slot.index-roundi(offset/STEP)
		var margin := SIDE+b.size.x*0.5+14 # inclinaison et ombre
		var gap: float = slot.step-6
		center.x = clampf(center.x,margin+gap*index,WIDTH-margin-gap*(_slots.size()-1-index))
	if _motions.has(card):
		_motions[card].kill()
	var motion := create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_motions[card] = motion
	motion.tween_property(b,"position",center-b.pivot_offset,duration).set_delay(delay)
	motion.tween_property(b,"rotation",angle,duration).set_delay(delay)
	motion.tween_property(b,"scale",Vector2.ONE*zoom,duration).set_delay(delay)
	if not _arrivals.has(card): motion.tween_property(b,"modulate:a",1.0,duration).set_delay(delay)

# Godot dessine selon z_index mais interroge les boutons dans l'ordre de
# l'arbre. Le bouton et le glisser-déposer utilisent donc le même arbitrage.
func owns_card_point(button: Button, point: Vector2) -> bool:
	return _buttons.get(card_at(point)) == button

func _contains(card: int, point: Vector2) -> bool:
	var b: Button = _buttons[card]
	return Rect2(Vector2.ZERO,b.size).has_point(b.get_global_transform().affine_inverse()*point)

func card_at(point: Vector2) -> int:
	var local := get_global_transform().affine_inverse()*point
	if _scroll != null and local.y >= _scroll.position.y:
		return -1
	if hovered != -1:
		var slot: Dictionary = _slots[hovered]
		var extent: Vector2 = _buttons[hovered].size
		# Garder le bord initial pendant que la carte monte sous le pointeur.
		var rest := Rect2(-extent*0.5,extent)
		if _contains(hovered,point) or rest.has_point((local-slot.center).rotated(-slot.angle)):
			return hovered
	for i in range(_slots.size()-1,-1,-1):
		var card := _order[roundi(offset/STEP)+i]
		if _contains(card,point):
			return card
	return -1

func focus_card(card: int) -> void:
	# Le pointeur resté en place entre deux tours ne doit pas découvrir
	# une carte avant sa pioche. Le clic, lui, termine son arrivée.
	if _arrivals.has(card): card = -1
	if card == hovered or (card != -1 and not _slots.has(card)):
		return
	hovered = card
	for key in _slots:
		if not _arrivals.has(key): _move(key,HOVER_TIME)

func clear_hover() -> void:
	focus_card(-1)

func handle_mouse(event: InputEventMouse) -> void:
	if event is InputEventMouseMotion:
		focus_card(card_at(event.position))
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		finish_draw(card_at(event.position))
	elif _scroll != null and event is InputEventMouseButton and event.pressed and get_global_rect().has_point(event.position):
		match event.button_index:
			MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_RIGHT:
				_scroll.value += STEP
			MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_LEFT:
				_scroll.value -= STEP
			_:
				return
		get_viewport().set_input_as_handled()

# Prolonger la navigation native au-delà des dix boutons visibles. Les touches
# de page fonctionnent aussi quand aucune carte ne possède encore le focus.
func handle_key(event: InputEventKey) -> void:
	if _scroll == null or not event.pressed:
		return
	var current = _buttons.find_key(get_viewport().gui_get_focus_owner())
	var index := _order.find(current) if current != null else -1
	var first := roundi(offset / STEP)
	match event.keycode:
		KEY_PAGEUP, KEY_PAGEDOWN:
			var shift := -WINDOW if event.keycode == KEY_PAGEUP else WINDOW
			_scroll.value = (first+shift)*STEP
			if index >= 0:
				index += roundi(offset / STEP)-first
		KEY_LEFT, KEY_RIGHT:
			if index < 0:
				return
			index = clampi(index+(-1 if event.keycode == KEY_LEFT else 1),0,_order.size()-1)
			_scroll.value = clampi(first,index-WINDOW+1,index)*STEP
		_:
			return
	if index >= 0:
		var card := _order[index]
		var b: Button = _buttons[card]
		if b.focus_mode != FOCUS_NONE:
			finish_draw(card)
			b.grab_focus()
		focus_card(card)
	get_viewport().set_input_as_handled()
