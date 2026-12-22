extends RefCounted

# Repères de famille pour le cadre B. Le numéro historique d’une carte
# n’indique ni sa mécanique ni sa rareté.
const KINDS = {
	"rogue.c01": "scroll",
	"rogue.c02": "scroll",
	"rogue.l04": "scroll",
	"rogue.r18": "scroll",
	"rogue.l05": "scroll",
	"rogue.c03": "chest",
	"rogue.c04": "chest",
	"rogue.r09": "chest",
	"rogue.r10": "chest",
	"rogue.c05": "coins",
	"rogue.c06": "coins",
	"rogue.c13": "coins",
	"rogue.r11": "coins",
	"rogue.r14": "coins",
	"rogue.r19": "coins",
	"rogue.l06": "coins",
	"rogue.c07": "d20",
	"rogue.c08": "d20",
	"rogue.r04": "d20",
	"rogue.l08": "d20",
	"rogue.c09": "skull",
	"rogue.c10": "skull",
	"rogue.c17": "skull",
	"rogue.r15": "skull",
	"rogue.r16": "skull",
	"rogue.l07": "skull",
	"rogue.c11": "dagger",
	"rogue.c14": "dagger",
	"rogue.c15": "dagger",
	"rogue.c16": "dagger",
	"rogue.c18": "dagger",
	"rogue.r12": "dagger",
	"rogue.r13": "dagger",
	"rogue.r17": "dagger",
	"rogue.r20": "dagger",
	"rogue.r21": "dagger",
	"rogue.l09": "dagger",
}

const INK = Color("201924")
const BROWN = Color("653329")
const BRONZE = Color("b6682b")
const GOLD = Color("ecaa3c")
const GLEAM = Color("ffe282")
const IVORY = Color("fff1bb")
const RED = Color("9f2830")

static func paint(c: Control, kind: String) -> void:
	match kind:
		"scroll": _scroll(c)
		"chest": _chest(c)
		"coins": _coins(c)
		"d20": _die(c)
		"skull": _skull(c)
		"dagger": _dagger(c)

# Même repère local de 100 unités que les autres motifs du Reliquaire.
static func _patch(c: Control, points: Array, tint: Color, edge := 0.0) -> void:
	var shape := PackedVector2Array()
	for i in range(0, points.size(), 2):
		shape.append(Vector2(points[i], points[i + 1]))
	c.draw_colored_polygon(shape, tint)
	if edge > 0:
		shape.append(shape[0])
		c.draw_polyline(shape, INK, edge, true)

static func _glint(c: Control, x: float, y: float, r: float) -> void:
	var s := r * 0.19
	_patch(c, [x, y-r, x+s, y-s, x+r*.7, y, x+s, y+s, x, y+r, x-s, y+s, x-r*.7, y, x-s, y-s], IVORY)

# Parchemin déroulé en biais. Le sceau de cire et ses deux bandes
# restent dégagés du cartouche et du blason d’énergie.
static func _scroll(c: Control) -> void:
	_patch(c, [15,26, 17,19, 21,16, 68,10, 77,13, 82,21, 81,28, 62,32, 17,35], GOLD, 3)
	_patch(c, [64,14, 72,14, 77,19, 77,25, 67,27], BROWN)
	_patch(c, [14,26, 20,18, 69,11, 66,16, 67,25, 77,49, 75,53, 80,56,
		84,76, 81,81, 24,90, 18,80, 20,64, 17,44, 19,40, 16,39], Color("e6b35e"), 3)
	_patch(c, [19,27, 24,20, 62,15, 64,27, 71,49, 64,61, 26,69, 25,45], IVORY)
	_patch(c, [26,29, 58,23, 55,28, 27,33], BROWN)
	_patch(c, [27,39, 59,33, 60,36, 29,42], BRONZE)
	_patch(c, [30,47, 48,43, 43,47, 30,50], BRONZE)
	_patch(c, [11,75, 16,67, 51,61, 49,68, 53,79, 59,84, 22,90, 14,86], IVORY, 2.5)
	_patch(c, [15,75, 20,71, 26,73, 27,80, 18,83], BROWN)
	_patch(c, [27,86, 32,79, 31,73, 50,70, 53,79, 58,82], Color("d49544"))
	_patch(c, [55,65, 67,61, 79,65, 87,85, 76,81, 72,92, 63,71, 57,92, 52,84, 42,89], RED, 2)
	var seal := Vector2(64,57)
	c.draw_circle(seal,17,INK,true,-1,true)
	c.draw_circle(seal,14.5,RED,true,-1,true)
	c.draw_circle(seal,11,Color("f36839"),false,2,true)
	_glint(c,64,56,9)
	_glint(c,56,46,4)

