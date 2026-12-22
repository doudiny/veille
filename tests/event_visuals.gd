extends "res://tests/map_visuals.gd"

const Cases = preload("res://tests/event_world_checks.gd")
const World = Cases.World
const J = Tests.J

func _initialize() -> void:
	if not OS.is_debug_build() or not windowed or "--test-profile" not in OS.get_cmdline_user_args():
		quit(1)
		return
	create_timer(240).timeout.connect(func(): quit(1))
	call_deferred("check")

func check() -> void:
	var base := "user://tests/events_ui_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	print("Captures des rencontres · ",ProjectSettings.globalize_path(base))
	for size in SIZES:
		root.size = size
		folder = base.path_join("puits")
		await bell()
		folder = base.path_join("aveu")
		await confess()
		folder = base.path_join("imitation")
		await listen()
		folder = base.path_join("offrande")
		await offerings()
		folder = base.path_join("fidèle")
		await knight()
		print("OK / Rencontres 3a.3 ",size," · déplacement, D6, journal, deux issues et trois combats, deux transformations et lanterne")
	scene.free()
	quit(0)

# La reprise conserve la scène, les options, les dés et les paiements.
func restore(j: J) -> void:
	var hero := ["rogue","mage","warrior"].find(j.run.hero.id)
	var disk := Store.new(folder.path_join("%s_%s" % [hero,root.size.x]))
	assert(disk.save(j.book))
	await open_map(hero,true,j.run.seed,5)
	assert(j.book.document() == scene.book.document())

# Le cadre global pouvait rester dans les 1280 px alors que le texte de
# gauche passait sous les boutons à droite. Vérifier les colonnes à part.
func paragraphs(choices: bool) -> bool:
	var board := scene.page.get_child(0) as Control
	var labels := board.find_children("EventParagraph*","Label",true,false)
	assert(labels.size() == 2 if choices else not labels.is_empty())
	for item in labels:
		var line := item as Label
		var bounds := control_bounds(line)
		assert(line.is_visible_in_tree() and line.get_visible_line_count() == line.get_line_count(),line.text)
		assert(line.size.x <= (450.0 if choices else 950.0),str(line.name," ",line.size))
		for b in board.find_children("*","Button",true,false):
			if b.is_visible_in_tree():
				assert(not bounds.intersects(control_bounds(b)),str(line.name," et ",b.name))
	return true

func press(key: String) -> void:
	assert(paragraphs(key != "EventContinue"))
	var b := scene.page.find_child(key,true,false) as Button
	assert(b and b.is_visible_in_tree() and not b.disabled,key)
	var before: Dictionary = scene.book.document().duplicate(true)
	assert(point(b) and scene.book.document() == before,key)
	assert(point(b,true),key)
	await layout()

func enter(id: String) -> void:
	var board: Board = scene.page.get_child(0)
	var before: Dictionary = scene.book.document().duplicate(true)
	assert(point(board.chart.targets[id]))
	if id == Map.BELL and "appel_repondu" in scene.journey.state.facts:
		var promise := visible_label("Beffroi  ·  "+Board.Ritual.promise("drowned_bell"))
		assert(promise and promise.get_visible_line_count() == promise.get_line_count())
		await capture("promesse")
	assert(scene.book.document() == before)
	assert(take_exit(id))
	await layout()
	assert(scene.journey.state.path.back() == id)

func visible_label(value: String) -> Label:
	for line in scene.page.find_children("*","Label",true,false):
		if line.is_visible_in_tree() and line.text == value: return line
	return null

func transformation(j: J, brother: bool) -> void:
	# Atteindre le seuil exact sans dépendre des attaques tirées. Le bouton,
	# l’intention et la résolution de toute la phase restent ceux de l’aventure.
	var f := j.fight
	f._hit(Cases.S.ENEMY,32 if brother else 38,Cases.S.CARD,Cases.S.PLAYER)
	assert(f.focus.ai.pending and f.intentions().foe_1.intent == ("imitate" if brother else "extinguish"))
	scene.after_action()
	await capture("transition")
	assert(visible_label("« Voilà. Je me souviens. »" if brother else "« Je vous ai attendu. J’ai assez attendu. »"))
	await click("Terminer le tour")
	for i in 240:
		if not f.formation.phase: break
		await process_frame
	assert(not f.formation.phase and f.focus.ai.phase == 2 and not f.focus.ai.pending)
	await capture("phase2")

