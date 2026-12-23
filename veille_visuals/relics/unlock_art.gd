extends RefCounted
## Tailles originales sur le même support que les douze gravures de l’abbaye.
## Le support fournit ses outils de dessin et les encres communes.

static func paint(c, key: String) -> bool:
	match key:
		"watch_gauntlet": _gauntlet(c)
		"rampart_spur": _spur(c)
		"vigil_inkwell": _inkwell(c)
		"fourth_seal": _seal(c)
		"gold_tooth": _tooth(c)
		"gravedigger_shovel": _shovel(c)
		"mortician_needle": _needle(c)
		_: return false
	return true

# Gantelet d’armure vide posé à plat, pouces et doigts en lames articulées.
static func _gauntlet(c) -> void:
	c.p(c.SLATE,[28,55,63,48,82,83,55,94,22,87],2.8)
	c.p(c.SILVER,[30,56,47,59,40,87,25,84])
	c.p(c.SEA,[47,59,59,59,70,86,52,91])
	c.p(c.GOLD,[23,78,53,84,78,76,82,84,54,94,22,87],2.1)
	c.l([27,81,53,87,77,79],c.IVORY,1.8)
	c.jewel(52,76,9,c.RED,c.WINE)
	# Quatre doigts d’acier étagés derrière les métacarpes.
	for spec in [[25,19],[37,11],[49,6],[61,13]]:
		var x: int = spec[0]
		var y: int = spec[1]
		c.p(c.SLATE,[x,48,x-4,y+6,x,y,x+7,y+1,x+10,y+6,x+12,45],2.1)
		c.p(c.SILVER,[x-3,y+6,x,y+1,x+6,y+2,x+7,y+5,x+3,y+6,x+5,39,x+1,43])
		c.l([x,y+4,x+5,y+3],c.IVORY,1.8)
		for j in 2:
			var v := y+9+j*8
			c.l([x-2+j,v,x+4,v-2,x+9+j,v],c.BLACK,1.7)
			c.l([x,v+2,x+4,v],c.IVORY,1.2)
	c.p(c.SILVER,[33,53,22,34,13,33,9,40,18,56,30,65],2.6)
	c.p(c.SLATE,[13,44,21,41,30,55,26,61,20,55])
	c.l([15,48,24,43],c.BLACK,1.8)
	c.p(c.SLATE,[21,39,32,32,45,29,61,28,76,36,70,59,49,70,29,63],2.6)
	c.p(c.SILVER,[23,40,35,33,51,31,63,31,72,35,52,42,37,41,43,64,30,60])
	c.p(c.IVORY,[24,40,36,34,56,31,44,35,31,41,34,53])
	c.p(c.SEA,[52,43,73,38,68,53,48,64])
	for x in [32,44,56,68]: c.circ(x,39-absf(x-50)*.12,2.9,c.GOLD,1.5)
	c.p(c.GOLD,[27,54,48,60,71,49,72,57,49,69,29,62],2)
	c.l([30,56,48,62,69,52],c.IVORY)
	c.glint(41,13,5)

# Lanière en U, col de cygne et molette étoilée sur son axe.
static func _spur(c) -> void:
	c.p(c.COPPER,[10,26,16,19,26,20,32,42,42,48,54,46,68,16,77,11,87,20,69,58,56,65,34,64,19,53],3)
	c.p(c.GOLD,[12,26,17,21,24,22,29,44,39,51,56,49,72,16,78,14,82,18,64,54,51,59,38,58,24,50])
	c.l([16,28,19,24,26,45,34,51],c.IVORY,1.9)
	c.l([60,46,74,18,79,16],c.IVORY,2)
	c.circ(20,29,4,c.TEAL,1.6)
	c.circ(78,21,4,c.TEAL,1.6)
	for i in 4: c.l([60+2*i,48-4*i,64+2*i,48-4*i],c.COPPER,1.3)
	c.p(c.SILVER,[36,56,46,51,58,53,57,59,62,66,72,68,67,78,53,75,44,66],2.4)
	c.p(c.SLATE,[41,57,50,61,57,70,67,71,64,76,54,73,45,64])
	c.l([46,54,53,55,55,64],c.IVORY,1.8)
	var star := []
	for i in 16:
		var d := Vector2.from_angle(i*TAU/16.0)* (23 if i%2 == 0 else 10)
		star.append_array([69+d.x,71+d.y])
	c.p(c.GOLD,star,2.1)
	for i in 8:
		var d := Vector2.from_angle(i*TAU/8)
		var t := d.orthogonal()*3
		c.p(c.IVORY,[69+d.x*20,71+d.y*20,69,71,69+d.x*9+t.x,71+d.y*9+t.y])
	c.circ(69,71,8,c.COPPER,2.1)
	c.circ(69,71,4,c.TEAL,1.7)
	c.glint(68,49,5)

