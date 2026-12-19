extends Control

const Rules = preload("res://src/departure.gd")
const Combat = preload("res://src/combat.gd")
const CardButton = preload("res://src/card_button.gd")
const Chronicle = preload("res://src/chronicle.gd")
const Store = preload("res://src/profile_store.gd")
const Passives = preload("res://src/passives.gd")
var store: Store
var book: Chronicle
var sandbox := false
var scenario := {}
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

func _ready() -> void:
	# Les tests injectent un répertoire privé avant l’entrée dans l’arbre.
	if store == null and DisplayServer.get_name() != "headless":
		sandbox = "--test-profile" in OS.get_cmdline_user_args()
		var directory := "user://sandbox" if sandbox else "user://"
		var args := OS.get_cmdline_user_args()
		if sandbox and ("--statuses" in args or "--powers" in args):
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
	add_child(page)
	page.position = Vector2(80, 45)
	page.size = Vector2(1120, 630)
	page.add_theme_constant_override("separation", 10)
	if Combat.Catalog.current().is_empty() or Combat.Statuses.catalog().is_empty():
		header("Catalogue de cartes indisponible", "Vérifier les données du prototype")
		return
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
	for child in page.get_children():
		page.remove_child(child)
		child.queue_free()

func banner_text() -> String:
	var banner := "V E I L L E     /     GRAINE   %06d" % run_seed
	if scenario.get("deck_id", "").begins_with("test."):
		banner += "     /     POUVOIRS" if scenario.deck_id == "test.powers" else "     /     STATUTS"
	return banner + ("     /     PROFIL DE TEST" if sandbox else "")

func header(title: String, hint: String) -> HBoxContainer:
	stage.suspend()
	clear_page()
	label_at(page, banner_text(), 16, GOLD)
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

func show_classes() -> void:
	combat = null
	run = {}
	hero = {}
	options = Rules.generate(run_seed, book.profile.unlocks)
	var title := "Qui portera la lumière ?"
	if store and not store.notice.is_empty():
		title = store.notice
	elif not book.active.is_empty():
		title = "Un duel est en pause"
	var row := header(title, "")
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
		if candidate.id == "warrior":
			var catalog := Combat.Catalog.current() if scenario.is_empty() else scenario
			var model: Dictionary = catalog.models[catalog.preview_id]
			card_name = model.name
			damage = Combat.Resolver.plan(model, candidate.stats, 0, Combat.Effects.new({})).damage
		else:
			damage = Rules.damage(candidate)
		var preview := label_at(box, "%s  ·  %d dégâts" % [card_name, damage], 16, PALE)
		if candidate.id == "warrior" and scenario.is_empty():
			var current := Combat.Catalog.current()
			if current.race_cards.has(candidate.race_id):
				var counts := {}
				for id in current.order:
					counts[id] = counts.get(id, 0) + 1
				preview.mouse_filter = Control.MOUSE_FILTER_STOP
				preview.tooltip_text = "Deck du Guerrier"
				for id in counts:
					preview.tooltip_text += "\n%d × %s" % [counts[id], current.models[id].name]
				preview.tooltip_text += "\n1 × " + current.models[current.race_cards[candidate.race_id]].name
		box.add_child(HSeparator.new())
		passive_at(box, Passives.for_hero(candidate))
		button_at(box, "Choisir", show_artifacts.bind(candidate))
	var actions := centered_row()
	button_at(actions, "Nouvelle graine", new_seed)
	if store and store.locked:
		return
	button_at(actions, "Statistiques", show_statistics)
	if not book.active.is_empty():
		button_at(actions, "Reprendre le duel", resume_combat)

func new_seed() -> void:
	run_seed += 1
	show_classes()

func show_artifacts(candidate: Dictionary) -> void:
	hero = candidate
	var row := header("Quel objet emporteras-tu ?", hero.name + " · " + options.races[hero.race_id].name + "   /   Un seul artefact pour cette traversée.")
	for artifact in options.artifacts:
		var box := panel(row, artifact.name)
		label_at(box, artifact.description, 15, PALE)
		button_at(box, "Emporter", confirm.bind(artifact))
	button_at(page, "Retour aux profils", show_classes)

