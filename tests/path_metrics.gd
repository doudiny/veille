extends RefCounted

const Graph = preload("res://tests/path_graph.gd")
const M = Graph.M
# Départ à quatre sorties, puis treize rangs à une, deux ou trois sorties.
# Un multiple de chaque dénominateur permet de propager la masse en entiers.
const UNIT := 52_242_776_064 # 4 × 6¹³

var count := 0
var choices := 0
var categories := 0
var triples := 0
var events := 0
var forced := 0
var fallback := 0
var peddler_9 := 0
var blocked_peddlers := []
var segments := {}
var longest := {}
var inner := {}
var borders := {}
var axes := 0
var redundant_axes := 0
var redundant_cards := {}
var merges := 0
var disjoint := {}
var crossings := 0
var crossing_maps := 0
var jumps := 0
var jumps_over_lane := 0
var long_choices := 0
var long_maps := 0
var forks := 0
var false_forks := 0
var pairs := 0
var separation := {}
var triples_by_area := [0,0,0]

func add(world: Dictionary, graph: Graph) -> bool:
	var mass := {M.START:UNIT}
	for d in 15:
		for id in graph.rows[d]:
			if id == M.SECRET: continue
			var exits: Array = graph.edges[id]
			var weight: int = mass[id]
			assert(weight > 0 and weight % exits.size() == 0)
			if world.rooms[id].kind == "event": events += weight
			if exits.size() > 1: choices += weight
			if exits.size() == 3: triples += weight
			var first: String = world.rooms[exits[0]].kind
			var different := false
			@warning_ignore("integer_division")
			var share := weight / exits.size()
			for dest in exits:
				different = different or first != world.rooms[dest].kind
				mass[dest] = mass.get(dest,0)+share
			if different: categories += weight
	assert(mass[M.END] == UNIT and not mass.has(M.SECRET))
	count += 1
	fallback += int(world.fallback)
	forced = maxi(forced,graph.forced)
	for i in 3: triples_by_area[i] += graph.triples[i]
	for length in graph.segments: increment(segments,length,graph.segments[length])
	increment(longest,graph.straight.max())
	increment(inner,graph.straight.slice(1,6).max())
	increment(borders,maxi(graph.straight[0],graph.straight[6]))
	axes += graph.axes
	redundant_axes += graph.redundant_axes
	increment(redundant_cards,graph.redundant_axes)
	merges += graph.merges
	increment(disjoint,graph.disjoint)
	crossings += graph.crossings
	crossing_maps += int(graph.crossings > 0)
	jumps += graph.jumps
	jumps_over_lane += graph.jumps_over_lane
	forks += graph.forks
	false_forks += graph.false_forks
	pairs += graph.pairs
	for length in graph.separation: increment(separation,length,graph.separation[length])
	long_choices += graph.long_choices
	long_maps += int(graph.long_choices > 0)
	return true

static func increment(hist: Dictionary, key: int, amount := 1) -> void:
	hist[key] = hist.get(key,0)+amount

func report(version: int) -> void:
	var unit := float(UNIT*count)
	print("v",version," · ",count," cartes · décisions, catégories distinctes, trois sorties, événements par trajet")
	print("%.6f / %.6f / %.6f / %.6f" % [choices/unit,categories/unit,triples/unit,events/unit])
	print("Masse exacte ",[choices,categories,triples,events]," / ",UNIT*count)
	print("Carrefours par tiers ",triples_by_area," · imposés max. ",forced," · secours ",fallback)
	print("Colporteur rang 9 sans accès aux cierges du rang 14 · ",blocked_peddlers.size(),"/",peddler_9,
		" · graines ",blocked_peddlers)
	print("Segments verticaux par longueur ",segments," · cartes par maximum ",longest)
	print("Cartes par maximum logique intérieur ",inner," et extérieur ",borders)
	print("Liens d’axe ",axes," · dont redondants localement ",redundant_axes," · cartes ",redundant_cards)
	print("Convergences ",merges," · cartes par nombre d’itinéraires disjoints ",disjoint)
	print("Croisements avec secret ",crossings," sur ",crossing_maps," cartes · écarts de deux colonnes ",jumps,
		" dont au-dessus d’une voie présente aux deux rangs ",jumps_over_lane)
	print("Bifurcations des rangs 1 à 12 ",forks," dont fausses ",false_forks,
		" · avec une paire séparée 3 ou 4 rangs ",long_choices," sur ",long_maps," cartes")
	print("Paires de sorties ",pairs," par nombre de rangs distincts avant jonction possible ",separation)

func target() -> bool:
	var unit := UNIT*count
	return choices >= 10*unit and categories*2 >= 13*unit and triples >= 2*unit \
		and events >= 4*unit and events <= 5*unit

func matches_v8() -> bool:
	var unit := float(UNIT*count)
	return blocked_peddlers == [323,418,559,614,642,695,817] \
		and axes == 52000 and redundant_axes == 654 and redundant_cards == {0:706,2:261,4:33} \
		and disjoint == {4:1000} and longest == {13:1000} and crossings == 0 \
		and roundi(100*choices/unit) == 1060 and roundi(100*categories/unit) == 672 \
		and roundi(100*triples/unit) == 230 and roundi(100*events/unit) == 432
