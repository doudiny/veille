extends "res://veille_visuals/battle_view.gd"

# Même découpe, même mouvement de lanterne que dans le duel.
# Seul le trajet de la lumière est raccourci pour le cadre du portrait.
func _draw() -> void:
	draw_set_transform(Vector2(-966,-434))
	watcher()

func _project(x: float) -> float:
	return x + 485.0 * smoothstep(.28,.52,age)

func glow(x,y,r,col):
	super.glow(_project(x) if r == 37 else x,y,r,col)

func dot(x,y,r,col):
	super.dot(_project(x) if r == 6 else x,y,r,col)
