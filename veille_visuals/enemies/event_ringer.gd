extends "event_figures.gd"

# Même frère du puits que dans la quête d'origine, désormais sous la
# charge d'une vraie cloche, avec palonnier, anneau et battant articulé.
const GRAVURE = preload("office_grave.png")
const FOAM = Color("c3f9e5")

func paint(_model: String):
	var rest: bool = a.stance == "listen" or key == "listen"
	var pose: float = a.pulse(0,.3,1) if key == "listen" else 0.0
	var hush := 1.0 if rest else 0.0
	var lift := wave if key == "inhale" else 0.0
	var ebb := follow if key == "reflux" else 0.0
	var wash := strike if key == "flow" else 0.0
	var ring_out := combo(4) if key == "toll" else 0.0
	var hammer := .32*ring_out+.68*wash
	var body := Vector2(9+19*hit+7*wind-32*hammer+13*lift,-209+3*breathe+14*hush-10*lift+19*hammer+98*drop)
	var head := body+Vector2(-25-5*hush,-4+3*drag)
	var yoke := body+Vector2(-76+5*drag-22*hammer+21*drop,59-41*lift-28*wind+6*ebb+2*breathe-24*drop)
	if rest: yoke = Vector2(-67,-150) + Vector2(0,78*drop)
	var tilt := .094*drag+.29*wind-.42*hammer-.56*ebb
	if rest: tilt = 0
	var far := yoke+Vector2(-23,0).rotated(tilt)
	var near := yoke+Vector2(18,0).rotated(tilt)
	var neck := body+Vector2(6,-22)
	a.draw_set_transform_matrix(Transform2D(Vector2.RIGHT,Vector2((neck.x-8)/neck.y,1),neck))
	a.draw_texture_rect_region(GRAVURE,Rect2(-86,0,172,-neck.y),Rect2(929,523,323,686),a.pigment(Color.WHITE))
	at(head,.04*drag-.33*hush-.09*pose+.2*hit+.14*lift-.35*drop)
	a.draw_texture_rect_region(GRAVURE,Rect2(-57,-77,116,152),Rect2(923,88,331,433),a.pigment(Color.WHITE))
	var right := limb(false,body+Vector2(-32,12),far,Color("476665"),20,true,69,.95)
	# Un palonnier avec deux prises verticales distinctes sur la traverse.
	at(yoke,tilt)
	for x in [-23,18]:
		line(K,[x,-17,x,18],12)
		line(BRASS,[x,-17,x,18],7)
		line(GLOW,[x-2,-15,x-2,16],1.5)
		pin(x,-17,4)
		pin(x,18,4)
	var hook := yoke+Vector2(0,26).rotated(tilt)
	var angle := .12*sin(t-1.3)+.16*wind+1.02*hammer+.36*ring_out-.09*follow+drop
	if rest: angle = 0
	at(yoke,tilt)
	var bar := [-32,0,32,0]
	line(K,bar,14)
	line(BRASS,bar,9)
	line(GLOW,[-31,-3,30,-3],2)
	for x in [-31,31]: pin(x,0,6)
	shape(OXIDE,[-9,0,9,0,5,16,9,22,2,31,-7,27,-7,11],2.4)
	pin(0,6,3)
	bell(hook,angle,ring_out,ebb)
	hold(far,right,false,Color("8c9b92"))
	var left := limb(true,body+Vector2(27,5),near,OXIDE,22,true,70)
	hold(near,left,true,Color("afbbad"))
	at(body+Vector2(29,4),-.32)
	shape(Color("425851"),[-23,-7,-15,-21,9,-22,26,-7,31,20,19,13,12,29,-1,15,-8,25,-10,7,-20,13],2.5)
	shape(Color("222f38"),[-19,-9,4,-17,-6,-5,8,-10,15,-2,23,16,18,12,13,23,10,4,-3,-1,-9,8])
	shape(OXIDE,[-25,-3,-18,-17,-7,-22,6,-18,-2,-17,-11,-10,-8,-14])
	line(Color("8bb6a7"),[-19,-11,-9,-19,6,-18],1.5)
	for i in 3: line(K,[9+3*i,-20+3*i,14+3*i,-12+3*i],1.5)
	chain(body+Vector2(20,2),body+Vector2(16,74),body+Vector2(53,34),11,Color("938061"),3)
	if lift: flare(head,70,lift,SEA)
	if ebb: flare(body+Vector2(0,67),96,ebb,SEA)
	if rest:
		for i in 3:
			var p := head+Vector2(-58-11*i,-18-6*i)
			at(p)
			line(FOAM,[-1,-4,1,5],2.4)

func bell(p: Vector2, angle: float, ringing: float, ebb: float):
	var tongue := p+Vector2(0,81).rotated(angle+.23*ringing-.11*ebb)
	glow(tongue,51,SEA,.65+.35*ringing)
	ring(p,11,BRASS,5)
	at(p,angle)
	shape(OXIDE,[-8,6,8,6,11,13,20,17,25,27,27,47,35,58,40,62,41,71,-41,71,-40,62,-35,58,-27,47,-25,27,-20,17,-11,13],3)
	shape(Color("21373d"),[-15,19,9,15,18,20,22,36,24,48,33,59,-9,58,-4,35,2,23,-6,32])
	shape(Color("9bb9a0"),[-31,58,-24,46,-21,25,-16,20,-12,19,-17,44,-13,36,-19,56])
	for x in [-9,4,17]:
		shape(BRASS,[x,29,x+5,35,x,50,x-5,35],1.5)
		line(GLOW,[x,31,x-3,35,x,44],1.5)
		dot(x,36,1,K)
	for i in 4: line(Color("394444"),[-29+2*i,54,-26+2*i,48],1.4)
	for y in [21,55,63,69]:
		var w := 22 if y==21 else 32 if y==55 else 40
		line(K,[-w,y,w,y],5)
		line(BRASS,[-w,y,w,y],3)
		line(GLOW,[-w+1,y-1,-w+11,y-1],1.5)
	shape(K,[-40,70,0,65,40,70,10,75,-14,75])
	shaft(p,angle+.23*ringing-.11*ebb,69,80,6,BRASS)
	at(tongue)
	pin(0,0,8,OXIDE)
	dot(-3,-3,3,FOAM)
	for i in 3:
		var f := fposmod(a.clock*.91+i*.35,1)
		var point := Vector2(tongue.x+(i-1)*16,lerpf(tongue.y,-4,f*f))
		at(point)
		shape(SEA,[0,-7,-2,0,0,3,2,0])
		a.draw_set_transform(Vector2(point.x,-4),0,Vector2(1,.19))
		a.draw_circle(Vector2.ZERO,7+32*f,a.pigment(Color(SEA,.65*(1-f))),false,2,true)
	for i in 4 if key == "toll" else 1:
		if key not in ["toll","flow"]: break
		var f: float = (a.u-.23-.155*i)*3.6 if key=="toll" else (a.u-.43)*2.1
		if f > 0 and f < 1:
			at(tongue)
			a.draw_arc(Vector2.ZERO,16+94*f,2.57,4.03,22,a.pigment(Color(FOAM,1-f)),4,true)
