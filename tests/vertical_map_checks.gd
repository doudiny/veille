extends SceneTree

const Events = preload("res://tests/event_world_checks.gd")
const T = Events.T
const M = T.M
const Public = preload("res://src/abbey_projection.gd")
const Camera = preload("res://src/route_camera.gd")

func _initialize() -> void:
	var path := "user://tests/carte_verticale_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	quit(0 if OS.is_debug_build() and check(path) else 1)

static func check(path: String) -> bool:
	assert(path.begins_with("user://tests/"))
	assert(framing() and horizon() and journey(path))
	print("OK / Carte verticale 3a.7a · cadrage, v1–v8, quatre étapes, secrets, libellés et reprise")
	return true

static func framing() -> bool:
	var cam := Camera.new()
	for step in 16:
		cam.configure(625,15,step,false)
		assert(cam.limit == 0 and cam.offset == 0 and cam.y(15) > 20 and cam.y(0) < 605)
		var full := cam.y(0)-cam.y(15)
		cam.scroll_by(240)
		assert(cam.offset == 0)
		cam.configure(625,15,step,true)
		assert(is_equal_approx(cam.y(0)-cam.y(15),full*3.0))
		var home := cam.offset
		var rows := 0
		for rank in 16:
			if cam.y(rank) >= 0 and cam.y(rank) < 625: rows += 1
		assert(rows in [6,7],str(step," · ",rows))
		for rank in range(step,mini(step+5,16)):
			assert(cam.y(rank) >= 32 and cam.y(rank) <= 593,str(rank,cam.y(rank)))
		if step <= 11: assert(cam.y(step) >= 625*0.75-1)
		cam.scroll_by(-10000)
		assert(cam.offset == 0 and cam.y(0) < 605)
		var foot := cam.y(step)
		cam.scroll_by(70)
		assert(is_equal_approx(cam.y(step),foot+70))
		cam.scroll_by(10000)
		assert(cam.offset == cam.limit and cam.y(15) > 20)
		cam.center()
		assert(cam.offset == home)
	return true

static func nodes(model: Dictionary) -> Dictionary:
	var result := {}
	for node in model.nodes:
		assert(not result.has(node.id))
		result[node.id] = node
	return result

# Le JSON trie les clés des salles (« 10a » avant « 1a ») à la relecture.
# Conserver chaque propriété et comparer les sorties de chaque source en ordre.
static func indexed(model: Dictionary) -> Dictionary:
	var copy := model.duplicate()
	copy.nodes = nodes(model)
	var outgoing := {}
	for edge in model.edges:
		assert(copy.nodes.has(edge.from) and copy.nodes.has(edge.to))
		if not outgoing.has(edge.from): outgoing[edge.from] = []
		outgoing[edge.from].append(edge)
	copy.edges = outgoing
	return copy

static func horizon() -> bool:
	for version in range(1,M.VERSION+1):
		for seed_value in [1,2,5]:
			var j := T.start(seed_value,2,version)
			assert(T.projection(j))
			var model := Public.snapshot(j.state)
			var visible := nodes(model)
			assert(not visible.has(M.SECRET) and not model.legend.has("secret"))
			assert(visible[M.WELL].label == "Événement · Puits")
			var ranks := M.horizon(j.state.world,M.START,[],5)
			for id in ranks[3]:
				assert(visible[id].state == "visible" and not visible[id].has("hint"))
				assert(visible[id].label == M.TYPES[j.state.world.rooms[id].kind])
			for id in ranks[4]:
				assert(visible[id].state == "fog" and visible[id].label == "" and visible[id].icon == "unknown")
			# Une projection ne peut pas divulguer une scène du quatrième rang
			# ni une catégorie du cinquième, même en vue complète.
			var altered := j.state.duplicate(true)
			for id in ranks[3]: altered.world.rooms[id].scene = "votive"
			for id in ranks[4]: altered.world.rooms[id].kind = "event"
			assert(Public.snapshot(altered) == model)
	return true

# Axe de gauche de la graine 2 jusqu’au rang 4, en répondant au puits.
# Utilisé aussi pour relire une sauvegarde en fenêtre.
static func bell_path() -> T.J:
	var j := T.start(2,2,M.VERSION)
	assert(Events.advance(j,"1a") and j.travel(M.WELL) and j.choose(0))
	assert(Events.advance(j,"3a") and Events.advance(j,"4a") and "appel_repondu" in j.state.facts)
	return j

static func journey(path: String) -> bool:
	var j := bell_path()
	var before := Public.snapshot(j.state)
	var bell: Dictionary = nodes(before)[M.BELL]
	assert(bell.state == "visible" and bell.icon == "combat" and bell.label == "Combat" and not bell.has("hint"))
	assert(not j.travel(M.BELL))
	var loaded := T.reload_run(j,path.path_join("appel"))
	assert(j.book.document() == loaded.book.document() and T.projection(loaded))
	assert(indexed(Public.snapshot(loaded.state)) == indexed(before))
	for game in [j,loaded]:
		assert(Events.advance(game,"5a"))
		var closer: Dictionary = nodes(Public.snapshot(game.state))[M.BELL]
		assert(closer.label == "Combat · Beffroi" and closer.has("hint") and closer.x == bell.x)
	assert(j.book.document() == loaded.book.document())
	var secret := T.start(2,2,M.VERSION)
	assert(Events.advance(secret,"1a") and secret.travel(M.WELL) and secret.choose(1))
	secret = T.reload_run(secret,path.path_join("corde"))
	var revealed := Public.snapshot(secret.state)
	assert(T.projection(secret) and revealed.legend.has("secret"))
	assert(nodes(revealed)[M.SECRET].icon == "secret" and M.SECRET not in secret.exits())
	assert(revealed.edges.any(func(e): return e.to == M.SECRET))
	return true
