extends "res://src/abbey_view.gd"

# Deux décisions indépendantes, une seule commande passée à Journey.
const Art = preload("res://veille_visuals/relics/relic_art.gd")
const Unlocks = preload("res://src/class_unlocks.gd")
const Rules = preload("res://src/departure.gd")
const ARTIFACT_RANKS := ["COMMUN", "RARE", "LÉGENDAIRE"]
const RANK_TINT := [Color("c4d2d0"),Color("90c7ff"),Color("ffd284")]
const PANEL := Rect2(298,-9,864,648)
const META := &"pending_reward_ui"
const X := 298
const FIRST := X+32
const WIDTH := 800
const CARD_Y := 268
const CARD_WIDTH := 208
const CARD_STEP := 254
const CARD_SIZE := Vector2(CARD_WIDTH,208)
const HIGHLIGHT := Color("9ef4d4")
const PAPER := Color("f6ebd5")
var boss := false
var loot: Dictionary
var relic_id := ""
var chosen_card := -1 # -1 en attente, -2 passer, sinon indice de l’offre
var chosen_relic := -1 # -1 en attente, 0 laisser, 1 prendre
var chosen_boss := -1
var confirm: Button
var guidance: Label
var wallet: Label
var cards := []
var submitted := false

func open(host) -> void:
	ui = host
	j = ui.journey
	name = "SpecialReward"
	ui.clear_page()
	ui.page.add_child(self)
	custom_minimum_size = Vector2(1120,630)
	if not ui.stage.visible:
		ui.stage.restore_reward(j.run.hero)
	loot = j.visit.loot
	boss = loot.has("boss_offers")
	relic_id = loot.get("relic","")
	# Métadonnée de vue, hors des structures sauvegardées et des tirages.
	var remembered: Dictionary = j.get_meta(META,{})
	if remembered.get("room") == loot.room:
		chosen_card = remembered.card
		chosen_relic = remembered.relic
		chosen_boss = remembered.boss
	build_title()
	if boss:
		build_boss()
	else:
		build_elite()
	var margin := 0 if boss else 160
	guidance = caption(self,"",FIRST+margin,500,572-margin,22,15,PALE)
	wallet = caption(self,"",FIRST+margin,524,572-margin,24,16,GOLD)
	wallet.name = "ProjectedGold"
	confirm = command("ConfirmReward","Confirmer",X+625,500,207,approve,true)
	var journal := command("RewardJournal","Journal",X+40,574,146,ui.map_journal)
	var deck: Button = ui.deck_button(self)
	deck.position = Vector2(X+222,journal.position.y)
	deck.size = Vector2(144,40)
	var inspect: Button = ui.incarnation.button(self)
	inspect.position = Vector2(X+402,journal.position.y)
	inspect.size = Vector2(172,40)
	apply_ink(inspect,false)
	command("BackProfiles","Retour aux profils",X+610,journal.position.y,214,ui.show_classes)
	update_selection()
	if not ui.stage.impacts.reduced:
		modulate.a = 0
		create_tween().tween_property(self,"modulate:a",1.0,.19)

func caption(parent: Control, value: String, x: float, y: float, w: float, h: float, pts: int, tint: Color, serif := false) -> Label:
	var item: Label = ui.label_at(parent,value,pts,tint)
	if serif: item.add_theme_font_override("font",FONT)
	item.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	item.mouse_filter = MOUSE_FILTER_IGNORE
	item.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	item.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	item.clip_text = true
	item.position = Vector2(x,y)
	item.size = Vector2(w,h)
	return item

func build_title():
	var type := "B O S S" if boss else "É L I T E"
	caption(self, "V I C T O I R E     /     %s     ·     ÉTAPE  %d" % [type,j.state.path.size()-1],FIRST,6,WIDTH,22,13,GOLD)
	caption(self, "Choisis une récompense" if boss else "Butin de l’élite",FIRST,27,WIDTH,39,28,PAPER,true)
	var income := PackedStringArray(["Or acquis   +%d PO" % loot.gold])
	if loot.bounty > 0: income.append("Primes   +%d PO" % loot.bounty)
	if boss:
		income.append("Soin complet   %d PV" % j.state.hp)
	elif j.visit.has("flame_heal"):
		income.append("Soin   +%d PV" % j.visit.flame_heal)
	if loot.fragment:
		var source: String = loot.source
		var title: String = J.Events.FRAGMENTS.get(source, J.C.Formation.MODELS.get(source,{}).get("name","Âme"))
		income.append("Fragment reçu   " + title)
	caption(self,"     ·     ".join(income),FIRST,64,WIDTH,24,15,GREEN)

