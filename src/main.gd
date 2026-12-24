extends Control

const Lab = preload("res://tests/fixtures/modifier_actions.gd")
const Modifiers = preload("res://src/stat_modifiers.gd")
const Rules = preload("res://src/departure.gd")
const Combat = preload("res://src/combat.gd")
const HandFan = preload("res://src/hand_fan.gd")
const IntentView = preload("res://src/intent_view.gd")
const CombatHud = preload("res://src/combat_hud_view.gd")
const TargetHalo = preload("res://src/target_halo.gd")
const CardButton = preload("res://src/card_button.gd")
const DeckView = preload("res://src/deck_view.gd")
const RogueView = preload("res://src/rogue_view.gd")
const MageView = preload("res://src/mage_view.gd")
const Chronicle = preload("res://src/chronicle.gd")
const Store = preload("res://src/profile_store.gd")
const Progression = preload("res://src/class_progression.gd")
const ProgressionView = preload("res://src/progression_view.gd")
const ProfileSelector = preload("res://src/profile_selector.gd")
var progression_mode := false
var custom_seed := false
var profile_base := ""
var profile_slot := 0
const Passives = preload("res://src/passives.gd")
var store: Store
var book: Chronicle
var sandbox := false
var scenario := {}
const Journey = preload("res://src/journey.gd")
const AbbeyView = preload("res://src/abbey_view.gd")
const CombatResult = preload("res://src/combat_result_view.gd")
const BestiaryView = preload("res://src/bestiary_view.gd")
const BossView = preload("res://src/boss_view.gd")
const RegisterView = preload("res://src/boss_register_view.gd")
const Inventory = preload("res://src/relic_inventory_view.gd")
const ArtifactRules = preload("res://src/artifact_rules.gd")
var artifacts := preload("res://src/artifact_display.gd").new()
var sanctuary := {}
const SpecialReward = preload("res://src/special_reward_view.gd")
const RelicTrial = preload("res://src/relic_trial.gd")
const RewardPreview = preload("res://src/boss_reward_preview.gd")
var trial_active := false
var intro_pending := ""
var just_traveled := false
# Cadrage en mémoire, conservé lors de la consultation du journal.
var route_view := {}
var map_store: Store
var map_seed := 2
var trial_picker := false
var map_mode := false
var journey: Journey
var group_size := 0
const Encounters = Combat.Formation.Encounters
var encounter := ""
var known_transformation := false
var aim := preload("res://src/targeting.gd").new()
var actor_wait := 0.0
var spells := preload("res://src/casting_display.gd").new()
const DiceOverlay = preload("res://src/dice_overlay.gd")
var dice: DiceOverlay
var finishing := false
var pause_after_fall := 0.0
var fan: HandFan
var halo: TargetHalo
const GOLD = Color("e7bd80")
const PALE = Color("e6f3ee")
const MUTED = Color("a0bfbe")
var combat: Combat
var run_seed := 1
var options: Dictionary
var hero: Dictionary
var run: Dictionary
var stage := preload("res://src/duel_stage.gd").new()
var page := VBoxContainer.new()
var incarnation := preload("res://src/incarnation_access.gd").new()

func _ready() -> void:
	# Les tests injectent un répertoire privé avant l’entrée dans l’arbre.
	if store == null and DisplayServer.get_name() != "headless":
		var args := OS.get_cmdline_user_args()
		# F5 ouvre l’abbaye sur un profil isolé. Les exports et scénarios explicites gardent leur lancement.
		if OS.has_feature("editor") and args.is_empty():
			args = PackedStringArray(["--test-profile", "--map"])
			run_seed = 2
		sandbox = "--test-profile" in args
		var directory := "user://sandbox" if sandbox else "user://"
		if sandbox and ("--map" in args or "--bestiary" in args):
			trial_picker = "--bestiary" in args
			if trial_picker:
				get_window().title = "Veille · Bestiaire de l’abbaye · Profil de test"
			map_mode = true
			directory = "user://sandbox/map"
			profile_base = directory
			progression_mode = true
			for option in args:
				var value := option.trim_prefix("--seed=")
				if option.begins_with("--seed=") and value.is_valid_int() and value.to_int() > 0:
					run_seed = value.to_int()
					custom_seed = true
		elif sandbox and "--encounters" in args:
			encounter = "derniere_procession"
			for option in args:
				if option.begins_with("--encounter="):
					encounter = option.trim_prefix("--encounter=")
			if not Encounters.valid(Encounters.catalog) or not Encounters.catalog.groups.has(encounter) or Encounters.catalog.groups[encounter].category != "ordinary":
				header("Rencontre indisponible", "Vérifier le catalogue et le paramètre --encounter.")
				return
			known_transformation = "--known" in args
			directory = "user://sandbox/encounters/" + encounter
		elif sandbox and "--multi" in args:
			group_size = 3
			for option in args:
				if option.begins_with("--enemies=") and option.trim_prefix("--enemies=").to_int() in range(1,6):
					group_size = option.trim_prefix("--enemies=").to_int()
			directory = "user://sandbox/multi_%d" % group_size
		elif sandbox and "--modifiers" in args:
			directory = "user://sandbox/modifiers"
			scenario = Lab.scenario()
			if scenario.has("error"):
				push_error(scenario.error)
				return
			run_seed = 5
		elif sandbox and ("--statuses" in args or "--powers" in args):
			var mode := "powers" if "--powers" in args else "statuses"
			directory = "user://sandbox/" + mode
			var path := "res://tests/fixtures/%s_scenario.json" % ("status" if mode == "statuses" else mode)
			var fixture = JSON.parse_string(FileAccess.get_file_as_string(path))
			scenario = Combat.Catalog.parse(fixture.catalog, fixture.deck, 1, "test." + mode)
			if scenario.has("error"):
				push_error(scenario.error)
				return
			run_seed = 4
		store = Store.new(directory)
	if store:
		store.scenario = scenario
	book = store.load_profile() if store else Chronicle.new()
	add_child(stage)
	halo = TargetHalo.new(stage.view,aim)
	stage.add_child(halo)
	add_child(page)
	add_child(aim)
	add_child(incarnation)
	aim.play_requested.connect(play_card)
	aim.redirect_requested.connect(choose_target)
	aim.spell_requested.connect(_choose_spell)
	aim.spell_cancelled.connect(cancel_choice)
	page.position = Vector2(80, 45)
	page.size = Vector2(1120, 630)
	page.add_theme_constant_override("separation", 10)
	if Combat.Catalog.starting("rogue").is_empty() or Combat.Catalog.starting("mage").is_empty() or Combat.Catalog.current().is_empty() or Combat.Statuses.catalog().is_empty():
		header("Catalogue de cartes indisponible", "Vérifier les données du prototype")
		return
	if sandbox and map_mode:
		map_store = store
		map_seed = run_seed
	if trial_picker and sandbox and map_mode:
		show_bestiary()
	else:
		show_classes()

func _draw() -> void:
	draw_rect(Rect2(0,0,1280,720), Color("0b1420"))
	draw_circle(Vector2(640, 470), 430, Color("101f2c"))
	draw_circle(Vector2(640, 470), 392, Color("142934"))
	var stars := RandomNumberGenerator.new()
	stars.seed = 131
	for i in 135:
		draw_circle(Vector2(stars.randf_range(0,1280), stars.randf_range(0,720)), stars.randf_range(0.4,1.6), Color("819896"))

func label_at(parent: Control, value: String, font_size: int, tint: Color) -> Label:
	var item := Label.new()
	item.text = value
	item.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	item.add_theme_font_size_override("font_size", font_size)
	item.add_theme_color_override("font_color", tint)
	parent.add_child(item)
	return item

func button_at(parent: Control, caption: String, action: Callable) -> void:
	var item := Button.new()
	item.text = caption
	item.custom_minimum_size = Vector2(230, 36 if stage.visible else 46)
	item.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	item.pressed.connect(action)
	parent.add_child(item)

