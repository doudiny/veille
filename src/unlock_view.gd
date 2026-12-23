extends Control

## Feuillette le reçu dans son ordre d’origine. L’index de lecture reste local.
const Cards = preload("res://src/card_catalog.gd")
const Relics = preload("res://src/relic_catalog.gd")
const Engraving = preload("res://veille_visuals/relics/relic_art.gd")
const Folio = preload("res://veille_visuals/folio/folio.gd")
const Title = preload("res://veille_visuals/Lora_700Bold.ttf")
const SCOPES = {"warrior":"Universel", "mage":"Reliquaire", "rogue":"Cadavres"}
const GRADES = {"common":"commune", "rare":"rare", "legendary":"légendaire"}
const RANKS = {"common":1, "rare":2, "legendary":3}
const PALETTE = {"common":Color("cde1dd"), "rare":Color("94c6ff"), "legendary":Color("ffcf7b")}
const GOLD = Color("f1ca82")
const IVORY = Color("f4efdd")
const MINT = Color("99e0cc")

var scope: String
var catalog: Dictionary
var rewards: Array
var index := 0
var previous: Button
var next: Button
var page: Label
var title: Label
var category: Label
var effect: Label
var art := Control.new()
var relic := Engraving.new()
var illustration := {}
var rank: int
var tint: Color

func open(role: String, entries: Array) -> void:
	name = "UnlockGallery"
	position = Vector2(53,34)
	size = Vector2(366,410)
	mouse_filter = MOUSE_FILTER_IGNORE
	rewards = entries
	catalog = Cards.starting(role)
	scope = SCOPES[role]
	page = _label("RewardPage",Rect2(47,3,272,40),16,MINT)
	previous = _button("PreviousReward","‹","Déblocage précédent",4,-1)
	next = _button("NextReward","›","Déblocage suivant",320,1)
	art.name = "RewardArt"
	art.position = Vector2(116,52)
	art.size = Vector2(134,134)
	art.mouse_filter = MOUSE_FILTER_IGNORE
	art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(art)
	art.draw.connect(_picture)
	relic.size = art.size
	art.add_child(relic)
	title = _label("RewardName",Rect2(0,194,366,32),23,IVORY)
	title.add_theme_font_override("font",Title)
	category = _label("RewardKind",Rect2(0,228,366,24),16,GOLD)
	effect = _label("RewardEffect",Rect2(8,255,350,120),17,Color("dbe9e6"))
	effect.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var hint := _label("RewardHint",Rect2(0,378,366,26),15,MINT)
	hint.text = "Offre possible dès le prochain départ."
	_show(0)

func _label(key:String, rect:Rect2, px:int, color:Color) -> Label:
	var label := Label.new()
	label.name = key
	label.mouse_filter = MOUSE_FILTER_IGNORE
	label.position = rect.position
	label.size = rect.size
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_constant_override("line_spacing",0)
	label.add_theme_font_size_override("font_size",px)
	label.add_theme_color_override("font_color",color)
	add_child(label)
	return label

func _button(key:String, glyph:String, caption:String, x:int, direction:int) -> Button:
	var button := Button.new()
	button.name = key
	button.text = glyph
	button.position = Vector2(x,2)
	button.size = Vector2(42,42)
	button.accessibility_name = caption
	button.tooltip_text = caption
	button.add_theme_font_size_override("font_size",24)
	button.add_theme_color_override("font_color",GOLD)
	button.add_theme_color_override("font_disabled_color",Color("516977"))
	for state in ["normal","hover","pressed","disabled","focus"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color("27434d") if state in ["hover","pressed"] else Color("122732")
		style.border_color = GOLD if state != "disabled" else Color("314553")
		style.set_border_width_all(1)
		style.set_corner_radius_all(4)
		if state == "focus":
			style.draw_center = false
			style.set_expand_margin_all(3)
			style.border_color = IVORY
		button.add_theme_stylebox_override(state,style)
	button.pressed.connect(func(): _show(index+direction))
	add_child(button)
	return button

func _show(at:int) -> void:
	if at < 0 or at >= rewards.size(): return
	index = at
	var entry: Dictionary = rewards[index]
	var id: String = entry.id
	set_meta("reward_id",id)
	page.text = "Déblocage   ·   Niveau %d" % entry.level
	if rewards.size() > 1:
		page.text += "    %d / %d" % [index+1,rewards.size()]
	var focused := previous.has_focus() or next.has_focus()
	previous.visible = rewards.size() > 1
	next.visible = previous.visible
	previous.disabled = index == 0
	next.disabled = index == rewards.size()-1
	if focused and previous.disabled: next.grab_focus()
	elif focused and next.disabled: previous.grab_focus()

	var model: Dictionary
	relic.visible = entry.kind == "relic"
	if relic.visible:
		model = Relics.models[id]
		relic.relic_id = id
		art.set_meta("art_kind",id)
		var grade: String = "commun" if model.rarity == "common" else GRADES[model.rarity]
		category.text = "Artefact %s   ·   Passif   ·   %s" % [grade,scope]
		effect.text = model.effect
	else:
		model = catalog.models.get(id,catalog.get("mastery",{}))
		illustration = Folio.illustration(id)
		art.set_meta("art_kind",illustration.kind)
		var cost := "%d énergie%s" % [model.cost,"s" if model.cost > 1 else ""]
		category.text = "Carte %s   ·   %s" % [GRADES[model.rarity],cost]
		effect.text = model.description
		if id == "mage.c11": effect.text += " " + model.hint + "."
		if id == "mage.r08": effect.text += " Requiert une incantation en attente."
	title.text = model.name
	tint = PALETTE[model.rarity]
	rank = RANKS[model.rarity]
	category.add_theme_color_override("font_color",tint)
	# Les descriptions de maîtrise peuvent occuper six lignes.
	for px in [17,16,15]:
		effect.add_theme_font_size_override("font_size",px)
		if effect.get_line_count()*effect.get_line_height() <= 120: break
	effect.size.y = 120
	art.queue_redraw()
	queue_redraw()

func _picture() -> void:
	if relic.visible: return
	var rect := Rect2(Vector2.ZERO,art.size)
	if illustration.texture:
		art.draw_texture_rect(illustration.texture,rect,false)
	else:
		Folio.Motifs.paint(art,rect,illustration.kind,rank)

func _draw() -> void:
	var center := Vector2(183,119)
	draw_circle(center,69,Color(tint,.085))
	for i in 32:
		var d := Vector2.from_angle(i*TAU/32)
		draw_line(center+d*35,center+d*(75 if i%2 == 0 else 66),Color(tint,.28),1,true)
	for r in [67,70]: draw_circle(center,r,Color(tint,.4),false,1,true)
	for side in [-1,1]:
		draw_line(center+Vector2(side*82,0),center+Vector2(side*150,0),Color(tint,.55))
		var p := center+Vector2(side*158,0)
		draw_colored_polygon(PackedVector2Array([p+Vector2(-4,0),p+Vector2(0,5),p+Vector2(4,0),p+Vector2(0,-5)]),tint)
	draw_line(Vector2(12,409),Vector2(354,409),Color("3e545d"))
