extends RefCounted

const Routes = preload("res://src/abbey_routes.gd")
const Patterns = preload("res://src/abbey_path_patterns.gd")
const Pattern = Patterns.Pattern

# Chaque cycle de quatre liaisons interrompt une fois chaque axe pair.
# La première salle de gauche donne toujours accès au puits. L’axe a
# dévie aux rangs 2 ou 3 pour ne jamais croiser la sacristie.
const CYCLES := [
	[4,0,6,2], [4,0,2,6], [2,6,0,4], [6,2,0,4], [2,0,4,6], [2,0,6,4],
	[4,2,0,6], [4,6,0,2], [6,4,0,2], [2,4,0,6], [6,0,2,4], [6,0,4,2],
]
const LEFT := 1 << 0
const SECRET_LANE := 1 << 1
const BOSS_LANE := 1 << 3

var _rng := RandomNumberGenerator.new()
var _rows := []
var _shapes := []
var _events := []
var _rites := {}
var _categories := []
var _ranked := {}
var _plan := []
var _cycle: Array
var _remaining: int


# La génération v8 a déjà peuplé les salles. Les seules écritures sur la
# carte ont lieu après vérification de la totalité du trajet.
static func rewire(rooms: Dictionary, seed_value: int) -> bool:
	var builder := new()
	return builder._build(rooms, seed_value)


func _build(rooms: Dictionary, seed_value: int) -> bool:
	_rng.seed = seed_value
	for depth in 16:
		_rows.append({})
		_shapes.append(0)
		_events.append(0)
		_categories.append({})
		_plan.append(null)
	for id in rooms:
		if id == Routes.SECRET:
			continue
		var room: Dictionary = rooms[id]
		var depth: int = room.depth
		var bit: int = 1 << room.lane
		_rows[depth][room.lane] = id
		_shapes[depth] |= bit
		if room.kind == "event":
			_events[depth] |= bit
			if room.get("scene") in ["confessional", "votive"]:
				_rites[depth] = bit
		var groups: Dictionary = _categories[depth]
		groups[room.kind] = groups.get(room.kind, 0) | bit
	if not _rites.has_all([10,14]):
		return false
	var first := _rng.randi_range(0, CYCLES.size() - 1)
	for offset in CYCLES.size():
		_cycle = CYCLES[(first + offset) % CYCLES.size()]
		_remaining = 48
		if _solve(1, 0, 0, false):
			_apply(rooms)
			return true
	return false


func _apply(rooms: Dictionary) -> void:
	for depth in range(1,14):
		for lane in _rows[depth]:
			var exits := []
			for dest in 7:
				if _plan[depth].exits[lane] & (1 << dest):
					exits.append(_rows[depth + 1][dest])
			rooms[_rows[depth][lane]].edges = exits
	rooms["4b"].edges.append(Routes.SECRET)


func _options(depth: int) -> Array:
	var cut: int = _cycle[(depth - 1) % 4]
	var key := 7 * depth + cut
	if _ranked.has(key):
		return _ranked[key]
	# Les masques de catégories sont propres à cette carte.
	var same := {}
	for group in _categories[depth + 1].values():
		for lane in 7:
			if group & (1 << lane):
				same[1 << lane] = group
	var ranked := []
	for pat: Pattern in Patterns.candidates(_shapes[depth], _shapes[depth + 1], cut):
		match depth:
			1:
				if not pat.triple:
					continue
			4:
				if pat.exits[0] != LEFT or not (pat.exits[1] & LEFT) or (pat.exits[2] & LEFT):
					continue
			5:
				if not (pat.exits[0] & SECRET_LANE) or (pat.exits[0] & 4) or (pat.exits[2] & LEFT):
					continue
			9:
				if not (pat.reach(_events[9]) & _rites[10]):
					continue
		var mixed := 0
		for out in pat.exits:
			if out and (out & ~same[out & -out]):
				mixed += 1
		# Ordre d’exploration. Favoriser les catégories différentes et les
		# sorties, limiter les croisements et départager par les carrefours.
		var score := mixed + pat.links - 2 * int(pat.crossed)
		ranked.append([score + 0.2 * pat.junctions + _rng.randf(), pat])
	ranked.sort_custom(func(a,b): return a[0] > b[0])
	_ranked[key] = ranked
	return ranked