func clear_page() -> void:
	dice = null
	aim.set_process_input(true)
	spells.detach()
	artifacts.clear()
	page.add_theme_constant_override("separation", 10)
	aim.reset()
	fan = null
	if halo: halo.clear()
	for child in page.get_children():
		page.remove_child(child)
		child.queue_free()

func banner_text(show_seed := true) -> String:
	var banner := "V E I L L E"
	if show_seed: banner += "     /     GRAINE   %06d" % run_seed
	if scenario.get("deck_id") == "test.modifiers":
		banner += "     /     MODIFICATEURS"
	elif scenario.get("deck_id", "").begins_with("test."):
		banner += "     /     POUVOIRS" if scenario.deck_id == "test.powers" else "     /     STATUTS"
	if map_mode:
		banner += " · ABBAYE"
		if progression_mode and journey == null:
			if profile_slot > 0: banner += " · ESSAI %d" % profile_slot
			if show_seed and custom_seed: banner += " · GRAINE PERSONNALISÉE SANS XP"
	elif not encounter.is_empty():
		banner += " · " + Encounters.group(encounter).name
	elif group_size > 0:
		banner += " · GROUPE %d" % group_size
	return banner + ("     /     PROFIL DE TEST" if sandbox else "")

func header(title: String, hint: String, show_seed := true) -> HBoxContainer:
	stage.suspend()
	clear_page()
	label_at(page, banner_text(show_seed), 16, GOLD)
	label_at(page, title, 22 if title.length() > 42 else 36, PALE)
	if not hint.is_empty():
		label_at(page, hint, 18, MUTED)
	return centered_row()

func centered_row(parent: Control = page) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 22)
	parent.add_child(row)
	return row

func panel(row: Control, title: String) -> VBoxContainer:
	var frame := PanelContainer.new()
	frame.custom_minimum_size = Vector2(350, 395)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("11202dfa")
	style.border_color = Color("547777")
	style.set_border_width_all(1)
	style.set_corner_radius_all(14)
	frame.add_theme_stylebox_override("panel", style)
	row.add_child(frame)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 10)
	frame.add_child(box)
	label_at(box, title, 28, GOLD)
	return box

func passive_at(box: Control, definition: Dictionary) -> void:
	if definition.is_empty():
		label_at(box, "Passif non défini", 16, MUTED)
		return
	var active := not definition.has("requires")
	label_at(box, definition.name, 18, GOLD)
	label_at(box, Passives.status(definition), 15, Color("84dfd0") if active else MUTED)
	var text := label_at(box, Passives.description(definition), 15, PALE)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.custom_minimum_size = Vector2(326, 46)
	text.size_flags_horizontal = Control.SIZE_SHRINK_CENTER

func select_test_profile(slot: int) -> void:
	var directory := ProfileSelector.directory(profile_base, slot)
	if directory.is_empty() or not sandbox or not map_mode or not progression_mode:
		return
	profile_slot = slot
	store = Store.new(directory)
	map_store = store
	book = store.load_profile()
	show_classes()

func last_experience() -> Dictionary:
	for index in range(book.history.size() - 1, -1, -1):
		if book.history[index].has("experience"):
			return book.history[index]
	return {}

func show_experience(entry: Dictionary, back: Callable) -> void:
	ProgressionView.new().open(self, entry, back)

func show_classes() -> void:
	route_view.clear()
	artifacts.reset()
	sanctuary.clear()
	if map_mode and progression_mode and journey != null:
		# Reprendre une sauvegarde ne remplace pas la graine de la prochaine partie.
		run_seed = map_seed
	trial_active = false
	intro_pending = ""
	finishing = false
	journey = null
	combat = null
	run = {}
	hero = {}
	var with_xp := map_mode and progression_mode
	options = Rules.generate_progression(run_seed, book.profile) if with_xp else Rules.generate(run_seed, book.profile.unlocks)
	var title := "Qui portera la lumière ?"
	if store and not store.notice.is_empty():
		title = store.notice
	elif not book.active.is_empty():
		title = "Une aventure est en pause" if map_mode else "Un duel est en pause"
		if with_xp:
			var active_state: Dictionary = book.active.get("journey", {})
			if not active_state.get("progression", false):
				title = "Ancienne aventure en pause · sans XP"
			elif active_state.get("custom_seed", false):
				title = "Aventure personnalisée en pause · sans XP"
	var row: HBoxContainer
	if with_xp:
		stage.suspend()
		clear_page()
		page.add_theme_constant_override("separation", 5)
		var heading := centered_row()
		label_at(heading, banner_text(book.active.is_empty()), 14, GOLD)
		label_at(heading, title, 20 if title.length() <= 34 else 15, PALE)
		page.add_child(ProgressionView.strip(self))
		row = centered_row()
	else:
		row = header(title, "")
	for candidate in options.classes:
		var box := panel(row, candidate.name)
		var race: Dictionary = options.races[candidate.race_id]
		var race_label := label_at(box, race.name, 20, GOLD)
		race_label.mouse_filter = Control.MOUSE_FILTER_PASS
		race_label.tooltip_text = race.description
		box.add_child(HSeparator.new())
		box.get_parent().custom_minimum_size.y = 478
		box.add_theme_constant_override("separation", 3)
		var grid := GridContainer.new()
		grid.columns = 3
		grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		grid.add_theme_constant_override("h_separation", 18)
		grid.add_theme_constant_override("v_separation", 1)
		box.add_child(grid)
		for key in Rules.STAT_KEYS:
			var tint := GOLD if key == candidate.stat else PALE
			var stat_label := label_at(grid, Rules.STAT_LABELS[key], 18, tint)
			stat_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			label_at(grid, str(candidate.stats[key]), 18, tint)
			var delta: int = candidate.race_modifiers.get(key, 0)
			label_at(grid, "(%+d)" % delta if delta else "", 17, Color("73cebb") if delta > 0 else Color("f0ad9c"))
		label_at(box, "Total %d    ·    %d PV max." % [Rules.total(candidate.stats), Rules.max_hp(candidate)], 17, PALE)
		box.add_child(HSeparator.new())
		var card_name: String = candidate.card
		var damage: int
		var playable: bool = candidate.id == "warrior" or (candidate.id in ["mage", "rogue"] and scenario.is_empty())
		if playable:
			var catalog := Combat.Catalog.starting(candidate.id) if scenario.is_empty() else scenario
			var model: Dictionary = catalog.models[catalog.preview_id]
			card_name = model.name
			damage = Combat.Resolver.plan(model, candidate.stats, 0, Combat.Effects.new({})).damage
		else:
			damage = Rules.damage(candidate)
		var preview := label_at(box, "%s  ·  %d dégâts" % [card_name, damage], 16, PALE)
		if playable and scenario.is_empty():
			var current := Combat.Catalog.starting(candidate.id)
			if current.race_cards.has(candidate.race_id):
				var counts := {}
				for id in current.order:
					counts[id] = counts.get(id, 0) + 1
				preview.mouse_filter = Control.MOUSE_FILTER_STOP
				preview.tooltip_text = "Deck du " + candidate.name
				for id in counts:
					preview.tooltip_text += "\n%d × %s" % [counts[id], current.models[id].name]
				preview.tooltip_text += "\n1 × " + current.models[current.race_cards[candidate.race_id]].name
		box.add_child(HSeparator.new())
		passive_at(box, Passives.for_hero(candidate))
		button_at(box, "Choisir", show_artifacts.bind(candidate))
	var actions := centered_row()
	button_at(actions, "Nouvelle graine", new_seed)
	if sandbox and map_store != null:
		button_at(actions, "Bestiaire", show_bestiary)
	if with_xp and ProfileSelector.allowed(profile_base):
		button_at(actions, "Profils de test", preload("res://src/dice_trial.gd").open.bind(self))
	if not (store and store.locked):
		button_at(actions, "Statistiques", show_statistics)
		if with_xp:
			var entry := last_experience()
			if not entry.is_empty():
				button_at(actions, "Dernier bilan", show_experience.bind(entry, show_classes))
				actions.get_child(-1).name = "LastXP"
		if not book.active.is_empty():
			if map_mode:
				button_at(actions, "Reprendre l’aventure", resume_map)
				if with_xp:
					button_at(actions, "Abandonner", confirm_abandon)
			else:
				button_at(actions, "Reprendre le duel", resume_combat)
	if with_xp:
		actions.add_theme_constant_override("separation", 10)
		for button in actions.get_children():
			button.custom_minimum_size = Vector2(142 if actions.get_child_count() > 6 else 168, 40)

