extends RefCounted

# Historique court, propre à ce combat, hors de tout état de sauvegarde.
# Le cercle et l'éventail ont chacun leur curseur et n'effacent rien à la lecture.
var serial := 0
var generation := 0
var presented := 0
var presented_turn := 1
var _events := []

func reset() -> void:
	_events.clear()
	generation += 1
	presented = serial
	presented_turn = 1

func since(cursor: int) -> Array:
	if cursor >= serial: return []
	var first := maxi(0,_events.size() - (serial - cursor))
	return _events.slice(first,_events.size(),1,true)

func _record(event: Dictionary) -> void:
	serial += 1
	event.serial = serial
	_events.append(event)
	# Ne pas accumuler les tours d'une simulation sans interface.
	if _events.size() > 256:
		_events = _events.slice(-128)

func move(kind: String, card: int, source := "hand") -> void:
	_record({"kind":kind,"card":card,"source":source})

func shuffle(cards: Array) -> void:
	_record({"kind":"shuffle","card":-1,"source":"discard","cards":cards.duplicate()})

func spell(kind: String, entry: Dictionary) -> void:
	_record({"kind":kind,"card":entry.instance_id,"remaining":entry.remaining,
		"target":entry.target,"source":"hand" if kind == "cast" else "ring"})
