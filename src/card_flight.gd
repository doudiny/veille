extends Control

# Copie sans interaction. Seul le bouton de l'éventail reçoit les gestes,
# même lorsque le dos de la carte se retourne encore au-dessus du plateau.
const Folio = preload("res://veille_visuals/folio/folio.gd")
const DURATIONS := {"draw":0.25,"discard":0.22,"exhaust":0.35,"cast":0.35,"shuffle":0.40}
const GOLD := Color("e6b95e")
const PALE := Color("ffedc9")
const INK := Color("101923")

var kind: String
var card: int
var source: String
var start: Vector2
var end: Vector2
var duration: float
var delay: float
var reduced: bool
var particles := 0
var face_up := true
var _face: Folio
var _glyph: Callable
var _model_id := ""
var _from_angle: float
var _to_angle: float
var _from_scale: Vector2
var _to_scale: Vector2
var _time := 0.0
var _progress := 0.0
var _back_count := 1

func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	focus_mode = FOCUS_NONE
	z_index = 4

func configure(event: Dictionary, route: Dictionary, quiet: bool, painter: Callable) -> void:
	kind = event.kind
	card = event.card
	source = event.source
	name = "Flight_%s_%d" % [kind,event.serial]
	reduced = quiet
	duration = 0.10 if reduced else DURATIONS[kind]
	delay = route.delay
	start = route.start
	end = route.end
	size = route.size
	pivot_offset = size * 0.5
	_from_angle = route.angle
	_to_angle = route.to_angle
	_from_scale = route.scale
	_to_scale = route.to_scale
	_glyph = painter
	_model_id = route.model.get("id","")
	if kind == "shuffle":
		_back_count = mini(5,event.cards.size())
	elif not route.model.is_empty():
		_face = Folio.new()
		add_child(_face)
		_face.size = size
		_face.pivot_offset = pivot_offset
		_face.present_card(route.model)
	if kind == "exhaust" and not reduced: particles = 32
	_time = -delay
	_sample(0.0)

func _process(delta: float) -> void:
	if is_queued_for_deletion(): return
	_time += delta
	if _time < 0: return
	if _time >= duration:
		# Transfert atomique à la vraie carte. La copie disparaît avant que
		# le bouton ne soit révélé, y compris dans l'image de fin du vol.
		hide()
		if kind == "draw": get_parent().finish_draw(card,self)
		queue_free()
		return
	_sample(_time/duration)

func _sample(t: float) -> void:
	_progress = t
	visible = _time >= 0
	# Un fondu court sur place évite toute traversée en mode réduit.
	var p := t * (2.0-t) if kind == "draw" else t*t*(3.0-2.0*t)
	var center := start.lerp(end,p)
	if reduced:
		center = end if kind == "draw" else start
	else:
		center.y -= sin(PI*p) * (74.0 if kind == "shuffle" else 37.0)
	position = get_parent().get_global_transform().affine_inverse()*center - pivot_offset
	face_up = kind != "shuffle" and (kind != "draw" or source != "draw" or reduced or t >= 0.5)
	if _face != null:
		_face.visible = face_up
		_face.scale = _scale_at(p)
		_face.rotation = 0.0 if reduced else lerpf(_from_angle,_to_angle,p)
		if not reduced:
			if kind == "exhaust": _face.modulate.a = 1.0-smoothstep(0.12,0.61,t)
			if kind == "cast": _face.modulate.a = 1.0-smoothstep(0.28,0.60,t)
	if kind == "draw":
		modulate.a = t if reduced else 1.0
	else:
		modulate.a = 1.0-t if reduced else 1.0-smoothstep(0.84,1.0,t)
	queue_redraw()

func _scale_at(p: float) -> Vector2:
	if reduced: return _to_scale if kind == "draw" else _from_scale
	var result := _from_scale.lerp(_to_scale,p)
	if kind == "draw" and source == "draw":
		result.x *= maxf(0.015,absf(cos(PI*_progress)))
	return result

func _draw() -> void:
	var t := _progress
	if kind == "shuffle":
		var spread := 0.0 if reduced else sin(t*PI)
		for i in _back_count:
			var gap := i-(_back_count-1)*0.5
			var offset := Vector2(gap*(3.0+13.0*spread),-i*2.0+gap*gap*2.0*spread)
			_back(offset,gap*0.16*spread,Vector2.ONE*0.44)
	elif not face_up or _face == null:
		var p := t*(2.0-t)
		_back(Vector2.ZERO,0.0 if reduced else lerpf(_from_angle,_to_angle,p),_scale_at(p))
	draw_set_transform(Vector2.ZERO)
	if reduced: return
	if particles > 0: _sparks(t)
	if kind == "cast" and t > 0.35:
		var r := lerpf(29.0,15.0,t)
		var glow := smoothstep(0.35,0.6,t)
		draw_circle(pivot_offset,r+4,Color(GOLD,0.22*glow))
		draw_circle(pivot_offset,r,Color(INK,glow))
		draw_arc(pivot_offset,r,0,TAU,40,Color(PALE,glow),1.7,true)
		if _glyph.is_valid():
			_glyph.call(self,Rect2(pivot_offset-Vector2.ONE*r,Vector2.ONE*r*2),_model_id)
		else:
			_diamond(r*0.7)

func _back(offset: Vector2, angle: float, ratio: Vector2) -> void:
	draw_set_transform(pivot_offset+offset,angle,ratio)
	var rect := Rect2(-pivot_offset,size)
	draw_rect(rect,INK)
	draw_rect(rect.grow(-2),GOLD,false,2.5,true)
	draw_rect(rect.grow(-8),Color("826943"),false,1.5,true)
	var radius := size.x*0.26
	draw_arc(Vector2.ZERO,radius,0,TAU,40,GOLD,2.0,true)
	for i in 8:
		var ray := Vector2.from_angle(i*PI/4.0)
		draw_line(ray*radius*0.75,ray*radius*1.13,PALE,1.5,true)
	_diamond(radius*0.56)

func _diamond(r: float) -> void:
	var at := pivot_offset if kind == "cast" else Vector2.ZERO
	var points := PackedVector2Array()
	for i in 4: points.append(at+Vector2.from_angle(i*PI/2.0)*Vector2(r*0.65,r))
	draw_colored_polygon(points,PALE)

# Une gerbe par exemplaire. Les particules convergent vers le compteur
# d'épuisement sans aléatoire global, y compris quand les vols se superposent.
func _sparks(t: float) -> void:
	var intensity := smoothstep(0.05,0.34,t)
	for i in particles:
		var phase := float(i%7)/7.0
		var angle := float(i)*2.39996 + t*0.84
		var spread := Vector2.from_angle(angle)*(25.0+39.0*phase)
		var point := pivot_offset+spread*sin(PI*t)
		point -= (end-start)*0.19*phase*sin(PI*t)
		var radius := 1.0+1.8*phase
		draw_circle(point,radius*2.8,Color(GOLD,intensity*0.20))
		draw_circle(point,radius,Color(PALE if i%3 == 0 else GOLD,intensity))
