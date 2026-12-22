extends "cycle_figures.gd"

const HIDE = Color("6e2831")
const ASH = Color("514956")
const VIOLET = Color("583649")

func paint(model: String):
	if model == "executioner": executioner()
	else: prior()

func executioner():
	var attack := strike if key == "execute" else 0.0
	var condemn := wave if key == "sentence" else 0.0
	var grind := wave if key == "sharpen" else 0.0
	var stagger := wave if key == "stagger" else -wave*.19 if key == "recover" else 0.0
	var body := Vector2(-4+hit*26-34*attack+18*wind,-198+4*breathe+29*attack+60*stagger+88*drop-9*wind)
	var head := body+Vector2(-43,-7+6*follow+9*hit+2*drag)
	var hand := Vector2(9-19*wind-99*attack+hit*8-24*drop-21*stagger,0)
	# Le fer traîne, puis le poignet remonte le manche avant la taille.
	var angle := -.74-.06*wind+1.94*attack+.63*grind-.045*settle-.88*drop-.84*stagger
	var floor_height := 0.0
	for corner in [Vector2(-75,94),Vector2(-41,141),Vector2(-68,118),Vector2(9,117)]:
		floor_height = maxf(floor_height,corner.rotated(angle).y)
	hand.y = minf(-4-floor_height,-97-61*wind-56*grind-44*attack+4*drag+15*drop+22*stagger)
	# Le bras libre se lève avant le passage de la lame et ne retombe
	# qu'une fois le tranchant dégagé.
	var lift := smoothstep(.08,.28,a.u)*(1-smoothstep(.72,.94,a.u)) if key=="execute" else 0.0
	var far := body+Vector2(-81-18*condemn-42*lift,90-47*condemn-22*grind-32*drop-98*lift-30*attack)
	var elbow_far := body+Vector2(-64-28*lift,53-23*condemn-21*lift)
	var back := sleeve(false,body+Vector2(-41,4),elbow_far,far,26,HIDE)
	loose(far,back,1.16,false,Color("b57c58"),.1)
	gown(HANGMAN,body+Vector2(9,-23),Vector2(8,0),185)
	mask(HANGMAN,head,121,.22*hit-.24*stagger-.34*drop+.15*wind-.1*follow+.045*drag)
	# Condamnations clouées au sommet et libres au bas du manteau.
	parchment(body+Vector2(56,-12),-.6+.18*follow-.13*drag,.98)
	parchment(body+Vector2(74,18),-.43+.14*follow-.1*drag,1.06)
	parchment(body+Vector2(83,55),-.15+.16*follow-.07*drag,.91)
	var elbow := body+Vector2(67-36*attack+6*wind,53+18*follow-15*drop)
	var front := sleeve(true,body+Vector2(31,5),elbow,hand,32,HIDE,WOOD,1.38)
	axe(hand,angle)
	hold(hand,front,true,Color("a26a4b"))
	if attack>0:
		sweep(hand,1.31+angle,2.84,minf(123,-hand.y-13),STEEL,attack)
	if grind>0:
		shards(hand+Vector2(-67,109).rotated(angle),a.u-.21,.54,GLOW)
	if condemn>0:
		spark(far+Vector2(-19,19),9*condemn,GLOW)

func axe(p: Vector2, angle: float):
	shaft(p,angle,-39,113,13)
	at(p,angle)
	for i in 4: line(CLAY,[-6,-35+6*i,6,-31+6*i],2.4)
	# Le tranchant précède la rotation. Le bois demeure dans la douille.
	a.draw_set_transform(p,angle,Vector2(-1,1))
	a.draw_texture_rect_region(TOOLS,Rect2(-10,46,86,96),Rect2(47,646,548,605),a.pigment(Color.WHITE))

func prior():
	var pray := wave if key in ["prayer","meditate"] else 0.0
	var curse := strike if key in ["weak_vow","punish"] else 0.0
	var silence := wave if key == "silence" else 0.0
	var lift := -19.0-6*breathe-13*pray-12*silence+15*drop
	var body := Vector2(-7-21*curse+22*hit+5*drag,-192+lift+50*drop)
	var hood := body+Vector2(-29,-3-5*pray+3*drag)
	var turn := t*.65 + TAU*smoothstep(0,1,a.u) if key in ["punish","meditate"] else t*.65
	var right := body+Vector2(75+5*drag,111+5*breathe+8*pray)
	var left := right+Vector2(26,-8)
	var radius := 97+17*wave
	at(hood+Vector2(1,-26),t*.16)
	a.draw_arc(Vector2.ZERO,62,0,TAU,56,a.pigment(GOLD),2.6,true)
	a.draw_arc(Vector2.ZERO,67,0,TAU,56,a.pigment(CLAY),1.5,true)
	for i in 12:
		var outer := Vector2.from_angle(i*PI/6)
		line(GLOW,[outer.x*64,outer.y*64,outer.x*72,outer.y*72],1.5)
	papers(body,turn,radius,false)
	# Les deux bras convergent derrière la taille. Le bras droit est
	# entièrement occulté à l'épaule. Les fers dépassent du manteau.
	var back := sleeve(false,body+Vector2(2,13),body+Vector2(66,59),right,17,ASH,IRON)
	loose(right,back,.97,false,FLESH.darkened(.19),.31)
	gown(PRIOR,body+Vector2(8,-18),Vector2(-2+11*drag,lift),118)
	var front := sleeve(true,body+Vector2(23,8),body+Vector2(90,55),left,21,VIOLET,IRON)
	loose(left,front,1.0,true,FLESH,.07)
	var from := left+left.direction_to(front)*6
	var to := right+right.direction_to(back)*5
	chain(from,from+Vector2(-15,-12),to,4,IRON,3)
	mask(PRIOR,hood,99,-.11+.22*pray-.26*curse-.22*drop+.043*drag)
	papers(body,turn,radius,true)

func papers(body: Vector2, turn: float, radius: float, front: bool):
	for i in 5:
		var theta := turn+i*TAU/5
		if (sin(theta)>0) != front: continue
		var point := body+Vector2(cos(theta)*radius,35+20*sin(theta)+6*cos(theta))
		var lift := 0.0
		match key:
			"punish":
				lift = a.pulse(.1+.13*i,.28+.13*i,.48+.13*i)
				point += Vector2(-64,-15)*lift
			"prayer":
				point.y -= 35*wave
			"silence":
				point.x -= 41*wave
				lift = wave
			"weak_vow":
				point.y += 38*wave
				lift = wave
		parchment(point,.21+.4*sin(theta)+lift*.25,.83 if front else .63)
		if lift > 0:
			spark(point+Vector2(2,15),6.8*lift,GOLD)
