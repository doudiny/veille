extends "res://tests/card_motion_visuals.gd"

const Dice = preload("res://tests/dice_checks.gd")
const Q = Dice.Q

# Le lanceur hérité exige la fenêtre, les assertions et --test-profile.
# Le temps d’animation est mesuré en images à 60 Hz, indépendamment du PC.
func key_event(code: Key) -> void:
	for down in [true,false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.pressed = down
		root.push_input(event,true)

func tap(at: Vector2) -> void:
	move(at)
	press(at,true)
	press(at,false)

func overlay(entry: Dictionary, rolling: bool, reduced := false) -> Control:
	var layer := display("DiceOverlay")
	var current: Dictionary = layer.get("current")
	assert(current.card == entry.card and current.target == entry.target and current.rolls == entry.rolls,str(current))
	assert(layer.get("rolling") == rolling and layer.get("reduced") == reduced,str(current," rotation attendue ",rolling))
	assert(layer.get("pair") == (entry.rolls.size() == 2))
	assert(layer.find_children("DieFace_*","Control",true,false).size() == entry.rolls.size())
	return layer

func orientation(index: int) -> Basis:
	var face := display("DieFace_%d" % index)
	var mesh := face.get_node("DieViewport/Icosahedron") as MeshInstance3D
	assert(mesh and mesh.is_visible_in_tree() and mesh.mesh and mesh.mesh.get_surface_count() > 0)
	return mesh.global_transform.basis

func face_check(index: int, roll: Dictionary, paired: bool) -> Rect2:
	var face := display("DieFace_%d" % index)
	var view := face.get_node("DieViewport") as SubViewport
	assert(view and view.render_target_update_mode == SubViewport.UPDATE_DISABLED)
	assert(face.get("natural_face") == roll.natural and face.get("settled"))
	var accent := "gold" if roll.natural == 20 else ("red" if roll.natural == 1 else "")
	assert(face.get("accent") == accent,str(roll," · ",face.get("accent")))
	var value := display("DieValue_%d" % index) as Label
	var chance := display("DieChance_%d" % index) as Label
	var effect := display("DieEffect_%d" % index) as Label
	assert(value.text == str(roll.value) and "Chance" in chance.text and str(roll.natural) in chance.text,chance.text)
	assert(str(absi(roll.adjustment)) in chance.text,chance.text)
	var phrase := "%d dégâts" if roll.attack else "+%d armure"
	assert(phrase % roll.amount in effect.text,effect.text)
	var bounds := control_bounds(face)
	assert(bounds.end.y <= 473 and bounds.position.y >= 85,str(bounds))
	for line in [value,chance,effect]:
		assert(control_bounds(line).end.y <= 473 and line.get_line_count() == line.get_visible_line_count(),line.text)
	assert(not control_bounds(chance).intersects(control_bounds(effect)))
	if paired:
		var item := display("RogueOption_%d" % index) as Button
		assert(item and not item.disabled and control_bounds(item).has_point(bounds.get_center()))
		assert(display("DiceOverlay").is_ancestor_of(item))
	else:
		assert(not visible("RogueOption_0"))
	return bounds

func read_faces(entry: Dictionary, reduced := false) -> void:
	overlay(entry,false,reduced)
	var rects := []
	var poses := []
	for i in entry.rolls.size():
		var area := face_check(i,entry.rolls[i],entry.rolls.size() == 2)
		for other in rects: assert(not other.intersects(area))
		rects.append(area)
		poses.append(orientation(i))
	var center: float = (rects.front().get_center().x+rects.back().get_center().x)*.5
	assert(absf(center-640) < 10.0,str(rects))
	await frames()
	for i in poses.size(): assert(poses[i].is_equal_approx(orientation(i)))

func rotating(entry: Dictionary) -> void:
	overlay(entry,true)
	var poses := []
	for i in entry.rolls.size():
		assert(not display("DieFace_%d" % i).get("settled"))
		poses.append(orientation(i))
	await frames(4)
	for i in poses.size(): assert(not poses[i].is_equal_approx(orientation(i)))

func closed(f: C) -> void:
	assert(not visible("DiceOverlay") and not visible("RogueOption_0") and not visible("RogueOption_1"))
	assert(f.pending_dice().is_empty() and f.dice_log.presented == f.dice_log.serial)

# Chronique du vrai duel pour éprouver Retour aux profils et la reprise
# sur disque. La main est préparée avant le premier rendu, hors progression.
func recorded(f: C, key: String, reduced: bool) -> void:
	fresh(key,reduced,f._seed)
	scene.run = f._start.duplicate(true)
	scene.hero = scene.run.hero
	scene.combat = f
	# Comme Multi.save, partir de compteurs à zéro. La redirection a déjà
	# deux cartes jouées et une victime, à porter aussi au total du profil.
	var prepared := Checks.state(f)
	f.restart()
	assert(scene.book.begin(scene.run,f))
	f.restore(prepared[0],prepared[1])
	assert(Checks.state(f) == prepared and scene.book.record(f) and scene.store.save(scene.book))
	same_on_disk(scene.book.document().duplicate(true))
	scene.stage.sync(f,scene.hero.race_id,scene.hero.id)
	scene.show_combat()
	await layout()
	closed(f)
	assert(not scene.store.locked and scene.stage.impacts.reduced == reduced)

func pickup(pending: Dictionary, reduced: bool) -> C:
	var saved: Dictionary = scene.book.document().duplicate(true)
	var before := Checks.state(scene.combat)
	same_on_disk(saved)
	assert(point(button("Retour aux profils"),true))
	await frames(4)
	assert(scene.combat == null and not visible("DiceOverlay"))
	scene.book = scene.store.load_profile()
	assert(not scene.store.locked and point(button("Reprendre le duel"),true))
	await frames()
	var f: C = scene.combat
	assert(Checks.state(f) == before and f.dice_log.since(0).is_empty())
	if pending.is_empty():
		closed(f)
	else:
		assert(f.pending_dice() == pending)
		overlay(pending,false,reduced)
	await frames()
	same_on_disk(saved)
	return f
