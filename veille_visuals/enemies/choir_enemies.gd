extends "choir_figures.gd"

func paint(model: String):
	match model:
		"mourner": mourner()
		"blind_copyist": copyist()
		"choir_knight": knight()
		"dissonant_cantor": cantor()
		"confessor": confessor()
		"headless_saint": saint()

func mourner():
	var wail := wave if key == "lament" else 0.0
	var cry := strike if key == "sob" else 0.0
	var curse := follow if key == "despair" else 0.0
	var body := Vector2(4+5*drag+19*hit-25*cry,-184+4*breathe+26*cry-21*wail+85*drop)
	var face := body+Vector2(-22-6*cry,-7+3*drag+13*cry)
	var far := body+Vector2(-77-23*wail-27*curse,59-64*wail-45*curse+7*drag-28*drop)
	var near := body+Vector2(-10-40*cry-35*curse,50-40*cry-30*wail-31*curse+3*breathe)
	arm(MOURNER,false,body+Vector2(-31,7),body+Vector2(-58-12*curse,51-27*wail),far,18,0,-.24)
	robe(MOURNER,body,145,Vector2(8+10*drag,-4+3*breathe))
	hood(MOURNER,face,110,-.16+.09*drag+.44*wail-.32*cry-.35*drop+.28*hit)
	arm(MOURNER,true,body+Vector2(32,4),body+Vector2(45,83-27*cry-15*wail),near,19,0,-.1)
	if wail:
		for i in 3:
			var strength: float = a.pulse(.05+i*.11,.39+i*.12,.88+i*.06)
			sweep(face,2.48,3.79,50+i*29+17*strength,SEA,strength)
	if curse:
		flare(far+Vector2(-15,-11),45,curse,VENOM)
	# Les larmes partent sous l'œil. Chaque goutte finit sa course à son rythme.
	if drop == 0:
		for j in 3:
			var q := fposmod(.31*t+j*.333,1)
			var tear := face+Vector2(-25-10*q-41*cry*q,-14+119*q*q)
			at(tear,.24+.74*cry)
			shape(Color(SEA,.86*sin(q*PI)),[0,-10,-3,0,0,4,3,0])

func copyist():
	var erase := wave if key == "strike_out" else 0.0
	var stab := strike if key == "quill" else 0.0
	var write := wave if key == "annotation" else 0.0
	var tear := strike if key == "tear" else 0.0
	var body := Vector2(10+23*hit-33*stab-9*erase+8*wind,-179+3*breathe+12*write+82*drop+21*tear)
	var face := body+Vector2(-32,-4+3*drag+8*write)
	var book := body+Vector2(-92-11*erase-18*tear,66-15*write-18*erase+4*drag-15*drop)
	var far := book+Vector2(20,14)
	var right := arm(COPYIST,false,body+Vector2(-29,6),body+Vector2(-35,79),far,21,1.03)
	robe(COPYIST,body,143)
	hood(COPYIST,face,114,-.12+.046*drag+.21*hit-.18*drop-.13*write)
	page(book,-.13-.15*tear+.07*drag,.84)
	finish_grip(COPYIST,false,far,right)
	# Le bec de plume suit le parchemin pour écrire puis trace la rature.
	var angle := .65+.065*drag+.67*stab-.45*wind+.41*tear
	var tip := book+Vector2(28-61*erase+sin(t*8)*write*16,-8+sin(t*17)*write*5)
	var left := body+Vector2(4-72*stab+40*tear+12*wind,60-34*stab+3*drag-16*drop)
	left = left.lerp(tip-Vector2(0,50).rotated(angle),maxf(write,erase))
	var wrist := arm(COPYIST,true,body+Vector2(36,4),body+Vector2(66-40*stab,72-24*erase),left,22,1.05)
	feather(left,angle,Color("5a5150"))
	finish_grip(COPYIST,true,left,wrist)
	if erase:
		at(book,-.13)
		line(Color(BLOOD,erase),[28,-5,28-61*erase,-14],4)
	if tear:
		pages(book,tear,LEATHER)
	if stab:
		sweep(left,1.78,3.14,50,IVORY,stab)

