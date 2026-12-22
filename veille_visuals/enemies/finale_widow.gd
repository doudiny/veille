extends "finale_figures.gd"

const VEIL = Color("345062")
const FOLD = Color("182432")
const RIM = Color("658e94")
const PEARL = Color("b5dace")
const FIRE = Color("ff9148")
const COLD = Color("91e8f2")
const LINEN = Color("deae73")

# Dans l'appel à deux mains, la paume revient vers l'épaule avant
# de se lever. Le coude décrit un arc vers la droite, sans inversion.
var close_shoulder: Vector2
var lifting := 0.0

func elbow(root: Vector2, palm: Vector2, reach: float, bent: float) -> Vector2:
	var joint := super.elbow(root,palm,reach,bent)
	if not root.is_equal_approx(close_shoulder): return joint
	return joint.lerp(root+Vector2(51,37),smoothstep(.0,.55,lifting))

func paint(_model: String):
	var grief := wave if key == "last_grief" else 0.0
	var winter := smoothstep(.4,.77,a.u) if key == "last_grief" else float(a.phase == 2)
	var color := FIRE.lerp(COLD,winter)
	var raise := wave if key == "light" else 0.0
	var cover := wave if key == "protect" else 0.0
	var cry := wave if key in ["lament","howl"] else 0.0
	var howl := strike if key == "howl" else 0.0
	var despair := wave if key == "despair" else 0.0
	var clasp := strike if key == "embrace" else 0.0
	var loss: float = a.pulse(0,.23,.99) if key == "loss" else 0.0
	var scatter := strike if key == "ashes" else 0.0
	var reach := combo(4) if key == "hands" else 0.0
	var weep := combo(3) if key == "tears" else 0.0
	var bow := 1.0-smoothstep(.08,.51,a.u) if key == "entrance" else 0.0
	var call := wave if key == "entrance" else 0.0
	var sorrow := maxf(maxf(loss,grief),despair)
	var lunge := clasp+reach*.54+scatter*.74+.56*howl
	var sway := 3.5*drag+14*follow-7*wind
	var body := Vector2(1+5*breathe+19*hit+5*wind-30*lunge-6*sorrow,
		-204+4*drag+85*drop+16*bow+12*sorrow-5*raise+8*weep+8*lunge-4*cry)
	var head := body+Vector2(-15+1.6*drag-5*sorrow,-6+2*breathe+4*bow+4*follow)
	var pitch := -.07+.041*drag+.16*hit-.31*drop+.26*cry-.21*bow-.25*sorrow-.11*weep+.16*winter
	var dress := VEIL.lerp(Color("434664"),winter)
	var back := body+Vector2(-35,26)
	var front := body+Vector2(39,9)
	close_shoulder = front
	lifting = maxf(raise,cover)
	var far := body+Vector2(-96-29*lunge-17*cover-11*raise+10*wind-4*breathe,
		69+4*drag-63*lunge-84*raise-40*cry-32*cover-21*call+24*bow-18*drop)
	var near := body+Vector2(4-65*lunge+71*raise+34*cover+21*call-10*cry+8*wind+3*drag,
		76+3.1*breathe-50*lunge-87*raise-59*cover-13*cry-29*call+11*bow-20*drop)
	far = far.lerp(body+Vector2(-47,68),sorrow)
	near = near.lerp(body+Vector2(-6,42),sorrow)
	if despair > 0:
		far = far.lerp(head+Vector2(-53,36),despair)
		near = near.lerp(head+Vector2(7,30),despair)
	# Le voile se tend depuis la tête jusqu’aux pieds. Les visages
	# des disparus restent dans le tissu, sans mèche ni socle.
	shroud(head,sway,dress,winter)
	robe(MOURNER,body,163)
	mantle(body,dress,color,grief)
	# Les traînes suivent la pesanteur même lorsque les bras se lèvent.
	var right_elbow := elbow(back,far,64,.87)
	var left_elbow := elbow(front,near,68,.93)
	train(right_elbow,false,dress,BRASS,114,sway-11)
	train(left_elbow,true,dress,RIM,128,sway+10)
	for i in 3:
		var x := 66-i*34 if i < 2 else -57
		var point := body.lerp(Vector2(sway,0),[.57,.76,.69][i])+Vector2(x,0)
		spirit(point,1.12-i*.13,winter)
	var right := limb(false,back,far,dress,19,false,64,.87)
	maiden(head,pitch,winter,cry,color,bow)
	var left := limb(true,front,near,dress,23,false,68,.93)
	var bone := CIRE.lerp(PEARL,winter)
	var far_flex := -.58+.33*lunge-.08*raise+.4*sorrow+.61*drop
	var near_flex := -.41+.44*lunge+.62*raise+.37*sorrow+.25*cry
	loose(far,right,1.17,false,bone.darkened(.13),far_flex)
	loose(near,left,1.21,true,bone,near_flex)
	# Un brassard, puis des flammèches, bien plus petites que celles
	# des trois invocations, accrochées au seul ourlet du voile.
	var cuff := left.lerp(near,.7)
	at(cuff,(near-left).angle())
	line(LINEN,[0,-14,0,13],3)
	pin(0,0,4,RED)
	if a.ink_only: return
	if loss+grief > 0:
		var heart := body+Vector2(-13,52)
		glow(heart,56,color,sorrow)
		for i in 3:
			var f := fposmod(a.u*1.3+.31*i,1)
			var p := heart+Vector2.from_angle(-2.6+.91*i)*(1-f)*107
			flame(p,.67*sorrow,color,t+i)
	if raise+call > 0:
		for p in [far,near]: flame(p-Vector2(6,29),1.3*maxf(raise,call),FIRE,t)
	if cover > 0:
		for p in [far,near]: flare(p,48,cover,GLOW)
	if cry > 0:
		for i in 3:
			var r := 62+fposmod(a.u*168+i*33,99)+25*howl
			at(head)
			a.draw_arc(Vector2.ZERO,r,2.58,3.62,30,a.pigment(Color(color,.72*cry)),3+3*howl,true)
	if despair > 0:
		for i in 4:
			var d := head+Vector2(-47+9*i,31+77*fposmod(a.u*1.2+i*.23,1))
			at(d,.1,despair)
			shape(COLD,[0,-11,3,1,0,5,-3,1],1.9)
	if weep > 0: shards(head+Vector2(-24,4),fposmod(a.u*3,1),.74,FIRE)
	if scatter > 0: shards(far,a.u,1.42,STEEL,11)
	if reach > 0:
		for i in 4:
			var f := clampf((a.u-.14-.146*i)*4,0,1)
			if f == 0.0 or f == 1.0: continue
			phantom(far+Vector2(-137*f,-24+i*14),sin(PI*f),COLD)

