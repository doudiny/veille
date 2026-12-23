extends "res://tests/folio_visuals.gd"

var base_folder: String

func _initialize() -> void:
	if not OS.is_debug_build() or not windowed or "--test-profile" not in OS.get_cmdline_user_args():
		quit(1)
		return
	isolate_pointer()
	create_timer(180).timeout.connect(func(): quit(1))
	call_deferred("check")

# Mains arrangées sur l'aventure graine 2. La scène, les clics et la reprise sont ceux du jeu.
func prepare(keys: Array, section: String, gold := 0) -> void:
	folder = base_folder.path_join(section)
	await open_map(0)
	await travel("1c")
	var fight: Tests.C = scene.combat
	Mage.hand(fight,[])
	for key in keys: fight.hand.append(Tests.C.Instance.create(fight.deck,"rogue."+key))
	fight.gold = gold
	scene.after_action()
	await layout()
	assert(not scene.store.locked)

func press_named(key: String) -> void:
	await layout()
	var item: Button = scene.page.find_child(key,true,false)
	assert(item and not item.disabled and point(item,true),key)
	await layout()

func use(key: String) -> void:
	await layout()
	var item := card("rogue."+key)
	assert(item and not item.disabled and point(item,true),key)
	await layout()

func pending(kind: String) -> void:
	var before: Dictionary = scene.combat.snapshot()
	assert(scene.combat.choice.kind == kind)
	await open_map(0,true)
	assert(scene.combat.snapshot() == before and scene.combat.choice.kind == kind)
	await capture("choix-"+kind)

func corpses() -> void:
	await prepare(["c01","c03","c13","c07","c10","r21"],"motifs",40)
	await hand()
	var frame: Folio = card("rogue.r21").get_node("Folio")
	assert(frame.model.value == "Copie en main" and "−1" in frame.model.hint and frame.model.extra == "Épuisement")
	await capture("six-motifs")
	await press_named("Fouille")
	assert(scene.combat.rogue.corpses == 1 and scene.combat.energy == 2)
	var before: Dictionary = scene.combat.snapshot()
	await use("c10")
	await click("Annuler le choix")
	await layout()
	assert(scene.combat.snapshot() == before)
	await use("c10")
	await pending("corpses")
	await press_named("RogueOption_1")
	assert(scene.combat.block == 14 and scene.combat.rogue.corpses == 0 and not scene.combat.can_fouille())
	await use("r21")
	await pending("copy")
	assert(visible_note("reste en main") and visible_note("s’épuise"))
	await press_named("RogueOption_11")
	assert(16 in scene.combat.hand and scene.combat.preview(16).cost == 1)
	assert(11 in scene.combat.hand and 15 in scene.combat.exhausted and "exhaust" in scene.combat.preview(16).keywords)
	await capture("copie")

func payments() -> void:
	await prepare(["r19","c13","c05","r11","r09","c06"],"dette",4)
	await use("r19")
	var before: Dictionary = scene.combat.snapshot()
	await use("c13")
	await pending("debt")
	assert(scene.combat.choice.sacrifice == 2 and scene.combat.choice.gold_cost == 4)
	await click("Annuler le choix")
	await layout()
	assert(scene.combat.snapshot() == before)
	await use("c13")
	await press_named("RogueOption_1")
	assert(scene.combat.gold == 0 and scene.combat.hp == before.hp-2 and scene.combat.block == 8)
	await open_map(0,true)
	assert(scene.combat.gold == 0 and scene.combat.hp == before.hp-2 and scene.combat.block == 8)

func visible_note(part: String) -> bool:
	for item in scene.page.find_children("*","Label",true,false):
		if item.is_visible_in_tree() and part in item.text and SCREEN.encloses(item.get_global_rect()):
			return true
	return false

