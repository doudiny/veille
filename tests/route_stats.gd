extends SceneTree
const M = preload("res://src/abbey.gd")

func _initialize() -> void:
	if not OS.is_debug_build():
		quit(1)
		return
	quit(0 if compare() else 1)

static func compare() -> bool:
	assert(M.Routes.valid(M.Routes.build(0,true)))
	for version in [1,2,3,4]:
		var total := {"ranks":[],"nodes":0,"out":[0,0,0,0],"merge":0,"forks":0,"false":0,
			"shared":0,"paths":0,"min_paths":10000000,"max_paths":0,"fallback":0,"three_types":0,
			"different":0,"choices":0.0,"exits":0.0,"triples":0.0,"events":0.0,"runs":0.0,"forced_max":0,
			"three_hist":[],"two_plus":0,"routes_with_two":0,"two_routes":0}
		for i in 16:
			total.ranks.append(0)
			total.three_hist.append(0)
		var layouts := {}
		for n in range(1,1001):
			var world := M.generate(n,version)
			assert(world == M.generate(n,version))
			if version >= 2:
				assert(M.Routes.valid(world.rooms) and M.reaches_bell(world,M.WELL,[]))
				assert(M.SECRET in M.horizon(world,M.WELL,["corde_coupee"]).back())
				assert(M.reaches_bell(world,M.SECRET,["corde_coupee"]))
			assert(measure(world,total,layouts))
		print("OK / Tracés v",version," layouts ",layouts.size()," ",total)
	return true

static func measure(world: Dictionary,t: Dictionary,layouts: Dictionary) -> bool:
	var rooms: Dictionary = world.rooms.duplicate(true)
	rooms.erase(M.SECRET)
	var layers := []
	for d in 16: layers.append([])
	var geometry := []
	for id in rooms:
		var r: Dictionary = rooms[id]
		r.edges.erase(M.SECRET)
		layers[r.depth].append(id)
		geometry.append(r.edges)
		t.ranks[r.depth] += 1
		r.incoming = 0
		r.paths = int(id == M.START)
		r.forced = 0
		r.hist = {0:1} if id == M.START else {}
	layouts[geometry.hash()] = true
	t.fallback += int(world.get("fallback",false))
	# Les voies continues saturent la borne supérieure (largeur du premier rang).
	for letter in ("ab" if world.version == 1 else "aceg"):
		for d in range(1,14):
			assert(str(d+1)+letter in rooms[str(d)+letter].edges)
	for d in 15:
		var windows := {}
		for id in layers[d]:
			var r: Dictionary = rooms[id]
			assert(r.paths > 0)
			if r.has("base"):
				if world.version <= 2:
					assert(r.base in M.pool(d,r.kind))
				else:
					assert(r.kind in ["combat","elite"] and not M.E.group(r.base).is_empty())
			var k: int = r.edges.size()
			if d > 0:
				t.nodes += 1
				t.out[k] += 1
				t.merge += int(r.incoming > 1)
			r.different = r.edges.any(func(dest): return rooms[dest].kind != rooms[r.edges.front()].kind)
			var seen := {}
			var overlap := false
			for dest in r.edges:
				var child: Dictionary = rooms[dest]
				child.incoming += 1
				child.paths += r.paths
				child.forced = maxi(child.forced,r.forced+1 if k == 1 else 0)
				if d < 14: t.forced_max = maxi(t.forced_max,child.forced)
				for count in r.hist:
					var next: int = count+int(k==3)
					child.hist[next] = child.hist.get(next,0)+r.hist[count]
				for grand in child.edges:
					if seen.has(grand): overlap = true
					seen[grand] = true
					if d in range(1,13):
						windows[r.kind+"/"+child.kind+"/"+rooms[grand].kind] = true
			if k > 1 and d <= 12:
				t.forks += 1
				t.shared += int(overlap)
				t["false"] += int(seen.size()==1)
		t.three_types += windows.size()
	var end: Dictionary = rooms[M.END]
	t.paths += end.paths
	t.min_paths = mini(t.min_paths,end.paths)
	t.max_paths = maxi(t.max_paths,end.paths)
	t.two_routes += end.paths-end.hist.get(0,0)-end.hist.get(1,0)
	t.routes_with_two += float(end.paths-end.hist.get(0,0)-end.hist.get(1,0))/end.paths
	# Simulation séparée des décisions locales. Un flux privé par carte.
	var rng := RandomNumberGenerator.new()
	rng.seed = M.local_seed(world.seed.to_int(),"measure")
	for i in 100:
		var id := M.START
		var triples := 0
		var forced := 0
		var longest := 0
		for d in 15:
			var edges: Array = rooms[id].edges
			var k := edges.size()
			t.choices += int(k>1)
			t.different += int(rooms[id].different)
			t.exits += k
			triples += int(k==3)
			forced = forced+1 if k == 1 and d < 14 else 0
			longest = maxi(longest,forced)
			id = edges[rng.randi_range(0,k-1)]
			t.events += int(rooms[id].kind=="event")
		t.runs += longest
		t.triples += triples
		t.three_hist[triples] += 1
		t.two_plus += int(triples>=2)
	return true