func build_elite():
	if relic_id.is_empty():
		chosen_relic = 0
		caption(self,"Tous les artefacts sont déjà réunis.",FIRST,128,WIDTH,32,20,GOLD,true)
		caption(self,"La compensation est incluse dans l’or acquis.",FIRST,161,WIDTH,32,16,PALE)
	else:
		var rank := J.Rewards.RANKS.find(J.Relics.rarity(relic_id))
		add_art(self,relic_id,Vector2(X+107,160),110)
		caption(self,"ARTEFACT   ·   " + ARTIFACT_RANKS[rank],X+186,104,443,20,13,RANK_TINT[rank])
		caption(self,J.Relics.name_of(relic_id),X+186,123,443,32,22,PAPER,true)
		caption(self,J.Relics.effect(relic_id),X+186,155,443,63,15,PALE)
		command("TakeRelic","Prendre",X+655,114,152,select_relic.bind(1))
		command("LeaveRelic","Laisser",X+655,166,152,select_relic.bind(0))
	for i in j.visit.offers.size():
		var rank: int = loot.slots[i].rank
		var title: String = J.Rewards.SYMBOLS[rank]+"  "+J.Rewards.LABELS[rank]
		caption(self,title,card_left(i),232,CARD_WIDTH,25,15,RANK_TINT[rank])
	build_cards()
	command("SkipCard","Passer",FIRST,500,158,select_card.bind(-2))

func card_left(i: int) -> float:
	return PANEL.get_center().x - CARD_WIDTH*.5 + CARD_STEP*(i-(j.visit.offers.size()-1)*.5)

func build_cards():
	# Le Trésor peut changer les valeurs projetées des cartes de l’élite.
	for old in cards:
		if old == focused_offer: focused_offer = null
		remove_child(old)
		old.queue_free()
	cards.clear()
	var stats := j.effective_stats()
	if chosen_relic == 1 and relic_id == J.Relics.TREASURE:
		stats = J.Relics.with_treasure(j.run.hero.stats,j.state.relics+[relic_id],j.state.gold)
	var catalog := J.C.Catalog.revision(ui.book.active.deck.catalog_version)
	catalog = Unlocks.apply_to(catalog,j.state.get("content",{}))
	for i in j.visit.offers.size():
		var model: Dictionary = catalog.models[j.visit.offers[i]]
		var plan := J.C.Resolver.plan(model,stats,0,J.C.Effects.new({}),{},{},false,-1,false,false,{"gold":j.state.gold})
		var card := Card.new(plan,false,"Cible",0,model)
		card.name = "Offer"+str(i)
		card.position = Vector2(card_left(i),CARD_Y)
		card.size = CARD_SIZE
		card.toggle_mode = true
		card.tooltip_text = (J.Rewards.LABELS[loot.slots[i].rank]+"\n"+card.tooltip_text).strip_edges()
		card.accessibility_name += " · "+J.Rewards.LABELS[loot.slots[i].rank]
		card.focus_entered.connect(func(): focused_offer = card)
		card.pressed.connect(select_card.bind(i))
		add_child(card)
		cards.append(card)

func add_art(parent: Control, id: String, center: Vector2, side: float):
	var art := Art.new(id)
	art.name = "SourceArtifact_"+id
	art.size = Vector2(side,side)
	art.position = center-art.size*.5
	parent.add_child(art)