func knight():
	var guard := wave if key == "guard" else 0.0
	var brace := wave if key == "stance" else 0.0
	var cut := strike if key == "strike" else 0.0
	var slash := combo(5) if key == "sweep" else 0.0
	var ready := .34 if a.stance == "guard" else 0.0
	var raise := maxf(ready,maxf(guard,brace))
	var body := Vector2(-25*cut-14*slash+18*wind+21*hit,-202+3*breathe+22*brace+16*cut+76*drop)
	var face := body+Vector2(-24,-9+4*drag)
	var far := body+Vector2(-87-20*raise,63-44*raise+10*cut-23*drop)
	var back := arm(KNIGHT,false,body+Vector2(-30,7),body+Vector2(-49,69),far,26,1.12)
	finish_grip(KNIGHT,false,far,back)
	shield(far,-.22+.22*raise-.54*drop,raise)
	robe(KNIGHT,body,160)
	hood(KNIGHT,face,117,.023*drag+.19*wind-.14*follow-.28*drop-.17*brace+.21*hit)
	var grip := body+Vector2(5-58*cut-53*slash+17*wind,87-28*wind-22*cut-21*slash-28*drop)
	var angle := .11-1.32*cut-1.39*slash+.35*wind+.15*raise+.05*drag
	var front := arm(KNIGHT,true,body+Vector2(33,5),body+Vector2(66-29*cut-27*slash,71),grip,27,1.25)
	blade(grip,angle,133)
	finish_grip(KNIGHT,true,grip,front)
	sweep(grip,-3.06,-1.9,128,STEEL,maxf(cut,slash))
	if brace: flare(face,73,brace,SEA)

func shield(p: Vector2, angle: float, raise: float):
	at(p,angle)
	shape(Color("444653"),[-36,-47,0,-65,36,-48,37,6,25,44,0,71,-24,46,-37,5],3)
	shape(Color("252637"),[0,-58,33,-44,31,9,21,41,0,65])
	line(GOLD,[-30,-43,0,-58,31,-43,31,4,21,41,0,61,-21,41,-31,4,-30,-43],3)
	shape(GOLD,[0,-39,8,-21,4,-5,16,-20,23,-12,4,3,1,35,-3,14,-4,3,-23,-12,-16,-20,-4,-5,-8,-21],1.8)
	for x in [-25,25]: pin(x,-39,2.4)
	pin(0,0,6,RED)
	flare(p,74,raise,GLOW)

func cantor():
	var call := wave if key == "war_song" else 0.0
	var choir := wave if key == "litany" else 0.0
	var note := strike if key == "false_note" else 0.0
	var yell := follow if key == "howl" else 0.0
	var tint := BLOOD if call else SEA if choir else GLOW
	var body := Vector2(-14*note-21*yell+12*wind+22*hit,-191+5*breathe-8*call+21*yell+79*drop)
	var face := body+Vector2(-23,-4+3*drag-5*wave)
	var far := body+Vector2(-82-21*note-35*yell,33-58*call-48*choir-32*note+8*drag)
	arm(CANTOR,false,body+Vector2(-28,7),body+Vector2(-62,62-32*call-23*choir),far,19,0,.35)
	robe(CANTOR,body,150)
	hood(CANTOR,face,112,.16+.03*drag+.21*call-.32*yell-.43*drop+.27*hit)
	var near := body+Vector2(28+49*call+39*yell-26*note,66-71*call-29*choir-24*yell+6*breathe-21*drop)
	var front := arm(CANTOR,true,body+Vector2(35,5),body+Vector2(66,76-21*call),near,20,.98)
	# Une baguette bat la mesure et ponctue la fausse note.
	var angle := -.24+.42*call-1.83*note+.41*choir-.64*yell+.15*drag
	shaft(near,angle,-88,17,4,IVORY)
	pin(0,-87,4)
	finish_grip(CANTOR,true,near,front)
	if wave:
		for i in 3:
			var tone: float = a.pulse(.07+.11*i,.38+.1*i,.83+.08*i)
			sweep(face,2.75-.44*yell,3.82+.38*yell,63+i*29+26*tone,tint,tone)
		flare(near+Vector2(0,-87).rotated(angle),28,wave,tint)