# Un duel d’essai par composition. L’aventure et sa graine restent en pause.
func show_bestiary() -> void:
	if not sandbox or map_store == null:
		return
	if not Encounters.valid_trials(Encounters.bestiary) or not Encounters.valid_choir(Encounters.choir) or not Encounters.valid_events(Encounters.events) or not Encounters.valid_finals(Encounters.finals):
		header("Bestiaire indisponible","Vérifier le catalogue des rencontres de test.")
		button_at(page,"Retour aux profils",show_classes)
		return
	if map_mode:
		map_seed = run_seed
	stage.suspend()
	clear_page()
	var view := BestiaryView.new()
	page.add_child(view)
	view.build(encounter, choose_trial)

func choose_trial(key: String) -> void:
	if not sandbox or map_store == null or (not key.is_empty() and not Encounters.trials.has(key)):
		return
	map_mode = key.is_empty()
	encounter = key
	known_transformation = false
	run_seed = map_seed
	store = map_store
	if not map_mode:
		var folder := "user://sandbox/bestiary"
		if map_store.path.begins_with("user://tests/"):
			folder = map_store.path.get_base_dir().path_join("bestiary")
		store = Store.new(folder.path_join(key))
	book = store.load_profile()
	show_classes()

func new_seed() -> void:
	run_seed += 1
	if map_mode: map_seed = run_seed
	show_classes()

func show_artifacts(candidate: Dictionary) -> void:
	hero = candidate
	var row := header("Quel artefact emporteras-tu ?", hero.name + " · " + options.races[hero.race_id].name + "   /   Un seul artefact pour cette traversée.")
	var items: Array = options.artifacts
	if map_mode and progression_mode:
		if not sanctuary.has(hero.id):
			sanctuary[hero.id] = ArtifactRules.offers(run_seed, Journey.Unlocks.snapshot(book.profile,hero.id))
		items = sanctuary[hero.id]
	for i in items.size():
		var artifact: Dictionary = items[i]
		var box := panel(row, artifact.name)
		box.get_child(0).add_theme_font_size_override("font_size",22)
		box.get_parent().name = "Starter_%d" % i
		box.get_parent().set_meta("artifact_id",artifact.id)
		artifacts.icon(box,artifact.id,"StarterIcon",114)
		var detail := label_at(box, artifact.description, 17, PALE)
		detail.custom_minimum_size = Vector2(302,98)
		detail.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		detail.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		button_at(box, "Emporter", confirm.bind(artifact))
		box.get_child(-1).name = "TakeStarter_%d" % i
		box.get_child(-1).set_meta("artifact_id",artifact.id)
	button_at(page, "Retour aux profils", show_classes)

func confirm(artifact: Dictionary) -> void:
	run = Rules.start(run_seed, hero, artifact)
	if not encounter.is_empty():
		run.encounter = encounter
		run.encounter_version = Journey.Map.ENCOUNTER_VERSION
		run.formation = Encounters.group(encounter).positions.duplicate()
	elif group_size > 0:
		run.formation = Combat.Formation.scenario(group_size)
	var playable: bool = hero.id == "warrior" or (hero.id in ["mage", "rogue"] and scenario.is_empty() and options.races[hero.race_id].initial)
	var hint := "Le Guetteur t’attend." if playable else "Ce profil n’est pas disponible pour ce duel."
	if playable and map_mode:
		hint = "L’abbaye des absents    ·    15 étapes"
	elif playable and not encounter.is_empty():
		hint = Encounters.group(encounter).name
	var row := header("Au seuil du premier monde", hint)
	var box := panel(row, hero.name)
	box.add_theme_constant_override("separation", 4)
	label_at(box, options.races[hero.race_id].name, 18, MUTED)
	passive_at(box, Passives.for_hero(hero))
	box.add_child(HSeparator.new())
	var chosen := centered_row(box)
	chosen.add_theme_constant_override("separation",10)
	artifacts.icon(chosen,artifact.id,"ConfirmedArtifact",48)
	label_at(chosen, artifact.name, 18, GOLD)
	label_at(box, "%d PV maximum" % run.max_hp, 20, PALE)
	label_at(box, "%d cartes au premier tour" % (run.first_hand + Combat.Effects.new(Passives.for_hero(hero)).opening_draw()), 18, PALE)
	label_at(box, "Dialogue   +%d" % run.dialogue_bonus, 18, PALE)
	if playable:
		if store and store.locked:
			label_at(box, "Profil indisponible", 18, MUTED)
		elif book.active.is_empty():
			button_at(box, "Entrer dans l’abbaye" if map_mode else "Entrer en combat", enter_combat)
		else:
			label_at(box, "Une aventure est en pause." if map_mode else "Un duel est déjà en pause.", 18, GOLD)
	button_at(box, "Changer d’objet", show_artifacts.bind(hero))
	var actions := centered_row()
	button_at(actions, "Retour aux profils", show_classes)
	button_at(actions, "Nouvelle partie", new_seed)

func resume_map() -> void:
	route_view.clear()
	map_seed = run_seed
	journey = Journey.new(book)
	journey.resume()
	run = journey.run
	hero = run.hero
	run_seed = run.seed
	show_journey()

func show_journey() -> void:
	if journey.state.mode == "combat":
		combat = journey.fight
		show_combat()
	elif journey.state.mode in ["reward","death","complete"]:
		show_outcome()
	else:
		AbbeyView.new().build(self)

func show_outcome() -> void:
	if journey != null and journey.state.mode in ["death", "complete"] and book.history.back().has("experience"):
		show_experience(book.history.back(), show_result)
		return
	show_result()

func show_result() -> void:
	_show_arena()
	if journey != null and journey.state.get("special",false):
		if journey.state.mode == "complete":
			RelicTrial.new().open(self)
			artifacts.present(self)
			return
		if journey.state.mode == "reward" and journey.room.kind in ["elite","boss"]:
			SpecialReward.new().open(self)
			artifacts.present(self)
			return
	CombatResult.new().open(self)
	if journey != null and journey.state.mode == "reward": artifacts.present(self)

func boss_preview(offer: Dictionary, compact := false) -> String:
	return RewardPreview.describe(journey,offer,compact)

func start_relic_trial() -> void:
	if journey == null or journey.state.mode != "complete": return
	var sample := journey.trial_run()
	if sample.is_empty(): return
	# L’incarnation est clôturée. Cet essai en mémoire ne reçoit aucune sauvegarde.
	artifacts.trial_origins = artifacts.origins(self)
	trial_active = true
	journey = null
	run = sample
	hero = sample.hero
	combat = Combat.new(sample,sample.seed,sample.deck)
	stage.sync(combat,hero.race_id,hero.id)
	show_combat()

func browse_relics() -> void:
	if has_node("RelicInventory") or has_node("DeckView") or finishing or artifacts.delivering: return
	var gold: int = combat.gold if journey == null else journey.state.gold
	if journey != null and journey.state.mode == "combat": gold = journey.fight.gold
	Inventory.new().open(self,artifacts.owned(self),gold,artifacts.origins(self))

func map_journal() -> void:
	AbbeyView.new().build(self,true)

func _input(event: InputEvent) -> void:
	# Absorber le second appui d'un double clic de voyage, même si le nouvel
	# écran a déjà remplacé la carte sous la souris. Un nouveau clic reste libre.
	if just_traveled and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		just_traveled = false
		if event.double_click: get_viewport().set_input_as_handled()

