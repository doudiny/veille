extends "cycle_figures.gd"

# Les dix portraits et le combat emploient les mêmes planches originales.
# Conserver des marges étroites autour des plumes sans couper leur pointe.
const HOODS = preload("choeur_visages.png")
const ROBES = preload("choeur_habits.png")
enum { MOURNER, COPYIST, KNIGHT, CANTOR, CONFESSOR, SAINT, MATRON, DEVOURER, SCRIBE, ERASER }
const HOOD = [
	Rect2(27,16,353,380), Rect2(411,14,372,387), Rect2(809,0,375,398),
	Rect2(1220,0,354,399), Rect2(1620,1,356,398),
	Rect2(12,397,370,396), Rect2(405,407,378,386), Rect2(811,402,366,391),
	Rect2(1213,403,365,390), Rect2(1610,406,363,387)
]
const ROBE = [
	Rect2(24,12,281,491), Rect2(324,10,280,496), Rect2(622,8,282,498),
	Rect2(921,6,293,499), Rect2(1228,8,294,497),
	Rect2(14,516,296,499), Rect2(320,516,285,501), Rect2(611,516,300,498),
	Rect2(922,516,302,500), Rect2(1228,516,292,501)
]
const DYES = ["59808a","cc904d","8495bd","cb98ce","b9afa6","fff1cf","ed9983","6a6ba2","85965e","da8882"]
const SKINS = ["e5d8c5","cca47f","9ea8bb","b79572","997d66","e5d4b3","ad8062","9390b8","cba57e","b57d66"]
const SEA = Color("8ce0db")
const VENOM = Color("aeabe5")
const BLOOD = Color("ed6443")

func hood(n: int, base: Vector2, width: float, angle: float, pivot := Vector2(.52,.78)):
	var tile: Rect2 = HOOD[n]
	var size := tile.size*(width/tile.size.x)
	at(base,angle)
	a.draw_texture_rect_region(HOODS,Rect2(-pivot*size,size),tile,a.pigment(Color.WHITE),false,true)

# Le col se déplace avec les épaules. Le bas garde son appui ou flotte
# à la hauteur prévue pour les silhouettes suspendues.
func robe(n: int, shoulder: Vector2, width: float, foot := Vector2.ZERO):
	var neck := shoulder+Vector2(4,-23)
	var h := maxf(1,foot.y-neck.y)
	var drape := Vector2((foot.x-neck.x)/h,1)
	a.draw_set_transform_matrix(Transform2D(Vector2.RIGHT,drape,neck))
	a.draw_texture_rect_region(ROBES,Rect2(-width*.5,0,width,h),ROBE[n],a.pigment(Color.WHITE),false,true)

# La main et le revers partagent l'axe de l'avant-bras et le point du poignet.
# Dessiner l'accessoire avant finish_grip pour le faire passer dans le poing.
func arm(n: int, near: bool, shoulder: Vector2, bend: Vector2, hand: Vector2,
		width: float, grip := 0.0, flex := 0.0) -> Vector2:
	var dye := Color(DYES[n])
	var cuff := GOLD if n in [KNIGHT,CANTOR,SAINT,SCRIBE] else IRON if n in [MOURNER,DEVOURER] else WOOD
	var joint := sleeve(near,shoulder,bend,hand,width,dye,cuff,grip,dye)
	if grip == 0:
		loose(hand,joint,width/21.0,near,Color(SKINS[n]),flex)
	return joint

func finish_grip(n: int, near: bool, hand: Vector2, joint: Vector2):
	hold(hand,joint,near,Color(SKINS[n]))

func flare(p: Vector2, rad: float, amount: float, tint: Color):
	if amount <= 0: return
	at(p)
	var r := rad*(1.16-.16*amount)
	for i in 4:
		dot(0,0,r*(.54+.16*i),Color(tint,amount*.09))
	for i in 8:
		var ray := Vector2.from_angle(i*PI/4)
		var d := ray*r
		line(Color(tint,.86*amount),[d.x*.76,d.y*.76,d.x,d.y],2)
	a.draw_circle(Vector2.ZERO,r*.81,a.pigment(Color(tint,.72*amount)),false,1.6,true)

