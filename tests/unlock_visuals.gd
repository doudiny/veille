extends "res://tests/progression_visuals.gd"

# Le lanceur hérité exige une vraie fenêtre, les assertions et --test-profile.
const Unlocks = preload("res://tests/unlock_cases.gd")
const Saves = preload("res://tests/unlock_saves.gd")
const F = preload("res://tests/unlock_combat.gd")
const Relics = preload("res://src/relic_catalog.gd")
const Folio = preload("res://veille_visuals/folio/folio.gd")
const EMBLEMS = {"warrior.l05":"rampart","mage.l07":"midnight","rogue.l10":"share"}

func check() -> void:
	isolate_pointer()
	folder = "user://tests/unlock_ui_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	print("Captures des déblocages · ",ProjectSettings.globalize_path(folder))
	var pending := Unlocks.win(Cases.victories(1),"warrior")
	var masters := {}
	for id in Cases.CLASSES: masters[id] = Unlocks.campaign(id,16)
	var source := mastery_offer(masters.warrior)
	for size in SIZES:
		root.size = size
		assert(await pair(pending.book))
		for id in Cases.CLASSES: assert(await pages(masters[id],id))
		assert(await receive(source))
		assert(await passive_items())
		assert(await capacity() and await dig())
		assert(root.size == size)
		print("OK / Déblocages en fenêtre 3a.5c.2 · ",size," · 28 illustrations, navigation, offre, inventaire, file et fouille")
	scene.free()
	quit(0)

func page_info(item: Dictionary, index: int, count: int) -> bool:
	var panel := scene.page.find_child("UnlockGallery",true,false) as Control
	assert(panel and panel.is_visible_in_tree() and panel.get_meta("reward_id") == item.id)
	var art := panel.find_child("RewardArt",true,false) as Control
	assert(art and art.is_visible_in_tree() and art.size.x >= 100 and art.size.y >= 100)
	var model: Dictionary
	var grade := content(panel,"RewardKind").to_lower()
	var description := content(panel,"RewardEffect")
	if item.kind == "relic":
		model = Relics.models[item.id]
		assert(art.get_meta("art_kind") == item.id and model.effect in description)
		assert("artefact" in grade and "passif" in grade)
		if item.id in ["vigil_inkwell", "fourth_seal"]:
			assert("reliquaire" in grade)
		assert(art.get_children().any(func(c): return c.is_visible_in_tree() and c.get("relic_id") == item.id))
	else:
		var id: String = item.id.get_slice(".",0)
		var catalog := Unlocks.catalog(id,Unlocks.U.snapshot(Unlocks.profile(10),id))
		model = catalog.models[item.id]
		assert(art.get_meta("art_kind") == Folio.illustration(item.id).kind)
		if EMBLEMS.has(item.id):
			assert(art.get_meta("art_kind") == EMBLEMS[item.id],item.id)
		else: assert(art.get_meta("art_kind") != "fallback",item.id)
		assert(model.description in description and "%d énergie" % model.cost in grade,item.id)
	assert(content(panel,"RewardName") == model.name)
	assert({"common":"commun","rare":"rare","legendary":"légendaire"}[model.rarity] in grade)
	assert("prochain départ" in content(panel,"RewardHint"))
	var location := content(panel,"RewardPage")
	assert("Niveau %d" % item.level in location)
	if count > 1: assert("%d / %d" % [index+1,count] in location)
	assert(panel.get_node("PreviousReward").disabled == (index == 0))
	assert(panel.get_node("NextReward").disabled == (index == count-1))
	var zone := control_bounds(panel).grow(1)
	for label in panel.find_children("*","Label",true,false):
		assert(zone.encloses(control_bounds(label)),str(item.id,label.name))
	var text := panel.get_node("RewardEffect") as Label
	assert(text.get_line_count() * text.get_line_height() <= text.size.y+1,item.id)
	assert(not control_bounds(text).intersects(control_bounds(panel.get_node("RewardHint"))),item.id)
	return true

