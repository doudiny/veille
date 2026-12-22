extends RefCounted

static func check(path: String) -> bool:
	assert(preload("res://tests/rogue_card_checks.gd").check())
	assert(preload("res://tests/rogue_economy_checks.gd").check(path))
	assert(preload("res://tests/rogue_save_checks.gd").check(path))
	print("OK / Pilleur 2c.2e · or, sacrifices, cadavres, D20, copies, Malédictions et reprise")
	return true
