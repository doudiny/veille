extends Node2D
## Gravures transitoires du plateau. Un seul repère par cible, en points à 1280 × 720.
const INK := Color("131628")
const GOLD := Color("ffc456")
const LIGHT := Color("fff9da")
const ICE := Color("bef7ff")
const SKY := Color("599ddd")
const JADE := Color("6bffaa")

var _alpha: float
var _quiet: bool

func paint(kind: String, at: Vector2, facing: float, progress: float, index: int, quiet: bool) -> void:
	_quiet = quiet
	var u := .35 if quiet else progress
	_alpha = (1.0-smoothstep(.53,1.0,progress)) * (.83 if quiet else 1.0)
	var size := .65 if quiet else 1.0
	var tilt := 0.0
	if kind in ["slash","critical","magic"]:
		if index % 2: tilt = -1.37*facing
		if index > 1: at.x += 8 if index % 2 == 0 else -8
		if index > 0: size *= .9
	elif kind in ["shield","block","break"]:
		# La défense se tient sur le côté d’où vient l’attaque.
		at.x -= 20 * facing
		if not quiet: size *= .69+.36*sin(minf(1,u*3)*PI*.5)-.14*u
	elif kind in ["rage","poison","debuff"]:
		at.x += 30*facing
	draw_set_transform(at,tilt,Vector2(facing*size,size))
	match kind:
		"slash","critical": _slash(u,kind == "critical")
		"shield","block","break": _guard(u,kind)
		"heal": _heal(u)
		"poison": _venom(u)
		"debuff": _evil_eye(u)
		"magic": _spell(u)
		"rage": _anger(u)

func _tint(color: Color) -> Color:
	color.a *= _alpha
	return color

func _line(points: PackedVector2Array, color: Color, width := 1.5) -> void:
	draw_polyline(points,_tint(color),width,true)

func _plate(points: PackedVector2Array, color: Color, outline := 0.0) -> void:
	draw_colored_polygon(points,_tint(color))
	if outline > 0.0:
		points.append(points[0])
		_line(points,INK,outline)

func _rays(center: Vector2, extent: float, color: Color, count: int, twist := 0.0) -> void:
	# Brins d'or gravés, espacés d'un angle irrégulier et effilés vers l'extérieur.
	if _quiet: return
	for i in count:
		var angle := TAU*i/count + twist + .13*sin(19*i)
		var axis := Vector2.from_angle(angle)
		var normal := axis.orthogonal()*(1.0+(i%3)*.55)
		var end := center+axis*extent*(.81+.19*sin(13*i))
		var begin := (end-center)*(.50+.09*cos(11*i))+center
		_plate([begin-normal, end, begin+normal],color)
		_line([begin-normal,end],INK,1.1)

func _glint(at: Vector2, radius: float, color: Color) -> void:
	var points := PackedVector2Array()
	for i in 8:
		var vector := Vector2.from_angle(PI*i/4.0)
		points.append(at+vector*(radius if i % 2 == 0 else radius*.24))
	_plate(points,color,1.1 if radius>7 else .0)

# L'arc s'inscrit en premier, son talon se retire ensuite. Le fil ivoire
# suit un chemin plus étroit que le dos de la lame.
func _arc_of_blade(start: float, finish: float, width: float, shift: float, color: Color) -> void:
	if finish - start < .04: return
	var path := PackedVector2Array()
	for i in 24:
		var q := lerpf(start,finish,float(i)/23)
		var center := Vector2(132*q-64,128*q-62)+Vector2(1,-1)*(14*sin(PI*q)+shift)
		var across := Vector2(1,-1)*width*(.02+sin(PI*i/23)*.98)
		path.append(center+across)
		path.insert(0,center-across)
	_plate(path,color)

