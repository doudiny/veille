extends "finale_figures.gd"

# Les trois veilleuses ont un socle et une effigie de cire. Le visage
# appartient à la flamme, qui se sépare de la mèche à l'absorption.
const COLORS = {"candle_father":Color("6bbefa"), "candle_mother":Color("66e3b4"),
	"candle_child":Color("ff7532")}
const HEIGHTS = {"candle_father":130.0, "candle_mother":113.0, "candle_child":84.0}
const SIZES = {"candle_father":1.07, "candle_mother":.93, "candle_child":.73}
const BRONZE = Color("975733")
const COPPER = Color("ecad57")
const SOFT = Color("fff3bf")

func paint(model: String):
	var hue: Color = COLORS[model]
	var size: float = SIZES[model]
	var birth := smoothstep(.06,.84,a.u) if key == "appear" else 1.0
	var absorb := smoothstep(.04,.95,a.u) if key == "absorb" else 0.0
	var act := key in ["strike","shield","mend"]
	var rush := strike if act else 0.0
	var leap := wave if act else 0.0
	var melt := maxf(drop,absorb)
	var rise := (.12+.88*birth)*(1-.86*melt)
	var height: float = HEIGHTS[model]*rise - 8*hit - 7*rush
	var foot := Vector2(0,-28*size)
	var wick := Vector2(size*(2*breathe+13*hit-11*rush+7*wind*(1-melt)),-height)
	var shaft_shade := Color("b58059").lerp(hue,.33)
	var wax_tip := wick+Vector2(0,7)
	if height > -foot.y+12:
		var d := foot-wax_tip
		a.draw_set_transform_matrix(Transform2D(Vector2.RIGHT*size,d/100.0,wax_tip))
		shape(shaft_shade,[-29,0,-15,-6,16,-7,29,-1,27,16,30,49,28,73,31,101,-31,101,-28,40],3)
		shape(CIRE,[-26,-2,1,-4,19,0,22,21,14,14,13,54,5,39,2,86,
			-4,76,-8,94,-11,50,-16,70,-18,19,-22,46,-26,38],1.7)
		line(SOFT,[-24,9,-24,29,-21,42],3.1)
		line(BRONZE,[23,46,24,74,26,83,25,96],2)
		wax(wax_tip,67*size,minf(49*size,height-30),CIRE)
	a.opacity = 1.0-smoothstep(.48,1.0,absorb)
	stand(model,size,hue)
	a.opacity = 1
	var visible_fire := (1.0-smoothstep(.06,.48,drop))*birth
	var pos := wick+Vector2(0,-2)
	var fuel := visible_fire*size
	if key == "absorb":
		var end: Vector2 = a.goal
		pos = Vector2(0,-HEIGHTS[model]).lerp(end,absorb)+Vector2(0,-70*sin(PI*absorb))
		fuel *= 1.0-.95*absorb
		trail(Vector2(0,-HEIGHTS[model]),end,hue,a.u,1.8)
	elif height > -foot.y+12:
		at(wick)
		line(K,[0,7,-2,-5,2,-11],4)
	var swell := 1.0+.044*breathe+.24*rush-.17*hit
	if fuel > .05:
		effigy(model,pos,fuel*swell,hue,.06*drag-.31*rush+.17*hit)
	if a.ink_only: return
	if key == "appear" or key == "death":
		shards(pos,a.u,.65,hue)
	if act:
		var target: Vector2 = a.goal
		trail(pos,target,hue,smoothstep(.29,.87,a.u),2.1)
		if model != "candle_child":
			flare(target,61,a.pulse(.51,.75,.98),hue)
			flare(pos,57,leap,hue)
		else:
			shards(pos,a.u,.77,hue)

