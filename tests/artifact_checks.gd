extends SceneTree

const Offers = preload("res://tests/artifact_rewards.gd")
const Saves = preload("res://tests/artifact_saves.gd")

func _initialize() -> void:
	var dir := "user://tests/artifacts_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	quit(0 if OS.is_debug_build() and check(dir) else 1)

static func check(dir: String) -> bool:
	assert(dir.begins_with("user://tests/"))
	assert(Offers.check())
	assert(Saves.check(dir))
	print("OK / Artefacts 3a.6a · 25 modèles, départs, élites, événements, finales, effets, reprises et revanches")
	return true