# Coffre béant, large de face. La serrure se lit sur le panneau sombre.
static func _chest(c: Control) -> void:
	_patch(c, [9,47, 11,30, 20,20, 30,16, 69,16, 80,20, 89,30, 91,47,
		81,54, 17,54], GOLD, 3)
	_patch(c, [16,43, 17,32, 26,23, 73,23, 83,32, 84,43], BROWN, 2)
	_patch(c, [20,42, 26,29, 72,29, 81,42], INK)
	_patch(c, [8,53, 18,42, 82,42, 92,53, 86,86, 15,86], BROWN, 3)
	_patch(c, [14,53, 23,41, 32,40, 41,33, 53,35, 63,31, 71,40, 81,41, 88,53], GOLD, 2)
	for p in [Vector2(22,49),Vector2(33,44),Vector2(46,38),Vector2(62,37),Vector2(76,46)]:
		c.draw_circle(p,5,BRONZE)
		c.draw_circle(p-Vector2(1,2),4,GLEAM)
	_patch(c, [38,44, 44,39, 52,39, 59,44, 48,57], Color("26918a"), 1.8)
	_patch(c, [40,44, 45,41, 51,41, 55,44, 47,45, 49,52], Color("95ffce"))
	_patch(c, [9,53, 91,53, 88,86, 12,86], Color("873722"), 3)
	c.draw_line(Vector2(15,68),Vector2(85,68),BROWN,3)
	_patch(c, [9,52, 91,52, 91,59, 9,59], GOLD, 2)
	_patch(c, [12,81, 88,81, 88,87, 12,87], BRONZE, 2)
	for x in [20,80]:
		_patch(c, [x-5,53, x+5,53, x+5,85, x-5,85], GOLD, 2)
		for y in [58,79]: c.draw_circle(Vector2(x,y),1.8,BROWN)
	_patch(c, [39,54, 61,54, 61,72, 50,79, 39,72], GLEAM, 2.4)
	c.draw_circle(Vector2(50,62),4.5,INK)
	_patch(c, [50,60, 54,73, 46,73], INK)
	_glint(c,30,33,12)
	_glint(c,68,23,8)
	_glint(c,75,52,6)

# Trois pièces en suspension. Le liseré décalé donne l’épaisseur
# du métal sans confondre la silhouette avec un coffre de face.
static func _coin(c: Control, x: float, y: float, r: float) -> void:
	var p := Vector2(x,y)
	var shadow := p + Vector2(2,4)
	c.draw_circle(shadow,r+2,INK,true,-1,true)
	c.draw_circle(shadow,r,BRONZE,true,-1,true)
	c.draw_circle(p,r+1.8,INK,true,-1,true)
	c.draw_circle(p,r,GOLD,true,-1,true)
	c.draw_arc(p,r-2,PI*.8,PI*1.9,18,GLEAM,3,true)
	c.draw_circle(p,r*.75,BRONZE,false,2,true)
	var d := r*.56
	_patch(c, [x-d*.8,y, x,y-d, x+d*.8,y, x,y+d], BROWN)
	_patch(c, [x-d*.8,y, x,y-d, x+d*.8,y, x,y+d*.47], GLEAM)
	_patch(c, [x,y-d, x+d*.8,y, x,y+d*.47], IVORY)

static func _coins(c: Control) -> void:
	_coin(c,28,61,17)
	_coin(c,68,28,16)
	_coin(c,64,66,22)
	_glint(c,36,27,11)
	_glint(c,15,47,7)
	_glint(c,80,51,9)
	_glint(c,47,77,7)