func build_boss():
	for i in loot.boss_offers.size():
		var offer: Dictionary = loot.boss_offers[i]
		var b := Button.new()
		b.name = "BossOffer"+str(i)
		b.position = Vector2(X+29+274*i,112)
		b.size = Vector2(258,366)
		b.toggle_mode = true
		b.pressed.connect(select_boss.bind(i))
		b.focus_entered.connect(func(): focused_offer = b)
		add_child(b)
		var accent := GREEN
		var title: String
		var detail: String
		var subtitle := "CARACTÉRISTIQUE"
		if offer.has("relic"):
			var id: String = offer.relic
			var rank := J.Rewards.RANKS.find(J.Relics.rarity(id))
			accent = RANK_TINT[rank]
			subtitle = "ARTEFACT   ·   "+ARTIFACT_RANKS[rank]
			title = J.Relics.name_of(id)
			detail = J.Relics.effect(id)
			if id == J.Relics.TREASURE:
				var projected := J.Relics.with_treasure(j.run.hero.stats,j.state.relics+[id],j.state.gold)
				detail += "\n\nBonus actuel   +%d à chacune" % (projected.luck-j.run.hero.stats.luck)
			add_art(b,id,Vector2(129,103),121)
		else:
			title = Rules.STAT_LABELS[offer.stat]
			detail = ui.boss_preview(offer)
			b.draw.connect(draw_seal.bind(b,accent))
			caption(b,"+%d" % offer.amount,10,52,238,98,48,PAPER,true)
		b.accessibility_name = title+" · "+subtitle
		if offer.has("amount"): b.accessibility_name += " +%d" % offer.amount
		b.tooltip_text = b.accessibility_name+"\n"+detail
		b.accessibility_description = detail
		caption(b,subtitle,9,10,240,26,13,accent)
		caption(b,title,9,161,240,56,19,PAPER,true)
		var body := caption(b,detail if offer.has("relic") else ui.boss_preview(offer,true),9,222,240,132,15,PALE)
		body.add_theme_constant_override("line_spacing",1)
		apply_ink(b)
		cards.append(b)

func select_card(i: int):
	chosen_card = i
	update_selection()

func select_relic(choice: int):
	var changed := chosen_relic != choice
	chosen_relic = choice
	if changed and relic_id == J.Relics.TREASURE:
		build_cards()
	update_selection()

func select_boss(i: int):
	chosen_boss = i
	update_selection()

func card_key() -> String:
	return j.visit.offers[chosen_card] if chosen_card >= 0 else ""

func update_selection():
	var message := "Sélectionne l’un des trois dons."
	var amount := 0
	if boss:
		confirm.disabled = chosen_boss < 0
		if chosen_boss >= 0: message = "Choix    ·    "+cards[chosen_boss].accessibility_name.split(" · ")[0]
	else:
		confirm.disabled = chosen_relic < 0 or chosen_card == -1
		$SkipCard.set_pressed_no_signal(chosen_card == -2)
		if not relic_id.is_empty():
			$TakeRelic.set_pressed_no_signal(chosen_relic == 1)
			$LeaveRelic.set_pressed_no_signal(chosen_relic == 0)
		var parts := PackedStringArray()
		if not relic_id.is_empty():
			parts.append(["Artefact laissé","Artefact pris"][chosen_relic] if chosen_relic >= 0 else "Décide pour l’artefact")
		var action_text := "Choisis une carte ou passe"
		if chosen_card >= 0: action_text = "Carte choisie"
		if chosen_card == -2: action_text = "Aucune carte"
		parts.append(action_text)
		message = "   ·   ".join(parts)
		if chosen_card != -1: amount = j.reward_gold(card_key(),chosen_relic == 1)
	for i in cards.size():
		cards[i].set_pressed_no_signal(i == (chosen_boss if boss else chosen_card))
	guidance.text = message
	wallet.text = "Bourse   %d PO" % (j.state.gold+amount)
	if amount > 0: wallet.text += "    ·    Obole  +%d PO" % amount
	j.set_meta(META,{"room":loot.room,"card":chosen_card,"relic":chosen_relic,"boss":chosen_boss})
	queue_redraw()

func approve():
	if submitted or confirm.disabled or not is_inside_tree(): return
	submitted = true
	confirm.disabled = true
	j.remove_meta(META)
	if boss:
		ui.map_action("boss_reward",chosen_boss)
	else:
		ui.map_action("elite_reward",{"card":card_key(),"take":chosen_relic == 1})

