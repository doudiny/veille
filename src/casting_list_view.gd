extends Control
## Consultation des projections déjà fournies par le combat, dans l’ordre de la file.
const Glyphs = preload("res://veille_visuals/spell_glyphs.gd")
const Folio = preload("res://veille_visuals/folio/folio.gd")
const FACE = preload("res://veille_visuals/Lora_700Bold.ttf")
const GOLD := Color("efc987")
const LIGHT := Color("fff1d2")
const WIDTH := 414
const INSET := 4
const HEADER := 26

signal inspected(spell: Dictionary)

class Row extends BaseButton:
	var spell: Dictionary
	var badge_text: String
	var art: Dictionary
	var rank: int
	var accent: Color
	var highlighted := false
	var title: Label
	var delay: Label
	var effect: Label
	var target: Label

	func _init(entry: Dictionary) -> void:
		spell = entry
		badge_text = str(spell.delay)
		name = "CastRow_%d" % spell.instance_id
		accent = Glyphs.tint(spell.id)
		rank = {"common":1,"rare":2,"legendary":3}.get(spell.get("rarity","common"),1)
		art = Folio.illustration(spell.id,"Reliquaire")
		var time := "%d tour%s" % [spell.delay,"s" if spell.delay > 1 else ""]
		if spell.delay == 0: time = "Prêt"
		accessibility_name = "%s · %s · %s · %s" % [spell.name,spell.effect,spell.target,time]
		if not spell.get("detail","").is_empty():
			accessibility_name += "\n"+spell.detail
		tooltip_text = accessibility_name
		title = _label("Title",spell.name,16,LIGHT)
		title.add_theme_font_override("font",FACE)
		title.tooltip_text = tooltip_text
		delay = _label("Delay",time,14,GOLD)
		delay.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		effect = _label("Effect",spell.effect,14,Color("e0edee"))
		target = _label("Target",spell.target,14,accent)
		target.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		mouse_entered.connect(queue_redraw)
		mouse_exited.connect(queue_redraw)
		focus_entered.connect(queue_redraw)
		focus_exited.connect(queue_redraw)

	func _label(key: String, text: String, px: int, color: Color) -> Label:
		var label := Label.new()
		label.name = key
		label.mouse_filter = MOUSE_FILTER_IGNORE
		label.clip_text = true
		label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		label.text = text
		label.add_theme_font_size_override("font_size",px)
		label.add_theme_color_override("font_color",color)
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		add_child(label)
		return label

	func arrange(height: float) -> void:
		size = Vector2(WIDTH-INSET*2,height)
		var top := floorf((height-40)*.5)
		title.position = Vector2(58,top)
		title.size = Vector2(266,21)
		delay.position = Vector2(326,top)
		delay.size = Vector2(72,21)
		# Partager la deuxième ligne selon les deux textes réellement fournis.
		var font := effect.get_theme_font("font")
		var px := 14
		var budget := size.x-58-8-10
		var needed := ceili(font.get_string_size(target.text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x)
		while px > 12 and needed+font.get_string_size(effect.text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x > budget:
			px -= 1
			needed = ceili(font.get_string_size(target.text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x)
		var right := minf(needed+1,budget-92)
		effect.add_theme_font_size_override("font_size",px)
		target.add_theme_font_size_override("font_size",px)
		effect.position = Vector2(58,top+21)
		effect.size = Vector2(budget-right,19)
		target.position = Vector2(size.x-8-right,top+21)
		target.size = Vector2(right,19)
		queue_redraw()

	func _draw() -> void:
		var frame := Rect2(Vector2.ZERO,size)
		draw_rect(frame,Color("314155") if highlighted else Color("152433"))
		if highlighted: draw_rect(frame.grow(-1),accent,false,1.5,true)
		var box := Rect2(6,floorf((size.y-40)*.5),40,40)
		draw_rect(box,Color("31284b"))
		draw_rect(box,Color("9a7650"),false,1)
		if art.texture:
			draw_texture_rect(art.texture,box,false)
		else:
			Folio.Motifs.paint(self,box,art.kind,rank)
		Glyphs.paint(self,Rect2(31,box.position.y+21,21,21),spell.id)
		var badge := box.position+Vector2(7,7)
		draw_circle(badge,8.5,Color("101622"),true,-1,true)
		draw_circle(badge,8.5,GOLD,false,1.2,true)
		draw_string(ThemeDB.fallback_font,badge+Vector2(-10,5),badge_text,HORIZONTAL_ALIGNMENT_CENTER,20,13,GOLD)

var rows: Array[Row] = []
var active: Row
var heading := Label.new()

func _init(spells: Array, capacity: int) -> void:
	name = "CastingList"
	mouse_filter = MOUSE_FILTER_STOP
	heading.name = "Heading"
	heading.mouse_filter = MOUSE_FILTER_IGNORE
	heading.text = "Incantations    ·    %d / %d" % [spells.size(),capacity]
	heading.add_theme_font_override("font",FACE)
	heading.add_theme_font_size_override("font_size",16)
	heading.add_theme_color_override("font_color",GOLD)
	heading.position = Vector2(12,1)
	add_child(heading)
	for spell in spells:
		var row := Row.new(spell)
		row.mouse_entered.connect(_highlight.bind(row))
		row.focus_entered.connect(_highlight.bind(row))
		row.mouse_exited.connect(_leave.bind(row))
		row.focus_exited.connect(_leave.bind(row))
		rows.append(row)
		add_child(row)

# La jauge du peuple le plus petit descend à y = 263. La liste doit aussi
# laisser le bas du champ libre pour l’éventail, même avec quatre entrées.
func place_below(anchor: Rect2) -> void:
	var top := maxf(268,ceilf(anchor.end.y+4))
	var available := 466-top-INSET*2
	heading.visible = available >= rows.size()*46+HEADER
	var header := HEADER if heading.visible else 0
	var line := minf(56,floorf((available-header)/rows.size()))
	size = Vector2(WIDTH,INSET*2+header+rows.size()*line)
	global_position = Vector2(10,top)
	for i in rows.size():
		rows[i].position = Vector2(INSET,INSET+header+i*line)
		rows[i].arrange(line-1)
	queue_redraw()

func _draw() -> void:
	var box := Rect2(Vector2.ZERO,size)
	draw_rect(box,Color("0b1725"))
	draw_rect(box.grow(-.5),Color("bf985f"),false,1)
	if heading.visible:
		draw_line(Vector2(201,13),Vector2(WIDTH-17,13),Color("846c51"),1)
		draw_circle(Vector2(WIDTH-17,13),2.5,GOLD)

func inspect(instance_id: int) -> void:
	for row in rows:
		if row.spell.instance_id == instance_id:
			_highlight(row)
			return

func _highlight(row: Row) -> void:
	if active == row: return
	clear_highlight()
	active = row
	row.highlighted = true
	row.queue_redraw()
	inspected.emit(row.spell)

func _leave(row: Row) -> void:
	if active == row and not row.has_focus() and not row.is_hovered():
		clear_highlight()

func clear_highlight() -> void:
	if not active: return
	active.highlighted = false
	active.queue_redraw()
	active = null
	inspected.emit({})
