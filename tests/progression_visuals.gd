extends "res://tests/map_visuals.gd"

const Cases = preload("res://tests/progression_checks.gd")
const NAMES = {"warrior":"Guerrier","mage":"Reliquaire","rogue":"Pilleur"}

func _initialize() -> void:
	if not OS.is_debug_build() or not windowed or "--test-profile" not in OS.get_cmdline_user_args():
		quit(1)
		return
	create_timer(150).timeout.connect(func(): quit(1))
	call_deferred("check")

func check() -> void:
	folder = "user://tests/class_xp_ui_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	print("Captures XP · ",ProjectSettings.globalize_path(folder))
	var master := Cases.victories(16)
	var mixed := Cases.separate_statistics(folder.path_join("deux_modes"))
	for size in SIZES:
		root.size = size
		assert(await first_run())
		assert(await defeat())
		assert(await victory())
		assert(await maximum(master))
		assert(await statistics(mixed))
		assert(root.size == size)
		print("OK / XP 3a.5c.1 · ",size," · profils, abandon, mort, don, maîtrise, relecture et statistiques")
	scene.free()
	quit(0)

func open_profile(key: String, book = null, custom := false) -> bool:
	if is_instance_valid(scene): scene.free()
	var path := folder.path_join("%s_%d" % [key,root.size.x])
	var disk := Store.new(path)
	if book: assert(disk.save(book))
	scene = load("res://main.tscn").instantiate()
	scene.store = disk
	scene.profile_base = path
	scene.sandbox = true
	scene.map_mode = true
	scene.progression_mode = true
	scene.custom_seed = custom
	scene.run_seed = 2
	root.add_child(scene)
	scene.stage.reduce_effects(true)
	await layout()
	assert(scene.store.path == disk.path and not disk.locked)
	if book: assert(scene.book.document() == book.document())
	return true

func tap(id: String) -> bool:
	var target := scene.find_child(id,true,false) as Button
	assert(target and target.is_visible_in_tree() and not target.disabled and point(target,true),id)
	await layout()
	return true

func content(parent: Node, id: String) -> String:
	var label := parent.find_child(id,true,false) as Label
	assert(label and label.is_visible_in_tree() and not label.text.is_empty(),id)
	return label.text

func strip(count: int) -> bool:
	var ribbon := scene.find_child("ClassStrip",true,false) as Control
	assert(ribbon and ribbon.is_visible_in_tree())
	var seen := []
	for id in Cases.CLASSES:
		var part := ribbon.find_child("Class_"+id,true,false) as Control
		assert(part and NAMES[id].to_lower() in content(part,"Title").to_lower())
		var state := content(part,"State").to_lower()
		if Cases.CLASSES.find(id) >= count:
			var required: String = NAMES[Cases.XP.REQUIREMENTS[id]]
			assert(required.to_lower() in state and "2" in state,state)
		else:
			var status := Cases.XP.status(scene.book.profile,id)
			assert("niveau %d" % status.level in state,state)
			if status.level == 10: assert("maîtrise" in state and "/" not in state)
		var area := control_bounds(part)
		for rect in seen: assert(not area.intersects(rect))
		seen.append(area)
	var choices: Array = scene.options.classes
	var races := []
	assert(choices.size() == 3)
	for h in choices:
		assert(h.id in Cases.CLASSES.slice(0,count) and h.race_id not in races)
		races.append(h.race_id)
	for id in Cases.CLASSES.slice(0,count):
		assert(choices.any(func(h): return h.id == id))
	return true

