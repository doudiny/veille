extends "res://tests/card_motion_visuals.gd"

# Relever le panneau réel de chaque adversaire, y compris son échelle,
# avant le choix puis après la reconstruction qui suit sa résolution.
func intent_geometry(choosing := false) -> Dictionary:
	var areas := {"HeroVitals":control_bounds(display("HeroVitals"))}
	if choosing:
		areas["socle"] = Rect2(520,118,240,281)
		areas["confirmation"] = control_bounds(display("ConfirmDiscard"))
	var panels: Array = scene.page.find_children("Intent_*","PanelContainer",true,false)
	assert(panels.size() == scene.combat.living_targets().size())
	for panel in panels:
		assert(panel.is_visible_in_tree(),str(panel.name))
		areas[panel.name] = control_bounds(panel)
	for key in areas:
		var rect: Rect2 = areas[key]
		assert(rect.has_area() and SCREEN.encloses(rect),str(key,rect))
		for other in areas:
			if other != key:
				assert(not rect.intersects(areas[other]),str(key,rect," et ",other,areas[other]))
	return areas

func socket(id: int, kind: String, frozen: Array) -> bool:
	assert(visible("DiscardSocket") and visible("ConfirmDiscard"))
	intent_geometry(true)
	var base = display("DiscardSocket")
	var confirm := display("ConfirmDiscard") as Button
	assert(confirm.text == "Confirmer la défausse" and confirm.disabled == (id < 0))
	assert(scene.spells.selected == id and base.get("selected_id") == id)
	assert(visible("DiscardSelection") == (id >= 0))
	assert(scene.combat.casting.choice.kind == kind and Checks.state(scene.combat) == frozen)
	assert(not button("Terminer le tour"))
	assert((button("Annuler le choix") != null) == (kind == "oblivion"))
	if id >= 0:
		var rect: Rect2 = base.call("card_rect")
		assert(rect.size.y > 160 and rect.has_point(control_center(display("DiscardSelection"))))
		assert(rect.end.y <= control_bounds(scene.fan).position.y+1)
		assert(not rect.intersects(control_bounds(confirm)))
	return true

func pick(id: int, animate := false) -> void:
	var item: Button = scene.fan._buttons[id]
	assert(not item.disabled and item.is_visible_in_tree() and point(item,true),str(id))
	await frames()
	var base = display("DiscardSocket")
	if animate: assert(base.call("is_moving"))
	await create_timer(.35).timeout
	assert(not base.call("is_moving") and scene.spells.selected == id)

func clear_selected() -> void:
	assert(point(display("DiscardSelection"),true))
	await create_timer(.35).timeout
	assert(scene.spells.selected < 0 and not visible("DiscardSelection"))

func confirm_selected(id: int, reduced: bool) -> void:
	var rect: Rect2 = display("DiscardSocket").call("card_rect")
	assert(point(display("ConfirmDiscard"),true))
	await frames()
	assert(not visible("DiscardSocket") and scene.combat.casting.choice.is_empty())
	var transfer = flight("discard",id,reduced)
	assert(transfer.source == "choice")
	near(transfer.start,rect.get_center())
	near(transfer.end,control_center(scene.fan.discard_pile))