func _slash(u: float, critical: bool) -> void:
	var a := smoothstep(.36,1.10,u)*.92
	var b := .48+.52*smoothstep(0,.31,u)
	var width := 9.0 if critical else 5.4
	var edge := Color("ff7835") if critical else GOLD
	_arc_of_blade(a,b,width+2.7,0,INK)
	_arc_of_blade(a,b,width+1,0,edge)
	_arc_of_blade(a,b,width*.68,1.3,LIGHT)
	if _quiet: return
	_arc_of_blade(a+.025,b-.075,1.2,width+6,edge)
	_arc_of_blade(a+.13,b-.045,1,-width-6,LIGHT)
	if critical:
		_rays(Vector2.ZERO,43+50*u,GOLD,12)
		_glint(Vector2(4,-3),29.0*(1.0-u),LIGHT)
	else:
		_glint(Vector2(12,-9),12.0*(1.0-u),LIGHT)
	for i in (9 if critical else 5):
		var v := Vector2.from_angle(i*2.4+.22)
		var pos := v*(13+u*(55+i*4))+Vector2(0,32*u*u)
		_plate([pos,pos+v.orthogonal()*3,pos+v*(11-i*.45)],edge,1.0)

func _guard(u: float, kind: String) -> void:
	var broken := kind == "break"
	var split := smoothstep(.05,.84,u) if broken else 0.0
	var fade := .64 if kind == "shield" else .46
	for direction in [-1,1]:
		var sign_x: int = direction
		var movement := Vector2(sign_x*20*split,14*split*split)
		var crest := PackedVector2Array([Vector2(0,-49),Vector2(sign_x*42,-33),Vector2(sign_x*38,2),Vector2(sign_x*27,27),Vector2(0,50)])
		for i in crest.size(): crest[i] += movement
		var facet := crest.duplicate()
		if broken:
			facet.append(movement + Vector2(9,11))
			facet.append(movement + Vector2(-6,13))
			facet.append(movement + Vector2(6,-11))
			facet.append(movement + Vector2(-8,-8))
		_plate(facet,Color(Color("468fd6"),fade) if sign_x < 0 else Color(Color("204e93"),fade+.09))
		_line(crest,INK,8)
		_line(crest,ICE,4.5)
		_line(crest,SKY,1.8)
		var seam := PackedVector2Array()
		for point in crest: seam.append((point-movement)*.82+movement)
		_line(seam,ICE)
		for i in 4:
			var from := movement+Vector2(sign_x*(31-i*2),-21+7*i)
			_line([from,from+Vector2(-sign_x*8,9)],Color("77c5ee"),1.4)
		if broken:
			var crack := facet.slice(4)
			crack.append(crest[0])
			_line(crack,INK,5)
			_line(crack,ICE,2)
		elif sign_x < 0:
			_line([seam[0],seam[4]],ICE,2.5)
	if not broken:
		_plate([Vector2(0,-24),Vector2(13,-2),Vector2(0,22),Vector2(-13,-2)],GOLD,2.6)
		_plate([Vector2(0,-21),Vector2(1,17),Vector2(-10,-3)],LIGHT)
	if kind == "shield":
		_glint(Vector2(-33+45*u,-37-11*u),12,Color.WHITE)
	else:
		_rays(Vector2.ZERO if broken else Vector2(-16,-1),47+39*u,GOLD,10)
		if broken:
			for i in 6:
				var shard := Vector2(sin(i*7)*14,(-25+i*10)+26*u*u)
				_plate([shard,shard+Vector2(6,-7),shard+Vector2(4,6)],SKY,1.2)
		else: _glint(Vector2(-15,-2),17*(1-u),LIGHT)

func _heal(u: float) -> void:
	var center := Vector2(0,14-39*u)
	var cross := PackedVector2Array()
	for j in 4:
		var arm := Vector2.from_angle(j*PI/2)
		cross.append(center + arm*22 + arm.orthogonal()*6)
		cross.append(center + arm*22 - arm.orthogonal()*6)
		cross.append(center + arm*6 - arm.orthogonal()*6)
	_plate(cross,Color("30a96e"),3.5)
	_line([center+Vector2(-18,-2),center+Vector2(-2,-2),center+Vector2(-2,-18)],Color("c4ffce"),3)
	if _quiet: return
	for i in 13:
		var t := fposmod(i*.42+u,1.0)
		if t < .05 or t > .95: continue
		var x := (1 if i%2 else -1)*(21.0+9*(i%4)+5.0*cos(6*t+i))
		var p := Vector2(x,57-126*t)
		_glint(p,3+(i%3)*3,JADE if i%3 else LIGHT)
		_line([p+Vector2(0,9),p+Vector2(-2,18)],Color("91ffba8a"))