func map_action(kind: String, arg: Variant) -> void:
	if artifacts.delivering: return
	var previous: int = journey.state.get("relics",[]).size()
	var gold: int = journey.state.gold
	var changed := false
	match kind:
		"travel":
			changed = journey.travel(arg)
			if changed:
				just_traveled = true
				if arg == Journey.Map.END and journey.state.world.version >= 6:
					intro_pending = journey.state.world.boss
		"choice": changed = journey.choose(arg)
		"reward": changed = journey.reward(arg)
		"elite_reward": changed = journey.claim_elite(arg.card,arg.take)
		"boss_reward": changed = journey.claim_boss(arg)
	if changed:
		var story: bool = intro_pending.is_empty() and kind in ["choice","travel"] and journey.visit.has("result_text")
		var arrival := artifacts.acquired(journey,previous)
		save_progress(story,arrival,artifacts.triggered(journey,kind,gold))

func enter_combat() -> void:
	if artifacts.delivering: return
	if map_mode:
		map_seed = run_seed
		journey = Journey.new(book)
		if journey.start(run, Journey.Map.VERSION, true, progression_mode, custom_seed, progression_mode):
			run = journey.run
			save_progress(false,artifacts.acquired(journey,0))
		else:
			header("Aventure indisponible","Vérifier le catalogue de rencontres.")
		return
	var fight := Combat.new(run, run.seed, {}, scenario)
	if not book.begin(run, fight):
		return
	combat = fight
	if encounter in BossView.BOSSES: intro_pending = encounter
	save_progress()

func resume_combat() -> void:
	var session := book.resume(scenario)
	run = session.run
	run_seed = run.seed
	hero = run.hero
	combat = session.combat
	show_combat()

func save_progress(story := false, arrival := "", triggered := []) -> void:
	if store != null and not store.save(book):
		header("Sauvegarde interrompue", store.notice)
		button_at(page, "Réessayer", save_progress.bind(story))
		return
	if not arrival.is_empty() or not triggered.is_empty():
		await artifacts.deliver(self,arrival,triggered)
	if story and journey != null:
		AbbeyView.new().build(self,false,true)
	elif journey != null:
		show_journey()
	elif combat == null:
		var entry: Dictionary = book.history.back()
		if entry.result == "abandoned" and entry.has("experience"):
			show_experience(entry, show_classes)
		else:
			show_classes()
	else:
		show_combat()

func confirm_abandon() -> void:
	var hint := "Cette incarnation sera comptée comme un abandon."
	var state: Dictionary = book.active.get("journey", {})
	if state.get("progression", false):
		if state.get("custom_seed", false):
			hint = "Graine personnalisée sans XP. L’abandon ne compte pas comme une mort."
		else:
			var preview: Dictionary = book.history.back().duplicate()
			preview.result = "abandoned"
			var gain := Progression.report(book.profile, preview)
			hint = "Tu conserves toute l’XP acquise (+%d XP). L’abandon ne compte pas comme une mort." % gain.gained
	elif map_mode and progression_mode:
		hint = "Cette aventure a commencé avant la progression de classe. Aucun gain d’XP n’est prévu."
	header("Abandonner cette aventure ?" if map_mode else "Abandonner ce duel ?", hint, not (map_mode and progression_mode))
	if map_mode and journey == null:
		button_at(page, "Garder en pause", show_classes)
	else:
		button_at(page, "Continuer l’aventure" if map_mode else "Continuer le duel", show_journey if map_mode else show_combat)
	button_at(page, "Confirmer l’abandon", abandon)

func abandon() -> void:
	if book.abandon():
		if journey != null and progression_mode: run_seed = map_seed
		journey = null
		combat = null
		save_progress()

func health_at(frame: Control, title: String, current: int, maximum: int, armor: int,
		states: Dictionary, friendly: bool) -> void:
	var panel := PanelContainer.new()
	panel.name = "HeroVitals" if friendly else "DuelVitals"
	var skin := StyleBoxFlat.new()
	skin.bg_color = Color("0a1722ef")
	skin.border_color = Color("689197") if friendly else Color("a87c69")
	skin.set_border_width_all(1)
	skin.set_corner_radius_all(7)
	skin.content_margin_left = 8
	skin.content_margin_right = 8
	skin.content_margin_top = 2
	skin.content_margin_bottom = 4
	panel.add_theme_stylebox_override("panel",skin)
	frame.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation",1)
	panel.add_child(box)
	var heading := label_at(box,title,16,Color("fff0ce"))
	heading.add_theme_font_override("font",IntentView.LORA)
	var meter := centered_row(box)
	meter.add_theme_constant_override("separation",5)
	var bar := IntentView.life_bar(meter,current,maximum,friendly)
	bar.custom_minimum_size = Vector2(193,20)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if friendly or armor > 0:
		var shield := label_at(meter,str(armor),15,Color("e4f9ff"))
		shield.name = "Block"
		shield.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		shield.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		var plate := StyleBoxFlat.new()
		plate.bg_color = Color("24435c")
		plate.set_corner_radius_all(4)
		plate.content_margin_left = 23
		plate.content_margin_right = 6
		shield.add_theme_stylebox_override("normal",plate)
		shield.custom_minimum_size.x = 48
		shield.draw.connect(draw_shield.bind(shield))
		shield.mouse_filter = Control.MOUSE_FILTER_STOP
		shield.tooltip_text = "Blocage · %d dégâts absorbables" % armor
		shield.accessibility_name = shield.tooltip_text
	if not states.is_empty():
		status_badges(box,states)
	# Centrer sur le combattant, en laissant sa coiffe et ses gestes dégagés.
	var width := maxf(260,panel.get_combined_minimum_size().x)
	panel.size = Vector2(width,panel.get_combined_minimum_size().y)
	var x := 286.0 if friendly else 996.0
	var y := 91.0
	if friendly:
		var height: float = stage.view.HERO_HEIGHTS[stage.view.race]
		y = maxf(y,roundf(stage.position.y + 431 - 18 - 250*height) - panel.size.y)
	panel.position = Vector2(roundf(x-width*0.5),y) - page.position

func draw_shield(label: Label) -> void:
	var shape := PackedVector2Array([Vector2(4,4),Vector2(11,2),Vector2(18,4),
		Vector2(17,12),Vector2(11,18),Vector2(5,12),Vector2(4,4)])
	label.draw_colored_polygon(shape,Color("4785aa"))
	label.draw_polyline(shape,Color("cbecf8"),1.5,true)
	label.draw_line(Vector2(11,4),Vector2(11,16),Color("9ed4ee"),1.4,true)

func status_badges(box: Control, states: Dictionary) -> void:
	var badges := HBoxContainer.new()
	badges.alignment = BoxContainer.ALIGNMENT_CENTER
	badges.add_theme_constant_override("separation", 8)
	box.add_child(badges)
	for id in states:
		var definition: Dictionary = Combat.Statuses.catalog()[id]
		var positive: bool = definition.kind == "positive"
		var title_text: String = definition.name if states.size() == 1 else definition.short
		var unit := "ch" if definition.stack == "add" else "t"
		var text := "%s %s %d %s" % ["+" if positive else "−", title_text, states[id].value, unit]
		var badge := label_at(badges, text, 12 if states.size() > 3 else 14, Color("84dfd0") if positive else Color("ffb29a"))
		badge.mouse_filter = Control.MOUSE_FILTER_STOP
		badge.tooltip_text = "%s · %s · %d %s\n%s" % [definition.name, "positif" if positive else "négatif",
			states[id].value, "charge(s)" if unit == "ch" else "tour(s)", definition.description]

func deck_button(parent: Control) -> Button:
	var deck: Dictionary = book.active.deck if not trial_active and book.active.has("deck") else combat.deck
	var count := 0
	for item in deck.instances:
		if not item.get("temporary",false):
			count += 1
	return DeckView.shortcut(parent,"Deck · %d " % count,browse_cards,true)

