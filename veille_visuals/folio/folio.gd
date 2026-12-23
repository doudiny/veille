extends Control

# Reliquaire B du relais. Le bouton reste seul responsable des interactions.
const FONT = preload("../Lora_700Bold.ttf")
const Depart = preload("depart/index.gd")
const Warrior = preload("guerrier/index.gd")
const Motifs = preload("motifs.gd")
const LIGHT = Color("ffedc9")
const GOLD = Color("e6b95e")
const METAL = Color("927449")
const NAVY = Color("101923")
const JADE = Color("175645")
const PALETTE = {
	"Guerrier": [Color("8f332a"), Color("ee8d6e")],
	"Reliquaire": [Color("66437e"), Color("c5a0ee")],
	"Pilleur": [Color("525f2f"), Color("bccb7d")],
	"Peuple": [Color("196667"), Color("80d6ca")],
	"Malédiction": [Color("124755"), Color("72dcce")]
}

var model := {}
var art_kind := "fallback"
var mark := false
var minimum := 100
var layout_ok := true

var backing := Control.new()
var image_layer := Control.new()
var letters := Control.new()
var w: float
var h: float
var dark: Color
var light: Color
var title_lines := PackedStringArray()

func _init() -> void:
	name = "Folio"
	clip_contents = true
	mouse_filter = MOUSE_FILTER_IGNORE
	focus_mode = FOCUS_NONE
	for layer in [backing,image_layer,letters]:
		add_child(layer)
		layer.mouse_filter = MOUSE_FILTER_IGNORE
		layer.focus_mode = FOCUS_NONE
		layer.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	backing.draw.connect(frame)
	image_layer.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	image_layer.draw.connect(picture)
	letters.draw.connect(details)
	resized.connect(refresh)

func present_card(snapshot: Dictionary, variant: int = 1, selected := false) -> void:
	assert(variant == 1)
	model = snapshot.duplicate(true)
	mark = selected
	var colors: Array = PALETTE.get(model.source, PALETTE.Peuple)
	dark = colors[0]
	light = colors[1]
	var art := illustration(model.id,model.source)
	art_kind = art.kind
	var texture: Texture2D = art.texture
	model.art = texture
	model.region = Rect2(Vector2.ZERO, texture.get_size()) if texture else Rect2()
	model.dark = dark
	model.light = light
	model.dye = dark
	refresh()

# Même texture ou motif pour la main, les offres, le deck et le bilan.
static func illustration(key: String, source := "") -> Dictionary:
	var texture: Texture2D = Depart.IMAGES.get(key)
	var kind: String
	if texture != null:
		kind = "depart"
	elif key in ["curse.drowned", "curse.numb", "curse.omen", "curse.greed"]:
		kind = "souvenir"
	elif Motifs.Mastery.EMBLEMS.has(key):
		kind = Motifs.Mastery.EMBLEMS[key]
	elif Motifs.Rogue.KINDS.has(key):
		kind = Motifs.Rogue.KINDS[key]
	elif key.begins_with("mage."):
		kind = "reliquaire"
	else:
		texture = Warrior.illustration(key)
		kind = "guerrier" if Warrior.IMAGES.has(key) else "fallback"
		if texture == null and source == "Guerrier":
			texture = Warrior.FALLBACK
	return {"texture":texture, "kind":kind}

func set_marked(active: bool) -> void:
	if mark == active: return
	mark = active
	letters.queue_redraw()

func refresh() -> void:
	w = size.x
	h = size.y
	layout_ok = true
	minimum = 100
	title_lines.clear()
	if model.is_empty() or w < 1 or h < 1: return
	title_lines = _lines(model.title,FONT,w*.912)
	for layer in [backing,image_layer,letters]: layer.queue_redraw()

func poly(layer: Control, points: Array, color: Color) -> void:
	var path := PackedVector2Array()
	for i in range(0,points.size(),2): path.append(Vector2(points[i],points[i+1]))
	layer.draw_colored_polygon(path,color)

func bar(layer: Control, x: float, y: float, x2: float, y2: float, color: Color, width := 1.0) -> void:
	layer.draw_line(Vector2(x,y),Vector2(x2,y2),color,width,true)

