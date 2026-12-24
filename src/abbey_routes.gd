extends RefCounted

# Les colonnes paires restent indépendantes jusqu’au sommet. Dans chaque
# intervalle, on peut ouvrir un passage sans jamais croiser une voie.
const LETTERS = "abcdefg"
const SECRET = "5s"

static func key(rank: int, lane: int) -> String:
	return str(rank)+LETTERS[lane]

static func build(seed_value: int, fallback := false) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var rows := [[],[0,2,4,6]]
	for rank in range(2,15):
		var row := [0,2,4,6]
		if rank % 2 == 0:
			row.append_array([1,5])
			if fallback or rank in [2,4,6,8,12] or rng.randi_range(0,2) != 0:
				row.append(3)
		else:
			var options := [5,3] if rank == 5 else [1,3,5] if 3 in rows[rank-1] else [1,5]
			row.append(options[0] if fallback else options[rng.randi_range(0,options.size()-1)])
			if not fallback and rank != 5 and rng.randi_range(0,3) == 0:
				if 3 in options:
					row.append(3 if 3 not in row else 5)
		row.sort()
		rows.append(row)
	var graph := {"0a":{"depth":0,"lane":3,"edges":[]}}
	for rank in range(1,15):
		var narrow := 2 if rng.randi_range(0,1) else 4
		for lane in rows[rank]:
			var id := key(rank,lane)
			var edges := []
			if rank == 1:
				graph["0a"].edges.append(id)
			if rank == 14:
				edges.append("15a")
			else:
				for dest in rows[rank+1]:
					if dest == lane or (absi(dest-lane) == 1 and lane%2 != rank%2):
						edges.append(key(rank+1,dest))
				# Une voie secondaire sans prolongement se sépare vers les deux axes.
				if edges.is_empty():
					edges.assign([key(rank+1,lane-1),key(rank+1,lane+1)])
				if not fallback and rank%2 == 1 and edges.size() == 3:
					# Une seule des deux voies intérieures peut délaisser le centre.
					if lane == narrow and rank not in [1,7,11] and rng.randf() < 0.55:
						edges.erase(key(rank+1,3))
					elif rng.randf() < 0.54 and (rank not in [1,7,11] or lane == narrow):
						edges.erase(key(rank+1,1 if lane == 2 else 5))
				if not fallback and rank%2 == 0 and lane%2 == 1 and not (rank in [4,6] and lane == 1):
					var left := key(rank-1,lane-1)
					var right := key(rank-1,lane+1)
					var from_left: bool = id in graph[left].edges
					var from_right: bool = id in graph[right].edges
					# Quand un seul axe ouvre cette branche, préférer une traversée
					# vers l’autre axe plutôt qu’un retour immédiat au même endroit.
					if from_left != from_right:
						edges.erase(key(rank+1,lane-1 if from_left else lane+1))
					elif edges.size() == 3 and rng.randf() < 0.65:
						edges.erase(key(rank+1,lane+1 if lane == 1 or rng.randi_range(0,1) else lane-1))
			graph[id] = {"depth":rank,"lane":lane,"edges":edges}
	graph["15a"] = {"depth":15,"lane":3,"edges":[]}
	graph["4b"].edges.append(SECRET)
	graph[SECRET] = {"depth":5,"lane":1,"edges":["6b"]}
	return graph

# Les anciennes cartes ont des arêtes ordonnées. En v9, deux liaisons
# locales peuvent se croiser sans ajouter de choix à leur intersection.
static func valid(graph: Dictionary, bridges := false) -> bool:
	var reached := {"0a":true}
	var forced := {"0a":0}
	var triples := [0,0,0]
	var levels := []
	for rank in 16: levels.append([])
	for id in graph:
		var node: Dictionary = graph[id]
		levels[node.depth].append(id)
	for rank in 15:
		var last := -1
		levels[rank].sort_custom(func(a,b): return graph[a].lane < graph[b].lane)
		for id in levels[rank]:
			if not reached.has(id): return false
			var exits: Array = graph[id].edges.duplicate()
			exits.erase(SECRET)
			if exits.is_empty() or exits.size() > (4 if rank == 0 else 3): return false
			if exits.size() == 3: triples[0 if rank <= 5 else 1 if rank <= 10 else 2] += 1
			var longest: int = forced[id]+1 if exits.size() == 1 else 0
			if longest > 2 and rank < 14: return false
			var first := 7
			var right := -1
			var next := {}
			for dest in graph[id].edges:
				if not graph.has(dest) or graph[dest].depth != rank+1: return false
				first = mini(first,graph[dest].lane)
				right = maxi(right,graph[dest].lane)
				if bridges and rank > 0 and rank < 14 and absi(graph[id].lane-graph[dest].lane) > 2:
					return false
				# Le passage caché ne doit jamais être le seul accès à un lieu.
				if not bridges or id != SECRET: reached[dest] = true
				forced[dest] = maxi(forced.get(dest,0),longest)
				for child in graph[dest].edges:
					if child != SECRET: next[child] = true
			if first < last and not bridges: return false
			if rank < 13 and exits.size() > 1 and next.size() == 1: return false
			last = right
	return reached.size() == graph.size() and 0 not in triples
