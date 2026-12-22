extends Control

# Composant provisoire autonome. Seul le modèle public est accessible ici.
signal node_requested(id: String)
signal node_hovered(id: String)
const GOLD = Color("ffce7d")
const PAPER = Color("e9e1c6")
const INK = Color("111f26")
const LORA = preload("res://veille_visuals/Lora_700Bold.ttf")
const LINES = {"available":GOLD,"visible":Color("b9c3b5"),"traveled":Color("c28f55"),
	"closed":Color("354448"),"fog":Color("78898b")}
var model: Dictionary
var locations := {}
var hover := ""
var zoom := false
var targets := {}

func toggle_zoom() -> void:
	zoom = not zoom
	present_map(model)

func present_map(value: Dictionary) -> void:
	if hover != "": highlight("")
	model = value
	for child in get_children():
		remove_child(child)
		child.queue_free()
	locations.clear()
	targets.clear()
	clip_contents = true
	var pitch: float = (size.y-88)/model.total_steps
	var base := size.y-32
	if zoom:
		pitch *= 1.7
		base += clampf(pitch*model.step-size.y*0.34,0,pitch*model.total_steps-size.y+88)
	for node in model.nodes:
		var pos := Vector2(size.x*node.x,base-pitch*node.rank)
		locations[node.id] = pos
		if pos.y < 20 or pos.y > size.y-20: continue
		if node.state in ["closed","fog"] and node.icon != "boss": continue
		var b := Button.new()
		b.name = "Route_"+node.id
		b.size = Vector2(48,minf(40,pitch-1))
		b.position = pos-b.size/2
		var title: String = model.boss_label if node.icon == "boss" else node.label
		b.tooltip_text = title + ("\n"+node.hint if node.has("hint") else "")
		b.accessibility_name = title
		for key in ["normal","focus","pressed","hover","hover_pressed","disabled"]:
			b.add_theme_stylebox_override(key,StyleBoxEmpty.new())
		if node.state == "available":
			b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			b.pressed.connect(node_requested.emit.bind(node.id))
			b.focus_entered.connect(highlight.bind(node.id))
			b.focus_exited.connect(highlight.bind(""))
		else:
			b.focus_mode = Control.FOCUS_NONE
		b.mouse_entered.connect(highlight.bind(node.id))
		b.mouse_exited.connect(highlight.bind(""))
		targets[node.id] = b
		add_child(b)
	queue_redraw()

func highlight(id: String) -> void:
	hover = id
	node_hovered.emit(id)
	queue_redraw()

func _draw() -> void:
	if model.is_empty(): return
	draw_rect(Rect2(Vector2.ZERO,size),Color("122329"))
	draw_rect(Rect2(Vector2.ONE*6,size-Vector2.ONE*12),Color("625944"),false,1)
	draw_rect(Rect2(Vector2.ONE*10,size-Vector2.ONE*20),Color("403f34"),false,1)
	for edge in model.edges:
		var a: Vector2 = locations[edge.from]
		var b: Vector2 = locations[edge.to]
		var tint: Color = LINES[edge.state]
		if edge.state in ["available","traveled"]:
			draw_line(a,b,tint,3,true)
		else:
			draw_dashed_line(a,b,tint,1.6,5)
	var fog_height := 0.0
	for n in model.nodes:
		if n.state == "fog" and n.icon != "boss": fog_height = maxf(fog_height,locations[n.id].y+22)
	if fog_height > 12:
		for i in 30:
			var top := 11+(fog_height-11)*i/30
			draw_rect(Rect2(11,top,size.x-22,(fog_height-11)/30+0.5),Color(0.55,0.66,0.70,0.18*(1.0-i/35.0)))
	if not zoom: draw_string(LORA,Vector2(0,30),model.boss_label,HORIZONTAL_ALIGNMENT_CENTER,size.x,17,PAPER)
	for n in model.nodes:
		var p: Vector2 = locations[n.id]
		if n.icon == "unknown":
			draw_circle(p,6,INK)
			draw_circle(p,6,LINES[n.state],false,1.8,true)
			continue
		var c := PAPER
		if n.state == "available": c = GOLD
		if n.state == "visited": c = LINES.traveled
		if hover == n.id: c = Color.WHITE
		var r := 16 if n.state in ["available","current"] or n.icon=="boss" else 14
		if n.state in ["current","available"] or hover == n.id:
			draw_circle(p,r+3,c,false,1.5,true)
			if n.state == "current": draw_circle(p+Vector2(-25,0),3,PAPER)
		draw_circle(p,r,Color("672e34") if n.icon=="boss" else Color("503720") if n.state=="available" else INK)
		draw_circle(p,r,c,false,1.6,true)
		glyph(self,n.icon,p,c)
		if n.has("hint"):
			draw_arc(p+Vector2(20,0),5,0,TAU,16,GOLD,2,true)
		if n.state == "visited": draw_line(p+Vector2(-12,10),p+Vector2(12,-10),c,2,true)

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