# Verre taillé et plume d’oie. Le bec descend dans l’encre violette.
static func _inkwell(c) -> void:
	var violet := Color("7343ac")
	var lilac := Color("ddb8ff")
	c.p(c.SEA,[12,62,28,50,57,50,72,62,68,85,52,93,25,91,13,84],2.7)
	c.p(c.TEAL,[14,64,28,53,54,52,69,63,54,70,30,69])
	c.p(c.ICE,[15,63,27,55,31,67,23,82,17,79])
	c.p(violet,[24,84,30,69,54,70,64,82,52,89,32,88])
	c.p(c.BLACK,[31,73,49,72,57,84,31,85])
	c.l([14,64,29,69,53,70,71,63],c.BLACK,2)
	c.l([55,72,64,83,66,71],c.SILVER,1.7)
	c.p(c.COPPER,[23,46,60,46,59,58,51,64,29,62,23,57],2)
	c.oval(41,47,20,7,c.GOLD,2.2)
	c.oval(41,47,14,4,c.BLACK)
	c.l([26,54,32,57,48,58],c.GOLD,2.8)
	c.jewel(41,79,9,lilac,violet)
	c.p(violet,[43,45,44,32,50,24,53,29,55,19,65,12,71,15,70,10,91,5,88,19,80,23,86,24,76,34,66,35,71,37,61,43],2.6)
	c.p(lilac,[45,41,46,33,50,27,54,33,57,21,65,14,73,18,73,12,88,7,65,25])
	c.p(c.WINE,[52,43,61,36,63,37,67,37,60,41])
	c.l([39,49,52,35,68,22,85,10],c.BLACK,3.8)
	c.l([39,49,52,35,68,22,85,10],c.GOLD,1.9)
	c.glint(18,64,7)
	c.glint(69,14,5)

# Quatre cristaux, imprimés dans une pastille irrégulière de cire vive.
static func _seal(c) -> void:
	c.p(c.SEA,[27,59,47,63,67,53,83,89,64,82,60,95,48,72,36,94,31,80,14,88],2.6)
	c.p(c.TEAL,[20,83,35,63,41,64,32,78])
	c.l([61,64,70,80,79,85],c.ICE)
	c.p(c.WINE,[16,18,28,16,41,7,52,10,63,7,70,14,82,19,82,28,89,42,84,50,86,61,73,65,69,76,55,74,41,81,30,74,16,70,17,63,8,57,13,45,9,36,16,28],2.7)
	c.p(c.RED,[16,43,17,24,31,16,41,10,54,14,62,11,70,19,80,22,78,28,85,42,78,51,76,61,62,67,49,68,36,72,20,61])
	c.circ(49,42,29,c.GOLD,2)
	c.circ(49,42,25,c.WINE,1.8)
	for i in [0,1,2,3]:
		var d := Vector2.from_angle(i*PI*.5)
		var a := Vector2(49,42)+d*14
		c.jewel(a.x,a.y,8,c.ICE if i == 3 else c.GOLD,c.TEAL if i == 3 else c.COPPER)
		c.l([49+d.x*5,42+d.y*5,49,42],c.GOLD,1.5)
	c.glint(49,42,7)
	c.glint(49,24,6,c.ICE)
	c.glint(27,22,4)
	c.circ(85,70,3,c.RED,1)
	c.circ(14,14,2,c.RED,1)

