extends "res://src/route_chart.gd"

# Tracé de secours sans textures du registre. La navigation et la projection
# sont communes aux deux versions de la carte.
const GOLD = Color("ffce7d")
const PAPER = Color("e9e1c6")
const INK = Color("111f26")
const LORA = preload("res://veille_visuals/Lora_700Bold.ttf")
const LINES = {"available":GOLD,"visible":Color("b9c3b5"),"traveled":Color("c28f55"),
	"closed":Color("354448"),"fog":Color("78898b")}

func _draw_map() -> void:
	if model.is_empty(): return
	draw_rect(Rect2(Vector2.ZERO,Vector2(field,size.y)),Color("122329"))
	draw_rect(Rect2(Vector2.ONE*6,Vector2(field,size.y)-Vector2.ONE*12),Color("625944"),false,1)
	draw_rect(Rect2(Vector2.ONE*10,Vector2(field,size.y)-Vector2.ONE*20),Color("403f34"),false,1)
	for edge in model.edges:
		var a: Vector2 = coords[edge.from]
		var b: Vector2 = coords[edge.to]
		var tint: Color = LINES[edge.state]
		if edge.state in ["available","traveled"]:
			draw_line(a,b,tint,3,true)
		else:
			draw_dashed_line(a,b,tint,1.6,5)
	var fog_height := 0.0
	for n in model.nodes:
		if n.state == "fog" and n.icon != "boss": fog_height = maxf(fog_height,coords[n.id].y+gap*(1.5-reveal))
	if fog_height > 18:
		var lip := fog_height+sin(mist_time*.53)*6.0
		var bottom := minf(size.y-10,lip)
		var upper := Color(.64,.77,.82,.21)
		var lower := Color(upper,upper.a * (1.0 - bottom/lip))
		draw_polygon(PackedVector2Array([Vector2(11,11),Vector2(field-11,11),
			Vector2(field-11,bottom),Vector2(11,bottom)]),PackedColorArray([upper,upper,lower,lower]))
	if not zoom: draw_string(LORA,Vector2(0,30),model.boss_label,HORIZONTAL_ALIGNMENT_CENTER,field,17,PAPER)
	for n in model.nodes:
		var p: Vector2 = coords[n.id]
		if n.icon == "unknown":
			draw_circle(p,8 if zoom else 6,INK)
			draw_circle(p,8 if zoom else 6,LINES[n.state],false,1.8,true)
			continue
		var c := PAPER
		if n.state == "available": c = GOLD
		if n.state == "visited": c = LINES.traveled
		if hot == n.id: c = Color.WHITE
		var r := 21 if zoom else 13
		if n.state in ["current","available"] or hot == n.id:
			draw_circle(p,r+3,c,false,1.5,true)
			if n.state == "current": draw_circle(p+Vector2(-r-10,0),5,PAPER)
		draw_circle(p,r,Color("672e34") if n.icon=="boss" else Color("503720") if n.state=="available" else INK)
		draw_circle(p,r,c,false,1.6,true)
		_draw_symbol(n.icon,p,29 if zoom else 18,c)
		if n.has("hint"):
			draw_arc(p+Vector2(r+7,0),5,0,TAU,16,GOLD,2,true)
		if n.state == "visited": draw_line(p+Vector2(-12,10),p+Vector2(12,-10),c,2,true)

func _draw_symbol(icon: String, p: Vector2, side: float, tint: Color) -> void:
	draw_set_transform(p,0,Vector2.ONE*side/20)
	glyph(self,icon,Vector2.ZERO,tint)
	draw_set_transform(Vector2.ZERO)

static func glyph(canvas: Control, icon: String, p: Vector2, c: Color) -> void:
	var strokes := []
	match icon:
		"unknown":
			canvas.draw_circle(p,5,c,false,1.6,true)
		"event":
			canvas.draw_string(LORA,p+Vector2(-10,7),"?",HORIZONTAL_ALIGNMENT_CENTER,20,20,c)
		"combat":
			strokes = [[-7,-7,7,7],[7,-7,-7,7],[-7,2,-2,7],[7,2,2,7]]
		"boss": strokes = [[-8,-5,-4,0,0,-8,4,0,8,-5,6,5,-6,5,-8,-5],[-6,8,6,8]]
		"start": strokes = [[-3,8,-3,-1,3,-1,3,8,-3,8],[0,-4,-1,-6,1,-9]]
		"rest": strokes = [[-7,6,7,9],[7,6,-7,9],[0,4,-5,1,-6,-5,-2,-2,1,-9,5,-2,4,2,0,4]]
		"shrine","secret":
			strokes = [[-7,8,-7,-2,0,-9,7,-2,7,8,-7,8],[0,6,0,0]]
			if icon == "secret": canvas.draw_circle(p,3,c)
		"shop": strokes = [[-4,-8,4,-8,2,-4,7,2,6,6,0,8,-6,6,-7,2,-2,-4,-4,-8],[-4,-4,4,-4],[0,0,0,5],[-2,2,2,2]]
		"elite": strokes = [[-6,3,-9,-8,-4,-4,4,-4,9,-8,6,3,3,4,3,8,-3,8,-3,4,-6,3],[-4,-1,-2,1],[4,-1,2,1]]
		"miniboss": strokes = [[-6,7,-7,-6,-3,-3,0,-9,3,-3,7,-6,6,7,0,9,-6,7],[-4,0,4,0],[0,0,0,6]]
	for stroke in strokes:
		var points := PackedVector2Array()
		for i in range(0,stroke.size(),2):
			points.append(p+Vector2(stroke[i],stroke[i+1]))
		canvas.draw_polyline(points,c,1.8,true)