func browse_cards(key := "deck") -> void:
	if has_node("DeckView"): return
	var deck: Dictionary = book.active.deck if not trial_active and book.active.has("deck") else combat.deck
	var fight := combat if stage.visible else null
	if journey != null:
		fight = journey.fight if journey.state.mode == "combat" else null
	var browser := DeckView.new()
	var gold: int = journey.state.gold if journey != null else 0
	var displayed := hero.duplicate(true)
	if journey != null and fight == null and journey.state.get("special",false):
		displayed.stats = journey.effective_stats()
	var content: Dictionary = journey.state.get("content",{}) if journey else {}
	browser.open(self,DeckView.Index.new(deck,displayed,fight,gold,content),key)
	var screen := page.get_child(0)
	if incarnation.panel == null and screen is AbbeyView and screen.focused_offer != null:
		browser.previous_focus = screen.focused_offer

func show_exhausted() -> void:
	browse_cards("exhausted")

func show_modifiers(parent: Control) -> void:
	var row := centered_row(parent)
	var values := combat.stats()
	var ledger := combat.modifiers
	for key in Rules.STAT_KEYS:
		var summary := "%s %d" % [Modifiers.SHORT[key], values[key]]
		var badge := label_at(row, summary, 15, GOLD if values[key] != hero.stats[key] else PALE)
		badge.mouse_filter = Control.MOUSE_FILTER_STOP
		var generated: int = hero.get("generated_stats", {}).get(key, hero.stats[key])
		var lines := PackedStringArray(["%s · base %d · peuple %+d" % [Rules.STAT_LABELS[key], generated, hero.stats[key] - generated]])
		for s in ledger.sources:
			if s.stat != key:
				continue
			var origin: String = s.source
			if s.has("instance_id"):
				origin += " n° %d" % s.instance_id
			if s.has("owner"):
				origin += " · " + s.owner
			var duration: String = Modifiers.DURATIONS[s.duration]
			if s.has("owner"):
				duration = "jusqu’à restitution ou mort du voleur"
			var line := "%+d · %s · %s" % [Modifiers.delta(s), origin, duration]
			if s.has("reserve"):
				line += " · %d PV temp." % s.reserve
			lines.append(line)
		if key in ledger.swap.values():
			var pair := ledger.swap
			var shift: int = pair.gain_a - pair.loss_a if key == pair.a else pair.gain_b - pair.loss_b
			lines.append("%+d · Échange %s ↔ %s · jusqu’au prochain tour" % [shift, Modifiers.SHORT[pair.a], Modifiers.SHORT[pair.b]])
		badge.tooltip_text = "\n".join(lines)
	var reserve := label_at(row, "PV temporaires  %d" % ledger.temporary_hp(), 15, Color("84dfd0"))
	reserve.tooltip_text = "Après l’armure, avant les PV réels. Survole VIT pour voir chaque réserve."
	reserve.mouse_filter = Control.MOUSE_FILTER_STOP

func lab_action(index: int) -> void:
	if not sandbox or scenario.get("deck_id") != "test.modifiers" or combat.outcome != Combat.Outcome.ACTIVE:
		return
	Lab.apply(combat, index)
	after_action()
	stage.sync(combat, hero.race_id, hero.id)

func lab_controls(row: Control) -> void:
	row.add_theme_constant_override("separation", 6)
	for i in Lab.LABELS.size():
		var button := Button.new()
		button.text = Lab.LABELS[i]
		button.tooltip_text = Lab.HELP[i]
		button.add_theme_font_size_override("font_size", 14)
		button.pressed.connect(lab_action.bind(i))
		row.add_child(button)

func show_pacts(parent: Control) -> void:
	var groups := {}
	for pact in combat.effects.pacts:
		if not groups.has(pact.card_id):
			groups[pact.card_id] = []
		groups[pact.card_id].append(pact.instance_id)
	var row := centered_row(parent)
	for id in groups:
		var model: Dictionary = combat.catalog.models[id]
		var text := "%s ×%d · %s" % [model.name, groups[id].size(), CardButton.pact_text(model.pact)]
		var badge := label_at(row, text, 14, GOLD)
		badge.mouse_filter = Control.MOUSE_FILTER_STOP
		badge.tooltip_text = "%s · %s par exemplaire\nSources %s · jusqu’à la fin du combat" % [
			model.name, CardButton.pact_text(model.pact), str(groups[id])]

# Le cadre de référence reste à l'échelle 1. Ces zones réutilisent les
# contrôles du duel en laissant le quai libre entre les jauges et la main.
func duel_band(frame: Control, y: int, height: int, tint: Color) -> VBoxContainer:
	if tint.a > 0:
		var background := ColorRect.new()
		background.mouse_filter = Control.MOUSE_FILTER_IGNORE
		background.color = tint
		background.position = Vector2(0, y) - page.position
		background.size = Vector2(1280, height)
		frame.add_child(background)
	var stack := VBoxContainer.new()
	stack.position = Vector2(0, y - page.position.y)
	stack.size = Vector2(1120, height)
	stack.alignment = BoxContainer.ALIGNMENT_CENTER
	stack.add_theme_constant_override("separation", 2)
	frame.add_child(stack)
	return stack

func show_casts(top: Control) -> void:
	var row := centered_row(top)
	var queue := combat.casting
	row.add_theme_constant_override("separation",12)
	label_at(row, "Incantations  %d / %d" % [queue.entries.size(),queue.capacity],14,GOLD).name = "CastCapacity"
	if not combat.effects.pacts.is_empty():
		var active_pacts := PackedStringArray()
		for source in combat.effects.pacts:
			active_pacts.append(combat.catalog.models[source.card_id].name)
		var badge := label_at(row, "Pactes ×%d" % active_pacts.size(), 13, PALE)
		badge.mouse_filter = Control.MOUSE_FILTER_STOP
		badge.tooltip_text = "\n".join(active_pacts)

func choice_controls(row: Control, kind: String) -> void:
	if kind == "oblivion":
		label_at(row, "Oubli  ·  0 énergie  ·  Défausse une autre carte pour épuiser celle-ci",16,GOLD)
		return
	if kind == "memory":
		MageView.choices(self,row,combat,kind)
		return
	if kind == "discard":
		label_at(row, "Concentration   ·   Choisis une carte à défausser", 19, GOLD)
		return
	if kind == "accelerate":
		var ritual: bool = combat.model_for(combat.casting.choice.card).id == "mage.r08"
		var action := "Résoudre (−4 PV)" if ritual else "Avancer de 1 tour"
		label_at(row, action + " · Choisis un cercle", 16, GOLD)
		return
	label_at(row, "Choisis une nouvelle cible", 17, GOLD)
	if not combat.group:
		for target in combat.living_targets():
			button_at(row, target, choose_target.bind(target))

# Le glisser direct valide les deux étapes du moteur en une seule action.
# Au clic, la première est déjà sauvegardée et peut venir d’une reprise.
func _choose_spell(card: int, instance_id: int) -> void:
	if finishing or combat == null or combat.casting.find(instance_id).is_empty(): return
	var pending := combat.casting.choice
	if pending.is_empty():
		if not combat.needs_spell_target(card) or not combat.play(card): return
	elif pending.get("kind") != "accelerate" or pending.card != card:
		return
	choose_card(instance_id)

func choose_card(id: int) -> void:
	var before := combat.block
	if combat.choose_card(id):
		after_action(true)
		_present(before, false)

func choose_target(id: String) -> void:
	var before := combat.block
	if combat.choose_target(id):
		after_action(true)
		_present(before, false)

func cancel_choice() -> void:
	if combat.cancel_choice():
		after_action()

func choose_rogue(value: int) -> void:
	var before := combat.block
	if combat.choose_rogue(value):
		after_action(true)
		if combat.choice.is_empty(): _present(before,false)

func fouille() -> void:
	if combat.fouille():
		after_action(true)
		_present(combat.block, false)

func show_purse(top: Control, active: bool) -> void:
	var row := centered_row(top)
	label_at(row, "Bourse · %d PO" % combat.gold, 15, GOLD)
	if active:
		var prize := "Prime · %d PO et 1 énergie" % combat.effects.contract_gold()
		label_at(row, prize, 14, PALE)
		RogueView.purse(self,row,combat)
		if combat.effects.next_attack > 0:
			label_at(row, "Feinte · +%d à la prochaine attaque" % combat.effects.next_attack, 14, Color("84dfd0"))
	else:
		label_at(row, "Primes reçues · +%d PO" % combat.bounty_gold, 15, PALE)

