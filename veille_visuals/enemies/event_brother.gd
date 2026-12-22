extends "event_figures.gd"

# Le manteau reste le même avant et après l'emprunt. Les objets de
# cire prennent forme au creux des mains pendant le retour du geste.
func paint(_model: String):
	var shift := smoothstep(.47,.94,a.u) if key == "imitate" else float(a.phase == 2)
	var make: float = a.pulse(.04,.44,.94) if key == "imitate" else 0.0
	var form: String = a.stance
	var guilt := wave if key == "testimony" else 0.0
	var steal := wave if key == "confess" else 0.0
	var purge := wave if key == "absolve" else 0.0
	var cut := strike if key in ["warrior","rogue"] else 0.0
	var block := wave if key == "defend" else 0.0
	var curse := strike if key == "judgement" else 0.0
	var cast := combo(5) if key == "mage" else 0.0
	var body := Vector2(12+22*hit-32*cut-17*curse+8*wind,-226+1.7*breathe+101*drop+17*cut+13*block+7*make)
	var head := body+Vector2(-26-8*steal,-5+3*drag+8*make+10*steal)
	var angle := .05*drag+.17*hit-.25*steal-.1*make-.24*drop+.16*purge
	var far := body+Vector2(-81-24*steal-8*cast-44*curse-5*wind,70-68*steal-41*guilt-57*curse-56*purge+3*drag)
	var near := body+Vector2(9-31*block-58*cut-29*purge-13*guilt-44*cast,100-46*block-57*cut-59*purge-32*wind-57*cast-66*drop)
	if form in ["warrior","rogue"]:
		far += shift*Vector2(9,23+19*cut)
	if form == "mage" and shift > 0:
		far += Vector2(-9,-34)*shift
		near += Vector2(0,-28)*shift
	far = far.lerp(head+Vector2(-35,10),make)
	near = near.lerp(head+Vector2(9,19),make)
	robe(CONFESSOR,body,143)
	# Capuche d'encre. Le visage et sa découpe restent dans le même repère.
	at(body)
	shape(BLACK,[-44,-11,-28,-25,-1,-29,33,-25,56,0,49,33,31,21,14,52,-17,42,-32,20,-48,21],3)
	shape(K,[-39,3,26,-19,40,-7,3,3,32,4,-19,31,-31,26])
	wax(body+Vector2(27,7),76,69)
	chain(body+Vector2(-31,13),body+Vector2(-39,127),body+Vector2(32,20),19,BRASS,2.6)
	at(body+Vector2(-19,67))
	pin(0,0,9,RED)
	line(GOLD,[-4,-3,3,-3,2,4],2)
	mask_face(head,angle,form,shift)
	# Le coude porte la main libre, les doigts montent contre la joue.
	var right := limb(false,body+Vector2(-29,13),far,Color("423745"),17,false,64,.81)
	loose(far,right,.97,false,CIRE,-.27+.71*make+.48*steal)
	var grasp := shift > .27 and form != "mage"
	var left := limb(true,body+Vector2(34,7),near,SOOT,22,grasp,69,.9)
	if shift > 0 and form == "warrior":
		var cap := body+Vector2(35,1)
		at(cap,-.11,shift)
		shape(CIRE,[-30,4,-28,-11,-11,-23,15,-20,32,-8,42,18,27,12,9,20,-11,13],3)
		line(BRASS,[-28,4,-8,5,8,12,30,6],3)
		pin(7,-6,6,RED)
		shape(Color("b49870"),[-24,0,-13,-17,14,-16,23,-9,11,-11,-7,-9,-12,-2])
		shape(Color("976646"),[-10,13,10,15,25,9,34,14,28,12,12,19])
		line(K,[21,-15,17,-5,24,1,20,7],1.6)
	if grasp:
		var turn := -.47-1.26*cut+.65*wind-.17*block+.12*drag
		if form == "warrior":
			blade(near,turn,42+79*shift,CIRE)
		else:
			hook(near,turn,shift)
		hold(near,left,true,CIRE)
		if cut: sweep(near,-3.4,-1.93,94,CIRE,cut)
	else:
		loose(near,left,1,true,CIRE,-.15+.38*make+.62*cast)
	if form == "mage" and shift > 0:
		for i in 3:
			var p := near+Vector2(53+31*cos(t+i*2.1),-7+37*sin(t+i*2.1))
			crystal(p,shift,-.2+.25*i)
		for i in 5:
			var q := clampf((a.u-.17-.124*i)*3.8,0,1) if key=="mage" else 0.0
			if q>0 and q<1:
				crystal(far+Vector2(-118*q,-8+13*sin(i*3.7)),sin(PI*q),-PI*.47)
	if curse: flare(far,52,curse,GLOW)
	if purge: flare(body+Vector2(0,55),92,purge,GLOW)
	if block: flare(body+Vector2(-41,33),77,block,CIRE)
	if steal or guilt:
		var bend := maxf(steal,guilt)
		for i in 7:
			var q := fposmod(a.u*1.24+i/7.0,1.0)
			var p := (head+Vector2(-15,6)).lerp(far-Vector2(82,0),1-q if steal else q)
			at(p+Vector2(0,18*sin(TAU*q)),q*2-1.1,bend)
			line(K,[-5,-4,5,-6,0,0,6,5,-5,6],5)
			line(GLOW,[-5,-4,5,-6,0,0,6,5,-5,6],1.8)
			line(GOLD,[0,-2,-3,9],1.5)

