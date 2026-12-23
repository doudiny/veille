extends RefCounted
## Glyphes originaux des huit incantations. Repère centré de 32 unités.
## Le cercle, ses lignes et les cartes en vol utilisent les mêmes signes.
const INK := Color("120f24")
const LIGHT := Color("fff1ce")
const TINTS := {
	"mage.explosion":Color("ffac5a"), "mage.c08":Color("bd94ff"),
	"mage.c10":Color("ffdb5d"), "mage.c12":Color("fb8893"),
	"mage.r13":Color("8dc7ff"), "mage.r07":Color("68e6c7"),
	"mage.l01":Color("ff7851"), "mage.l07":Color("e6c5ff"),
}

static func tint(id: String) -> Color:
	return TINTS.get(id,LIGHT)

static func paint(c: Control, rect: Rect2, id: String) -> void:
	c.draw_set_transform(rect.get_center(),0,rect.size/32.0)
	var hue := tint(id)
	c.draw_circle(Vector2.ZERO,15,INK,true,-1,true)
	c.draw_circle(Vector2.ZERO,14,Color(hue,.15),true,-1,true)
	c.draw_circle(Vector2.ZERO,14.5,hue,false,1.2,true)
	match id:
		"mage.explosion":
			# Soleil déchiré en huit pointes.
			var sun := PackedVector2Array()
			for i in 16:
				sun.append(Vector2.from_angle(i*PI/8)*(4 if i%2 else 12))
			c.draw_colored_polygon(sun,hue)
			c.draw_circle(Vector2.ZERO,3,LIGHT)
		"mage.c08":
			# Goutte d’encre fendue d’un trait de plume.
			_fill(c,[0,-12,8,1,8,6,4,10,-4,10,-8,6,-8,1],hue)
			_fill(c,[1,-5,-1,4,-5,7,-5,2],INK)
			_fill(c,[2,-4,6,3,4,6],LIGHT)
		"mage.c10":
			_fill(c,[3,-12,8,-11,3,-3,10,-3,-6,12,-2,3,-10,3],hue)
			_fill(c,[4,-10,-4,1,1,1,0,5,6,-1,0,-1],LIGHT)
		"mage.c12":
			# Visage sous une capuche de chœur.
			_fill(c,[-10,6,-8,-5,0,-12,8,-5,10,6,3,10,0,7,-3,10],hue)
			_fill(c,[-6,2,-4,-4,0,-7,5,-4,6,2,0,10],LIGHT)
			_fill(c,[-5,-2,0,0,-2,2,-4,1],INK)
			_fill(c,[5,-2,0,0,2,2,4,1],INK)
			c.draw_circle(Vector2(0,5),2,INK)
		"mage.r13":
			var line := PackedVector2Array([Vector2(-9,4),Vector2(-5,-6),Vector2(3,3),Vector2(8,-5)])
			c.draw_polyline(line,hue,2,true)
			for point in line:
				c.draw_circle(point,2.4,LIGHT,true,-1,true)
			_fill(c,[1,-9,4,-12,5,-8],hue)
		"mage.r07":
			# Vasque et jets opposés.
			_fill(c,[-11,2,11,2,5,7,2,7,5,10,-5,10,-2,7,-5,7],hue)
			_fill(c,[0,-12,3,-7,0,2,-3,-7],LIGHT)
			for x in [-1,1]:
				_fill(c,[x*2,1,x*6,-6,x*10,-7,x*12,-3,x*8,-4],hue)
		"mage.l01":
			_fill(c,[-10,1,-2,-9,-3,-5,8,-10,11,-10,5,1,9,0,-3,10],hue)
			c.draw_circle(Vector2(-4,4),6,LIGHT,true,-1,true)
			c.draw_circle(Vector2(-3,3),3.5,hue,true,-1,true)
			_fill(c,[-3,2,7,-7,3,1],LIGHT)
		"mage.l07":
			c.draw_circle(Vector2(-3,-4),7.5,hue,true,-1,true)
			c.draw_circle(Vector2(0,-7),6,INK,true,-1,true)
			_fill(c,[-5,7,-2,3,0,-3,4,-5,7,-3,8,3,11,7],LIGHT)
			c.draw_circle(Vector2(3,9),2,hue)
		_:
			_fill(c,[0,-11,8,0,0,11,-8,0],hue)
			_fill(c,[0,-6,4,0,0,6,-4,0],INK)
	c.draw_set_transform(Vector2.ZERO)

static func _fill(c: Control, coords: Array, color: Color) -> void:
	var outline := PackedVector2Array()
	for i in range(0,coords.size(),2):
		outline.append(Vector2(coords[i],coords[i+1]))
	c.draw_colored_polygon(outline,color)