# Couronne d’or bosselée sur une molaire ivoire à deux racines.
static func _tooth(c) -> void:
	c.p(c.SILVER,[20,38,72,27,77,43,69,60,68,83,62,94,57,92,50,67,45,62,40,65,33,83,27,88,23,80,24,65,22,55],2.8)
	c.p(c.IVORY,[24,49,68,42,62,55,59,73,61,89,52,64,46,58,38,61,28,82,28,65])
	c.p(c.SLATE,[70,45,75,44,68,59,66,82,62,90,63,70])
	c.l([31,61,34,58,35,53],c.COPPER,1.3)
	c.l([54,52,59,55,58,62],c.COPPER,1.3)
	c.p(c.COPPER,[16,46,12,32,15,19,26,11,35,10,49,14,65,7,76,11,85,24,81,39,75,50,59,46,48,52,32,47,23,55],2.9)
	c.p(c.GOLD,[18,45,14,32,18,19,27,13,37,13,48,17,66,10,76,15,80,24,70,40,58,38,47,48,34,42,24,49])
	c.p(c.IVORY,[15,32,21,19,27,14,36,14,43,18,31,19,24,26,21,40])
	c.p(c.IVORY,[50,18,65,11,73,15,64,16,56,24])
	c.p(c.COPPER,[34,19,48,22,57,17,51,24,49,37,45,24])
	c.p(c.RUST,[77,20,81,25,78,38,74,45,61,43,70,39])
	for i in 4: c.l([27+i*4,41-i,30+i*4,37-i],c.COPPER,1.2)
	c.glint(70,15,11)
	c.glint(20,31,6)
	c.glint(87,47,5)

# Pelle à fer large, douille rivetée et poignée évidée.
static func _shovel(c) -> void:
	c.p(c.COPPER,[29,62,69,21,77,29,37,70],2.5)
	c.l([34,59,68,25],c.GOLD,2.1)
	c.l([43,56,67,33],c.RUST,1.3)
	c.p(c.GOLD,[62,30,60,22,68,9,74,5,94,25,90,31,77,39,69,38],2.6)
	c.p(c.RUST,[65,26,73,14,85,26,74,34],1.7)
	c.p(c.SEA,[67,26,74,18,82,26,74,31])
	c.p(c.COPPER,[66,11,72,5,94,26,89,32],2.2)
	c.l([70,10,89,28],c.IVORY)
	c.p(c.SLATE,[6,93,9,67,28,43,57,72,34,90],2.7)
	c.p(c.SILVER,[8,91,12,68,28,46,39,56,31,61,23,76])
	c.p(c.SEA,[10,91,36,71,45,62,54,72,33,87])
	c.p(c.IVORY,[8,90,11,69,24,53,16,70])
	c.p(c.SILVER,[9,91,23,85,33,83,53,70,55,73,34,89])
	c.p(c.SLATE,[19,80,32,59,38,54,46,42,57,53,45,62,40,69],2)
	c.l([22,77,45,53],c.SILVER,1.6)
	c.p(c.GOLD,[40,48,46,42,57,53,51,59],2)
	c.circ(45,57,2.2,c.IVORY,1)
	c.l([62,29,71,38],c.BLACK,5)
	c.l([62,29,71,38],c.GOLD,2.7)
	c.glint(32,88,5)

# Le fil de deuil passe dans le chas et revient autour de l’acier.
static func _needle(c) -> void:
	var loop := [78,22,68,14,52,11,35,16,20,28,14,43,20,56,34,61,64,54,79,56,85,65,81,79,71,86,54,87,38,82,30,75]
	c.l(loop,c.BLACK,6.2)
	c.l(loop,c.RED,3.5)
	c.l([18,52,27,58,35,59,53,55],c.GOLD,1.1)
	c.l([83,68,79,78,70,84,56,85],c.GOLD,1.1)
	c.p(c.SILVER,[7,94,27,66,63,24,77,9,85,6,92,9,94,17,89,25,70,39,31,77],2.4)
	c.p(c.IVORY,[10,90,64,25,79,10,85,7,88,9,76,16,34,66])
	c.p(c.SLATE,[13,89,63,39,83,27,92,13,92,20,88,25,68,39])
	c.p(c.BLACK,[65,34,79,15,85,12,88,17,84,23])
	c.l([58,31,67,41],c.COPPER,2.4)
	c.l([55,35,64,44],c.GOLD,2)
	c.l([79,21,89,37,88,46,82,48,76,41,74,33],c.BLACK,6)
	c.l([79,21,89,37,88,46,82,48,76,41,74,33],c.RED,3.6)
	c.l([80,22,87,36],c.GOLD,1.1)
	c.glint(47,49,9)
	c.glint(27,71,4)
	c.glint(86,8,6)
