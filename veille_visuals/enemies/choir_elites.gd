extends "choir_figures.gd"

func paint(model: String):
	match model:
		"matron": matron()
		"name_devourer": devourer()
		"scribe": twin(false)
		"eraser": twin(true)

func matron():
	var tend := wave if key == "tend" else 0.0
	var spur := strike if key == "incite" else 0.0
	var shield := wave if key in ["shelter","cover"] else 0.0
	var swipe := strike if key in ["hit","maul"] else combo(4) if key == "flurry" else 0.0
	var mourn := wave if key == "mourn" else 0.0
	var feral: float = smoothstep(.26,.88,a.u) if key == "mourn" else 1.0 if a.phase == 2 else 0.0
	var body := Vector2(-8+22*hit-27*swipe+13*wind-11*feral,-181+5*breathe+17*feral+22*tend-22*mourn+69*drop)
	var face := body+Vector2(-28-7*feral,-7+4*drag-11*mourn)
	var far := body+Vector2(-83-21*spur-11*tend-12*shield-31*swipe,69-42*spur-34*shield-58*mourn-15*feral+7*drag-21*drop-52*swipe)
	arm(MATRON,false,body+Vector2(-34,8),body+Vector2(-54-15*swipe,53-16*spur-24*swipe),far,22,0,-.19)
	robe(MATRON,body,172)
	hood(MATRON,face,125,-.12+.071*drag+.44*mourn+.25*hit-.13*feral-.26*drop)
	# Le collier et son anneau restent solidaires du poing. La chaîne
	# accuse un retard à la levée et se tend pendant le coup.
	var grip := body+Vector2(12+33*tend-69*swipe-25*shield+38*mourn,80-21*wind-17*feral-68*mourn-23*shield+4*drag-29*drop)
	var front := arm(MATRON,true,body+Vector2(40,6),body+Vector2(66-24*swipe,73-34*mourn),grip,26,1.22)
	var end := grip+Vector2(-29-49*swipe-17*feral+14*drag,56-64*swipe-39*spur-32*drop)
	end.y = minf(-30,end.y)
	var hook := grip.lerp(end,.5)+Vector2(12*drag,43-41*swipe-18*drop)
	chain(grip,hook,end,13,IRON,4)
	ring(end,15,LEATHER,8)
	for i in 5:
		var spike := end+Vector2.from_angle(i*TAU/5)*14
		at(spike,i*TAU/5)
		shape(IVORY,[0,-4,13,0,0,4],1.5)
	ring(grip,14,GOLD,4)
	finish_grip(MATRON,true,grip,front)
	if tend or shield or spur:
		var tint := SEA if tend else BLOOD if spur else GLOW
		flare(far,44,wave,tint)
		flare(grip,44,wave,tint)
	if mourn:
		sweep(face,2.68,4.42,70+58*mourn,BLOOD,mourn)
		shards(grip,a.u,.84,BLOOD)
	sweep(grip,1.72,3.16,93,STEEL,swipe)

func devourer():
	var suck := follow if key in ["steal","drain"] else 0.0
	var bite := strike if key in ["hit","restore"] else 0.0
	var armor := wave if key == "armor" else 0.0
	var purge := wave if key == "restore" else 0.0
	var body := Vector2(3+9*drag+15*wind-36*bite+27*hit,-197+9*breathe-12*suck+19*bite+91*drop)
	var face := body+Vector2(-26-21*bite,-9+5*drag)
	var mouth := face+Vector2(-31,-18)
	nimbus(face+Vector2(0,-25),75,.11*t)
	devourer_papers(body,mouth,suck,purge,false)
	var far := body+Vector2(-83-38*suck-36*bite+24*armor,57-38*suck+8*drag-31*bite-24*armor-18*drop)
	arm(DEVOURER,false,body+Vector2(-30,4),body+Vector2(-48-27*suck,67-17*bite),far,22,0,.24)
	robe(DEVOURER,body,172,Vector2(24*drag,-20+7*drag))
	hood(DEVOURER,face,133,.07*drag+.19*suck-.21*bite+.27*hit-.24*drop)
	var near := body+Vector2(54-45*suck-89*bite-66*armor,89-38*suck+6*breathe-22*bite-36*armor-36*drop)
	arm(DEVOURER,true,body+Vector2(41,5),body+Vector2(78-42*bite,62),near,22,0,-.31)
	flare(mouth,41,maxf(suck,purge),VENOM)
	if armor: flare(face+Vector2(19,49),104,armor,VENOM)
	if bite: sweep(mouth,2.35,4.08,59,IVORY,bite)
	devourer_papers(body,mouth,suck,purge,true)

