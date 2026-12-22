extends "res://tests/multi_visuals.gd"

const TrialsQA = preload("res://tests/bestiary_checks.gd")
const Choir = preload("res://tests/choir_checks.gd")
const MapQA = preload("res://tests/map_checks.gd")
const EVENTS = {"drowned_bell":58,"faceless_brother":64,"last_faithful":76}
const FINALS = {"faceless_abbot":175,"candle_widow":145}
const TRIAL_IDS = ["study_watcher","study_bell_ringer","study_ash_sister","study_bearer","study_drowned_ringer",
	"pit_hound","pit_pack","penitent","undertaker","chain_monk",
	"wax_child","executioner","prior","great_ringer"] + Choir.TRIALS + ["drowned_bell","faceless_brother","last_faithful",
	"faceless_abbot","candle_widow"]

# La galerie joue les 28 aperçus, entre en combat et reprend les 5 duels historiques.
func _initialize() -> void:
	if not OS.is_debug_build() or not windowed or "--test-profile" not in OS.get_cmdline_user_args():
		quit(1)
		return
	create_timer(300).timeout.connect(func(): quit(1))
	call_deferred("check")

func click_label(caption: String, index := 0) -> void:
	var actions: Array = scene.page.find_children("*","Button",true,false).filter(func(b): return b.text == caption)
	assert(actions.size() > index and not actions[index].disabled,caption)
	assert(point(actions[index],true),caption)
	await layout()

func shows(panel: Node, text: String) -> bool:
	for line in panel.find_children("*","Label",true,false):
		if line.is_visible_in_tree() and line.text == text:
			return true
	return false

func section(id: String) -> String:
	if id in FINALS: return "Tab_boss"
	if id in EVENTS: return "Tab_events"
	if id.begins_with("study_"): return "Tab_history"
	return "Tab_choir" if id in Choir.TRIALS else "Tab_cycles"

func select_trial(id: String) -> void:
	var panel = scene.page.get_node("Bestiary")
	assert(panel.buttons.size() == TRIAL_IDS.size() and panel.find_children("*","ScrollContainer",true,false).is_empty())
	var tab: Button = panel.get_node(section(id))
	if not panel.buttons[id].is_visible_in_tree():
		assert(point(tab,true))
		await layout()
	for key in TRIAL_IDS:
		var entry: Button = panel.get_node("Trial_"+key)
		assert(entry == panel.buttons[key] and entry.text == TrialsQA.E.trials[key].name)
		var visible: bool = section(id) == section(key)
		assert(entry.is_visible_in_tree() == visible,key)
		if visible:
			assert(panel.get_global_rect().encloses(entry.get_global_rect()))
			assert(point(entry),key)
	assert(point(panel.buttons[id],true))
	await layout()
	assert(panel.selected == id and panel.buttons[id].button_pressed)

func portrait(panel: Control) -> PackedByteArray:
	var ratio := root.size.x/1280.0
	var crop := Rect2i((panel.global_position+Vector2(362,108))*ratio,Vector2(330,385)*ratio)
	return root.get_texture().get_image().get_region(crop).get_data()

