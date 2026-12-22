extends RefCounted

const E = preload("res://src/event_journey.gd")
const Relics = preload("res://src/event_relics.gd")
const GOLD = Color("f2cc8c")
const MIST = Color("9ed7cd")
const PALE = Color("e2ece8")
const FONT = preload("res://veille_visuals/Lora_700Bold.ttf")

static func lantern(s: Dictionary) -> String:
	if "flame_spent" in s.facts: return "La dernière flamme   ·   utilisée dans ce monde"
	return "La dernière flamme   ·   +15 PV après une victoire sous 25 %"

static func paragraph(view, line: String, rect: Rect2, size: int, color: Color) -> Label:
	# Mesurer le texte seulement après le réglage de sa largeur et du retour à la ligne.
	var label: Label = view.text_at("",rect.position.x,rect.position.y,rect.size.x,size,color)
	label.name = "EventParagraph"+str(view.get_child_count())
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_constant_override("line_spacing",0)
	label.size = rect.size
	label.text = line
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label

# Cartouche à deux lignes. Le jet caché n’est consulté que dans la résolution métier.
static func tile(view, index: int, row: Dictionary, y: float) -> void:
	var b: Button = view.action("",487,y,610,view.ui.map_action.bind("choice",index))
	b.name = "Event_"+row.action
	b.size.y = 72
	b.accessibility_name = " · ".join([row.label,row.check,row.hint])
	for state in ["normal","hover","pressed"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color("142936") if state == "normal" else Color("23434b") if state == "hover" else Color("493b32")
		style.set_corner_radius_all(5)
		style.set_border_width_all(1)
		style.border_width_left = 3
		style.border_color = Color("587074") if state == "normal" else GOLD
		b.add_theme_stylebox_override(state,style)
	for i in 3:
		var label := Label.new()
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.position = Vector2(19 if i != 1 else 348,10 if i != 2 else 40)
		label.size = Vector2([325,243,579][i],24)
		label.text = [row.label,row.check,row.hint][i]
		label.add_theme_font_size_override("font_size",[18,15,14][i])
		label.add_theme_color_override("font_color",[GOLD,MIST,PALE][i])
		if i == 0: label.add_theme_font_override("font",FONT)
		if i == 1: label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		b.add_child(label)

static func promise(encounter: String) -> String:
	var id := Relics.for_encounter(encounter)
	return "Victoire  ·  "+Relics.name_of(id)+"  —  "+Relics.effect(id)

static func choices(view) -> void:
	var j = view.j
	var votive: bool = j.room.scene == "votive"
	view.text_at("L A   N E F" if votive else "L E   C L O Î T R E",18,143,430,14,MIST)
	view.text_at("Les trois cierges" if votive else "Le confessionnal",13,170,440,29,GOLD,true)
	var story := "Trois cierges brûlent devant un autel dont la statue a été décapitée. La cire a recouvert les épaules d’un homme en prière.\n\n« Il n’entend plus nos prières. Mais il serait impoli de s’arrêter. »"
	if not votive:
		story = "Au fond du couloir, un confessionnal de bois noir. Derrière la grille, quelqu’un respire.\n\nAvant même que tu ouvres la bouche, une voix récite tes péchés.\n\nC’est ta voix."
	paragraph(view,story,Rect2(19,211,428,175),16,PALE)
	var hint: String
	if votive:
		hint = "Trois coupelles de cuivre attendent tes offrandes. Prévois 15 PO pour tenter ce choix."
		if j.visit.has("inspection_note"): hint = j.visit.inspection_note
	elif j.visit.has("curse_id"):
		hint = "Souvenir noyé · −2 INT à la première pioche de chaque combat. 1 énergie pour neutraliser et épuiser la Malédiction."
	else:
		hint = "Tu ne portes aucune Malédiction à confesser."
	paragraph(view,hint,Rect2(16,385,435,80),15,MIST)
	var relic := paragraph(view,promise("last_faithful" if votive else "faceless_brother"),Rect2(16,466,435,82),16,GOLD)
	relic.name = "RelicPromise"
	var start: float = 343.0-((j.visit.options.size()-1)*88+44)*.5
	for i in j.visit.options.size():
		var choice: Dictionary = j.visit.options[i]
		if choice.action == "leave":
			var b: Button = view.action(choice.label,487,start+i*88,610,view.ui.map_action.bind("choice",i))
			b.name = "Event_leave"
		else:
			tile(view,i,choice,start+i*88)

static func result(view) -> void:
	var j = view.j
	var title: String = {"votive":"Les trois cierges","confessional":"Le confessionnal"}.get(j.room.get("scene",""),"Le Grand Sonneur")
	view.text_at(title,0,150,1120,29,GOLD,true)
	var message: String = j.visit.result_text
	var additional := message.contains(E.PEDDLER)
	if additional: message = message.replace(E.PEDDLER,"")
	paragraph(view,message,Rect2(105,205,910,200),18,PALE)
	if additional:
		var question: Button = view.action("Qui apporte les cierges ?",355,414,410,view.queue_redraw)
		question.pressed.connect(func():
			question.hide()
			paragraph(view,E.PEDDLER,Rect2(88,402,944,64),17,GOLD),CONNECT_ONE_SHOT)
	var b: Button = view.action("Entrer en combat" if j.state.mode == "combat" else "Poursuivre",380,486,360,view.ui.show_journey)
	b.name = "EventContinue"
