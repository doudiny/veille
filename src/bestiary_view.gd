extends Control

const Field = preload("res://src/formation.gd")
const Actor = preload("res://veille_visuals/enemies/abbey_cycles.tscn")
const Floor = preload("res://src/group_view.gd")
const Watcher = preload("res://src/watcher_portrait.gd")
const HISTORY = ["study_watcher","study_bell_ringer","study_ash_sister","study_bearer","study_drowned_ringer"]
const ORDER = ["pit_hound","pit_pack","penitent","undertaker","chain_monk","wax_child","executioner","prior","great_ringer"]
const GOLD = Color("edc07b")
const INK = Color("0b1620")
const WHITE = Color("edf4ec")
const GREY = Color("a4c1c1")
const TEAL = Color("87d3c2")
const Fight = preload("res://src/combat.gd")
const LORA = preload("res://veille_visuals/Lora_700Bold.ttf")

const OBSERVATIONS = {
	"study_watcher":"Le Guetteur répète trois frappes. Sa deuxième attaque est la plus forte. Prépare ta défense avant qu’il lève sa lanterne.",
	"study_bell_ringer":"Il se protège avant de frapper. Il reprend ensuite son souffle pendant un tour, sans attaquer.",
	"study_drowned_ringer":"Ses deux impacts sont distincts. Dans l’aventure, ce sonneur ne se montre que si tu réponds à l’appel du puits.",
	"study_bearer":"À 24 PV ou moins, sa prochaine action libère un corps et lui donne 2 Rage. Il abandonne alors son cercueil et attaque à mains nues.",
	"study_ash_sister":"En groupe, elle soigne et purifie ses alliés avant de t’affaiblir. Seule dans ce duel, elle frappe pour 5 dégâts à chaque tour.",
	"pit_hound":"Chaque grognement lui donne 1 Rage. Ce bonus augmente chaque impact de sa lacération.",
	"pit_pack":"Un chien qui perd son compagnon gagne 1 Rage pour ses prochaines intentions. L’attaque déjà annoncée reste la même.",
	"penitent":"Se flageller lui coûte 4 PV et lui donne 2 Rage. Il peut mourir de ses propres coups.",
	"undertaker":"Son jet de terre inflige des dégâts et t’affaiblit. Le coup de pelle suit au prochain tour.",
	"chain_monk":"L’Entrave retire 1 énergie au début de ton prochain tour. Plusieurs Entraves ne se cumulent pas.",
	"wax_child":"Au troisième tour, il attaque puis fond entièrement. Sa disparition ne laisse aucun cadavre.",
	"executioner":"La Sentence te rend vulnérable. Retire-lui 20 PV pendant la préparation de l’Exécution pour le faire chanceler.",
	"prior":"Termine ton tour avec au moins 1 énergie pour lui faire perdre 6 PV, même sous son armure.",
	"great_ringer":"Chaque carte ajoute 1 charge, jusqu’à 10. Chacune ajoute 2 dégâts au glas. Passe un tour sans jouer pour les dissiper. À 95 PV, le rythme change."
}

var preview := Control.new()
var selected := ""
var buttons := {}
var tabs := {}
var headings := {}
var play_button: Button
var motion_caption: Label
var performers := []
var moves := []
var move_index := 0
var details := Control.new()
const PORTRAIT_ORIGIN := Vector2(314,75)
var history_page := true
var last_seen := [ORDER[0], HISTORY[0]]

