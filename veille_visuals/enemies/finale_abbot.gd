extends "finale_figures.gd"

const VELVET = Color("413746")
const CARMINE = Color("a33242")
const SEAL = Color("fa6151")
const INK = Color("655976")
const PAPER = Color("ffe3aa")

func paint(_model: String):
	var rupture := key == "missing_page"
	var split := smoothstep(.37,.66,a.u) if rupture else float(a.phase == 2)
	var bow := 1.0-smoothstep(.13,.51,a.u) if key == "entrance" else 0.0
	var read := wave if key in ["read","entrance"] else 0.0
	var mark := smoothstep(.06,.28,a.u)-smoothstep(.64,.91,a.u) if key in ["correction","last_correction","erase"] else 0.0
	var stroke := smoothstep(.28,.63,a.u)
	var cut := strike if key in ["tear","sentence"] else 0.0
	var burst := wave if key == "parasites" else 0.0
	var thrust := combo(3) if key == "quill" else combo(4) if key == "ink" else 0.0
	var rip := wave if rupture else 0.0
	var attack := wave if key in ["quill","ink"] else 0.0
	var lean := cut+.56*attack+.27*thrust
	var body := Vector2(6+17*hit+7*wind-28*lean+8*rip,
		-190+2.5*breathe+96*drop+18*bow+14*lean+8*mark-5*read)
	var head := body+Vector2(-14-5*mark-7*bow,-2+1.5*drag+6*follow+6*bow)
	var pitch := -.045+.031*drag-.21*read-.17*mark+.14*hit-.27*drop-.22*bow+.08*split
	# La droite porte le livre par-dessous. Le pouce retient la reliure.
	var book := body+Vector2(-91+11*wind-31*burst-24*rip+7*mark-15*read+12*lean,
		57+4*drag-31*read-23*burst+32*lean+18*bow-6*rip+13*split)
	var tilt := -.10+.034*drag-.21*read-.17*burst-.12*rip+.15*hit-.32*drop
	var palm := book+Vector2(6,24).rotated(tilt)
	var far := body+Vector2(-39,25)
	# La gauche trace un trait sur la page, puis commande toute la plume
	# à partir de sa virole. La pointe conserve sa distance au poing.
	var pull := wind*(1-attack)
	var grip := body+Vector2(18+9*pull-90*lean-29*rip-6*read+4*drag,
		83+3*drag-36*pull-55*lean-21*rip+16*bow-27*drop)
	var angle := .69+.054*drag-.41*pull+.87*lean+.55*rip+.21*read-.39*drop-.14*split
	if mark > 0:
		var nib := book+Vector2(23-53*stroke,-8+7*stroke).rotated(tilt)
		var reach := 1.00+.34*stroke
		grip = grip.lerp(nib-Vector2(0,56).rotated(reach),mark)
		angle = lerpf(angle,reach,mark)
	var near := body+Vector2(43,6)
	var accent := GLOW.lerp(SEAL,split)
	habit(body,accent)
	var back_fold := elbow(far,palm,65,.68)
	train(back_fold,false,VELVET,BRASS,90,-8+6*drag)
	var right := limb(false,far,palm,VELVET,24,true,65,.68)
	mitre(head,pitch,accent,split)
	docket(right.lerp(back_fold,.68)+Vector2(0,8),-.18+follow*.39+.1*drag,.88)
	ledger(book,tilt,split)
	support(palm,right,tilt)
	var fold := elbow(near,grip,72,.85)
	train(fold,true,VELVET,GOLD,112,10+21*follow-11*wind+6*drag)
	var left := limb(true,near,grip,VELVET,28,true,72,.85)
	docket(fold.lerp(left,.35)+Vector2(-4,10),-.21+.57*follow+.09*drag,.99)
	docket(fold+Vector2(5,9),.07+.31*follow+.1*drag,.83)
	plume(grip,angle,accent,split)
	hold(grip,left,true,INK)
	at(grip,(left-grip).angle())
	pin(3,-2,3.2,CARMINE)
	if a.ink_only: return
	var tip := grip+Vector2(0,56).rotated(angle)
	if mark > 0:
		if key == "erase" and stroke > .01:
			at(book,tilt)
			line(Color(CARMINE,mark),[23,-8,23-53*stroke,-8+7*stroke],5)
			shards(tip,a.u,.5,BLACK)
		elif key != "erase":
			flare(book,65,mark,accent)
			spark(tip,8*mark,accent)
	if read > 0: flare(book,61,read,GOLD)
	if cut+thrust > 0:
		sweep(grip,1.65,3.38,58,accent,maxf(cut,thrust))
		if cut > 0:
			shards(tip,a.u,1.15,accent)
	if attack > 0:
		var count := 4 if key == "ink" else 3
		for i in count:
			var f := clampf((a.u-.22-i*.57/count)*count*1.4,0,1)
			if f <= 0 or f >= 1: continue
			var pos := tip+Vector2(-70*f,(i-1)*9*f)
			at(pos,-.17+.11*i,sin(PI*f))
			shape(K if key == "ink" else PAPER,[-33,0,0,-5,8,0,-8,4],2)
			line(accent,[-24,0,3,0],1.9)
	if burst > 0 or rip > 0:
		pages(book,maxf(burst,rip),CARMINE)
		if rip > 0: shards(book,a.u-.15,1.16,SEAL)