func inspect_trial(id: String) -> void:
	var previous: String = scene.encounter
	await click_label("Bestiaire")
	var panel = scene.page.get_node("Bestiary")
	assert(panel.selected == ("study_watcher" if previous.is_empty() else previous))
	assert(panel.buttons[panel.selected].is_visible_in_tree())
	await select_trial(id)
	var group: Dictionary = TrialsQA.E.trials[id]
	assert(shows(panel.preview,group.name))
	var historical := id.begins_with("study_")
	var health := TrialsQA.HISTORY if historical else TrialsQA.LIFE.merged(Choir.LIFE).merged(EVENTS).merged(FINALS)
	var hp := "%d PV" % health[group.positions[0]]
	if id in ["pit_pack","twins"]: hp = "2 × "+hp
	if id == "matron": hp = "54 PV  ·  2 chiens à 20 PV"
	assert(shows(panel.preview,hp),str(id," ",hp))
	assert(panel.preview.get_children().filter(func(c): return c is Node2D).size() == group.positions.size())
	assert(button("Choisir mon personnage") == panel.get_node("FaceTrial"))
	await capture("fiche-"+id)
	var rest := portrait(panel)
	var sample: Button = panel.get_node("PreviewAction")
	var before: Dictionary = scene.book.document().duplicate(true)
	assert(sample.is_visible_in_tree() and not sample.disabled and point(sample,true))
	if id != "study_watcher":
		var actors: Array = panel.preview.get_children().filter(func(c): return c is Node2D)
		assert(actors.any(func(a): return a.clip in a.actions),id)
		if id == "twins": assert(actors[0].clip == "accuse" and actors[0].phase == 1)
	for tick in 24:
		await process_frame
	await capture("action-"+id)
	assert(rest != portrait(panel),id)
	if id == "twins": await twin_gestures(panel,sample)
	assert(panel.selected == id and scene.book.document() == before)
	await click_label("Choisir mon personnage")
	assert(not scene.map_mode and scene.encounter == id and not scene.store.locked)
	var isolated: String = scene.map_store.path.get_base_dir().path_join("bestiary").path_join(id)
	assert(scene.store.path.get_base_dir() == isolated and scene.book.active.is_empty())
	await click_label("Choisir",2)
	assert(scene.hero.id == "warrior")
	await click_label("Emporter",1)
	assert(shows(scene.page,group.name))
	await click_label("Entrer en combat")
	if id in MapQA.M.BOSSES:
		var skip := scene.find_child("SkipIntro",true,false) as Button
		var opening: Dictionary = scene.combat.snapshot().duplicate(true)
		assert(skip and skip.is_visible_in_tree() and skip.text == "Passer" and point(skip,true),id)
		await layout()
		assert(scene.combat.snapshot() == opening and not scene.find_child("BossIntro",true,false))
	view = scene.stage.view
	assert(scene.stage.visible and scene.combat.formation.units.size() == group.positions.size())
	assert(view.lineup.size() == group.positions.size())
	assert(view.figures.size() == (0 if id == "study_watcher" else group.positions.size()))
	for i in group.positions.size():
		var unit: Dictionary = view.lineup[i]
		assert(unit.model == group.positions[i] and unit.hp == health[unit.model])
		if unit.model != "watcher":
			assert(view.figures[unit.id].is_visible_in_tree())
		var intent := scene.page.find_child("Intent_"+unit.id,true,false) as PanelContainer
		assert(intent != null and intent.is_visible_in_tree())
		if historical:
			assert(shows(intent,"1 · %s" % group.name))
			assert(shows(intent,{"watcher":"Attaque  6","bearer":"Attaque  6","ash_sister":"Attaque  5",
				"bell_ringer":"Armure +5","drowned_ringer":"Armure +5"}[unit.model]))
		for line in intent.find_children("*","Label",true,false):
			assert(intent.get_global_rect().grow(1).encloses(line.get_global_rect()),line.text)
	await capture("combat-"+id)
	if historical:
		await replay_historical(id)

# L'action du Scribe a déjà été déclenchée. Parcourir les treize suivantes,
# puis le retour au début. Les gestes réutilisés changent de posture.
func twin_gestures(panel: Control, sample: Button) -> void:
	var sequence := ["accuse","protect","hit","rip","accuse","sentence","finish",
		"hit","steal","slash","rip","cleave","slash","advance"]
	var actors: Array = panel.preview.get_children().filter(func(c): return c is Node2D)
	assert(actors.size() == 2)
	for step in range(1,sequence.size()+1):
		var i := step % sequence.size()
		var slot := int(i >= 7)
		var phase := 2 if i % 7 > 3 else 1
		assert(sample.text.begins_with("Scribe" if slot == 0 else "Raturier"))
		assert(point(sample,true))
		assert(actors[slot].is_visible_in_tree() and actors[slot].clip == sequence[i])
		assert(actors[slot].phase == phase and actors[1-slot].visible == (i % 7 < 3))
		if i in [4,7,12]:
			await capture("jumeaux-"+str(i))

func replay_historical(id: String) -> void:
	# Sortir du duel au deuxième tour, rouvrir son dossier puis vérifier les intentions.
	await click_label("Terminer le tour")
	for frame in 180:
		if not scene.combat.formation.phase: break
		await process_frame
	assert(scene.combat.turn == 2 and not scene.combat.formation.phase)
	var saved: Dictionary = scene.combat.snapshot().duplicate(true)
	var plans: Dictionary = scene.combat.intentions()
	await click_label("Retour aux profils")
	await click_label("Bestiaire")
	await select_trial(id)
	await click_label("Choisir mon personnage")
	await click_label("Reprendre le duel")
	assert(scene.encounter == id and scene.combat.snapshot() == saved)
	assert(scene.combat.intentions() == plans)
	await capture("reprise-"+id)