func pile_column(frame: Control, left: bool) -> VBoxContainer:
	var column := VBoxContainer.new()
	column.name = "LeftPiles" if left else "RightPiles"
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.position = Vector2(10 if left else 1146,485) - page.position
	column.size = Vector2(124,180)
	frame.add_child(column)
	return column

func show_piles(frame: Control) -> void:
	var left := pile_column(frame,true)
	var right := pile_column(frame,false)
	label_at(left,"Énergie   %d / 3" % combat.energy,22,GOLD)
	deck_button(left)
	fan.draw_stack = DeckView.shortcut(left,"Pioche · %d" % combat.draw_pile.size(),browse_cards.bind("draw"))
	fan.discard_pile = DeckView.shortcut(right,"Défausse · %d" % combat.discard.size(),browse_cards.bind("discard"))
	fan.exhausted_pile = DeckView.shortcut(right,"Épuisées · %d" % combat.exhausted.size(),show_exhausted)
	CombatHud.piles(left)
	CombatHud.piles(right)

# L'offre peut être restaurée sans objet Combat. La visite conserve alors
# l'identité du groupe effectivement rencontré, y compris après un événement.
func _show_arena() -> void:
	if journey != null and journey.state.get("path", []).size() > 1:
		stage.view.set_arena(journey.room, journey.visit.get("encounter", ""))
	else:
		stage.view.set_arena({}, combat.formation.encounter if combat != null else "")

