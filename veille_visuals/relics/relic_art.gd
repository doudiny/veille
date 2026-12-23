extends Control
## Gravures originales de l’abbaye. Le repère interne va de 0 à 100.
## L’illustration ne dépend que d’une clé, jamais de la partie en cours.
const StarterArt = preload("res://veille_visuals/relics/starter_art.gd")
const UnlockArt = preload("res://veille_visuals/relics/unlock_art.gd")
const BLACK := Color("120f1a")
const IVORY := Color("ffecc6")
const GOLD := Color("edac4c")
const COPPER := Color("a3532b")
const RUST := Color("552735")
const SILVER := Color("a4c3c2")
const SLATE := Color("46556b")
const TEAL := Color("38968f")
const SEA := Color("164557")
const RED := Color("d44b39")
const WINE := Color("771e36")
const ICE := Color("adfff4")

var relic_id: String:
	set(value):
		relic_id = value
		queue_redraw()

func _init(key := ""):
	relic_id = key
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)

func _draw():
	var s := minf(size.x,size.y) / 100.0
	if s <= 0: return
	draw_set_transform(size*.5-Vector2(50,50)*s,0,Vector2.ONE*s)
	match relic_id:
		"coffin_nail": nail()
		"gate_buckle": buckle()
		"copyist_marker": marker()
		"pilgrim_bread": bread()
		"beggar_coin": coin()
		"hound_fang": fang()
		"bedside_gargoyle": gargoyle()
		"crossed_missal": book()
		"hospice_chalice": cup()
		"vespers_hourglass": glass()
		"dead_kings_treasure": king()
		"belfry_pendulum": pendulum()
		_:
			if not StarterArt.paint(self,relic_id) and not UnlockArt.paint(self,relic_id):
				jewel(50,50,18,SILVER,SLATE)
	draw_set_transform(Vector2.ZERO)

