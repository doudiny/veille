extends RefCounted

# Les repères sont dessinés sur la gravure, dans ses coordonnées d'origine.
# La phase dépend seulement du temps de la vue et de la position de la source.
const WARM := Color("ffbb50")
const IVORY := Color("fff2bf")
const COOL := Color("aecde8")

static func paint(c: CanvasItem, place: String, t: float, pool: Callable, art: Transform2D) -> void:
	match place:
		"cemetery":
			pool.call(c, art * Vector2(423, 158), Vector2(265, 208), Color(IVORY, 0.105 + 0.036 * sin(t * 0.45)))
		"cloister":
			for x in [182, 1169, 1535]:
				var p := art * Vector2(x, 349)
				_lamp(c, pool, p, t, 84.0)
				var glint := 0.18 + sin(t * 4.3 + x) * 0.04
				pool.call(c, Vector2(p.x, 449), Vector2(27, 38), Color(WARM, glint))
		"archive":
			_window(c, pool, art * Vector2(420, 160), t)
		"nave":
			_window(c, pool, art * Vector2(155, 95), t)
		"chapel":
			# Lueurs diffuses sur les côtés, sans ajouter de cierge parmi les cibles.
			for p in [Vector2(57, 445), Vector2(245, 450), Vector2(399, 499),
					Vector2(1404, 484), Vector2(1619, 488)]:
				_lamp(c, pool, art * p, t, 69.0)
		"belfry":
			var light := 0.1 + 0.09 * sin(t * 0.83) + 0.05 * cos(t * 2.2)
			pool.call(c, art * Vector2(995, 110), Vector2(465, 306), Color(COOL, maxf(0.0, light)))
			_chain(c, art * Vector2(1418, 0), t)
		"confessional":
			_lamp(c, pool, art * Vector2(853, 172), t, 107.0)
		"altar":
			for p in [Vector2(633, 436), Vector2(660, 431), Vector2(686, 437)]:
				_lamp(c, pool, art * p, t, 42.0)
		"flooded":
			pool.call(c, art * Vector2(1160, 114), Vector2(166, 154), Color(IVORY, 0.15 + 0.04 * sin(t)))
			_rope(c, art * Vector2(701, 21), t)

static func _lamp(c: CanvasItem, pool: Callable, pos: Vector2, t: float, radius: float) -> void:
	var a := 0.25 + sin(5.3 * t + pos.x) * 0.055 + sin(8.75 * t + pos.y + pos.x) * 0.029
	pool.call(c, pos, Vector2(radius, radius), Color(WARM, a))
	pool.call(c, pos, Vector2(radius * 0.35, radius * 0.52), Color(IVORY, a * 0.6))

static func _window(c: CanvasItem, pool: Callable, p: Vector2, t: float) -> void:
	pool.call(c, p, Vector2(220, 269), Color(IVORY, 0.09 + 0.035 * sin(t * 0.7)))
	for i in 18:
		var phase := fmod(t * 0.052 + 0.618 * i, 1.0)
		var point := p + Vector2(22.0 * i + 9.0 * sin(t + i), 10.5 * i + phase * 74)
		c.draw_circle(point, 1.25, Color(IVORY, 0.55 * sin(phase * PI)), true, -1.0, true)

static func _chain(c: CanvasItem, anchor: Vector2, t: float) -> void:
	# Le dernier anneau pèse sur le brin. Chaque maillon pivote sur le précédent.
	var angle := 0.049 * sin(1.86 * t) + 0.012 * sin(3.17 * t)
	var point := anchor
	for i in 17:
		var dir := Vector2.DOWN.rotated(angle + 0.005 * sin(t * 2.1 - i * 0.23))
		var span := 12.0 if i % 2 else 15.0
		var end := point + dir * span
		if i % 2 == 0:
			var side := dir.orthogonal() * 4.3
			var ring := PackedVector2Array([point - dir * 2, point + side + dir, end + side,
				end + dir * 3, end - side, point - side + dir, point - dir * 2])
			c.draw_polyline(ring, Color("081022"), 4.5, true)
			c.draw_line(point + side + dir, end + side, Color("656276"), 1.4, true)
		else:
			c.draw_line(point - dir * 3, end + dir * 2, Color("101629"), 5.0, true)
		point = end
	c.draw_arc(point + Vector2(0, 10), 11, 0, TAU, 24, Color("11162a"), 5.0, true)

static func _rope(c: CanvasItem, anchor: Vector2, t: float) -> void:
	# Une extrémité rompue se balance sous la poutre du beffroi noyé.
	var path := PackedVector2Array()
	for i in 18:
		var s := i / 17.0
		var x := s * (9.0 * sin(1.48 * t - 0.65 * s) + 2.0 * sin(3.12 * t - 3.0 * s))
		path.append(anchor + Vector2(x, s * 137.0))
	c.draw_polyline(path, Color("0a1520"), 6.0, true)
	c.draw_polyline(path, Color("706555"), 2.4, true)
	for i in range(1, path.size()):
		var p := path[i]
		c.draw_line(p + Vector2(-1, 1), p + Vector2(1, -1), Color("b09a75"), 1.1, true)
	for i in [-1, 0, 1]:
		var tip := Vector2(4 * i + 3 * sin(2.1 * t + i), 16 - 6 * absf(i))
		c.draw_line(path[-1], path[-1] + tip, Color("272729"), 1.6, true)