func show_combat() -> void:
	_show_arena()
	var memory := spells.memory(self)
	if not stage.visible:
		stage.sync(combat, hero.get("race_id", ""), hero.get("id", ""))
	clear_page()
	# L’arrivée est purement visuelle. L’état a déjà été sauvé avant l’entrée.
	if not intro_pending.is_empty():
		var key := intro_pending
		intro_pending = ""
		BossView.new().open(self,key,journey.visit.get("result_text","") if journey else "")
		return
	var frame := Control.new()
	frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_child(frame)
	artifacts.in_combat(self,combat)
	var top := duel_band(frame, 0, 48, Color("0b1420fa"))
	top.position.x = 20 - page.position.x
	top.size.x = 1240
	var controls := duel_band(frame, 48, 41, Color.TRANSPARENT)
	var bottom := duel_band(frame, 473, 247, Color.TRANSPARENT)
	bottom.add_theme_constant_override("separation", 4)
	var choice: String = combat.choice.get("kind",combat.casting.choice.get("kind",""))
	var active := combat.outcome == Combat.Outcome.ACTIVE
	var title := ("Combat" if combat.group else "Duel") + "   ·   Tour %d" % combat.turn
	var hint := "%s   ·   Le blocage expire au début de ton prochain tour." % run.artifact.name
	var definition: Dictionary = Passives.catalog().get(combat.passive_id, {})
	if not definition.is_empty():
		hint = "%s    ·    %s    ·    %s" % [run.artifact.name, definition.name, Passives.status(definition)]
	if artifacts.bar != null: hint = hint.trim_prefix(run.artifact.name).strip_edges().trim_prefix("·").strip_edges()
	if not active:
		title = "Victoire" if combat.outcome == Combat.Outcome.VICTORY else "Défaite"
		hint = "Duel terminé au tour %d." % combat.turn
	if trial_active:
		hint = "Essai D20 · Combat sans sauvegarde" if run.get("dice_trial",false) else "Essai du butin · Combat libre sans sauvegarde"
	elif book.test_mode:
		hint = "Revanche de test · Statistiques permanentes inchangées."
	elif store and not store.notice.is_empty():
		hint = store.notice
	var crits := combat.resolved_hits.filter(func(hit): return hit.critical)
	if not crits.is_empty():
		var amounts := crits.map(func(hit): return str(hit.amount))
		hint += "   ·   Critique ! %s dégâts" % " + ".join(amounts)
	if active and not combat.group and not combat.effects.pacts.is_empty() and combat.effects.effect == "debuff_damage" and not scenario.has("theft_attack"):
		hint += "   ·   +%d actif" % combat.effects.amount if Combat.Statuses.negative(combat.enemy_statuses) else "   ·   Cible sans malus"
	if active:
		var penalties := {}
		for source in combat.modifiers.sources:
			if source.has("curse_id"):
				penalties[source.stat] = penalties.get(source.stat,0) - Modifiers.delta(source)
		for stat in penalties:
			hint += "   ·   %s −%d %s" % ["Souvenir noyé" if stat == "intelligence" else "Malédiction",penalties[stat],Modifiers.SHORT[stat]]
	var headline := centered_row(top)
	var compact_banner := banner_text().replace("     /     ", " · ").replace("V E I L L E", "VEILLE")
	label_at(headline, compact_banner, 13, GOLD)
	label_at(headline, title, 18, PALE)
	if active and journey != null and "last_flame" in journey.state.facts:
		var spent: bool = "flame_spent" in journey.state.facts
		var light := label_at(headline,"Flamme utilisée" if spent else "Flamme prête",14,MUTED if spent else GOLD)
		light.mouse_filter = Control.MOUSE_FILTER_STOP
		light.tooltip_text = AbbeyView.Ritual.lantern(journey.state)
	var summary := label_at(headline, hint.replace("    ·    ", " · "), 14, MUTED)
	if hero.id == "rogue":
		summary.clip_text = true
		summary.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		summary.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	if hero.id in ["mage", "rogue"] and not definition.is_empty():
		summary.mouse_filter = Control.MOUSE_FILTER_STOP
		summary.tooltip_text = hint + "\n" + Passives.description(definition)
	if hero.id == "rogue" and not active:
		show_purse(top, false)
	var race_name: String = options.races.get(hero.race_id, {}).get("name", "Race inconnue")
	health_at(frame, hero.name + " · " + race_name, combat.hp, combat.max_hp(), combat.block, combat.player_statuses, true)
	if combat.group:
		# En aventure, la formation sauvegardée détermine les gestes à annoncer.
		# Le sélecteur du bestiaire ne décrit que les duels d’essai.
		var units := combat.formation.units
		var solo_cycle: bool = units.size() == 1 and (Encounters.bestiary.models.has(units[0].model) \
			or Encounters.choir.models.has(units[0].model))
		var finale: bool = units[0].model in BossView.BOSSES
		if finale or solo_cycle or Encounters.bestiary.groups.has(encounter) or Encounters.choir.groups.has(encounter):
			BestiaryView.intentions(self,frame)
		else:
			preload("res://src/intentions.gd").display(self,frame)
		if units[0].model == "faceless_abbot":
			RegisterView.new().open(self,frame,units[0])
		var action := "Clic ou glisser-déposer" if active else "Combat terminé"
		if active and units.size() == 1 and units[0].get("ai",{}).get("pending",false):
			match units[0].model:
				"faceless_brother": action = "« Voilà. Je me souviens. »"
				"last_faithful": action = "« Je vous ai attendu. J’ai assez attendu. »"
		if combat.formation.phase:
			action = "Phase ennemie"
		elif active and combat.guilt_loss() > 0:
			action = "Fin de tour · −%d PV hors armure" % combat.guilt_hp_loss()
		var occupied: bool = (artifacts.bar != null and artifacts.bar.size.x > 460) or combat.formation.phase or not choice.is_empty() or (hero.id == "rogue" and combat.show_fouille())
		if choice not in ["duality","oblivion","discard","accelerate","die"]:
			var notice := centered_row(duel_band(frame, 91 if occupied else 56, 35, Color.TRANSPARENT))
			aim.spell_notice = notice
			label_at(notice,action,16,GOLD)
			CombatHud.counters(notice)
	elif active:
		var lethal := not combat.enemy_survives_start()
		var attack := "Poison mortel" if lethal else "Attaque  %d" % combat.intention()
		var loss := "Aucune attaque" if lethal else "Perte : %d PV" % combat.incoming_damage()
		var plan := {} if lethal else {"damage":combat.intention()}
		IntentView.present(self, frame, "watcher", stage.BattleView.DUEL_ZONE, "", "", "",
			attack, loss, attack + " · " + loss, plan)
	if not combat.group:
		var enemy := Combat.Data.WATCHER
		health_at(frame, enemy.name, combat.enemy_hp, enemy.max_hp, combat.enemy_block, combat.enemy_statuses, false)
	# La liste reçoit les événements avant les info-bulles du champ de bataille.
	if choice != "duality": spells.show_ring(self,frame)
	# Le choix sauvegardé remplace les commandes de combat, y compris à la reprise.
	# Ne pas réarmer la visée sous les cartes ni rejouer le geste d'origine.
	if active and choice == "duality":
		spells.suspend_hand(memory)
		CombatHud.duality(frame,self)
		if journey != null:
			incarnation.button(frame.get_node("DualityChoice")).position = Vector2(1076,60)
		return
	if combat.formation.phase:
		var phase_row := centered_row(controls)
		label_at(phase_row, "Résolution de gauche à droite", 20, GOLD)
		deck_button(phase_row)
		CombatHud.counters(phase_row)
		artifacts.reserve(controls,page.position.x)
		if not memory.is_empty():
			fan = HandFan.new()
			bottom.add_child(fan)
			spells.prepare_hand(self)
			fan.present(combat,aim,memory)
		actor_wait = 1.10 if not combat.last_enemy_hit.is_empty() else 0.48
		return
	if active:
		aim.bind_combat(combat)
		var reduce := CheckButton.new()
		reduce.name = "ReduceEffects"
		reduce.text = "Effets réduits"
		reduce.tooltip_text = "Limiter les transitions, les rotations, les particules et les secousses."
		reduce.add_theme_font_size_override("font_size",13)
		reduce.position = Vector2(1094,53) - page.position
		var plate := StyleBoxFlat.new()
		plate.bg_color = Color("0e1b26e8")
		plate.set_corner_radius_all(4)
		plate.set_content_margin_all(5)
		for state in ["normal","hover","pressed","hover_pressed"]:
			reduce.add_theme_stylebox_override(state,plate)
		reduce.button_pressed = stage.impacts.reduced
		reduce.toggled.connect(stage.reduce_effects)
		reduce.toggled.connect(spells.set_reduced.bind(self))
		frame.add_child(reduce)
		if hero.id == "rogue":
			show_purse(top, true)
		elif hero.id == "mage" or not combat.casting.entries.is_empty():
			show_casts(top)
		elif not combat.modifiers.sources.is_empty() or not combat.modifiers.swap.is_empty():
			show_modifiers(top)
		elif not combat.effects.pacts.is_empty():
			show_pacts(top)
		elif not definition.is_empty():
			var description := Passives.description(definition)
			if not combat.group and combat.effects.effect == "debuff_damage":
				description += "   ·   " + ("Bonus actif" if Combat.Statuses.negative(combat.enemy_statuses) else "Cible sans malus")
			if not combat.effects.reactions.is_empty():
				description += "   ·   Réactions prêtes %d" % combat.effects.reactions.size()
			if not combat.effects.boosts.is_empty():
				var bonus = combat.effects.boosts.reduce(func(sum, b): return sum+b.amount,0)
				description += "   ·   Serments +%d sur la prochaine attaque" % bonus
			label_at(top, description, 14, PALE)
		var status := centered_row(controls)
		fan = HandFan.new()
		bottom.add_child(fan)
		spells.prepare_hand(self)
		if not combat.choice.is_empty():
			RogueView.choices(self,status,combat)
		elif not choice.is_empty():
			choice_controls(status, choice)
			if choice == "accelerate" and frame.has_node("BossRegister"):
				# Bandeau de 32 px juste au-dessus du registre (y = 81).
				controls.size.y = 32
		else:
			show_piles(frame)
			if hero.id == "rogue": RogueView.search(self,status,combat)
			if sandbox and scenario.get("deck_id") == "test.modifiers":
				lab_controls(status)
		CombatHud.counters(status)
		artifacts.reserve(controls,page.position.x)
		var compact := combat.hand.size() > 6
		for card in combat.hand:
			var plan := combat.preview(card)
			var pick: bool = choice in ["copy","heritage"] and card in combat.choice.options
			if pick: plan.reason = ""
			var discarding: bool = choice == "discard" or (choice == "oblivion" and card != combat.casting.choice.card)
			if discarding:
				plan.reason = ""
				plan.discard_choice = true
			var enemy_label: String = "Cible" if map_mode or not encounter.is_empty() else Combat.Data.WATCHER.name
			var button := CardButton.new(plan, compact, enemy_label, combat.hand.size(), combat.model_for(card))
			if pick:
				button.name = "RogueOption_%d" % card
				var preview := combat.rogue_preview(card)
				if preview.has("selected_cost"):
					var action := "Copie temporaire" if choice == "copy" else "Pour le combat"
					button.tooltip_text = "%s · %d énergie\n%s" % [action,preview.selected_cost,button.tooltip_text]
					button.accessibility_description = button.tooltip_text
				button.pressed.connect(choose_rogue.bind(card))
			else:
				button.pressed.connect(spells.select.bind(card,button,self) if discarding else play_card.bind(card))
			fan.add_card(card,button)
			if choice.is_empty():
				aim.buttons[card] = button
		fan.present(combat,aim,memory)
		if choice in ["discard","oblivion"]:
			spells.show_socket(self,frame)
	var actions := centered_row(bottom)
	actions.add_theme_constant_override("separation",14)
	if not active or not choice.is_empty():
		deck_button(actions)
	if active and choice.is_empty():
		button_at(actions, "Terminer le tour", end_turn)
	elif choice in ["accelerate","memory","oblivion","copy","heritage","corpses","debt"]:
		button_at(actions, "Annuler le choix", cancel_choice)
	if map_mode and not trial_active:
		if journey != null:
			var inspect := incarnation.button(actions)
			# Comme le deck, la fiche se consulte sans annuler la cible.
			inspect.add_to_group("deck_shortcuts")
		button_at(actions, "Journal", map_journal)
	else:
		button_at(actions, "Rejouer · même graine", replay)
	button_at(actions, "Retour aux profils", show_classes)
	if active and not book.test_mode and not trial_active:
		button_at(actions, "Abandonner", confirm_abandon)
	if journey != null:
		for action in actions.get_children():
			if action is Button:
				action.custom_minimum_size.x = minf(action.custom_minimum_size.x,188)
	CombatHud.actions(actions)
	_show_dice(frame)

# La simulation et la sauvegarde sont déjà terminées. Le journal ne sert
# qu'à présenter les vrais jets, y compris le dernier coup du combat.
func _show_dice(frame: Control) -> void:
	var logbook := combat.dice_log
	var events := logbook.since(logbook.presented)
	var restored := events.is_empty()
	if restored:
		var pending := combat.pending_dice()
		if pending.is_empty(): return
		events.append(pending)
	logbook.presented = logbook.serial
	dice = DiceOverlay.new()
	dice.position = -page.position
	frame.add_child(dice)
	dice.setup(events,stage.impacts.reduced,restored)
	aim.set_process_input(not dice.blocks_actions())
	# Éviter que les bulles passent sous les dés et que le résultat final
	# soit lisible dans les barres dès le premier tour de rotation.
	for intent in frame.find_children("Intent_*","Control",false,false):
		var bubble := intent.get_node_or_null("Identity/Bubble") as Control
		if bubble and bubble.visible:
			bubble.hide()
			dice.completed.connect(bubble.show,CONNECT_ONE_SHOT)
	if dice.rolling and not dice.pair:
		for panel in frame.get_children():
			if panel.name in ["HeroVitals","DuelVitals"] or panel.name.begins_with("Intent_"):
				if panel.visible:
					panel.hide()
					dice.revealed.connect(panel.show,CONNECT_ONE_SHOT)
		var details := frame.find_child("PurseDetails",true,false) as Label
		if details:
			details.hide()
			dice.revealed.connect(details.show,CONNECT_ONE_SHOT)
	dice.chosen.connect(choose_rogue)
	dice.completed.connect(_close_dice)

