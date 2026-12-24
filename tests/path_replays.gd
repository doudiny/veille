extends RefCounted

const Cases = preload("res://tests/event_world_checks.gd")
const World = Cases.World
const T = Cases.T
const M = T.M
const J = T.J
const Saves = preload("res://tests/progression_saves.gd")

static func check(path: String) -> bool:
	assert(path.begins_with("user://tests/"))
	for version in range(1,10):
		assert(historical(path.path_join("carte_"+str(version)),version))
	assert(combat(path.path_join("flux")))
	for choice in 3:
		assert(well(path.path_join("puits_"+str(choice)),choice))
	assert(bypass(path.path_join("detour")))
	for scene in ["confessional","votive"]:
		assert(optional(path.path_join(scene),scene))
	return true

static func historical(path: String, version: int) -> bool:
	var j := J.new(T.Store.Chronicle.new())
	var options := T.Rules.generate(2)
	var departure := T.Rules.start(2,options.classes[2],options.artifacts[1])
	assert(j.start(departure) if version == 9 else j.start(departure,version))
	var world: Dictionary = j.state.world.duplicate(true)
	var first := "1a" if version == 1 else "1c"
	if version == 1 and world.rooms[first].kind != "combat": first = "1b"
	assert(j.travel(first) and j.state.mode == "combat")
	assert(j.fight.end_turn() and j.record())
	j = T.reload_run(j,path)
	assert(j.state.world == world and j.state.world.version == version and j.state.path == [M.START,first])
	assert(j.fight.formation.encounter_version == (8 if version >= 8 else 7))
	if version >= 8:
		var altered := j.state.duplicate(true)
		altered.world.rooms["1c"].edges.clear()
		assert(not J.valid(altered,j.book.history.back(),j.book.active))
		altered.world = M.generate(2,8 if version == 9 else 9)
		assert(not J.valid(altered,j.book.history.back(),j.book.active))
	return true

# Une nouvelle aventure avec les options réelles de l'interface, dont
# les artefacts et l'XP. Seul le numéro du monde diffère entre les appels.
static func campaign(version: int) -> J:
	var book := T.Store.Chronicle.new()
	var options := T.Rules.generate_progression(2,book.profile)
	var hero: Dictionary = options.classes[0]
	var artifacts := T.Rules.Artifacts.offers(2,J.Unlocks.snapshot(book.profile,hero.id))
	var j := J.new(book)
	assert(j.start(T.Rules.start(2,hero,artifacts[0]),version,true,true,false,true))
	assert(j.book.history.back().adventure_version == version)
	return j

static func combat(path: String) -> bool:
	var old := campaign(8)
	var j := campaign(9)
	assert(old.book.history.back().artifact_offers == j.book.history.back().artifact_offers)
	assert(old.travel("1c") and j.travel("1c") and old.visit == j.visit)
	var initial := j.fight.snapshot().duplicate(true)
	assert(initial.formation.encounter_version == 8 and old.fight.snapshot() == initial)
	assert(old.fight.end_turn() and old.record() and j.fight.end_turn() and j.record())
	j = T.reload_run(j,path.path_join("tour"))
	assert(j.fight.snapshot() == old.fight.snapshot())
	var rematch := T.reload_run(j,path.path_join("revanche"))
	var saved: Dictionary = rematch.book.document().duplicate(true)
	rematch.book.replay(rematch.fight)
	assert(rematch.fight.snapshot() == initial and not rematch.record() and rematch.book.document() == saved)
	for branch in [old,j]:
		assert(World.Bestiary.Multi.finish(branch.fight) and branch.record())
	assert(old.fight.snapshot() == j.fight.snapshot())
	assert(World.clear_fight(old) and World.clear_fight(j))
	assert(j.state.mode == "reward" and j.visit.loot.paid and old.visit == j.visit)
	var wallet: int = j.state.gold
	j = T.reload_run(j,path.path_join("offre"))
	assert(old.visit == j.visit and j.reward("") and not j.reward("") and not j.record())
	assert(j.state.gold == wallet+j.visit.obol)
	assert(j.book.abandon() and Saves.closed(j.book,path.path_join("cloture")))
	return true

