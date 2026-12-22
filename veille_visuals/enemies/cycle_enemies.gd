extends "cycle_figures.gd"

const HOUND = preload("res://veille_visuals/enemies/ombres.png")
const SAND = Color("b1825b")
const DUST = Color("33232a")
const MOSS = Color("524831")
const BLUE = Color("304149")

func paint(model: String):
	match model:
		"pit_hound": hound()
		"penitent": penitent()
		"undertaker": undertaker()
		"chain_monk": monk()
		"wax_child": child()

# Les pattes s'articulent aux genoux et aux jarrets. Le pivot distal
# se trouve aux griffes pour conserver l'appui quand l'épaule se lève.
func leg(box: Rect2, hip: Vector2, foot: Vector2, socket: Vector2, toe: Vector2, width: float, tint: Color):
	var direction := foot-hip
	var size := Vector2(width,direction.length()/(toe.y-socket.y))
	var axis := (toe-socket)*size
	at(hip,direction.angle()-axis.angle())
	a.draw_texture_rect_region(HOUND,Rect2(-socket*size,size),box,a.pigment(tint))

func hound():
	var tear := key == "rend"
	var snap := strike if key == "bite" or tear else 0.0
	if tear: snap = a.pulse(.16,.29,.43) + a.pulse(.35,.48,.63) + a.pulse(.55,.68,.94)
	var cry := wave if key == "growl" else 0.0
	var q := Vector2(-52+wind*18-snap*29+hit*20,-93+4*breathe-18*snap-9*cry+24*drop+11*wind)
	var haunch := Vector2(65+6*hit-9*snap,-90+drag*3+29*drop-7*wind)
	var skull := q+Vector2(-32-10*snap,-32+8*wind-15*cry+3*drop)
	var pitch := .09+drag*.06+wind*.26-snap*.16+hit*.32+cry*.57-.38*drop
	var front := Rect2(937,422,282,444)
	var rear := Rect2(1401,435,251,428)
	var ribcage := Rect2(28,241,860,473)
	var thigh := Rect2(921,21,304,398)
	var shade := Color("948383")
	var knee := haunch+Vector2(-32+7*wind,22-15*drop)
	# L'arrière-plan est légèrement plus sombre pour séparer les appuis.
	leg(rear,knee,Vector2(38,-3),Vector2(.4,.12),Vector2(.32,.96),47,shade)
	leg(front,q,Vector2(-88-51*snap,-3-22*snap),Vector2(.76,.13),Vector2(.32,.96),47,shade)
	at(haunch+Vector2(14,-21),-.3-.33*drag+.28*follow-.47*drop)
	a.draw_texture_rect_region(HOUND,Rect2(-8,-18,72,47),Rect2(1288,50,472,329),a.pigment(Color.WHITE))
	leg(front,q+Vector2(18,8),Vector2(-47,-3),Vector2(.76,.13),Vector2(.32,.96),49,Color.WHITE)
	at(q,(haunch-q).angle())
	a.draw_texture_rect_region(HOUND,Rect2(-50,-43,(haunch-q).length()+76,101),ribcage,a.pigment(Color.WHITE))
	leg(rear,haunch+Vector2(-1,6),Vector2(93,-3),Vector2(.4,.12),Vector2(.32,.96),55,Color.WHITE)
	at(haunch,-.21+.17*wind-.27*drop)
	a.draw_texture_rect_region(HOUND,Rect2(-34,-27,57,71),thigh,a.pigment(Color.WHITE))
	var lock := q+Vector2(-33,-2)
	var broken := lock+Vector2(23+10*drag+20*follow,45-26*drop)
	chain(lock,lock+Vector2(-4,33),broken,7)
	at(broken)
	line(K,[5,7,0,6,-1,1,5,-4,12,-2,12,2],5)
	line(STEEL,[5,7,0,6,-1,1,5,-4,12,-2,12,2],2.3)
	ring(lock,7,GOLD)
	# La commissure de la mâchoire est le pivot du museau. La mandibule
	# passe derrière la joue. Les dents restent solidaires du plan concerné.
	var hinge := Vector2(164,282)
	var top := [8,18,437,18,437,442,161,442,155,358,167,317,141,296,118,317,61,342,8,320]
	var bottom := [83,332,122,306,135,278,182,273,182,326,147,381,120,411,87,401]
	var jaw := .28-.32*snap-.18*cry+.055*breathe
	var joint := skull+((hinge-Vector2(234,232))*.273).rotated(pitch)
	for part in [bottom,top]:
		var poly := PackedVector2Array()
		var uv := PackedVector2Array()
		for v in a.points(part):
			poly.append((v-hinge)*.273)
			uv.append(v/FACES.get_size())
		at(joint,pitch+(jaw if part == bottom else 0.0))
		a.draw_colored_polygon(poly,a.pigment(Color.WHITE),uv,FACES)
	if snap > 0:
		sweep(skull+Vector2(-9,-8),2.77,3.61,82,IVORY,snap)
	if cry>0:
		sweep(skull,3.14,4.12,81+12*cry,GLOW,cry)