func lozenge(layer: Control, x: float, y: float, r: float, color: Color) -> void:
	poly(layer,[x-r,y,x,y-r*1.23,x+r,y,x,y+r*1.23],color)

func arch(inset: float, top: float, bottom: float, color: Color) -> void:
	var a := PackedVector2Array([Vector2(inset,bottom)])
	for j in 33:
		var t: float = j/16.0-1
		a.append(Vector2(w*.5+t*(w*.5-inset),top+(bottom-top)*(.5*absf(t)+.5*pow(absf(t),4))*.77))
	a.append(Vector2(w-inset,bottom))
	backing.draw_colored_polygon(a,color)

func frame() -> void:
	if title_lines.is_empty(): return
	var u := w/172.0
	var metal := GOLD if model.rarity == 3 else METAL
	var b := 9*u
	poly(backing,[0,b,b,0,w-b,0,w,b,w,h-b,w-b,h,b,h,0,h-b],metal)
	poly(backing,[2,b+1,b+1,2,w-b-1,2,w-2,b+1,w-2,h-b-1,w-b-1,h-2,b+1,h-2,2,h-b-1],NAVY)
	for j in [1,-1]:
		var col: float = w*.5+(w*.5-6*u)*j
		bar(backing,col,h*.24,col,h*.91,Color(metal,.76),u)
		lozenge(backing,col,h*.22,2.8*u,metal)
	arch(10*u,4*u,h*.54,metal)
	arch(12*u,7*u,h*.54,dark)
	for side in [-1,1]:
		var x: float = w*.5+side*(w*.5-13*u)
		bar(backing,w*.5,h*.10,x,h*.47,Color(light,.62),1.5*u)
		bar(backing,w*.5,h*.24,x,h*.31,Color(light,.58),1.6*u)
		bar(backing,x,h*.36,x,h*.536,GOLD,2*u)
		lozenge(backing,x,h*.36,3.3*u,GOLD)
	backing.draw_circle(Vector2(w*.5,h*.295),h*.175,Color(light,.72))
	bar(backing,w*.5,h*.053,w*.5,h*.53,Color(metal,.8),1.5*u)
	lozenge(backing,w*.5,h*.056,4*u,GOLD)

func picture() -> void:
	if title_lines.is_empty(): return
	var base := h*.55 - (10 if title_lines.size() == 2 else 0)
	var side := minf(w*.78,base-h*.04)
	var rect := Rect2((w-side)/2,base-side,side,side)
	if model.art:
		image_layer.draw_texture_rect_region(model.art,rect,model.region)
	else:
		Motifs.paint(image_layer,rect,art_kind,model.rarity)
	if model.get("disabled",false):
		var b := 9*w/172
		poly(image_layer,[0,b,b,0,w-b,0,w,b,w,h*.54,0,h*.54],Color(NAVY,.44))

# Quand la carte devient étroite, privilégier deux lignes équilibrées à un
# corps minuscule. Une condensation résiduelle conserve le texte intégral.
func _lines(text: String, font: Font, width: float) -> PackedStringArray:
	var lines := PackedStringArray([text])
	var best := font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,11).x
	if best <= width: return lines
	for i in text.length():
		if text[i] != " ": continue
		var left := text.left(i)
		var right := text.substr(i+1)
		var widest := maxf(font.get_string_size(left,HORIZONTAL_ALIGNMENT_LEFT,-1,11).x,
			font.get_string_size(right,HORIZONTAL_ALIGNMENT_LEFT,-1,11).x)
		if widest < best:
			best = widest
			lines = PackedStringArray([left,right])
	return lines

func label(text: String, x: float, y: float, width: float, fs: float, color: Color,
		align := HORIZONTAL_ALIGNMENT_CENTER, serif := true) -> void:
	if text.is_empty(): return
	var font: Font = FONT if serif else get_theme_default_font()
	var pt := maxi(11,roundi(fs))
	while pt > 11 and font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,pt).x > width:
		pt -= 1
	minimum = mini(minimum,pt)
	var actual := font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,pt).x
	var sx := minf(1.0,width/maxf(actual,1.0))
	var baseline := roundf(y+(font.get_ascent(pt)-font.get_descent(pt))*.5)
	var start := x if align == HORIZONTAL_ALIGNMENT_LEFT else x+(width-actual*sx)*.5
	if start < -.5 or start+actual*sx > w+.5 or baseline < 0 or baseline > h:
		layout_ok = false
	letters.draw_set_transform(Vector2(roundf(start),baseline),0,Vector2(sx,1))
	letters.draw_string(font,Vector2.ZERO,text,HORIZONTAL_ALIGNMENT_LEFT,-1,pt,color)
	letters.draw_set_transform(Vector2.ZERO)

