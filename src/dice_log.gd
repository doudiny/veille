extends RefCounted

const Plan = preload("res://src/rogue_plan.gd")

# Un lancement, simple ou double, ne reçoit qu'un numéro. La sauvegarde
# garde déjà le choix engagé et les états des dés, jamais leur présentation.
var serial := 0
var presented := 0
var _events := []

func reset() -> void:
	_events.clear()
	presented = serial

func since(cursor: int) -> Array:
	if cursor >= serial: return []
	var first := maxi(0,_events.size() - (serial - cursor))
	return _events.slice(first,_events.size(),1,true)

# La borne peut masquer tout ou partie du bonus de Chance. On conserve
# donc la correction entière et le résultat effectivement retenu par le jeu.
static func roll(natural: int, value: int, luck: int, plan: Dictionary) -> Dictionary:
	return {"natural":natural, "value":value, "adjustment":Plan.die_adjustment(luck),
		"attack":plan.attack, "amount":plan.damage if plan.attack else plan.block}

func single(card: int, target: String, natural: int, luck: int, plan: Dictionary) -> void:
	record({"card":card, "target":target, "rolls":[roll(natural,plan.die,luck,plan)]})

func record(event: Dictionary) -> void:
	if event.is_empty(): return
	serial += 1
	event.serial = serial
	_events.append(event)
	# Les combats sans interface ne consultent pas le journal.
	if _events.size() > 256:
		_events = _events.slice(-128)
