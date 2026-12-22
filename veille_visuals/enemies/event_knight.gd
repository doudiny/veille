extends "event_figures.gd"

# Une même lance passe de l'appui vertical à la garde à deux mains.
# Hauteur de poitrine et direction du fer suivent le redressement.
func paint(_model: String):
	var rise := smoothstep(.42,.94,a.u) if key == "extinguish" else float(a.phase == 2)
	var snuff: float = a.pulse(.02,.41,.84) if key == "extinguish" else 0.0
	var light := 1.0-smoothstep(.32,.5,a.u) if key == "extinguish" else 1-rise
	var pray := wave if key == "prayer" else 0.0
	var shelter := wave if key == "rampart" else 0.0
	var thrust := strike if key in ["despair","lance","oath"] else 0.0
	var stab := combo(3) if key == "frenzy" else 0.0
	var guard := follow if key == "oath" else shelter
	var lunge := thrust + .78*stab
	var body := Vector2(-6+18*rise-30*lunge+19*hit+13*wind,-156-48*rise+3*breathe+11*lunge+6*snuff-6*pray+90*drop)
	var face := body+Vector2(-37+15*rise,-8+3*drag+8*snuff)
	var pendant := body+Vector2(-21-8*pray+3*sin(t-.48)-7*wind,54+4*drag-16*pray-15*drop)
	var turn := -1.0*rise-.06+.025*drag-.33*guard+.16*wind-(1.27-.81*rise)*lunge+.26*drop
	var lead := body+Vector2(-90+10*rise+4*drag-20*lunge+13*wind+12*drop,28+5*drag+25*rise-22*guard-9*lunge-13*drop)
	var heel := lead+Vector2(0,81).rotated(turn)
	var near := (pendant+Vector2(13,5)).lerp(heel,rise)
	near += Vector2(7,-10)*snuff+Vector2(27,-4)*thrust*(1-rise)
	var right := limb(false,body+Vector2(-30,6),lead,MAIL,21,true,65,.78,true)
	var shoulders := body+Vector2(13,-24)
	var h := -shoulders.y
	a.draw_set_transform_matrix(Transform2D(Vector2.RIGHT,Vector2((16-shoulders.x)/h,1),shoulders))
	a.draw_texture_rect_region(ROBES,Rect2(-88,0,176,h),ROBE[KNIGHT],a.pigment(Color("c8bdb3")))
	# Genou saillant et plaques d'acier, appuis fixes au sol.
	var knee := Vector2(-64+29*rise,-56-22*rise+7*drop)
	at(knee)
	shape(BLACK,[-14,-6,35,-11,37,47+17*rise,5,54+17*rise,-22,54+17*rise,-30,51+17*rise,-22,43+17*rise,-9,37+17*rise],3)
	shape(MAIL,[-16,3,10,8,7,40+17*rise,-13,38+17*rise,-8,31,-11,16],2)
	plate(knee,-.27,1,0)
	plate(body+Vector2(-28,2),-.36,.87,.72*(1-rise))
	at(body)
	shape(Color("363645"),[-43,7,-27,-12,27,-16,53,0,43,52,11,83,-22,72,-37,54],2.5)
	shape(MAIL,[-40,2,-25,-8,25,-13,6,9,-10,18,4,28,-20,30,-33,48])
	for i in 3:
		var y := 33+i*12
		line(K,[-28,y-4,0,y+7,39,y-8],5)
		line(STEEL,[-28,y-6,0,y+5,18,y-2],1.8)
	wax(body+Vector2(-5,2),97,61-40*rise)
	elder(face,.04*drag-.29+.3*rise+.28*pray-.25*snuff-.27*lunge+.15*hit-.38*drop)
	var left := limb(true,body+Vector2(42,7),near,MAIL,26,true,74,.84,true)
	plate(body+Vector2(41,6),.32-.24*rise,1.16,1-rise)
	chain(body+Vector2(1,9),body+Vector2(-8,18-11*pray),pendant+Vector2(0,-22),7,GOLD,2)
	lantern(pendant,light,.1*drag-.35*lunge-.15*wind)
	spear(lead,turn)
	pole(lead,right,false,turn)
	if rise>.72: pole(near,left,true,turn)
	else: hold(near,left,true,Color("9ca9a6"))
	if guard: flare(body+Vector2(-30,40),84,guard,STEEL)
	if pray: flare(pendant,74,pray,GLOW)
	if lunge:
		var point := lead+Vector2(0,-124).rotated(turn)
		at(point,turn)
		for i in [-1,1]: line(Color(CIRE,.87*lunge),[i*8,5,i*18,59,i*19,96],2)
	if key=="extinguish":
		for i in 7:
			var q := clampf((a.u-.43-i*.038)*3.35,0,1)
			if q<=0 or q>=1: continue
			at(body+Vector2(23+sin(i*1.9)*(17+35*q),8+159*q*q-14*cos(i)),q*6+i,1-q)
			shape(CIRE,[0,10,-6,0,2,-12,6,-5],1.6)

