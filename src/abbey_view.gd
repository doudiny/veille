extends Control

const J = preload("res://src/journey.gd")
const Ritual = preload("res://src/event_view.gd")
const M = J.Map
const Card = preload("res://src/card_button.gd")
const INK = Color("0e1b26")
const GREEN = Color("91d8c5")
const GOLD = Color("f1cc8b")
const PALE = Color("e3eeea")
const MUTED = Color("9eb6b7")
const FONT = preload("res://veille_visuals/Lora_700Bold.ttf")
const MapProjection = preload("res://src/abbey_projection.gd")
const Preview = preload("res://src/route_map.gd")
const DESIGN = "res://veille_visuals/cartography/abbey_map.tscn"
var ui
var j: J
var chart: Control
var snapshot := {}
var hover_label: Label
var route_note := ""
var legend: Control
var selected := ""
var focused_offer: Button
var confirmation: Label
var confirm: Button

func caption(id: String) -> String:
	for node in snapshot.nodes:
		if node.id == id: return node.label
	return ""

func text_at(value: String, x: float, y: float, width: float, size_px: int, tint: Color, serif := false) -> Label:
	var item: Label = ui.label_at(self,value,size_px,tint)
	item.position = Vector2(x,y)
	item.size.x = width
	if serif: item.add_theme_font_override("font",FONT)
	return item

func action(value: String, x: float, y: float, width: float, call: Callable) -> Button:
	var b := Button.new()
	b.text = value
	b.position = Vector2(x,y)
	b.size = Vector2(width,40)
	b.pressed.connect(call)
	b.add_theme_color_override("font_color",PALE)
	add_child(b)
	return b

func build(owner_ui, journal := false, story := false) -> void:
	ui = owner_ui
	j = ui.journey
	ui.stage.suspend()
	ui.clear_page()
	ui.page.add_child(self)
	custom_minimum_size = Vector2(1120,630)
	var s := j.state
	if not journal and not story and s.mode == "map":
		show_routes()
		return
	if not ui.book.active.is_empty():
		ui.deck_button(self).position = Vector2(979,-13)
	var depth: int = s.path.size()-1
	text_at("V E I L L E    /    MONDE  I     •     GRAINE  %s     •     PROFIL DE TEST" % s.world.seed,0,0,1120,14,GOLD)
	text_at("L’abbaye des absents",0,29,400,30,PALE,true)
	text_at("Étape %d / 15    ·    %s" % [depth,j.run.hero.name],0,76,400,17,MUTED)
	text_at("%d / %d PV    ·    %d PO" % [s.hp,s.max_hp,s.gold],410,39,275,19,GREEN)
	var count: int = ui.book.active.deck.instances.size() if not ui.book.active.is_empty() else j.fight.deck.instances.size()
	text_at("%s    ·    %d cartes" % [j.run.artifact.name,count],400,75,300,15,MUTED)
	text_at("BOSS DU BEFFROI" if s.world.version >= 3 else "RENCONTRE FINALE",780,35,340,14,GOLD)
	text_at(M.E.group(s.world.boss).name,780,64,340,21,PALE,true)
	if journal:
		show_log()
		return
	if story:
		Ritual.result(self)
		return
	match s.mode:
		"scene": show_scene()
		"reward": show_reward()
		"death","complete":
			var won: bool = s.mode == "complete"
			text_at("L’abbaye traversée" if won else "La veille s’achève",0,190,1120,35,GOLD,true)
			if s.world.version >= 3:
				var closing := "Au sommet du beffroi, la cloche s’est tue." if won else "Le glas résonne encore dans l’abbaye."
				text_at(closing,0,254,1120,21,PALE,true)
			var kills: int = j.fight.metrics.kills
			var tally := "1 ennemi éliminé" if kills == 1 else "%d ennemis éliminés" % kills
			text_at("Étape %d / 15    ·    %s" % [depth,tally],0,310,1120,19,PALE)
			var ending := "Fin du parcours de test"
			if j.visit.has("flame_heal"): ending += "    ·    La dernière flamme  +%d PV" % j.visit.flame_heal
			text_at(ending,0,350,1120,16,MUTED)
			action("Retour aux profils",430,407,260,ui.show_classes)
	action("Journal",0,575,170,ui.map_journal)
	if not ui.book.active.is_empty():
		action("Retour aux profils",750,575,190,ui.show_classes)
		action("Abandonner",960,575,160,ui.confirm_abandon)

