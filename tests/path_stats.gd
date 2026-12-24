extends SceneTree

const Checks = preload("res://tests/path_checks.gd")
const Metrics = Checks.Metrics

func _initialize() -> void:
	if not OS.is_debug_build():
		printerr("Godot avec assertions requis.")
		quit(1)
		return
	quit(0 if compare() else 1)

static func compare() -> bool:
	var old := Metrics.new()
	var current := Metrics.new()
	print("Chemins · graines 1 à 1 000 · 15 déplacements · sorties équiprobables, sacristie fermée, sans survie")
	for n in range(1,1001):
		if not Checks.compare(n,old,current):
			printerr("Échec des contrôles de la graine ",n)
			return false
	assert(old.count == 1000 and current.count == 1000)
	old.report(8)
	current.report(9)
	assert(current.peddler_9 == old.peddler_9 and current.blocked_peddlers.is_empty())
	assert(old.matches_v8(),"Écart avec la référence v8 sur 1 000 graines")
	assert(current.target(),"Objectifs moyens de la v9 non atteints")
	print("OK / Chemins 3a.7b · 1 000 paires v8/v9, contenu, déterminisme, accès et moyennes")
	return true
