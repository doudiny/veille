extends Control

const Rules = preload("res://src/departure.gd")
const Combat = preload("res://src/combat.gd")
const CardButton = preload("res://src/card_button.gd")
const GOLD = Color("e7bd80")
const PALE = Color("e6f3ee")
const MUTED = Color("a0bfbe")
var combat: Combat
var run_seed := 1
var options: Dictionary
var hero: Dictionary
var run: Dictionary
var page := VBoxContainer.new()

func _ready() -> void:
	add_child(page)
	page.position = Vector2(80, 45)
	page.size = Vector2(1120, 630)
	page.add_theme_constant_override("separation", 14)
	show_classes()

func _draw() -> void:
	draw_rect(Rect2(0,0,1280,720), Color("0b1420"))
	draw_circle(Vector2(640, 470), 430, Color("101f2c"))
	draw_circle(Vector2(640, 470), 392, Color("142934"))
	var stars := RandomNumberGenerator.new()
	stars.seed = 131
	for i in 135:
		draw_circle(Vector2(stars.randf_range(0,1280), stars.randf_range(0,720)), stars.randf_range(0.4,1.6), Color("819896"))

func label_at(parent: Control, value: String, font_size: int, tint: Color) -> void:
	var item := Label.new()
	item.text = value
	item.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	item.add_theme_font_size_override("font_size", font_size)
	item.add_theme_color_override("font_color", tint)
	parent.add_child(item)

func button_at(parent: Control, caption: String, action: Callable) -> void:
	var item := Button.new()
	item.text = caption
	item.custom_minimum_size = Vector2(230,46)
	item.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	item.pressed.connect(action)
	parent.add_child(item)

func header(title: String, hint: String) -> HBoxContainer:
	for child in page.get_children():
		page.remove_child(child)
		child.queue_free()
	label_at(page, "V E I L L E     /     GRAINE   %06d" % run_seed, 16, GOLD)
	label_at(page, title, 36, PALE)
	label_at(page, hint, 18, MUTED)
	return centered_row()

func centered_row() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 22)
	page.add_child(row)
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

func show_classes() -> void:
	combat = null
	run = {}
	hero = {}
	options = Rules.generate(run_seed)
	var row := header("Qui portera la lumière ?", "Choisis un profil pour découvrir les trois artefacts.")
	for candidate in options.classes:
		var box := panel(row, candidate.name)
		label_at(box, candidate.style, 15, MUTED)
		box.add_child(HSeparator.new())
		box.add_theme_constant_override("separation", 6)
		for key in Rules.STAT_KEYS:
			label_at(box, "%s    %d" % [Rules.STAT_LABELS[key], candidate.stats[key]], 18, GOLD if key == candidate.stat else PALE)
		label_at(box, "Total    %d" % Rules.total(candidate.stats), 16, MUTED)
		box.add_child(HSeparator.new())
		label_at(box, "%s  ·  %d dégâts" % [candidate.card, Rules.damage(candidate)], 16, PALE)
		button_at(box, "Choisir", show_artifacts.bind(candidate))
	button_at(page, "Nouvelle graine", new_seed)

func new_seed() -> void:
	run_seed += 1
	show_classes()

func show_artifacts(candidate: Dictionary) -> void:
	hero = candidate
	var row := header("Quel objet emporteras-tu ?", hero.name + "   /   Un seul artefact pour cette traversée.")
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
	label_at(box, artifact.name, 20, GOLD)
	label_at(box, "%d PV maximum" % run.max_hp, 20, PALE)
	label_at(box, "%d cartes au premier tour" % run.first_hand, 18, PALE)
	label_at(box, "Dialogue   +%d" % run.dialogue_bonus, 18, PALE)
	if warrior:
		button_at(box, "Entrer en combat", enter_combat)
	button_at(box, "Changer d’objet", show_artifacts.bind(hero))
	var actions := centered_row()
	button_at(actions, "Retour aux profils", show_classes)
	button_at(actions, "Nouvelle partie", new_seed)

func enter_combat() -> void:
	combat = Combat.new(run, run.seed)
	show_combat()

func health_at(row: Control, title: String, current: int, maximum: int, tint: Color) -> void:
	var box := VBoxContainer.new()
	box.custom_minimum_size.x = 340
	row.add_child(box)
	label_at(box, "%s    ·    %d / %d PV" % [title, current, maximum], 21, PALE)
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.custom_minimum_size.y = 13
	bar.max_value = maximum
	bar.value = current
	for part in ["background", "fill"]:
		var style := StyleBoxFlat.new()
		style.bg_color = tint if part == "fill" else Color("314550")
		style.set_corner_radius_all(6)
		bar.add_theme_stylebox_override(part, style)
	box.add_child(bar)

func show_combat() -> void:
	var active := combat.outcome == Combat.Outcome.ACTIVE
	var title := "Duel   ·   Tour %d" % combat.turn
	var hint := "%s   ·   Le blocage expire au début de ton prochain tour." % run.artifact.name
	if not active:
		title = "Victoire" if combat.outcome == Combat.Outcome.VICTORY else "Défaite"
		hint = "Duel terminé au tour %d." % combat.turn
	var row := header(title, hint)
	health_at(row, hero.name, combat.hp, run.max_hp, Color("73cebb"))
	var middle := VBoxContainer.new()
	middle.custom_minimum_size.x = 300
	row.add_child(middle)
	label_at(middle, "Ton blocage   %d" % combat.block, 18, PALE)
	if active:
		label_at(middle, "Attaque prévue : %d   ·   Perte : %d PV" % [combat.intention(), combat.incoming_damage()], 17, GOLD)
	var enemy := Combat.Data.WATCHER
	health_at(row, enemy.name, combat.enemy_hp, enemy.max_hp, Color("e59577"))
	if active:
		var status := centered_row()
		label_at(status, "Pioche   %d" % combat.draw_pile.size(), 18, MUTED)
		label_at(status, "Énergie   %d / 3" % combat.energy, 22, GOLD)
		label_at(status, "Défausse   %d" % combat.discard.size(), 18, MUTED)
		var cards := centered_row()
		cards.add_theme_constant_override("separation", 10)
		for card in combat.hand:
			var button := CardButton.new(combat.preview(card))
			button.pressed.connect(play_card.bind(card))
			cards.add_child(button)
		button_at(page, "Terminer le tour", end_turn)
	var actions := centered_row()
	button_at(actions, "Rejouer · même graine", replay)
	button_at(actions, "Retour aux profils", show_classes)

func play_card(card: int) -> void:
	if combat.play(card):
		show_combat()

func end_turn() -> void:
	if combat.end_turn():
		show_combat()

func replay() -> void:
	combat.restart()
	show_combat()