func prior_effect() -> void:
	assert(scene.combat.energy > 0 and scene.combat.enemy_hp == 82)
	assert(shows(scene.page,"Fin de tour  ·  −6 PV au Prieur"))
	await click_label("Terminer le tour")
	for frame in 180:
		if not scene.combat.formation.phase: break
		await process_frame
	assert(scene.combat.turn == 2 and scene.combat.energy == 2 and scene.combat.enemy_hp == 76)
	await capture("prieur-entrave")

func prior_last_turn() -> void:
	# La perte des 6 derniers PV précède toute action ennemie.
	await click_label("Bestiaire")
	await select_trial("prior")
	await click_label("Choisir mon personnage")
	await click_label("Reprendre le duel")
	assert(scene.combat.energy > 0 and scene.combat.enemy_hp == 76)
	scene.combat.enemy_hp = 6
	await click_label("Terminer le tour")
	assert(scene.combat.outcome == scene.combat.Outcome.VICTORY)
	var actor = scene.stage.view.figures.foe_1
	for frame in 90:
		if not actor.visible: break
		await process_frame
	assert(not actor.visible and scene.stage.view.phase == "won")
	await click_label("Retour aux profils")

func resonance() -> void:
	assert(shows(scene.page,"Résonance 0/10  ·  Glas 6"))
	await use_card("warrior.sword",0)
	assert(scene.combat.focus.ai.charges == 1 and scene.combat.enemy_hp < 190)
	assert(shows(scene.page,"Résonance 1/10  ·  Glas 8"))
	var before: Dictionary = scene.combat.snapshot().duplicate(true)
	await capture("resonance")
	await click_label("Retour aux profils")
	# Changer de profil puis revenir impose une lecture de la sauvegarde sur disque.
	await click_label("Bestiaire")
	await click_label("Retour à l’aventure")
	assert(scene.map_mode and button("Reprendre l’aventure"))
	await click_label("Bestiaire")
	await select_trial("great_ringer")
	await click_label("Choisir mon personnage")
	await click_label("Reprendre le duel")
	assert(scene.combat.snapshot() == before and shows(scene.page,"Résonance 1/10  ·  Glas 8"))
	await capture("reprise-sonneur")

func visit_all() -> void:
	scene = load("res://main.tscn").instantiate()
	scene.store = Store.new(folder.path_join(str(root.size.x)))
	scene.run_seed = 2
	scene.sandbox = true
	scene.map_mode = true
	var adventure := MapQA.start(2,1)
	assert(adventure.travel("1b") and scene.store.save(adventure.book))
	var path: String = scene.store.path
	var bytes := FileAccess.get_file_as_bytes(path)
	assert(not bytes.is_empty())
	root.add_child(scene)
	await layout()
	assert(button("Reprendre l’aventure") and not scene.store.locked)
	var events_only := "--events-only" in OS.get_cmdline_user_args()
	var boss_only := "--boss-only" in OS.get_cmdline_user_args()
	assert(not (events_only and boss_only))
	for id in TRIAL_IDS:
		if events_only and id not in EVENTS: continue
		if boss_only and id not in MapQA.M.BOSSES: continue
		await inspect_trial(id)
		if id == "prior": await prior_effect()
		if id == "great_ringer": await resonance()
		await click_label("Retour aux profils")
		assert(button("Reprendre le duel") and FileAccess.get_file_as_bytes(path) == bytes)
	if not events_only and not boss_only: await prior_last_turn()
	await click_label("Bestiaire")
	await click_label("Retour à l’aventure")
	assert(scene.map_mode and scene.store.path == path and scene.run_seed == 2)
	assert(scene.book.document() == adventure.book.document())
	await click_label("Reprendre l’aventure")
	assert(scene.journey.state == adventure.state and scene.combat.snapshot() == adventure.fight.snapshot())
	assert(FileAccess.get_file_as_bytes(path) == bytes)
	await capture("aventure-preservee")
	scene.free()

func check() -> void:
	assert(windowed and "--test-profile" in OS.get_cmdline_user_args())
	folder = "user://tests/bestiary_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	print("Captures du bestiaire · ",ProjectSettings.globalize_path(folder))
	for size in SIZES:
		root.size = size
		await visit_all()
		if "--events-only" in OS.get_cmdline_user_args():
			print("OK / Bestiaire 3a.3 ",size," · trois fiches, animations et combats, aventure préservée")
			continue
		if "--boss-only" in OS.get_cmdline_user_args():
			print("OK / Bestiaire 3a.4 ",size," · trois boss, gestes, introductions, Résonance et aventure préservée")
			continue
		print("OK / Bestiaire ",size," · 28 fiches, 28 animations, 28 combats, 5 reprises historiques, Prieur, Résonance, reprise et aventure préservée")
	quit()
