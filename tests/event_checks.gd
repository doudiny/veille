extends SceneTree

# Même suite lancée seule ou depuis tests/check.gd, sur un profil jetable.
const Encounters = preload("res://tests/event_combat_checks.gd")
const Routes = preload("res://tests/event_world_checks.gd")

func _initialize() -> void:
	var directory := "user://tests/events_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	quit(0 if OS.is_debug_build() and check(directory) else 1)

static func check(directory: String) -> bool:
	assert(Encounters.check(directory.path_join("combats")))
	assert(Routes.check(directory.path_join("voyages")))
	print("OK / Rencontres 3a.3 · trois adversaires, jets, choix, gains uniques et reprises")
	return true
