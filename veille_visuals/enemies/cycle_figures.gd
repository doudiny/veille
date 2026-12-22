extends "cycle_hands.gd"

# Clés de pose dessinées, temps normalisé fourni par Procession.
# Les plans sont dessinés à leurs dimensions natives. Coordonnées source
# distinctes afin de préserver les bords irréguliers des capuchons.
const TOOLS = preload("res://veille_visuals/enemies/reliques.png")
const FACES = preload("res://veille_visuals/enemies/visages.png")
const CLOTHES = preload("res://veille_visuals/enemies/habits.png")
enum { DOG, PENITENT, SEXTON, MONK, CHILD, HANGMAN, PRIOR, RINGER }
const HEADS = [
	Rect2(9,18,427,423), Rect2(493,0,383,444), Rect2(891,2,420,441), Rect2(1365,4,396,436),
	Rect2(52,451,363,431), Rect2(487,451,375,433), Rect2(921,450,350,433), Rect2(1383,440,359,445)
]
const COATS = [
	Rect2(), Rect2(304,94,317,511), Rect2(626,88,299,523), Rect2(926,92,316,515),
	Rect2(0,685,272,526), Rect2(281,667,299,539), Rect2(584,667,244,539), Rect2(830,655,424,560)
]

func mask(id: int, joint: Vector2, width: float, angle: float, pivot := Vector2(.5,.74)):
	var rect: Rect2 = HEADS[id]
	var size := rect.size*(width/rect.size.x)
	at(joint,angle)
	a.draw_texture_rect_region(FACES,Rect2(-pivot*size,size),rect,a.pigment(Color.WHITE))

# Le bas du manteau est indépendant de l'épaule. Le point de contact
# demeure fixe pendant la respiration et lors des grands appels.
func gown(id: int, collar: Vector2, foot: Vector2, width: float):
	var h := maxf(1,foot.y-collar.y)
	var drape := Vector2((foot.x-collar.x)/h,1)
	a.draw_set_transform_matrix(Transform2D(Vector2.RIGHT,drape,collar))
	if id == PENITENT:
		# Extraire uniquement le tissu. Une mèche du chien voisin entre
		# dans le rectangle du Pénitent à mi-hauteur de la planche.
		var poly := PackedVector2Array()
		var uv := PackedVector2Array()
		for v in a.points([342,94,621,94,621,605,304,605,304,500,331,459,332,300]):
			poly.append(((v-COATS[id].position)/COATS[id].size-Vector2(.5,0))*Vector2(width,h))
			uv.append(v/CLOTHES.get_size())
		a.draw_colored_polygon(poly,a.pigment(Color.WHITE),uv,CLOTHES)
		return
	a.draw_texture_rect_region(CLOTHES,Rect2(-width*.5,0,width,h),COATS[id],a.pigment(Color.WHITE))

# Phase normalisée du geste et inertie.
var key := ""
var t := 0.0
var breathe := 0.0
var wind := 0.0
var hit := 0.0
var strike := 0.0
var follow := 0.0
var drop := 0.0
var wave := 0.0
var drag := 0.0
var settle := 0.0

func render(actor: Node2D, model: String):
	a = actor
	key = a.clip
	# Poids et tension propres à chaque acteur.
	var rhythm: float = {"drowned_bell":1.59, "faceless_brother":1.16, "last_faithful":1.42,
		"faceless_abbot":1.27, "candle_widow":1.52, "candle_father":1.75,
		"candle_mother":2.09, "candle_child":2.81,
		"pit_hound":3.7, "penitent":2.1, "undertaker":1.52,
		"chain_monk":1.77, "wax_child":2.96, "executioner":1.62,
		"prior":1.41, "great_ringer":1.25,
		"mourner":1.96, "blind_copyist":2.23, "choir_knight":1.47, "dissonant_cantor":2.61,
		"confessor":1.34, "headless_saint":1.26, "matron":1.83, "name_devourer":1.63,
		"scribe":1.84, "eraser":2.12}[model]
	t = a.clock*rhythm
	breathe = sin(t)+.16*sin(2*t+.65)
	drag = sin(t-.53)
	hit = a.hurt()
	drop = a.fall()
	var active := key not in ["", "death", "hurt"]
	wind = a.pulse(.015,.295,.455) if active else 0
	strike = a.pulse(.305,.485,.876) if active else 0
	follow = a.pulse(.425,.595,.935) if active else 0
	wave = a.pulse(.08,.49,1) if active else 0
	settle = a.pulse(.7,.855,1) if active else 0
	paint(model)
	if hit > 0:
		shards(Vector2(-22,-151 if model not in ["pit_hound","wax_child"] else -74),a.u,.65,GLOW)
	at()
	a = null

func paint(_model: String):
	pass

# Éclats à trajectoires propres. Le tracé dépend uniquement du temps
# fourni par la vue, afin que pause et recherche rendent la même pose.
func shards(p: Vector2, progress: float, size: float, hue: Color, count := 7):
	if progress <= 0 or progress >= 1: return
	for j in count:
		var f := clampf(progress*1.36-j*.046,0,1)
		if f <= 0 or f >= 1: continue
		var d := Vector2.from_angle(-PI*(.1+float(j%count)*.84/count))*(55+(j*41)%90)
		var tip := p+(d*f+Vector2(0,84*f*f))*size
		if tip.y > -10: continue
		at(tip,(d+Vector2(0,168*f)).angle(),size*(1-f))
		shape(hue,[-19,0,1,-2.3,4,0,0,2.3])

func sweep(p: Vector2, start: float, stop: float, radius: float, hue: Color, amount: float):
	if amount <= 0: return
	at(p)
	for j in 3:
		var factor := .26 if j == 1 else 1.0
		a.draw_arc(Vector2.ZERO,radius+j*5,start+(stop-start)*j*.14,stop,22,
			a.pigment(Color(hue,amount*factor*.75)),9 if j==1 else 1.8,true)