# Les trois arêtes d’une face de l’icosaèdre convergent vers la
# couronne de triangles. Aucune face ne prédit le jet du joueur.
static func _die(c: Control) -> void:
	var ice := Color("94f3e8")
	var jade := Color("369ca0")
	var teal := Color("1e556c")
	var navy := Color("202f50")
	_patch(c, [50,8, 86,29, 86,70, 50,91, 14,70, 14,29], teal, 4)
	_patch(c, [50,8, 50,27, 14,29], ice)
	_patch(c, [50,8, 86,29, 50,27], jade)
	_patch(c, [14,29, 32,61, 14,70], jade)
	_patch(c, [14,29, 50,27, 32,61], Color("56c2be"))
	_patch(c, [50,27, 86,29, 68,61], navy)
	_patch(c, [14,70, 32,61, 50,91], navy)
	_patch(c, [68,61, 50,91, 32,61], jade)
	_patch(c, [32,61, 50,27, 68,61], ice)
	_patch(c, [36,59, 50,33, 63,59], teal)
	for side in [-1,1]:
		var a := Vector2(50+36*side,29)
		var b := Vector2(50+18*side,61)
		var line := PackedVector2Array([Vector2(50,8),a,Vector2(50,27),b,
			Vector2(50,91),Vector2(50+36*side,70),b,a])
		c.draw_polyline(line,INK,2.3,true)
	c.draw_line(Vector2(50,8),Vector2(50,27),INK,2.3)
	c.draw_line(Vector2(32,61),Vector2(68,61),INK,2.3)
	_glint(c,50,49,8)
	_glint(c,31,61,7)

static func _skull(c: Control) -> void:
	var bone := Color("c5a778")
	_patch(c, [20,50, 18,37, 24,22, 35,13, 51,10, 66,13, 78,24, 82,39, 78,52,
		80,61, 65,70, 64,82, 57,87, 42,87, 36,82, 35,70, 21,62], bone, 3.4)
	_patch(c, [23,39, 27,24, 40,15, 60,16, 70,26, 73,40, 67,53, 74,61, 60,65,
		59,79, 41,79, 39,66, 25,60], IVORY)
	_patch(c, [22,44, 25,39, 45,46, 38,59, 26,55], bone)
	_patch(c, [53,44, 72,37, 73,57, 60,60], bone)
	_patch(c, [26,44, 33,42, 45,47, 42,57, 34,60, 27,55], INK, 1.8)
	_patch(c, [54,47, 66,42, 72,44, 71,56, 64,60, 57,58], INK, 1.8)
	_patch(c, [43,67, 49,55, 55,67, 49,65], INK)
	_patch(c, [52,12, 42,24, 50,24, 44,37, 56,21, 48,21, 56,12], BROWN)
	_patch(c, [29,63, 37,65, 36,73], INK)
	_patch(c, [70,63, 62,65, 63,73], INK)
	c.draw_line(Vector2(37,74),Vector2(63,74),BROWN,2)
	for x in [42,49,56]: c.draw_line(Vector2(x,71),Vector2(x,83),INK,2.2)
	for x in [35,64]:
		c.draw_circle(Vector2(x,51),4,Color("e55524"))
		_glint(c,x,51,3.6)

# Dague en diagonale, garde recourbée et acier à deux tranchants.
static func _dagger(c: Control) -> void:
	_patch(c, [11,62, 17,43, 32,28, 48,25, 29,34, 18,48], GLEAM)
	_patch(c, [47,82, 67,73, 83,55, 86,41, 85,61, 68,79], GLEAM)
	_patch(c, [28,52, 62,19, 92,8, 80,37, 46,71], Color("7396a6"), 3.2)
	_patch(c, [31,52, 62,21, 89,11, 38,61], Color("e2fbef"))
	_patch(c, [44,61, 89,11, 76,34, 45,65], Color("395475"))
	_patch(c, [43,63, 79,34, 47,68], Color("98e0db"))
	_patch(c, [10,81, 32,58, 42,68, 19,90], BROWN, 3)
	for i in 3:
		var p := Vector2(17+i*5,75-i*5)
		c.draw_line(p,p+Vector2(8,8),BRONZE,2.2,true)
	_patch(c, [14,38, 32,43, 56,68, 62,86, 46,72, 27,52], GOLD, 3)
	_patch(c, [17,41, 29,45, 53,69, 42,63], IVORY)
	_patch(c, [26,59, 39,47, 52,60, 40,73], GLEAM, 2.4)
	_patch(c, [32,59, 39,52, 46,60, 40,67], RED)
	_patch(c, [7,83, 14,76, 24,86, 16,93, 8,92], GOLD, 2.4)
	_glint(c,65,21,11)
