extends RefCounted

const E = preload("res://src/encounters.gd")
const VERSION = 9
const SPECIAL_VERSIONS = [6,7,8,9]
const ENCOUNTER_VERSION = 8
const Paths = preload("res://src/abbey_paths.gd")
const BOSSES = ["great_ringer","faceless_abbot","candle_widow"]
const Roster = preload("res://src/abbey_roster.gd")
const Routes = preload("res://src/abbey_routes.gd")
const START = "0a"
const END = "15a"
const WELL = "2a"
const BELL = "8a"
const SECRET = "5s"
const TYPES = {"sanctuary":"Sanctuaire","combat":"Combat","rest":"Halte","merchant":"Marchand",
	"forge":"Forge","event":"Événement","elite":"Élite","mini":"Mini-boss","boss":"Finale test"}
const RANKS = [
	["sanctuary"],["combat","sanctuary"],["event","combat"],["event","event"],
	["combat","rest"],["combat","sanctuary"],["event","merchant"],["rest","elite"],
	["combat","combat"],["event","event"],["rest","combat"],["combat","elite"],
	["event","event"],["event","mini"],["rest","merchant"],["boss"]]
static var data := E.read("abbey")

# Le numéro du flux de contenu reste fixe pour conserver combats, offres et boss.
static func local_seed(n: int, purpose: String, id := "") -> int:
	var rng := RandomNumberGenerator.new()
	rng.seed = ("%d/abbey/%d/%s/%s" % [1,n,purpose,id]).hash()
	return rng.randi()

static func segment(depth: int) -> String:
	return "early" if depth <= 5 else "middle" if depth <= 10 else "late"

static func danger(id: String) -> int:
	var value: int = data.synergy.get(id,0)
	for model in E.catalog.groups[id].positions:
		value += data.danger[model]
	return value

static func pool(depth: int, kind: String, facts := [], category := "ordinary") -> Array:
	var area := segment(depth)
	var bounds: Array = data.budget[area].get(kind,[])
	if bounds.is_empty():
		return []
	var ids := E.eligible(1,area,facts,category)
	return ids.filter(func(id): return danger(id) >= bounds[0] and danger(id) <= bounds[1])

static func supports(world: Dictionary) -> bool:
	match world.get("version"):
		1,2: return world.get("catalog") == data.version
		3: return world.get("catalog") == E.abbey.get("version") and E.valid_abbey(E.abbey)
		4: return world.get("catalog") == Roster.VERSION and E.valid_abbey(E.abbey) and Roster.valid(E)
		5: return world.get("catalog") == 4 and E.valid_abbey(E.abbey) and Roster.valid(E) and E.valid_events(E.events)
		6: return world.get("catalog") == 5 and supports({"version":5,"catalog":4}) and E.valid_finals(E.finals)
		7: return world.get("catalog") == 6 and supports({"version":6,"catalog":5})
		8,9: return world.get("catalog") == 7 and supports({"version":7,"catalog":6}) and E.valid_balance()
	return false

# Le placement des élites est commun aux cartes v8 et v9. Les passages du puits à la
# sacristie et au beffroi conservent aussi leur accès. Un seul lieu par élite.
static func _legacy_ranks(n: int) -> Dictionary:
	var executioner := 4 + local_seed(n,"elite_rank","executioner") % 6
	var earliest := executioner + 2
	var prior := earliest + local_seed(n,"elite_rank","prior") % (14 - earliest)
	return {"executioner":executioner, "prior":prior}

static func _elites(n: int, rooms: Dictionary, version: int) -> Dictionary:
	var ranks := _legacy_ranks(n) if version == 3 else Roster.ranks(local_seed(n,"elite_trio"))
	var locations := {}
	for model in ranks:
		var candidates := []
		for id in rooms:
			var room: Dictionary = rooms[id]
			if room.depth == ranks[model] and room.lane % 2 == 1 and id not in ["4b",SECRET,"6b"]:
				candidates.append(id)
		if candidates.is_empty(): return {}
		var index := local_seed(n,"elite_site",model) % candidates.size()
		locations[candidates[index]] = model
	return locations

static func final_boss(n: int) -> String:
	var rng := RandomNumberGenerator.new()
	rng.seed = local_seed(n,"final_v6")
	return BOSSES[rng.randi_range(0, BOSSES.size()-1)]

