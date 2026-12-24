extends Control

const IntentView = preload("res://src/intent_view.gd")
const Field = preload("res://src/formation.gd")
const Actor = preload("res://veille_visuals/enemies/abbey_cycles.tscn")
const Floor = preload("res://src/group_view.gd")
const Watcher = preload("res://src/watcher_portrait.gd")
const HISTORY = ["study_watcher","study_bell_ringer","study_ash_sister","study_bearer","study_drowned_ringer"]
const ORDER = ["pit_hound","pit_pack","penitent","undertaker","chain_monk","wax_child","executioner","prior","great_ringer"]
const CHOIR = ["mourner","blind_copyist","choir_knight","dissonant_cantor","confessor","headless_saint","matron","name_devourer","twins"]
const EVENTS = ["drowned_bell","faceless_brother","last_faithful"]
const FINALES = ["faceless_abbot","candle_widow"]
const PAGES = [HISTORY,ORDER,CHOIR,EVENTS,FINALES]
const GOLD = Color("edc07b")
const INK = Color("0b1620")
const WHITE = Color("edf4ec")
const GREY = Color("a4c1c1")
const TEAL = Color("87d3c2")
const Fight = preload("res://src/combat.gd")
const LORA = preload("res://veille_visuals/Lora_700Bold.ttf")

