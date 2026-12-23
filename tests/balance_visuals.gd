extends "res://tests/abbey_world_visuals.gd"

const SpecialCases = preload("res://tests/special_reward_checks.gd")
const Balance = preload("res://tests/balance_checks.gd")
const Routes = Balance.Routes
const ABBOT = Balance.Abbot.KEY

func _initialize() -> void:
	if not OS.is_debug_build() or not windowed or "--test-profile" not in OS.get_cmdline_user_args():
		quit(1)
		return
	create_timer(240).timeout.connect(func(): quit(1))
	call_deferred("check")

func check() -> void:
	var base := "user://tests/balance_ui_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	print("Captures 3a.5b.2b · ",ProjectSettings.globalize_path(base))
	for size in SIZES:
		root.size = size
		folder = base.path_join("bestiaire")
		assert(await gallery())
		for version in [7,8]:
			folder = base.path_join("v"+str(version))
			assert(await register(version))
			assert(await survivors(version))
		assert(await other_elites())
		print("OK / Visuels 3a.5b.2b ",size," · quatre fiches, deux versions, survol et visée des Jumeaux")
	scene.free()
	quit(0)

func gallery() -> bool:
	if is_instance_valid(scene): scene.free()
	scene = load("res://main.tscn").instantiate()
	scene.store = Store.new(folder.path_join(str(root.size.x)))
	scene.run_seed = 2
	scene.sandbox = true
	scene.map_mode = true
	assert(scene.store.save(Tests.start(2,2,8).book))
	root.add_child(scene)
	await click("Bestiaire")
	await layout()
	var panel = scene.page.get_node("Bestiary")
	for key in ["twins","matron","name_devourer",ABBOT]:
		var entry: Button = panel.get_node("Trial_"+key)
		if not entry.is_visible_in_tree():
			var tab := "Tab_boss" if key == ABBOT else "Tab_choir"
			assert(point(panel.get_node(tab),true))
			await layout()
		assert(point(entry,true))
		await layout()
		var lines := PackedStringArray()
		for line in panel.details.find_children("*","Label",true,false):
			assert(line.get_visible_line_count() == line.get_line_count(),line.text)
			lines.append(line.text)
		var description := "\n".join(lines)
		assert(panel.selected == key and not description.is_empty(),str(key," · ",description))
		match key:
			ABBOT: assert("35 PV" in description,description)
			"twins": assert("Scribe" in description and "Raturier" in description,description)
			"name_devourer": assert("25 PV" in description,description)
			"matron":
				# La seule mention autorisée explique l’action publique de soutien aux chiens.
				var incite := "Excitation · +1 Rage par chien"
				var rest := PackedStringArray()
				for line in lines: rest.append(" ".join(line.split(" ",false)))
				assert(rest.count(incite) == 1,description)
				rest.remove_at(rest.find(incite))
				assert(no_spoiler("\n".join(rest)),description)
		await capture("fiche-"+key)
	return true

# Charger une vraie aventure, en conservant sa révision. Les choix hors
# combat sont exercés par les mêmes aides que les tests de reprise du monde.
func prepare_elite(key: String, version: int) -> bool:
	# Les élites sont situées sur les branches impaires discontinues. Suivre
	# les arêtes réelles, sans sacristie ni élite intermédiaire à récompenser.
	for n in range(1,1001):
		var j := Tests.start(n,2,version)
		for id in j.state.world.rooms:
			var room: Dictionary = j.state.world.rooms[id]
			if room.kind != "elite" or room.get("base") != key: continue
			var route := SpecialCases.way(j,id)
			if route.is_empty(): continue
			assert(SpecialCases.enter(j,route) and j.state.mode == "combat",str(n," · ",route))
			assert(j.visit.encounter == key,str(key," · ",n," · ",j.visit.encounter))
			print("Élite ",key," · v",version," · graine ",n," · ",j.state.path)
			return await resume_fight(j,n,version)
	assert(false,str("Aucun accès à ",key," en v",version))
	return false

func resume_fight(j: J, n: int, version: int) -> bool:
	var disk := Store.new(folder.path_join("2_"+str(root.size.x)))
	assert(disk.save(j.book))
	await open_map(2,true,n,version)
	assert(scene.combat.snapshot() == j.fight.snapshot() and scene.combat.formation.encounter_version == version)
	return inspect_panels(scene.combat)

# Une infobulle de la première cible peut se superposer à la seconde.
# Sortir du champ des combattants et laisser la fenêtre de survol se fermer.
func leave_tooltip() -> void:
	var motion := InputEventMouseMotion.new()
	motion.position = Vector2(12,420)
	root.push_input(motion,true)
	await process_frame
	await create_timer(.16).timeout
	await process_frame

