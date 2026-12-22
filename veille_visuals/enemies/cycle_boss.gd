extends "cycle_figures.gd"

const BRASS = Color("b5763c")
const OXIDE = Color("635247")
const SHADE = Color("513331")
const LIT = Color("ffcf78")
const COLD = Color("87ede9")
const COPE = Color("702539")

func paint(_model: String):
	var blow := strike if key == "clapper" else 0.0
	var hush := wave if key == "silence" else 0.0
	var brace := wave if key in ["swing","swing_ii"] else 0.0
	var toll := wave if key in ["first_bell","second_bell","last_bell","volley"] else 0.0
	# Le bronze part de l’épaule basse. Le masque se redresse avant
	# l'oscillation du joug et la dernière résonance.
	var bow := 1.0-smoothstep(.14,.56,a.u) if key == "entrance" else 0.0
	if key == "entrance":
		brace = bow
		toll = a.pulse(.36,.56,.99)
	var crack := float(a.phase==2)
	if key == "cracked": crack = smoothstep(.14,.63,a.u)
	var ring_out := sin((a.u-.24)*TAU*5.2)*toll if key=="volley" else 0.0
	var breast := Vector2(-2-23*blow+18*hit+9*wind,-207+4*breathe+13*hush+24*blow+16*toll+89*drop+12*brace)
	breast += Vector2(-14,24)*bow
	var head := breast+Vector2(-35,-2+6*follow-3*toll+2*drag)
	var grip := breast+Vector2(-45+4*wind-28*blow,108-2*wind-7*toll-30*drop+14*brace+12*hush)
	var angle := -.761+.12*wind-.87*blow-.1*toll-.41*brace+.034*drag-.31*hush-.36*drop
	var far := grip+Vector2(0,-42).rotated(angle)
	var near := grip+Vector2(0,21).rotated(angle)
	var swing := (.01+.054*drag+.27*follow+.17*toll*sin(a.u*TAU*2)-.08*wind+.05*ring_out)*(1-hush)
	var hinge := breast+Vector2(65,-43)
	# Joug horizontal porté par les épaules. L'anse de la cloche pivote
	# derrière l'épaule gauche, le masque reste entièrement dégagé.
	bell(hinge,swing,crack)
	gown(RINGER,breast+Vector2(13,-24),Vector2(17,0),225)
	at(breast)
	shape(WOOD,[-74,-27,-62,-38,91,-51,98,-28,-58,-9],4)
	line(CLAY,[-62,-32,85,-45],3)
	for i in 6: line(GOLD,[48+i*5,-45,52+i*5,-26],3.4)
	var back_joint := sleeve(false,breast+Vector2(-29,9),breast+Vector2(-78-20*blow,32-4*wind+7*drop),far,27,SHADE,BRASS,1.26)
	chain(breast+Vector2(28,28),breast+Vector2(72+16*drag+24*follow,136-27*drop),breast+Vector2(-12,148-drop*47),15,BRASS,4.2)
	var pitch := -.06+.16*hit-.17*blow+.12*toll-.31*drop+.033*drag-.28*hush
	pitch -= .34*bow
	mask(RINGER,head,119,pitch)
	if crack>0:
		at(head,pitch)
		fracture([6,-88,1,-68,8,-58,-8,-37,-2,-28,-19,-8],crack)
	var elbow := breast+Vector2(49-36*blow,83-13*wind-13*toll-22*drop)
	var front_joint := sleeve(true,breast+Vector2(32,7),elbow,near,32,COPE,BRASS,1.34)
	hammer(grip,angle,crack)
	hold(far,back_joint,false,OXIDE.lightened(.15))
	hold(near,front_joint,true,BRASS)
	if blow>0:
		sweep(grip,-2.1+angle,-1.87,147,GLOW,blow)
	if key=="cracked":
		shards(hinge+Vector2(18,34),a.u-.21,.74,COLD)
	if toll > 0:
		at(hinge)
		for i in 3:
			var r := 81+fposmod(a.u*131+i*20,62)+10*ring_out
			var shade := Color(COLD if crack>0 else LIT,toll*.72)
			a.draw_arc(Vector2(0,67),r,2.48,3.58,24,a.pigment(shade),3,true)

func bell(p: Vector2, angle: float, crack: float):
	at(p,angle)
	a.draw_texture_rect_region(TOOLS,Rect2(-68,-15,136,158),Rect2(50,12,540,606),a.pigment(Color.WHITE))
	if crack>0:
		fracture([8,17,21,32,13,48,30,68,22,83,42,108,39,126],crack)
		fracture([32,66,17,65,10,83,1,80],crack)
		fracture([-5,130,4,110,-5,94,8,76],crack)

func fracture(path: Array, power: float):
	line(Color(COLD,.18*power),path,10)
	line(Color(COLD,power),path,3.6)
	line(Color("e4ffff",power),path,1.3)

func hammer(p: Vector2, angle: float, crack: float):
	shaft(p,angle,-88,58,14,BRASS)
	at(p,angle)
	for i in 3: line(SHADE,[-8,35+i*7,8,35+i*7],3)
	a.draw_texture_rect_region(TOOLS,Rect2(-34,-141,68,76),Rect2(685,58,508,557),a.pigment(Color.WHITE))
	if crack>0: fracture([3,-134,-6,-122,5,-115,-4,-97,4,-73],crack)