func shroud(head: Vector2, sway: float, cloth: Color, winter: float):
	var h := -head.y
	a.draw_set_transform_matrix(Transform2D(Vector2.RIGHT,Vector2((-head.x+sway)/h,1),head))
	shape(FOLD,[-48,34,-42,-34,-3,-56,42,-39,66,3,80,36,69,27,88,76,
		101,h*.68,132,h*.86,112,h*.83,148,h*.96,108,h*.94,115,h,
		41,h*.95,0,h*.73,-73,h*.94,-95,h*.97,-81,h*.8,-111,h*.88,-76,h*.58,-67,55],4)
	shape(cloth,[14,-39,43,-32,67,13,56,7,76,42,78,62,96,h*.69,122,h*.83,98,h*.78,129,h*.92,
		93,h*.86,103,h*.95,72,h*.86,57,59,46,31,46,46])
	shape(K,[27,-25,51,10,50,-2,65,48,60,38,82,h*.8,63,h*.68,32,2])
	line(RIM,[23,-37,42,-31,61,5,53,1,70,40],2.6)
	line(RIM,[83,h*.62,95,h*.72,116,h*.82],2.1)
	shape(cloth,[-44,1,-48,54,-82,h*.76,-63,h*.63,-89,h*.93,-56,h*.85,-21,44])
	line(RIM,[-40,-12,-56,49,-61,56],2)
	for i in 5:
		var p := Vector2(70+14*i+sway*.66,-62+8*i)
		flame(p,(.43+.07*sin(i+t))*(1-.38*drop),FIRE.lerp(COLD,winter),t+i,.09*i)

func spirit(p: Vector2, size: float, winter: float):
	at(p,-.16,size)
	shape(RIM,[-10,-9,-4,-15,5,-13,10,-5,9,14,12,24,3,17,6,37,-2,23,-10,15,-6,13,-12,3],1.6)
	shape(PEARL,[-10,-8,-3,-14,3,-12,-2,-9,-7,-2,-8,7,-12,2])
	var eyes := FOLD.lerp(COLD,winter)
	line(eyes,[-10,-4,-8,2],3)
	line(eyes,[-3,-4,-1,1],3)
	shape(FOLD,[-6,5,-3,6,0,14,-6,10])