func confirm(artifact: Dictionary) -> void:
	run = Rules.start(run_seed, hero, artifact)
	var warrior: bool = hero.id == "warrior"
	var hint := "Le Guetteur t’attend." if warrior else "Pour ce premier duel, seul le guerrier peut combattre."
	var row := header("Au seuil du premier monde", hint)
	var box := panel(row, hero.name)
	box.add_theme_constant_override("separation", 6)
	label_at(box, options.races[hero.race_id].name, 18, MUTED)
	passive_at(box, Passives.for_hero(hero))
	box.add_child(HSeparator.new())
	label_at(box, artifact.name, 20, GOLD)
	label_at(box, "%d PV maximum" % run.max_hp, 20, PALE)
	label_at(box, "%d cartes au premier tour" % run.first_hand, 18, PALE)
	label_at(box, "Dialogue   +%d" % run.dialogue_bonus, 18, PALE)
	if warrior:
		if store and store.locked:
			label_at(box, "Profil indisponible", 18, MUTED)
		elif book.active.is_empty():
			button_at(box, "Entrer en combat", enter_combat)
		else:
			label_at(box, "Un duel est déjà en pause.", 18, GOLD)
	button_at(box, "Changer d’objet", show_artifacts.bind(hero))
	var actions := centered_row()
	button_at(actions, "Retour aux profils", show_classes)
	button_at(actions, "Nouvelle partie", new_seed)

func enter_combat() -> void:
	var fight := Combat.new(run, run.seed, {}, scenario)
	if not book.begin(run, fight):
		return
	combat = fight
	save_progress()

func resume_combat() -> void:
	var session := book.resume(scenario)
	run = session.run
	run_seed = run.seed
	hero = run.hero
	combat = session.combat
	show_combat()

func save_progress() -> void:
	if store != null and not store.save(book):
		header("Sauvegarde interrompue", store.notice)
		button_at(page, "Réessayer", save_progress)
	elif combat == null:
		show_classes()
	else:
		show_combat()

func confirm_abandon() -> void:
	header("Abandonner ce duel ?", "Cette incarnation sera comptée comme un abandon.")
	button_at(page, "Continuer le duel", show_combat)
	button_at(page, "Confirmer l’abandon", abandon)

func abandon() -> void:
	if book.abandon():
		combat = null
		save_progress()

func health_at(row: Control, title: String, current: int, maximum: int, tint: Color, states: Dictionary) -> void:
	var box := VBoxContainer.new()
	box.custom_minimum_size.x = 340
	row.add_child(box)
	label_at(box, "%s    ·    %d / %d PV" % [title, current, maximum], 17, PALE)
	box.add_theme_constant_override("separation", 1)
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.custom_minimum_size.y = 10
	bar.max_value = maximum
	bar.value = current
	for part in ["background", "fill"]:
		var style := StyleBoxFlat.new()
		style.bg_color = tint if part == "fill" else Color("314550")
		style.set_corner_radius_all(6)
		bar.add_theme_stylebox_override(part, style)
	box.add_child(bar)
	if states.is_empty():
		return
	var badges := HBoxContainer.new()
	badges.alignment = BoxContainer.ALIGNMENT_CENTER
	badges.add_theme_constant_override("separation", 8)
	box.add_child(badges)
	for id in states:
		var definition: Dictionary = Combat.Statuses.catalog()[id]
		var positive: bool = definition.kind == "positive"
		var title_text: String = definition.name if states.size() <= 2 else definition.short
		var unit := "ch" if definition.stack == "add" else "t"
		var text := "%s %s %d %s" % ["+" if positive else "−", title_text, states[id].value, unit]
		var badge := label_at(badges, text, 15, Color("84dfd0") if positive else Color("ffb29a"))
		badge.mouse_filter = Control.MOUSE_FILTER_STOP
		badge.tooltip_text = "%s · %s · %d %s\n%s" % [definition.name, "positif" if positive else "négatif",
			states[id].value, "charge(s)" if unit == "ch" else "tour(s)", definition.description]

