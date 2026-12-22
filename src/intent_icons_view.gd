extends Control

# Sceaux dessinés dans un carré de 28 unités, sans état de jeu.
const INK := Color("2b1e24")
const LIGHT := Color("fff4cd")

var symbol := ""

static func key(intent: String, plan: Dictionary) -> String:
	# Un signe neutre masque aussi la nature d’une transformation inconnue.
	if intent.begins_with("???"): return "unknown"
	if intent.begins_with("Poison mortel"): return "poison"
	if intent in ["Combat terminé", "Action annulée", "Action résolue", "Cibles perdues", "Cible perdue"]:
		return "wait"
	if plan.get("failed", false): return "wait"
	if plan.has("steal_gold"): return "purse"
	if plan.has("damage"): return "attack"
	if plan.has("block"): return "armor"
	if plan.has("heal") or plan.has("remove"): return "heal"
	if plan.has("rage"): return "rage"
	if plan.has("effects"): return "change"
	if plan.has("steal"): return "theft"
	if plan.get("bind", false): return "bind"
	if plan.has("status") or plan.get("guilt", false) or plan.has("oblivion"): return "curse"
	if plan.has("summon"): return "change"
	return "wait"

func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0, size / 28.0)
	match symbol:
		"attack":
			# Lame à deux pans et garde de bronze.
			_shape([4,21, 8,17, 11,20, 7,24], Color("71412a"))
			_shape([9,14, 19,4, 26,2, 24,9, 14,19], Color("bc3a2e"))
			_shape([10,14, 19,5, 24,4, 12,16], Color("ff9162"), false)
			_shape([4,14, 7,12, 16,21, 14,24], Color("e3a234"))
			draw_circle(Vector2(4,24), 3, INK)
			draw_circle(Vector2(4,24), 1.5, Color("e3a234"))
		"armor":
			_shape([3,6, 14,2, 25,6, 24,15, 21,21, 14,26, 7,21, 4,15], Color("3277aa"))
			_shape([14,5, 6,8, 7,15, 9,19, 14,23], Color("73bddd"), false)
			_line([6,8, 14,5, 22,8], LIGHT, 1.4)
			_shape([14,7, 18,14, 14,21, 10,14], Color("f8c964"))
		"heal":
			_shape([10,3, 18,3, 18,10, 25,10, 25,18, 18,18, 18,25, 10,25, 10,18, 3,18, 3,10, 10,10], Color("18815f"))
			_line([5,12, 12,12, 12,5, 16,5], Color("acf2b2"), 1.6)
		"rage":
			_shape([5,10, 9,14, 14,2, 20,10, 21,15, 24,12, 23,20, 19,25, 12,26, 6,23, 3,17], Color("c53623"))
			_shape([9,19, 12,20, 15,11, 19,19, 17,23, 13,24, 10,23], Color("ffce51"), false)
		"purse":
			_shape([9,8, 6,2, 14,4, 21,2, 18,8],Color("a76a35"))
			_shape([9,8, 18,8, 25,17, 24,23, 19,26, 7,26, 2,22, 3,16],Color("ca8134"))
			_line([7,8, 20,8],INK,3.0)
			_line([8,8, 19,8],LIGHT,1.2)
			draw_circle(Vector2(14,18),5,INK)
			draw_circle(Vector2(14,18),3.6,Color("ffca56"))
			_line([13,16, 13,20],LIGHT,1.7)
		"theft":
			_shape([11,1, 20,13, 11,25, 2,13], Color("6f458a"))
			_shape([11,5, 11,20, 5,13], Color("c9a4ee"), false)
			_line([11,14, 25,14, 20,9, 25,14, 20,19], INK, 4)
			_line([11,14, 25,14, 20,9, 25,14, 20,19], LIGHT, 1.5)
		"bind":
			for link in [[11,12, 19,4, 24,9, 16,17, 11,12], [4,19, 12,11, 17,16, 9,24, 4,19]]:
				_line(link, INK, 5)
				_line(link, Color("9b7ac2"), 2)
		"curse", "poison":
			var dye := Color("8956a3") if symbol == "curse" else Color("709b39")
			_shape([3,10, 6,5, 14,2, 22,5, 25,10, 24,17, 19,19, 19,24, 9,24, 9,19, 4,17], dye)
			_line([8,7, 14,5, 18,6], Color("ffddc6"), 1.4)
			_shape([7,11, 13,14, 9,16, 7,15], INK)
			_shape([21,11, 15,14, 19,16, 21,15], INK)
			_line([12,21, 12,24], INK, 1.6)
			_line([16,21, 16,24], INK, 1.6)
		"change":
			_shape([14,1, 18,10, 26,14, 18,18, 14,27, 10,18, 2,14, 10,10], Color("b85c90"))
			_shape([14,8, 17,14, 14,20, 11,14], LIGHT, false)
		"unknown":
			_line([6,10, 9,5, 15,4, 21,6, 22,11, 14,17, 14,19], INK, 4)
			draw_circle(Vector2(14,24), 2.3, INK)
		_:
			draw_circle(Vector2(14,14), 11.5, INK)
			draw_circle(Vector2(14,14), 9.3, Color("749398"))
			_line([14,7, 14,14, 19,17], LIGHT, 2.6)

func _path(coords: Array) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in range(0, coords.size(), 2):
		points.append(Vector2(coords[i], coords[i+1]))
	return points

func _shape(coords: Array, fill: Color, outline := true) -> void:
	var points := _path(coords)
	draw_colored_polygon(points, fill)
	if outline:
		points.append(points[0])
		draw_polyline(points, INK, 1.8, true)

func _line(coords: Array, tint: Color, thickness: float) -> void:
	draw_polyline(_path(coords), tint, thickness, true)