func survivors(version: int) -> bool:
	assert(await prepare_elite("twins",version))
	await leave_tooltip()
	var before: Dictionary = scene.combat.snapshot().duplicate(true)
	for i in [1,2]:
		var panel: Control = scene.page.find_child("Intent_foe_"+str(i),true,false)
		var body: Control = scene.page.find_child("TwinHint_foe_"+str(i),true,false)
		assert(body and body.is_visible_in_tree() and point(body),str("Survol du Jumeau ",i," v",version))
		var expected := ["Raturier","Entaille","14 dégâts"] if i == 1 else [
			"Scribe","Accusation","Sentence","14 dégâts" if version == 8 else "12 dégâts"]
		for fragment in expected+["+2 Rage","10 armure"]:
			assert(fragment in body.get_tooltip(Vector2.ZERO),str(fragment," · ",body.get_tooltip(Vector2.ZERO)))
			assert(fragment in panel.tooltip_text,str(fragment," · ",panel.tooltip_text))
			assert(fragment in panel.accessibility_name,str(fragment," · ",panel.accessibility_name))
		await create_timer(.65).timeout
		await capture("jumeaux-corps-"+str(i))
		await leave_tooltip()
		assert(point(panel),str("Survol de l’intention ",i," v",version))
		await create_timer(.65).timeout
		await capture("jumeaux-"+str(i))
		await leave_tooltip()
	# Laisser au joueur la possibilité de viser sans masquer l’ennemi.
	var attack: Button
	for id in scene.combat.hand:
		if scene.combat.preview(id,"foe_1").target == "single_enemy":
			attack = scene.aim.buttons[id]
			break
	assert(attack and point(attack,true) and scene.aim.selected >= 0)
	for i in [1,2]:
		var body: Control = scene.page.find_child("TwinHint_foe_"+str(i),true,false)
		assert(body.get_tooltip(Vector2.ZERO).is_empty(),str("Visée · ",body.get_tooltip(Vector2.ZERO)))
	scene.aim.cancel()
	assert(scene.combat.snapshot() == before)
	World.Choir.hit(scene.combat,1,999)
	scene.stage.sync(scene.combat,scene.hero.race_id,scene.hero.id)
	scene.after_action()
	await layout()
	assert(not scene.page.find_child("TwinHint_foe_1",true,false))
	assert("Raturier" not in guide(),guide())
	await capture("survivant")
	return true

func register(version: int) -> bool:
	var n := Routes.seed_for(ABBOT)
	var interval := 35 if version == 8 else 25
	await open_map(2,false,n,version)
	var board: Board = scene.page.get_child(0)
	var hint := board.get_node("BossHint") as Label
	assert(("%d PV" % interval) in hint.text and hint.get_visible_line_count() == hint.get_line_count())
	await capture("indice")
	var j := Routes.summit(n,version)
	assert(j.travel(Map.END))
	var f := j.fight
	World.Choir.hit(f,0,87)
	assert(World.Bestiary.step(f) and j.record())
	assert(await resume_fight(j,n,version))
	assert(("Efface jusqu’à 2 cartes" if version == 8 else "Efface une carte") in guide(),guide())
	await capture("rature")
	f = scene.combat
	assert(World.Bestiary.step(f) and f.register_remaining() == interval)
	scene.after_action()
	await layout()
	var slots := scene.page.find_child("BossRegister",true,false) as Control
	assert(slots.find_children("*","Label",true,false).any(func(line): return ("%d PV" % interval) in line.text))
	var count := 2 if version == 8 else 1
	for i in 3:
		var erased := slots.get_node("Erased%d" % i) as Button
		assert(erased.disabled == (i >= count))
	await capture("registre")
	World.Choir.hit(f,0,f.enemy_block+1)
	scene.after_action()
	await layout()
	assert(f.focus.ai.pending and inspect_panels(f))
	assert(("+12 armure" in guide()) == (version == 8),guide())
	await capture("dechirure")
	return true

static func no_spoiler(description: String) -> bool:
	var words := description.to_lower()
	return "deuil" not in words and "rage" not in words and "mort du" not in words

func other_elites() -> bool:
	assert(await prepare_elite("matron",8))
	var matron: Control = scene.page.find_child("Intent_foe_2",true,false)
	assert(point(matron))
	# Le tour d’entrée de la graine 4 affiche les bénéficiaires de l’action
	# en cours. Aucune autre mention de Rage n’est autorisée à cet instant.
	var plan: Dictionary = scene.combat.intentions().foe_2
	var public_action := ""
	if plan.intent == "incite":
		assert(plan.rage == 1 and plan.targets == ["foe_1","foe_3"],str(plan))
		public_action = "2 · Matrone des fosses · Rage +1 → 1,3\nExcitation\nRage +1 pour chaque cible · 1, 3\n"
	for description in [matron.tooltip_text,matron.accessibility_name]:
		assert(description.begins_with(public_action),description)
		assert(no_spoiler(description.trim_prefix(public_action)),description)
	await capture("matrone")
	assert(await prepare_elite("name_devourer",8))
	assert("Aucun vol actif" in guide() and "PV retirés" not in guide(),guide())
	await capture("devoreur")
	return true
