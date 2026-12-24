extends "res://src/route_chart.gd"

const PAPER := preload("registre.png")
const ICONS := {
	"start": preload("icons/start.svg"),
	"combat": preload("icons/combat.svg"),
	"event": preload("icons/event.svg"),
	"elite": preload("icons/elite.svg"),
	"miniboss": preload("icons/miniboss.svg"),
	"forge": preload("icons/forge.svg"),
	"shop": preload("icons/shop.svg"),
	"rest": preload("icons/rest.svg"),
	"shrine": preload("icons/shrine.svg"),
	"boss": preload("icons/boss.svg"),
	"secret": preload("icons/secret.svg"),
	"unknown": preload("icons/unknown.svg"),
}
const INK := Color("101c24")
const WAX := Color("ffca73")
const BONE := Color("f0e5ca")
const SCARLET := Color("853338")
const TRAIL := {
	"available": WAX, "traveled": Color("cd9450"), "visible": Color("e1d4ae"),
	"fog": Color("9aafacdc"), "closed": Color("7785828c")
}

# Le registre et les sceaux ont des vitesses de défilement différentes.
# Le cadrage conserve la statue en bas et découvre le clocher en haut.
func _draw_map() -> void:
	if coords.is_empty(): return
	var base_y := 0.0
	var mist_y := -INF
	for n in places.values():
		var p: Vector2 = coords[n.id]
		if n.rank == 0: base_y = p.y
		if n.state == "fog" and n.icon != "boss":
			mist_y = maxf(mist_y,p.y)
	_register_paper(base_y)
	for e in model.edges:
		if e.state not in ["traveled","available"]: _register_path(e)
	for n in places.values():
		if n.state == "fog" and n.icon != "boss": _register_seal(n)
	_register_mist(mist_y)
	for e in model.edges:
		if e.state in ["traveled","available"]: _register_path(e)
	for n in places.values():
		if n.state != "fog" or n.icon == "boss": _register_seal(n)
	_register_frame()

func _draw_symbol(icon: String, p: Vector2, side: float, tint: Color) -> void:
	var texture: Texture2D = ICONS.get(icon,ICONS.unknown)
	draw_texture_rect(texture,Rect2(p-Vector2.ONE*side*.5,Vector2.ONE*side),false,tint)

func _register_paper(base_y: float) -> void:
	var source := Rect2(Vector2.ZERO,PAPER.get_size())
	if zoom:
		var extent := maxf(1.0,gap*float(model.total_steps)-size.y+88.0)
		var ascent := clampf((base_y+44.0-size.y)/extent,0.0,1.0)
		var margin := source.size.y*.17
		source.position.y = margin*(1.0-ascent)
		source.size.y -= margin
	draw_texture_rect_region(PAPER,Rect2(0,0,field,size.y),source)

func _register_frame() -> void:
	var brass := Color("caa676a3")
	draw_rect(Rect2(9,9,field-18,size.y-18),Color("bfaa806b"),false,1.0)
	for sx in [-1,1]:
		for sy in [-1,1]:
			var c := Vector2(9 if sx==1 else field-9,9 if sy==1 else size.y-9)
			var u := Vector2(sx,0)
			var v := Vector2(0,sy)
			draw_polyline(PackedVector2Array([c+u*31,c+u*16,c+v*16,c+v*31]),brass,1.4,true)
			draw_circle(c+(u+v)*4,1.6,brass,true,-1,true)

# Un seul bruit de présentation, partagé par les ouvertures de la carte.
# Les deux nappes glissent à contre-sens sur la même lisière irrégulière.
static var _register_cloud: ImageTexture

static func _make_cloud() -> ImageTexture:
	var noise := FastNoiseLite.new()
	noise.seed = 93
	noise.frequency = .021
	noise.fractal_octaves = 4
	var image := Image.create(384,256,false,Image.FORMAT_RGBA8)
	for y in 256:
		for x in 384:
			var density := clampf(.47+noise.get_noise_2d(x,y*2.6),0.0,1.0)
			var edge := smoothstep(0.0,1.0,(255.0-y)/23.0+(density-.65)*.8)
			image.set_pixel(x,y,Color(.73,.83,.84,(.045+.24*density)*edge))
	return ImageTexture.create_from_image(image)

func _register_mist(last_hidden: float) -> void:
	var retreat := 0.0 if reduced else 1.0-smoothstep(0.0,1.0,reveal)
	var lip := last_hidden+gap*(1.03+retreat)
	# Lors de la dernière découverte le sommet est déjà public.
	if retreat > 0.0 and last_hidden == -INF:
		for n in places.values():
			if n.state == "visible" and n.rank == model.step+4 and n.icon != "boss":
				var p: Vector2 = coords[n.id]
				lip = maxf(lip,p.y+gap*retreat)
	if lip <= 0.0: return
	if not _register_cloud: _register_cloud = _make_cloud()
	var t := 0.0 if reduced else mist_time
	var weight := retreat if last_hidden == -INF else 1.0
	_cloud_strip(lip,sin(t*.18)*18.0,weight)
	_cloud_strip(lip+sin(t*.43)*7.0+6.0,-sin(t*.26+.7)*28.0,.6*weight)