func seal() -> void:
	var u := maxf(.87,w/172.0)
	var a := 18*u
	var x := a+3*u
	var y := a+3*u
	poly(letters,[x-a,y-a,x+a,y-a,x+a,y+.36*a,x,y+1.15*a,x-a,y+.36*a],GOLD)
	a -= 2*u
	poly(letters,[x-a,y-a,x+a,y-a,x+a,y+.31*a,x,y+a,x-a,y+.31*a],NAVY)
	label(str(model.get("cost_label",model.cost)),0,y-1.3*u,x*2,23*u,LIGHT)
	if model.upgraded:
		var rad := 13*u
		var cx := w-rad-4*u
		var cy := rad+5*u
		lozenge(letters,cx,cy,rad,LIGHT)
		lozenge(letters,cx,cy,rad-1.5*u,JADE)
		bar(letters,cx-5*u,cy,cx+5*u,cy,LIGHT,2.6*u)
		bar(letters,cx,cy-5*u,cx,cy+5*u,LIGHT,2.6*u)

func details() -> void:
	if title_lines.is_empty(): return
	var u := w/172.0
	var f := minf(h/202.0,w/148.0)
	var accent := GOLD if model.rarity == 3 else light
	var lift := 10 if title_lines.size() == 2 else 0
	poly(letters,[6*u,h*.506-lift,w*.5,h*.535-lift,w-6*u,h*.506-lift,w-6*u,h*.625,w*.5,h*.653,6*u,h*.625],METAL)
	poly(letters,[7*u,h*.514-lift,w*.5,h*.543-lift,w-7*u,h*.514-lift,w-7*u,h*.618,w*.5,h*.645,7*u,h*.618],Color("202938"))
	if lift > 0:
		label(title_lines[0],7*u,h*.579-12,w-14*u,12,LIGHT)
		label(title_lines[1],7*u,h*.579+1,w-14*u,12,LIGHT)
	else:
		label(model.title,7*u,h*.579,w-14*u,16*f,LIGHT)
	var lines := PackedStringArray([model.hint])
	if not model.get("extra","").is_empty():
		lines.append(model.extra)
	else:
		lines = _lines(model.hint,get_theme_default_font(),w-12*u)
	var tight := lines.size() == 2
	label(model.value,6*u,h*(.707 if tight else .721),w-12*u,(17 if tight else 19)*f,accent)
	for i in lines.size():
		var y := h*((.785 + i*.079) if tight else .826)
		var alert: bool = model.get("disabled",false) or (i == 0 and model.get("sacrifice",0) > 0)
		label(lines[i],6*u,y,w-12*u,maxf(12,13.5*f),Color("ffb298") if alert else LIGHT,HORIZONTAL_ALIGNMENT_CENTER,false)
	var foot := h*.904
	bar(letters,9*u,foot,w-9*u,foot,METAL,u)
	var dy := (foot+h)*.5
	label(model.source,11*u,dy,w-55*u,maxf(11,12*f),accent,HORIZONTAL_ALIGNMENT_LEFT)
	if model.rarity == 0:
		var x := w-18*u
		bar(letters,x-4*u,dy-4*u,x+4*u,dy+4*u,accent,2*u)
		bar(letters,x-4*u,dy+4*u,x+4*u,dy-4*u,accent,2*u)
	for j in model.rarity: lozenge(letters,w-(15+11*j)*u,dy,3.7*u,accent)
	seal()
	if mark:
		var b := 9*u
		letters.draw_polyline(PackedVector2Array([Vector2(2,b),Vector2(b,2),Vector2(w-b,2),
			Vector2(w-2,b),Vector2(w-2,h-b),Vector2(w-b,h-2),Vector2(b,h-2),
			Vector2(2,h-b),Vector2(2,b)]),GOLD,3,true)