const GUILT = "Une Malédiction temporaire rejoint la défausse. Épuise-la pour 1 énergie. Chaque exemplaire en main en fin de tour te coûte 3 PV, même sous armure."
const OBSERVATIONS = {
	"faceless_abbot":"Il efface jusqu’à trois cartes. Retire-lui 25 PV pour récupérer la plus ancienne. À 87 PV, il déchire son registre et gagne 2 Rage.",
	"candle_widow":"Elle commence seule. Chaque cierge détruit lui donne 1 Rage. À 60 PV ou sans cierge, elle absorbe ceux qui restent et récupère 8 PV par flamme.",
	"candle_father":"Il donne 6 armure à la Veuve avant que la Mère agisse.",
	"candle_mother":"Elle rend 4 PV à la Veuve avant que l’Enfant agisse.",
	"candle_child":"Il frappe en dernier et inflige 4 dégâts.",
	"drowned_bell":"Au fond du puits, on a frappé trois fois. Le Sonneur répète son cycle. Chaque charge de Rage ajoute 1 dégât à chacun des quatre impacts du glas.",
	"faceless_brother":"À 32 PV, il emprunte ton visage et attaque selon ta classe. Puis il alterne garde et attaque. Le vol initial est réduit si tu réussis le test au confessionnal.",
	"last_faithful":"À 38 PV, il éteint sa lanterne et gagne 3 Rage. Il ne peut plus se soigner. Ses trois attaques infligent alors 15, 3 × 6 ou 11 dégâts avec 8 armure.",
	"mourner":"Elle ouvre avec Lamentation et recommence après la mort d’un allié. Seule, elle enchaîne ensuite les Sanglots.",
	"blind_copyist":"Il vole 3 points à ta meilleure caractéristique. Un seul vol à la fois. Sa mort te les rend.",
	"choir_knight":"Brise son armure avec une attaque pour lui infliger Vulnérabilité 1.",
	"dissonant_cantor":"Il renforce uniquement ses alliés. Une fois isolé, il hurle à chaque tour.",
	"confessor":GUILT,
	"headless_saint":"À 28 PV ou moins, il pose sa tête et tire son épée. Cette action lui donne 2 Rage. La tête reste au sol, hors du combat.",
	"matron":"Elle soigne et protège sa meute. Elle peut aussi frapper elle-même.",
	"name_devourer":"Il vise à chaque vol ta meilleure caractéristique. Tous les 25 PV que tu lui retires, il rend son plus ancien vol actif. La mort rend tout.",
	"twins":"Le survivant gagne 2 Rage et 10 armure. Le Raturier enchaîne avec Entaille (%d dégâts), le Scribe avec Accusation puis Sentence (%d dégâts).",
	"scribe":GUILT,
	"eraser":"Il vole 2 points à ta meilleure caractéristique, sans cumul. À sa mort, tu récupères les points volés.",
	"study_watcher":"Le Guetteur répète trois frappes. Sa deuxième attaque est la plus forte. Prépare ta défense avant qu’il lève sa lanterne.",
	"study_bell_ringer":"Il se protège avant de frapper. Il reprend ensuite son souffle pendant un tour, sans attaquer.",
	"study_drowned_ringer":"Prototype des premières aventures. Pour rencontrer le nouveau Sonneur du puits à 58 PV, ouvre l’onglet Événements.",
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

# Les profils à tirage pondéré sont présentés par contexte, sans suggérer un ordre fixe.
const CHOIR_SECTIONS = {
	"mourner":"AVEC DES ALLIÉS",
	"dissonant_cantor":"AVEC ALLIÉS, PUIS SEUL",
	"headless_saint":"AVANT LE DERNIER COMMANDEMENT",
	"matron":"AVEC SES CHIENS",
	"twins":"AVANT LA PERTE DU FRÈRE"
}

# Les fiches présentent les rencontres actuelles. En combat, lire la version de la partie.
var models: Dictionary = Field.models_for(8)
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
var page_index := 0
var last_seen := [HISTORY[0], ORDER[0], CHOIR[0], EVENTS[0], FINALES[0]]
var lead := 0
var gesture_actors := []
var gesture_phases := []
var survivor := false

static func _observation(key: String, model: Dictionary) -> String:
	if key == "faceless_abbot" and model.actions.missing_page.has("block_per_erased"):
		return "Registre de %d cartes. Retire-lui %d PV pour récupérer la plus ancienne. À %d PV, il gagne 2 Rage et %d armure par carte encore effacée." % [model.capacity,model.return_every,model.transition.hp,model.actions.missing_page.block_per_erased]
	if key == "name_devourer" and model.get("active_only",false):
		return "Il vole ta meilleure caractéristique. Tant qu’un vol est actif, retire-lui %d PV pour récupérer le plus ancien. Sa mort te rend tout." % model.release_every
	return OBSERVATIONS[key]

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
	if survivor:
		_shadow(Vector2(542,489),125)
	elif selected == "pit_pack":
		# Deux niveaux de sol distinguent les appuis de la meute.
		draw_colored_polygon(PackedVector2Array([Vector2(494,421),Vector2(688,421),
			Vector2(688,497),Vector2(385,497)]),Color("122631"))
		draw_line(Vector2(500,421),Vector2(688,421),Color("386061"),1.5,true)
		_shadow(Vector2(605,421),84)
		_shadow(Vector2(480,489),100)
	elif selected == "matron":
		_shadow(Vector2(526,411),93)
		_shadow(Vector2(442,489),73)
		_shadow(Vector2(617,489),73)
	elif selected == "twins":
		_shadow(Vector2(448,483),76)
		_shadow(Vector2(620,483),76)
	else:
		_shadow(Vector2(526,489),140)
	draw_arc(center,98,0,TAU,96,Color("657469"),1.5,true)
	draw_line(Vector2(361,500),Vector2(691,500),GOLD)
	draw_line(Vector2(363,505),Vector2(689,505),Color("635441"))
	if page_index == 0:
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
	text_at(self,"Bestiaire de l’abbaye",Rect2(24,6,356,58),28,WHITE,true)
	text_at(self,"PROFIL DE TEST    /    DUELS ISOLÉS",Rect2(24,89,290,38),14,GOLD)
	action("Retour à l’aventure",Rect2(878,14,218,42),choose.bind(""))
	var modes := ButtonGroup.new()
	var group := ButtonGroup.new()
	var x := 353
	for page in PAGES.size():
		var history := page == 0
		var width: int = [104,87,88,132,74][page]
		var tab := action(["Aventure","Cycles","Chœur","Événements","Boss"][page],Rect2(x,15,width,40),switch_to.bind(page))
		x += width+6
		tab.name = "Tab_"+["history","cycles","choir","events","boss"][page]
		tab.add_theme_font_size_override("font_size",15)
		tab.toggle_mode = true
		tab.button_group = modes
		tabs[page] = tab
		headings[page] = []
		var y := 140
		for key in PAGES[page]:
			var kinds := {"study_watcher":"ADVERSAIRES","study_drowned_ringer":"PUITS · ANCIENNE VERSION",
				"faceless_abbot":"SALLE DES NOMS","candle_widow":"CHAPELLE DES ABSENTS",
				"drowned_bell":"LE BEFFROI","faceless_brother":"LE CONFESSIONNAL","last_faithful":"LES TROIS CIERGES",
				"pit_hound":"ADVERSAIRES","executioner":"ÉLITES","great_ringer":"BOSS",
				"mourner":"ADVERSAIRES","matron":"ÉLITES"}
			if kinds.has(key):
				headings[page].append(text_at(self,kinds[key],Rect2(24,y,286,26),13,GOLD))
				y += 33 if history else 27
			var encounter: Dictionary = Field.Encounters.trials[key]
			var row := Rect2(60,y,250,50) if history else Rect2(24,y,286,50 if page >= 3 else 35)
			var b := action(encounter.name,row,inspect.bind(key))
			b.name = "Trial_"+key
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			b.toggle_mode = true
			b.button_group = group
			buttons[key] = b
			y += 76 if page >= 3 else 61 if history else 41
	headings[4].append(text_at(self,"SOMMET DU BEFFROI",Rect2(24,346,286,26),13,GOLD))
	headings[4].append(action("Grand Sonneur   ›   Cycles",Rect2(24,373,286,50),func():
		last_seen[1] = "great_ringer"
		switch_to(1)))
	var hint := text_at(self,"Retrouve les élites dans Cycles et Chœur, le Grand Sonneur dans Cycles.",Rect2(24,532,282,70),15,GREY)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	headings[0].append(hint)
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
	for page in PAGES.size():
		if previous in PAGES[page]:
			last_seen[page] = previous
			page_index = page
	switch_to(page_index)

func switch_to(page: int) -> void:
	page_index = page
	tabs[page].button_pressed = true
	for key in buttons:
		buttons[key].visible = key in PAGES[page]
	for mode in headings:
		for label in headings[mode]:
			label.visible = mode == page
	inspect(last_seen[page])

func inspect(key: String) -> void:
	last_seen[page_index] = key
	selected = key
	survivor = false
	buttons[key].button_pressed = true
	queue_redraw()
	for child in preview.get_children()+details.get_children():
		child.free()
	motion_caption.text = ""
	set_process(false)
	performers.clear()
	move_index = 0
	var group: Dictionary = Field.Encounters.trials[key]
	gesture_actors.clear()
	gesture_phases.clear()
	lead = 1 if key == "matron" else 0
	var actor: String = group.positions[lead]
	var model: Dictionary = models[actor]
	# Pieds et échelle fixes, y compris lors d'une attaque. Les effets s'arrêtent au cadre.
	var scales := {"watcher":1.06,"bell_ringer":1.00,"drowned_ringer":1.00,
		"faceless_abbot":1.0,"candle_widow":1.0,
		"drowned_bell":.83,"faceless_brother":.83,"last_faithful":.83,
		"ash_sister":1.21,"bearer":1.08,"pit_hound":1.04,"wax_child":1.31,"penitent":1.02,
		"chain_monk":.99,"executioner":1.02,"great_ringer":.97,"prior":1.09,"headless_saint":1.08,
		"choir_knight":1.03,"dissonant_cantor":1.08,"confessor":1.05,"name_devourer":1.06}
	var offsets := {"watcher":-3,"bell_ringer":24,"drowned_ringer":22,"ash_sister":11,"pit_hound":23,
		"penitent":42,"undertaker":25,"chain_monk":55,"great_ringer":41,"executioner":34,"prior":18,
		"mourner":12,"blind_copyist":20,"choir_knight":28,"dissonant_cantor":25,"confessor":24,
		"headless_saint":30,"name_devourer":14}
	var center: float = 526 + offsets.get(actor,0)
	var portrait_scale: float = scales.get(actor,1.10)
	for i in group.positions.size():
		var body
		if actor == "watcher":
			body = Watcher.new()
		else:
			if page_index == 0:
				body = Floor.ENEMIES[actor].instantiate()
			else:
				body = Actor.instantiate()
				body.configure(group.positions[i])
			body.offset_time = i * 1.3
			body.sync_state({})
		body.position = Vector2(center,490)-PORTRAIT_ORIGIN
		body.scale = Vector2.ONE*portrait_scale
		if key == "pit_pack":
			# Le second chien est en retrait. Les pattes restent lisibles aux deux plans.
			body.position = (Vector2(605,421) if i==0 else Vector2(480,490))-PORTRAIT_ORIGIN
			body.scale = Vector2.ONE*(.65 if i==0 else .72)
			body.self_modulate = Color("a5b9ca") if i==0 else Color.WHITE
		elif key in ["matron","twins"]:
			_place_group(body,i)
		preview.add_child(body)
		performers.append(body)
	text_at(preview,group.name,Rect2(340,523,371,36),22,WHITE,true).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var hp := "%d PV" % model.max_hp
	if key in ["pit_pack","twins"]:
		hp = "%d × " % group.positions.size()+hp
	elif key == "matron":
		hp += "  ·  2 chiens à %d PV" % models.pit_hound.max_hp
	text_at(preview,hp,Rect2(340,562,371,25),17,TEAL).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	text_at(details,"EN COMBAT",Rect2(747,87,346,26),13,GOLD)
	var description := _observation(key,model)
	if key == "twins":
		description = description % [models.eraser.actions.cleave.damage + 2,models.scribe.actions.sentence.damage + 2]
	elif key == "matron":
		var flurry: Dictionary = model.actions.flurry
		description += " Rafale frappe %d fois pour %d dégâts de base par coup." % [flurry.hits,flurry.damage]
	var notes := text_at(details,description,Rect2(747,122,345,130),17,WHITE)
	notes.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	notes.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	var title := "PREMIER CYCLE   ·   VALEURS DE BASE"
	var lines := []
	if actor == "watcher":
		moves = ["enemy"]
		for amount in model.attacks:
			lines.append("Attaque   ·   %d dégâts" % amount)
	else:
		moves = performers[lead].actions.duplicate()
		if key == "faceless_abbot":
			title = "LE REGISTRE   ·   AVANT LA DÉCHIRURE"
			lines = ["Lecture · 12 armure","Rature · Jusqu’à %d cartes, %d dégâts" % [model.actions["erase"].erase_count,model.actions["erase"].damage],"Plume acérée · 5 × 3 dégâts","Correction · 8 armure et Faiblesse 1"]
		elif key == "candle_widow":
			title = "LES TROIS CIERGES   ·   14 PV CHACUN"
			lines = ["Tour 1 · Invoque les trois cierges","Tour 2 · Étreinte, 10 dégâts","Père · 6 armure à la Veuve","Mère · 4 PV à la Veuve","Enfant · 4 dégâts"]
		elif key in EVENTS:
			match key:
				"drowned_bell":
					moves = ["flow","inhale","toll","reflux","listen"]
					lines = ["Écoulement · 6 et Faiblesse 1","Inspiration · 8 armure","Glas des profondeurs · 4 × 3","Reflux · 6 armure, +1 puis +2 Rage"]
				"faceless_brother":
					moves = ["confess","judgement","testimony","absolve","imitate","warrior","defend","mage","rogue"]
					title = "OUVERTURE PUIS CYCLE"
					lines = ["Vol unique · 3 au meilleur score","Jugement · 10 dégâts","Malédiction · 1 énergie pour l’épuiser","En main en fin de tour · −3 PV","Absolution · 10 armure et dissipation"]
				"last_faithful":
					moves = ["rampart","lance","prayer","extinguish","despair","frenzy","oath"]
					title = "DÉVOTION   ·   AVANT LA TRANSITION"
					lines = ["Rempart · 12 armure (35 %)","Lance · 12 dégâts (40 %)","Prière · 6 PV (25 %)","À pleine vie, aucune prière."]
		elif key in CHOIR:
			moves.clear()
			_plan_gestures(lead)
			if key == "twins": _plan_gestures(1)
			title = CHOIR_SECTIONS.get(key,title)
			lines = _choir_lines(key,model)
		elif actor == "ash_sister":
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
		var marker := "•" if CHOIR_SECTIONS.has(key) or key in EVENTS or key in FINALES else "%02d" % (i+1)
		text_at(details,marker,Rect2(747,289+32*i,36,28),15,TEAL)
		text_at(details,lines[i],Rect2(785,289+32*i,310,28),15 if lines[i].length() > 35 else 16,WHITE)

func _place_group(body: Node2D, i: int) -> void:
	if survivor:
		body.position = Vector2(542,490)-PORTRAIT_ORIGIN
		body.scale = Vector2.ONE*1.06
	elif selected == "matron":
		body.position = [Vector2(451,490),Vector2(526,412),Vector2(629,490)][i]-PORTRAIT_ORIGIN
		body.scale = Vector2.ONE*(.91 if i == lead else .51)
		body.z_index = 0 if i == lead else 1
	elif selected == "twins":
		body.position = Vector2(448+172*i,484)-PORTRAIT_ORIGIN
		body.scale = Vector2.ONE*.81

# Les frères reprennent chacun une de leurs actions après la transition.
# Conserver sa deuxième occurrence avec la posture de survivant.
func _plan_gestures(index: int) -> void:
	var body = performers[index]
	var model: Dictionary = models[body.model_id]
	for id in body.actions:
		moves.append(id)
		gesture_actors.append(index)
		gesture_phases.append(1)
		if model.actions[id].has("effects"):
			var next: Dictionary = model.phases[1]
			var sequence: Array = next.get("cycle",[])
			if next.has("weighted"):
				sequence = next.weighted.map(func(item): return item.action)
			for action_id in sequence:
				moves.append(action_id)
				gesture_actors.append(index)
				gesture_phases.append(2)
			break

func _choir_lines(key: String, model: Dictionary) -> Array:
	if key == "twins":
		var left: Dictionary = models.scribe.actions
		var right: Dictionary = models.eraser.actions
		return ["Scribe   ·   Malédiction en défausse",
			"+%d armure aux deux, puis %d dégâts" % [left.protect.block,left.hit.damage],
			"Raturier   ·   %d dégâts, vol de %d points" % [right.hit.damage,right.steal.steal],
			"Lacération   ·   %d × %d dégâts" % [right.slash.hits,right.slash.damage]]
	var lines := []
	for id in moves:
		var move: Dictionary = model.actions[id]
		if move.has("effects"): break
		var effect := ""
		if move.has("damage"):
			effect = ("%d × " % move.hits if move.get("hits",1) > 1 else "")+"%d dégâts" % move.damage
			if id == "tear": effect += " si vol actif"
		elif move.has("status"):
			effect = "%s %d" % [Field.S.catalog()[move.status].name,move.duration]
		elif move.has("block"):
			effect = "+%d armure" % move.block
			if move.has("resistance"): effect += ", Résistance %d" % move.resistance
		elif move.has("rage"):
			effect = "+%d Rage" % move.rage
		elif move.has("heal"):
			effect = "+%d PV" % move.heal
		elif move.has("steal"):
			effect = "vol de %d points" % move.steal
		elif move.get("guilt",false):
			effect = "Malédiction"
		if move.get("support","") == "dogs": effect += " par chien"
		var label: String = "Position" if id == "stance" else move.name
		lines.append(label+"   ·   "+effect)
	return lines

func _actor_index() -> int:
	return lead if gesture_actors.is_empty() else gesture_actors[move_index]

func _gesture_name() -> String:
	var id: String = Field.Encounters.trials[selected].positions[_actor_index()]
	return "Attaque" if id == "watcher" else models[id].actions[moves[move_index]].name

func _update_button() -> void:
	var title := "Voir le geste" if selected != "twins" else ("Scribe" if _actor_index() == 0 else "Raturier")
	play_button.text = title+"   ·   "+_gesture_name()
	play_button.add_theme_font_size_override("font_size",14 if play_button.text.length() > 36 else 16)

func _process(_delta: float) -> void:
	for body in performers:
		if (body.phase == "enemy" if body is Watcher else not body.clip.is_empty()):
			return
	if not motion_caption.text.is_empty():
		motion_caption.text = ""
		set_process(false)

# Le portrait ne possède ni combat, ni flux aléatoire, ni sauvegarde.
func play_next() -> void:
	var key: String = moves[move_index]
	var active := _actor_index()
	var second := key in ["claws","frenzy","howl","volley","second_bell","swing_ii","last_bell"]
	if not gesture_phases.is_empty(): second = gesture_phases[move_index] == 2
	if selected in EVENTS: second = key in ["warrior","defend","mage","rogue","despair","frenzy","oath"]
	if selected in FINALES: second = key in ["parasites","ink","tear","last_correction","howl","hands","despair","ashes"]
	if selected in ["matron","twins"]:
		survivor = second or key in ["rip","mourn"]
		queue_redraw()
	motion_caption.text = "En cours   ·   "+_gesture_name()
	set_process(true)
	move_index = (move_index+1)%moves.size()
	_update_button()
	for i in performers.size():
		var body = performers[i]
		if body is Watcher:
			body.present("enemy",0,0)
			continue
		var previous: float = body.clock
		var steps := 1 if key == "knell" else 2 if key == "rest" else 0
		body.sync_state({"ai":{"phase":2 if second else 1},"action":steps})
		body.clock = previous
		if selected in ["matron","twins"]:
			_place_group(body,i)
		if selected in CHOIR and i != active:
			if survivor:
				body.hide()
			continue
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
		var data: Dictionary = fight.formation.models[unit.model]
		var plan: Dictionary = plans.get(unit.id,{})
		var settled: Dictionary = ending.get(unit.id,{})
		var title: String = data.name + ("  ·  II" if unit.ai.phase == 2 else "")
		var action_name: String = plan.get("name","Action résolue")
		if unit.id in plans.get(units[0].id,{}).get("absorb",[]):
			action_name = "Absorption"
		var effect := PackedStringArray()
		# L’aventure désigne un groupe, la fiche décrit l’adversaire qui agit.
		var entry: String = "pit_pack" if fight.formation.encounter == "pit_pack" else unit.model
		var note: String = _observation(entry,data).replace(". ",".\n")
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
		if plan.has("steal"):
			var stat: String = plan.get("stat","")
			effect.append("vol de %d" % plan.steal if plan.steal else "Rien à voler")
			if stat == "vitality":
				note += "\n−%d PV max, perte de %d PV sans toucher aux PV temporaires." % [2*plan.steal,plan.hp_cap_loss]
			if plan.steal and not stat.is_empty():
				guide = "Vol  ·  −%d %s" % [plan.steal,ui.Rules.STAT_LABELS.get(stat,stat)]
		if plan.get("restore",false):
			guide = "Restitue les points volés"
		if plan.get("guilt",false):
			effect.append("Malédiction")
			guide = "En main en fin de tour  ·  −3 PV"
		if plan.has("resistance"):
			effect.append("Résistance %d" % plan.resistance)
		if plan.has("heal"):
			effect.append("+%d PV" % plan.heal)
		if plan.has("support"):
			guide = {"dogs":"Chiens","allies":"Alliés","twins":"Jumeaux","widow":"Pour la Veuve"}[plan.support]
			if unit.model == "candle_widow": guide = "Pour les cierges"
			if plan.get("failed",false):
				effect.clear()
				guide = "Cibles perdues"
		if plan.get("bind",false):
			effect.append("−1 énergie au prochain tour")
		if plan.get("pass",false):
			effect.append("Passe son action")
		if plan.get("suicide",false):
			effect.append("puis fond")
		if plan.has("effects"):
			action_name = plan.name if ui.known_transformation else "???"
			if unit.model == "faceless_abbot" and plan.has("block"):
				guide = "Sans attaque  ·  +2 Rage"
				if settled.get("block",plan.block) != plan.block:
					note += "\nSi tu passes ce tour, il gagne %d armure." % settled.block
			elif not plan.has("absorb"):
				effect.append("Transformation sans attaque")
			note += "\nLa transformation occupe toute son action."
			if ui.known_transformation and unit.model == "great_ringer":
				note += "\nLa Résonance se dissipe et le Grand Sonneur gagne 1 Rage."
			if ui.known_transformation and unit.model in ["scribe","eraser"]:
				note += "\nLe survivant gagne 2 Rage et 10 armure."
		if plan.get("erase",false):
			guide = "Efface jusqu’à %d cartes" % plan.erase_count if plan.get("erase_count",1) > 1 else "Efface une carte si possible"
		if plan.has("oblivion"):
			guide = "%d Malédictions temporaires" % plan.oblivion
			note += "\nOubli · 0 énergie. Défausse une autre carte puis épuise cet exemplaire. Impossible sans autre carte."
		if plan.has("summon"): guide = "3 cierges à 14 PV"
		if plan.has("absorb"):
			var count: int = plan.absorb.size()
			guide = "Aucun cierge" if count == 0 else "1 cierge absorbé" if count == 1 else "%d cierges absorbés" % count
		if unit.model == "candle_widow" and unit.ai.get("pending_rage",0) > 0:
			note += "\nÀ la prochaine intention, +%d Rage." % unit.ai.pending_rage
		if unit.model == "name_devourer":
			if data.get("active_only",false) and unit.ai.held == 0:
				note += "\nAucun vol actif."
			else:
				note += "\nDans %d PV retirés, restitution du plus ancien vol actif." % [data.release_every-unit.ai.theft_loss]
		if unit.model in ["blind_copyist","name_devourer","eraser"]:
			for source in fight.modifiers.sources:
				if source.get("owner") == unit.id:
					note += "\nVol actif  ·  −%d %s" % [source.amount,fight.modifiers.SHORT[source.stat]]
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
		var area := Floor.unit_zone(unit, units.size())
		var life := "%d / %d PV" % [unit.hp, data.max_hp]
		if unit.block > 0:
			life += "  ·  %d armure" % unit.block
		var marks := PackedStringArray()
		for key in unit.statuses:
			var rule: Dictionary = Field.S.catalog()[key]
			marks.append("%s %d" % [rule.name if unit.statuses.size() == 1 else rule.short, unit.statuses[key].value])
			note += "\n%s · %s" % [rule.name, rule.description]
		var intent := action_name
		if not effect.is_empty():
			intent += "  ·  " + ", ".join(effect)
		var tooltip := title + "  ·  " + intent
		if not guide.is_empty():
			tooltip += "\n" + guide
		tooltip += "\n" + note
		# Garder le nom complet au survol de la colonne de la Veuve.
		if unit.model == "candle_widow" and plan.has("summon") and intent == plan.get("name"):
			intent = "Allumer les cierges"
		var field = fight.formation
		var active: bool = field.phase and not field.pending.is_empty() and field.pending.front() == unit.id
		IntentView.present(ui, frame, unit.id, area, title, life, " · ".join(marks),
				intent, guide, tooltip, plan, active)
