extends RefCounted

# Les parcours empruntent le graphe du jeu. Seuls les combats préparatoires
# sont abrégés. Les offres, dés, choix, paiements et clôtures sont réels.
const A = preload("res://src/artifact_rules.gd")
const Access = preload("res://tests/unlock_cases.gd")
const P = Access.P
const Loot = Access.Loot
const Events = Loot.Routes.Cases
const T = P.T
const Book = P.Book
const J = P.J
const R = J.Relics
const U = Access.U
const STARTERS = ["wax","bell","thread"]
const EXCLUSIVE = ["bronze_shard","forgotten_seal","broken_oath"]

static func all_ids() -> Array:
	var ids := STARTERS.duplicate()
	for tier in Loot.Expected: ids.append_array(tier)
	for tiers in Access.RELICS.values(): ids.append_array(tiers.values())
	ids.append_array(EXCLUSIVE)
	return ids

static func start(n: int, book: Book, hero_id := "warrior", selection := "", custom := false) -> J:
	var choices := P.Rules.generate_progression(n,book.profile)
	var hero: Dictionary = choices.classes.filter(func(h): return h.id == hero_id).front()
	var offers := A.offers(n,U.snapshot(book.profile,hero_id))
	# Un commun sans pioche, or ni bonus de PV isole le gain à contrôler.
	var index := offers.find_custom(func(o): return o.id == selection if not selection.is_empty() else o.id in ["coffin_nail","gate_buckle","pilgrim_bread"])
	if index < 0: return null
	var departure := P.Rules.start(n,hero,offers[index])
	var j := J.new(book)
	assert(j.start(departure,8,true,true,custom,true),str(n,hero_id,offers[index]))
	assert(owned(j,[offers[index].id]))
	assert(book.history.back().artifact_offers == offers.map(func(o): return o.id))
	return j

static func owned(j: J, expected: Array) -> bool:
	var entry: Dictionary = j.book.history.back()
	assert(entry.artifact_version == 1 and j.state.artifact_version == 1)
	assert(j.run.artifact.id == expected[0] and entry.artifact_id == expected[0])
	assert(j.state.relics == expected and entry.relics == expected)
	var frozen := entry.duplicate(true)
	var origins := R.origins(entry)
	assert(origins.size() == expected.size() and origins[expected[0]] == "Sanctuaire")
	for id in expected:
		assert(expected.count(id) == 1 and not origins.get(id,"").is_empty(),str(id,origins))
	assert(entry == frozen)
	if j.state.mode == "combat": assert(j.fight.relics == expected)
	return true

static func elite(wanted: String) -> J:
	for n in range(1,301):
		var j := start(n,Book.new())
		if not j: continue
		var service := J.Rewards.new(Access.catalog("warrior",j.state.content),"warrior")
		for id in j.state.world.rooms:
			var room: Dictionary = j.state.world.rooms[id]
			if room.kind != "elite" or room.depth > 9: continue
			var drop := service.generate(n,1,id,"elite",j.run.hero.stats.luck,[room.base],
				j.state.relics,true,j.state.content,true)
			if drop.relic != wanted: continue
			var route := Loot.way(j,id)
			if route.is_empty(): continue
			assert(Loot.enter(j,route) and j.state.mode == "combat")
			# Les contrôles de soin exigent une perte de PV réelle.
			j.fight.sacrifice(9)
			assert(j.record() and Loot.World.clear_fight(j) and j.state.mode == "reward")
			assert(j.visit.loot.relic == wanted and j.visit.loot.relic_roll == 0)
			if wanted == "thread":
				if ferry(j).is_empty(): break
			elif Loot.way(j,T.M.END).filter(func(k): return j.state.world.rooms[k].kind == "combat").is_empty():
				break
			print("Artefact · ",wanted," · graine ",n," · élite ",id," · ",j.state.path)
			return j
	assert(false,wanted)
	return null

static func ferry(j: J) -> Array:
	for id in j.state.world.rooms:
		if j.state.world.rooms[id].get("scene") != "ferry": continue
		var path := Loot.way(j,id)
		if not path.is_empty(): return path
	return []

static func boss(wanted: String) -> J:
	for n in range(1,301):
		var j := start(n,Book.new())
		if not j: continue
		var prefix := J.Rewards.key(n,1,T.M.END)
		var offers := Loot.S.boss_offers(prefix,j.run.hero.stats.luck,j.state.relics,j.state.content,true)
		if not offers.any(func(o): return o.get("relic") == wanted): continue
		if wanted == "thread":
			# Un jet a déjà été payé avant le gain. La validation du lecteur
			# doit reconstruire les conditions d’alors, sans bonus rétroactif.
			var site := Events.room_id(j.state.world,"votive")
			var route := Loot.way(j,site)
			if route.is_empty(): continue
			assert(Loot.enter(j,route))
			if j.state.gold < 15: continue
			var score: int = j.run.hero.stats.charisma+j.visit.roll
			assert(j.run.dialogue_bonus == 0 and Events.pick(j,"offer"))
			assert(j.visit.success == (score >= 13) and "total %d/13" % score in j.visit.result_text)
			assert(j.travel(T.M.END))
		else:
			assert(P.reach(j,15))
		assert(Loot.World.clear_fight(j))
		assert(j.visit.loot.boss_offers == offers and j.state.mode == "reward")
		print("Artefact · ",wanted," · graine ",n," · finale ",j.visit.encounter)
		return j
	assert(false,wanted)
	return null

static func event(n := 2) -> J:
	var id: String = A.offers(n,U.snapshot(Book.empty_profile(),"warrior"))[0].id
	var j := start(n,Book.new(),"warrior",id)
	var target := Events.room_id(j.state.world,"confessional")
	assert(Loot.enter(j,Loot.way(j,target)) and j.state.mode == "scene")
	return j