func _venom(u: float) -> void:
	var moss := Color("b2dc4d")
	if not _quiet:
		for side in [-1,1]:
			var coil := PackedVector2Array()
			for i in 24:
				var t := float(i)/23
				var x := (31+10*cos(t*9+u*5))*float(side)
				coil.append(Vector2(x,55-85*t-34*u))
			_line(coil,Color("1d4129cf"),6)
			_line(coil,moss,2)
			for i in 4:
				var at := Vector2((24+18*sin(i+u*7))*float(side),32-19*i-29*u)
				draw_circle(at,i+1,_tint(Color("cffe6f")))
	var p := Vector2(0,9-27*u)
	_plate([p+Vector2(-19,1),p+Vector2(-22,-12),p+Vector2(-13,-22),p+Vector2(1,-24),p+Vector2(15,-20),p+Vector2(21,-10),p+Vector2(19,3),p+Vector2(10,9),p+Vector2(9,20),p+Vector2(-10,20),p+Vector2(-11,8)],moss,3.5)
	_line([p+Vector2(-16,-9),p+Vector2(-11,-18),p+Vector2(3,-20)],LIGHT,1.8)
	for side in [-1.0,1.0]:
		_plate([p+Vector2(3*side,-2),p+Vector2(16*side,-9),p+Vector2(14*side,1),p+Vector2(7*side,4)],INK)
		_line([p+Vector2(3*side,13),p+Vector2(3*side,19)],INK,2.2)
	_plate([p+Vector2(0,4),p+Vector2(3,10),p+Vector2(-3,10)],INK)

func _evil_eye(u: float) -> void:
	var p := Vector2(-9,-20+44*u)
	var iris := Color("c999ee")
	for i in 5:
		var x := (i-2)*11
		var end := p+Vector2(x,37-6*absf(i-2))
		_line([p+Vector2(x,0),end],INK,4.2)
		_line([p+Vector2(x,0),end],iris,1.8)
		_glint(end,4.5,GOLD)
	_plate([p+Vector2(-30,0),p+Vector2(-10,-14),p+Vector2(6,-15),p+Vector2(30,0),p+Vector2(10,13),p+Vector2(-10,13)],iris,3)
	draw_circle(p,10,_tint(INK))
	_plate([p+Vector2(0,-8),p+Vector2(3,0),p+Vector2(0,8),p+Vector2(-3,0)],GOLD)
	_line([p+Vector2(-24,-19),p+Vector2(0,-26),p+Vector2(25,-17)],INK,5)
	_line([p+Vector2(-24,-19),p+Vector2(0,-26),p+Vector2(25,-17)],iris,2)

func _spell(u: float) -> void:
	var amethyst := Color("bd88ff")
	_rays(Vector2.ZERO,53+24*u,ICE,12,u*.14)
	for i in 6:
		var dir := Vector2.from_angle(TAU*i/6+.24+.32*u)
		var normal := dir.orthogonal()*5
		var start := dir*(6+22*u)
		var waist := start+11*dir
		var tip := start+dir*(23+13*u)
		_plate([start,waist+normal,tip,waist-normal],amethyst,2.0)
		_plate([start,waist+normal,tip],ICE)
	_glint(Vector2.ZERO,24,LIGHT)
	_glint(Vector2.ZERO,11,amethyst)

func _anger(u: float) -> void:
	var crimson := Color("fa4c2e")
	var t := sin(PI*u)
	if not _quiet:
		for direction in [-1,1]:
			var trail := PackedVector2Array()
			for i in 18:
				var angle := -.5+float(i)*.13
				trail.append(Vector2(sin(angle)*float(direction),cos(angle))*(28+19*t))
			_line(trail,Color("cf282774"),12)
			_line(trail,crimson,5)
		_rays(Vector2.ZERO,38+34*t,crimson,11)
	var shape := PackedVector2Array()
	for pt in [Vector2(-21,-9),Vector2(-10,-4),Vector2(-5,-31),Vector2(10,-14),Vector2(14,-3),Vector2(21,-12),Vector2(24,8),Vector2(11,23),Vector2(-5,26),Vector2(-20,15)]:
		shape.append(pt*(.80+.24*t))
	_plate(shape,crimson,3.6)
	_plate([Vector2(-11,8),Vector2(-5,11),Vector2(2,-10),Vector2(12,9),Vector2(4,20),Vector2(-6,19)],GOLD)
