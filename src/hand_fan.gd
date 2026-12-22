extends Control

const Combat = preload("res://src/combat.gd")
const Folio = preload("res://veille_visuals/folio/folio.gd")
const WIDTH := 1120.0
const WINDOW := 10
const STEP := 93.0
const SIDE := 60.0
const HOVER_TIME := 0.135

var fight: Combat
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
	add_child(button)

func present(combat: Combat, aim, memory: Dictionary) -> void:
	fight = combat
	_turn = fight.turn
	aim.fan = self
	# La phase ennemie peut n'avoir que les dernières cartes en partance.
	var previous: Dictionary = memory.get("cards",{})
	var new_turn: bool = memory.get("turn",_turn) != _turn
	for card in previous:
		if new_turn or not _buttons.has(card):
			# Les conteneurs doivent d'abord placer les nouveaux compteurs.
			_depart.call_deferred(previous[card],card in fight.exhausted)
	if _order.is_empty():
		return
	if _order.size() > WINDOW:
		_add_scroll(0.0 if new_turn else memory.get("offset",0.0))
	_layout({} if new_turn else previous)

# Les vues sont reconstruites à chaque action. Ne conserver ni nœud ni référence
# aux règles dans la transition, même quand une animation est interrompue.
func snapshot() -> Dictionary:
	var cards := {}
	for card in _slots:
		var b: Button = _buttons[card]
		cards[card] = {
			"center": b.position + b.pivot_offset, "angle": b.rotation,
			"screen_center": b.get_global_transform()*b.pivot_offset,
			"size": b.size, "scale": b.scale, "alpha": b.modulate.a,
			"model": b.get_node("Folio").model
		}
	return {"turn":_turn,"offset":offset,"cards":cards}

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
			continue
		b.custom_minimum_size = card_size
		b.size = card_size
		b.pivot_offset = card_size*0.5
		var distance := i-first-half
		var t := distance/maxf(half,2.5)
		var center := Vector2(WIDTH*0.5+step*distance,baseline+10*t*t)
		_slots[card] = {"center":center,"angle":0.11*t,"index":i,"step":step}
		var delay := 0.0
		if previous.has(card):
			var old: Dictionary = previous[card]
			_restore(b,old)
			b.scale *= Vector2(old.size)/card_size
		else:
			# Un décalage court garde chaque centre accessible dès la pioche.
			b.position = center-b.pivot_offset+Vector2(-16,5)
			b.rotation = 0.11*t-0.07
			b.scale = Vector2.ONE*0.80
			b.modulate.a = 0.35
			delay = (i-first)*0.008
		_move(card,0.19,delay)

func _restore(node: Control, old: Dictionary) -> void:
	node.position = old.center-node.pivot_offset
	node.rotation = old.angle
	node.scale = old.scale
	node.modulate.a = old.alpha

func _depart(old: Dictionary, exhausted: bool) -> void:
	if not is_inside_tree():
		return
	var copy := Folio.new()
	add_child(copy)
	copy.size = old.size
	copy.pivot_offset = copy.size*0.5
	copy.present_card(old.model)
	_restore(copy,old)
	copy.z_index = 2
	var local := get_global_transform().affine_inverse()
	copy.position = local*old.screen_center-copy.pivot_offset
	var end := copy.position+Vector2(96,-18)
	var pile := exhausted_pile if exhausted else discard_pile
	if is_instance_valid(pile) and pile.is_visible_in_tree():
		end = local*(pile.get_global_transform()*(pile.size*0.5))-copy.pivot_offset
	# Réduire le folio avant de traverser le plateau vers les compteurs.
	var motion := create_tween().set_parallel()
	motion.tween_property(copy,"position",end,0.24).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	motion.tween_property(copy,"rotation",0.20,0.22)
	motion.tween_property(copy,"scale",Vector2.ONE*0.12,0.20).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	motion.tween_property(copy,"modulate:a",0.0,0.16).set_delay(0.08)
	motion.chain().tween_callback(copy.queue_free)

func _move(card: int, duration: float, delay := 0.0) -> void:
	var b: Button = _buttons[card]
	var slot: Dictionary = _slots[card]
	var center: Vector2 = slot.center
	var angle: float = slot.angle
	var zoom := 1.0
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
	motion.tween_property(b,"modulate:a",1.0,duration).set_delay(delay)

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
	if card == hovered or (card != -1 and not _slots.has(card)):
		return
	hovered = card
	for key in _slots:
		_move(key,HOVER_TIME)

func clear_hover() -> void:
	focus_card(-1)

func handle_mouse(event: InputEventMouse) -> void:
	if event is InputEventMouseMotion:
		focus_card(card_at(event.position))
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
			b.grab_focus()
		focus_card(card)
	get_viewport().set_input_as_handled()
