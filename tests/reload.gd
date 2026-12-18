extends SceneTree

# Ce processus ne reçoit qu’un identifiant numérique de test.
func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or not args[0].is_valid_int():
		quit(1)
		return
	var store = preload("res://src/profile_store.gd").new("user://tests/reload-" + args[0])
	var book = store.load_profile()
	if store.locked or book.profile.started != 1 or book.active.is_empty():
		quit(1)
		return
	var session: Dictionary = book.resume()
	if session.combat.turn != 2 or session.combat.hp != 54 or book.profile.deaths != 0:
		quit(1)
		return
	print("RELOAD_OK")
	quit(0)
