extends SceneTree

const Offers = preload("res://tests/unlock_rewards.gd")
const Saves = preload("res://tests/unlock_saves.gd")
const CombatChecks = preload("res://tests/mastery_checks.gd")
const RelicChecks = preload("res://tests/mastery_relic_checks.gd")

func _initialize() -> void:
	var dir := "user://tests/unlocks_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	quit(0 if OS.is_debug_build() and check(dir) else 1)

static func check(dir: String) -> bool:
	assert(dir.begins_with("user://tests/"))
	assert(Offers.check())
	assert(Saves.check(dir))
	assert(CombatChecks.check())
	assert(RelicChecks.check())
	print("OK / Déblocages 3a.5c.2 · trois classes, offres, bilans, sauvegardes, trois légendaires et sept artefacts")
	return true