# Chercher un trajet dans le graphe chargé. Aucun axe permanent n'est supposé.
# Les combats préparatoires sont abrégés, les déplacements restent ceux du jeu.
static func route(j: J, destination: String) -> Array:
	var here: String = j.state.path.back()
	var paths := {here:[]}
	var queue := [here]
	while not queue.is_empty():
		var id: String = queue.pop_front()
		for child in M.exits(j.state.world,id,j.state.facts):
			if child == destination: return paths[id]+[child]
			if paths.has(child): continue
			paths[child] = paths[id]+[child]
			queue.append(child)
	return []

static func approach(j: J, destination: String) -> bool:
	var steps := route(j,destination)
	if steps.is_empty(): return false
	for id in steps.slice(0,-1):
		assert(Cases.advance(j,id),str(j.state.path," → ",id))
	return destination in j.exits()

static func well(path: String, choice: int) -> bool:
	var j := T.start(2,2,9)
	assert(approach(j,M.WELL) and j.travel(M.WELL) and j.choose(choice) and not j.choose(choice))
	assert(T.projection(j) and not j.travel(M.SECRET))
	j = T.reload_run(j,path.path_join("choix"))
	if choice == 1:
		assert(approach(j,"4b") and Cases.advance(j,"4b") and M.SECRET in j.exits())
		assert(j.travel(M.SECRET) and j.choose(0))
		j = T.reload_run(j,path.path_join("sacristie"))
		assert(j.exits() == ["6b"] and Cases.advance(j,"6b"))
	else:
		assert(M.SECRET not in M.horizon(j.state.world,M.WELL,j.state.facts).back())
	assert(approach(j,M.BELL) and j.travel(M.BELL))
	assert((j.visit.encounter == "drowned_bell") == (choice == 0))
	j = T.reload_run(j,path.path_join("beffroi"))
	assert(World.clear_fight(j) and j.reward(""))
	j = T.reload_run(j,path.path_join("suite"))
	assert(j.state.quest == ("" if choice == 2 else "resolved"))
	return (j.state.path.has(M.SECRET) == (choice == 1)) and T.projection(j)

static func bypass(path: String) -> bool:
	var j := T.start(2,2,9)
	assert(approach(j,M.WELL) and j.travel(M.WELL) and j.choose(0))
	for dest in M.horizon(j.state.world,M.WELL,j.state.facts,6).back():
		if dest == M.BELL: continue
		for id in route(j,dest):
			if not j.abandoned_by(id):
				assert(Cases.advance(j,id))
				continue
			var notes: Array = j.state.journal.duplicate()
			assert(j.travel(id) and j.state.quest == "abandoned" and j.state.journal == notes)
			j = T.reload_run(j,path)
			assert(j.state.quest == "abandoned" and j.state.journal == notes and T.projection(j))
			assert("beffroi" not in " ".join(notes).to_lower())
			return true
	return false

static func optional(path: String, scene: String) -> bool:
	var j := T.start(2,2,9)
	var id := Cases.room_id(j.state.world,scene)
	assert(approach(j,id) and j.travel(id))
	var fixed := j.visit.duplicate(true)
	j = T.reload_run(j,path.path_join("scene"))
	assert(j.visit == fixed and Cases.pick(j,"listen" if scene == "confessional" else "snuff"))
	j = T.reload_run(j,path.path_join("combat"))
	assert(j.visit.encounter == ("faceless_brother" if scene == "confessional" else "last_faithful"))
	assert(j.fight.formation.encounter_version == 8 and World.clear_fight(j))
	j = T.reload_run(j,path.path_join("offre"))
	return j.visit.loot.paid and j.reward("") and not j.reward("")

# Le choix d'un colporteur accessible depuis le sanctuaire doit permettre
# d'atteindre les trois cierges cinq rangs plus haut, même après relecture.
static func peddler(path: String, n: int) -> bool:
	var j := T.start(n,2,9)
	var target := Cases.room_id(j.state.world,"votive")
	assert(target == ("14a" if n == 306 else "14g"))
	for id in j.state.world.rooms:
		var r: Dictionary = j.state.world.rooms[id]
		if r.get("scene") != "candles" or r.depth != 9: continue
		if target not in M.horizon(j.state.world,id,[],5).back(): continue
		assert(approach(j,id) and Cases.advance(j,id) and "suif" in j.state.facts)
		j = T.reload_run(j,path)
		assert(approach(j,target) and j.travel(target) and Cases.Story.met_peddler(j.state))
		assert(j.state.mode == "scene" and Cases.index(j,"inspect") >= 0)
		print("Colporteur v9 · graine ",n," · ",j.state.path.slice(9))
		return true
	return false
