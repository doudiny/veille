extends Control

# Le reçu de l’incarnation reste la seule source des gains, y compris en relecture.
const Progression = preload("res://src/class_progression.gd")
const Gallery = preload("res://src/unlock_view.gd")
const TITLE = preload("res://veille_visuals/Lora_700Bold.ttf")
const ABBEY = preload("res://veille_visuals/abbey.png")
const NAMES = {"warrior":"Guerrier", "mage":"Reliquaire", "rogue":"Pilleur de tombes"}
const RESULTS = {"death":"Mort définitive", "abandoned":"Abandon", "world_test":"Abbaye traversée"}
const IVORY = Color("f4efdd")
const GOLD = Color("f1ca82")
const BRASS = Color("977647")
const PALE = Color("dbe9e6")
const MUTED = Color("a9c1c3")
const GREEN = Color("99e0cc")
const NIGHT = Color("0b1823")

# Reprendre le costume, les accessoires et le peuple, sans relancer la scène de combat.
class Portrait extends "res://veille_visuals/battle_view.gd":
	func _draw() -> void:
		paint_hero()

var gauge := ProgressBar.new()
var level_label: Label
var gauge_caption: Label
var milestones: Label
var unlock: Label
var cap_notice: Label
var first_level: int
var gallery: Gallery