func plate(p: Vector2, r: float, amount: float, drips: float):
	at(p,r,amount)
	shape(Color("353741"),[-31,-4,-20,-20,2,-27,23,-18,32,1,25,24,1,18,-28,23],3)
	shape(MAIL,[-29,-4,-16,-18,3,-24,20,-15,6,-13,-9,2,-17,2,-25,11])
	shape(K,[-24,2,0,-13,17,-11,8,-10,19,-4,13,2,-4,8,14,0,7,-5,-2,-2,-1,-7])
	for i in 4: line(MAIL,[17+i*3,-7+2*i,8+i*3,4+2*i],1.5)
	line(STEEL,[-28,-3,-17,-17,3,-24],2.1)
	line(BRASS,[-26,17,0,12,23,17],3)
	for x in [-19,17]: pin(x,7,2)
	if drips>.03: wax(p+Vector2(0,-15)*amount,61*amount,39*amount*drips,CIRE,r)

func lantern(p: Vector2, light: float, r: float):
	glow(p,63,GOLD,light*(.92+.08*sin(t*8)))
	ring(p+Vector2(0,-22),7,GOLD,3)
	at(p,r)
	shape(K,[-22,-15,-5,-23,7,-23,21,-14,16,19,21,25,8,29,0,35,-10,27,-19,24,-16,19],2)
	shape(Color("45383a").lerp(Color("f88c35"),light),[-15,-12,15,-12,12,18,-13,18])
	if light>0:
		shape(Color(GLOW,light),[-9,12,0,-8,1,0,6,-11,8,14,4,18,-6,18])
		shape(Color(CIRE,light),[-4,13,1,2,5,13,2,18,-3,16])
	for x in [-15,-8,8,15]: line(BRASS,[x,-13,.81*x,17],2)
	line(GOLD,[-19,-14,0,-20,19,-14],2)
	line(GOLD,[-17,20,0,24,17,20],2)
	pin(0,-18,3)
	glow(p,21,GLOW,light)

func spear(p: Vector2, r: float):
	shaft(p,r,-69,119,8,Color("80503e"))
	at(p,r)
	for j in [-64,-55,-22,20,61,101,111]:
		shape(BRASS,[-6,j-3,5,j-3,5,j+3,-6,j+3],1.7)
		line(GLOW,[-5,j-1,0,j-1],1)
	pin(0,117,6)
	shape(MAIL,[-3,-55,-10,-80,-6,-99,0,-132,9,-87,8,-76,4,-55],2.7)
	shape(STEEL,[-4,-67,-8,-81,0,-125,-2,-80])
	line(IVORY,[-9,-81,0,-129],1.7)
	shape(GOLD,[-5,-72,-18,-83,-12,-62,0,-55,12,-62,17,-83,4,-71,0,-84],2.2)
	pin(0,-67,4,RED)
	shape(RED,[4,-56,15,-44,12,-31,24,-4+6*drag,12,-11,15,-1,5,-21,8,-42,1,-48],1.9)

func elder(p: Vector2, r: float):
	at(p,r,1.07)
	# Vieil homme, pommettes creuses. Des mèches blanches sortent du camail.
	shape(BLACK,[-34,-31,-17,-53,15,-58,37,-49,45,-25,42,-15,65,22,39,18,47,29,6,13,-6,25,-43,16],3)
	shape(MAIL,[-20,-51,4,-57,25,-48,35,-32,14,-43,20,-34,-7,-42])
	for i in 6:
		var y := i*6
		line(IRON,[31,y-32,37,y-24,36,y-20,42,y-17],1.7)
	shape(Color("ac7e63"),[-35,-35,-20,-48,6,-42,22,-27,16,-5,2,12,-26,21,-37,8,-37,-4,-47,-4,-38,-22],2.5)
	shape(Color("dab08b"),[-34,-34,-19,-44,-5,-42,-14,-29,-8,-26,-21,-15,-31,-15,-38,-7,-38,-22])
	shape(K,[-35,-27,-9,-30,-16,-17,-31,-16,-30,-22])
	line(GLOW,[-31,-21,-24,-21],1.7)
	shape(CIRE,[-41,-30,-27,-30,-15,-36,3,-35,-19,-28,-26,-25],1.4)
	line(CLAY,[-36,-36,-22,-38,-16,-41],1.4)
	line(IVORY,[-36,-18,-43,-6,-35,-7],1.6)
	shape(Color("77433a"),[-21,-8,-2,-23,-9,-3,-26,8])
	line(K,[-10,-21,-23,-12,-17,-11,-22,-4],1.6)
	shape(STEEL,[12,-40,26,-26,27,-21,38,-3,26,-9,31,6,13,-7,13,-2,3,-8,6,-25,-6,-38],2)
	shape(Color("91857c"),[-36,4,-27,9,-9,2,1,-13,4,5,-3,21,-15,34,-15,28,-36,43,-32,25,-44,31,-39,17,-43,9],2.1)
	shape(CIRE,[-37,-4,-27,-3,-16,1,-8,-3,-14,8,-30,4,-43,10,-40,2])
	shape(STEEL,[-40,10,-30,8,-34,22,-37,15,-41,24])
	shape(CIRE,[-25,11,-13,8,-23,17,-27,31,-30,34,-30,18])
	line(K,[-10,6,-17,19,-18,23],2)
	line(K,[-38,4,-27,5,-21,8],1.9)
	for i in 3:
		line(Color("634438"),[-20+i*4,-14,-23+i*4,-8],1)
		line(BLACK,[8+i*6,-35,18+i*6,-17],1.6)
		line(CIRE,[-15+i*4,9,-20+i*4,20],1.5)
	line(K,[7,-33,20,-23,17,-28,33,-13],2)
