extends RefCounted

# Tous les mouvements sont des fonctions du temps local. Les effets réduits
# redonnent la même image à chaque appel, quel que soit le curseur.
const Lights = preload("res://veille_visuals/arenas/arena_light.gd")
const SCREEN := Rect2(-14, -14, 1308, 748)
var haze := GradientTexture2D.new()
var shade := GradientTexture2D.new()

func _init() -> void:
	haze.width = 192
	haze.height = 192
	haze.fill = GradientTexture2D.FILL_RADIAL
	haze.fill_from = Vector2(0.5, 0.5)
	haze.fill_to = Vector2(1, 0.5)
	haze.gradient = Gradient.new()
	haze.gradient.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0)])
	haze.gradient.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CUBIC
	shade.width = 8
	shade.height = 256
	shade.fill_to = Vector2.DOWN
	shade.gradient = Gradient.new()
	shade.gradient.offsets = PackedFloat32Array([0.0, 0.25, 0.57, 0.65, 1.0])
	shade.gradient.colors = PackedColorArray([Color("060d2166"), Color("080e1c0d"),
		Color("080e1c00"), Color("080e1c1a"), Color("060b15bd")])

func paint(c: CanvasItem, place: String, elite: bool, t: float, eye: Vector2, origin: Vector2, unit: float) -> void:
	var art := Transform2D(0.0, Vector2.ONE * unit, 0.0, origin)
	Lights.paint(c, place, t, _pool, art)
	match place:
		"cemetery", "flooded":
			_mist(c, t, eye, Color("acdada"))
			if place == "flooded":
				_water(c, t)
		"cloister", "confessional":
			_rain(c, t, art, place == "cloister")
		"belfry":
			_mist(c, t, eye, Color("a7c2e0"), 127.0)
		"nave", "archive", "altar", "chapel":
			_motes(c, t, 31, Color("f4ddab"))
	if elite:
		c.draw_rect(SCREEN, Color("21102239"))
		for x in [0.0, 1280.0]:
			_pool(c, Vector2(x, 319), Vector2(408, 332), Color(Color("cf422a"), 0.19 + 0.03 * sin(t * 1.7)))
		_motes(c, t, 44, Color("ff9550"), true)
	c.draw_texture_rect(shade, SCREEN, false)

func _pool(c: CanvasItem, at: Vector2, radius: Vector2, tint: Color) -> void:
	c.draw_texture_rect(haze, Rect2(at - radius, radius * 2.0), false, tint)

func _mist(c: CanvasItem, t: float, eye: Vector2, tint: Color, level := 388.0) -> void:
	for i in 11:
		var z := float(i % 3)
		var x := 126.0 * i + sin(2.7 * i + t * (0.087 + z * 0.025)) * 74.0
		var y := level + 15.0 * sin(i * 1.2 + t * 0.28) - z * 9.0
		var size := Vector2(275 - z * 38, 18 + 11 * z)
		_pool(c, Vector2(x, y) - eye * (4 + 2 * z), size, Color(tint, 0.12))

func _rain(c: CanvasItem, t: float, art: Transform2D, cloister: bool) -> void:
	# Ne laisser passer la pluie qu'entre les piliers et derrière les lanternes.
	for i in 122:
		var z := i % 3
		var y := fmod(139.0 * i + t * (328 + z * 69), 470.0) + 52.0
		var x := fposmod(i * 377.0 - y * 0.19, 1672.0)
		var inside := false
		if cloister:
			inside = (x > 133 and x < 454 and (absf(x - 182) > 35 or y < 241)) or (x > 637 and x < 1034) or (x > 1235 and x < 1500)
		else:
			inside = (x > 89 and x < 222) or (x > 1152 and x < 1312) or (x > 1380 and x < 1547)
		if not inside:
			continue
		var density := smoothstep(141.0, 257.0, y) * (1.0 - smoothstep(342.0, 468.0, y))
		if density > 0.0:
			var p := art * Vector2(x, y)
			c.draw_line(p, p + Vector2(-0.19, 1.0) * (6 + z * 3), Color(Color("d5f0ef"), density * 0.23), 0.85, true)

func _water(c: CanvasItem, t: float) -> void:
	for i in 24:
		var a := i * 2.39 + t * (0.69 + 0.13 * (i % 3))
		var p := Vector2(i * 53.0 + sin(a) * 9.0, 381.0 + 5.4 * (i % 6))
		c.draw_line(p, p + Vector2(17.0 + 12.0 * cos(a), 0), Color(Color("b9dfdf"), 0.11 + 0.08 * sin(a)), 1.2, true)

func _motes(c: CanvasItem, t: float, count: int, tint: Color, embers := false) -> void:
	for i in count:
		var phase := TAU * fmod(i * 0.618 + t * (0.038 + 0.009 * (i % 4)), 1.0)
		var light := sin(phase * 0.5)
		var x := fmod(147.0 * i + 32, 1280.0) + sin(phase + i) * 17
		var y := 405 - phase / TAU * 345 if embers else 72 + phase / TAU * 340
		var center := Vector2(x, y)
		var size := 0.7 + (i % 4) * 0.26
		c.draw_circle(center, size, Color(tint, light * (0.64 if embers else 0.38)), true, -1.0, true)
		if embers:
			_pool(c, center, Vector2(8, 6), Color(tint, light * 0.18))