func summary(key: String, before: int, after: int, gained: int, opened := "") -> bool:
	var timer := create_timer(5)
	while not scene.find_child("ExperienceSummary",true,false) and timer.time_left > 0:
		await process_frame
	await layout()
	var panel := scene.find_child("ExperienceSummary",true,false) as Control
	assert(panel and panel.is_visible_in_tree(),key)
	if not scene.stage.impacts.reduced: await create_timer(1.4).timeout
	var entry: Dictionary = scene.book.history.back()
	assert(NAMES[entry.class_id] in content(panel,"XPClass"))
	assert("+%d XP" % (entry.depth*5) == content(panel,"RankGain"))
	assert(("+25 XP" if entry.experience.boss else "+0 XP") == content(panel,"BossGain"))
	var level := content(panel,"XPLevel")
	assert(str(Cases.XP.level(after)) in level)
	assert("+%d XP" % gained == content(panel,"XPGained"))
	assert(content(panel,"XPBefore").ends_with("%d XP" % before))
	assert(content(panel,"XPAfter").ends_with("%d XP" % after))
	var bar := panel.find_child("XPBar",true,false) as ProgressBar
	if after == 1600:
		assert("maîtrise" in level.to_lower() and (not bar or not bar.is_visible_in_tree()))
	else:
		assert(bar and bar.is_visible_in_tree())
		var state := Cases.XP.status(scene.book.profile,entry.class_id)
		assert(bar.value == after-state.floor_xp and bar.max_value == state.next_xp-state.floor_xp)
	if not opened.is_empty():
		assert(opened.to_lower() in content(panel,"XPUnlock").to_lower())
		assert("2" in content(panel,"XPMilestones"))
	else:
		assert(entry.experience.unlocked.is_empty())
	var next := content(panel,"XPNext")
	if not Cases.XP.status(scene.book.profile,"mage").unlocked:
		assert("Reliquaire" in next and "Guerrier" in next)
	elif not Cases.XP.status(scene.book.profile,"rogue").unlocked:
		assert("Pilleur" in next and "Reliquaire" in next)
	assert(scene.book.active.is_empty() and scene.book.history.back().experience.gained == gained)
	var fixed: Dictionary = scene.book.document().duplicate(true)
	assert(scene.store.load_profile().document() == fixed and not scene.store.locked)
	await capture(key)
	assert(await tap("ContinueXP"))
	assert(not scene.find_child("ExperienceSummary",true,false) and scene.book.document() == fixed)
	return true

func first_run() -> bool:
	assert(await open_profile("depart") and strip(1))
	await capture("sanctuaire")
	await click("Choisir")
	await click("Emporter")
	await click("Entrer dans l’abbaye")
	await create_timer(.6).timeout
	await layout()
	var original: Dictionary = scene.book.document().duplicate(true)
	assert(scene.journey.state.progression and not scene.journey.state.custom_seed)
	await click("Abandonner")
	await click("Continuer l’aventure")
	await layout()
	assert(scene.book.document() == original and scene.store.load_profile().document() == original)
	assert(take_exit("1c"))
	await layout()
	original = scene.book.document().duplicate(true)
	await click("Abandonner")
	await capture("confirmation")
	await click("Continuer l’aventure")
	await layout()
	assert(scene.journey.state.mode == "combat" and scene.book.document() == original)
	await click("Abandonner")
	await click("Confirmer l’abandon")
	assert(await summary("abandon",0,5,5))
	assert(scene.book.profile.abandons == 1 and scene.book.profile.deaths == 0)
	assert(await open_profile("depart") and strip(1))
	assert(await tap("LastXP"))
	assert(await summary("relecture",0,5,5))
	var fixed: Dictionary = scene.book.document().duplicate(true)
	await click("Profils de test")
	await click("Nouvel essai")
	await layout()
	assert(scene.profile_slot > 0 and scene.store.path.begins_with(scene.profile_base.path_join("essais/")))
	assert(scene.book.history.is_empty() and scene.book.profile.class_xp.warrior == 0 and strip(1))
	await click("Choisir")
	await click("Emporter")
	await click("Entrer dans l’abbaye")
	await create_timer(.6).timeout
	await click("Retour aux profils")
	await click("Abandonner")
	await click("Confirmer l’abandon")
	assert(await summary("rang_zero",0,0,0))
	await click("Profils de test")
	await capture("profils")
	await click("Profil habituel")
	await layout()
	return scene.profile_slot == 0 and scene.book.document() == fixed and scene.book.profile.class_xp.warrior == 5