static func generate(n: int, version := VERSION) -> Dictionary:
	if version == 1:
		return legacy(n)
	if version == 9:
		# Partir de la v8 complète préserve les lieux et leurs tirages, y compris
		# pour une ancienne partie dont la génération est vérifiée à la reprise.
		var world := generate(n,8)
		if world.has("error"): return world
		if not Paths.rewire(world.rooms,local_seed(n,"routes_v9")) or not Routes.valid(world.rooms,true):
			return {"error":"Liaisons de la carte v9 invalides."}
		world.version = 9
		return world
	if version not in [2,3,4,5,6,7,8]:
		return {"error":"Version de l’abbaye indisponible."}
	var current := version >= 3
	var catalog: int = Roster.VERSION if version >= 4 else E.abbey.get("version",0) if current else data.version
	if version >= 5: catalog = version - 1
	if not supports({"version":version,"catalog":catalog}):
		return {"error":"Catalogue des rencontres de l’abbaye invalide."}
	var seed_value := local_seed(n,"routes_v2")
	var rooms := Routes.build(seed_value)
	var fallback := not Routes.valid(rooms)
	if fallback:
		rooms = Routes.build(0,true)
		if not Routes.valid(rooms):
			return {"error":"Itinéraires de secours invalides."}
	var boss: String = "great_ringer" if current else data.bosses[local_seed(n,"boss") % data.bosses.size()]
	if version >= 6: boss = final_boss(n)
	var elites := _elites(n,rooms,version) if current else {}
	if current and elites.is_empty():
		return {"error":"Aucun embranchement disponible pour les élites."}
	var early := local_seed(n,"scene","early") % 2
	var late := local_seed(n,"scene","late") % 2
	var scenes := {3:["meal","vigil"][early],6:["vigil","meal"][early],
		9:["stone","candles"][late],12:["candles","stone"][late],13:"ferry"}
	var alternatives := {3:"combat",6:"merchant",9:"combat",12:"elite",13:"mini"}
	# Un axe accessible depuis la scène précédente, sans prendre une place d’élite.
	# Les passages de la stèle au confessionnal et du colporteur à la nef restent possibles.
	var rituals := {}
	if version >= 5:
		for rank in [10,14]:
			var from_rank := 9 if rank == 10 else 12
			var axis := (local_seed(n,"category",str(from_rank)) + 1 + local_seed(n,"ritual",str(rank))%3)%4
			rituals[Routes.key(rank,2*axis)] = "confessional" if rank == 10 else "votive"
	var groups := {}
	for id in rooms:
		var r: Dictionary = rooms[id]
		var d: int = r.depth
		var lane: int = r.lane
		var shift := local_seed(n,"category",str(d))
		var kind := "combat"
		if rituals.has(id):
			kind = "event"
			r.scene = rituals[id]
		elif id == WELL or id == SECRET:
			kind = "event"
			r.scene = "well" if id == WELL else "chapel"
		elif scenes.has(d):
			if lane == 2*(shift%4):
				kind = alternatives[d]
			else:
				kind = "event"
				r.scene = scenes[d]
		else:
			match d:
				0: kind = "sanctuary"
				1: kind = "sanctuary" if lane in [0,6] else "combat"
				# Les embranchements latéraux offrent une alternative aux combats
				# sans rendre le puits ni le beffroi obligatoires.
				2: kind = "rest" if lane in [3,5] else "combat"
				8: kind = "elite" if lane in [3,5] else "combat"
				4,5,7,10,11,14:
					var pair: Array = RANKS[d]
					kind = pair[(lane+shift)%2]
				15: kind = "boss"
		if current:
			if elites.has(id):
				kind = "elite"
				r.erase("scene")
				r.base = elites[id]
			elif kind == "boss":
				r.base = boss
			elif kind in ["combat","elite","mini"]:
				# Les anciens emplacements spéciaux rejoignent le tirage ordinaire.
				kind = "combat"
				if id == BELL:
					r.base = E.abbey.belfry
					r.variants = [{"id":"drowned_bell" if version >= 5 else "office_noye","facts":["appel_repondu"],"priority":1}]
				elif version >= 7 and d >= 4:
					var groups_drawn := E.choose_progression(segment(d),d,n,"abbey/"+id)
					if groups_drawn.is_empty():
						return {"error":"Aucune variante ordinaire disponible pour "+id}
					r.merge(groups_drawn)
				else:
					var area := "first" if d <= 2 else segment(d)
					var extra: Dictionary = Roster.EXTRA[area] if version >= 4 else {}
					r.base = E.choose_abbey(area,n,"abbey/"+id,extra)
			r.kind = kind
			continue
		r.kind = kind
		if kind in ["combat","elite","mini","boss"]:
			var category := str(d)+kind
			if not groups.has(category): groups[category] = pool(d,kind)
			var ids: Array = groups[category]
			if id == BELL:
				ids = ["dernier_office"] if "dernier_office" in ids else []
				r.variants = [{"id":"office_noye","facts":["appel_repondu"],"priority":1}]
			elif kind == "boss":
				ids = [boss] if boss in ids else []
			if ids.is_empty(): return {"error":"Aucune rencontre autorisée pour "+id}
			r.base = E.choose(ids,n,"abbey/"+id)
	return {"version":version,"catalog":catalog,
		"seed":str(n),"world":1,"boss":boss,"rooms":rooms,"fallback":fallback}