func show_routes() -> void:
	snapshot = MapProjection.snapshot(j.state)
	var use_design := ResourceLoader.exists(DESIGN) and "--fallback-map" not in OS.get_cmdline_user_args()
	chart = load(DESIGN).instantiate() if use_design else Preview.new()
	add_child(chart)
	chart.set_anchors_preset(Control.PRESET_TOP_LEFT)
	chart.size = Vector2(1280 if use_design else 1000,625)
	chart.position = -ui.page.position
	chart.clip_contents = true
	chart.connect("node_requested",select)
	chart.connect("node_hovered",inspect)
	chart.call("present_map",snapshot)
	if not use_design:
		text_at("L’Abbaye",920,-32,280,26,GOLD,true)
		text_at("Étape %d / 15" % snapshot.step,920,6,280,17,PALE)
		text_at("Rencontre finale" if snapshot.legacy_mini else "Boss du beffroi",920,36,280,14,MUTED)
		text_at(snapshot.boss_label,920,56,280,18,PALE,true)
		action("Zoom",936,94,114,func(): chart.toggle_zoom())
		action("Légende",1060,94,124,func(): legend.visible = not legend.visible)
		legend = Control.new()
		legend.position = Vector2(975,160)
		legend.size = Vector2(200,380)
		add_child(legend)
		legend.draw.connect(draw_legend)
	var s := j.state
	text_at("TEST  ·  Graine %s   /   %s    ·    %d/%d PV    ·    %d PO    ·    %d cartes" % [
		s.world.seed,j.run.hero.name,s.hp,s.max_hp,s.gold,ui.book.active.deck.instances.size()],-68,588,570,15,GREEN)
	if s.path.size() > 1 and j.visit.has("loot") and j.visit.loot.category != "ordinary":
		route_note = "Salle  +%d PO    ·    Primes déjà reçues  +%d PO" % [j.visit.loot.gold,j.visit.loot.bounty]
	if "last_flame" in s.facts:
		route_note = Ritual.lantern(s)
	hover_label = text_at(route_note,515,588,520,15,GOLD)
	ui.deck_button(self).position = Vector2(1058,581)
	confirmation = text_at("Sélectionne un sceau doré.",-64,630,385,16,PALE)
	confirm = action("Confirmer le déplacement",326,620,263,ui.map_action.bind("travel",self))
	confirm.disabled = true
	action("Journal",612,620,145,ui.map_journal)
	action("Retour aux profils",769,620,205,ui.show_classes)
	action("Abandonner",986,620,190,ui.confirm_abandon)

func draw_legend() -> void:
	var y := 12
	for key in snapshot.legend:
		Preview.glyph(legend,key,Vector2(12,y),GOLD)
		legend.draw_string(FONT,Vector2(45,y+6),snapshot.legend[key],HORIZONTAL_ALIGNMENT_LEFT,150,16,PALE)
		y += 36

func inspect(id: String) -> void:
	if not is_instance_valid(hover_label): return
	hover_label.text = route_note
	for node in snapshot.nodes:
		if node.id == id and node.label != "":
			hover_label.text = node.label + ("   ·   "+node.hint if node.has("hint") else "")
			break

func select(id: String) -> void:
	if id not in j.exits(): return
	selected = id
	confirm.disabled = false
	confirmation.text = caption(id)+"    ·    Aucun retour possible"

func show_scene() -> void:
	if j.room.get("scene") in J.Events.SCENES:
		Ritual.choices(self)
		return
	var title: String = M.TYPES[j.room.kind]
	var story := {"merchant":"Un baume contre quelques pièces. Les autres étals sont fermés.",
		"rest":"Un feu couve encore sous les cendres.",
		"sanctuary":"Le Fossoyeur veille sur le sanctuaire. Une lumière filtre sous la porte."}
	var body: String = story.get(j.room.kind,"")
	if j.room.has("scene"):
		var event: Dictionary = M.data.events[j.room.scene]
		title = event.name
		body = event.text
		if j.state.world.version >= 5 and j.room.scene == "candles":
			body += "\n"+J.Events.CANDLES
	text_at(title,0,156,1120,29,GOLD,true)
	text_at(body,0,216,1120,19,PALE)
	for i in j.visit.options.size():
		var option: Dictionary = j.visit.options[i]
		var button := action(option.label,270,310+i*62,580,ui.map_action.bind("choice",i))
		if option.get("curse") == "curse.drowned":
			button.name = "DrownedBargain"
			button.add_theme_color_override("font_color", GOLD)
			var warning := "Malédiction jusqu’à la fin de l’incarnation. Tu subis −2 INT à la première pioche de chaque combat, main initiale comprise."
			var neutralize := "Défausser ne suffit pas. Paie 1 énergie pour neutraliser et épuiser cette carte jusqu’à la fin du combat."
			text_at(warning,0,485,1120,16,GOLD)
			text_at(neutralize,0,510,1120,16,PALE)
			button.accessibility_name = option.label+" · "+warning+" "+neutralize

