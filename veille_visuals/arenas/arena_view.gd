extends RefCounted

# Une seule texture en mémoire pour la salle visitée. Les duels sans lieu
# gardent le quai historique. Le décor ne reçoit aucune saisie.
const Motion = preload("res://veille_visuals/arenas/arena_motion.gd")
const FRAME := Rect2(-14, -14, 1308, 748)
# Dernière ligne du décor avant le dallage dans les planches de 1672 × 941.
const FLOOR = {
	"cemetery":566, "cloister":610, "nave":565,
	"archive":582, "chapel":543, "belfry":561,
	"flooded":540, "confessional":539, "altar":579
}
const EDGE := 414.0
var id := ""
var elite := false
var texture: Texture2D
var atmosphere := Motion.new()

func select(place: String, danger: bool) -> void:
	elite = danger
	if id == place:
		return
	id = place
	var path := "res://veille_visuals/arenas/%s.png" % id
	texture = load(path) if not id.is_empty() and ResourceLoader.exists(path) else null

func paint(canvas: CanvasItem, t: float, eye: Vector2) -> void:
	# Cadrer l'architecture à son échelle originale, en gardant la même
	# profondeur de sol disponible pour les pieds, les ombres et la main.
	var size := texture.get_size()
	var floor_y: float = FLOOR[id] * size.y / 941.0
	var width := maxf(FRAME.size.x, (EDGE - FRAME.position.y) * size.x / floor_y)
	var scale_factor := width / size.x
	var origin := Vector2(640 - width * 0.5 - eye.x * 2.5, EDGE - floor_y * scale_factor)
	var wall := Rect2(origin, Vector2(width, EDGE - origin.y))
	var slab := Rect2(origin.x, EDGE, width, FRAME.end.y - EDGE)
	canvas.draw_texture_rect_region(texture, wall, Rect2(0, 0, size.x, floor_y))
	canvas.draw_texture_rect_region(texture, slab, Rect2(0, floor_y, size.x, size.y - floor_y))
	atmosphere.paint(canvas, id, elite, t, eye, origin, width / 1672.0)
