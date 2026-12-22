extends "res://src/group_view.gd"

# Second dessin sur fond transparent. Copier la pose affichée sans avancer
# d'animation ni appeler le moteur de combat. Le décor et les textes sont exclus.
var targets := []
var hero_class := ""
var source_lineup := []

func sample(view: Node2D, ids: Array) -> void:
	targets = ids
	time = view.time
	age = view.age
	motion = view.motion
	phase = view.phase
	held = view.held
	hit = view.hit
	shield = view.shield
	damage = view.damage
	race = view.race
	actor_id = view.actor_id
	impacts = view.impacts
	if not is_same(source_lineup, view.lineup) or figures.size() != view.figures.size():
		source_lineup = view.lineup
		restore_lineup(view.lineup)
	if "self" in ids:
		var role := "warrior" if not view.active_actor else "mage" if view.show_mage else "rogue"
		if role != hero_class:
			set_hero_class(role)
			hero_class = role
		if active_actor:
			active_actor.show()
			update_actor()
	elif active_actor:
		active_actor.hide()
	for id in figures:
		var original = view.figures.get(id)
		var copy = figures[id]
		copy.visible = id in ids and original != null and original.visible
		if not copy.visible: continue
		copy.transform = original.transform
		copy.modulate = original.modulate
		copy.motion = original.motion
		copy.clip = original.clip
		copy.seconds = original.seconds
		copy.length = original.length
		copy.clock = original.clock
		copy.phase = original.phase
		copy.stance = original.stance
		copy.u = original.u
		copy.goal = original.goal
		copy.queue_redraw()
	queue_redraw()

func _draw() -> void:
	if "self" in targets:
		paint_hero()
	elif not lineup.is_empty() or "watcher" in targets:
		watcher()

func show_watcher(id: String) -> bool:
	return id in targets

# Seuls les objets solides de la lanterne doivent produire un contour.
func glow(_x,_y,_r,_col):
	pass
