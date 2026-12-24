extends SceneTree

const Arenas = preload("res://src/combat_arena.gd")
const Cases = preload("res://tests/arena_cases.gd")
const T = Cases.T
const M = Cases.M
const J = Cases.J
const TRIALS = {
	"cemetery":["study_watcher","study_bell_ringer","pit_hound","pit_pack","penitent","undertaker","mourner","executioner","matron"],
	"cloister":["study_ash_sister","study_bearer","chain_monk","wax_child","blind_copyist","prior","name_devourer"],
	"nave":["choir_knight","dissonant_cantor","confessor","headless_saint","twins"],
	"flooded":["study_drowned_ringer","drowned_bell"],
	"confessional":["faceless_brother"],"altar":["last_faithful"],
	"archive":["faceless_abbot"],"chapel":["candle_widow"],"belfry":["great_ringer"]
}

func _initialize() -> void:
	var path := "user://tests/arenes_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	quit(0 if OS.is_debug_build() and check(path) else 1)

static func check(path: String) -> bool:
	assert(path.begins_with("user://tests/") and gallery() and geography())
	for id in Cases.BOSSES:
		assert(resume(Cases.finale(id),path.path_join(id),id))
	for id in Cases.EVENTS:
		assert(resume(Cases.event(id),path.path_join(id),id))
	assert(resume(Cases.event("flooded",4),path.path_join("v4"),"flooded"))
	assert(reward(path.path_join("recompense")))
	print("OK / Arènes 3a.8a · neuf lieux, trois zones d’élites, bestiaire, reprise et revanche")
	return true

static func expect(room: Dictionary, encounter: String, id: String, elite := false) -> bool:
	var before := room.duplicate(true)
	var expected := {"id":id,"elite":elite}
	var actual := Arenas.resolve(room,encounter)
	assert(actual == expected,str(encounter," · ",room," attendu ",expected," obtenu ",actual))
	return room == before

static func gallery() -> bool:
	var covered := {}
	for id in TRIALS:
		for key in TRIALS[id]:
			assert(M.E.trials.has(key) and not covered.has(key))
			covered[key] = true
			assert(expect({},key,id,Cases.Paths.World.ELITES_V4.has(key)))
	assert(covered.size() == M.E.trials.size())
	return expect({},"","") and expect({},"inconnu","")

static func geography() -> bool:
	# Un même groupe peut revenir bien après sa zone d’origine. Les
	# changements d’ambiance suivent la profondeur y compris pour une élite.
	for depth in [1,5,6,10,11,14]:
		var id := Cases.zone(depth)
		assert(expect({"kind":"combat","depth":depth},"pit_hound",id))
		assert(expect({"kind":"elite","depth":depth},"matron",id,true))
	for version in range(1,10):
		var world := M.generate(2,version)
		for room in world.rooms.values():
			if room.kind in ["combat","elite"]:
				assert(expect(room,room.base,Cases.zone(room.depth),room.kind == "elite"))
		if version < 3: assert(expect(world.rooms[M.END],world.boss,"nave"))
		else:
			var bell: Dictionary = world.rooms[M.BELL]
			assert(expect(bell,M.encounter(bell,[]),"cloister"))
			assert(expect(bell,M.encounter(bell,["appel_repondu"]),"flooded"))
	return true

static func resume(j: J, path: String, id: String) -> bool:
	var original: Dictionary = j.book.document().duplicate(true)
	var first := j.fight.snapshot().duplicate(true)
	assert(expect(j.room,j.visit.encounter,id))
	assert(j.book.document() == original and j.fight.snapshot() == first)
	var loaded := T.reload_run(j,path)
	assert(expect(loaded.room,loaded.fight.formation.encounter,id))
	loaded.book.replay(loaded.fight)
	var rematch := loaded.fight.snapshot().duplicate(true)
	assert(expect(loaded.room,loaded.fight.formation.encounter,id))
	return loaded.fight.snapshot() == rematch and not loaded.record() and loaded.book.document() == original

static func reward(path: String) -> bool:
	# Après restauration, aucune instance de combat n’existe pour fournir
	# l’identité du lieu. La visite fait foi, y compris pour un événement.
	var j := Cases.event("confessional")
	assert(Cases.Paths.World.clear_fight(j) and j.state.mode == "reward")
	var frozen := j.visit.duplicate(true)
	var wallet: int = j.state.gold
	j = T.reload_run(j,path)
	assert(j.fight == null and expect(j.room,j.visit.encounter,"confessional"))
	return j.visit == frozen and j.state.gold == wallet and j.reward("") and not j.reward("")