func premium(lethal: bool) -> void:
	await prepare(["r19","c06"],"sacrifice-mortel" if lethal else "sacrifice",4)
	if lethal: scene.combat.sacrifice(scene.combat.hp-3)
	await use("r19")
	var before: Dictionary = scene.combat.snapshot()
	await hand()
	var frame: Folio = card("rogue.c06").get_node("Folio")
	assert(frame.model.value == "+12 armure" and frame.model.hint == "4 PO + 3 PV" and frame.model.extra == "Non remboursée")
	await capture("mise-mixte")
	await use("c06")
	await pending("debt")
	assert(visible_note("Aucun remboursement"))
	assert(visible_note("Sacrifice mortel" if lethal else "Compléter avec des PV"))
	var action: Button = scene.page.find_child("RogueOption_1",true,false)
	assert(action and "4 PO" in action.text and "3 PV" in action.text and not action.tooltip_text.is_empty())
	await click("Annuler le choix")
	await layout()
	assert(scene.combat.snapshot() == before)
	if lethal: return
	await use("c06")
	await press_named("RogueOption_1")
	assert(scene.combat.hp == before.hp-3 and scene.combat.block == 12 and scene.combat.gold == 0)
	await open_map(0,true)
	assert(scene.combat.hp == before.hp-3 and scene.combat.block == 12 and scene.combat.gold == 0)
	assert(scene.combat.rogue.insurance == 0 and scene.combat.choice.is_empty())

func fate() -> void:
	await prepare(["l08","c07","c08","r04"],"des")
	await use("l08")
	assert(scene.combat.dice_log.since(0).is_empty() and not scene.page.find_child("DiceOverlay",true,false))
	await use("c07")
	var pair: Dictionary = scene.combat.pending_dice()
	assert(pair.rolls.size() == 2 and scene.combat.dice_log.serial == 1)
	await pending("die")
	var layer := scene.page.find_child("DiceOverlay",true,false) as Control
	assert(layer and layer.is_visible_in_tree() and layer.get("pair") and not layer.get("rolling"))
	assert(scene.combat.pending_dice() == pair and scene.combat.dice_log.since(0).is_empty())
	assert(not button("Annuler le choix"))
	var amount: int = scene.combat.choice.values[1]
	var hp: int = scene.combat.enemy_hp
	await press_named("RogueOption_1")
	assert(scene.combat.enemy_hp == hp-amount and scene.combat.energy == 0)
	assert(scene.combat.pending_dice().is_empty() and scene.combat.dice_log.since(0).is_empty())
	await prepare(["l09","r12","r21"],"heritage")
	await use("l09")
	await pending("heritage")
	await press_named("RogueOption_11")
	assert(scene.combat.preview(11).cost == 0 and 13 in scene.combat.discard and 10 in scene.combat.exhausted)
	var id: String = scene.combat.model_for(13).id
	await open_map(0,true)
	assert(scene.combat.preview(11).cost == 0 and scene.combat.model_for(13).id == id)
	await browse(13,"discard","malediction")

# Offres réellement générées. Retenir la première graine ajoutant un motif manquant.
func offers() -> void:
	var seen := {}
	var seeds := []
	for n in range(1,101):
		if seen.size() == Checks.MOTIFS.size(): break
		var j := Tests.start(n,0,2)
		if "1c" not in j.exits() or j.state.world.rooms["1c"].kind != "combat": continue
		assert(j.travel("1c") and Tests.finish_room(j))
		var catalog := j.fight.catalog
		var ids: Array = j.visit.offers
		var groups := ids.map(func(id): return Checks.kind(catalog.models[id]))
		if groups.all(func(key): return seen.has(key)): continue
		seeds.append(n)
		folder = base_folder.path_join("offre-"+str(n))
		var disk := Store.new(folder.path_join("0_"+str(root.size.x)))
		assert(disk.save(j.book))
		await open_map(0,true,n)
		assert(scene.journey.visit == j.visit)
		await capture("motifs")
		for i in ids.size():
			var item: Button = scene.page.get_child(0).get_node("Offer"+str(i))
			var frame: Folio = item.get_node("Folio")
			assert(frame_ok(frame,catalog.models[ids[i]]) and point(item))
			assert(frame.art_kind in Checks.MOTIFS)
			seen[frame.art_kind] = true
		await click("Passer")
		await layout()
		assert(scene.journey.state.mode == "map" and scene.book.active.deck.instances.size() == 10)
	assert(seen.size() == 6)
	print("Motifs en récompense · graines ",seeds)

func check() -> void:
	if not windowed:
		printerr("Les choix du Pilleur nécessitent une fenêtre.")
		quit(1)
		return
	base_folder = "user://tests/rogue_catalog_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	print(ProjectSettings.globalize_path(base_folder))
	for size in SIZES:
		root.size = size
		await corpses()
		await payments()
		await premium(false)
		await premium(true)
		await fate()
		await offers()
		print("OK / Pilleur 2c.2e ",size," · six motifs, Fouiller, copies, paiement, D20, Malédiction et reprises")
	quit()