static func legacy(n: int) -> Dictionary:
	var rooms := {}
	var boss: String = data.bosses[local_seed(n,"boss") % data.bosses.size()]
	var swap_early := local_seed(n,"scene","early") % 2
	var swap_late := local_seed(n,"scene","late") % 2
	var scenes := {2:"well",3:["meal","vigil"][swap_early],6:["vigil","meal"][swap_early],
		9:["stone","candles"][swap_late],12:["candles","stone"][swap_late],13:"ferry"}
	for depth in RANKS.size():
		var kinds: Array = RANKS[depth].duplicate()
		if depth not in [2,8] and local_seed(n,"category",str(depth)) % 2:
			kinds.reverse()
		# Deux voies continues. Une diagonale ajoute une convergence sans croisement.
		var bridge := local_seed(n,"edges",str(depth)) % 2
		for lane in kinds.size():
			var id := str(depth) + ("a" if lane == 0 else "b")
			var kind: String = kinds[lane]
			var edges := []
			if depth < 14:
				for dest in 2:
					if lane == dest or lane == bridge or depth in [0,1,6]:
						edges.append(str(depth+1)+("a" if dest == 0 else "b"))
				if depth == 4:
					edges.append(SECRET)
			elif depth == 14:
				edges.append(END)
			var room := {"depth":depth,"kind":kind,"edges":edges}
			if kind == "event":
				room.scene = scenes[depth]
			elif kind in ["combat","elite","mini","boss"]:
				var ids := pool(depth,kind)
				if id == BELL:
					ids = ids.filter(func(key): return key == "dernier_office")
					room.variants = [{"id":"office_noye","facts":["appel_repondu"],"priority":1}]
				elif kind == "boss":
					ids = ids.filter(func(key): return key == boss)
				if ids.is_empty():
					return {"error":"Aucune rencontre autorisée pour " + id}
				room.base = E.choose(ids,n,"abbey/"+id)
			rooms[id] = room
	rooms[SECRET] = {"depth":5,"kind":"event","scene":"chapel","edges":["6a","6b"]}
	return {"version":1,"catalog":data.version,"seed":str(n),"world":1,"boss":boss,"rooms":rooms}

static func exits(world: Dictionary, id: String, facts: Array) -> Array:
	var edges: Array = world.rooms[id].edges.duplicate()
	if "corde_coupee" not in facts:
		edges.erase(SECRET)
	return edges

static func horizon(world: Dictionary, id: String, facts: Array, distance := 3) -> Array:
	var ranks := []
	var frontier := [id]
	for i in distance:
		var next := []
		for source in frontier:
			for dest in exits(world,source,facts):
				if dest not in next:
					next.append(dest)
		if next.is_empty():
			break
		next.sort()
		ranks.append(next)
		frontier = next
	return ranks

static func reaches_bell(world: Dictionary, id: String, facts: Array) -> bool:
	if id == BELL:
		return true
	var distance: int = world.rooms[BELL].depth-world.rooms[id].depth
	if distance <= 0:
		return false
	var ranks := horizon(world,id,facts,distance)
	return not ranks.is_empty() and BELL in ranks.back()

static func allows_event(scene: String, depth: int, facts: Array) -> bool:
	if scene == "confessional": return depth == 10
	if scene == "votive": return depth == 14
	var event: Dictionary = data.events[scene]
	return segment(depth) in event.segments and "event" in event.places \
		and event.requires.all(func(key): return key in facts) and not event.excludes.any(func(key): return key in facts)

static func encounter(room: Dictionary, facts: Array, previous := "") -> String:
	var chosen: String = room.base
	if chosen == previous and room.has("alternate"):
		return room.alternate
	var priority := 0
	for variant in room.get("variants",[]):
		if variant.priority > priority and variant.facts.all(func(f): return f in facts):
			if variant.id == "drowned_bell" or variant.id in pool(room.depth,room.kind,facts,"quest"):
				chosen = variant.id
				priority = variant.priority
	return chosen

static func offers(n: int, id: String, order: Array) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = local_seed(n,"reward",id)
	var options := []
	for key in order:
		if key not in options:
			options.append(key)
	var cards := []
	while cards.size() < 3 and not options.is_empty():
		cards.append(options.pop_at(rng.randi_range(0,options.size()-1)))
	return cards