func _close_dice() -> void:
	dice.get_parent().remove_child(dice)
	dice.queue_free()
	dice = null
	aim.set_process_input(true)

func _present(before: int, enemy_turn: bool) -> void:
	if dice != null and dice.rolling and not dice.pair:
		# L’impact reste synchronisé avec la révélation, même après un clic.
		dice.revealed.connect(stage.present.bind(combat,before,enemy_turn),CONNECT_ONE_SHOT)
	else:
		stage.present(combat,before,enemy_turn)

func after_action(animate := false) -> void:
	if finishing: return
	var previous: int = journey.state.get("relics",[]).size() if journey else 0
	var recorded := false if trial_active else (journey.record() if journey != null else book.record(combat))
	if recorded and journey != null:
		artifacts.pending_event = artifacts.acquired(journey,previous)
		if journey.state.mode == "reward":
			artifacts.reward_pulses = artifacts.triggered(journey,"victory",combat.gold)
	if animate and combat.outcome != Combat.Outcome.ACTIVE and stage.visible:
		# Le dénouement est irréversible avant même la première image du geste.
		if recorded and store != null and not store.save(book):
			header("Sauvegarde interrompue", store.notice)
			button_at(page, "Réessayer", save_progress)
			return
		var memory := spells.memory(self)
		clear_page()
		finishing = true
		artifacts.in_combat(self,combat)
		# Les derniers déplacements accompagnent la chute, sans commande active.
		var frame := Control.new()
		frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
		page.add_child(frame)
		spells.show_ring(self,frame)
		if not memory.is_empty():
			var bottom := duel_band(frame,473,247,Color.TRANSPARENT)
			fan = HandFan.new()
			bottom.add_child(fan)
			spells.prepare_hand(self)
			fan.present(combat,aim,memory)
		_show_dice(frame)
		pause_after_fall = .30
	elif recorded:
		save_progress()
	elif journey == null:
		show_combat()

func play_card(card: int, target := "") -> void:
	var before := combat.block
	if combat.play(card,target):
		after_action(true)
		if combat.casting.choice.is_empty() and combat.choice.is_empty():
			_present(before, false)

func end_turn() -> void:
	var before := combat.block
	if combat.end_turn():
		after_action(true)
		# Une victoire à la fin du tour ne passe pas par advance_enemy().
		if not combat.group or combat.outcome != Combat.Outcome.ACTIVE or not combat.visual_hits.is_empty():
			_present(before, not combat.group)

func _process(delta: float) -> void:
	if has_node("RelicInventory") or artifacts.delivering: return
	if dice != null: return
	if finishing:
		if not stage.finished(): return
		pause_after_fall -= delta
		if pause_after_fall <= 0:
			finishing = false
			show_outcome()
		return
	if combat == null or not stage.visible or not combat.formation.phase:
		return
	actor_wait -= delta
	if actor_wait > 0:
		return
	var before := combat.block
	if combat.advance_enemy():
		after_action(true)
		_present(before,not combat.last_enemy_hit.is_empty())
		actor_wait = maxf(actor_wait,stage.view.action_seconds+.02)

func replay() -> void:
	finishing = false
	if trial_active:
		combat = Combat.new(run,run.seed,run.deck)
	else:
		book.replay(combat)
	stage.sync(combat, hero.race_id, hero.id)
	show_combat()

func show_statistics(seeded := false) -> void:
	var split := map_mode and progression_mode
	var p := book.statistics(seeded) if split else book.profile
	var title := "Essais de carte" if map_mode else "Bilan permanent"
	var note := "Les revanches de test sont exclues des statistiques et de l’historique."
	if split:
		title = "Graines personnalisées" if seeded else "Parties ordinaires"
		note = "Les graines personnalisées sont suivies séparément et ne donnent pas d’XP."
	var row := header("Statistiques", note, not split)
	var summary := panel(row, title)
	for pair in [
		["Parties commencées", p.started], ["Morts définitives", p.deaths],
		["Duels gagnés", p.duel_wins], ["Victoires complètes", p.victories],
		["Abandons", p.abandons], ["Ennemis éliminés", p.kills],
		["Dégâts infligés", p.damage_dealt], ["Dégâts reçus", p.damage_taken],
		["Plus gros coup", p.largest_hit], ["Dégâts bloqués", p.blocked],
		["Cartes jouées", p.cards_played]]:
		label_at(summary, "%s    %d" % pair, 17, PALE)
	summary.add_theme_constant_override("separation", 6)
	var records := panel(row, "Incarnations")
	records.get_parent().custom_minimum_size.x = 700
	if p.started == 0:
		label_at(records, "Aucune incarnation pour le moment.", 18, MUTED)
	else:
		var scroll := ScrollContainer.new()
		scroll.custom_minimum_size.y = 320
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		records.add_child(scroll)
		var list := VBoxContainer.new()
		list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		scroll.add_child(list)
		var names := {}
		for item in options.classes + options.artifacts:
			names[item.id] = item.name
		for i in range(book.history.size() - 1, -1, -1):
			if not split or book.history[i].get("custom_seed", false) == seeded:
				show_entry(list, book.history[i], names)
	if split:
		var actions := centered_row()
		button_at(actions, "Parties ordinaires" if seeded else "Graines personnalisées", show_statistics.bind(not seeded))
		button_at(actions, "Retour aux profils", show_classes)
	else:
		button_at(page, "Retour aux profils", show_classes)

func show_entry(list: Control, entry: Dictionary, names: Dictionary) -> void:
	var results := {"world_test":"Abbaye traversée", "active": "En pause", "death": "Mort définitive", "abandoned": "Abandon",
		"duel_win": "Duel gagné", "final_win": "Victoire complète"}
	var result: String = results[entry.result]
	if entry.death_cause == Combat.Data.WATCHER.id:
		result += " · Guetteur"
	elif Encounters.models.has(entry.death_cause):
		result += " · " + Encounters.models[entry.death_cause].name
	elif entry.death_cause == "curse.guilt":
		result += " · Malédiction de fin de tour"
	elif entry.death_cause == "poison":
		result += " · Poison"
	elif entry.death_cause == "sacrifice":
		result += " · Sacrifice"
	list.add_child(HSeparator.new())
	label_at(list, "N° %d    ·    %s    ·    %s" % [entry.id, names[entry.class_id], result], 19, GOLD)
	if entry.has("experience"):
		var xp: Dictionary = entry.experience
		label_at(list, "+%d XP    ·    Niveau %d    ·    %d XP au total" % [xp.gained, Progression.level(xp.after), xp.after], 16, GOLD)
	var race := Rules.Races.display_name(options.races, entry.get("race_id", ""))
	label_at(list, "%s    ·    Graine %s    ·    %s" % [race, entry.seed, Journey.Relics.name_of(entry.artifact_id)], 16, PALE)
	if entry.has("passive_id"):
		var definition: Dictionary = Passives.catalog()[entry.passive_id]
		label_at(list, "%s    ·    %s" % [definition.name, Passives.status(definition)], 16, GOLD)
		var description := label_at(list, Passives.description(definition), 15, PALE)
		description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var values := PackedStringArray()
	for key in Rules.STAT_KEYS:
		values.append("%s %d" % [Rules.STAT_LABELS[key], entry.stats[key]])
	label_at(list, "   ".join(values), 15, MUTED)
	if entry.has("gold"):
		label_at(list, "Bourse · %d PO    ·    Primes reçues +%d PO" % [entry.gold, entry.bounty_gold], 16, GOLD)
	var m: Dictionary = entry.metrics
	label_at(list, "Dégâts infligés %d   ·   Reçus %d   ·   Record %d   ·   Éliminations %d" % [
		m.damage_dealt, m.damage_taken, m.largest_hit, m.kills], 16, PALE)
	label_at(list, "Cartes jouées %d   ·   Dégâts bloqués %d" % [m.cards_played, m.blocked], 15, MUTED)
