extends RefCounted

# Préparer des combats réellement atteints, sans inventer d’identifiant ni
# forcer une composition. Les rencontres antérieures seules sont abrégées.
const Paths = preload("res://tests/path_replays.gd")
const Summit = preload("res://tests/finale_world_checks.gd")
const M = Paths.M
const T = Paths.T
const J = Paths.J
const EVENTS = {"flooded":"drowned_bell","confessional":"faceless_brother","altar":"last_faithful"}
const BOSSES = {"archive":"faceless_abbot","chapel":"candle_widow","belfry":"great_ringer"}
const SIZES = {"cemetery":1,"cloister":3,"nave":5}

static func zone(depth: int) -> String:
	return "cemetery" if depth <= 5 else "cloister" if depth <= 10 else "nave"

static func event(id: String, version := 9) -> J:
	var j := T.start(2,2,version)
	if id == "flooded":
		assert(Paths.approach(j,M.WELL) and j.travel(M.WELL) and j.choose(0))
		assert(Paths.approach(j,M.BELL) and j.travel(M.BELL))
	else:
		var confession := id == "confessional"
		var target := Paths.Cases.room_id(j.state.world,"confessional" if confession else "votive")
		assert(Paths.approach(j,target) and j.travel(target))
		assert(Paths.Cases.pick(j,"listen" if confession else "snuff"))
	assert(j.state.mode == "combat")
	assert(j.visit.encounter == ("office_noye" if version <= 4 else EVENTS[id]))
	return j

static func finale(id: String) -> J:
	var j := T.start(Summit.seed_for(BOSSES[id]),2,9)
	assert(Paths.approach(j,M.END) and j.travel(M.END))
	assert(j.visit.encounter == BOSSES[id])
	return j

# Le remplacement anti-répétition peut changer l’effectif de la salle en
# cours de route. Compter les adversaires présents après le déplacement.
static func groups() -> Dictionary:
	var found := {}
	for n in range(1,101):
		var world := M.generate(n,9)
		for key in world.rooms:
			var room: Dictionary = world.rooms[key]
			if room.kind not in ["combat","elite"]: continue
			var id := zone(room.depth)
			var elite: bool = room.kind == "elite"
			var label := id+"_elite" if elite else id
			if found.has(label): continue
			if not elite and M.E.group(room.base).positions.size() != SIZES[id]: continue
			var j := T.start(n,2,9)
			assert(Paths.approach(j,key) and j.travel(key) and j.state.mode == "combat")
			if not elite and j.fight.living_targets().size() != SIZES[id]: continue
			found[label] = j
			if found.size() == 6: return found
	assert(false,str("Formations introuvables, obtenues ",found.keys()))
	return found
