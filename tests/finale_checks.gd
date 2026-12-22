extends SceneTree

const Routes = preload("res://tests/finale_world_checks.gd")
const Abbot = preload("res://tests/abbot_checks.gd")
const Widow = preload("res://tests/widow_checks.gd")
const Integrity = preload("res://tests/bestiary_save_checks.gd")
const Q = Routes.World.Bestiary
const E = Q.E
const LIFE = {"faceless_abbot":175,"candle_widow":145,"candle_father":14,"candle_mother":14,"candle_child":14}
const WEIGHTS = {
	"faceless_abbot":[{"erase":30,"quill":30,"sentence":25,"correction":15},
		{"parasites":20,"ink":30,"tear":30,"last_correction":20}],
	"candle_widow":[{"embrace":35,"tears":30,"protect":15,"lament":20},
		{"howl":35,"hands":30,"despair":15,"ashes":20}]
}

func _initialize() -> void:
	var path := "user://tests/finales_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	quit(0 if OS.is_debug_build() and check(path) else 1)

static func check(path: String) -> bool:
	assert(catalog() and rejects(path.path_join("rejets")))
	assert(Abbot.check(path.path_join("registre")))
	assert(Widow.check(path.path_join("cierges")))
	assert(Routes.check(path.path_join("voyages")))
	print("OK / Finales 3a.4 · tirage v6, annonces, registre, Malédictions, cierges, seuils, reprises et revanches")
	return true

static func catalog() -> bool:
	assert(E.finals == E.read("bestiary_v4") and E.valid_finals(E.finals))
	assert(E.finals.models.size() == LIFE.size() and E.finals.groups.size() == 2)
	for id in LIFE:
		var model: Dictionary = E.finals.models[id]
		assert(model == E.models[id] and model.max_hp == LIFE[id])
		if id not in WEIGHTS:
			assert(model.bodies == 0 and not E.trials.has(id) and E.group(id).is_empty())
			continue
		assert(E.group(id) == E.finals.groups[id] and E.trials[id].positions == [id] and model.bodies == 1)
		assert(model.phases.size() == 2 and model.transition.hp == (87 if id == Abbot.KEY else 60))
		for i in 2:
			var weights := {}
			for row in model.phases[i].weighted:
				assert(not weights.has(row.action))
				weights[row.action] = row.weight
			assert(weights == WEIGHTS[id][i])
	var broken: Dictionary = E.finals.duplicate(true)
	broken.models.candle_widow.actions.light.summon.reverse()
	assert(not E.valid_finals(broken))
	broken = E.finals.duplicate(true)
	broken.models.faceless_abbot.phases[1].weighted[0].weight += 1
	assert(not E.valid_finals(broken))
	return true

static func rejects(path: String) -> bool:
	for row in [[Abbot.KEY,"progress",25],[Abbot.KEY,"progress",-1],[Abbot.KEY,"erased",[1,1]],
			[Widow.KEY,"destroyed",4],[Widow.KEY,"pending_rage",-1],[Widow.KEY,"phase",3]]:
		assert(Integrity.invalid(Q.battle(row[0]),"ai",row[1],row[2],path.path_join(row[0])))
	return true