# Aplats, tailles et rehauts de burin.
func points(coords: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in range(0,coords.size(),2):
		out.append(Vector2(coords[i],coords[i+1]))
	return out

func p(col: Color, coords: Array, width := 0.0):
	var polygon := points(coords)
	draw_colored_polygon(polygon,col)
	if width > 0:
		polygon.append(polygon[0])
		draw_polyline(polygon,BLACK,width,true)

func l(coords: Array, col := BLACK, width := 1.3):
	draw_polyline(points(coords),col,width,true)

func circ(x:float,y:float,r:float,col:Color,outline:=0.0):
	draw_circle(Vector2(x,y),r,col,true,-1,true)
	if outline > 0: draw_circle(Vector2(x,y),r,BLACK,false,outline,true)

func oval(x:float,y:float,rx:float,ry:float,col:Color,width:=0.0):
	var v := PackedVector2Array()
	for i in 32:
		v.append(Vector2(x,y)+Vector2.from_angle(TAU*i/32.)*Vector2(rx,ry))
	draw_colored_polygon(v,col)
	if width > 0:
		v.append(v[0])
		draw_polyline(v,BLACK,width,true)

func jewel(x:float,y:float,r:float,c:Color,shadow:Color):
	p(c,[x,y-r,x+r*.75,y,x,y+r,x-r*.75,y],1.7)
	p(shadow,[x,y+r,x+r*.75,y,x,y-r])
	p(IVORY,[x-r*.6,y,x,y-r,x-r*.18,y-r*.18])

func glint(x:float,y:float,r:float,col:=IVORY):
	p(col,[x,y-r,x+r*.14,y-r*.2,x+r*.72,y,x+r*.14,y+r*.1,x,y+r,x-r*.13,y+r*.13,x-r*.72,y,x-r*.12,y-r*.17])

func nail():
	# Clou forgé d’un seul tenant. La pointe prolonge l’axe de la tête.
	p(SLATE,[23,37,37,23,78,67,93,93,67,78],2.8)
	p(SILVER,[37,25,77,67,92,92,71,71,32,33])
	p(IVORY,[42,31,76,67,73,68,57,52])
	p(SEA,[28,41,35,36,71,72,66,74])
	p(BLACK,[31,33,37,31,71,71,83,85,65,69])
	p(IVORY,[71,71,77,68,91,91])
	l([66,76,71,71,77,68],BLACK,1.3)
	# Oxydation au col et petites entailles sur le fer.
	p(RUST,[27,42,42,27,51,39,48,40,48,45,42,44,39,51,36,50])
	p(COPPER,[42,30,50,39,45,41,46,39,42,38,39,42,37,39])
	p(GOLD,[43,33,48,38,44,37])
	l([45,52,49,48,53,47])
	l([49,56,52,53],SILVER,1.3)
	l([59,55,63,54],SLATE,1.1)
	# Tête pleine, facettes de forge et petites marques de marteau.
	p(SLATE,[8,33,33,8,41,9,48,16,48,23,40,35,35,40,23,48,16,48,9,41],2.7)
	p(SILVER,[11,40,18,40,23,47,16,46])
	p(SEA,[24,39,36,30,41,32,34,39,24,46])
	l([41,17,47,23,42,30],SILVER,1.4)
	p(SILVER,[9,41,8,33,14,22,22,14,33,8,41,9,42,17,36,27,27,36,17,42],2.5)
	p(IVORY,[9,36,10,33,15,23,23,15,33,10,39,10,24,18,17,24])
	p(SLATE,[14,40,26,32,38,20,41,13,40,18,35,27,26,35,17,41])
	p(IVORY,[14,36,19,26,28,18,33,17,27,23])
	p(SLATE,[19,34,22,29,26,29,24,32])
	l([19,35,24,33,26,30],ICE,1.1)
	p(SLATE,[31,19,33,15,36,16,35,19])
	p(SEA,[16,28,18,24,20,25])
	glint(34,10,5)

func buckle():
	# Cuir de porte et ardillon forgé.
	p(RUST,[5,56,72,7,95,43,27,92],2.8)
	p(COPPER,[7,56,72,9,74,13,9,60])
	for i in 8:
		l([14+i*8,61-i*6,18+i*8,58-i*6],GOLD,1)
	p(SEA,[17,18,60,14,85,32,76,75,55,91,28,76],3.1)
	p(TEAL,[20,20,42,19,27,29,33,66,50,82,31,74])
	p(GOLD,[17,18,60,14,85,32,75,74,55,91,28,76,19,24,30,30,36,68,55,78,66,68,73,36,58,26,29,27],2.1)
	p(IVORY,[18,19,60,15,84,32,59,20,35,23,28,27])
	p(COPPER,[83,35,75,73,55,90,55,79,67,69])
	p(RUST,[34,41,59,27,72,37,66,65,48,73,36,67],1.7)
	l([36,48,63,32],COPPER,2)
	for x in [41,50,59]: circ(x,70-(x-30)*.6,2.2,BLACK)
	p(SILVER,[42,20,57,17,57,33,51,61,45,32],2)
	l([47,25,51,49,53,32],IVORY,1.5)
	for a in [[26,35],[62,23],[76,48],[35,74],[55,83]]:
		circ(a[0],a[1],2.4,IVORY,1.2)
	jewel(49,21,11,TEAL,SEA)
	glint(34,20,6)

func marker():
	p(WINE,[25,83,26,40,52,27,67,49,62,89,42,80,20,94],2.3)
	p(RED,[26,89,30,46,41,41,41,77])
	l([29,84,40,75,59,83,61,51],GOLD,1.25)
	jewel(43,68,6,GOLD,COPPER)
	# Plume fendue sur le ruban.
	p(SILVER,[17,57,12,46,17,35,24,39,21,29,40,16,47,22,47,13,74,7,90,10,76,23,65,26,75,27,66,42,47,45,57,49,43,55,29,53,35,57,28,59],2.4)
	p(IVORY,[16,54,15,44,18,38,29,44,24,30,40,19,49,26,49,16,74,9,86,10,60,20,30,45])
	p(SEA,[24,56,41,41,55,39,50,36,83,13,61,32,72,28,63,40,44,44,48,46,40,50])
	p(GOLD,[8,72,24,48,50,28,76,15,52,31,28,52],1.2)
	l([20,51,39,35,51,29],IVORY)
	for i in 4:
		l([34+i*6,35-i*4,32+i*5,28-i*3],SLATE,.8)
		l([29+i*6,47-i*4,37+i*7,48-i*4],SLATE,.9)
	circ(61,64,10.5,GOLD,1.8)
	circ(61,64,7.5,RUST,1.3)
	glint(61,64,6)
	l([68,72,78,75,82,66,86,70],GOLD,1.7)
	p(GOLD,[81,68,83,58,93,53,92,65,87,70],1.4)

func bread():
	p(SEA,[8,62,17,38,83,39,96,66,75,88,56,84,37,94,14,78],2.6)
	p(TEAL,[14,67,35,65,77,50,92,66,64,79,39,88,32,77,16,75])
	l([18,75,38,90,53,81,72,85,92,67],IVORY,1.8)
	l([25,66,39,85,78,66],ICE,1.1)
	p(COPPER,[10,56,14,37,29,25,49,19,69,21,83,29,91,41,89,54,72,66,44,75,25,73,16,67],2.6)
	p(GOLD,[11,54,16,38,30,26,48,20,68,22,81,30,86,42,80,51,52,62,32,65,19,64])
	p(RUST,[14,60,28,69,59,64,83,52,90,41,88,54,68,67,43,73,25,72,16,66])
	for i in 3:
		var x := 19+i*18
		var y := [36,26,24][i] as int
		p(COPPER,[x,y,x+7,y-2,x+17,y+9,x+19,y+21,x+11,y+14])
		p(IVORY,[x,y,x+7,y-2,x+15,y+5,x+17,y+12,x+12,y+7])
		l([x+1,y+4,x+6,y+12,x+17,y+19],RUST,1.3)
	for dot in [[21,54],[40,48],[47,58],[63,48],[76,32],[80,44],[32,58]]:
		l([dot[0],dot[1],dot[0]+2,dot[1]-1],IVORY,1.7)
	# Épi de blé.
	l([22,85,62,69,95,51],BLACK,4)
	l([22,85,62,69,95,51],GOLD,1.8)
	for i in 4:
		var x := 56+i*8
		var y := 72-i*4
		p(GOLD,[x,y,x-1,y-8,x+5,y-14,x+5,y-5],1.1)
		p(IVORY,[x,y,x+9,y-2,x+13,y+2,x+5,y+3],1.2)

func coin():
	l([52,43,32,17,21,19,15,10,5,20],BLACK,7)
	l([52,43,32,17,21,19,15,10,5,20],RED,4)
	circ(49,56,36,COPPER,2.8)
	circ(52,53,36,GOLD,2.4)
	p(COPPER,[27,77,43,80,69,68,84,43,87,54,83,69,68,83,48,88,34,83])
	circ(52,53,31,COPPER,1.4)
	circ(52,53,26,GOLD,1.4)
	for i in 24:
		var v := Vector2.from_angle(i*TAU/24)
		draw_line(Vector2(52,53)+v*27,Vector2(52,53)+v*30,IVORY if i>12 else RUST,1.6,true)
	p(RUST,[51,33,56,51,75,49,60,57,67,70,52,63,37,72,45,57,29,48,48,51])
	glint(52,56,20,IVORY)
	circ(52,37,6,BLACK)
	l([52,38,58,16,76,7,89,15,91,27,79,30,66,20],BLACK,6.5)
	l([52,38,58,16,76,7,89,15,91,27,79,30,66,20],RED,3.5)
	l([52,36,58,15,75,7],IVORY,.9)
	glint(24,33,8)

func fang():
	l([55,22,43,10,23,8,12,20,22,32,37,31],BLACK,6.5)
	l([55,22,43,10,23,8,12,20,22,32,37,31],COPPER,3.5)
	# Croc d'ivoire.
	p(IVORY,[41,30,73,20,82,39,80,57,69,75,46,86,17,89,32,80,43,68,49,51],2.8)
	p(Color("ce9460"),[60,37,74,35,77,55,65,69,46,81,26,87,48,74,60,59])
	p(RUST,[75,26,80,40,78,56,67,74,47,84,64,67,71,50,68,38])
	l([34,81,55,71,62,58,60,52,57,58,60,46],COPPER,1.2)
	for i in 4: l([49-i,54+i*3,53-i,52+i*3],COPPER,1.2)
	p(GOLD,[30,26,39,17,64,8,71,14,75,25,82,27,84,32,53,47,45,47,44,41,37,41],2.4)
	p(RUST,[37,28,43,20,63,11,69,17,69,23,45,35,39,34])
	p(COPPER,[72,22,78,26,46,43,43,37])
	l([42,29,63,18],RED,3.2)
	for i in 2:
		circ(57-i*8,29+i*4,3.5,IVORY,1.8)
	p(WINE,[47,36,29,38,10,58,21,55,14,70,34,57,52,42],1.7)
	p(RED,[45,37,30,39,15,54,22,51,33,46,25,56])
	jewel(50,36,11,RED,WINE)

func gargoyle():
	# La pierre se lit de face. Les ailes de chauve-souris s’évasent
	# derrière les cornes et les griffes retombent devant la corniche.
	const STONE := Color("78889a")
	const MOON := Color("cad8d9")
	const SHADE := Color("30374c")
	const ABYSS := Color("121220")
	# Corniche à ressauts.
	p(SLATE,[10,79,89,79,88,86,82,87,79,93,20,93,18,87,12,86],2.7)
	p(SILVER,[11,79,89,79,86,83,13,83])
	p(ABYSS,[15,85,85,85,82,88,20,88])
	l([20,89,74,89],STONE,1.6)
	for side in 2:
		# Le repère des membres pairs se reflète autour de la clef de voûte.
		if side == 1:
			var s := minf(size.x,size.y) / 100.0
			draw_set_transform(size*.5+Vector2(50,-50)*s,0,Vector2(-s,s))
		# Échine de l’aile, crochet d’os et deux festons.
		p(SHADE,[43,49,27,20,7,8,14,22,5,46,5,63,13,54,20,54,21,61,27,57,34,61],2.7)
		p(STONE,[9,12,26,21,41,49,21,29,10,42,17,22])
		p(MOON,[9,12,24,21,38,43,21,24,17,27])
		p(ABYSS,[17,28,8,55,18,49,25,51,21,35])
		p(STONE,[19,29,13,47,19,42,23,53])
		l([18,22,21,30,31,50],SILVER,1.2)
		# Genou replié et talon de la patte arrière.
		p(STONE,[34,56,20,54,11,61,11,70,20,77,16,80,31,79,39,70],2.4)
		p(MOON,[27,57,17,58,13,63,14,69,16,64,23,62,31,64])
		p(SHADE,[16,67,24,61,32,66,27,77,21,77,24,72])
		l([17,67,22,67,25,73],SLATE,1.4)
	var scale_unit := minf(size.x,size.y) / 100.0
	draw_set_transform(size*.5-Vector2(50,50)*scale_unit,0,Vector2.ONE*scale_unit)
	# Poitrine sculptée.
	p(SLATE,[20,48,35,40,64,40,80,48,70,63,64,78,34,78,30,63],2.4)
	p(SHADE,[33,51,68,52,59,73,51,79,42,74])
	p(STONE,[38,55,50,64,63,56,56,68,50,75,43,67])
	l([46,65,50,67,55,64],ABYSS,1.5)
	for side in 2:
		if side == 1:
			draw_set_transform(size*.5+Vector2(50,-50)*scale_unit,0,Vector2(-scale_unit,scale_unit))
		# Avant-bras de pierre en appui.
		p(STONE,[33,42,23,49,25,63,33,75,27,81,43,80,39,67,40,53],2.5)
		p(MOON,[29,47,25,52,28,62,34,69,30,54,36,54])
		p(SHADE,[32,55,39,58,37,66,41,76,36,73])
		l([26,56,30,54,33,58],SLATE,1.2)
		for i in 3:
			var x := 26+6*i
			var y := 84 if i == 1 else 83
			p(SILVER,[x,76,x+4,73,x+7,77,x+6,y-1,x+4,y+2,x+3,y-2,x,y-2],1.6)
			p(MOON,[x+1,76,x+4,74,x+4,78,x+2,81])
		# Oreille pointue puis corne recourbée.
		p(SLATE,[35,31,17,27,23,39,35,47],2.2)
		p(ABYSS,[31,35,21,30,29,39])
		p(STONE,[45,22,35,14,33,5,27,12,28,22,36,31],2.4)
		p(MOON,[32,8,30,15,31,21,37,25,34,17])
		l([33,13,28,16,30,20],SHADE,1.1)
	draw_set_transform(size*.5-Vector2(50,50)*scale_unit,0,Vector2.ONE*scale_unit)
	# Front fendu, crocs et gueule ouverte de la gargouille.
	p(STONE,[29,27,43,17,57,17,71,27,68,38,71,43,63,56,54,63,45,63,35,56,29,44,32,37],2.8)
	p(MOON,[31,27,44,19,54,19,50,26,43,27,49,34,39,29])
	p(SLATE,[58,20,69,27,58,29,53,33,56,27,51,28])
	l([52,18,48,22,52,24,50,30],SHADE,1.4)
	p(ABYSS,[32,30,49,36,51,36,68,30,63,40,58,41,65,47,59,57,50,61,40,56,35,46,42,41,35,40])
	for side in [0,1]:
		if side == 1:
			draw_set_transform(size*.5+Vector2(50,-50)*scale_unit,0,Vector2(-scale_unit,scale_unit))
		p(GOLD,[35,33,46,37,42,39,38,38])
		p(IVORY,[38,35,43,37,40,38])
		p(MOON,[30,40,36,41,38,43,34,48])
		p(SILVER,[38,44,45,39,50,35,50,45,44,48,36,47],1.1)
		p(ABYSS,[41,44,46,42,48,44,46,46])
		p(IVORY,[39,47,45,48,42,55],.8)
		p(IVORY,[47,56,46,52,44,56])
	draw_set_transform(size*.5-Vector2(50,50)*scale_unit,0,Vector2.ONE*scale_unit)
	p(RED,[47,57,50,54,53,57])
	p(MOON,[42,57,50,61,58,57,54,62,47,62])

func book():
	# Les plats du missel sont décalés de (−18, 12).
	# Le dos et les tranches suivent ce décalage. Les bords descendent de 1 pour 4.
	p(WINE,[31,6,87,20,87,82,69,94,13,80,13,18],2.9)
	p(COPPER,[13,80,16,78,72,92,69,94],1.6)
	p(IVORY,[16,78,28,70,84,84,72,92],1.6)
	p(GOLD,[16,78,28,70,40,73,28,81])
	for i in 2:
		l([25-i*3,75+i*2,75-i*3,87.5+i*2],COPPER,.9)
	p(RED,[47,79,56,81.25,56,95,51,90,46,93],1.5)
	p(WINE,[47,79,56,81.25,56,85,47,83])
	p(RUST,[31,68,87,82,84,84,28,70],1.4)
	# Dos en cuir et trois nerfs dorés.
	p(RUST,[13,18,31,6,31,68,13,80],2.2)
	p(WINE,[17,17,26,11,26,69,17,75])
	l([17,74,17,17,28,10],RED,1.4)
	for i in 3:
		var y := 15+i*19
		p(GOLD,[13,y+12,31,y,31,y+6,13,y+18],1.6)
		l([17,y+11,27,y+4],IVORY,1.3)
	# Décor du plat antérieur dans le même plan que les bords de la couvrure.
	p(RED,[31,6,87,20,87,82,31,68],2.5)
	p(WINE,[37,13.5,81,24.5,81,74.5,37,63.5])
	l([37,13.5,81,24.5,81,74.5,37,63.5,37,13.5],GOLD,1.4)
	p(GOLD,[31,6,44,9.25,31,19],1.4)
	p(GOLD,[87,20,74,16.75,87,33],1.4)
	p(GOLD,[31,68,44,71.25,31,55],1.4)
	p(GOLD,[87,82,74,78.75,87,69],1.4)
	p(GOLD,[53,24,61,26,61,37,71,39.5,71,47.5,61,45,61,63,53,61,53,43,43,40.5,43,32.5,53,35],1.5)
	l([55,59,55,41.5,45,39,45,35,55,37.5,55,26,59,27],IVORY,1.5)
	p(BLACK,[40,53,68,32,75,30,64,41,48,52,40,58,43,53])
	p(BLACK,[42,28,50,33,71,57,74,64,48,37])
	# L’attache suit la pente du plat jusqu’au bord opposé au dos.
	p(COPPER,[77,42.5,87,45,87,57,77,54.5],1.8)
	circ(78,49,7.5,GOLD,1.6)
	jewel(78,49,5.6,TEAL,SEA)
	glint(36,12,5)

func cup():
	p(GOLD,[11,31,10,21,88,21,87,28,75,51,58,59,54,74,75,82,76,90,24,90,23,82,44,74,39,59,25,51],2.5)
	p(COPPER,[51,55,82,32,72,50,55,60,54,73,68,82,52,80])
	p(TEAL,[15,29,84,29,73,45,57,55,39,55,25,46],2.2)
	p(SEA,[25,36,33,44,43,43,53,48,73,37,82,32,70,45,58,53,40,54,29,47])
	for x in [25,37,63,75]:
		l([x,31,x+(50-x)*.35,48],GOLD,1.6)
	oval(49,22,40,9,GOLD,2)
	oval(49,21,34,5,WINE,1.2)
	oval(49,23,28,3,RED)
	l([26,22,38,21,43,22],IVORY,1.1)
	p(GOLD,[46,27,52,28,53,36,61,35,61,41,53,42,51,54,46,54,45,42,37,41,37,35,45,36],1.4)
	oval(49,60,12,5,COPPER,1.7)
	jewel(49,60,9,RED,WINE)
	l([45,70,45,74,32,81],IVORY,1.5)
	oval(49,85,27,5,GOLD,1.7)
	p(COPPER,[32,86,69,83,73,86,65,89,44,89])
	glint(22,29,7)
	glint(74,78,7,GOLD)
	glint(84,63,4,IVORY)

func glass():
	var violet := Color("be83ea")
	p(SEA,[30,11,90,27,79,45,57,52,66,71,64,90,10,75,15,57,35,47,27,30],2.4)
	p(ICE,[36,19,83,29,76,40,54,50,57,55,40,49,32,31])
	p(SEA,[39,23,80,30,74,39,48,48,36,34])
	p(violet,[42,33,75,33,71,39,49,50,44,42])
	p(IVORY,[47,34,66,34,53,37])
	p(SILVER,[40,50,51,53,61,68,59,84,20,74,23,61])
	p(SEA,[43,51,50,54,58,70,54,80,22,72,28,58])
	p(violet,[23,72,43,64,56,72,54,79])
	l([29,70,43,64,50,68],IVORY,1.5)
	l([48,48,45,57,44,61],violet,2.8)
	for i in 2:
		var x := 32+57*i
		var y := 12+16*i
		l([x,y,x-19,y+60],BLACK,7)
		l([x,y,x-19,y+60],GOLD,3.6)
		for k in [8,47]:
			circ(x-19*k/60.,y+k,3.9,GOLD,1.5)
	p(GOLD,[25,6,91,23,95,30,89,34,24,16],2.2)
	p(GOLD,[9,67,71,84,71,93,6,76],2.2)
	l([29,9,87,24],IVORY,1.5)
	l([13,70,57,82],IVORY,1.5)
	p(COPPER,[8,72,70,88,70,92,8,76])
	jewel(58,19,7,violet,SEA)
	jewel(38,79,7,violet,SEA)
	glint(68,34,7)

func king():
	# Les pièces soutiennent la couronne et l’os poli.
	for i in 3:
		var x := [20,72,51][i] as int
		for k in range([3,5,2][i]):
			var y := 85-k*5+(3 if i==2 else 0)
			oval(x,y,16,5,COPPER,1.6)
			oval(x,y-3,16,4,GOLD,1.5)
			l([x-12,y-2,x-12,y+1],IVORY,1.2)
	p(IVORY,[18,45,23,29,64,25,78,46,73,65,63,69,57,82,35,76,31,67,19,62],2.5)
	p(Color("c58754"),[53,39,76,44,72,63,60,65,56,77,52,74,56,64,61,59,52,58,57,49])
	p(BLACK,[25,48,41,53,38,60,29,60,25,57])
	p(BLACK,[48,54,69,53,64,63,53,62])
	circ(33,55,2.3,GOLD)
	circ(57,57,2.3,GOLD)
	p(BLACK,[38,67,44,59,46,67,42,65])
	for i in 4: l([36+i*5,70+i,37+i*5,76+i])
	p(GOLD,[17,40,9,14,29,27,32,6,48,25,63,8,67,29,88,19,74,49],2.2)
	p(COPPER,[19,36,13,20,32,34,33,14,48,35,61,17,63,37,83,24,73,44])
	p(RUST,[18,34,76,41,74,48,20,42],1.7)
	l([22,36,71,43],GOLD,2)
	jewel(47,36,13,TEAL,SEA)
	for i in [[14,78],[77,77]]:
		circ(i[0],i[1],10,GOLD,2)
		circ(i[0],i[1],7,COPPER,1.5)
		glint(i[0],i[1],6)
	glint(25,28,8)
	glint(74,41,7)

func pendulum():
	var blue := Color("548cfa")
	# Arche brisée et corde du mécanisme.
	p(SEA,[13,63,12,37,27,19,50,6,70,17,86,36,88,66,77,64,73,37,51,22,28,41,24,65],2.1)
	l([17,53,18,38,31,21,50,11,67,21,81,38,83,55],GOLD,1.8)
	for x in [18,82]:
		jewel(x,55,10,blue,SEA)
		p(GOLD,[x-6,62,x+6,62,x+7,66,x-7,66],1.4)
	draw_arc(Vector2(50,17),72,.44,2.69,46,COPPER,1.5,true)
	for i in 15:
		var v := Vector2.from_angle(.49+i*.15)
		draw_line(Vector2(50,17)+v*68,Vector2(50,17)+v*(76 if i%3==1 else 72),GOLD,1.5,true)
	p(GOLD,[44,17,54,17,67,56,54,61],2.5)
	p(IVORY,[46,17,50,22,57,45,55,47])
	circ(50,19,9,GOLD,1.7)
	jewel(50,19,6,blue,SEA)
	circ(60,63,27,GOLD,2.5)
	circ(60,63,23,COPPER,1.8)
	circ(60,63,20,SEA,1.8)
	for i in 12:
		var v := Vector2.from_angle(i*TAU/12.)
		draw_line(Vector2(60,63)+v*8,Vector2(60,63)+v*18,blue,1.5,true)
	p(GOLD,[44,46,60,56,76,46,66,63,76,80,60,70,44,80,54,63])
	glint(60,63,25,IVORY)
	jewel(60,63,11,blue,SEA)
	glint(75,44,9)
	glint(37,77,6,ICE)
