extends SceneTree

const Events = preload("res://tests/event_world_checks.gd")
const World = Events.World
const T = World.T
const M = World.M
const J = World.J

# Attentes indépendantes des constantes du moteur. Le beffroi 8a est réservé.
const PERCENT = {4:70,5:90,7:40,8:55,9:70,10:85}
const HARD = ["bound_copy","wax_office","hound_keeper","grave_watch"]
const DELAYED = ["grave_pack","bound_choir"]

func _initialize() -> void:
	var path := "user://tests/progression_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	quit(0 if OS.is_debug_build() and check(path) else 1)

static func check(path: String) -> bool:
	assert(M.VERSION == 9 and not M.supports({"version":7,"catalog":5}))
	assert(not M.supports({"version":6,"catalog":6}) and M.generate(1,M.VERSION + 1).has("error"))
	assert(not M.supports({"version":8,"catalog":6}) and not M.supports({"version":7,"catalog":7}))
	var counts := {}
	var groups := {}
	for area in ["early","middle","late"]:
		groups[area] = M.E.abbey.pools[area].merged(M.Roster.EXTRA[area])
	for n in range(1,1001):
		var old := M.generate(n,6)
		var w := M.generate(n,7)
		var current := M.generate(n,8)
		assert(current.version == 8 and current.catalog == 7 and M.supports(current))
		# Pour une même graine, la v8 modifie les combats mais aucun tirage de carte.
		var expected := w.duplicate()
		expected.version = 8
		expected.catalog = 7
		assert(current == expected,str(n))
		assert(w.version == 7 and w.catalog == 6 and M.supports(w))
		assert(w.boss == old.boss and w.fallback == old.fallback and w.rooms.size() == old.rooms.size(),str(n))
		if n <= 3:
			var state := {"world":old,"path":[M.START],"facts":[]}
			var snapshot := World.MapProjection.snapshot(state)
			state.world = w
			assert(snapshot == World.MapProjection.snapshot(state))
		for id in old.rooms:
			var r: Dictionary = w.rooms[id]
			var d: int = r.depth
			if d in [6,14]: assert(r.kind != "combat",str(n," ",id))
			if d <= 3 or r.kind != "combat" or id == M.BELL:
				assert(r == old.rooms[id],str(n," ",id))
				continue
			# Seuls le tirage de base et son alternative peuvent varier.
			var projected := r.duplicate()
			assert(projected.erase("alternate"))
			projected.base = old.rooms[id].base
			assert(projected == old.rooms[id],str(n," ",id))
			var pool: Dictionary = groups[M.segment(d)]
			assert(pool.has(r.base) and pool.has(r.alternate))
			assert(M.E.group(r.base).positions != M.E.group(r.alternate).positions)
			if d == 11: assert(r.base not in DELAYED and r.alternate not in DELAYED)
			if d > 11: assert(r.base == old.rooms[id].base)
			if not counts.has(d): counts[d] = {}
			counts[d][r.base] = counts[d].get(r.base,0)+1
			if d <= 5:
				assert(M.E.group(r.base).positions.size() == M.E.group(r.alternate).positions.size())
			elif d <= 10:
				assert((r.base in HARD) == (r.alternate in HARD))
		assert(paths(w),str(n))
		assert(w == M.generate(n,7),str(n))
	assert(distribution(counts,groups))
	assert(replay(path))
	print("OK / Courbe 3a.5b.2a · 1 000 graines, emplacements, chemins, tirages figés et reprises")
	return true

static func distribution(counts: Dictionary, groups: Dictionary) -> bool:
	for d in range(4,15):
		# Le graphe v6 ne contient aucune salle de combat ordinaire à ces rangs.
		if d in [6,14]:
			assert(not counts.has(d))
			continue
		assert(counts.has(d),str(d))
		if d in [12,13]:
			assert(counts[d].has_all(DELAYED),str(d))
			print("Rang ",d," · La curée ",counts[d].grave_pack," · Les voix captives ",counts[d].bound_choir)
		var pool: Dictionary = groups[M.segment(d)].duplicate()
		if d == 11:
			for id in DELAYED: pool.erase(id)
		assert(counts[d].size() == pool.size() and counts[d].has_all(pool.keys()),str(d))
		var total := 0
		var selected := 0
		for id in counts[d]:
			total += counts[d][id]
			if (d <= 5 and M.E.group(id).positions.size() == 2) or id in HARD:
				selected += counts[d][id]
		if PERCENT.has(d):
			var p: float = PERCENT[d] / 100.0
			print("Rang ",d," · attendu ",PERCENT[d]," % · observé ",selected,"/",total)
			assert(absf(selected-total*p) <= 4.0*sqrt(total*p*(1.0-p)),str(d))
		else:
			# Le groupe à cinq conserve son poids de 1 contre 10 par autre formation.
			var p := 1.0 / (1 + 10 * (pool.size()-1))
			assert(absf(counts[d].last_rites-total*p) <= 4.0*sqrt(total*p*(1.0-p)),str(d))
	return true

