extends "res://veille_visuals/battle_view.gd"

# Le repère et la pose sont ceux du combat, pieds en (286, 431).
# Seul le fond change. Les mains et leurs accessoires restent sur les mêmes pivots.
const FOOT := Vector2(286, 431)
const BRONZE := Color("a88256")
const STONE := Color("49525a")

func setup(race_id: String, class_id: String, reduced: bool, ground: Vector2) -> void:
	name = "IncarnationPortrait"
	scale = Vector2.ONE * .78
	position = ground - FOOT * scale
	motion = not reduced
	set_hero_class(class_id)
	sync_state(race_id, 0)
	set_process(motion)

func _draw() -> void:
	_niche()
	paint_hero()

func _arch(width: float, height: float) -> PackedVector2Array:
	var path := PackedVector2Array()
	for side in [-1, 1]:
		var half := PackedVector2Array([Vector2(side * width, 0)])
		for step in 25:
			var t := float(step) / 24
			half.append(Vector2(side * width * (1 - t * t), -height * (.51 + .49 * t)))
		if side == 1:
			half.reverse()
			half.remove_at(0)
		path.append_array(half)
	return path

func _niche() -> void:
	draw_set_transform(FOOT)
	var outer := _arch(163, 310)
	draw_colored_polygon(outer, Color("1b2b38"))
	draw_polyline(outer, BRONZE, 2.0, true)
	draw_polyline(_arch(154, 301), STONE, 1.2, true)
	var inner := _arch(143, 290)
	draw_colored_polygon(inner, Color("283945"))
	draw_polyline(inner, Color("816b4d"), 1.2, true)
	# Réseau du vitrail et clef de voûte.
	var center := Vector2(0, -191)
	for radius in [76, 85]:
		draw_arc(center, radius, 0, TAU, 64, STONE, 1.2, true)
	for i in 8:
		var ray := Vector2.UP.rotated(i * PI / 4)
		draw_line(center, center + ray * 85, STONE, 1.3, true)
	for side in [-1, 1]:
		var offset := Vector2(side * 73, 0)
		draw_set_transform(FOOT + offset)
		draw_polyline(_arch(61, 222), STONE, 1.2, true)
	draw_set_transform(FOOT)
	draw_line(Vector2(-143, -155), Vector2(143, -155), STONE, 1.2, true)
	draw_line(Vector2(0, -300), Vector2(0, -165), STONE, 1.2, true)
	draw_colored_polygon(PackedVector2Array([Vector2(0, -305), Vector2(8, -291),
		Vector2(0, -277), Vector2(-8, -291)]), Color("e8bd7e"))
	var slab := PackedVector2Array([Vector2(-163, -3), Vector2(163, -3),
		Vector2(187, 9), Vector2(-187, 9)])
	draw_colored_polygon(slab, Color("38424a"))
	draw_polyline(slab, BRONZE, 1.1, true)
	draw_rect(Rect2(-187, 9, 374, 12), Color("212b32"))
	draw_rect(Rect2(-187, 9, 374, 12), Color("756247"), false, 1.3)
	oval(FOOT.x, FOOT.y + 2, 114, 7, "#080f18d9")
	_candle(-151, 28)
	_candle(-135, 18)
	_candle(149, 24)

func _candle(x: float, height: float) -> void:
	var top := FOOT + Vector2(x, -height)
	glow(top.x, top.y - 4, 36, "#eea34b")
	box(top.x - 3, top.y, 6, height, "#e2bd87")
	box(top.x - 2, top.y, 2, height, "#fff0bd")
	oval(top.x, top.y - 6, 2.5, 6, "#ffe9a3")
	oval(top.x, top.y - 5, 1.5, 3.8, "#fffce4")
