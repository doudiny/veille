extends SceneTree

const J = preload("res://src/journey.gd")
const M = J.Map
const Store = preload("res://src/profile_store.gd")
const Rules = Store.Rules
const C = J.C

func _initialize() -> void:
	if not OS.is_debug_build():
		quit(1)
		return
	var args := OS.get_cmdline_user_args()
	if args.size() == 2 and args[0].is_valid_int() and args[1].is_valid_int():
		quit(0 if restart("user://tests/map_restart_"+args[0],int(args[1])) else 1)
		return
	quit(0 if check("user://tests/map_%d" % OS.get_process_id()) else 1)

static func restart(path: String, phase: int) -> bool:
	var disk := Store.new(path)
	var j := J.new(disk.load_profile())
	assert(not disk.locked)
	if phase == 0:
		var options := Rules.generate(2)
		assert(j.start(Rules.start(2,options.classes[1],options.artifacts[1]),1))
	else:
		j.resume()
	match phase:
		1:
			assert(j.state.mode == "map" and j.travel("1b"))
			assert(j.fight.end_turn() and j.record())
		2:
			assert(j.state.mode == "combat" and j.fight.formation.phase and finish_room(j))
		3:
			assert(j.state.mode == "reward" and j.reward(j.visit.offers[0]) and j.travel("2a"))
		4:
			assert(j.state.mode == "scene" and j.choose(1))
		5:
			assert(j.state.mode == "map" and j.state.facts == ["corde_coupee"])
			assert(j.state.gold == j.state.visits["1b"].loot.gold and j.state.gold in range(10,16))
			assert(j.book.active.deck.instances.size() == 11 and j.book.history.size() == 1)
			assert(M.SECRET in M.horizon(j.state.world,M.WELL,j.state.facts).back())
	assert(disk.save(j.book))
	print("OK / Processus ",phase," · ",j.state.mode," · ",j.state.path)
	return true

static func start(n: int, hero: int, version := 1) -> J:
	var choices := Rules.generate(n)
	var j := J.new(Store.Chronicle.new())
	assert(j.start(Rules.start(n,choices.classes[hero],choices.artifacts[1]),version))
	return j

static func reload_run(j: J, path: String) -> J:
	var disk := Store.new(path)
	assert(disk.save(j.book))
	var book := disk.load_profile()
	assert(not disk.locked and book.document() == j.book.document(),disk.notice)
	var loaded := J.new(book)
	loaded.resume()
	if j.state.mode == "combat":
		assert(loaded.fight.snapshot() == j.fight.snapshot())
	return loaded

static func graph() -> bool:
	var bosses := {}
	var signatures := {}
	var lo := 16
	var hi := 0
	var mean := 0.0
	for n in range(1,1001):
		var world := M.generate(n,1)
		assert(world == M.generate(n,1) and not world.has("error"))
		if not bosses.has(world.boss):
			bosses[world.boss] = n
		var rooms: Dictionary = world.rooms
		var stats := {M.START:[0,0,0.0,1,[]]}
		var edges := []
		# Deux distributions de chemins, selon le passage ou non au puits.
		var paths := {M.START:{"0:0":1}}
		for d in 16:
			for id in rooms:
				var r: Dictionary = rooms[id]
				if r.depth != d: continue
				assert(stats.has(id) and r.edges.size() <= 3 and r.edges.is_empty() == (d == 15))
				edges.append(r.edges)
				if r.has("base"):
					assert(r.base in M.pool(d,r.kind))
				var from: Array = stats[id]
				for dest in r.edges:
					var target: Dictionary = rooms[dest]
					assert(target.depth == d+1)
					var event := int(target.kind == "event")
					if not paths.has(dest): paths[dest] = {}
					for pair in paths[id]:
						if dest == M.SECRET and pair[0] != "1": continue
						var key := "%d:%d" % [int(dest == M.WELL or pair[0] == "1"),int(pair.substr(2))+event]
						paths[dest][key] = paths[dest].get(key,0)+paths[id][pair]
					if not stats.has(dest):
						stats[dest] = [16,0,0.0,0,[]]
					var to: Array = stats[dest]
					to[0] = mini(to[0],from[0]+event)
					to[1] = maxi(to[1],from[1]+event)
					to[2] += from[2]+from[3]*event
					to[3] += from[3]
					for key in from[4]:
						if key not in to[4]: to[4].append(key)
					if event:
						assert(target.scene not in from[4] and M.segment(d+1) in M.data.events[target.scene].segments)
						to[4].append(target.scene)
		signatures[edges.hash()] = true
		var result: Array = stats[M.END]
		lo = mini(lo,result[0])
		hi = maxi(hi,result[1])
		var total := 0.0
		var count := 0
		for pair in paths[M.END]:
			total += paths[M.END][pair]*int(pair.substr(2))
			count += paths[M.END][pair]
		mean += total/count
		assert(M.reaches_bell(world,M.WELL,[]))
		for id in ["0a","1b","11a","12b","14a"]:
			var window := M.horizon(world,id,[])
			var depth: int = rooms[id].depth
			assert(window.size() == mini(3,15-depth))
			assert((M.END in window.back()) == (depth>=12))
			var front := [id]
			for rank in window:
				var expected := []
				for source in front:
					for dest in rooms[source].edges:
						if dest != M.SECRET and dest not in expected: expected.append(dest)
				expected.sort()
				assert(rank == expected)
				front = rank
	assert(bosses.size() == 3 and signatures.size() > 20)
	print("Carte ",bosses," · tracés ",signatures.size()," · événements ",lo," / ",mean/1000," / ",hi)
	return true

