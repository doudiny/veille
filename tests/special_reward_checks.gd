extends SceneTree

const Routes = preload("res://tests/finale_world_checks.gd")
const T = Routes.T
const J = Routes.J
const M = Routes.M
const World = Routes.World
const S = preload("res://src/special_rewards.gd")
const Stats = preload("res://tests/special_reward_stats.gd")
const Expected = [
	["coffin_nail","gate_buckle","copyist_marker","pilgrim_bread","beggar_coin"],
	["hound_fang","bedside_gargoyle","crossed_missal","hospice_chalice","vespers_hourglass"],
	["dead_kings_treasure","belfry_pendulum"]
]

func _initialize() -> void:
	var dir := "user://tests/special_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	quit(0 if OS.is_debug_build() and check(dir) else 1)

static func check(path: String) -> bool:
	assert(Stats.boundaries() and inventory() and draws())
	assert(preload("res://tests/relic_combat_checks.gd").check())
	assert(elite(path.path_join("elite")) and events(path.path_join("event")))
	assert(fortune(path.path_join("treasure")))
	for hero in 3:
		assert(boss(path.path_join("boss"+str(hero)),hero))
	print("OK / Butin 3a.5a · douze reliques, élites, Obole, finales, refus, reprises, historique et essai")
	return true

static func inventory() -> bool:
	var all := []
	for rank in 3:
		var ids := S.Catalog.ids(rank)
		for id in Expected[rank]:
			assert(id in ids and J.Relics.rarity(id) == J.Rewards.RANKS[rank])
			assert(not J.Relics.name_of(id).is_empty() and not J.Relics.effect(id).is_empty())
		for id in ids:
			assert(id not in all and id not in J.Relics.ENCOUNTERS.values())
			all.append(id)
	# Le catalogue pourra grossir. Ne forcer un épuisement que dans ce test.
	for rank in 3:
		var occupied := S.Catalog.ids(rank)
		var fallback: int = [1,0,1][rank]
		assert(S.choose_relic("qa/",rank,occupied) in S.Catalog.ids(fallback))
		occupied.append_array(S.Catalog.ids(fallback))
		assert(S.choose_relic("qa/",rank,occupied) in S.Catalog.ids(3-rank-fallback))
		assert(S.choose_relic("qa/",rank,all).is_empty())
	var full := S.boss_offers("qa/",10,all)
	assert(full.size() == 3)
	var seen := []
	for option in full:
		assert(option.stat in T.Rules.STAT_KEYS and option.stat not in seen)
		seen.append(option.stat)
	var service := J.Rewards.new(T.C.Catalog.starting("mage"),"mage")
	var usual := service.generate(9,1,"8d","elite",10,["prior"],[],true)
	var exhausted := service.generate(9,1,"8d","elite",10,["prior"],all,true)
	assert(exhausted.relic.is_empty() and exhausted.gold == usual.gold+30)
	assert(exhausted.slots == usual.slots and exhausted.fragment == usual.fragment)
	return true

static func draws() -> bool:
	var pools := []
	for hero in ["warrior","mage","rogue"]:
		pools.append(J.Rewards.new(T.C.Catalog.starting(hero),hero))
	var taken := ["beggar_coin","dead_kings_treasure","vespers_hourglass"]
	var seen := {}
	for n in range(1,301):
		var fixed := {}
		for service in pools:
			var reward: Dictionary = service.generate(n,1,"7b","elite",10,Stats.HOSTS,taken,true)
			assert(reward.relic not in taken and not reward.relic.is_empty())
			var signature := {"relic":reward.relic,"cards":reward.slots.map(func(s): return s.rolled),
				"gold":reward.gold,"fragment":reward.fragment,"source":reward.get("source","")}
			if fixed.is_empty(): fixed = signature
			else: assert(signature == fixed)
			seen[reward.relic] = true
			var proposed: Array = service.generate(n,1,M.END,"boss",10,["great_ringer"],taken,true).boss_offers
			var used := taken.duplicate()
			for offer in proposed:
				if offer.has("relic"):
					assert(offer.relic not in used)
					used.append(offer.relic)
			var old: Dictionary = service.generate(n,1,"7b","elite",10,Stats.HOSTS)
			assert(not old.has("slots") and not old.has("relic") and not old.has("fragment"))
	assert(seen.size() >= 5)
	return true