static func skin(fill: Color, rim: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.set_border_width_all(1)
	s.border_color = rim
	s.set_corner_radius_all(4)
	s.content_margin_left = 12
	s.content_margin_right = 12
	return s

func _draw() -> void:
	draw_rect(Rect2(0,0,1120,630),INK)
	draw_line(Vector2(24,70),Vector2(1096,70),Color("635441"))
	draw_line(Vector2(336,92),Vector2(336,594),Color("2f4550"))
	draw_line(Vector2(715,92),Vector2(715,594),Color("2f4550"))
	var center := Vector2(526,274)
	draw_circle(center,165,Color("172e39"))
	draw_rect(Rect2(361,274,330,226),Color("172e39"))
	for radius in [166,159,137]:
		var line := Color("647073") if radius == 166 else Color("34535a")
		draw_arc(center,radius,PI,TAU,96,line,1.5,true)
		for sign_x in [-1,1]:
			var edge := center + Vector2(radius*sign_x,0)
			draw_line(edge,edge+Vector2(0,226),line,1.5,true)
	for i in range(1,24):
		var angle := Vector2.from_angle(PI+PI*i/24)
		draw_line(center+angle*102,center+angle*135,Color("2a4650"),1.5,true)
	for layer in 22:
		var w := layer / 21.0
		draw_circle(center,132-w*84,Color("203e47").lerp(Color("637263"),w))
	for j in 12:
		var dir := Vector2.from_angle(j*TAU/12)
		var across := dir.orthogonal()
		var mid := center + dir * 115
		draw_colored_polygon(PackedVector2Array([mid-dir*10,mid+across*3,mid+dir*10,mid-across*3]),Color("977e53"))
	draw_circle(center,99,Color("365057"))
	if selected == "pit_pack":
		# Deux niveaux de sol distinguent les appuis de la meute.
		draw_colored_polygon(PackedVector2Array([Vector2(494,421),Vector2(688,421),
			Vector2(688,497),Vector2(385,497)]),Color("122631"))
		draw_line(Vector2(500,421),Vector2(688,421),Color("386061"),1.5,true)
		_shadow(Vector2(605,421),84)
		_shadow(Vector2(480,489),100)
	else:
		_shadow(Vector2(526,489),140)
	draw_arc(center,98,0,TAU,96,Color("657469"),1.5,true)
	draw_line(Vector2(361,500),Vector2(691,500),GOLD)
	draw_line(Vector2(363,505),Vector2(689,505),Color("635441"))
	if history_page:
		for i in 5:
			var pos := Vector2(42,198+i*61+(33 if i==4 else 0))
			draw_line(pos-Vector2(0,25),pos+Vector2(0,25),Color("3e5151"),1)
			draw_colored_polygon(PackedVector2Array([pos+Vector2.UP*7,pos+Vector2.RIGHT*4,
				pos+Vector2.DOWN*7,pos+Vector2.LEFT*4]),GOLD if selected == HISTORY[i] else Color("7c7758"))

func _shadow(base: Vector2, radius: float) -> void:
	draw_set_transform(base,0,Vector2(1,.105))
	for layer in 5:
		draw_circle(Vector2.ZERO,radius*(1.0-.11*layer),Color(.01,.03,.04,.22))
	draw_set_transform(Vector2.ZERO)

func text_at(parent: Control, line: String, box: Rect2, points: int, tint: Color, serif := false) -> Label:
	var label := Label.new()
	label.position = box.position-parent.position if parent == preview else box.position
	label.size = box.size
	label.add_theme_font_size_override("font_size",points)
	label.add_theme_color_override("font_color",tint)
	if serif:
		label.add_theme_font_override("font",LORA)
	label.text = line
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = MOUSE_FILTER_IGNORE
	parent.add_child(label)
	return label

func action(line: String, box: Rect2, call: Callable) -> Button:
	var b := Button.new()
	b.text = line
	b.position = box.position
	b.size = box.size
	b.add_theme_font_size_override("font_size",16)
	b.add_theme_color_override("font_color",WHITE)
	b.add_theme_color_override("font_pressed_color",GOLD)
	b.add_theme_stylebox_override("normal",skin(Color("122331"),Color("2c424e")))
	b.add_theme_stylebox_override("hover",skin(Color("213746"),GREY))
	b.add_theme_stylebox_override("pressed",skin(Color("392e26"),GOLD))
	b.pressed.connect(call)
	add_child(b)
	return b

func build(previous: String, choose: Callable) -> void:
	name = "Bestiary"
	custom_minimum_size = Vector2(1120,630)
	text_at(self,"Bestiaire de l’abbaye",Rect2(24,6,500,58),30,WHITE,true)
	text_at(self,"PROFIL DE TEST    /    DUELS ISOLÉS",Rect2(560,18,311,34),14,GOLD)
	action("Retour à l’aventure",Rect2(878,14,218,42),choose.bind(""))
	var modes := ButtonGroup.new()
	for history in [true,false]:
		var tab := action("Aventure  ·  5" if history else "Cycles  ·  9",
			Rect2(24 if history else 171,89,139,39),switch_to.bind(history))
		tab.name = "Tab_history" if history else "Tab_cycles"
		tab.toggle_mode = true
		tab.button_group = modes
		tabs[history] = tab
	var group := ButtonGroup.new()
	for history in [true,false]:
		headings[history] = []
		var y := 140
		for key in (HISTORY if history else ORDER):
			var kinds := {"study_watcher":"ADVERSAIRES","study_drowned_ringer":"RENCONTRE DU PUITS",
				"pit_hound":"ADVERSAIRES","executioner":"ÉLITES","great_ringer":"BOSS"}
			if kinds.has(key):
				headings[history].append(text_at(self,kinds[key],Rect2(24,y,286,26),13,GOLD))
				y += 33 if history else 27
			var encounter: Dictionary = Field.Encounters.trials[key]
			var row := Rect2(60,y,250,50) if history else Rect2(24,y,286,35)
			var b := action(encounter.name,row,inspect.bind(key))
			b.name = "Trial_"+key
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			b.toggle_mode = true
			b.button_group = group
			buttons[key] = b
			y += 61 if history else 41
	var hint := text_at(self,"Les deux élites et le Grand Sonneur figurent dans l’onglet Cycles.",Rect2(24,532,282,70),15,GREY)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	headings[true].append(hint)
	add_child(preview)
	preview.mouse_filter = MOUSE_FILTER_IGNORE
	preview.position = PORTRAIT_ORIGIN
	preview.size = Vector2(423,529)
	preview.clip_contents = true
	details.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(details)
	play_button = action("",Rect2(745,470,348,44),play_next)
	play_button.name = "PreviewAction"
	play_button.tooltip_text = "Joue le geste suivant sans démarrer de combat."
	motion_caption = text_at(self,"",Rect2(745,514,348,29),14,TEAL)
	motion_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var launch := action("Choisir mon personnage",Rect2(745,543,348,49),func(): choose.call(selected))
	launch.name = "FaceTrial"
	launch.add_theme_stylebox_override("normal",skin(Color("21524f"),TEAL))
	if previous in HISTORY or previous in ORDER:
		last_seen[int(previous in HISTORY)] = previous
	switch_to(previous not in ORDER)

func switch_to(history: bool) -> void:
	history_page = history
	tabs[history].button_pressed = true
	for key in buttons:
		buttons[key].visible = (key in HISTORY) == history
	for mode in headings:
		for label in headings[mode]:
			label.visible = mode == history
	queue_redraw()
	inspect(last_seen[int(history)])

func inspect(key: String) -> void:
	last_seen[int(history_page)] = key
	selected = key
	buttons[key].button_pressed = true
	queue_redraw()
	for child in preview.get_children()+details.get_children():
		child.free()
	motion_caption.text = ""
	set_process(false)
	performers.clear()
	move_index = 0
	var group: Dictionary = Field.Encounters.trials[key]
	var actor: String = group.positions[0]
	var model: Dictionary = Field.MODELS[actor]
	var pair: bool = group.positions.size() > 1
	# Pieds et échelle fixes, y compris lors d'une attaque. Les effets s'arrêtent au cadre.
	var scales := {"watcher":1.06,"bell_ringer":1.00,"drowned_ringer":1.00,
		"ash_sister":1.21,"bearer":1.08,"pit_hound":1.04,"wax_child":1.31,"penitent":1.02,
		"chain_monk":.99,"executioner":1.02,"great_ringer":.97,"prior":1.09}
	var offsets := {"watcher":-3,"bell_ringer":24,"drowned_ringer":22,"ash_sister":11,"pit_hound":23,
		"penitent":42,"undertaker":25,"chain_monk":55,"great_ringer":41,"executioner":34,"prior":18}
	var center: float = 526 + offsets.get(actor,0)
	var portrait_scale: float = scales.get(actor,1.10)
	for i in group.positions.size():
		var body
		if actor == "watcher":
			body = Watcher.new()
		else:
			if history_page:
				body = Floor.ENEMIES[actor].instantiate()
			else:
				body = Actor.instantiate()
				body.configure(actor)
			body.offset_time = i * 1.3
			body.sync_state({})
		body.position = Vector2(center,490)-PORTRAIT_ORIGIN
		body.scale = Vector2.ONE*portrait_scale
		if pair:
			# Le second chien est en retrait. Les pattes restent lisibles aux deux plans.
			body.position = (Vector2(605,421) if i==0 else Vector2(480,490))-PORTRAIT_ORIGIN
			body.scale = Vector2.ONE*(.65 if i==0 else .72)
			body.self_modulate = Color("a5b9ca") if i==0 else Color.WHITE
		preview.add_child(body)
		performers.append(body)
	text_at(preview,group.name,Rect2(340,523,371,36),22,WHITE,true).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var hp := "%d PV" % model.max_hp
	if pair:
		hp = "%d × " % group.positions.size()+hp
	text_at(preview,hp,Rect2(340,562,371,25),17,TEAL).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	text_at(details,"EN COMBAT",Rect2(747,87,346,26),13,GOLD)
	var notes := text_at(details,OBSERVATIONS[key],Rect2(747,122,345,130),17,WHITE)
	notes.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	notes.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	var title := "PREMIER CYCLE   ·   VALEURS DE BASE"
	var lines := []
	if actor == "watcher":
		moves = ["enemy"]
		for amount in model.attacks:
			lines.append("Attaque   ·   %d dégâts" % amount)
	else:
		moves = performers[0].actions.duplicate()
		if actor == "ash_sister":
			title = "PRIORITÉS EN GROUPE"
			lines = ["Secours   ·   +10 PV","Purification   ·   retire Poison","Soin   ·   +5 PV","Cendres   ·   Faiblesse","Frappe   ·   5 dégâts"]
			moves.push_front(moves.pop_back())
		elif actor == "bearer":
			title = "AVANT LA LIBÉRATION"
			lines = ["Marche funèbre   ·   6 dégâts","Se couvrir   ·   +8 armure","Heurt du cercueil   ·   9 dégâts"]
		else:
			for id in model.phases[0].cycle:
				var move: Dictionary = model.actions[id]
				var line: String = move.name
				if move.has("damage"):
					line += "   ·   "+("%d × " % move.hits if move.get("hits",1)>1 else "")+str(move.damage)+" dégâts"
				elif move.has("block"):
					line += "   ·   +%d armure" % move.block
				lines.append(line)
		if actor in ["bell_ringer","drowned_ringer"]:
			moves = ["lift","knell","rest"]
	_update_button()
	text_at(details,title,Rect2(747,252,340,30),13,GOLD)
	for i in lines.size():
		text_at(details,"%02d" % (i+1),Rect2(747,289+32*i,36,28),15,TEAL)
		text_at(details,lines[i],Rect2(785,289+32*i,310,28),16,WHITE)

func _gesture_name() -> String:
	var id: String = Field.Encounters.trials[selected].positions[0]
	return "Attaque" if id == "watcher" else Field.MODELS[id].actions[moves[move_index]].name

func _update_button() -> void:
	play_button.text = "Voir le geste   ·   "+_gesture_name()

func _process(_delta: float) -> void:
	var body = performers[0]
	var playing: bool = body.phase == "enemy" if body is Watcher else not body.clip.is_empty()
	if not playing:
		motion_caption.text = ""
		set_process(false)

# Le portrait ne possède ni combat, ni flux aléatoire, ni sauvegarde.
func play_next() -> void:
	var key: String = moves[move_index]
	motion_caption.text = "En cours   ·   "+_gesture_name()
	set_process(true)
	move_index = (move_index+1)%moves.size()
	_update_button()
	for body in performers:
		if body is Watcher:
			body.present("enemy",0,0)
			continue
		var previous: float = body.clock
		var second := key in ["claws","frenzy","howl","volley","second_bell","swing_ii","last_bell"]
		var steps := 1 if key == "knell" else 2 if key == "rest" else 0
		body.sync_state({"ai":{"phase":2 if second else 1},"action":steps})
		body.clock = previous
		body.play_action(key,Vector2(381,342)-PORTRAIT_ORIGIN,1.26)

# Afficher le calcul du moteur, y compris les différences si l'on passe sans carte.
static func intentions(ui, frame: Control) -> void:
	var fight = ui.combat
	var units: Array = fight.formation.units
	var plans: Dictionary = fight.intentions()
	var ending: Dictionary = fight.intentions(true) if not fight.formation.phase else plans
	for unit in units:
		if unit.hp <= 0:
			continue
		var data: Dictionary = Field.MODELS[unit.model]
		var plan: Dictionary = plans.get(unit.id,{})
		var settled: Dictionary = ending.get(unit.id,{})
		var title: String = data.name + ("  ·  II" if unit.ai.phase == 2 else "")
		var action_name: String = plan.get("name","Action résolue")
		var effect := PackedStringArray()
		# L’aventure désigne un groupe, la fiche décrit l’adversaire qui agit.
		var entry: String = "pit_pack" if fight.formation.encounter == "pit_pack" else unit.model
		var note: String = OBSERVATIONS[entry].replace(". ",".\n")
		var guide := ""
		if plan.has("damage"):
			effect.append(("%d × %d" % [plan.hits,plan.damage] if plan.hits > 1 else str(plan.damage))+" dégâts")
			if settled.has("loss"):
				note += "\nPerte prévue si tu termines le tour maintenant  ·  %d PV" % settled.loss
			if settled.has("returned"):
				note += "\nRiposte après l’action  ·  −%d PV à l’adversaire" % settled.returned
		if plan.has("status"):
			effect.append("%s %d" % [Field.S.catalog()[plan.status].name,plan.duration])
		if plan.has("block"):
			effect.append("+%d armure" % plan.block)
		if plan.has("self_loss"):
			effect.append("−%d PV" % plan.self_loss)
		if plan.has("rage"):
			effect.append("+%d Rage" % plan.rage)
		if plan.get("bind",false):
			effect.append("−1 énergie au prochain tour")
		if plan.get("pass",false):
			effect.append("Passe son action")
		if plan.get("suicide",false):
			effect.append("puis fond")
		if plan.has("effects"):
			action_name = plan.name if ui.known_transformation else "???"
			effect.append("Transformation sans attaque")
			note += "\nLa transformation occupe toute son action."
			if ui.known_transformation and unit.model == "great_ringer":
				note += "\nLa Résonance se dissipe et le Grand Sonneur gagne 1 Rage."
		if unit.model == "executioner" and unit.ai.intent in ["execute","stagger"]:
			guide = "Interruption  ·  %d / %d PV" % [mini(unit.ai.execution_damage,data.interrupt),data.interrupt]
		if unit.model == "wax_child":
			guide = "Combustion ce tour" if plan.get("suicide",false) else "Combustion au tour 3"
		if unit.model == "prior" and not fight.formation.phase:
			if settled.has("fatal"):
				guide = "Fin de tour  ·  défaite du Prieur"
			elif settled.has("end_loss"):
				guide = "Fin de tour  ·  −%d PV au Prieur" % settled.end_loss
			else:
				guide = "Énergie épuisée  ·  Aucun effet sur le Prieur"
		if unit.model == "great_ringer":
			var bell: Dictionary = fight.next_bell(unit)
			guide = "Résonance %d/%d  ·  Glas %d" % [unit.ai.charges,data.max_charges,bell.damage]
			if plan.get("bell",false) and plan.damage != settled.get("damage",plan.damage):
				guide += "  ·  %d si tu passes" % settled.damage
		if plan.has("fatal") or plan.has("cancelled") or fight.outcome != Fight.Outcome.ACTIVE:
			effect.clear()
			guide = ""
			action_name = "Poison mortel" if plan.has("fatal") else "Action annulée"
			if fight.outcome != Fight.Outcome.ACTIVE:
				action_name = "Combat terminé"
		var area := Floor.zone(unit.slot,units.size())
		var panel := PanelContainer.new()
		panel.name = "Intent_"+unit.id
		var width := 390 if units.size() == 1 else 326
		panel.position = Vector2(area.get_center().x-width*.5,114)-ui.page.position
		panel.size = Vector2(width,90)
		panel.add_theme_stylebox_override("panel",skin(Color("0a151ff4"),GOLD if unit.ai.phase == 2 else TEAL))
		frame.add_child(panel)
		var rows := VBoxContainer.new()
		rows.add_theme_constant_override("separation",0)
		rows.alignment = BoxContainer.ALIGNMENT_CENTER
		rows.mouse_filter = MOUSE_FILTER_IGNORE
		panel.add_child(rows)
		ui.label_at(rows,title,15,WHITE)
		var stats := PackedStringArray(["%d / %d PV" % [unit.hp,data.max_hp]])
		if unit.block > 0:
			stats.append("%d armure" % unit.block)
		for key in unit.statuses:
			var rule: Dictionary = Field.S.catalog()[key]
			stats.append("%s %d" % [rule.name if unit.statuses.size() == 1 else rule.short,unit.statuses[key].value])
			note += "\n%s · %s" % [rule.name,rule.description]
		ui.label_at(rows,"  ·  ".join(stats),13,GREY)
		var intent := action_name
		if not effect.is_empty():
			intent += "  ·  " + ", ".join(effect)
		ui.label_at(rows,intent,13 if intent.length() > 34 else 15,GOLD)
		if not guide.is_empty():
			ui.label_at(rows,guide,13,TEAL)
		for line in rows.get_children():
			line.mouse_filter = MOUSE_FILTER_IGNORE
		panel.tooltip_text = title + "  ·  " + intent
		if not guide.is_empty():
			panel.tooltip_text += "\n" + guide
		panel.tooltip_text += "\n" + note
		panel.accessibility_name = panel.tooltip_text