func lantern(spent: bool) -> void:
	var j: J = scene.journey
	var board: Board = scene.page.get_child(0)
	assert("last_flame" in j.state.facts and ("flame_spent" in j.state.facts) == spent)
	var status := "utilisée dans ce monde" if spent else "+15 PV après une victoire sous 25 %"
	assert(status in board.route_note and point(button("Journal")))
	await capture("lanterne")
	assert(board.hover_label.is_visible_in_tree() and board.hover_label.text == board.route_note)
	await enter(Map.END)
	assert(scene.stage.visible and j.fight.focus.model == "great_ringer")
	var badge := visible_label("Flamme utilisée" if spent else "Flamme prête")
	assert(badge and status in badge.tooltip_text)
	await capture("lanterne-boss")

func duel(model: String) -> void:
	var j: J = scene.journey
	assert(scene.stage.visible and j.fight.focus.model == model)
	assert(scene.stage.view.figures.foe_1.is_visible_in_tree())
	var intent := scene.page.find_child("Intent_foe_1",true,false) as Control
	assert(intent and intent.is_visible_in_tree())
	for line in intent.find_children("*","Label",true,false):
		assert(intent.get_global_rect().grow(1).encloses(control_bounds(line)),line.text)
	await capture(model)
	if model != "drowned_bell":
		await transformation(j,model == "faceless_brother")
	if model == "last_faithful":
		# Victoire à 1 PV pour déclencher la lanterne dès son acquisition.
		j.fight.hp = 1
		assert(j.record())
	# La fin du combat est accélérée. Butin, journal et confirmation utilisent
	# les vrais boutons et le profil isolé de la fenêtre.
	assert(World.clear_fight(j))
	scene.save_progress()
	# Le dialogue apparaît sur le combat par un fondu de 190 ms.
	await create_timer(.25).timeout
	await capture("butin")
	assert(j.visit.loot.fragment and j.visit.loot.source == model)
	await click("Passer")
	await layout()
	assert(j.state.mode == "map")
	var saved: Dictionary = scene.book.document().duplicate(true)
	await click("Journal")
	await capture("journal")
	await click("Retour")
	await layout()
	assert(saved == scene.book.document())

func bell() -> void:
	var j := Tests.start(2,2,5)
	assert(World.reach(j,Map.WELL) and j.travel(Map.WELL) and j.choose(0))
	assert(World.reach(j,Map.BELL))
	await restore(j)
	await enter(Map.BELL)
	await duel("drowned_bell")

func confess() -> void:
	var j := Cases.sample("confess",13,2)
	j.state.hp -= 8
	await restore(j)
	await capture("jet")
	await press("Event_confess")
	assert("purified" in scene.journey.state.facts and scene.journey.state.hp == j.state.hp+6)
	await capture("resultat")
	await press("EventContinue")
	assert(scene.journey.state.mode == "map")

func listen() -> void:
	var j := Cases.prepare("confessional",2,0,1,false,false)
	await restore(j)
	await enter(Cases.room_id(j.state.world,"confessional"))
	await capture("choix")
	await press("Event_listen")
	await capture("resultat")
	await press("EventContinue")
	await duel("faceless_brother")

func offerings() -> void:
	var j := Cases.sample("offer",13,2)
	await restore(j)
	await capture("choix")
	await press("Event_offer")
	assert(scene.journey.state.gold == j.state.gold-10)
	await capture("paix")
	if button("Qui apporte les cierges ?"):
		await click("Qui apporte les cierges ?")
		await capture("colporteur")
	await press("EventContinue")
	assert(scene.journey.state.mode == "map" and "last_flame" in scene.journey.state.facts)
	await lantern(false)

func knight() -> void:
	var j := Cases.sample("inspect",14)
	await restore(j)
	await press("Event_inspect")
	assert(scene.journey.visit.examined and scene.journey.state.mode == "scene")
	assert(not scene.page.find_child("Event_inspect",true,false))
	await capture("inscriptions")
	await press("Event_snuff")
	await capture("resultat")
	await press("EventContinue")
	await duel("last_faithful")
	assert(scene.journey.state.hp == 16)
	await lantern(true)