func devourer_papers(body: Vector2, mouth: Vector2, suck: float, purge: float, front: bool):
	# Les noms aspirés et restitués parcourent le trajet en sens opposés.
	var amount := maxf(suck,purge)
	for i in 5:
		var p := fposmod(t*.115+i*.2,1)
		# L’arc haut passe derrière la robe. Chaque feuille est dessinée une fois.
		var depth := sin(TAU*p)
		if (depth > 0) != front: continue
		var pos := body+Vector2(cos(TAU*p)*107,112+depth*44)
		if amount:
			var progress: float = smoothstep(i*.08,.64+i*.08,a.u)
			var distance := 1-progress if suck else progress
			pos = pos.lerp(mouth+Vector2(-140*distance,(-70+i*36)*distance),amount)
		parchment(pos,minf(1,amount)*PI+.48*depth,.62+.25*amount)

func twin(eraser: bool):
	var n := ERASER if eraser else SCRIBE
	var rip := wave if key == "rip" else 0.0
	var grief: float = smoothstep(.27,.74,a.u) if key == "rip" else 1.0 if a.phase == 2 else 0.0
	var stab := strike if key in ["hit","finish","sentence","cleave","advance"] else 0.0
	var cut := combo(4) if key == "slash" else 0.0
	var ink := wave if key in ["accuse","steal"] else 0.0
	var protect := wave if key == "protect" else 0.0
	var drive := maxf(stab,cut)
	var body := Vector2(10-25*drive-8*grief+12*wind+24*hit,-186+4*breathe+17*drive-9*protect+80*drop)
	var face := body+Vector2(-22,-4+4*drag+13*rip)
	var book := body+Vector2(-76+36*rip-15*grief,66-18*protect+4*drag-41*rip-16*drop)
	var far := book+Vector2(14-30*grief,14)
	var back := arm(n,false,body+Vector2(-27,5),body+Vector2(-44,77-28*rip),far,20,1.01)
	robe(n,body,136)
	hood(n,face,112,.03*drag-.07-.24*rip+.26*hit-.28*drop-.13*drive)
	if grief < 1:
		page(book,-.15+.06*drag,.76*(1-grief))
	if grief > 0:
		parchment(far+Vector2(-10,-8),.48+.16*drag,grief)
	finish_grip(n,false,far,back)
	var grip := body+Vector2(15-70*drive-18*ink-41*rip+46*grief*rip,76-28*drive-21*wind-31*rip+3*drag-24*drop)
	var front := arm(n,true,body+Vector2(36,4),body+Vector2(64-27*drive,71-13*rip),grip,21,1.06)
	if eraser:
		var angle := .04-.11*ink-1.36*drive+.32*wind+.21*rip+.06*drag
		blade(grip,angle,102,Color("d9957c"))
		sweep(grip,-3.18,-1.86,99,BLOOD,drive)
	else:
		var angle := .66+.81*drive-.29*wind+.04*drag-.45*rip
		feather(grip,angle,IVORY)
		sweep(grip,1.98,3.04,52,GOLD,drive)
	finish_grip(n,true,grip,front)
	if ink:
		var origin := far+Vector2(-36,-19)
		flare(origin,37,ink,BLOOD if not eraser else VENOM)
		parchment(origin,ink*.24,ink)
	if protect: flare(book,71,protect,GLOW)
	if key in ["sentence","advance"]: flare(far,48,follow,GLOW)
	if key == "finish": pages(grip+Vector2(-46,8),follow,LEATHER)
	if rip: pages(book,rip,BLOOD)