func _axes(depth: int) -> int:
	return _plan[depth].straight | (SECRET_LANE if depth in [4,5] else 0)


# once et twice marquent les salles qu’un itinéraire peut rejoindre après
# un ou deux pas imposés. Le dernier pas vers le boss reste hors décompte.
func _solve(depth: int, once: int, twice: int, triple: bool) -> bool:
	if depth == 14:
		return _independent_routes()
	if depth == 5 and (twice & SECRET_LANE):
		return false
	var blocked := 0
	if depth == 3:
		# Les deux pas verticaux de la sacristie sont déjà fixés.
		blocked = _axes(2) & SECRET_LANE
	if depth >= 4:
		blocked = _axes(depth - 1) & _axes(depth - 2) & _axes(depth - 3)
	if depth == 13:
		blocked |= BOSS_LANE & _axes(11) & _axes(12)
	for pair in _options(depth):
		var pat: Pattern = pair[1]
		var straight := pat.straight | (SECRET_LANE if depth in [4,5] else 0)
		if (pat.single & twice) or (straight & blocked):
			continue
		if depth > 1 and pat.closes_fork(_plan[depth - 1]):
			continue
		match depth:
			3:
				if not (pat.reach(_plan[2].exits[0]) & SECRET_LANE):
					continue
			7:
				if not (pat.reach(_plan[6].exits[1]) & LEFT):
					continue
			13:
				if not _reaches_votive(pat):
					continue
		var has_triple := triple or bool(pat.triple)
		if depth in [5,10,13]:
			if not has_triple:
				continue
			has_triple = false
		var one := pat.reach(pat.single)
		var two := pat.reach(pat.single & once)
		if depth == 5 or (depth == 4 and (pat.single & SECRET_LANE)):
			one |= SECRET_LANE
			if once & SECRET_LANE:
				two |= SECRET_LANE
		_remaining -= 1
		if _remaining < 0:
			return false
		_plan[depth] = pat
		if _solve(depth + 1, one, two, has_triple):
			return true
	return false


# La scène des cierges peut tomber au rang 9 ou au rang 12. La branche
# qui permet le rituel doit subsister depuis chacun de ces deux rangs.
func _reaches_votive(last: Pattern) -> bool:
	for origin in [12,9]:
		var reachable: int = _events[origin]
		for depth in range(origin,13):
			reachable = _plan[depth].reach(reachable)
		if not (last.reach(reachable) & _rites[14]):
			return false
	return true


# Quatre origines possibles pour trois voyageurs. À chaque rang on cherche
# trois destinations distinctes. Un échec se mémorise par rang et ensemble
# de positions, sans tenir compte de l’ordre ni du trajet antérieur.
func _independent_routes() -> bool:
	var failed := {}
	for lane in [2,4,0,6]:
		if _advance(1, _shapes[1] & ~(1 << lane), failed):
			return true
	return false


func _advance(depth: int, positions: int, failed: Dictionary) -> bool:
	if depth == 14:
		return true
	var key := (depth << 7) | positions
	if failed.has(key):
		return false
	var options := []
	for lane in 7:
		if positions & (1 << lane):
			options.append(_plan[depth].exits[lane])
	var first: int = options[0]
	while first:
		var a := first & -first
		first &= ~a
		var second: int = options[1] & ~a
		while second:
			var ab := a | (second & -second)
			second &= second - 1
			var third: int = options[2] & ~ab
			while third:
				if _advance(depth + 1, ab | (third & -third), failed):
					return true
				third &= third - 1
	failed[key] = true
	return false