func nimbus(p: Vector2, rad: float, angle: float):
	at(p,angle)
	for r in [rad-4,rad]:
		a.draw_arc(Vector2.ZERO,r,-2.9,2.7,48,a.pigment(GOLD),1.8,true)
	for i in 11:
		var ray := Vector2.from_angle(i*PI/6-2.7)
		var pivot := p+ray.rotated(angle)*rad
		at(pivot,ray.angle()+angle)
		shape(GLOW,[-3,0,0,-2,13 if i%3==0 else 6,0,0,2],1)

# Poignée, garde et arête sont dans le même repère. L'extrémité de
# l'épée est (0,-length) avant rotation autour du point de prise.
func blade(p: Vector2, angle: float, length: float, tint := STEEL):
	shaft(p,angle,-27,33,8,LEATHER)
	at(p,angle)
	for i in 5:
		line(CLAY,[-4,18+i*3,4,15+i*3],1.2)
	pin(0,34,6)
	shape(tint,[-9,-23,-10,16-length,0,-length,10,16-length,9,-23],2.7)
	shape(tint.darkened(.43),[0,-24,0,5-length,9,17-length,8,-24])
	line(IVORY,[-8,-26,-8,16-length,0,2-length],1.65)
	line(K,[-3,-32,0,-39,3,-32],1.8)
	shape(GOLD,[-29,-32,-22,-29,-8,-28,0,-36,8,-28,22,-29,29,-32,24,-22,9,-21,0,-16,-9,-21,-24,-22],2.5)
	pin(0,-25,5,RED)

func feather(p: Vector2, angle: float, tint: Color):
	shaft(p,angle,-59,28,5,GOLD)
	at(p,angle)
	shape(IVORY,[-5,22,4,22,0,50,-2,40],1.7)
	shape(tint,[-3,-26,-13,-37,-18,-56,-9,-54,-20,-63,-19,-84,-9,-78,
		-18,-90,-13,-107,0,-127,9,-99,13,-81,6,-72,15,-76,13,-52,9,-38],2.3)
	line(tint.darkened(.45),[-1,-95,-3,-69,-1,-26],2)
	for i in 4:
		var y := -40-i*12
		line(tint.darkened(.53),[0,y,8,y-10],1.4)
	line(GLOW,[0,-26,-1,-95],1.5)
	pin(0,-28,4)

func page(p: Vector2, angle: float, scale_factor: float, tint := RED):
	at(p,angle,scale_factor)
	shape(Color("b98f68"),[-55,-23,-20,-31,-10,-27,0,-19,11,-28,48,-27,55,-23,54,27,10,26,0,31,-13,24,-56,29],2)
	for side in [-1,1]:
		a.draw_set_transform(p,angle,Vector2(side,1)*scale_factor)
		shape(IVORY,[0,-19,10,-31,48,-36,46,18,10,22,0,28],1.7)
		for row in 6:
			line(LEATHER,[10,-20+6*row,39-3*(row%3),-24+6*row],1.7)
		line(GOLD,[2,-18,3,20],1.4)
	at(p,angle,scale_factor)
	dot(32,6,9,tint)
	pin(32,6,4)

func pages(p: Vector2, amount: float, tint: Color):
	if amount <= 0: return
	for i in 5:
		var ray := Vector2.from_angle(i*TAU/5+.46)
		var pos := p+ray*amount*(71+i*13)
		at(pos,i*1.97+amount*PI)
		var size := .6+amount*.4
		var col := Color(IVORY,amount)
		shape(col,[-6*size,-11,7,-8,8,9,2,6,-5,10])
		line(Color(tint,amount),[-3,-5,4,-3,-4,0,4,3],1.5)

# Traversée de plusieurs impacts distincts, avec relâchement entre les coups.
func combo(count: int) -> float:
	var value := 0.0
	for i in count:
		var start := .17+i*.62/count
		value = maxf(value,a.pulse(start,start+.28/count,start+.74/count))
	return value