func pair(book: Cases.Book) -> bool:
	assert(await open_profile("paire",book))
	await click("Reprendre l’aventure")
	await layout()
	scene.stage.reduce_effects(false)
	assert(await tap("BossOffer0") and await tap("ConfirmReward"))
	await create_timer(1.5).timeout
	await layout()
	var fixed: Dictionary = scene.book.document().duplicate(true)
	var rewards := Unlocks.rewards("warrior",3)
	assert(fixed.profile.class_xp.warrior == 200 and fixed.history.back().experience.rewards == rewards)
	assert(page_info(rewards[0],0,2))
	await capture("paire")
	assert(await tap("NextReward") and page_info(rewards[1],1,2))
	assert(await tap("PreviousReward") and page_info(rewards[0],0,2))
	assert(await tap("ContinueXP") and await tap("TrialButton"))
	assert(scene.combat.catalog.general.size() == 18)
	await click("Rejouer · même graine")
	await layout()
	assert(scene.combat.catalog.general.size() == 18 and scene.book.document() == fixed)
	assert(await open_profile("paire") and await tap("LastXP"))
	assert(page_info(rewards[0],0,2) and await tap("NextReward") and page_info(rewards[1],1,2))
	assert(await tap("ContinueXP"))
	return scene.book.document() == fixed and scene.store.load_profile().document() == fixed

# Relecture des reçus réels. Les anciens paliers sont présentés au même
# composant, sans créer d’entrée fictive ni modifier l’historique.
func pages(book: Cases.Book, id: String) -> bool:
	assert(await open_profile("maitre_"+id,book))
	var fixed := book.document().duplicate(true)
	var seen := []
	for entry in book.history:
		if entry.class_id != id or entry.experience.rewards.is_empty(): continue
		var items: Array = entry.experience.rewards
		if items[0].level == 10:
			assert(await tap("LastXP") and "maîtrise" in content(scene.page,"XPLevel").to_lower())
		else:
			scene.show_experience(entry,scene.show_classes)
			await layout()
		for i in items.size():
			if i > 0: assert(await tap("NextReward"))
			assert(page_info(items[i],i,items.size()))
			assert(items[i].id not in seen)
			seen.append(items[i].id)
			if items[i].level == 10 or items[i].kind == "relic": await capture(items[i].id)
		assert(await tap("ContinueXP") and scene.book.document() == fixed)
	assert(seen.size() == (10 if id == "rogue" else 9))
	return scene.store.load_profile().document() == fixed and not scene.store.locked

func mastery_offer(book: Cases.Book) -> Tests.J:
	var key := "warrior.l05"
	var copy := Cases.Book.new(book.document().duplicate(true))
	var n := Saves.seed_for(copy,"warrior",key,Unlocks.U.snapshot(copy.profile,"warrior"))
	var j := Cases.begin_run(copy,"warrior",n)
	assert(j.travel("1c") and Cases.Loot.World.clear_fight(j) and key in j.visit.offers)
	print("Offre de maîtrise en 1c · graine ",n)
	return j

func receive(source: Tests.J) -> bool:
	assert(await open_profile("offre",source.book))
	await click("Reprendre l’aventure")
	await layout()
	for i in 20: await process_frame
	assert(is_equal_approx(scene.page.get_node("CombatResult").modulate.a,1.0))
	var name := "Offer%d" % source.visit.offers.find("warrior.l05")
	var offer := scene.find_child(name,true,false) as Button
	assert(offer and point(offer) and "Légendaire" in offer.tooltip_text)
	assert(scene.book.document() == source.book.document())
	await capture("offre")
	assert(await tap(name) and scene.journey.state.mode == "map")
	assert(scene.book.active.deck.instances.back().card_id == "warrior.l05")
	return scene.store.load_profile().document() == scene.book.document()

