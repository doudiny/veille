extends RefCounted

# Les mains restent solidaires du bras. Le point de contact est fixé à
# l’outil, le poignet est fourni par le dessin de la manche.
const K = Color("0e0b0f")
const BLACK = Color("29212e")
const IRON = Color("706565")
const STEEL = Color("c0c4b9")
const IVORY = Color("f4ddb3")
const CLAY = Color("a16b4d")
const GOLD = Color("d59346")
const GLOW = Color("ffcf72")
const WOOD = Color("754436")
const LEATHER = Color("4b2d2a")
const FLESH = Color("c1aa9d")
const WAX = Color("edce91")
const RED = Color("833247")

var a

func at(p := Vector2.ZERO, angle := 0.0, size := 1.0):
	a.draw_set_transform(p, angle, Vector2.ONE * size)

func shape(col: Color, path: Array, rim := 0.0):
	a.fill(col, path, rim)

func line(col: Color, path: Array, width := 2.0):
	a.line(col, path, width)

func dot(x: float, y: float, r: float, col: Color):
	a.disc(x, y, r, col)

func pin(x: float, y: float, size := 2.8, tint := GOLD):
	dot(x,y,size+1,K)
	dot(x,y,size,tint)
	dot(x-size*.22,y-size*.35,size*.44,IVORY)

# Dans le repère de la prise, l'axe vers le poignet est horizontal.
# Le manche peut donc basculer indépendamment dans la paume.
func hold(p: Vector2, joint: Vector2, near: bool, skin := FLESH):
	var axis := joint-p
	var size := axis.length()/16.0
	# Pour un poignet à droite, l’index est en haut sur les deux faces.
	a.draw_set_transform(p,axis.angle(),Vector2(size,size if near else -size))
	a.hand_drawn.emit(near,joint,p)
	var light := skin.lightened(.27)
	var shade := skin.darkened(.38)
	# La peau entre sous le revers, qui reste aligné sur l'avant-bras.
	shape(shade,[1,-10,11,-7,19,-6,19,6,11,6,4,11,-6,11,-9,4,-9,-8],1.95)
	shape(skin,[4,-8,12,-5,18,-5,18,3,10,3,5,6])
	if near:
		# Main gauche vue de dos. Quatre bosses des métacarpiens,
		# le pouce passe loin de nous, derrière le fût.
		shape(shade,[-10,-7,-12,-11,-9,-15,-4,-16,1,-14,5,-8],1.65)
		line(light,[-10,-11,-8,-14,-4,-14],1.25)
		shape(skin,[-10,-9,-6,-12,3,-11,13,-6,15,4,5,10,-4,12,-9,10],1.2)
		shape(shade,[-6,10,3,6,12,2,13,5,4,10,-2,11])
		for i in 4:
			var y := -8.7+i*5.8
			var x: float = [-10.5,-12.1,-11.8,-9.6][i]
			shape(skin,[x,y+1,x+.1,y-1.4,x+2.5,y-3.0,x+7,y-2.5,x+10,y-.8,x+10,y+.8,
				x+6,y+2.5,x+1.3,y+2.2],1.12)
			line(light,[x+1.2,y-.4,x+3,y-2,x+6,y-1.6],1.45)
			line(shade,[x+6,y+1.8,x+10,y+.8,8,y*.51],1)
		line(light,[1,-7,9,-5],1.2)
		line(shade,[11,2,17,1],1.4)
	else:
		# Main droite, côté paume. Les doigts se replient vers la
		# paume visible. Le pouce recouvre l’index par le haut.
		shape(skin,[-7,-11,3,-10,7,-6,13,-5,12,4,6,10,-4,10,-9,5],1.5)
		shape(shade,[-2,-10,4,-7,8,-5,7,4,0,8,-6,6])
		for i in 4:
			var y := 8.9-i*5.9
			var x: float = [3.5,4.6,3.2,1.0][i]
			var edge := -11.5 if i != 3 else -9.8
			shape(skin,[edge,y-1,edge+2,y-3.1,x-1,y-2.6,x+1.6,y-.9,x+1,y+1.6,
				x-1,y+2.5,edge+2,y+2.6,edge,y+1],1.15)
			line(light,[edge+2,y-1.5,x-2,y-1.1],1.25)
			line(shade,[x-3.3,y-1,x-3.5,y+1.3],1.05)
		shape(skin,[13,3,10,8,5,14,1,16,-5,15,-8,12,-6,9,-4,9,0,11,4,8,6,2,10,0],1.65)
		line(light,[-6,11,-4,10,0,12,3,9,7,3],1.5)
		line(shade,[2,13,6,10,9,6],1.4)

# La main ouverte prolonge le dernier segment du bras. Les phalanges de
# l'index et du majeur sont plus longues que celles de l'auriculaire.
func loose(joint: Vector2, elbow: Vector2, size: float, near: bool, skin: Color, flex := 0.0):
	var axis := (joint-elbow).normalized().rotated(flex)
	at(joint,axis.angle()-PI/2,size)
	a.hand_drawn.emit(near,joint,joint+axis*9.5*size)
	var dark := skin.darkened(.37)
	var light := skin.lightened(.25)
	# Le pouce de la main gauche s'écarte derrière le bord de l'index.
	if near:
		shape(dark,[-5,0,-11,6,-15,14,-13,18,-10,16,-7,12,-2,8],1.65)
		line(skin,[-11,8,-13,14],1.3)
	shape(skin,[-6,-4,6,-4,7,2,10,9,8,15,-6,16,-10,11,-8,4],1.8)
	shape(dark,[1,-2,5,-3,6,3,9,9,7,13,-5,14,3,9])
	for n in 4:
		var x := -6.8+n*4.45
		var reach: float = [27,30,28,23][n] if near else [25,26,23,19][n]
		var curl := (n-1)*.61 if near else 1.2-.7*n
		var tip := x+curl+(-2.0 if near else -2.5)
		shape(skin,[x-2.2,11,x+1.7,10,x+2.35+curl,reach-7,tip+1.4,reach-1,
			tip,reach+.5,tip-1.9,reach-.6,x-1.75+curl,reach-7],1.12)
		line(dark,[x-1+curl,reach-8,x+1.8+curl,reach-9],1.2)
		line(light,[x,11,x+curl,reach-10],1.25)
		if near: line(dark,[x*.5,4,x,10],.95)
	if not near:
		# À l'arrière, l'éminence du pouce revient devant la paume.
		line(dark,[-1,8,3,9,7,7],1.2)
		shape(skin,[-6,0,-11,5,-12,11,-9,15,-6,15,-5,13,-7,10,0,6],1.6)
		line(light,[-8,4,-10,8,-10,11,-8,13],1.45)