func show_reward() -> void:
	var loot: Dictionary = j.visit.get("loot",{})
	var acquired := "Offre historique   ·   +5 PO après ton choix, même en passant"
	if not loot.is_empty():
		acquired = "Or acquis   +%d PO     ·     Primes déjà reçues   +%d PO" % [loot.gold,loot.bounty]
		if J.Events.FRAGMENTS.has(loot.get("source")):
			acquired += "     ·     Fragment reçu    "+J.Events.FRAGMENTS[loot.source]
		elif loot.fragment:
			acquired += "     ·     Fragment d’âme enregistré (test)   ·   " + J.C.Formation.MODELS[loot.source].name
	text_at(acquired,0,128,1120,17,GREEN)
	var headline: String = j.visit.get("revelation","Le passage est libre")
	if J.Events.OBJECTS.has(j.visit.encounter):
		headline = J.Events.OBJECTS[j.visit.encounter]+"   ·   "+("« Elle répond encore. »" if j.visit.get("listened",false) else "Voir le journal")
	if j.visit.has("flame_heal"): headline += "    ·    +%d PV" % j.visit.flame_heal
	text_at(headline,0,160,1120,21,PALE,true)
	var note := "Choisis une carte ou passe sans compensation."
	if loot.get("provisional",false): note += "    ·    Cartes de départ et rareté provisoires"
	if j.visit.offers.is_empty(): note = "Aucune carte disponible. Passe pour continuer."
	text_at(note,0,198,1120,16,MUTED)
	var catalog := J.C.Catalog.revision(ui.book.active.deck.catalog_version)
	for i in j.visit.offers.size():
		var key: String = j.visit.offers[i]
		var model: Dictionary = catalog.models[key]
		# Une offre a un prix de base, hors remises limitées au combat.
		var effects := J.C.Effects.new({})
		var plan := J.C.Resolver.plan(model,j.run.hero.stats,0,effects,{},{},false,-1,false,false,{"gold":j.state.gold})
		var b := Card.new(plan,false,"Cible",0,model)
		b.name = "Offer"+str(i)
		b.focus_entered.connect(func(): focused_offer = b)
		add_child(b)
		var x: int = 459+238*i-119*(j.visit.offers.size()-1)
		b.position = Vector2(x,254)
		b.size = Vector2(202,208)
		if not loot.is_empty():
			var rank: int = loot.slots[i].rank
			var rarity: String = J.Rewards.LABELS[rank]
			text_at(J.Rewards.SYMBOLS[rank]+"  "+rarity,x,226,202,15,[MUTED,Color("88bcff"),GOLD][rank])
			b.tooltip_text = (rarity+"\n"+b.tooltip_text).strip_edges()
			b.accessibility_name += " · "+rarity
		b.pressed.connect(ui.map_action.bind("reward",key))
	action("Passer",430,487,260,ui.map_action.bind("reward",""))

func show_log() -> void:
	text_at("Journal de l’incarnation",0,150,1120,23,GOLD,true)
	var log := RichTextLabel.new()
	log.position = Vector2(110,215)
	log.size = Vector2(900,310)
	log.add_theme_font_size_override("normal_font_size",18)
	log.text = "Les pages sont encore vierges." if j.state.journal.is_empty() else "\n\n".join(j.state.journal)
	if "corde_coupee" in j.state.facts: log.text += "\n\nObjet de quête   ·   Corde nouée"
	if "last_flame" in j.state.facts: log.text = Ritual.lantern(j.state)+"\n\n"+log.text
	add_child(log)
	action("Retour",435,565,250,ui.show_journey)

func _draw() -> void:
	if chart != null: return
	draw_line(Vector2(0,117),Vector2(1120,117),Color("486065"),1)
	draw_line(Vector2(0,555),Vector2(1120,555),Color("486065"),1)
	var seal := Vector2(748,65)
	draw_circle(seal,29,INK)
	draw_arc(seal,29,0,TAU,48,GOLD,2,true)
	draw_arc(seal,23,0,TAU,48,Color("796751"),1,true)
	if j.state.world.version >= 3:
		draw_set_transform(seal,0,Vector2.ONE*1.45)
		Preview.glyph(self,"boss",Vector2.ZERO,GOLD)
		draw_set_transform(Vector2.ZERO)
		return
	var roman: String = ["I","II","III"][M.data.bosses.find(j.state.world.boss)]
	draw_string(FONT,seal+Vector2(-21,7),roman,HORIZONTAL_ALIGNMENT_CENTER,42,20,GOLD)
