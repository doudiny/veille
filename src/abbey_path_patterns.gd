extends RefCounted

# Un bit par colonne, de a (1) à g (64). Les mêmes formes reviennent d’une
# graine à l’autre. Ce cache ne contient ni salles, ni tirages, ni choix de jeu.
static var _cache := {}


class Pattern:
	var exits: Array
	var single := 0
	var triple := 0
	var straight := 0
	var crossed: bool
	var links := 0
	var junctions := 0

	func _init(row: Array, crossing: bool) -> void:
		exits = row.duplicate()
		crossed = crossing
		for lane in 7:
			var mask: int = exits[lane]
			straight |= mask & (1 << lane)
			var count := 0
			while mask:
				mask &= mask - 1
				count += 1
			links += count
			if count == 1:
				single |= 1 << lane
			elif count == 3:
				triple |= 1 << lane
				junctions += 1

	func reach(sources: int) -> int:
		var result := 0
		for lane in 7:
			if sources & (1 << lane):
				result |= exits[lane]
		return result

	func closes_fork(previous: Pattern) -> bool:
		for mask in previous.exits:
			if mask & (mask - 1) and not (mask & ~single):
				var destinations := reach(mask)
				if not (destinations & (destinations - 1)):
					return true
		return false


static func candidates(source: int, target: int, cut: int) -> Array:
	var key := source | (target << 7) | (cut << 14)
	if not _cache.has(key):
		var options := []
		for lane in 7:
			options.append(_choices(source, target, lane, cut))
		var patterns := []
		_walk(source, target, options, [0,0,0,0,0,0,0], 0, 0, 0, false, patterns)
		# Pour une même série verticale, conserver les motifs les plus riches,
		# en distinguant ceux qui évitent complètement le croisement.
		var longest := {}
		for pat in patterns:
			var shape: int = (pat.straight << 1) | int(pat.crossed)
			longest[shape] = maxi(longest.get(shape, 0), pat.links)
		_cache[key] = patterns.filter(func(pat):
			return pat.links == longest[(pat.straight << 1) | int(pat.crossed)])
	return _cache[key]


static func _choices(source: int, target: int, lane: int, cut: int) -> Array:
	var here := 1 << lane
	if not (source & here):
		return []
	# L’axe interrompu est le seul à pouvoir dévier de deux colonnes,
	# et seulement si l’un des deux rangs présente un espace libre.
	var allowed := target & (here | (here >> 1) | (here << 1))
	if lane == cut:
		allowed &= ~here
	for other in [lane - 2, lane + 2]:
		if other < 0 or other > 6 or (lane != cut and other != cut):
			continue
		var middle: int = 1 << ((lane + other) >> 1)
		if not (source & target & middle):
			allowed |= target & (1 << other)
	# Toutes les parties non vides, trois sorties au maximum. Les autres
	# axes pairs conservent une liaison verticale.
	var result := []
	var mask := allowed
	while mask:
		if lane == cut or lane % 2 or (mask & here):
			var rest := mask & (mask - 1)
			rest &= rest - 1
			if not (rest & (rest - 1)):
				result.append(mask)
		mask = (mask - 1) & allowed
	return result


# Les parents sont visités de gauche à droite. Une seule inversion est admise,
# entre deux parents voisins et deux diagonales de sens opposés.
static func _walk(source: int, target: int, options: Array, row: Array, lane: int,
		reached: int, before: int, crossed: bool, result: Array) -> void:
	while lane < 7 and not (source & (1 << lane)):
		lane += 1
	if lane == 7:
		if reached == target:
			result.append(Pattern.new(row, crossed))
		return
	for mask in options[lane]:
		var left: int = mask & -mask
		var right_of_left := ~(2 * left - 1)
		var inverse := reached & right_of_left
		if inverse:
			# Une destination déjà franchie par un autre parent, ou bien
			# deux sorties inversées, produiraient plusieurs intersections.
			if crossed or (before & right_of_left) or (1 << lane) <= left:
				continue
			if (inverse & (inverse - 1)) or ((mask & ~left) & (inverse - 1)):
				continue
			var previous := lane - 1
			while not row[previous]:
				previous -= 1
			if (1 << previous) >= inverse:
				continue
		var seen: int = reached | mask
		var missing := target & ~seen
		var has_cross := crossed or bool(inverse)
		if has_cross and missing and (missing & -missing) < seen:
			continue
		row[lane] = mask
		_walk(source, target, options, row, lane + 1, seen, reached, has_cross, result)