func penitent():
	var lash := strike if key == "punish" else 0.0
	var bend := follow if key == "scourge" else 0.0
	var body := Vector2(4+wind*14-24*bend-22*lash+21*hit,-138+4*breathe+27*bend+50*drop+9*lash)
	var hood := body+Vector2(-27,-8+9*bend+2*drag)
	var hand := body+Vector2(-22-39*lash+14*bend,43-21*wind-15*lash)
	var angle := .37+wind*1.45-1.58*lash-.72*bend
	var rear := body+Vector2(-72-17*lash-5*wind,62-9*bend+9*lash)
	var tip := hand+Vector2(0,-39).rotated(angle)
	var cloth := Color("853f35")
	# Pieds repliés et genoux au sol.
	# La droite se baisse en appui au-delà du genou, sous le fouet.
	var support := body+Vector2(-70-12*lash,23+3*lash)
	var elbow := sleeve(false,body+Vector2(-28,6),support,rear,16,DUST)
	loose(rear,elbow,.88,false,FLESH.darkened(.17),.17)
	gown(PENITENT,body+Vector2(6,-22),Vector2(10,0),140)
	mask(PENITENT,hood,118,-.07-.39*bend+.18*hit-.31*drop+.085*wind+.05*drag)
	var front := sleeve(true,body+Vector2(27,10),body+Vector2(39-32*lash,64-20*wind),hand,20,cloth,CLAY,1)
	# Les lanières se rabattent sur la poitrine au premier temps.
	var tail := tip + Vector2(-29-72*lash+61*bend+36*wind+4*drag,32-52*lash-74*wind-62*bend)
	at()
	for j in 3:
		var tx := tail.x-9*j
		var ty := tail.y-6*j
		var whip := []
		var tip_end := Vector2(tx,ty)
		var loop := tip+Vector2(-64+77*wind-10*j,-45*bend+39*wind-52*lash+4*drag)
		for segment in 11:
			var u := segment*.1
			var point := tip.lerp(loop,u).lerp(loop.lerp(tip_end,u),u)
			whip.append_array([point.x,point.y])
		line(K,whip,5)
		line(CLAY,whip,2)
		pin(tx,ty,2.4,IRON)
	if bend>0:
		shards(tail,a.u-.43,.68,RED)
	shaft(hand,angle,-39,27,8)
	hold(hand,front,true)

func undertaker():
	var blow := strike if key == "shovel" else 0.0
	var dig := strike if key == "dig" else 0.0
	var cast := strike if key == "earth" else 0.0
	var body := Vector2(8+24*hit-25*blow-14*dig+12*wind-19*cast,-192+4*breathe+27*dig+61*drop+18*blow-14*wind)
	# La lanterne monte avant la frappe et redescend après le retrait.
	var raise_lamp := smoothstep(.01,.25,a.u)*(1-smoothstep(.81,.99,a.u)) if key in ["shovel","earth"] else 0.0
	var lamp := body+Vector2(-98-8*cast-32*raise_lamp,
		64-22*cast+(7-5*raise_lamp)*sin(t-.6)-16*drop-96*raise_lamp)
	var hand := body+Vector2(-32+13*wind-42*blow-18*cast+35*drop,69-22*wind+32*dig+20*blow-31*drop-21*cast)
	var angle := .38-.69*wind-.23*dig+.86*blow+1.12*cast+.045*drag+.62*drop
	hand.y = minf(hand.y,-125*cos(angle)-18*absf(sin(angle)))
	var head := body+Vector2(-31,-7+4*drag)
	var coat := MOSS
	var grip := sleeve(false,body+Vector2(-36,4),body+Vector2(-72-25*raise_lamp,35-21*raise_lamp),lamp,24,DUST,IRON,.96)
	var lamp_angle := sin(t-.6)*.15-.43*follow+.23*wind+.12*settle
	var center := lamp+Vector2(0,45).rotated(lamp_angle)
	at(lamp,lamp_angle)
	line(K,[-11,27,-10,9,-5,-4,4,-4,11,9,12,27],5)
	line(IRON,[-11,27,-10,9,-5,-4,4,-4,11,9,12,27],2.3)
	shape(LEATHER,[-18,29,-6,16,5,16,18,29,13,32,16,62,-15,62,-13,32],3)
	shape(Color("99472a"),[-11,31,12,31,10,56,-9,56])
	line(GOLD,[-15,28,16,28],2)
	spark(center+Vector2(0,4),5.5+breathe*.84+wave*2,GLOW)
	at(lamp,lamp_angle)
	for x in [-6,6]: line(K,[x,30,x,59],2)
	hold(lamp,grip,false,FLESH.darkened(.17))
	gown(SEXTON,body+Vector2(10,-19),Vector2(14,0),163)
	mask(SEXTON,head,129,-.19*dig+.21*hit-.19*drop-.08*blow+.045*drag)
	var front := sleeve(true,body+Vector2(21,11),body+Vector2(46-28*strike,74-26*wind),hand,24,coat,CLAY,1.16)
	shaft(hand,angle,-57,43,10)
	at(hand,angle)
	line(K,[0,40,-8,55,-7,73],14)
	line(WOOD,[0,39,-8,55,-7,73],9)
	line(SAND,[-3,40,-11,55,-10,73],2)
	a.draw_texture_rect_region(TOOLS,Rect2(-31,58,47,65),Rect2(716,640,440,614),a.pigment(Color.WHITE))
	line(WOOD,[-7,58,-7,60],9)
	hold(hand,front,true)
	if cast>0 or dig>0:
		shards(hand+Vector2(-10,105).rotated(angle),a.u-.32,1.04,CLAY,9)
	if blow>0:
		sweep(hand,1.31+angle,2.94,minf(103,-hand.y-12),IVORY,blow)

