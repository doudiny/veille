extends "res://veille_visuals/folio/rogue_motifs.gd"
## Les trois emblèmes de maîtrise. Même carré de cent unités que le Reliquaire.

const EMBLEMS := {"warrior.l05":"rampart", "mage.l07":"midnight", "rogue.l10":"share"}
const STEEL := Color("90bac6")
const SHADE := Color("43526a")
const PURPLE := Color("854bbe")
const LILAC := Color("d7b7ff")

static func emblem(c: Control, kind: String) -> void:
	match kind:
		"rampart": _rampart(c)
		"midnight": _midnight(c)
		"share": _share(c)

static func _stroke(c: Control, x:float, y:float, x2:float, y2:float, tint:Color, width:=1.5) -> void:
	c.draw_line(Vector2(x,y), Vector2(x2,y2), tint, width, true)

# Le battant vient de céder. La pointe de la lance et les éclats jaillissent de l’ogive.
static func _rampart(c: Control) -> void:
	_patch(c,[11,82,15,42,10,37,10,22,22,22,22,29,30,29,30,18,42,18,42,27,57,27,57,18,69,18,69,29,77,29,77,22,89,22,89,37,84,42,89,82],SHADE,3)
	_patch(c,[13,36,13,24,20,24,20,32,32,32,32,20,40,20,40,29,59,29,59,20,67,20,67,32,79,32,79,24,87,24,87,36],STEEL)
	_patch(c,[15,42,49,37,84,42,77,46,48,42,20,47,13,79],IVORY)
	for x in [19,77]:
		_patch(c,[x,58,x,49,x+2,46,x+4,49,x+4,58],INK)
		for i in 3: _stroke(c,x-3,62+i*5,x+6,61+i*5,INK,1.2)
	_patch(c,[24,82,28,55,36,43,50,33,64,43,72,55,76,82],GOLD,2.6)
	_patch(c,[31,81,34,55,41,45,50,41,59,45,66,55,69,81],INK,2)
	_patch(c,[35,80,41,57,50,46,59,57,65,80],RED)
	for i in 2:
		var x := i*100
		var s := 1-i*2
		_patch(c,[x+30*s,61,x+21*s,76,x+7*s,80,x+16*s,82,x+2*s,92,x+39*s,83],GOLD,2)
		_patch(c,[x+34*s,71,x+21*s,82,x+36*s,79],IVORY)
	# Lame dressée, quillons d’or.
	_patch(c,[43,63,44,23,50,4,56,23,57,63],IVORY,2.5)
	_patch(c,[50,10,55,25,55,63,50,63],STEEL)
	_stroke(c,50,26,50,58,SHADE)
	_patch(c,[46,67,32,60,29,49,44,56,50,53,56,56,71,49,68,60,54,67,54,86,46,86],GOLD,2.3)
	_patch(c,[34,55,50,59,66,55,52,65,48,65],GLEAM)
	_patch(c,[44,60,50,52,56,60,50,69],RED,2)
	for y in [72,77,82]: _stroke(c,47,y,53,y-2,BROWN,2)
	_patch(c,[43,86,50,81,57,86,50,94],GOLD,2)
	_glint(c,45,23,8)
	_glint(c,65,58,5)

# L’horloge a sonné. Une double onde descend de la lune vers la cloche.
static func _midnight(c: Control) -> void:
	var center := Vector2(50,43)
	for radius in [41,37,33]:
		c.draw_circle(center,radius,INK if radius != 37 else GOLD,true,-1,true)
	for i in 12:
		var d := Vector2.from_angle(i*TAU/12)
		c.draw_line(center+d*29,center+d*36,IVORY if i%3 == 0 else GOLD,2,true)
	_patch(c,[47,40,50,6,53,40],IVORY)
	# Croissant à contre-jour, glaçure violette et battant de cristal.
	_patch(c,[37,10,32,20,35,29,42,34,33,33,26,28,25,20,29,14],GLEAM,1.8)
	_glint(c,65,23,6)
	_glint(c,73,34,3.4)
	_glint(c,22,42,4.3)
	c.draw_circle(Vector2(50,36),7,GOLD,true,-1,true)
	c.draw_circle(Vector2(50,36),3,INK,true,-1,true)
	_patch(c,[17,72,28,60,32,46,39,39,50,37,61,39,68,46,72,60,83,72],PURPLE,3)
	_patch(c,[17,72,29,61,33,46,42,39,45,40,39,49,37,60,32,69],LILAC)
	_patch(c,[51,38,63,42,70,56,71,61,78,69,61,64,60,52],INK)
	_patch(c,[29,57,50,54,71,57,72,61,50,59,28,61],GOLD,1.6)
	_patch(c,[14,74,18,69,28,66,50,63,72,66,82,69,86,74,80,80,50,83,20,80],GOLD,2.5)
	_patch(c,[18,75,35,70,50,69,65,70,82,75,68,79,50,80,32,79],INK)
	_patch(c,[40,75,50,66,60,75,50,94],LILAC,2.4)
	_patch(c,[50,69,58,75,50,90],PURPLE)
	_glint(c,49,76,9)
	for d in [-1,1]:
		for i in 2:
			c.draw_arc(Vector2(50,46),41+i*6,PI*.5-d*.88,PI*.5-d*.38,18,LILAC if i else IVORY,2,true)

# Une bourse éventrée par deux dagues opposées, dont s’échappent les pièces.
static func _share(c: Control) -> void:
	_patch(c,[34,31,23,10,40,15,52,5,61,14,76,11,64,31,78,44,85,61,83,74,72,83,58,86,21,78,15,62,22,44],BROWN,3)
	_patch(c,[27,13,42,19,50,28,45,16,53,8,60,24,69,16,60,32,38,30],BRONZE)
	_patch(c,[19,66,24,47,40,31,45,33,34,49,31,62,32,72],BRONZE)
	_patch(c,[50,30,66,44,65,55,73,72,81,72,79,57,73,42,61,32],INK)
	for i in [0,4]: _stroke(c,33,28+i,67,28+i,GOLD,3)
	for i in 2:
		var x := i*100
		var s := 1-i*2
		_patch(c,[x+7*s,37,x+10*s,32,x+32*s,45,x+27*s,53],BROWN,2.6)
		_patch(c,[x+27*s,54,x+33*s,43,x+71*s,67,x+83*s,82,x+65*s,78],IVORY,2.5)
		_patch(c,[x+30*s,52,x+32*s,48,x+78*s,79,x+65*s,76],STEEL)
		_patch(c,[x+17*s,58,x+27*s,45,x+29*s,34,x+35*s,39,x+31*s,50,x+22*s,60],GOLD,2)
		_glint(c,x+12*s,35,5)
	for coin in [[50,43,6],[40,68,7],[55,75,8],[32,84,9],[67,88,6]]:
		var center := Vector2(coin[0],coin[1])
		c.draw_circle(center,coin[2]+2,INK,true,-1,true)
		c.draw_circle(center,coin[2],GOLD,true,-1,true)
		c.draw_circle(center,coin[2]-2,BROWN,false,1.2,true)
		_stroke(c,coin[0]+1,coin[1]-3,coin[0]-1,coin[1]+3,IVORY,2.4)
	_glint(c,35,78,6)
