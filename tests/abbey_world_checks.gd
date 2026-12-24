extends SceneTree

const T = preload("res://tests/map_checks.gd")
const Bestiary = preload("res://tests/bestiary_checks.gd")
const Choir = preload("res://tests/choir_checks.gd")
const MapProjection = preload("res://src/abbey_projection.gd")
const J = T.J
const M = T.M
const C = T.C
const S = C.Statuses
const BOSS = "great_ringer"
const EARLY = ["watcher","bell_ringer","pit_hound","penitent","undertaker"]
const CLOISTER = ["ash_sister","bearer","chain_monk","wax_child"]
const ELITES = {"executioner":[4,9],"prior":[6,13]}
const ELITES_V4 = {"executioner":[4,9],"prior":[6,13],"matron":[5,11],"name_devourer":[8,14],"twins":[10,14]}
const NEW_MODELS = {"mourner":1,"blind_copyist":6,"choir_knight":11,"confessor":11,"headless_saint":11,"dissonant_cantor":11}
const OLD_FINALS = {1:"derniere_procession",2:"les_fideles",5:"cortege_silencieux"}

func _initialize() -> void:
	if not OS.is_debug_build():
		quit(1)
		return
	quit(0 if check("user://tests/abbey_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]) else 1)

static func check(directory: String) -> bool:
	assert(M.VERSION == 8 and graphs())
	var path := directory.path_join("reprise")
	for version in [1,2]:
		assert(legacy(version,path))
	for hero in 3:
		assert(payment(hero,path))
	assert(quest(path) and groups(path))
	for elite in ELITES:
		assert(special(elite,path))
	assert(finale(path))
	print("OK / Abbaye 3a.1 · v1/v2, offres, primes, quête, groupe, élites, Grand Sonneur et reprises")
	return true

# Pour chaque salle, les masques résument TOUS les itinéraires qui la rejoignent.
# Les cinq premiers bits identifient les élites. Le bit 32 réserve l'accès secret aux chemins qui passent par le puits.
static func paths(world: Dictionary, totals: Dictionary) -> bool:
	var rooms: Dictionary = world.rooms
	var layers := []
	for depth in 16: layers.append([])
	for id in rooms: layers[rooms[id].depth].append(id)
	var arrivals := {M.START:{0:1}}
	var elites := {}
	for layer in layers:
		for id in layer:
			assert(arrivals.has(id),str(world.seed," ",id))
			var r: Dictionary = rooms[id]
			assert((r.kind == "boss") == (id == M.END))
			assert(r.kind in ["combat","event","sanctuary","rest","merchant","elite","boss"])
			assert(r.has("base") == (r.kind in ["combat","elite","boss"]))
			if r.has("base"):
				assert(composition(id,r,totals,world.version),str(world.seed," ",id))
				if r.kind == "elite":
					assert(not elites.has(r.base),str(world.seed," ",id," ",r.base))
					elites[r.base] = r.depth
			for dest in r.edges:
				var next: Dictionary = rooms[dest]
				var bit := 0
				if next.kind == "elite":
					assert(r.kind != "elite",str(world.seed," ",id," ",dest))
					assert(ELITES_V4.has(next.base))
					bit = 1 << ELITES_V4.keys().find(next.base)
				if dest == M.WELL: bit = 32
				if not arrivals.has(dest): arrivals[dest] = {}
				var counts: Dictionary = arrivals[dest]
				for mask in arrivals[id]:
					if dest == M.SECRET and not (mask & 32): continue
					assert((mask & bit) == 0,str(world.seed," ",dest," ",mask))
					counts[mask | bit] = counts.get(mask | bit,0)+arrivals[id][mask]
	assert(elites.size() == (3 if world.version >= 4 else 2),world.seed)
	var safe := 0
	for mask in arrivals[M.END]:
		var count: int = arrivals[M.END][mask]
		totals.routes += count
		if (mask & 31) == 0: safe += count
	assert(safe > 0,world.seed)
	totals.safe += safe
	return true

static func composition(id: String, room: Dictionary, totals: Dictionary, version: int) -> bool:
	var d: int = room.depth
	var key: String = room.base
	var pos: Array = M.E.group(key).positions
	assert(M.encounter(room,[]) == key)
	if room.kind == "elite":
		var table := ELITES_V4 if version >= 4 else ELITES
		assert(table.has(key) and pos == Choir.GROUPS.get(key,[key]))
		assert(d >= table[key][0] and d <= table[key][1])
		totals.elites[key] = totals.elites.get(key,0)+1
	elif room.kind == "boss":
		assert(id == M.END and d == 15 and pos == [key])
		assert(key in M.BOSSES if version == 6 else key == BOSS)
	else:
		assert(room.kind == "combat" and d in range(1,15))
		var area := M.segment(d)
		var allowed: Array = [1] if d <= 2 else [1,2] if d <= 5 else [2,3] if d <= 10 else [2,3,4,5]
		assert(pos.size() in allowed,str(id," ",pos))
		totals.sizes[area][pos.size()] += 1
		for model in pos:
			if version >= 4 and model in NEW_MODELS:
				assert(d >= NEW_MODELS[model] and pos.count("dissonant_cantor") <= 1)
			else:
				assert(model in EARLY or (d > 5 and model in CLOISTER))
			totals.models[area][model] = totals.models[area].get(model,0)+1
		if id == M.BELL:
			assert(pos.size() == 2 and "bell_ringer" in pos)
			assert(M.encounter(room,["appel_repondu"]) == ("drowned_bell" if version >= 5 else "office_noye"))
			assert(M.encounter(room,["corde_coupee"]) == key)
		else:
			assert(M.encounter(room,["appel_repondu"]) == key)
	return true

static func graphs(version := 3) -> bool:
	var bosses := {}
	var rng := RandomNumberGenerator.new()
	var totals := {"models":{"early":{},"middle":{},"late":{}},"elites":{},"routes":0,"safe":0,
		"sizes":{"early":[0,0,0,0,0,0],"middle":[0,0,0,0,0,0],"late":[0,0,0,0,0,0]}}
	for n in range(1,1001):
		var w := M.generate(n) if version == M.VERSION else M.generate(n,version)
		assert(not w.has("error") and w.version == version and w.catalog == version-1,str(n))
		assert(w.boss == w.rooms[M.END].base)
		if version == 6:
			rng.seed = M.local_seed(n,"final_v6")
			assert(w.boss == M.BOSSES[rng.randi_range(0,2)],str(n))
			bosses[w.boss] = bosses.get(w.boss,0)+1
			# Même graphe, mêmes événements, mêmes adversaires jusqu’au sommet.
			var previous := M.generate(n,5)
			assert(previous.boss == BOSS and previous.rooms[M.END].base == BOSS)
			previous.rooms[M.END].base = w.boss
			assert(previous.rooms == w.rooms,str(n))
		else:
			assert(w.boss == BOSS,str(n))
		assert(w == M.generate(n,version) and M.Routes.valid(w.rooms),str(n))
		assert(w.rooms[M.START].edges == ["1a","1c","1e","1g"])
		assert(M.reaches_bell(w,M.WELL,[]) and M.reaches_bell(w,M.SECRET,["corde_coupee"]))
		assert(M.SECRET not in M.horizon(w,M.WELL,[]).back())
		assert(M.SECRET in M.horizon(w,M.WELL,["corde_coupee"]).back())
		assert(paths(w,totals),str(n))
		# Toutes les voies sont ouvertes depuis le départ. Seuls les quatre
		# premiers rangs et le sommet peuvent divulguer une destination.
		var snapshot := MapProjection.snapshot({"world":w,"path":[M.START],"facts":[]})
		assert(snapshot.boss_label == M.E.group(w.boss).name and not snapshot.legacy_mini)
		if version < 6: assert("Grand Sonneur" in snapshot.boss_label)
		assert(not snapshot.legend.has("miniboss") and not snapshot.legend.has("secret"))
		for node in snapshot.nodes:
			assert(node.id != M.SECRET and node.icon != "miniboss")
			if node.id == M.END:
				assert(node.label == snapshot.boss_label and node.icon == "boss")
			elif node.rank == 4:
				assert(node.state == "visible" and node.icon != "unknown" and not node.has("hint"))
				assert(node.label == M.TYPES[w.rooms[node.id].kind])
			elif node.rank > 4:
				assert(node.state == "fog" and node.icon == "unknown" and node.label == "" and not node.has("hint"))
			else:
				assert(node.icon != "unknown" and (node.state == "available") == (node.rank == 1))
	assert(totals.models.early.has_all(EARLY) and totals.models.middle.has_all(CLOISTER))
	assert(totals.elites.has_all(ELITES.keys()) and totals.sizes.late[5] > 0)
	if version >= 4:
		for model in NEW_MODELS:
			assert(totals.models[M.segment(NEW_MODELS[model])].has(model),model)
		assert(totals.elites.has_all(ELITES_V4.keys()))
	if version == 6:
		assert(bosses.size() == 3 and bosses.has_all(M.BOSSES))
		print("Finales v6 · graines 1–1000 · 1/3 attendu par boss · observé ",bosses)
	print("OK / Abbaye ",{3:"3a.1",4:"3a.2",5:"3a.3",6:"3a.4"}[version]," · graines 1–1000 · groupes par effectif de 0 à 5 et chemins ",totals)
	return true

# Les préparations de seuil et de reprise accélèrent seulement les combats
# intermédiaires. La simulation de difficulté joue chaque carte normalement.
static func clear_fight(j: J) -> bool:
	var f := j.fight
	for target in f.living_targets():
		f.focus = f.formation.find(target)
		f._hit(S.ENEMY,999,S.CARD,S.PLAYER)
	return f.outcome == C.Outcome.VICTORY and j.record()

# Trouver un itinéraire réel, sans emprunter la sacristie avant découverte.
static func reach(j: J, destination: String, answer := 2) -> bool:
	var rooms: Dictionary = j.state.world.rooms
	var here: String = j.state.path.back()
	var routes := {here:[]}
	var queue := [here]
	while not queue.is_empty() and not routes.has(destination):
		var id: String = queue.pop_front()
		for child in rooms[id].edges:
			if routes.has(child) or child == M.SECRET: continue
			routes[child] = routes[id]+[child]
			queue.append(child)
	if not routes.has(destination): return false
	for id in routes[destination]:
		if id == destination: return id in j.exits()
		assert(j.travel(id))
		if j.state.mode == "combat":
			assert(clear_fight(j))
			if j.state.mode == "reward": assert(j.reward(""))
		else:
			assert(j.choose(answer if id == M.WELL else 0))
		assert(j.state.mode == "map")
	return false

# Utilisé aussi pour les captures aux trois résolutions. Les compositions
# sont recherchées sur de vraies graines, sans substitution d'adversaire.
static func locate(key: String, size := 0, version := 3) -> Dictionary:
	for n in range(1,1001):
		var world := M.generate(n,version)
		for id in world.rooms:
			var r: Dictionary = world.rooms[id]
			if size > 0:
				if r.kind != "combat" or M.E.group(r.base).positions.size() != size: continue
			elif r.get("base") != key:
				continue
			return {"seed":n,"id":id}
	return {}

static func legacy(version: int, path: String) -> bool:
	for n in OLD_FINALS:
		var j := T.start(n,2,version)
		assert(j.state.world.catalog == 1 and j.state.world.boss == OLD_FINALS[n])
		var mini_room: String = j.state.world.rooms.keys().filter(func(id):
			return j.state.world.rooms[id].kind == "mini").front()
		assert(reach(j,mini_room) and T.projection(j) and j.travel(mini_room))
		assert(j.visit.encounter == "derniere_procession" and j.fight.end_turn() and j.record())
		j = T.reload_run(j,path)
		assert(j.fight.formation.phase and Bestiary.Multi.finish(j.fight))
		var gold: int = j.state.gold
		assert(clear_fight(j) and j.state.mode == "map")
		j = T.reload_run(j,path)
		assert(j.visit.loot.category == "mini" and j.visit.loot.gold in range(30,46))
		assert(j.state.gold == gold+j.visit.loot.gold and not j.visit.has("offers"))
		assert(reach(j,M.END) and j.travel(M.END))
		j = T.reload_run(j,path)
		assert(j.visit.encounter == OLD_FINALS[n] and j.state.world.version == version)
		assert(j.fight.formation.initial == M.E.catalog.groups[OLD_FINALS[n]].positions)
		assert(clear_fight(j) and j.state.mode == "complete" and not j.visit.has("loot"))
	return true

# Même graine et même salle. La seconde victoire est retardée d'un tour
# avec fermeture entre les deux phases, puis l'offre est reprise deux fois.
static func payment(hero: int, path: String, version := 3) -> bool:
	var original := T.start(219,hero,version)
	var j := T.reload_run(original,path)
	assert(T.projection(j) and j.travel("1c") and original.travel("1c"))
	assert(j.fight.snapshot() == original.fight.snapshot())
	assert(j.fight.end_turn() and j.record())
	j = T.reload_run(j,path)
	assert(j.fight.formation.phase and Bestiary.Multi.finish(j.fight) and j.record())
	assert(j.fight.turn > original.fight.turn)
	for run in [original,j]:
		if hero == 0: run.fight.enemy_statuses.contract = {"value":2}
		assert(clear_fight(run) and run.state.mode == "reward")
	var before: Dictionary = original.visit.duplicate(true)
	var gold: int = original.state.gold
	j = T.reload_run(j,path)
	assert(before == j.visit and j.visit.offers.size() == 3 and not j.record())
	assert(j.visit.loot.paid and j.visit.loot.gold == 12 and j.visit.loot.fragment)
	assert(j.visit.loot.bounty == (10 if hero == 0 else 0))
	assert(j.visit.loot.source in M.E.group(j.visit.encounter).positions)
	assert(j.book.history.back().fragment_rolls == {"1c":j.visit.loot.source})
	assert(not j.reward("inconnue") and j.visit == before)
	j = T.reload_run(j,path)
	var card: String = before.offers[1]
	assert(j.state.gold == gold and j.reward(card) and not j.reward(card))
	j = T.reload_run(j,path)
	assert(j.state.gold == gold and j.book.active.deck.instances.size() == 11 and not j.reward(""))
	assert(j.book.active.deck.instances.back().card_id == card and j.visit.loot == before.loot)
	return true

static func quest(path: String, version := 3) -> bool:
	for answer in [0,1]:
		var j := T.start(2,2,version)
		assert(reach(j,M.WELL) and j.travel(M.WELL) and j.choose(answer))
		j = T.reload_run(j,path)
		assert(T.projection(j) and j.state.quest == "open")
		if answer == 1:
			assert(reach(j,"4b") and j.travel("4b"))
			if j.state.mode == "combat": assert(clear_fight(j))
			if j.state.mode == "reward": assert(j.reward(""))
			if j.state.mode == "scene": assert(j.choose(0))
			assert(j.travel(M.SECRET) and j.choose(1) and T.projection(j))
		assert(reach(j,M.BELL) and j.travel(M.BELL))
		j = T.reload_run(j,path)
		if answer == 0:
			assert(j.visit.encounter == "office_noye" and j.fight.formation.initial == ["drowned_ringer"])
		else:
			assert(j.fight.formation.initial.size() == 2 and "bell_ringer" in j.fight.formation.initial)
		assert(clear_fight(j) and j.visit.loot.category == "ordinary")
		j = T.reload_run(j,path)
		assert(j.state.quest == "resolved" and j.visit.revelation in j.state.journal)
		assert(j.reward("") and not j.reward(""))
	return true

static func groups(path: String, version := 3) -> bool:
	for size in range(2,6):
		var found := locate("",size,version)
		var j := T.start(found.seed,2,version)
		assert(reach(j,found.id) and j.travel(found.id))
		var f := j.fight
		var intentions := f.intentions()
		var before := f.snapshot().duplicate(true)
		assert(intentions.size() == size and f.living_targets().size() == size)
		for unit in f.formation.units:
			assert(intentions.has(unit.id) and not intentions[unit.id].is_empty())
			assert(unit.hp == Bestiary.LIFE.merged(Bestiary.HISTORY).merged(Choir.LIFE)[unit.model])
			for card in f.hand: f.preview(card,unit.id)
		assert(before == f.snapshot() and f.intentions() == intentions)
		assert(f.end_turn() and f.advance_enemy() and j.record())
		var loaded := T.reload_run(j,path)
		assert(loaded.fight.intentions() == f.intentions() and loaded.fight.formation.phase)
		assert(Bestiary.Multi.finish(f) and Bestiary.Multi.finish(loaded.fight))
		assert(loaded.fight.snapshot() == f.snapshot() and loaded.fight.metrics == f.metrics)
		print("Reprise du groupe de ",size," · ",found," · ",f.formation.initial)
	return true

static func special(key: String, path: String, version := 3) -> bool:
	var found := locate(key,0,version)
	var j := T.start(found.seed,2,version)
	assert(reach(j,found.id) and T.projection(j) and j.travel(found.id))
	var gold: int = j.state.gold
	var f := j.fight
	assert(f.focus.model == key and f.enemy_hp == Bestiary.LIFE[key])
	if key == "executioner":
		assert(Bestiary.step(f) and Bestiary.step(f))
		f._hit(S.ENEMY,19,S.CARD,S.PLAYER)
		assert(f.focus.ai.execution_damage == 19 and j.record())
		j = T.reload_run(j,path)
		f = j.fight
		assert(f.intentions().foe_1.damage == 27)
		f._hit(S.ENEMY,1,S.CARD,S.PLAYER)
		assert(f.intentions().foe_1.intent == "stagger" and j.record())
		j = T.reload_run(j,path)
		assert(j.fight.focus.ai.execution_damage == 20 and Bestiary.step(j.fight))
		assert(j.fight.focus.ai.intent == "recover" and j.fight.hp == j.state.hp)
	else:
		assert(f.energy == 3 and f.intentions(true).foe_1.end_loss == 6)
		assert(f.end_turn() and f.enemy_hp == 76 and j.record())
		j = T.reload_run(j,path)
		assert(Bestiary.Multi.finish(j.fight) and j.fight.energy == 2 and j.fight.enemy_hp == 76)
	assert(clear_fight(j) and j.state.mode == "map" and not j.record())
	var loot: Dictionary = j.visit.loot.duplicate(true)
	assert(loot.category == "elite" and loot.paid and loot.gold in range(20,31))
	assert(not loot.has("fragment") and not loot.has("slots") and not j.visit.has("offers"))
	j = T.reload_run(j,path)
	assert(j.visit.loot == loot and j.state.gold == gold+loot.gold and not j.reward(""))
	return true

static func finale(path: String, version := 3) -> bool:
	var j := T.start(2,2,version)
	assert(reach(j,M.END) and T.projection(j) and j.travel(M.END))
	var f := j.fight
	assert(f.formation.initial == [BOSS] and f.enemy_hp == 190 and f.next_bell(f.focus).damage == 6)
	assert(T.turn(f) and f.focus.ai.charges == 1 and j.record())
	j = T.reload_run(j,path)
	f = j.fight
	assert(f.next_bell(f.focus).damage == 8 and f.focus.ai.played)
	f._hit(S.ENEMY,f.enemy_hp-96,S.CARD,S.PLAYER)
	assert(not f.focus.ai.pending and f.enemy_hp == 96)
	f._hit(S.ENEMY,1,S.CARD,S.PLAYER)
	assert(f.intentions().foe_1.intent == "cracked" and j.record())
	j = T.reload_run(j,path)
	assert(j.fight.focus.ai.pending and j.fight.end_turn() and j.fight.advance_enemy() and j.record())
	j = T.reload_run(j,path)
	f = j.fight
	assert(f.focus.ai.phase == 2 and f.focus.ai.charges == 0 and Bestiary.Multi.finish(f))
	assert(f.next_bell(f.focus).damage == 9 and f.intentions().foe_1.hits == 4)
	var gold: int = j.state.gold
	assert(clear_fight(j) and j.state.mode == "complete" and not j.record())
	assert(j.state.gold == gold and not j.visit.has("loot") and j.book.active.is_empty())
	assert(j.book.profile.victories == 0 and j.book.profile.duel_wins == 0)
	assert(j.book.profile.unlocks.is_empty() and j.book.history.back().result == "world_test")
	var disk := T.Store.new(path)
	assert(disk.save(j.book) and disk.load_profile().document() == j.book.document())
	return true