# Deux parcours donnant le même dernier groupe ordinaire sont équivalents
# pour le prochain tirage. Inclure aussi la voie secrète et les deux issues
# du beffroi, même si une condition de quête bloque l'une de ces variantes.
static func paths(w: Dictionary) -> bool:
	var layers := []
	for d in 16: layers.append([])
	for id in w.rooms: layers[w.rooms[id].depth].append(id)
	var arrivals := {M.START:{"":true}}
	for layer in layers:
		for id in layer:
			var r: Dictionary = w.rooms[id]
			var last: Dictionary = arrivals[id]
			var outgoing := last
			if r.kind == "combat":
				outgoing = {}
				for previous in last:
					var actual := M.encounter(r,[],previous)
					if r.depth >= 4: assert(actual != previous,str(w.seed," ",id))
					assert(actual == (r.alternate if previous == r.base and r.depth >= 4 else r.base))
					outgoing[actual] = true
					if id == M.BELL:
						assert(M.encounter(r,["appel_repondu"],previous) == "drowned_bell")
						outgoing[previous] = true
			for child in r.edges:
				if not arrivals.has(child): arrivals[child] = {}
				arrivals[child].merge(outgoing)
	return arrivals.has(M.END)

# Rechercher une vraie répétition de tirage de base malgré une élite
# intercalée. Le chemin évite le secret et ignore le puits lors du rejeu.
static func route(w: Dictionary) -> Array:
	var frontier := [{"id":M.START,"previous":"","elite":false,"steps":[]}]
	while not frontier.is_empty():
		var cursor: Dictionary = frontier.pop_front()
		for id in w.rooms[cursor.id].edges:
			if id in [M.SECRET,M.END]: continue
			var r: Dictionary = w.rooms[id]
			var steps: Array = cursor.steps+[id]
			var previous: String = cursor.previous
			var elite: bool = cursor.elite or r.kind == "elite"
			if r.kind == "combat":
				if elite and r.base == previous: return steps
				previous = M.encounter(r,[],previous)
				elite = false
			frontier.append({"id":id,"previous":previous,"elite":elite,"steps":steps})
	return []

static func replay(path: String) -> bool:
	for n in range(1,101):
		var steps := route(M.generate(n,8))
		if steps.is_empty(): continue
		var options := T.Rules.generate(n)
		var j := J.new(T.Store.Chronicle.new())
		assert(j.start(T.Rules.start(n,options.classes[2],options.artifacts[1]),7,true))
		for id in steps.slice(0,-1):
			if j.state.world.rooms[id].kind == "elite":
				assert(j.travel(id) and World.clear_fight(j) and j.claim_elite("",true))
			else:
				assert(Events.advance(j,id))
		var loaded := T.reload_run(j,path)
		var dest: String = steps.back()
		assert(j.travel(dest) and loaded.travel(dest))
		assert(j.visit.encounter == j.room.alternate and j.visit.encounter != j.room.base)
		assert(j.fight.formation.initial == M.E.group(j.room.alternate).positions)
		assert(j.fight.snapshot() == loaded.fight.snapshot())
		loaded = T.reload_run(loaded,path)
		assert(World.clear_fight(j) and World.clear_fight(loaded))
		assert(j.visit.loot == loaded.visit.loot and j.visit.offers == loaded.visit.offers)
		assert(loaded.reward("") and not loaded.reward(""))
		loaded = T.reload_run(loaded,path)
		assert(loaded.visit.encounter == j.room.alternate and loaded.book.history.back().adventure_version == 7)
		var bad := loaded.state.duplicate(true)
		bad.visits[dest].encounter = j.room.base
		assert(not J.valid(bad,loaded.book.history.back(),loaded.book.active))
		print("Variante après élite · graine ",n," · ",steps," · ",j.room.base," → ",j.room.alternate)
		return true
	return false