static func start(n: int, hero: int) -> J:
	var options := T.Rules.generate(n)
	var j := J.new(T.Store.Chronicle.new())
	assert(j.start(T.Rules.start(n,options.classes[hero],options.artifacts[1]),6,true))
	assert(j.state.special and j.state.relics.is_empty())
	return j

# Chercher sur le graphe réel un chemin sans autre élite ni passage secret.
static func way(j: J, destination: String) -> Array:
	var rooms: Dictionary = j.state.world.rooms
	var here: String = j.state.path.back()
	var routes := {here:[]}
	var queue := [here]
	while not queue.is_empty():
		var id: String = queue.pop_front()
		for child in rooms[id].edges:
			if child == destination: return routes[id]+[child]
			if routes.has(child) or child == M.SECRET or rooms[child].kind == "elite": continue
			routes[child] = routes[id]+[child]
			queue.append(child)
	return []

static func enter(j: J, route: Array) -> bool:
	if route.is_empty(): return false
	for dest in route.slice(0,-1):
		assert(Routes.Cases.advance(j,dest),str(j.run.seed," → ",dest))
	return j.travel(route.back())

static func first_elite(wanted := "beggar_coin", hero := 2) -> J:
	for n in range(1,501):
		var j := start(n,hero)
		var service := J.Rewards.new(T.C.Catalog.starting(j.run.hero.id),j.run.hero.id)
		for id in j.state.world.rooms:
			var room: Dictionary = j.state.world.rooms[id]
			if room.kind != "elite": continue
			var loot := service.generate(n,1,id,"elite",j.run.hero.stats.luck,[room.base],[],true)
			if loot.relic != wanted: continue
			var route := way(j,id)
			if route.is_empty(): continue
			assert(enter(j,route) and j.state.mode == "combat")
			return j
	assert(false,wanted)
	return null

static func elite(path: String) -> bool:
	var j := first_elite()
	print("Élite avec Obole · graine ",j.run.seed," · ",j.state.path)
	var wallet: int = j.state.gold
	var delayed := T.reload_run(j,path.path_join("tour"))
	assert(delayed.fight.end_turn() and delayed.record())
	delayed = T.reload_run(delayed,path.path_join("tour"))
	assert(World.Bestiary.Multi.finish(delayed.fight))
	assert(delayed.fight.turn > j.fight.turn and World.clear_fight(delayed))
	assert(World.clear_fight(j) and j.state.mode == "reward")
	assert(delayed.visit.loot == j.visit.loot and delayed.visit.offers == j.visit.offers)
	var receipt := j.visit.duplicate(true)
	var before: Dictionary = j.book.document().duplicate(true)
	var paid: int = j.state.gold
	assert(receipt.loot.relic == "beggar_coin" and receipt.offers.size() == 3)
	assert(receipt.loot.paid and paid == wallet+receipt.loot.gold and receipt.loot.gold in range(20,31))
	assert(not j.record() and not j.reward("") and not j.claim_boss(0))
	assert(not j.claim_elite("inconnue",true))
	assert(j.reward_gold("",true) == 4 and j.reward_gold("",false) == 0)
	assert(j.reward_gold(receipt.offers[0],true) == 0 and j.book.document() == before)
	var bad := j.state.duplicate(true)
	bad.visits[bad.path.back()].loot.relic = "inconnue"
	assert(not J.valid(bad,j.book.history.back(),j.book.active))
	for take in [true,false]:
		for kind in ["",receipt.offers[1]]:
			var dir := path.path_join(str(take)+str(kind.is_empty()))
			var copy := T.reload_run(j,dir)
			assert(copy.visit == receipt and copy.state.gold == paid)
			var old_count: int = copy.book.active.deck.instances.size()
			assert(copy.claim_elite(kind,take) and copy.state.mode == "map")
			assert(not copy.claim_elite(kind,take) and not copy.reward(""))
			copy = T.reload_run(copy,dir)
			assert(copy.state.gold == paid+(4 if take and kind == "" else 0))
			assert(copy.state.relics == (["beggar_coin"] if take else []))
			assert(copy.book.active.deck.instances.size() == old_count+int(kind != ""))
			assert(copy.visit.loot == receipt.loot and not copy.claim_elite("",true))
			if take and kind.is_empty():
				assert(enter(copy,way(copy,M.END)))
				assert("beggar_coin" in copy.fight.relics)
				copy = T.reload_run(copy,dir)
				assert("beggar_coin" in copy.fight.relics)
	return true