func mantle(body: Vector2, cloth: Color, color: Color, grief: float):
	at(body)
	shape(cloth,[-50,16,-44,-13,-16,-25,42,-12,57,7,49,17,57,37,22,24,-8,67,-37,37,-58,44],3)
	shape(FOLD,[-39,9,-19,-14,35,1,25,12,42,16,9,17,-9,56,-28,34,-42,21,-32,18])
	line(BRASS,[-43,7,-27,37,-9,53,12,34,31,5],3)
	for i in 5:
		var point := Vector2(-39+15*i,14+30*sin(i*.8))
		pin(point.x,point.y,2.9,CIRE)
	shape(GOLD,[-18,51,-10,40,1,50,-8,66],2)
	pin(-9,51,5+grief*2,color)

func maiden(p: Vector2, angle: float, winter: float, cry: float, color: Color, bow: float):
	at(p,angle)
	shape(K,[-52,-8,-36,-46,-8,-61,26,-48,44,-26,49,7,63,32,44,26,48,43,
		22,36,14,22,2,37,-21,47,-47,28,-40,13,-56,22],3.3)
	shape(VEIL,[6,-47,27,-41,40,-20,37,-19,46,7,55,24,40,18,43,34,25,23,9,-18])
	shape(RIM,[20,-43,29,-36,36,-18,30,-23,33,-5,44,13,25,-4,20,-25,11,-41])
	shape(VEIL,[-40,-32,-19,-46,-32,-19,-40,10,-49,15,-47,-7])
	# Masque au nez aigu. Des larmes de suie traversent l'ivoire.
	shape(LINEN,[-38,-19,-20,-35,6,-33,14,-19,9,2,-12,24,-23,25,-34,13,-34,5,-42,2],2)
	shape(CIRE,[-37,-20,-17,-31,1,-26,3,-14,-8,5,-7,10,-20,23,-28,17,-31,5,-40,0])
	shape(K,[-40,-11,-34,-8,-30,-4,-32,1,-31,11,-37,-3])
	shape(K,[-24,-8,-13,-14,-4,-15,-10,-9,-18,-5,-20,8,-23,-2,-28,-5])
	line(WOOD,[-28,-4,-34,2,-28,3],1.8)
	var open := maxf(winter*.5,cry)
	shape(K,[-28,10,-22,7,-15,10,-19,11+8*open,-24,12+8*open],1.1)
	line(RIM,[-13,-7,-14,4,-19,15,-20,28],2)
	if winter > 0 or cry > 0:
		var light := Color(color,maxf(winter,cry))
		line(light,[-23,-6,-16,-7,-12,-10],3)
		line(light,[-37,-7,-34,-4],2)
	# Tulle sous la couronne et lisière tirée vers la tempe.
	shape(Color(FOLD,.32),[-43,-28,9,-34,12,-6,-9,27,-31,31,-48,8])
	line(RIM,[-44,1,-29,30,-12,27,12,0],1.5)
	for i in 4: line(Color(RIM,.6),[-37+i*11,-23,-39+i*10,-3],1.4)
	shape(LINEN,[-42,-25,-53,-49,-31,-40,-22,-69,-8,-47,10,-78,16,-44,37,-56,27,-30,7,-23,-15,-30],3)
	shape(CIRE,[-41,-30,-49,-45,-33,-36,-25,-43,-21,-61,-16,-36,-6,-42,9,-70,10,-37,17,-37,33,-51,24,-33,3,-30,-20,-34])
	line(CIRE,[-38,-32,-35,-18,-35,-13],4)
	dot(-35,-14,2.5,CIRE)
	line(CIRE,[2,-37,1,-28,2,-20],5)
	dot(2,-20,2.8,CIRE)
	line(Color("fff6df"),[-26,-39,-21,-59,-20,-53],2)
	line(Color("fff6df"),[4,-49,9,-66,10,-51],2)
	line(CIRE,[10,-31,15,-23,15,-10,18,-6],5)
	line(GOLD,[-43,-25,-17,-32,9,-25,27,-30],2.9)
	pin(-18,-31,6,RED)
	for i in 4:
		var point: Vector2 = [Vector2(-53,-49),Vector2(-22,-68),Vector2(10,-77),Vector2(37,-56)][i]
		flame(p+point.rotated(angle),(.65+.12*sin(i+t))*(1-.64*bow-.56*drop),color,t+i,angle+.05*i)

func phantom(p: Vector2, size: float, hue: Color):
	at(p,.04,size)
	shape(Color(hue,.74),[32,-4,4,-10,-14,-15,-24,-8,-35,-6,-20,-4,-31,1,-16,1,-22,7,
		-9,6,-1,2,-6,10,-17,16,-3,14,9,4,28,7,22,4,46,5],2)
	line(FOLD,[-23,-6,-12,-9,-5,-7],2)
	line(FOLD,[-18,1,-9,-2,0,-2],1.7)