func passive_items() -> bool:
	# Planche d’inventaire locale. Aucun ajout au profil ni au parcours.
	var owned := []
	for id in Unlocks.RELICS: owned.append_array(Unlocks.RELICS[id].values())
	var fixed: Dictionary = scene.book.document().duplicate(true)
	var inventory = scene.Inventory.new()
	inventory.open(scene,owned,0)
	await layout()
	for key in owned:
		var icon: Control
		var text: Label
		for node in inventory.find_children("*","Control",true,false):
			if node.get("relic_id") == key: icon = node
			if node is Label and node.text == Relics.models[key].effect: text = node
		assert(icon and text and icon.is_visible_in_tree() and text.is_visible_in_tree(),key)
		assert(not control_bounds(icon).intersects(control_bounds(text)),key)
		assert(text.get_line_count()*text.get_line_height() <= text.size.y+1,key)
	await capture("inventaire")
	assert(await tap("Close"))
	return scene.book.document() == fixed

# Même voie que l'essai du don. Les mains aménagées sont limitées à ce duel
# temporaire afin de contrôler la file maximale et le bouton sans énergie.
func trial(f: Tests.C) -> void:
	scene.trial_active = true
	scene.journey = null
	scene.run_seed = f._seed
	scene.run = f._start.duplicate(true)
	scene.run.deck = f.deck.duplicate(true)
	scene.hero = scene.run.hero
	scene.combat = f
	scene.stage.sync(f,scene.hero.race_id,scene.hero.id)
	scene.show_combat()
	await layout()
	var labels: Array = scene.page.find_children("*","Label",true,false)
	assert(labels.any(func(l): return l.is_visible_in_tree() and "GRAINE" in l.text and "%06d" % f._seed in l.text))

func capacity() -> bool:
	var fixed: Dictionary = scene.book.document().duplicate(true)
	var f := F.battle("mage",["l07","r07","r07","r07","r07"],["fourth_seal","vigil_inkwell"],[])
	f.energy = 5
	for i in 4: assert(f.play(10+i))
	await trial(f)
	assert("4 / 4" in content(scene.page,"CastCapacity"))
	var ring := scene.page.find_child("CastingRing",true,false) as Control
	var saved := f.snapshot().duplicate(true)
	assert(ring and point_spell(10))
	await create_timer(.30).timeout
	assert(ring.get("inspected_id") == 10)
	var list := scene.page.find_child("CastingList",true,false) as Control
	assert(list and list.is_visible_in_tree())
	var entries := list.find_children("CastRow_*","BaseButton",true,false)
	assert(entries.size() == 4)
	for index in 4:
		var id := 10+index
		var entry := entries[index] as BaseButton
		assert(entry.is_visible_in_tree() and entry.name == "CastRow_%d" % id)
		var title := entry.get_node("Title") as Label
		var effect := entry.get_node("Effect") as Label
		var value := "24 dégâts" if index == 0 else "+2 énergie"
		assert(title.is_visible_in_tree() and title.text.begins_with(f.model_for(id).name))
		assert(effect.is_visible_in_tree() and value in effect.text and value in entry.tooltip_text,effect.text)
		assert(value in title.tooltip_text and (index > 0 or "12" in title.tooltip_text))
		for line in [title,effect]:
			var font: Font = line.get_theme_font("font")
			var px: int = line.get_theme_font_size("font_size")
			var width := font.get_string_size(line.text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
			assert(width <= line.size.x,str(line.text," · ",width," / ",line.size.x))
	assert(f.snapshot() == saved)
	await capture("incantations")
	await click("Rejouer · même graine")
	await layout()
	assert("0 / 4" in content(scene.page,"CastCapacity"))
	var after := scene.page.find_child("CastingRing",true,false) as Control
	assert(not after or not after.is_visible_in_tree())
	return scene.book.document() == fixed

func dig() -> bool:
	var fixed: Dictionary = scene.book.document().duplicate(true)
	var f := F.battle("rogue",["c17"],["gravedigger_shovel","gold_tooth","mortician_needle"],[])
	f.energy = 0
	await trial(f)
	var action := scene.page.find_child("Fouille",true,false) as Button
	assert(action and "0 énergie" in action.text and "insuffisante" not in action.tooltip_text)
	await capture("fouille")
	assert(await tap("Fouille") and f.rogue.corpses == 1 and f.energy == 0)
	assert(scene.page.find_child("Fouille",true,false).disabled)
	return scene.book.document() == fixed and scene.store.load_profile().document() == fixed