func mandatory(reduced: bool) -> Array:
	var suffix := "_reduit" if reduced else ""
	duel("choix"+suffix,reduced)
	await layout()
	var f: C = scene.combat
	var normal := intent_geometry()
	var drawn: int = f.draw_pile.back()
	var old: int = f.hand[0] if f.hand[0] != 8 else f.hand[1]
	assert(point(scene.aim.buttons[8],true))
	await layout()
	assert(f.hand.back() == drawn and f.hand.size() == 8 and f.discard == [8])
	var frozen := Checks.state(f)
	var saved: Dictionary = scene.book.document().duplicate(true)
	var cursor: int = f.card_motion.serial
	assert(socket(-1,"discard",frozen))
	await photo("socle_vide"+suffix)
	await pick(old,not reduced)
	assert(socket(old,"discard",frozen))
	await pick(drawn,not reduced)
	assert(socket(drawn,"discard",frozen))
	await photo("remplacement"+suffix)
	await clear_selected()
	assert(socket(-1,"discard",frozen))
	await pick(drawn)
	assert(point(button("Deck · 10 "),true))
	await frames(5)
	assert(point(scene.get_node("DeckView/Close"),true))
	await frames(5)
	assert(socket(drawn,"discard",frozen) and flights().is_empty())
	assert(f.card_motion.since(cursor).is_empty())
	same_on_disk(saved)
	await restored(saved)
	f = scene.combat
	assert(socket(-1,"discard",frozen))
	await photo("reprise_imposee"+suffix)
	await pick(drawn)
	await confirm_selected(drawn,reduced)
	assert(f.hand.size() == 7 and f.discard == [8,drawn] and f.metrics.cards_played == 1)
	assert(not f.choose_card(drawn) and f.energy == 3)
	await photo("du_socle"+suffix)
	await layout()
	assert(intent_geometry() == normal)
	await restored(scene.book.document().duplicate(true))
	assert(intent_geometry() == normal)
	assert(scene.combat.discard == [8,drawn] and not visible("DiscardSocket"))
	return Checks.state(scene.combat)

func optional() -> bool:
	# Le boss fournit la Malédiction par son attaque. La première mise en
	# place est une vraie sauvegarde de duel au début du tour du joueur.
	var path := folder.path_join("oubli_%d" % root.size.x)
	var source := Checks.Abbot.Q.battle(Checks.Abbot.KEY,16)
	var curse := Checks.Abbot.draw_curse(source)
	var other: int = source.hand[0] if source.hand[0] != curse else source.hand[1]
	var before := Checks.state(source)
	Checks.Multi.save(source,path)
	await open_group("oubli",16,2,1,true,Checks.Abbot.KEY)
	var normal := intent_geometry()
	assert(Checks.state(scene.combat) == before)
	assert(point(scene.aim.buttons[curse],true))
	await layout()
	var frozen := Checks.state(scene.combat)
	assert(socket(-1,"oblivion",frozen) and scene.fan._buttons[curse].disabled)
	await pick(other,true)
	assert(socket(other,"oblivion",frozen))
	await photo("annulation_possible")
	assert(point(button("Annuler le choix"),true))
	await layout()
	assert(Checks.state(scene.combat) == before and not visible("DiscardSocket"))
	assert(intent_geometry() == normal)
	assert(point(scene.aim.buttons[curse],true))
	await layout()
	await pick(other)
	var saved: Dictionary = scene.book.document().duplicate(true)
	await restored(saved)
	assert(socket(-1,"oblivion",frozen))
	await pick(other)
	await confirm_selected(other,false)
	var burn = flight("exhaust",curse)
	near(burn.end,control_center(scene.fan.exhausted_pile))
	await frames(5)
	await photo("deux_destinations")
	await layout()
	assert(intent_geometry() == normal)
	var f: C = scene.combat
	assert(f.discard.count(other) == 1 and f.exhausted.count(curse) == 1 and f.energy == source.energy)
	assert(Checks.Abbot.conserved(f) and not f.choose_card(other))
	return true

func large_hand() -> bool:
	var cards := ["focus"]
	for i in 13: cards.append("barrier")
	var f := F.battle("mage",cards,[],[])
	await study(f,"grande_main")
	var normal := intent_geometry()
	assert(f.hand.size() == 14 and point(scene.aim.buttons[10],true))
	await layout()
	var frozen := Checks.state(f)
	assert(socket(-1,"discard",frozen) and visible("HandScroll"))
	await pick(11)
	var at := control_center(scene.fan)
	move(at)
	for i in 8:
		press(at,true,MOUSE_BUTTON_WHEEL_DOWN)
		press(at,false,MOUSE_BUTTON_WHEEL_DOWN)
	move(EMPTY)
	await settle()
	var drawn: int = f.hand.back()
	assert(scene.fan.offset > 0 and socket(11,"discard",frozen))
	await pick(drawn)
	assert(socket(drawn,"discard",frozen))
	await photo("quatorze_cartes")
	await confirm_selected(drawn,false)
	await layout()
	assert(f.hand.size() == 13 and 11 in f.hand and f.discard == [10,drawn])
	assert(intent_geometry() == normal)
	return true