static func check(path: String) -> bool:
	assert(graph() and independence(path))
	for h in 3:
		var j := start(2,h)
		j = reload_run(j,path)
		var first: String = "1a" if j.state.world.rooms["1a"].kind == "combat" else "1b"
		assert(j.travel(first) and j.state.mode == "combat")
		j = reload_run(j,path)
		assert(j.fight.end_turn() and j.record())
		j = reload_run(j,path)
	for hero in 3:
		assert(route(hero,hero,path))
	assert(route(2,3,path) and route(2,4,path))
	assert(route(2,1,path,1) and route(2,0,path,5))
	print("OK / Carte et reprise")
	for hero in 3:
		assert(route(hero,hero,path,2,2))
	assert(route(2,3,path,2,2) and route(2,4,path,2,2))
	assert(route(2,1,path,1,2) and route(2,0,path,5,2))
	print("OK / Abbaye élargie, brouillard, quête et chemin secret")
	return true

static func target(j: J, branch: int) -> String:
	var dests := j.exits()
	var depth: int = j.state.path.size()
	if j.state.world.version == 2 and depth <= 8:
		if depth == 2 and branch == 4: return "2b"
		if depth == 4 and branch == 1: return "4b"
		if depth == 5 and branch == 1: return M.SECRET
		if depth == 8 and branch == 3: return "8b"
		return dests.front()
	if depth == 2: return "2b" if branch == 4 else M.WELL
	if M.SECRET in dests: return M.SECRET
	if depth == 7:
		for id in dests:
			if M.BELL in j.state.world.rooms[id].edges and (branch != 3 or "8b" in j.state.world.rooms[id].edges):
				return id
	if depth == 8: return "8b" if branch == 3 else M.BELL
	for kind in ["sanctuary","rest","event","merchant","combat","elite"]:
		for id in dests:
			if j.state.world.rooms[id].kind == kind: return id
	return dests.front()

static func turn(f: C) -> bool:
	if f.formation.phase: return f.advance_enemy()
	var id: String = f.living_targets().front()
	for unit in f.formation.units:
		if unit.hp > 0 and unit.model == "ash_sister": id = unit.id
	if not f.choice.is_empty():
		return f.choose_rogue(f.choice.options.back())
	if not f.casting.choice.is_empty():
		match f.casting.choice.kind:
			"target": return f.choose_target(id)
			"duality": return f.choose_card(0)
			"accelerate": return f.choose_card(f.casting.entries.front().instance_id)
			"memory": return f.choose_card(f.discard.back())
			"discard": return f.choose_card(f.hand.back())
			_: return false
	var best := -1
	var score := 0
	for card in f.hand:
		var p := f.preview(card,id)
		if not p.reason.is_empty() or p.has("focus"): continue
		var value: int = p.damage*3+p.block+(20 if p.has("next_attack") else 0)
		if value > score:
			score = value
			best = card
	if best == -1: return f.end_turn()
	return f.play(best,id if f.model_for(best).target == "single_enemy" else "")

static func route(hero: int, branch: int, path: String, seed_value := 2, version := 1) -> bool:
	var j := start(seed_value,hero,version)
	var world: Dictionary = j.state.world.duplicate(true)
	var cards := 10
	for depth in range(1,16):
		if version == 2:
			assert(projection(j))
		var dest := target(j,branch)
		var notes: Array = j.state.journal.duplicate()
		assert(not j.travel("0a") and j.travel(dest))
		if depth == 8 and branch == 3:
			assert(j.state.quest == "abandoned" and j.state.journal == notes)
			j.state.journal.append("Le sentier du beffroi est désormais hors d’atteinte.")
			j = reload_run(j,path)
			assert(j.state.quest == "abandoned" and j.state.journal == notes)
		if j.state.mode == "scene":
			if depth == 2 and branch == 3:
				j.visit.options[0].note += " Chercher le beffroi."
			j = reload_run(j,path)
			var choice := branch if depth == 2 and branch < 3 else 0
			assert(j.choose(choice) and not j.choose(choice))
			if depth == 2:
				assert("beffroi" not in j.state.journal.back())
				if branch == 3:
					j.state.journal[-1] += " Chercher le beffroi."
				assert((M.SECRET in M.horizon(world,dest,j.state.facts).back()) == (branch == 1))
				j = reload_run(j,path)
				assert("beffroi" not in j.state.journal.back())
		elif j.state.mode == "combat":
			if depth == 8:
				assert((j.visit.encounter == "office_noye") == (branch in [0,3] and dest == M.BELL))
			for i in 200:
				if j.state.mode != "combat": break
				assert(turn(j.fight) and j.record())
			if depth == 15: break
			if j.room.kind in ["elite","mini"]:
				assert(j.state.mode == "map" and j.visit.loot.paid and not j.visit.has("offers"))
			else:
				assert(j.state.mode == "reward",str(j.state.path))
				j = reload_run(j,path)
				var card: String = j.visit.offers[0]
				assert(j.reward(card) and not j.reward(card))
				cards += 1
			assert(j.book.active.deck.instances.size() == cards)
		assert(j.state.world == world and j.state.mode == "map")
		if depth == 7 and j.state.quest == "open" and "8b" in j.exits():
			assert(not j.abandoned_by("8a") and j.abandoned_by("8b"))
		j = reload_run(j,path)
	print("Trajet ",hero," ",j.state.path," ",j.state.hp," PV ",j.state.gold," PO ",j.state.quest)
	assert(j.state.mode == "complete" and j.book.profile.started == 1 and j.book.active.is_empty())
	assert(j.state.quest == ["resolved","resolved","","abandoned",""][branch])
	assert(j.book.profile.victories == 0 and j.book.profile.duel_wins == 0)
	var disk := Store.new(path)
	assert(disk.save(j.book) and disk.load_profile().document() == j.book.document())
	return true

