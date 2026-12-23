extends RefCounted

# Vignettes provisoires dans un carré local de 100 unités. Les coordonnées,
# reflets et éclats sont fixes, y compris après reprise.
const Rogue = preload("rogue_motifs.gd")
const Mastery = preload("mastery_motifs.gd")
const INK = Color("1e1730")
const GOLD = Color("d99b53")
const SHADE = Color("834331")
const IVORY = Color("ffecae")
const MIST = Color("bda4fe")
const FOAM = Color("aceede")

static func paint(c: Control, rect: Rect2, kind: String, rarity: int) -> void:
	c.draw_set_transform(rect.position,0,rect.size/100.0)
	match kind:
		"reliquaire": _shrine(c,rarity)
		"souvenir": _drowned(c)
		"fallback": _star(c,Vector2(50,50),31,IVORY)
		_:
			if kind in Mastery.EMBLEMS.values(): Mastery.emblem(c,kind)
			else: Rogue.paint(c,kind)
	c.draw_set_transform(Vector2.ZERO)

static func _facet(c: Control, points: Array, tint: Color) -> void:
	var shape := PackedVector2Array()
	for i in range(0,points.size(),2): shape.append(Vector2(points[i],points[i+1]))
	c.draw_colored_polygon(shape,tint)

static func _star(c: Control, p: Vector2, r: float, tint: Color) -> void:
	var shape := PackedVector2Array()
	for i in 8:
		var ray := Vector2.from_angle(i*PI/4)
		shape.append(p+ray*Vector2(.69,1.0)*r*(1.0 if i%2 == 0 else .24))
	c.draw_colored_polygon(shape,tint)

static func _shrine(c: Control, rank: int) -> void:
	# Halo gravé, petites étoiles et pinacles latéraux.
	var center := Vector2(50,53)
	c.draw_circle(center,40,Color("33175376"))
	c.draw_circle(center,38,IVORY,false,.9,true)
	for i in 24:
		var d := Vector2.from_angle(i*PI/12)
		c.draw_line(center+d*33,center+d*(43 if i%3 == 0 else 37),Color("ffe8a5c0"),1.1,true)
	for x in [21,79]:
		_facet(c,[x-7,90,x-5,47,x-8,44,x,18,x+8,44,x+5,47,x+7,90],INK)
		_facet(c,[x-5,43,x,23,x+5,43],GOLD)
		_facet(c,[x,43,x,24,x+5,43],SHADE)
		c.draw_rect(Rect2(x-3,46,6,42),SHADE)
		c.draw_rect(Rect2(x-3,46,2,42),IVORY)
		for y in [45,69,84]: c.draw_rect(Rect2(x-5,y,10,2),GOLD)
		_star(c,Vector2(x,18),5,IVORY)
	# Ogive à plusieurs filets, sertie d’une pierre lumineuse.
	_facet(c,[23,93,27,39,50,5,73,39,77,93],INK)
	_facet(c,[26,90,29,40,50,9,71,40,74,90],GOLD)
	_facet(c,[50,9,71,40,74,90,50,90],SHADE)
	_facet(c,[31,86,32,42,50,16,68,42,69,86],INK)
	c.draw_polyline(PackedVector2Array([Vector2(34,83),Vector2(35,43),Vector2(50,21),Vector2(65,43),Vector2(66,83)]),GOLD,1.5,true)
	_star(c,Vector2(50,10),10,IVORY)
	_star(c,Vector2(50,31),5,GOLD)
	for i in 7:
		c.draw_circle(Vector2(50,58),22-i*2,Color("a675ff20"))
	_facet(c,[50,37,63,57,50,79,37,57],IVORY)
	_facet(c,[50,40,61,57,50,76,39,57],Color("60208a"))
	_facet(c,[39,57,50,40,50,57],MIST)
	_facet(c,[61,57,50,76,50,57],Color("b168ff"))
	_facet(c,[50,43,56,57,50,70,44,57],Color("e7a5ff"))
	_star(c,Vector2(50,57),11,Color("fffbe1"))
	# Socle chanfreiné et éclats autour des légendaires.
	_facet(c,[9,98,14,86,31,80,69,80,86,86,91,98],INK)
	_facet(c,[14,95,17,87,32,83,68,83,83,87,86,95],GOLD)
	_facet(c,[17,95,21,88,79,88,83,95],SHADE)
	c.draw_line(Vector2(30,84),Vector2(70,84),IVORY,1.5,true)
	for x in [34,50,66]: _star(c,Vector2(x,90),4,MIST)
	for i in rank:
		var p := Vector2(9+(i%2)*82,54-i*15)
		_star(c,p,6,IVORY)

static func _drowned(c: Control) -> void:
	# Médaillon suspendu à une chaîne brisée sous la ligne d’eau.
	for i in 7:
		var link := Vector2(78-i*3.8,8+i*5.0)
		c.draw_circle(link,3.5,INK,false,2.6,true)
		c.draw_circle(link,3.5,GOLD,false,1.1,true)
	var p := Vector2(50,57)
	for r in [26,23,21]:
		c.draw_circle(p,r,INK if r != 23 else GOLD,true,-1,true)
	c.draw_circle(p,18,Color("16787b"))
	c.draw_circle(p,18,FOAM,false,1,true)
	_facet(c,[50,42,58,55,59,61,56,67,50,70,44,67,41,61,42,55],FOAM)
	_facet(c,[50,44,57,56,57,62,52,67,48,65,53,58],Color("288884"))
	_star(c,Vector2(31,43),8,IVORY)
	for b in [Vector2(25,22),Vector2(19,32),Vector2(76,28),Vector2(83,44)]:
		c.draw_circle(b,2.8,FOAM,false,1.2,true)
	for i in 3:
		var edge := PackedVector2Array()
		for j in 43:
			edge.append(Vector2(8+2*j,64+i*8+2.5*sin(j*.33+i*2)))
		var water := edge.duplicate()
		water.append(Vector2(92,97))
		water.append(Vector2(8,97))
		c.draw_colored_polygon(water,Color("083342a0"))
		c.draw_polyline(edge,FOAM if i == 0 else Color("42b9ae"),1.6,true)