func stand(model: String, size: float, hue: Color):
	at(Vector2(0,-1),0,size)
	shape(BRONZE,[-55,0,-50,-8,-34,-11,-25,-19,-34,-24,-46,-45,-36,-40,
		-30,-42,0,-37,37,-41,46,-46,36,-24,25,-18,37,-10,50,-8,56,0],3.5)
	shape(LEATHER,[-37,-36,0,-31,34,-37,29,-25,21,-20,-21,-20,-31,-23])
	line(COPPER,[-50,-4,-30,-8,-21,-15,26,-15,36,-8,48,-5],3)
	line(GLOW,[-36,-37,-26,-34,10,-33,36,-38],2)
	if model == "candle_father":
		for s in [-1,1]:
			a.draw_set_transform(Vector2(0,-1),0,Vector2(s*size,size))
			shape(IRON,[25,-32,27,-66,40,-80,44,-53,60,-67,57,-49,42,-29],3.1)
			line(STEEL,[32,-50,37,-69,40,-49,53,-58],2.4)
			pin(39,-40,4,hue)
	elif model == "candle_mother":
		for s in [-1,1]:
			a.draw_set_transform(Vector2(0,-1),0,Vector2(s*size,size))
			shape(BRONZE,[25,-28,28,-46,36,-60,55,-66,52,-50,46,-44,61,-45,38,-25],3)
			line(GLOW,[33,-34,50,-59],2.6)
			line(GOLD,[27,-29,43,-33,54,-42],2)
	else:
		for s in [-1,1]:
			a.draw_set_transform(Vector2(0,-1),0,Vector2(s*size,size))
			shape(RED,[22,-26,37,-61,42,-51,58,-56,45,-34,32,-22],2.6)
			line(COPPER,[34,-34,49,-52],3)
	at(Vector2(0,-42*size),0,size)
	match model:
		"candle_father":
			shape(COPPER,[-26,-16,-3,-25,22,-16,18,7,7,21,-1,26,-18,12],3)
			shape(hue,[-21,-13,-3,-20,17,-13,13,5,-1,20,-15,9],2)
			shape(Color("30466a"),[-3,-18,14,-12,10,6,-2,17])
			shape(SOFT,[-10,-6,-5,-7,-3,-13,-1,-7,7,-6,-1,-3,-3,11,-5,-3])
		"candle_mother":
			for i in 5:
				at(Vector2(0,-42*size),TAU*i/5,size)
				shape(hue,[-8,-3,-13,-15,-7,-24,0,-27,9,-23,12,-15,7,-2],3)
				line(SOFT,[0,-8,-4,-18],2)
			pin(0,0,10,RED)
		_:
			shape(hue,[-5,-25,14,-24,3,-5,22,-10,-15,26,-9,5,-21,9],3)
			line(SOFT,[-5,-20,-12,1,6,-4,-10,16],3)

func effigy(model: String, p: Vector2, size: float, hue: Color, angle: float):
	if not a.ink_only: glow(p+Vector2(0,-35*size),56*size,hue,.75)
	var curl := 6*sin(t*1.59)+3*cos(t*2.2)
	var shade := hue.darkened(.64)
	at(p,angle,size)
	shape(hue,[-6,1,-26,-14,-34,-35,-29,-49,-27,-32,-16,-62,-18,-48,
		curl,-83,curl+5,-62,11,-49,18,-63,28,-36,25,-26,35,-32,32,-19,19,-5,5,2],3)
	shape(SOFT,[-6,0,-24,-19,-26,-29,-18,-21,-11,-49,-9,-37,curl,-64,8,-46,14,-39,
		17,-47,22,-27,17,-16,27,-21,13,-4])
	match model:
		"candle_father":
			# Sourcils épais et barbe bifide.
			shape(shade,[-22,-34,-11,-49,-13,-41,1,-54,18,-39,16,-16,6,-6,3,-13,-4,-3,
				-15,-14,-16,-22,-24,-31,-15,-29],1.6)
			shape(hue,[-19,-34,-6,-30,-8,-25,-17,-28])
			shape(hue,[-4,-30,12,-36,7,-27,-2,-25])
			line(SOFT,[-14,-17,-9,-21,3,-19,7,-16],2.4)
		"candle_mother":
			shape(shade,[-21,-31,-10,-48,3,-56,18,-43,22,-25,11,-10,9,-22,4,-11,
				-8,-7,-19,-20,-21,-15],2)
			shape(SOFT,[-18,-31,-8,-44,10,-35,7,-22,-6,-11,-15,-16])
			line(K,[-16,-29,-12,-26,-8,-28],2.8)
			line(K,[-6,-27,-3,-25,5,-29],2.8)
			line(hue,[-1,-24,-6,-17],3.4)
		_:
			shape(shade,[-24,-30,-22,-48,-12,-40,-2,-56,3,-44,20,-49,16,-32,
				11,-18,1,-11,-14,-13,-23,-22],2)
			dot(-15,-29,5,GLOW)
			dot(1,-28,7,SOFT)
			line(hue,[-12,-21,-8,-17,-4,-21],2.6)
