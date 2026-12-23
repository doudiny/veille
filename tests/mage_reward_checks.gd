extends RefCounted

const T = preload("res://tests/map_checks.gd")
const C = T.C
const R = T.J.Rewards
const CURSE = "curse.drowned"

# Références de conception indépendantes des ordres du catalogue et des offres.
const EXPECTED = [
	["c02","c03","c04","c05","c06","c07","c08","c09","c10","c11","c12","c13"],
	["r01","r02","r03","r04","r06","r07","r08","r09","r10","r11","r12","r13"],
	["l01","l02","l04","l05","l06"]
]

static func check(path: String) -> bool:
	var catalog := C.Catalog.revision(3)
	assert(catalog.general.size() == 29)
	var service := R.new(catalog,"mage")
	for rank in 3:
		var keys: Array = EXPECTED[rank].map(func(key): return "mage."+key)
		assert(service.pools[rank] == keys)
		for id in keys:
			assert(catalog.models[id].rarity == R.RANKS[rank] and id not in catalog.order)
	for revision in [2,3,4]:
		var current := C.Catalog.revision(revision)
		assert(current.models[CURSE].name == "Souvenir noyé" and CURSE not in current.order)
		assert(CURSE not in current.race_cards.values())
	for a in 3:
		for b in 3:
			for c in 3:
				var order := [a,b,c]
				var slots := service.choose("qa/mage/",order)
				assert(slots.map(func(s): return s.rank) == order)
				assert(slots.map(func(s): return s.rolled) == order)
				assert(slots[0].id != slots[1].id and slots[0].id != slots[2].id and slots[1].id != slots[2].id)
	for version in [1,2]:
		for take in [true,false]:
			assert(legacy(path,version,take))
		for hero in 3:
			assert(stone(path,version,hero))
	print("OK / Reliquaire, 29 récompenses, 27 tirages ordonnés, offres historiques, stèle et reprise des trois classes")
	return true

static func legacy(path: String, version: int, take: bool) -> bool:
	var j := T.start(2,1,version)
	var room := "1b" if version == 1 else "1c"
	assert(j.travel(room) and T.finish_room(j))
	var loot: Dictionary = j.visit.loot
	assert(loot.version == 2 and loot.pool_version == 1 and not loot.provisional)
	assert(j.visit.offers.size() == 3)
	var troop: Array = j.fight.formation.initial.duplicate()
	var fresh: Dictionary = j.visit.duplicate(true)
	var gold: int = j.state.gold
	j = T.reload_run(j,path)
	assert(j.visit == fresh and j.state.gold == gold)
	var invalid := fresh.duplicate(true)
	invalid.loot.provisional = true
	invalid.offers = ["mage.projectile","mage.word","mage.barrier"]
	for i in 3:
		invalid.loot.slots[i].id = invalid.offers[i]
		invalid.loot.slots[i].rank = 0
	assert(not R.valid(invalid,j.book.history.back(),room,j.room.kind,C.Catalog.revision(3),"reward",1))
	# Reconstituer le vivier v2 d'avant 2c.2d, en gardant les rangs et le versement déjà fixés.
	var old := C.Catalog.revision(3).duplicate(true)
	old.erase("general")
	var service := R.new(old,"mage")
	var prior := service.generate(2,1,room,"ordinary",loot.luck,troop)
	assert(prior.provisional and prior.gold == gold and prior.fragment == loot.fragment)
	j.visit.loot.erase("pool_version")
	j.visit.loot.provisional = true
	j.visit.loot.slots = prior.slots
	j.visit.offers = prior.slots.map(func(slot): return slot.id)
	var frozen: Dictionary = j.visit.duplicate(true)
	j = T.reload_run(j,path)
	assert(j.visit == frozen and j.state.gold == gold and j.state.mode == "reward")
	var selected: String = j.visit.offers[0] if take else ""
	assert(j.reward(selected) and not j.reward(selected))
	var deck: Dictionary = j.book.active.deck.duplicate(true)
	assert(deck.instances.size() == 10 + int(take))
	if take:
		assert(deck.instances.back().card_id == selected and deck.instances.back().instance_id == 10)
	frozen.reward = selected
	j = T.reload_run(j,path)
	assert(j.visit == frozen and not j.reward("") and j.state.gold == gold)
	assert(j.travel(j.exits().front()))
	j = T.reload_run(j,path)
	assert(j.state.visits[room] == frozen and j.state.gold == gold and j.book.active.deck == deck)
	return true

# Trouver une vraie route vers la stèle dans chaque graphe sans inventer de salle.
static func path_to_stone(rooms: Dictionary, id: String) -> Array:
	if rooms[id].get("scene") == "stone": return [id]
	for dest in rooms[id].edges:
		if dest == T.M.SECRET: continue
		var tail := path_to_stone(rooms,dest)
		if not tail.is_empty(): return [id] + tail
	return []

static func reach_stone(j: T.J) -> bool:
	var route := path_to_stone(j.state.world.rooms,T.M.START)
	assert(not route.is_empty())
	route.pop_front()
	for id in route:
		assert(j.travel(id))
		if j.room.get("scene") == "stone": return true
		if j.state.mode == "scene":
			assert(j.choose(2 if id == T.M.WELL else 0))
		else:
			# La victoire est forcée ici pour isoler les choix et paiements, sans modifier les données.
			var f := j.fight
			for target in f.living_targets():
				if f.outcome != C.Outcome.ACTIVE: break
				f.focus = f.formation.find(target)
				f._hit(C.Statuses.ENEMY,999,C.Statuses.CARD,C.Statuses.PLAYER)
			assert(f.outcome == C.Outcome.VICTORY and j.record())
			if j.state.mode == "reward": assert(j.reward(""))
		assert(j.state.mode == "map")
	return false

static func stone(path: String, version: int, hero: int) -> bool:
	var j := T.start(2,hero,version)
	assert(reach_stone(j))
	assert(j.visit.version == 2 and j.visit.options.size() == 3)
	assert(j.visit.options[0].heal == 10 and j.visit.options[1].gold == 10)
	var option: Dictionary = j.visit.options[2]
	assert(option.gold == 30 and option.curse == CURSE and option.fact == "souvenir_noye")
	var gold: int = j.state.gold
	var initial: Dictionary = j.book.active.deck.duplicate(true)
	var original: Dictionary = j.book.document().duplicate(true)
	# Une stèle v1 déjà révélée conserve ses deux choix, y compris après rechargement.
	j.visit.version = 1
	j.visit.options.pop_back()
	j = T.reload_run(j,path)
	assert(j.visit.options.size() == 2 and not j.choose(2))
	assert(j.choose(1) and not j.choose(2))
	j = T.reload_run(j,path)
	assert(j.state.gold == gold+10 and j.book.active.deck == initial)
	j = T.J.new(T.Store.Chronicle.new(original))
	j.resume()
	j = T.reload_run(j,path)
	assert(j.state.gold == gold and j.book.active.deck == initial)
	assert(j.choose(2) and not j.choose(2) and not j.choose(1))
	j = T.reload_run(j,path)
	assert(j.state.gold == gold+30 and j.book.history.back().gold == j.state.gold)
	assert(j.state.facts.count("souvenir_noye") == 1 and j.visit.choice == 2 and not j.choose(2))
	var cards: Array = j.book.active.deck.instances
	assert(cards.size() == 11 and cards.back().card_id == CURSE)
	assert(cards.slice(0,10) == initial.instances)
	return true