# Le portefeuille d'un personnage hors Pilleur est sauvegardé dans
# l'aventure, pas dans la copie de son combat. Contrôler les deux vues.
static func fortune(path: String) -> bool:
	var j := first_elite("dead_kings_treasure",1)
	print("Trésor · graine ",j.run.seed," · ",j.state.path)
	assert(World.clear_fight(j) and j.claim_elite("",true))
	j = T.reload_run(j,path)
	assert(enter(j,way(j,M.END)))
	var expected: Dictionary = j.run.hero.stats.duplicate()
	for key in ["dexterity","luck"]: expected[key] += floori(j.state.gold/100.0)
	assert(j.effective_stats() == expected and j.fight.stats() == expected)
	var restored := T.reload_run(j,path)
	assert(restored.state.gold == j.state.gold and restored.fight.gold == j.state.gold)
	assert(restored.effective_stats() == expected and restored.fight.stats() == expected)
	assert(World.clear_fight(restored))
	assert(restored.visit.loot.luck == expected.luck)
	for offer in restored.visit.loot.boss_offers:
		assert(offer.get("relic") != "dead_kings_treasure")
	return true

static func events(path: String) -> bool:
	var j := start(2,2)
	var id := Routes.Cases.room_id(j.state.world,"confessional")
	assert(enter(j,way(j,id)) and Routes.Cases.pick(j,"listen"))
	assert(World.clear_fight(j) and j.visit.loot.fragment and j.visit.loot.source == "faceless_brother")
	j = T.reload_run(j,path)
	assert(j.state.relics == ["forgotten_seal"] and j.reward(""))
	assert(enter(j,way(j,M.END)))
	j = T.reload_run(j,path)
	assert(j.fight.relics == ["forgotten_seal"])
	return true

static func before_boss(n: int, hero: int) -> J:
	var j := start(n,hero)
	assert(enter(j,way(j,M.END)) and j.state.mode == "combat")
	j.fight.sacrifice(7)
	return j

static func boss(path: String, hero: int) -> bool:
	var key: String = Routes.KEYS[hero]
	var n := Routes.seed_for(key)
	var j := before_boss(n,hero)
	var gold: int = j.state.gold
	assert(j.fight.hp < j.fight.max_hp() and World.clear_fight(j))
	assert(j.state.mode == "reward" and j.state.hp == j.state.max_hp)
	assert(j.visit.loot.paid and j.visit.loot.gold in range(50,76))
	assert(j.visit.loot.fragment and j.visit.loot.source == key and j.state.fragments[M.END] == key)
	assert(j.state.gold == gold+j.visit.loot.gold)
	var pending: Dictionary = j.book.document().duplicate(true)
	var offers: Array = j.visit.loot.boss_offers.duplicate(true)
	assert(offers.size() == 3 and not j.reward("") and not j.claim_elite("",false))
	assert(not j.claim_boss(-1) and not j.claim_boss(3) and not j.record())
	assert(j.book.document() == pending)
	var bad := j.state.duplicate(true)
	bad.visits[M.END].loot.boss_offers[2] = offers[0].duplicate()
	assert(not J.valid(bad,j.book.history.back(),j.book.active))
	for index in 3:
		var dir := path.path_join(str(index))
		var copy := T.reload_run(j,dir)
		assert(copy.visit == j.visit and copy.state.gold == j.state.gold)
		var stats := copy.effective_stats().duplicate(true)
		var choice: Dictionary = offers[index]
		assert(copy.claim_boss(index) and not copy.claim_boss(index))
		assert(copy.state.mode == "complete" and copy.book.active.is_empty())
		var entry: Dictionary = copy.book.history.back()
		assert(entry.result == "world_test" and entry.boss_choice == choice)
		assert(entry.gold == j.state.gold and entry.fragments[M.END] == key and copy.book.profile.victories == 0)
		var frozen: Dictionary = copy.book.document().duplicate(true)
		var trial := copy.trial_run()
		if choice.has("relic"):
			assert(choice.relic in trial.relics)
		else:
			stats[choice.stat] += choice.amount
			assert(trial.hero.stats == stats)
		assert(trial.gold == entry.gold and trial.deck == j.book.active.deck)
		assert(copy.book.document() == frozen)
		var disk := T.Store.new(dir)
		assert(disk.save(copy.book) and disk.load_profile().document() == frozen)
	return true