func mask_face(p: Vector2, r: float, form: String, shift: float):
	at(p,r)
	shape(BLACK,[-44,-17,-37,-43,-21,-57,14,-65,38,-49,42,-29,62,-18,73,13,49,8,54,31,34,21,16,33,-18,16,-37,19],3)
	shape(SOOT,[-42,-18,-33,-42,5,-62,20,-57,-5,-52,13,-47,-16,-43,-24,-22])
	shape(SOOT,[21,-52,34,-43,36,-25,57,-14,66,7,28,-24,41,4,17,-10])
	shape(K,[-48,-14,-32,-41,-10,-53,13,-45,21,-19,38,10,3,-1,-12,24,-42,18],2)
	# Masque ovoïde, creux des yeux et traces de doigts dans la cire.
	shape(Color("b69d7c"),[-39,-27,-21,-41,-4,-38,10,-25,9,-5,-8,15,-23,23,-35,20,-42,4,-44,-13],2)
	shape(CIRE,[-41,-26,-23,-40,-11,-37,-3,-21,-6,-8,-14,8,-28,22,-35,18,-41,0,-43,-14])
	shape(Color("fff5d0"),[-41,-13,-40,-26,-26,-37,-18,-34,-31,-27,-34,-13,-29,0,-34,11])
	shape(Color("ad9176"),[-30,-11,-24,-15,-13,-17,-19,-10,-27,-7])
	shape(Color("ad9176"),[-43,-11,-37,-10,-37,-6,-41,-5])
	for i in 3:
		line(Color("a08167"),[-11+2*i,-5,-13+2*i,-1],1.2)
	line(CIRE,[-39,12,-35,15,-34,29],3)
	dot(-34,30,2,CIRE)
	line(CIRE,[-5,-12,-1,-18,1,14],2)
	if shift <= 0: return
	match form:
		"rogue":
			shape(Color(RED,shift),[-53,-14,-44,-29,-29,-53,-8,-62,8,-58,28,-47,39,-29,57,-17,65,8,42,-3,47,12,23,-6,12,-18,-8,-25,-23,-21,-36,-10],2.2*shift)
			shape(Color(Color("491b35"),shift),[-23,-49,8,-53,29,-40,18,-41,39,-20,56,-9,29,-18,33,-8,14,-22,4,-39])
			shape(Color(Color("d27660"),shift),[-49,-20,-31,-47,-24,-50,-11,-51,-27,-44,-33,-34,-32,-42])
			line(Color(GOLD,shift),[-48,-15,-35,-17,-10,-30,12,-24,26,-9],1.9)
			line(Color(K,shift),[-43,-7,-38,-7,-32,-3,-28,-9,-10,-16],5)
		"mage":
			for path in [[-27,-37,-23,-24,-29,-18,-24,-9,-31,4],[-5,-22,-17,-14,-9,-7,-17,8]]:
				line(Color(K,shift),path,4)
				line(Color(SEA,shift),path,2.1)
		"warrior":
			shape(Color(BRASS,shift),[-46,-19,-30,-38,-25,-53,-9,-47,4,-50,20,-40,27,-21,19,-19,21,2,5,12,2,-14,-10,-19,-29,-14,-38,-5],2*shift)
			shape(Color(WAX,shift),[-44,-20,-30,-35,-25,-50,-21,-35,0,-44,22,-32,-5,-34,-27,-23])
			shape(Color(LEATHER,shift),[-4,-30,14,-31,20,-25,10,-23,7,4,5,-16])
			line(Color(GLOW,shift),[-41,-17,-29,-22,-12,-25,13,-19],2.4)
			line(Color(K,shift),[-22,-33,-18,-27,-16,-34,-21,-40,-22,-33],1.6)
			line(Color(K,shift),[-27,-7,-18,-11,-9,-16],4)
			line(Color(BRASS,shift),[-14,-6,-25,14,-19,10],4)

func hook(p: Vector2, r: float, size: float):
	shaft(p,r,-15,23,7)
	at(p,r,size)
	shape(CIRE,[-9,-14,-18,-39,-14,-65,-4,-79,12,-90,33,-93,11,-77,4,-63,5,-37,9,-17],2.6)
	line(BRASS,[-10,-24,-11,-46,-6,-62,6,-77],3)
	shape(GOLD,[-21,-23,-3,-18,20,-25,15,-12,0,-10,-14,-14],2)

func crystal(p: Vector2, size: float, r: float):
	glow(p,24,SEA,.61*size)
	at(p,r,size)
	shape(SEA,[0,-19,7,1,0,13,-7,2],1.7)
	shape(OXIDE,[0,-14,6,1,0,12,-1,2])
	line(IVORY,[-1,-12,-5,1,0,8],1.3)
