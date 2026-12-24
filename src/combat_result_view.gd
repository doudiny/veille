extends "res://src/abbey_view.gd"

# La scène reste visible et ne reçoit plus de commandes. Seule l’offre
# sauvegardée est utilisée, y compris lors d’un retour du journal ou du Deck.
var panel := Rect2()
var accent := GOLD
var line_y := 0.0

func open(host) -> void:
	ui = host
	j = ui.journey
	name = "CombatResult"
	ui.clear_page()
	ui.page.add_child(self)
	custom_minimum_size = Vector2(1120,630)
	if not ui.stage.visible:
		if j != null and j.state.mode == "reward":
			ui.stage.restore_reward(j.run.hero)
		elif ui.combat:
			ui.stage.sync(ui.combat,ui.hero.get("race_id","human"),ui.hero.id)
	if j != null and j.state.mode == "reward":
		panel = Rect2(326,5,824,612)
		line_y = 103
		text_at("V I C T O I R E      /      É T A P E    %d" % (j.state.path.size()-1),160,29,800,14,GOLD)
		text_at("Butin de la rencontre",160,52,800,30,PALE,true)
		show_reward()
		action("Journal",187,554,138,ui.map_journal)
		ui.deck_button(self).position = Vector2(353,558)
		ui.incarnation.button(self).position = Vector2(499,556)
		action("Retour aux profils",691,554,221,ui.show_classes)
		# Les commandes de l’offre restent accessibles par leur identifiant
		# et se décalent ensemble pour laisser le héros dans le cadre.
		for item in get_children():
			item.position.x += panel.position.x-148.0
	else:
		summary()
	# Le gain de rencontre a son propre mouvement dès la première image.
	if ui.artifacts.pending_event.is_empty():
		modulate.a = 0
		create_tween().tween_property(self,"modulate:a",1.0,.19)

func cause() -> String:
	var fight = ui.combat
	var reason: String = fight.last_damage.get("cause",fight.last_damage.get("kind",""))
	if reason == "poison": return "Poison"
	if reason == "sacrifice": return "Sacrifice"
	if reason == "curse.guilt": return "Malédiction de fin de tour"
	if fight.group:
		return J.C.Formation.MODELS[fight.focus.model].name
	return J.C.Data.WATCHER.name

func summary() -> void:
	var fight = ui.combat
	var lost: bool = fight.outcome == J.C.Outcome.DEFEAT
	var world_end: bool = j != null and j.state.mode == "complete"
	var returning: bool = j != null and j.state.mode == "map"
	var x := 20.0 if lost else 425.0
	panel = Rect2(x,114,680,384)
	line_y = 232
	if lost: accent = Color("eb9e82")
	var context: String = "DUEL    ·    TOUR %d" % fight.turn
	if j != null: context = "ABBAYE    ·    ÉTAPE %d / 15    ·    TOUR %d" % [j.state.path.size()-1,fight.turn]
	text_at(context,x,145,680,14,accent)
	var title := "Défaite" if lost else "L’abbaye traversée" if world_end else "Victoire"
	text_at(title,x,170,680,37,PALE,true)
	var headline := "Le passage est libre"
	if lost: headline = "Dernier coup   ·   "+cause()
	elif returning:
		var loot: Dictionary = j.visit.loot
		headline = "Or acquis   +%d PO    ·    Primes déjà reçues   +%d PO" % [loot.gold,loot.bounty]
	elif world_end:
		if j.state.world.version >= 6:
			headline = "Fragment reçu   ·   " + J.Events.FRAGMENTS[j.state.world.boss]
		else:
			headline = "Au sommet du beffroi, la cloche s’est tue." if j.state.world.version >= 3 else "Fin du parcours de test"
	if j != null and j.visit.has("flame_heal"): headline += "    ·    +%d PV" % j.visit.flame_heal
	text_at(headline,x,254,680,19,accent,true)
	var details: Dictionary = fight.metrics
	var fallen: String = "1 ennemi éliminé" if details.kills == 1 else "%d ennemis éliminés" % details.kills
	text_at("%s    ·    %s    ·    %d PO" % [ui.hero.name,fallen,j.state.gold if j != null else fight.gold],x,304,680,17,PALE)
	text_at("Dégâts    ·    Infligés %d    ·    Bloqués %d    ·    Subis %d" % [details.damage_dealt,details.blocked,details.damage_taken],x,339,680,16,MUTED)
	if returning:
		action("Continuer",x+210,407,260,ui.show_journey)
	elif j != null:
		action("Retour aux profils",x+210,407,260,ui.show_classes)
	else:
		action("Rejouer · même graine",x+80,407,245,ui.replay)
		action("Retour aux profils",x+355,407,245,ui.show_classes)