func confessor():
	var seal := wave if key == "accuse" else 0.0
	var smite := strike if key == "sentence" else 0.0
	var pray := follow if key == "repent" else 0.0
	var body := Vector2(16*hit-23*smite+9*wind,-197+3*breathe+9*pray+84*drop)
	var face := body+Vector2(-19,-8+2*drag+11*pray)
	var far := body+Vector2(-89-32*seal-12*pray,46-48*seal+7*drag-32*pray-46*smite)
	arm(CONFESSOR,false,body+Vector2(-29,5),body+Vector2(-52,61-33*seal),far,20,0,.32)
	robe(CONFESSOR,body,141)
	hood(CONFESSOR,face,108,-.12-.21*pray+.19*hit-.46*drop+.03*drag)
	var grip := body+Vector2(9-69*smite-24*pray+10*wind,81-18*pray-24*wind+5*drag-37*drop)
	var front := arm(CONFESSOR,true,body+Vector2(35,6),body+Vector2(57-23*smite,76),grip,23,1.04)
	var angle := .19-1.39*smite+.14*wind+.18*pray+.06*drag
	shaft(grip,angle,-102,33,8,IRON)
	at(grip,angle)
	line(K,[-19,-82,19,-82],12)
	line(GOLD,[-19,-82,19,-82],7)
	pin(0,-82,7,RED)
	var seal_pos := grip+Vector2(0,-105).rotated(angle)
	ring(seal_pos,16,GOLD,4)
	chain(grip+Vector2(0,33).rotated(angle),grip+Vector2(5,57),grip+Vector2(28+10*drag,59),7,GOLD,3)
	finish_grip(CONFESSOR,true,grip,front)
	sweep(grip,-2.93,-1.83,116,GLOW,smite)
	if seal:
		var mark := far+Vector2(-38,-21)
		flare(mark,41,seal,BLOOD)
		parchment(mark+Vector2(0,-17),-.18,seal)
	flare(seal_pos,44,pray,GLOW)

func saint():
	var lower: float = a.pulse(.018,.47,.81) if key == "command" else 0.0
	var draw: float = smoothstep(.38,.93,a.u) if key == "command" else 1.0 if a.phase == 2 else 0.0
	var walk := strike if key in ["march","blind_march"] else 0.0
	var pray := wave if key == "prayer" else 0.0
	var glare := wave if key == "gaze" else 0.0
	var chop := strike if key == "behead" else 0.0
	var cuts := combo(3) if key == "frenzy" else 0.0
	var lunge := maxf(chop,cuts)
	var body := Vector2(6+21*hit+13*wind-28*walk-27*lunge-18*lower,-203+2*breathe+17*lunge+19*walk+80*lower+87*drop)
	var ground := Vector2(-103,-44)
	var placed: float = smoothstep(.12,.46,a.u) if key == "command" else draw
	var hand := body+Vector2(-96-15*glare,77-49*glare-20*pray+4*drag-22*drop)
	var base := hand+Vector2(0,-7)
	if key == "command":
		# Accroupissement jusqu'au dépôt. Après le lâcher, le poignet remonte seul.
		base = base.lerp(ground,smoothstep(.06,.46,a.u))
		hand = hand.lerp(ground+Vector2(0,7),a.pulse(.06,.46,.78))
	elif draw == 1.0:
		base = ground
	hand = hand.lerp(body+Vector2(-84-30*lunge-24*walk,54-82*lunge-64*walk-22*drop),draw)
	var back := body+Vector2(-48-15*draw-16*lunge,74-9*draw-42*lunge-29*walk)
	var sheath := body+Vector2(20,70+3*drag-16*drop)
	var grip := sheath+Vector2(-10*draw-64*lunge-46*walk,-30*draw-9*wind+36*lunge)
	sweep(grip,-2.79,-1.54,118,GOLD,lunge)
	var right := arm(SAINT,false,body+Vector2(-28,4),back,hand,21,1.02)
	robe(SAINT,body,153)
	# L'ouverture du col reste visible. La tête est un accessoire, y compris à la reprise.
	var neck := body+Vector2(-24,-10)
	flare(neck,27,draw*.41+pray*.54,GLOW)
	hood(SAINT,base,87,-.08+.042*drag*(1-placed),Vector2(.48,.79-.27*placed))
	finish_grip(SAINT,false,hand,right)
	flare(base+Vector2(-21,-22),37,glare,GLOW)
	# La main se soulève pour tirer la lame, puis repart en avant.
	# Le coude monte au départ de taille pour dégager le pommeau du poignet.
	var tip := minf(109,-sheath.y-12)
	shaft(sheath,2.68,-tip,-23,16,LEATHER)
	at(sheath,2.68)
	line(GOLD,[-8,-tip+2,8,-tip+2],4)
	line(GOLD,[-10,-25,10,-25],5)
	var elbow := body+Vector2(65-25*lunge,66-45*lunge)
	var wrist := arm(SAINT,true,body+Vector2(34,4),elbow,grip,25,1.17)
	var angle := 2.68-draw*2.72-1.16*lunge+.29*wind-.23*walk+.04*drag
	if draw > 0:
		blade(grip,angle,48+draw*79,IVORY)
	else:
		shaft(grip,angle,-26,35,9,WOOD)
		at(grip,angle)
		line(GOLD,[-23,-21,23,-21],6)
		pin(0,36,6)
	finish_grip(SAINT,true,grip,wrist)
	flare(grip,52,pray,GLOW)
	if walk: shards(Vector2(-39,-14),a.u,.54,IVORY)
