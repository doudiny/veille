extends RefCounted

const M = preload("res://src/abbey.gd")

var rows := []
var edges := {}
var incoming := {}
var triples := [0,0,0]
var forced := 0
var straight := [0,0,0,0,0,0,0]
var segments := {}
var crossings := 0
var lateral_max := 0
var jumps := 0
var jumps_over_lane := 0
var redundant_axes := 0
var axes := 0
var merges := 0
var disjoint := 0
var false_forks := 0
var forks := 0
var separation := {}
var pairs := 0
var long_choices := 0

# Vérification indépendante du constructeur. Le secret ne doit ni réparer une
# impasse ni augmenter le nombre d'itinéraires ordinaires indépendants.
func inspect(world: Dictionary) -> bool:
	var rooms: Dictionary = world.rooms
	for d in 16: rows.append([])
	for id in rooms:
		var room: Dictionary = rooms[id]
		assert(room.depth in range(16) and room.lane in range(7),str(world.seed," ",id))
		rows[room.depth].append(id)
		incoming[id] = 0
		edges[id] = M.exits(world,id,[])
	assert(rows[0] == [M.START] and rows[15] == [M.END] and edges[M.END].is_empty())
	assert(edges[M.START] == ["1a","1c","1e","1g"] and rows[1].size() == 4)
	assert(rooms[M.SECRET].edges == ["6b"] and M.SECRET in rooms["4b"].edges)
	var runs := {M.START:0}
	var lines := {M.START:0}
	for d in 15:
		# Les croisements se mesurent aussi quand la sacristie apparaît.
		var links := []
		for id in rows[d]:
			var room: Dictionary = rooms[id]
			var seen := {}
			for child in room.edges:
				assert(rooms.has(child) and rooms[child].depth == d+1 and not seen.has(child),str(world.seed," ",id," → ",child))
				assert(child != M.SECRET or id == "4b")
				seen[child] = true
				var dest: int = rooms[child].lane
				if d in range(1,14):
					var delta := absi(room.lane-dest)
					lateral_max = maxi(lateral_max,delta)
					if delta == 2:
						jumps += 1
						var between := mini(room.lane,dest)+1
						if rooms.has(M.Routes.key(d,between)) and rooms.has(M.Routes.key(d+1,between)):
							jumps_over_lane += 1
				for link in links:
					if (room.lane-link.x)*(dest-link.y) < 0: crossings += 1
				links.append(Vector2i(room.lane,dest))
			if id == M.SECRET: continue
			# Induction sur le rang. Chaque entrée vient d'un lieu déjà accessible.
			assert(id == M.START or incoming[id] > 0,str(world.seed," isolé ",id))
			var exits: Array = edges[id]
			assert(not exits.is_empty() and exits.size() <= (4 if d == 0 else 3),str(world.seed," ",id))
			if exits.size() == 3: triples[0 if d <= 5 else 1 if d <= 10 else 2] += 1
			if incoming[id] > 1: merges += 1
			var forced_next: int = runs[id]+1 if exits.size() == 1 and d < 14 else 0
			forced = maxi(forced,forced_next)
			var continues := false
			for child in exits:
				assert(child != M.SECRET)
				incoming[child] += 1
				runs[child] = maxi(runs.get(child,0),forced_next)
				var line := 0
				if d in range(1,14) and room.lane == rooms[child].lane:
					continues = true
					line = lines[id]+1
					straight[room.lane] = maxi(straight[room.lane],line)
				lines[child] = maxi(lines.get(child,0),line)
			if not continues and lines[id] > 0:
				segments[lines[id]] = segments.get(lines[id],0)+1
	assert(incoming[M.END] == rows[14].size() and incoming[M.END] > 0)
	assert(lateral_max <= 2,str(world.seed," écart ",lateral_max))
	assert(forced <= 2 and not triples.has(0),str(world.seed," imposés ",forced," carrefours ",triples))
	for d in range(1,14):
		for lane in [0,2,4,6]:
			var start := M.Routes.key(d,lane)
			var next := M.Routes.key(d+1,lane)
			if next in edges[start]:
				axes += 1
				if edges[start].size() > 1 and incoming[next] > 1:
					redundant_axes += 1
	disjoint = independent_paths()
	assert(disjoint >= 3,str(world.seed," itinéraires disjoints ",disjoint))
	measure_forks(rooms)
	assert(false_forks == 0,str(world.seed," fausses bifurcations ",false_forks))
	return true

# Flot maximal à capacités unitaires. Chaque salle intérieure a une entrée
# et une sortie reliées par une arête de capacité 1. Les arêtes inverses
# permettent de réorienter les premiers trajets lors d'une augmentation.
func independent_paths() -> int:
	var network := {}
	for id in edges:
		if id == M.SECRET: continue
		network[id] = [id+"+"]
		network[id+"+"] = edges[id].duplicate()
	var start := M.START+"+"
	var count := 0
	while count < 4:
		var parent := {start:""}
		var queue := [start]
		while not queue.is_empty() and not parent.has(M.END):
			var id: String = queue.pop_front()
			for dest in network[id]:
				if parent.has(dest): continue
				parent[dest] = id
				queue.append(dest)
		if not parent.has(M.END): break
		var to := M.END
		while to != start:
			var source: String = parent[to]
			network[source].erase(to)
			network[to].append(source)
			to = source
		count += 1
	return count

# Un masque de colonnes par rang indique tous les lieux joignables depuis
# une sortie. Une intersection donne la première jonction POSSIBLE et non
# obligatoire. L'histogramme compte les rangs distincts avant cette jonction.
func measure_forks(rooms: Dictionary) -> void:
	var masks := {}
	for d in range(15,0,-1):
		for id in rows[d]:
			if id == M.SECRET: continue
			var reachable := PackedInt32Array()
			reachable.resize(16)
			reachable[d] = 1 << rooms[id].lane
			var exits: Array = edges[id]
			for dest in exits:
				for rank in range(d+1,16):
					reachable[rank] |= masks[dest][rank]
			masks[id] = reachable
			if exits.size() < 2 or d > 12: continue
			forks += 1
			var next: int = reachable[d+2]
			if (next & (next-1)) == 0: false_forks += 1
			var long_fork := false
			for i in exits.size():
				for j in range(i+1,exits.size()):
					var a: PackedInt32Array = masks[exits[i]]
					var b: PackedInt32Array = masks[exits[j]]
					for rank in range(d+2,16):
						if (a[rank] & b[rank]) == 0: continue
						var gap: int = rank-d-1
						separation[gap] = separation.get(gap,0)+1
						long_fork = long_fork or gap in [3,4]
						pairs += 1
						break
			long_choices += int(long_fork)