func show_exhausted() -> void:
	var dialog := AcceptDialog.new()
	dialog.title = "Cartes épuisées"
	var lines := PackedStringArray()
	for id in combat.exhausted:
		lines.append("N° %d   ·   %s" % [id, combat.model_for(id).name])
	dialog.dialog_text = "\n".join(lines) if not lines.is_empty() else "Aucune carte épuisée."
	dialog.exclusive = true
	add_child(dialog)
	dialog.visibility_changed.connect(func():
		if not dialog.visible:
			dialog.queue_free())
	dialog.popup_centered(Vector2i(360, 160))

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

func show_combat() -> void:
	if not stage.visible:
		stage.sync(combat, hero.get("race_id", ""), hero.get("id", ""))
	clear_page()
	var frame := Control.new()
	frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_child(frame)
	var top := duel_band(frame, 0, 48, Color("0b1420fa"))
	top.position.x = 20 - page.position.x
	top.size.x = 1240
	var gauges := duel_band(frame, 48, 63, Color("0b1420df"))
	var bottom := duel_band(frame, 437, 283, Color("0b1420e6"))
	bottom.add_theme_constant_override("separation", 4)
	var active := combat.outcome == Combat.Outcome.ACTIVE
	var title := "Duel   ·   Tour %d" % combat.turn
	var hint := "%s   ·   Le blocage expire au début de ton prochain tour." % run.artifact.name
	var definition: Dictionary = Passives.catalog().get(combat.passive_id, {})
	if not definition.is_empty():
		hint = "%s    ·    %s    ·    %s" % [run.artifact.name, definition.name, Passives.status(definition)]
	if not active:
		title = "Victoire" if combat.outcome == Combat.Outcome.VICTORY else "Défaite"
		hint = "Duel terminé au tour %d." % combat.turn
	if book.test_mode:
		hint = "Revanche de test · Statistiques permanentes inchangées."
	elif store and not store.notice.is_empty():
		hint = store.notice
	var crits := combat.resolved_hits.filter(func(hit): return hit.critical)
	if not crits.is_empty():
		var amounts := crits.map(func(hit): return str(hit.amount))
		hint += "   ·   Critique ! %s dégâts" % " + ".join(amounts)
	if active and not combat.effects.pacts.is_empty() and combat.effects.effect == "debuff_damage":
		hint += "   ·   +%d actif" % combat.effects.amount if Combat.Statuses.negative(combat.enemy_statuses) else "   ·   Cible sans malus"
	var headline := centered_row(top)
	var compact_banner := banner_text().replace("     /     ", " · ").replace("V E I L L E", "VEILLE")
	label_at(headline, compact_banner, 13, GOLD)
	label_at(headline, title, 18, PALE)
	label_at(headline, hint.replace("    ·    ", " · "), 14, MUTED)
	var row := centered_row(gauges)
	var race_name: String = options.races.get(hero.race_id, {}).get("name", "Race inconnue")
	health_at(row, hero.name + " · " + race_name, combat.hp, run.max_hp, Color("73cebb"), combat.player_statuses)
	var middle := VBoxContainer.new()
	middle.custom_minimum_size.x = 300
	row.add_child(middle)
	label_at(middle, "Ton blocage   %d" % combat.block, 18, PALE)
	if active:
		if not combat.enemy_survives_start():
			label_at(middle, "Poison mortel · aucune attaque", 17, GOLD)
		else:
			label_at(middle, "Attaque prévue : %d   ·   Perte : %d PV" % [combat.intention(), combat.incoming_damage()], 17, GOLD)
	var enemy := Combat.Data.WATCHER
	health_at(row, enemy.name, combat.enemy_hp, enemy.max_hp, Color("e59577"), combat.enemy_statuses)
	if active:
		if not combat.effects.pacts.is_empty():
			show_pacts(top)
		elif not definition.is_empty():
			var description := Passives.description(definition)
			if combat.effects.effect == "debuff_damage":
				description += "   ·   " + ("Bonus actif" if Combat.Statuses.negative(combat.enemy_statuses) else "Cible sans malus")
			label_at(top, description, 14, PALE)
		var status := centered_row(bottom)
		label_at(status, "Pioche   %d" % combat.draw_pile.size(), 18, MUTED)
		label_at(status, "Énergie   %d / 3" % combat.energy, 22, GOLD)
		label_at(status, "Défausse   %d" % combat.discard.size(), 18, MUTED)
		var pile := Button.new()
		pile.text = "Épuisées · %d" % combat.exhausted.size()
		pile.tooltip_text = "Consulter les cartes retirées pour ce combat"
		pile.pressed.connect(show_exhausted)
		status.add_child(pile)
		var cards := centered_row(bottom)
		cards.add_theme_constant_override("separation", 10)
		for card in combat.hand:
			var button := CardButton.new(combat.preview(card))
			button.pressed.connect(play_card.bind(card))
			cards.add_child(button)
	var actions := centered_row(bottom)
	if active:
		button_at(actions, "Terminer le tour", end_turn)
	button_at(actions, "Rejouer · même graine", replay)
	button_at(actions, "Retour aux profils", show_classes)
	if active and not book.test_mode:
		button_at(actions, "Abandonner", confirm_abandon)