func defeat() -> bool:
	var j := Cases.begin_run(Cases.before_unlock())
	assert(j.travel("1c"))
	j.fight.sacrifice(j.fight.hp-1)
	assert(j.record() and j.fight.hp == 1)
	assert(await open_profile("mort",j.book))
	await capture("pause")
	await click("Abandonner")
	await click("Garder en pause")
	await layout()
	assert(scene.book.document() == j.book.document())
	await click("Reprendre l’aventure")
	await layout()
	scene.stage.reduce_effects(false)
	assert(scene.combat.hp == 1 and scene.book.profile.class_xp.warrior == 95)
	for i in 5:
		await click("Terminer le tour")
		var timer := create_timer(5)
		while scene.combat.formation.phase and scene.combat.outcome == Tests.C.Outcome.ACTIVE and timer.time_left > 0:
			await process_frame
		if scene.combat.outcome == Tests.C.Outcome.DEFEAT: break
	assert(await summary("mage",95,100,5,"Reliquaire"))
	assert(scene.page.has_node("CombatResult") and scene.book.profile.deaths == 2)
	await click("Retour aux profils")
	await layout()
	assert(strip(2))
	await capture("deux_classes")
	return true

func victory() -> bool:
	var book := Cases.victories(1)
	var j := Cases.begin_run(book,"mage")
	assert(Cases.reach(j,15) and Cases.Loot.World.clear_fight(j))
	assert(await open_profile("don",book))
	await click("Reprendre l’aventure")
	await layout()
	assert(await tap("BossOffer0"))
	assert(scene.book.profile.class_xp.mage == 0 and not scene.find_child("ExperienceSummary",true,false))
	assert(await tap("ConfirmReward"))
	assert(await summary("pilleur",0,100,100,"Pilleur"))
	assert(scene.book.profile.victories == 0)
	var frozen: Dictionary = scene.book.document().duplicate(true)
	assert(await tap("TrialButton"))
	await click("Terminer le tour")
	await click("Rejouer · même graine")
	await layout()
	assert(scene.book.document() == frozen and scene.store.load_profile().document() == frozen)
	assert(await open_profile("don") and strip(3))
	await capture("trois_classes")
	return true

func maximum(book: Cases.Book) -> bool:
	assert(await open_profile("maitrise",book) and strip(2))
	await capture("profil_maitre")
	assert(await tap("LastXP"))
	assert(await summary("maitrise",1500,1600,100))
	# Aucun trajet de l’abbaye actuelle ne rapporte plus de 100 XP.
	# Éprouver le seul affichage des paliers multiples, sans enregistrer de partie fictive.
	var sample: Dictionary = book.history.back().duplicate(true)
	sample.experience.before = 0
	sample.experience.gained = 1600
	scene.show_experience(sample,scene.show_classes)
	await layout()
	var panel := scene.find_child("ExperienceSummary",true,false) as Control
	var levels := content(panel,"XPMilestones")
	for rank in range(2,11): assert(str(rank) in levels)
	assert(await tap("ContinueXP"))
	return scene.book.document() == book.document() and scene.store.load_profile().document() == book.document()

func statistics(book: Cases.Book) -> bool:
	assert(await open_profile("statistiques",book,true))
	var fixed := book.document().duplicate(true)
	await click("Statistiques")
	await layout()
	assert(visible_count("Morts définitives",1) and visible_count("Abandons",0))
	await click("Graines personnalisées")
	await capture("graines_personnalisees")
	assert(visible_count("Morts définitives",0) and visible_count("Abandons",1))
	await click("Parties ordinaires")
	await capture("parties_ordinaires")
	assert(visible_count("Morts définitives",1) and visible_count("Abandons",0))
	await click("Retour aux profils")
	await layout()
	return strip(1) and scene.book.document() == fixed and scene.store.load_profile().document() == fixed

func visible_count(title: String, count: int) -> bool:
	for label in scene.page.find_children("*","Label",true,false):
		if label.is_visible_in_tree() and label.text.begins_with(title):
			return label.text.trim_prefix(title).strip_edges() == str(count)
	return false
