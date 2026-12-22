extends "res://veille_visuals/impact_figures.gd"
## Posé dans le repère du plateau. Le moteur a déjà résolu chaque action.
signal emitted(kind: String, at: Vector2)
signal shake(offset: Vector2)

const DURATION := {
	"slash":.29, "critical":.35, "shield":.42, "block":.29, "break":.37,
	"heal":.50, "poison":.49, "magic":.36, "debuff":.44, "rage":.46
}
const STRIKES := ["slash", "critical", "magic"]
var reduced := false:
	set(value):
		reduced = value
		if reduced: _move(Vector2.ZERO)
		queue_redraw()

var _bursts: Array[Dictionary] = []
var _offset := Vector2.ZERO

func _ready() -> void:
	if name.is_empty() or str(name).begins_with("@"): name = "CombatImpacts"
	z_index = 1
	set_process(busy())

func busy() -> bool:
	return not _bursts.is_empty()

func clear() -> void:
	_bursts.clear()
	_move(Vector2.ZERO)
	set_process(false)
	queue_redraw()

func _move(value: Vector2) -> void:
	if _offset != value:
		_offset = value
		shake.emit(value)

func burst(kind: String, at: Vector2, facing: float = 1.0) -> void:
	if not DURATION.has(kind): return
	# Rythmer les impacts déjà calculés d’une même salve. Les cibles distinctes
	# réagissent ensemble. Les effets secondaires n’attendent pas la fin du coup.
	var index := 0
	if kind in STRIKES or kind == "block":
		for previous in _bursts:
			if previous.age > 0 or previous.at != at: continue
			if previous.kind == kind or (kind in STRIKES and previous.kind in STRIKES):
				index += 1
	var delay := minf(.24,.072 * index)
	_bursts.append({"kind":kind,"at":at,"sign":signf(facing),"age":-delay,"index":index})
	emitted.emit(kind,at)
	set_process(true)
	queue_redraw()

func _process(delta: float) -> void:
	var offset := Vector2.ZERO
	for i in range(_bursts.size()-1,-1,-1):
		var stamp := _bursts[i]
		stamp.age += delta
		if stamp.age >= DURATION[stamp.kind]:
			_bursts.remove_at(i)
		elif not reduced and stamp.kind == "critical" and stamp.age >= 0 and stamp.age < .14:
			var t: float = stamp.age / .14
			offset = Vector2(3.2*cos(3*TAU*t)*stamp.sign,1.75*sin(2*TAU*t)) * (1.0-t)
	_move(offset)
	set_process(busy())
	queue_redraw()

func _draw() -> void:
	for stamp in _bursts:
		if stamp.age < 0: continue
		var progress: float = stamp.age / DURATION[stamp.kind]
		paint(stamp.kind,stamp.at,stamp.sign,progress,stamp.index,reduced)
	draw_set_transform(Vector2.ZERO)
