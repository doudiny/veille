extends RefCounted
## Trois plans indépendants, en coordonnées de bell.png.
const SOURCE := Vector2(1086,1448)
const SIZE := Vector2(276,368)
const HINGE := Vector2(540,475)
const BALL := Vector2(540,1350)
const RATE := 1.1
const DELAY := 0.92
const SWING := 0.065
const MAGNIFICATION := 1.27

# L’ouverture arrière contourne la zone du battant d’origine.
const BACK := [
    Vector2(0,1134), Vector2(447,1134), Vector2(447,1360),
    Vector2(601,1360), Vector2(601,1134), Vector2(1086,1134),
    Vector2(1086,1369), Vector2(0,1369)
]
# La lèvre avant suit la courbe de l’ouverture et occulte la tige.
const FRONT := [
    Vector2(0,0), Vector2(1086,0), Vector2(1086,1260),
    Vector2(1000,1206), Vector2(890,1175), Vector2(800,1163),
    Vector2(710,1156), Vector2(625,1153),
    # La fêlure laisse voir le battant jusqu’à la zone hors de sa course.
    Vector2(612,1152), Vector2(628,1102), Vector2(663,1076),
    Vector2(659,1045), Vector2(616,1045), Vector2(591,1068),
    Vector2(584,1084), Vector2(591,1117), Vector2(572,1151),
    Vector2(550,1150),
    Vector2(460,1148), Vector2(370,1153), Vector2(280,1161),
    Vector2(190,1176), Vector2(100,1200), Vector2(0,1258)
]
const HEAD := [
    Vector2(507,1210), Vector2(545,1210), Vector2(545,1227),
    Vector2(558,1234), Vector2(570,1244), Vector2(583,1260),
    Vector2(591,1280), Vector2(593,1298), Vector2(591,1311),
    Vector2(582,1330), Vector2(568,1345), Vector2(549,1355),
    Vector2(533,1358), Vector2(514,1358), Vector2(492,1352),
    Vector2(475,1339), Vector2(461,1319), Vector2(457,1299),
    Vector2(459,1279), Vector2(467,1260), Vector2(479,1246),
    Vector2(494,1234), Vector2(506,1227)
]
var back := PackedVector2Array(BACK)
var front := PackedVector2Array(FRONT)
var head := PackedVector2Array()
var back_uv := PackedVector2Array()
var front_uv := PackedVector2Array()
var head_uv := PackedVector2Array()

func _init():
    for p in BACK:
        back_uv.append(p / SOURCE)
    for p in FRONT:
        front_uv.append(p / SOURCE)
    for p in HEAD:
        head_uv.append(p / SOURCE)
        head.append(BALL + (p - Vector2(525,1293)) * MAGNIFICATION)

func joint_at(seconds: float, moving: bool) -> Transform2D:
    var angle := SWING * sin((seconds - DELAY) * RATE) if moving else 0.0
    return Transform2D(angle,HINGE).translated_local(-HINGE)

func paint(canvas: CanvasItem, texture: Texture2D, origin: Vector2, seconds: float, moving: bool):
    var angle := 0.011 * sin(seconds * RATE) if moving else 0.0
    var bell := Transform2D(angle,origin) * Transform2D(0.0,SIZE/SOURCE,0.0,-SIZE*Vector2(.5,.16))
    canvas.draw_set_transform_matrix(bell)
    canvas.draw_colored_polygon(back,Color.WHITE,back_uv,texture)
    canvas.draw_rect(Rect2(446,1133,156,228),Color("#19232a"))
    canvas.draw_rect(Rect2(570,1043,96,113),Color("#19232a"))
    # La tranche claire de la fêlure appartient uniquement à la face avant.
    canvas.draw_rect(Rect2(565,1133,65,115),Color("#19232a"))
    canvas.draw_set_transform_matrix(bell * joint_at(seconds,moving))
    canvas.draw_rect(Rect2(HINGE-Vector2(23,0),Vector2(46,BALL.y-HINGE.y-55)),Color("#34434a"))
    canvas.draw_colored_polygon(head,Color.WHITE,head_uv,texture)
    canvas.draw_set_transform_matrix(bell)
    canvas.draw_colored_polygon(front,Color.WHITE,front_uv,texture)
    canvas.draw_set_transform_matrix(Transform2D.IDENTITY)