func _cloud_strip(lip: float, drift: float, weight: float) -> void:
	var bottom := minf(size.y,lip)
	if bottom <= 0: return
	var scale_y := 256.0/(size.y+110.0)
	var src := Rect2(35.0+drift,256.0-minf(lip,size.y+110.0)*scale_y,314.0,bottom*scale_y)
	draw_texture_rect_region(_register_cloud,Rect2(0,0,field,bottom),src,Color(1,1,1,weight))

# Le tracé conserve son irrégularité à l'encre en glissant avec la page.
func _register_path(e: Dictionary) -> void:
	var a: Vector2 = coords[e.from]
	var b: Vector2 = coords[e.to]
	if minf(a.y,b.y)>size.y+4 or maxf(a.y,b.y)<-4: return
	var active: bool = e.state in ["available","traveled"]
	var c: Color = TRAIL[e.state]
	var direction := b-a
	var normal := direction.normalized().orthogonal()
	var phase := float((str(e.from)+"/"+str(e.to)).hash()%73)
	var pieces := maxi(6,ceili(direction.length()/(5.0 if active else 6.0)))
	var points := PackedVector2Array()
	for j in pieces+1:
		var u := float(j)/pieces
		var v := lerpf(u,smoothstep(0,1,u),.62)
		var wobble := sin(PI*u)*(sin(phase+u*TAU)*2.3+1.1*sin(phase*2+u*19))
		points.append(Vector2(lerpf(a.x,b.x,v),lerpf(a.y,b.y,u))+normal*wobble)
	if active:
		var selected: bool = e.to == hot and e.state == "available"
		draw_polyline(points,Color("11181cbd"),6.0 if zoom else 5.0,true)
		draw_polyline(points,Color("fff2bc") if selected else c,4.0 if selected else 2.8,true)
	else:
		if points.size()%2 != 0: points.resize(points.size()-1)
		draw_multiline(points,c,1.9 if e.state == "visible" else 1.5)

func _register_seal(n: Dictionary) -> void:
	var p: Vector2 = coords[n.id]
	if p.y < -40 or p.y > size.y+40: return
	var state: String = n.state
	var boss: bool = n.icon == "boss"
	if not boss and state in ["fog","closed"]:
		var tint := Color("c7d7d4") if state == "fog" else Color("697a7e")
		var radius := 11.0 if zoom else 6.5
		draw_circle(p,radius,Color("13222bcf"),true,-1,true)
		if zoom:
			draw_circle(p,radius,Color(tint,.48),false,1,true)
		_draw_symbol("unknown",p,radius*1.95,tint)
		return

	var focus: bool = n.id == hot or (targets.has(n.id) and targets[n.id].has_focus())
	var here := state == "current"
	var pick := state == "available"
	var r := 20.0 if zoom else 11.8
	if pick or here: r = 22.0 if zoom else 12.0
	if boss: r = 26.0 if zoom else 14.4
	if state == "visited": r *= .77

	var c := WAX if boss or pick else BONE
	if state == "visited": c = Color("be924f")
	if state == "visible" and n.rank == model.step+4 and not reduced:
		c = Color("a6bfc2").lerp(c,smoothstep(.0,.9,reveal))
	if focus: c = Color("fffbea")
	draw_circle(p+Vector2.DOWN*1.5,r+2.4,Color("050c1388"),true,-1,true)
	if pick:
		for k in 6:
			draw_circle(p,r+5+k*(2.4 if zoom else 1.1),Color(1,.60,.15,.074 if focus else .042))
		draw_circle(p,r+3.9,c,false,2.3 if focus else 1.4,true)
		for sign_x in [-1,1]:
			var side := Vector2(sign_x,0)
			var point := p+side*(r+4.0)
			var w := 4.3 if zoom else 2.6
			draw_colored_polygon(PackedVector2Array([point-side*w,point+Vector2.UP*w,
				point+side*w,point+Vector2.DOWN*w]),c)
	if here:
		for k in 16:
			var start := TAU*k/16
			draw_arc(p,r+4.2,start,start+TAU*.039,4,BONE,2,true)
	if boss:
		for k in 14:
			var stamp := p+Vector2.from_angle(TAU*k/14)*(r-1.0)
			draw_circle(stamp,5.4 if zoom else 3.4,SCARLET,true,-1,true)
	var fill := SCARLET if boss else (Color("533414") if pick else INK)
	draw_circle(p,r,fill,true,-1,true)
	draw_circle(p,r,c,false,1.9 if pick or here or focus else 1.2,true)
	if zoom and state != "visited":
		draw_circle(p,r-3.0,Color(c,.4),false,.8,true)
	_draw_symbol(n.icon,p,r*1.43,c)
	if state == "visited":
		var d := Vector2(r,-r)*.84
		draw_line(p-d,p+d,INK,4,true)
		draw_line(p-d,p+d,c,1.8,true)
	if here:
		_player_mark(p,r)

# Médaillon distinct du lieu, pour garder le symbole de la salle traversée.
func _player_mark(p: Vector2, r: float) -> void:
	var radius := 11.0 if zoom else 8.0
	var mark := p-Vector2(r+radius-.7,0)
	draw_circle(mark,radius+1.5,INK,true,-1,true)
	draw_circle(mark,radius,WAX,true,-1,true)
	draw_circle(mark+Vector2(0,-.35*radius),.28*radius,INK,true,-1,true)
	draw_colored_polygon(PackedVector2Array([mark+Vector2(-.22,-.05)*radius,
		mark+Vector2(.22,-.05)*radius,mark+Vector2(.58,.51)*radius,mark+Vector2(-.58,.51)*radius]),INK)