func habit(body: Vector2, accent: Color):
	var h := -body.y+20
	a.draw_set_transform_matrix(Transform2D(Vector2.RIGHT,Vector2(-body.x/h,1),body-Vector2(0,20)))
	a.draw_texture_rect_region(ROBES,Rect2(-109,0,218,h),ROBE[CONFESSOR],a.pigment(Color("cca973")),false,true)
	# Large étole usée et passes d'or sur le pan noir, pieds ancrés.
	a.draw_set_transform_matrix(Transform2D(Vector2.RIGHT,Vector2(-body.x/190,-body.y/190),body))
	shape(BLACK,[-59,15,33,9,26,72,21,106,37,162,30,178,0,165,-11,182,-47,165,-39,104,-48,51],3)
	shape(K,[-40,32,12,33,-8,95,0,155,-15,124,-16,156,-32,113])
	line(GOLD,[15,78,10,110,28,164,2,155,-11,175,-39,159,-32,127],2.3)
	line(BRASS,[5,111,20,155,0,148,-12,167,-33,155],1.6)
	for x in [-26,3]: shape(GOLD,[x-3,139,x,133,x+3,139,x,145])
	shape(BRASS,[-18,64,-11,112,-3,120,-9,126,-10,152,-16,141,-18,126,-26,119,-20,111])
	shape(GLOW,[-17,96,-14,117,-17,130,-19,119])
	for i in 4:
		line(GOLD,[32+i*7,140+i*5,48+i*8,170+i*3],1.9)
	at(body)
	shape(VELVET,[-73,27,-64,-7,-39,-28,17,-31,66,-11,85,33,56,23,54,48,27,39,0,69,-43,34,-60,47,-57,22],4)
	shape(K,[-59,9,-49,-16,16,-18,52,-7,24,-4,55,4,39,14,12,6,20,22,-1,50,-44,18])
	shape(IRON,[-56,-11,-34,-26,13,-29,59,-10,14,-17,-4,-14,6,-21])
	line(GOLD,[-69,20,-56,12,-50,29,-11,52,29,22,52,33,53,15,77,24],3)
	line(PAPER,[-21,42,-11,47,13,30],1.9)
	pin(-9,42,10,CARMINE)
	shape(accent,[-12,42,-9,36,-6,42,-9,48])

func mitre(head: Vector2, pitch: float, accent: Color, split: float):
	var ring_at := head+Vector2(0,-46).rotated(pitch)
	nimbus(ring_at,61,pitch)
	at(head,pitch)
	shape(BLACK,[-39,-42,9,-54,33,-23,49,9,32,2,40,20,3,10,-20,33,-43,15,-38,0,-50,8],3.4)
	shape(K,[-44,-40,7,-48,14,-20,5,3,-21,27,-39,12,-45,-8])
	# Le visage est une ouverture intégralement vide.
	line(BRASS,[-42,-23,-40,5,-31,16,-21,23,-5,10,4,-4,7,-24],2.4)
	shape(CARMINE,[9,-25,27,-32,29,-9,48,19,42,17,54,40,33,32,20,5],2.6)
	line(GOLD,[23,-17,27,-5,41,16,35,12,44,30],2)
	shape(BRASS,[-12,-83,21,-115,46,-83,27,-39,3,-35],3)
	shape(K,[-5,-82,22,-107,37,-82,24,-44,6,-44])
	shape(GOLD,[-46,-20,-53,-72,-21,-127,22,-83,12,-29],4)
	shape(BLACK,[-43,-29,-48,-71,-20,-117,16,-82,10,-35],2)
	shape(VELVET,[-21,-110,12,-80,5,-50,-8,-74,-14,-60])
	line(PAPER,[-51,-68,-49,-74,-24,-118],2.2)
	shape(accent,[-24,-46,-27,-67,-39,-72,-28,-80,-21,-109,-17,-82,-3,-75,-15,-66,-16,-47],2)
	shape(CARMINE,[-28,-73,-22,-87,-16,-73,-21,-63],1.4)
	for i in 3:
		line(IRON,[3+i*2,-81+i*3,9+i,-86+i*4],1.2)
		line(BRASS,[-43+i*2,-63+i*4,-38+i*3,-64+i*4],1.6)
	shape(GOLD,[-50,-21,-49,-36,-27,-45,11,-48,28,-55,25,-39,7,-30,-23,-30],3)
	line(PAPER,[-44,-34,-27,-41,10,-45],2.2)
	for i in 4: pin(-40+i*16,-31-mini(6,i*5),2.2,LEATHER)
	pin(-23,-37,6,CARMINE)
	if split > 0:
		line(Color(SEAL,split),[-2,-39,-13,-27,-9,-18,-28,11],2.9)
		line(Color(SEAL,split),[-10,-19,-1,-15,1,-6],1.9)