func monk():
	var lash := strike if key == "whip" else 0.0
	var snare := strike if key == "strangle" else 0.0
	var body := Vector2(12-29*strike+18*hit+15*wind,-205+4*breathe+66*drop+19*follow-9*wind)
	# Le poing droit tend la chaîne haute et dégage la trajectoire du
	# bras gauche. Le retour de la chaîne basse précède le relâchement.
	var high := smoothstep(.01,.23,a.u)*(1-smoothstep(.8,.99,a.u)) if key in ["whip","bind","strangle"] else 0.0
	var far := body+Vector2(-99-10*high-2*snare,54+4*breathe-34*high)
	var rapid := sin((a.u-.35)*TAU*5)*strike if key == "whip" else 0.0
	var hand := body+Vector2(-34+27*wind-55*strike,91-31*wind+16*rapid-34*drop)
	var cloth := BLUE
	var back := sleeve(false,body+Vector2(-33,10),body+Vector2(-64-14*high,61-14*high),far,19,BLACK,IRON,.94)
	gown(MONK,body+Vector2(8,-19),Vector2(12,-1),157)
	mask(MONK,body+Vector2(-32,-4),112,-.18*follow+.15*hit+.12*wind+.035*drag)
	var far_end := far+Vector2(-31-60*high-29*snare,57-65*high-15*snare)
	chain(far,far+Vector2(-12-31*high,129-106*high-21*snare-54*drop),far_end,16)
	ring(far_end,7)
	hold(far,back,false,FLESH.darkened(.17))
	var front := sleeve(true,body+Vector2(17,11),body+Vector2(45+9*wind-51*strike,66-20*wind+26*strike),hand,21,cloth,IRON,1.05)
	var arc := hand+Vector2(-62+11*sin(t)-48*lash-57*snare,53-56*strike-42*drop+26*rapid)
	var curl := hand+Vector2(-35-62*strike,125-190*strike-105*wind-55*drop-33*rapid)
	chain(hand,curl,arc,17,STEEL)
	ring(arc,9,IRON,4)
	at(arc,lash)
	shape(IRON,[-7,5,1,9,-5,24,-11,30,-8,18],2.4)
	hold(hand,front,true)
	if snare>0:
		sweep(arc+Vector2(24,12),1.85,4.93,39,STEEL,snare)

func child():
	var shrink := wave if key == "melt" else 0.0
	var burst := wave if key == "combustion" else drop
	var body := Vector2(-3+16*hit-11*strike,-114+3*breathe+37*shrink+44*drop-8*wind)
	var head := body+Vector2(-12,-5+2*drag)
	var left := body+Vector2(43+14*burst,37-31*burst-7*shrink-22*drop)
	var right := body+Vector2(-44-19*wave,38-30*wave-13*drop)
	var honey := Color("a86735")
	var back := sleeve(false,body+Vector2(-15,5),body+Vector2(-35-4*wave,23-6*drop),right,10,RED,honey)
	loose(right,back,.69,false,WAX.darkened(.1),.22)
	gown(CHILD,body+Vector2(6,-12),Vector2(3,0),92)
	var front := sleeve(true,body+Vector2(18,5),body+Vector2(33,20),left,12,RED,honey)
	loose(left,front,.71,true,WAX,-.17)
	var pitch := .21*hit-.19*strike+.09*drag
	mask(CHILD,head,87,pitch)
	var wick := head+Vector2(-7,-68).rotated(pitch)
	if burst>0:
		shards(head+Vector2(0,8),a.u-.14,1.33,GLOW,12)
		sweep(head,2.96,6.46,45+78*burst,GOLD,burst)
	if shrink>0:
		at(Vector2.ZERO)
		for j in 4:
			dot(-38+j*14,minf(-5,-76+a.u*134+j*11),5*shrink,WAX)
	spark(wick+Vector2(0,-13),14+7*burst,GOLD)
	at(wick,sin(t*2.3)*.12-.13*hit,1+.82*burst+.36*strike+.08*sin(5*t))
	line(K,[0,3,1,-11],3)
	shape(Color("ee772a"),[-11,-8,-15,-21,-8,-18,-10,-36,0,-48,1,-35,10,-27,12,-14,7,-5,0,-3],1.8)
	shape(Color("ffe594"),[-8,-11,-7,-21,-2,-17,2,-34,7,-15,4,-7,-2,-5])
	for i in 6:
		var f := fposmod(t*.4+i*.34,1)
		dot(-17+7*i,-8-43*f,1.7*(1-f),GLOW)