func after_action() -> void:
	if book.record(combat):
		save_progress()
	else:
		show_combat()

func play_card(card: int) -> void:
	var before := combat.block
	if combat.play(card):
		after_action()
		stage.present(combat, before, false)

func end_turn() -> void:
	var before := combat.block
	if combat.end_turn():
		after_action()
		stage.present(combat, before, true)

func replay() -> void:
	book.replay(combat)
	stage.sync(combat, hero.race_id, hero.id)
	show_combat()

func show_statistics() -> void:
	var p := book.profile
	var row := header("Statistiques", "Les revanches de test sont exclues des statistiques et de l’historique.")
	var summary := panel(row, "Bilan permanent")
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
	if book.history.is_empty():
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
			show_entry(list, book.history[i], names)
	button_at(page, "Retour aux profils", show_classes)

func show_entry(list: Control, entry: Dictionary, names: Dictionary) -> void:
	var results := {"active": "En pause", "death": "Mort définitive", "abandoned": "Abandon",
		"duel_win": "Duel gagné", "final_win": "Victoire complète"}
	var result: String = results[entry.result]
	if entry.death_cause == Combat.Data.WATCHER.id:
		result += " · Guetteur"
	elif entry.death_cause == "poison":
		result += " · Poison"
	list.add_child(HSeparator.new())
	label_at(list, "N° %d    ·    %s    ·    %s" % [entry.id, names[entry.class_id], result], 19, GOLD)
	var race := Rules.Races.display_name(options.races, entry.get("race_id", ""))
	label_at(list, "%s    ·    Graine %s    ·    %s" % [race, entry.seed, names[entry.artifact_id]], 16, PALE)
	if entry.has("passive_id"):
		var definition: Dictionary = Passives.catalog()[entry.passive_id]
		label_at(list, "%s    ·    %s" % [definition.name, Passives.status(definition)], 16, GOLD)
		var description := label_at(list, Passives.description(definition), 15, PALE)
		description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var values := PackedStringArray()
	for key in Rules.STAT_KEYS:
		values.append("%s %d" % [Rules.STAT_LABELS[key], entry.stats[key]])
	label_at(list, "   ".join(values), 15, MUTED)
	var m: Dictionary = entry.metrics
	label_at(list, "Dégâts infligés %d   ·   Reçus %d   ·   Record %d   ·   Éliminations %d" % [
		m.damage_dealt, m.damage_taken, m.largest_hit, m.kills], 16, PALE)
	label_at(list, "Cartes jouées %d   ·   Dégâts bloqués %d" % [m.cards_played, m.blocked], 15, MUTED)