static func finish_room(j: J) -> bool:
	for i in 150:
		if j.state.mode != "combat": break
		assert(turn(j.fight) and j.record())
	return j.state.mode == "reward"

static func independence(path: String) -> bool:
	var direct := start(2,2)
	var delayed := start(2,2)
	var bypass := start(2,2)
	assert(direct.travel("1b") and delayed.travel("1b") and bypass.travel("1a"))
	for i in 3:
		assert(delayed.fight.end_turn() and delayed.record())
		while delayed.fight.formation.phase:
			assert(delayed.fight.advance_enemy() and delayed.record())
	for i in 20:
		delayed.fight._roll(50)
	assert(finish_room(direct) and finish_room(delayed))
	assert(delayed.fight.turn > direct.fight.turn and direct.visit.offers == delayed.visit.offers)
	assert(delayed.visit.loot == direct.visit.loot)
	assert(direct.reward("") and delayed.reward("") and bypass.choose(0))
	for j in [direct,delayed,bypass]:
		assert(j.travel("2b") and finish_room(j))
		assert(j.visit.offers == direct.visit.offers and j.state.world == direct.state.world)
		assert(j.visit.loot == direct.visit.loot)
	assert(M.pool(1,"combat",["appel_repondu"],"quest").is_empty())
	assert(M.pool(8,"combat",[],"quest").is_empty() and M.danger("derniere_procession") == 14)
	var goblin := start(9,0)
	assert(goblin.state.gold == 40)
	var first := "1a" if goblin.state.world.rooms["1a"].kind == "combat" else "1b"
	assert(goblin.travel(first) and finish_room(goblin) and goblin.reward(""))
	var gold: int = goblin.state.gold
	assert(goblin.travel("2b") and goblin.fight.gold == gold)
	var book := Store.Chronicle.new()
	for i in 5:
		var doomed := J.new(book)
		assert(doomed.start(direct.run,1) and doomed.travel("1b"))
		doomed.fight.sacrifice(999)
		assert(doomed.record() and not doomed.record() and book.profile.deaths == i+1)
	var disk := Store.new(path)
	assert(book.profile.events.is_empty() and book.profile.unlocks.is_empty())
	assert(disk.save(book) and disk.load_profile().document() == book.document())
	return true

static func projection(j: J) -> bool:
	var before: Dictionary = j.state.duplicate(true)
	var model := preload("res://src/abbey_projection.gd").snapshot(j.state)
	var legacy: bool = j.state.world.version < 3
	assert(model.legacy_mini == legacy and model.legend.has("miniboss") == legacy)
	var shown := []
	for rank in M.horizon(j.state.world,j.state.path.back(),j.state.facts,4):
		shown.append_array(rank)
	var ids := []
	for node in model.nodes:
		ids.append(node.id)
		assert(node.x >= 0 and node.x <= 1 and node.is_read_only())
		assert((node.state == "available") == (node.id in j.exits()))
		if node.icon == "elite":
			assert(node.label == "Élite" and not node.has("hint"))
		if node.id == M.END:
			assert(node.icon == "boss" and node.label == model.boss_label)
		elif node.id in shown and node.rank == model.step+4:
			assert(node.state == "visible" and node.icon != "unknown")
			assert(node.label == M.TYPES[j.state.world.rooms[node.id].kind] and not node.has("hint"))
		elif node.id not in shown and node.id not in j.state.path:
			assert(node.icon == "unknown" and node.label == "" and not node.has("hint"))
		else: assert(node.icon != "unknown")
	assert((M.SECRET in ids) == (M.SECRET in shown or M.SECRET in j.state.path))
	assert(model.legend.has("secret") == (M.SECRET in ids))
	for link in model.edges:
		assert(link.from in ids and link.to in ids and link.is_read_only())
	assert(ids.size() == j.state.world.rooms.size()-int(M.SECRET not in ids))
	return before == j.state