static func _label(parent: Control, key: String, value: String, rect: Rect2, px: int, tint: Color,
		serif := false, align := HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var item := Label.new()
	item.name = key
	item.mouse_filter = MOUSE_FILTER_IGNORE
	item.horizontal_alignment = align
	item.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	item.position = rect.position
	item.size = rect.size
	item.add_theme_font_size_override("font_size",px)
	item.add_theme_color_override("font_color",tint)
	if serif: item.add_theme_font_override("font",TITLE)
	item.text = value
	parent.add_child(item)
	return item

static func _requirement(id: String) -> String:
	return "%s au niveau %d" % [NAMES[Progression.REQUIREMENTS[id]],Progression.UNLOCK_LEVEL]

static func strip(ui) -> Control:
	var ribbon := Control.new()
	ribbon.name = "ClassStrip"
	ribbon.custom_minimum_size = Vector2(1120,50)
	ribbon.size = ribbon.custom_minimum_size
	ribbon.mouse_filter = MOUSE_FILTER_IGNORE
	ribbon.draw.connect(func():
		ribbon.draw_rect(Rect2(0,0,1120,50),Color("08141fef"))
		for y in [0,49]:
			ribbon.draw_line(Vector2(0,y),Vector2(1120,y),BRASS)
	)
	_label(ribbon,"Heading","Classes",Rect2(0,0,136,50),22,GOLD,true)
	var x := 136
	for id in NAMES:
		var state: Dictionary = Progression.status(ui.book.profile,id)
		var item := Control.new()
		item.name = "Class_" + id
		item.position = Vector2(x,0)
		item.size = Vector2(328,50)
		item.mouse_filter = MOUSE_FILTER_IGNORE
		ribbon.add_child(item)
		var note: String
		if not state.unlocked:
			note = "Verrouillé  ·  " + _requirement(id)
		elif state.next_xp == 0:
			note = "Niveau %d  ·  Maîtrise" % state.level
		else:
			note = "Niveau %d   ·   %d / %d XP" % [state.level,state.xp-state.floor_xp,state.next_xp-state.floor_xp]
		var tint := GOLD if state.unlocked else PALE
		_label(item,"Title",NAMES[id],Rect2(52,1,266,24),17,tint,true,HORIZONTAL_ALIGNMENT_LEFT)
		_label(item,"State",note,Rect2(52,24,272,22),15,GREEN if state.unlocked else MUTED,false,HORIZONTAL_ALIGNMENT_LEFT)
		item.draw.connect(_insignia.bind(item,state.unlocked))
		x += 328
	return ribbon

static func _insignia(item: Control, available: bool) -> void:
	item.draw_line(Vector2(0,8),Vector2(0,42),Color("45515a"))
	if available:
		_diamond(item,Vector2(27,25),11,BRASS)
		_diamond(item,Vector2(27,25),8,NIGHT)
		_diamond(item,Vector2(27,25),4,GOLD)
	else:
		item.draw_arc(Vector2(27,22),6,PI,TAU,16,MUTED,2,true)
		item.draw_rect(Rect2(18,22,18,13),MUTED)
		item.draw_circle(Vector2(27,27),2,NIGHT)
		item.draw_line(Vector2(27,27),Vector2(27,32),NIGHT,2)

static func _diamond(surface: Control, center: Vector2, radius: float, color: Color) -> void:
	var x := Vector2.RIGHT*radius
	var y := Vector2.DOWN*radius
	surface.draw_colored_polygon(PackedVector2Array([center-x,center-y,center+x,center+y]),color)

func open(ui, entry: Dictionary, back: Callable) -> void:
	ui.stage.suspend()
	ui.clear_page()
	name = "ExperienceSummary"
	custom_minimum_size = Vector2(1120,630)
	ui.page.add_child(self)
	var receipt: Dictionary = entry.experience
	var role: String = receipt.class_id
	if receipt.get("rewards",[]).is_empty():
		var actor := Portrait.new()
		actor.name = "Incarnation"
		add_child(actor)
		actor.set_process(false)
		actor.motion = false
		actor.set_hero_class(role)
		actor.sync_state(entry.get("race_id","human"),0)
		actor.position = Vector2(236,406) - Vector2(286,431)
	else:
		gallery = Gallery.new()
		add_child(gallery)
		gallery.open(role,receipt.rewards)
	_label(self,"XPClass",NAMES[role],Rect2(48,450,376,45),31,IVORY,true)
	level_label = _label(self,"XPLevel","",Rect2(48,498,376,34),23,GOLD,true)
	var record := "Incarnation n° %d" % entry.id if entry.has("id") else ""
	if entry.has("seed"): record += "    ·    Graine %s" % entry.seed
	_label(self,"Record",record,Rect2(48,546,376,26),15,MUTED)
	var outcome: String = RESULTS[entry.result]
	if ui.sandbox: outcome += "    ·    Profil de test"
	_label(self,"XPResult",outcome.to_upper(),Rect2(460,40,560,25),15,GOLD)
	_label(self,"Heading","Bilan de l’incarnation",Rect2(460,68,560,50),36,IVORY,true)
	_gains(receipt)
	_progression(receipt,ui.book.profile,ui.stage.impacts.reduced)
	_continue_button(back)

func _gains(receipt: Dictionary) -> void:
	var depth: int = receipt.depth
	var ranks := "Aucun rang atteint"
	if depth > 0:
		ranks = "1 rang atteint" if depth == 1 else "%d rangs atteints" % depth
		ranks += "    ×    %d XP" % Progression.RANK_XP
	var bonus: int = Progression.BOSS_XP if receipt.boss else 0
	_label(self,"Ranks",ranks,Rect2(460,139,388,32),18,PALE,false,HORIZONTAL_ALIGNMENT_LEFT)
	_label(self,"RankGain","+%d XP" % (receipt.gained-bonus),Rect2(848,139,172,32),18,PALE,false,HORIZONTAL_ALIGNMENT_RIGHT)
	var source := "Boss de monde vaincu" if receipt.boss else "Bonus de boss"
	_label(self,"Boss",source,Rect2(460,173,388,32),18,PALE,false,HORIZONTAL_ALIGNMENT_LEFT)
	_label(self,"BossGain","+%d XP" % bonus,Rect2(848,173,172,32),18,PALE,false,HORIZONTAL_ALIGNMENT_RIGHT)
	_label(self,"Total","Expérience gagnée",Rect2(460,221,348,40),23,GOLD,true,HORIZONTAL_ALIGNMENT_LEFT)
	_label(self,"XPGained","+%d XP" % receipt.gained,Rect2(808,217,212,48),31,GOLD,true,HORIZONTAL_ALIGNMENT_RIGHT)
	var before := "Avant   ·   Niveau %d   ·   %d XP" % [Progression.level(receipt.before),receipt.before]
	var after := "Après   ·   Niveau %d   ·   %d XP" % [Progression.level(receipt.after),receipt.after]
	_label(self,"XPBefore",before,Rect2(460,275,274,26),16,MUTED,false,HORIZONTAL_ALIGNMENT_LEFT)
	_label(self,"XPAfter",after,Rect2(746,275,274,26),16,GREEN,false,HORIZONTAL_ALIGNMENT_RIGHT)

func _next_access(profile: Dictionary) -> String:
	for id in Progression.REQUIREMENTS:
		if not Progression.status(profile,id).unlocked:
			return "Prochaine classe   ·   %s avec le %s" % [NAMES[id],_requirement(id)]
	return "Les trois classes sont disponibles au sanctuaire."

func _progression(receipt: Dictionary, profile: Dictionary, reduced: bool) -> void:
	gauge.name = "XPBar"
	gauge.position = Vector2(460,314)
	gauge.size = Vector2(560,16)
	gauge.show_percentage = false
	gauge.step = 0
	gauge.mouse_filter = MOUSE_FILTER_IGNORE
	gauge.add_theme_stylebox_override("background",_plate(Color("203746"),Color("597178")))
	gauge.add_theme_stylebox_override("fill",_plate(Color("dca765"),GOLD))
	add_child(gauge)
	gauge_caption = _label(self,"XPCaption","",Rect2(460,338,560,30),17,PALE)
	milestones = _label(self,"XPMilestones","",Rect2(460,388,560,32),21,GOLD,true)
	var rewards := PackedStringArray()
	for id in receipt.unlocked:
		rewards.append(NAMES[id])
	var reveal := ""
	if not rewards.is_empty():
		reveal = "Classe débloquée   ·   " + " et ".join(rewards)
	unlock = _label(self,"XPUnlock",reveal,Rect2(460,423,560,38),24,GREEN,true)
	var next := _label(self,"XPNext",_next_access(profile),Rect2(450,467,580,28),16,MUTED)
	first_level = Progression.level(receipt.before)
	var last: int = Progression.level(receipt.after)
	var credited: int = receipt.after - receipt.before
	if credited < receipt.gained:
		cap_notice = _label(self,"XPCap","Plafond atteint   ·   +%d XP au profil" % credited,Rect2(460,307,560,30),17,GREEN)
	if rewards.is_empty():
		milestones.position.y = 404
		next.position.y = 449 if last > first_level else 424
	if reduced or credited == 0:
		_present(receipt.after,last)
		return
	# Le bouton reste actif pendant chaque remplissage. Le Tween appartient à cette vue.
	_present(receipt.before,first_level)
	unlock.modulate.a = 0.0
	var sequence := create_tween()
	var duration := clampf(1.5 / (last-first_level+1),0.17,0.68)
	for current in range(first_level,last+1):
		var start := maxi(receipt.before,Progression.threshold(current))
		if current > first_level:
			sequence.tween_interval(0.12)
			sequence.tween_callback(_present.bind(float(start),current))
			sequence.tween_property(level_label,"modulate",Color.WHITE,0.15).from(Color("ffc076"))
			if not rewards.is_empty() and current == Progression.UNLOCK_LEVEL:
				sequence.parallel().tween_property(unlock,"modulate:a",1.0,0.22)
		if current == last and start == receipt.after: break
		var finish: int = receipt.after if current == last else Progression.threshold(current+1)
		sequence.tween_method(_present.bind(current),float(start),float(finish),duration).set_trans(Tween.TRANS_SINE)
	sequence.tween_property(unlock,"modulate:a",1.0,0.1)

func _present(xp: float, current: int) -> void:
	level_label.text = "Niveau %d" % current
	if current == first_level+1:
		milestones.text = "Niveau %d atteint" % current
	elif current > first_level+1:
		var levels := PackedStringArray()
		for level in range(first_level+1,current+1):
			levels.append(str(level))
		milestones.text = "Niveaux atteints    " + " · ".join(levels)
	gauge.visible = current < Progression.MAX_LEVEL
	if cap_notice: cap_notice.visible = not gauge.visible
	if not gauge.visible:
		level_label.text += "  ·  Maîtrise"
		gauge_caption.text = "Niveau maximal   ·   %d XP au total" % int(xp)
		return
	var base: int = Progression.threshold(current)
	gauge.max_value = Progression.threshold(current+1) - base
	gauge.value = xp-base
	gauge_caption.text = "%d / %d XP vers le niveau %d" % [int(gauge.value),int(gauge.max_value),current+1]

static func _plate(fill: Color, edge: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = edge
	style.set_border_width_all(1)
	style.set_corner_radius_all(3)
	return style

func _continue_button(back: Callable) -> void:
	var button := Button.new()
	button.name = "ContinueXP"
	button.text = "Continuer"
	button.position = Vector2(616,524)
	button.size = Vector2(248,50)
	button.add_theme_font_override("font",TITLE)
	button.add_theme_font_size_override("font_size",20)
	button.add_theme_stylebox_override("normal",_plate(Color("d8b478"),GOLD))
	button.add_theme_stylebox_override("hover",_plate(GOLD,IVORY))
	button.add_theme_stylebox_override("pressed",_plate(Color("c7a065"),BRASS))
	var focus := _plate(Color.TRANSPARENT,IVORY)
	focus.set_expand_margin_all(4)
	button.add_theme_stylebox_override("focus",focus)
	for state in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]:
		button.add_theme_color_override(state,NIGHT)
	button.pressed.connect(back,CONNECT_ONE_SHOT)
	add_child(button)
	button.grab_focus()

func _draw() -> void:
	var screen := Rect2(-80,-45,1280,720)
	draw_texture_rect(ABBEY,screen,false,Color("354959"))
	draw_rect(screen,Color("03081270"))
	var panel := Rect2(38,16,1044,598)
	draw_rect(panel.grow(6),Color("070c13aa"))
	draw_rect(panel,NIGHT)
	draw_rect(panel,BRASS,false,2)
	draw_rect(panel.grow(-7),Color("334853"),false,1)
	for x in [-1,1]:
		for y in [-1,1]:
			var corner := panel.get_center() + Vector2(x,y)*(panel.size/2 - Vector2(7,7))
			draw_line(corner-Vector2(x*24,0),corner-Vector2(0,y*24),GOLD,1.5,true)
		draw_line(Vector2(740+14*x,126),Vector2(740+280*x,126),BRASS)
		draw_line(Vector2(740+142*x,549),Vector2(740+245*x,549),BRASS)
		_diamond(self,Vector2(740+250*x,549),4,GOLD)
	_diamond(self,Vector2(740,126),6,GOLD)
	draw_line(Vector2(460,213),Vector2(1020,213),Color("3e545d"))
	draw_line(Vector2(460,379),Vector2(1020,379),Color("3e545d"))
	if not gallery: _arch()

# Une fenêtre sur l’abbaye, cadrée pour laisser apparaître la lune au-dessus du visage.
func _arch() -> void:
	var edge := PackedVector2Array()
	for i in range(21):
		edge.append(Vector2(236,58).bezier_interpolate(Vector2(342,112),Vector2(398,174),Vector2(398,268),i/20.0))
	edge.append(Vector2(398,428))
	for i in range(edge.size()-1,0,-1):
		edge.append(Vector2(472-edge[i].x,edge[i].y))
	var uv := PackedVector2Array()
	var trim := PackedVector2Array()
	for point in edge:
		uv.append(Vector2(0.665+(point.x-236)/660.0,(point.y-58)/370.0))
		trim.append(Vector2(236,244)+(point-Vector2(236,244))*1.04)
	draw_colored_polygon(edge,Color("c3d3cd"),uv,ABBEY)
	edge.append(edge[0])
	trim.append(trim[0])
	draw_polyline(edge,BRASS,2,true)
	draw_polyline(trim,Color("46616a"),1,true)
	draw_set_transform(Vector2(236,407),0,Vector2(1,0.065))
	draw_circle(Vector2.ZERO,118,Color("08121ec4"))
	draw_set_transform(Vector2.ZERO)