func _draw() -> void:
	draw_rect(Rect2(-80,-45,1280,720),Color("04091188"))
	draw_rect(panel.grow(5),Color("040810bd"))
	draw_rect(panel,Color("0c1926fa"))
	draw_rect(panel,Color("967651"),false,1.5)
	draw_rect(panel.grow(-6),Color("37505b"),false,1)
	var center := Vector2(panel.get_center().x,line_y)
	for side in [-1,1]:
		var length := panel.size.x*.38
		draw_line(center+Vector2(14*side,0),center+Vector2(length*side,0),Color("796142"),1.5,true)
		for edge in [-1,1]:
			var corner := panel.get_center()+Vector2(side,edge)*(panel.size*.5-Vector2(6,6))
			draw_polyline(PackedVector2Array([corner-Vector2(24*side,0),corner-Vector2(0,24*edge)]),accent,1.4,true)
	draw_colored_polygon(PackedVector2Array([center+Vector2(0,-6),center+Vector2(6,0),center+Vector2(0,6),center+Vector2(-6,0)]),accent)
	if panel.size.y > 500: draw_line(Vector2(center.x-356,541),Vector2(center.x+356,541),Color("344853"),1)

func show_reward() -> void:
	var loot: Dictionary = j.visit.get("loot",{})
	var acquired := "Offre historique   ·   +5 PO après ton choix, même en passant"
	if not loot.is_empty():
		acquired = "Or acquis   +%d PO     ·     Primes déjà reçues   +%d PO" % [loot.gold,loot.bounty]
		if J.Events.FRAGMENTS.has(loot.get("source")):
			acquired += "     ·     Fragment reçu    "+J.Events.FRAGMENTS[loot.source]
		elif loot.fragment:
			acquired += "     ·     Fragment d’âme enregistré (test)   ·   " + J.C.Formation.MODELS[loot.source].name
	text_at(acquired,160,115,800,15,GREEN)
	var headline: String = j.visit.get("revelation","Le passage est libre")
	if J.Events.OBJECTS.has(j.visit.encounter):
		headline = J.Events.OBJECTS[j.visit.encounter]+"   ·   "+("« Elle répond encore. »" if j.visit.get("listened",false) else "Voir le journal")
	if j.visit.has("flame_heal"): headline += "    ·    +%d PV" % j.visit.flame_heal
	if j.visit.has("relic"):
		var id: String = j.visit.relic
		var icon := preload("res://veille_visuals/relics/relic_art.gd").new(id)
		icon.name = "SourceArtifact_"+id
		icon.size = Vector2(54,54)
		icon.position = Vector2(189,133)
		add_child(icon)
		text_at("Artefact   ·   "+J.Relics.name_of(id),160,140,800,18,GOLD,true)
		text_at(J.Relics.effect(id),160,165,800,15,PALE)
	else:
		text_at(headline,160,150,800,19,PALE,true)
	var obol := j.reward_gold("",false)
	var note := "Choisis une carte ou passe sans compensation."
	if obol > 0: note = "Obole du quêteur   ·   +%d PO si tu passes." % obol
	if loot.get("provisional",false): note += "    ·    Cartes de départ et rareté provisoires"
	if j.visit.offers.is_empty(): note = "Aucune carte disponible. Passe pour continuer."
	if j.visit.has("relic"): note = headline
	text_at(note,160,195,800,14,MUTED)
	var catalog := J.Unlocks.apply_to(J.C.Catalog.revision(ui.book.active.deck.catalog_version),j.state.get("content",{}))
	for i in j.visit.offers.size():
		var key: String = j.visit.offers[i]
		var model: Dictionary = catalog.models[key]
		# Une offre a un prix de base, hors remises limitées au combat.
		var effects := J.C.Effects.new({})
		var plan := J.C.Resolver.plan(model,j.effective_stats(),0,effects,{},{},false,-1,false,false,{"gold":j.state.gold})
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
	action("Passer  ·  +%d PO" % obol if obol else "Passer",430,487,260,ui.map_action.bind("reward",""))