func docket(p: Vector2, turn: float, size: float):
	parchment(p,turn,size)
	at(p,turn,size)
	line(K,[5,29,6,48,10,41,15,45,10,28],3)
	line(CARMINE,[7,30,8,45,10,39,13,42,9,30],2.3)
	pin(7,28,5,CARMINE)

func ledger(p: Vector2, turn: float, split: float):
	at(p,turn)
	shape(CARMINE,[-52,-16,-8,-24,1,-17,43,-27,50,15,3,30,-7,30,-51,22],3.5)
	shape(LEATHER,[-51,-13,-7,-20,-3,25,-51,17])
	# Le cahier de gauche s'arrache. La main et le dos du livre
	# restent solidaires. Les feuillets emportés ne sont qu'un effet.
	if split < 1:
		a.opacity = 1.0-split
		at(p+Vector2(-35,-53)*split,turn-.46*split)
		shape(PAPER,[-51,-23,-30,-28,-12,-25,-3,-16,-3,24,-16,16,-49,15],2)
		for i in 5:
			line(LEATHER,[-43,-16+i*6,-16-i%2*6,-14+i*6],1.6)
		a.opacity = 1
	at(p,turn)
	if split > 0:
		shape(Color(IVORY,split),[-45,16,-46,6,-33,11,-36,1,-25,5,-22,-8,-16,-2,-16,-19,-3,-15,-3,23],2)
		line(Color(SEAL,split),[-46,6,-33,11,-36,1,-25,5,-22,-8,-16,-2,-16,-19],2)
	shape(PAPER,[-3,-16,7,-25,25,-30,43,-29,45,11,20,14,9,18,-3,24],2)
	shape(WAX,[29,-28,42,-29,43,-19,39,-21,34,-20])
	line(WOOD,[30,-27,34,-20,42,-20],1.5)
	for i in 5:
		line(WOOD,[8,-14+i*6,35-i%3*4,-19+i*6],1.7)
	line(BRASS,[2,-12,3,17],2)
	line(GOLD,[-48,19,-22,22,-5,28,24,20,47,14],2.4)
	pin(33,7,7,CARMINE)

func support(p: Vector2, wrist: Vector2, turn: float):
	# Main droite vue côté paume. Les quatre doigts saisissent la tranche,
	# le pouce vient barrer le bord du feuillet de droite.
	a.hand_drawn.emit(false,wrist,p)
	at(p,(wrist-p).angle())
	shape(BLACK,[-6,-9,7,-9,18,-6,19,6,3,11,-9,7],2)
	line(INK,[1,-5,15,-4],3)
	at(p,turn)
	shape(INK,[-21,-5,-3,-7,14,-2,12,7,1,14,-13,10,-22,4],2)
	for i in 4:
		var x := -22+i*5.7
		var y := -9-4*sin(i*.88)
		shape(INK,[x,4,x-3,y+3,x-1,y,x+3,y+1,x+5,5,x+3,8],1.6)
		line(STEEL,[x-1,y+5,x-1,y+2,x+2,y+2],1.35)
	shape(INK,[1,5,5,-4,6,-11,14,-16,17,-14,13,-8,12,0,8,7],1.9)
	line(STEEL,[8,-4,8,-10,14,-14],1.5)

func plume(p: Vector2, angle: float, accent: Color, split: float):
	shaft(p,angle,-60,34,6,BRASS)
	at(p,angle)
	shape(accent,[-4,26,-8,37,0,56,8,37,4,26],2.2)
	line(K,[0,40,0,55],1.8)
	dot(0,39,2.4,K)
	shape(PAPER.lerp(INK,split),[0,-17,-14,-31,-18,-54,-11,-51,-22,-64,-26,-93,
		-14,-85,-24,-100,-19,-129,-12,-120,-16,-139,1,-172,13,-136,10,-124,16,-130,
		21,-105,12,-94,22,-99,22,-78,10,-64,21,-69,18,-46,6,-36],3.5)
	shape(INK,[-2,-23,-4,-68,0,-137,6,-107,4,-85,15,-90,4,-70,4,-53,11,-58,8,-41])
	for i in 5:
		var y := -44-i*17
		line(WOOD,[-2,y,-12,y-14],2.1)
		line(K,[4,y-6,13,y-18],2.7)
	line(accent,[0,-17,-2,-66,1,-141],2.1)
	line(GOLD,[-5,-20,6,-20],5)
	pin(0,-22,4,CARMINE)