func shaft(p: Vector2, angle: float, top: float, end: float, width := 10.0, wood := WOOD):
	at(p,angle)
	line(K,[0,top,0,end],width+4)
	line(wood,[0,top,0,end],width)
	line(wood.lightened(.38),[-width*.28,top,-width*.28,end],width*.2)

# Le poignet d'une prise se situe entre le coude et le point de contact.
# Une main libre reçoit directement son poignet et suit le coude calculé.
func sleeve(near: bool, s: Vector2, elbow: Vector2, target: Vector2, radius: float, cloth: Color,
		trim := CLAY, grip_size := 0.0, dye := Color.WHITE) -> Vector2:
	var dark: bool = a.model_id in ["chain_monk","prior","mourner","blind_copyist","choir_knight",
		"confessor","headless_saint","name_devourer","scribe"]
	var leather: bool = a.model_id == "undertaker"
	var tint := Color("dcd5d6")
	if dark: tint = Color("5e737f") if a.model_id == "chain_monk" else Color("997989")
	if leather: tint = Color("b3b885")
	if a.model_id == "penitent": tint = Color("ffa976")
	if dye != Color.WHITE: tint = dye
	if not near: tint = tint.darkened(.13)
	if cloth == BLACK: tint = tint.darkened(.12)
	# Répartir l'extension sans effacer le pli animé au coude.
	var segment := target-s
	var reach := clampf(segment.length()/(radius*5.6),0,1)
	var slide := ((s+target)*.5-elbow).project(segment) if segment.length_squared() > 1 else Vector2.ZERO
	var bend := elbow+slide*reach*.75
	var toward := (target-bend).normalized()
	var palm := 16.0*grip_size
	var joint := target-toward*palm
	if grip_size > 0:
		var min_span := palm+radius*.82
		if bend.distance_to(target) < min_span:
			bend = target-toward*min_span
	a.arm_drawn.emit(near,s,bend,joint)
	# Deux volumes de tissu avec recouvrement au coude. Les revers de
	# chaque planche ont un axe propre, décalé par rapport à l'épaule.
	for link in [[s,bend,1.0],[bend,joint,.81]]:
		var p: Vector2 = link[0]
		var d: Vector2 = link[1]-p
		var w: float = radius*link[2]*2.21
		var tile := 16 if dark else 17 if leather else 15
		var pivot := Vector2(.61,.16) if tile==16 else Vector2(.64,.14)
		var hem := Vector2(.39,.91) if tile!=17 else Vector2(.34,.89)
		var signed_x := (hem.x-pivot.x)*w
		var length := d.length()
		var h := sqrt(maxf(length*length-signed_x*signed_x,0.0))
		var box := Vector2(w,maxf(h,w*.33)/(hem.y-pivot.y))
		var axis := (hem-pivot)*box
		at(p,d.angle()-PI/2)
		line(K,[0,0,0,length],w*.48)
		line(cloth.darkened(.36),[0,1,0,length],w*.38)
		a.part(tile,p,box,pivot,d.angle()-axis.angle(),tint)
	# Une seule manchette pour chaque main. Son bord inférieur enveloppe
	# le poignet qui pénètre à son tour dans la base de la paume.
	at(joint,(joint-bend).angle()-PI/2)
	var c := radius*.52
	var cuff := minf(radius*.65,joint.distance_to(bend)*.57)
	shape(trim,[-c,-cuff,c,-cuff-2,c,1,-c,2],1.9)
	line(trim.lightened(.41),[-c*.84,2-cuff,c*.65,-cuff],1.4)
	pin(c*.5,-cuff*.44,1.45)
	return joint if grip_size > 0 else bend

func ring(p: Vector2, radius: float, metal := IRON, width := 3.0):
	at(p)
	a.draw_circle(Vector2.ZERO,radius,a.pigment(K),false,width+3,true)
	a.draw_circle(Vector2.ZERO,radius,a.pigment(metal),false,width,true)
	a.draw_arc(Vector2.ZERO,radius,3.5,5.4,12,a.pigment(metal.lightened(.54)),width*.59,true)

# Alternance de maillons vus de face et de chant, en suivant un arc
# quadratique. Les extrémités restent liées aux points de prise.
func chain(start: Vector2, via: Vector2, end: Vector2, n: int, tint := IRON, r := 3.7):
	var p := start
	for i in n:
		var u := float(i+1)/n
		var next := start.lerp(via,u).lerp(via.lerp(end,u),u)
		var d := next-p
		at(p,d.angle())
		var w := r if i%2 == 0 else r*.42
		var h := d.length()
		var edge := [-2,0,0,-w,h,-w,h+2,0,h,w,0,w,-2,0]
		line(K,edge,4.4)
		line(tint,edge,2.5)
		line(tint.lightened(.46),[0,-w,h*.55,-w],1.5)
		p = next

func spark(p: Vector2, radius: float, tint: Color):
	at(p)
	for i in 5: dot(0,0,radius*(2.7-i*.35),Color(tint,.1))
	dot(0,0,radius*.82,tint)
	dot(-radius*.18,-radius*.2,radius*.42,IVORY)

func parchment(p: Vector2, angle: float, size: float):
	at(p,angle,size)
	shape(Color("e0bf85"),[-14,-3,14,0,17,36,8,31,5,37,-14,32,-11,17],2.4)
	shape(IVORY,[-11,0,8,3,11,27,-8,29,-6,17])
	for i in 5:
		line(WOOD,[-6,6+i*4,6-i%3*2,7+i*4],1.4)
	dot(7,27,4,RED)
	pin(-1,0,2,IRON)
