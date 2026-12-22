extends "choir_figures.gd"

# Dessin local au sol. Le point de prise reste solidaire de l'objet.
# Coude calculé par intersection des deux segments de longueur comparable.
const CIRE = Color("efe0bb")
const SOOT = Color("554956")
const BRASS = Color("ad784a")
const OXIDE = Color("527571")
const MAIL = Color("617381")

func elbow(root: Vector2, palm: Vector2, reach: float, bent: float) -> Vector2:
	var axis := palm - root
	var h := sqrt(maxf(49,reach * reach - .25 * axis.length_squared()))
	return root + axis * .48 + axis.normalized().rotated(-PI/2) * h * bent

# L'avant-bras et le poignet partagent la même direction. Le revers
# recouvre la base de la main. Superposer l'arme puis la prise gravée.
func limb(near: bool, root: Vector2, contact: Vector2, col: Color, size: float,
		grasp := true, reach := 66.0, bent := .8, plate := false) -> Vector2:
	var joint := elbow(root,contact,reach,bent)
	var wrist := contact + contact.direction_to(joint)*16 if grasp else contact
	a.arm_drawn.emit(near,root,joint,wrist)
	var tone := col if near else col.darkened(.25)
	var shade := tone.darkened(.46)
	var gleam := tone.lightened(.46)
	for part in [[root,joint,size],[joint,wrist,size*.77]]:
		var start: Vector2 = part[0]
		var delta: Vector2 = part[1]-start
		var l := delta.length()
		var w: float = part[2]
		at(start,delta.angle())
		dot(0,0,w*.82,K)
		shape(shade,[-.4*w,-.68*w,l*.1,-w,l*.74,-.83*w,l+2,-.62*w,l+4,.5*w,l*.72,.91*w,l*.36,w,-4,.64*w],3)
		shape(tone,[-3,-.56*w,l*.23,-w,l*.82,-.71*w,l*.24,-.45*w,l*.62,-.21*w,l*.21,-.23*w,2,w*.2])
		shape(K,[0,w*.4,l*.39,-w*.08,l*.23,w*.28,l*.9,-.43*w,l*.54,.35*w,l,.38*w,l,.58*w,l*.55,.81*w,l*.42,.65*w,l*.21,.91*w])
		line(gleam,[0,-w*.68,.22*l,-w*.92,.47*l,-w*.84],1.8)
		for i in 3:
			var x := l*(.22+.07*i)
			line(shade,[x,-w*.77,x-w*.28,-w*.48],1)
		if plate:
			for i in 3:
				var x := l*(.21+i*.27)
				line(K,[x,-w*.92,x+3,0,x-3,w*.85],2.4)
				line(STEEL,[x+2,-w*.76,x+4,-2],1.5)
				pin(x+1,-.45*w,1.7)
	at(wrist,(joint-wrist).angle())
	var c := size*.6
	shape(BRASS,[-1,-c,8,-c-1,8,c+1,-1,c],2)
	line(GLOW,[1,-c+1,1,2],1.6)
	pin(4,0,2)
	return wrist if grasp else joint

func wax(p: Vector2, width: float, height: float, dye := CIRE, angle := 0.0):
	a.draw_set_transform(p,angle,Vector2(width/72,height/46))
	shape(dye,[-36,1,-20,-7,-12,-5,7,-11,29,-8,36,1,29,8,25,23,22,25,20,16,
		18,10,12,15,9,31,10,39,7,46,3,43,3,21,-1,18,-6,11,-11,17,-16,14,-17,7,
		-21,6,-24,22,-28,27,-31,23,-30,11],2)
	line(dye.darkened(.3),[-17,-2,-11,6,-5,4,2,9,7,30],2)
	line(Color("fffae3"),[-28,14,-25,2,-15,0],2.5)
	line(Color("fffae3"),[13,-3,23,-4,27,-1],2.5)

func glow(p: Vector2, rad: float, col: Color, strength: float):
	if strength <= 0: return
	at(p)
	for n in 8:
		dot(0,0,rad*(1-.105*n),Color(col,strength*.071))

# Prise sur une hampe oblique. Le carpe suit l'avant-bras, les phalanges
# encerclent le bois. La droite présente sa paume, la gauche son dos.
func pole(p: Vector2, wrist: Vector2, near: bool, turn: float):
	a.hand_drawn.emit(near,wrist,p)
	var steel := Color("98a7ad") if near else Color("849393")
	var lead := Color("424555")
	var axis := wrist-p
	at(p,axis.angle())
	shape(lead,[-3,-7,5,-10,18,-7,19,6,8,10,-5,7],2)
	line(steel,[3,-6,14,-5,18,-4],3)
	at(p,turn)
	var s := 1 if near else -1
	shape(lead,[-8,-10,3,-12,9,-7,10,8,5,12,-4,13,-10,10],2)
	if near:
		shape(steel,[-8,-11,4,-10,10,-5,9,7,3,11,-8,10],1.6)
		shape(steel,[-8,-5,-11,-10,-9,-14,-3,-16,2,-15,8,-10,8,-6,-4,-10],2)
		line(STEEL,[-9,-12,-4,-14,0,-13],1.6)
		pin(4,1,2.5,BRASS)
	else:
		shape(steel,[-2,-9,9,-11,12,-6,10,9,6,11,-3,8],2)
	for i in 4:
		var y := s*(-8.4+5.7*i)
		var x := -12+absf(1.5-i)*1.3
		var w := 8 if near else 14
		shape(steel,[x,y-1,x+2,y-3,x+w,y-3,x+w+1,y+1,x+w-1,y+2,x+1,y+2],1.6)
		line(STEEL,[x+2,y-1,x+5,y-1.4],1.1)
		if not near: line(lead,[x+7,y-2,x+8,y+2],1)
	if not near:
		shape(steel,[9,-7,14,-5,13,3,6,11,-3,14,-9,11,-10,7,-5,5,-3,7,1,7],2)
		line(STEEL,[10,-3,5,6,-2,10,-6,8],1.5)
