extends Control

const Rules = preload("res://src/departure.gd")
const GOLD = Color("e7bd80")
const PALE = Color("e6f3ee")
const MUTED = Color("a0bfbe")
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
	run = {}
	hero = {}
	options = Rules.generate(run_seed)
	var row := header("Qui portera la lumière ?", "Choisis un profil pour découvrir les trois artefacts.")
	for candidate in options.classes:
		var box := panel(row, candidate.name)
		label_at(box, candidate.style, 15, MUTED)
		box.add_child(HSeparator.new())
		for i in 5:
			label_at(box, "%s    %d" % [Rules.STATS[i],candidate.stats[i]], 18, GOLD if i == candidate.stat else PALE)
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
	var row := header("Au seuil du premier monde", "Fin du prototype de sélection. Le premier combat est la prochaine étape.")
	var box := panel(row, hero.name)
	label_at(box, artifact.name, 20, GOLD)
	label_at(box, "%d PV maximum" % run.max_hp, 20, PALE)
	label_at(box, "%d cartes au premier tour" % run.first_hand, 18, PALE)
	label_at(box, "Dialogue   +%d" % run.dialogue_bonus, 18, PALE)
	button_at(box, "Changer d’objet", show_artifacts.bind(hero))
	button_at(page, "Nouvelle partie", new_seed)