# Le clavier, la souris et la sélection ont trois traitements indépendants.
func command(id: String, title: String, x: float, y: float, w: float, handler: Callable, primary := false) -> Button:
	var b := action(title,x,y,w,handler)
	b.name = id
	b.toggle_mode = id in ["SkipCard","TakeRelic","LeaveRelic"]
	apply_ink(b,primary)
	return b

func box(fill: Color, border: Color, width := 1) -> StyleBoxFlat:
	var result := StyleBoxFlat.new()
	result.bg_color = fill
	result.border_color = border
	result.set_border_width_all(width)
	result.set_corner_radius_all(5)
	return result

func apply_ink(b: Button, primary := false):
	b.add_theme_stylebox_override("normal",box(Color("955527"),GOLD) if primary else box(Color("132633"),Color("546574")))
	b.add_theme_stylebox_override("hover",box(Color("744722") if primary else Color("243d49"),GOLD))
	b.add_theme_stylebox_override("pressed",box(Color("1a474a"),HIGHLIGHT,3))
	b.add_theme_stylebox_override("hover_pressed",box(Color("20494d"),HIGHLIGHT,3))
	b.add_theme_stylebox_override("disabled",box(Color("14232e"),Color("304656")))
	var focus := box(Color.TRANSPARENT,GOLD,1)
	focus.set_expand_margin_all(3.0)
	b.add_theme_stylebox_override("focus",focus)
	b.add_theme_color_override("font_disabled_color",MUTED)
	b.add_theme_color_override("font_color",PAPER if primary else PALE)
	b.add_theme_color_override("font_pressed_color",HIGHLIGHT)
	b.add_theme_color_override("font_hover_pressed_color",HIGHLIGHT)

func draw_seal(b: Button, tint: Color):
	var center := Vector2(129,103)
	b.draw_circle(center,52,Color("0a1a24"),true,-1,true)
	for radius in [46,52]:
		b.draw_arc(center,radius,0,TAU,64,tint,1.2,true)
	for i in 24:
		var dir := Vector2.from_angle(i*TAU/24)
		b.draw_line(center+dir*52,center+dir*(64 if i%6==0 else 57),tint,1.5,true)
	for side in [-1,1]:
		b.draw_line(center+Vector2(63*side,0),center+Vector2(87*side,0),tint,1,true)
		for i in 3:
			var start := center+Vector2((69+i*9)*side,0)
			for d in [-1,1]:
				b.draw_line(start,start+Vector2(-7*side,7*d),tint,2,true)

func _draw():
	draw_rect(Rect2(-80,-45,1280,720),Color("04091188"))
	draw_rect(PANEL.grow(5),Color("040810bd"))
	draw_rect(PANEL,Color("0c1926fa"))
	draw_rect(PANEL,Color("967651"),false,1.5)
	draw_rect(PANEL.grow(-6),Color("37505b"),false,1)
	for side in [-1,1]:
		for edge in [-1,1]:
			var corner := PANEL.get_center()+Vector2(side,edge)*(PANEL.size*.5-Vector2(6,6))
			draw_polyline(PackedVector2Array([corner-Vector2(22*side,0),corner-Vector2(0,22*edge)]),GOLD,1.3,true)
		var center := Vector2(PANEL.get_center().x,94)
		draw_line(center+Vector2(14*side,0),center+Vector2(398*side,0),Color("796142"),1.5,true)
		draw_colored_polygon(PackedVector2Array([center+Vector2(0,-5),center+Vector2(7*side,0),center+Vector2(0,5)]),GOLD)
	draw_line(Vector2(FIRST,558),Vector2(FIRST+WIDTH,558),Color("344853"),1)
	if not boss:
		draw_line(Vector2(FIRST,224),Vector2(FIRST+WIDTH,224),Color("344853"),1)
		if chosen_card >= 0:
			var rect := Rect2(card_left(chosen_card),CARD_Y,CARD_SIZE.x,CARD_SIZE.y)
			draw_rect(rect.grow(5),HIGHLIGHT,false,3)
