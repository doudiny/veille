extends SceneTree

const Metrics = preload("res://tests/path_metrics.gd")
const M = Metrics.M
const Replays = preload("res://tests/path_replays.gd")

func _initialize() -> void:
	var path := "user://tests/chemins_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	quit(0 if OS.is_debug_build() and check(path) else 1)

static func check(path: String) -> bool:
	assert(path.begins_with("user://tests/") and M.VERSION == 9)
	assert(not M.supports({"version":9,"catalog":8}) and not M.supports({"version":9,"catalog":6}))
	var old := Metrics.new()
	var current := Metrics.new()
	for n in [1,2,3,5,7,16,42,84,306,323,617,1000]:
		assert(compare(n,old,current),str("Graine ",n))
	assert(old.count == 12 and current.count == 12)
	assert(old.blocked_peddlers == [323] and current.blocked_peddlers.is_empty())
	for n in [306,323]:
		assert(Replays.peddler(path.path_join("colporteur_"+str(n)),n),str(n))
	assert(Replays.check(path))
	print("OK / Chemins 3a.7b · 12 graines, v1–v9, quêtes, flux, reprise et revanche")
	return true

static func compare(n: int, old: Metrics, current: Metrics) -> bool:
	var previous := M.generate(n,8)
	var world := M.generate(n,9)
	assert(not previous.has("error") and not world.has("error"),str(n," ",world.get("error","")))
	assert(previous.version == 8 and world.version == 9 and previous.catalog == 7 and world.catalog == 7)
	assert(M.supports(previous) and M.supports(world))
	# La version par défaut et l'appel explicite produisent exactement le
	# même monde après intercalation d'une génération historique.
	assert(previous == M.generate(n,8) and world == M.generate(n),str(n))
	assert(same_content(previous,world),str(n))
	assert(quest_access(previous,old) and quest_access(world,current),str(n))
	for w in [previous,world]:
		var graph := Metrics.Graph.new()
		assert(graph.inspect(w),str(n," v",w.version))
		if w.version == 8:
			assert(M.Routes.valid(w.rooms) and graph.axes == 52 and graph.disjoint == 4)
			assert(old.add(w,graph))
		else:
			assert(M.Routes.valid(w.rooms,true),str(n))
			assert(graph.straight.max() <= 4,str(n," longueurs ",graph.straight))
			assert(current.add(w,graph))
	return true

static func same_content(previous: Dictionary, world: Dictionary) -> bool:
	var expected := previous.duplicate()
	expected.version = 9
	expected.fallback = world.fallback
	expected.rooms = world.rooms
	assert(world == expected and world.rooms.keys() == previous.rooms.keys(),world.seed)
	for id in world.rooms:
		var room: Dictionary = previous.rooms[id].duplicate()
		room.edges = world.rooms[id].edges
		assert(room == world.rooms[id],str(world.seed," contenu de ",id))
	return true

static func quest_access(world: Dictionary, metrics: Metrics) -> bool:
	var rope := ["corde_coupee"]
	assert(M.reaches_bell(world,M.WELL,[]) and M.reaches_bell(world,M.SECRET,rope))
	assert(M.SECRET in M.horizon(world,M.WELL,rope,3).back() and M.exits(world,M.SECRET,rope) == ["6b"])
	for facts in [[],["appel_ignore"],["appel_repondu"]]:
		assert(M.SECRET not in M.horizon(world,M.WELL,facts,3).back())
	assert(M.encounter(world.rooms[M.BELL],["appel_repondu"]) == "drowned_bell")
	assert(M.encounter(world.rooms[M.BELL],rope) == world.rooms[M.BELL].base)
	# La stèle de rang 12, quand elle existe, est postérieure au confessionnal.
	# Celle de rang 9 doit permettre de s'y présenter avec la malédiction.
	var rituals := {}
	for id in world.rooms:
		var scene: String = world.rooms[id].get("scene","")
		if scene in ["confessional","votive"]:
			assert(not rituals.has(scene))
			rituals[scene] = id
	assert(rituals.has_all(["confessional","votive"]))
	assert(world.rooms[rituals.confessional].depth == 10 and world.rooms[rituals.votive].depth == 14)
	for scene in ["stone","candles"]:
		var target: String = rituals.confessional if scene == "stone" else rituals.votive
		var found := false
		var depth := -1
		for id in world.rooms:
			var r: Dictionary = world.rooms[id]
			if r.get("scene") != scene: continue
			assert(r.depth in [9,12] and (depth == -1 or r.depth == depth))
			depth = r.depth
			var distance: int = world.rooms[target].depth-depth
			if distance < 0 or target in M.horizon(world,id,[],distance).back(): found = true
		assert(depth != -1,str(world.seed," scène absente ",scene))
		# Les anciennes cartes peuvent séparer le colporteur de rang 9 et
		# les cierges. Relever ces graines et exiger le passage sur toute v9.
		if scene == "candles" and depth == 9:
			metrics.peddler_9 += 1
			if not found: metrics.blocked_peddlers.append(world.seed.to_int())
			if world.version == 8:
				assert(found or target == "14g",str(world.seed," accès v8 absent vers ",target))
				continue
		assert(found,str("v",world.version," graine ",world.seed," ",scene," ",depth," → ",target))
	return true
