extends RefCounted

const T = preload("res://tests/map_checks.gd")
const C = T.C
const R = T.J.Rewards
const IDS = [
	["c01","c02","c03","c04","c05","c13","c07","c08","c09","c10","c11","c14","c15","c16","c17","c18"],
	["l04","r09","r10","r11","r12","r13","c06","r14","r15","r16","r04","r17","r18","r19","r20","r21"],
	["l05","l06","l07","l08","l09"]
]
const COSTS = [[0,1,2,1,1,0,1,1,1,1,1,1,2,1,0,1],[1,1,2,1,2,2,1,1,0,1,1,1,1,0,2,1],[2,1,2,2,0]]
const CURSES = ["curse.numb","curse.omen","curse.greed"]

static func check(path: String) -> bool:
	var catalog := C.Catalog.revision(4)
	assert(catalog.general.size() == 37 and catalog.order.size() == 9)
	var service := R.new(catalog,"rogue")
	for rank in 3:
		var ids: Array = IDS[rank].map(func(key): return "rogue."+key)
		for i in ids.size():
			var m: Dictionary = catalog.models[ids[i]]
			assert(m.class_id == "rogue" and m.id not in catalog.order and m.cost == COSTS[rank][i],m.id)
			assert(m.rarity == R.RANKS[rank] and m.description.length() > 0 and m.is_read_only())
			assert(m.effects.all(func(e): return e.get("status_id") != "poison"))
		ids.sort()
		assert(service.pools[rank] == ids)
	for id in CURSES:
		assert(catalog.models.has(id) and id not in catalog.order and not catalog.models[id].has("rarity"))
		for revision in [2,3]: assert(not C.Catalog.revision(revision).models.has(id))
	for a in 3:
		for b in 3:
			for c in 3:
				var order := [a,b,c]
				var slots := service.choose("qa/rogue/",order)
				assert(slots.map(func(s): return s.rank) == order and slots.map(func(s): return s.rolled) == order)
				assert(slots[0].id != slots[1].id and slots[1].id != slots[2].id and slots[0].id != slots[2].id)
	for version in [1,2]:
		for take in [true,false]: assert(legacy(path,version,take))
	print("OK / Pilleur · 37 modèles, 27 ordres de raretés, reprises et anciens exemplaires")
	return true

static func legacy(path: String, version: int, take: bool) -> bool:
	var j := T.start(2,0,version)
	var room := "1b" if version == 1 else "1c"
	assert(j.travel(room) and T.finish_room(j))
	var catalog := C.Catalog.revision(4)
	var receipt: Dictionary = j.visit.loot
	assert(receipt.version == 2 and receipt.pool_version == 1 and not receipt.provisional)
	var original: Dictionary = j.visit.duplicate(true)
	var wallet: int = j.state.gold
	var initial: Array = j.fight.formation.initial.duplicate()
	var old := catalog.duplicate(true)
	old.erase("general")
	var prior := R.new(old,"rogue").generate(2,1,room,"ordinary",receipt.luck,initial)
	assert(prior.provisional and prior.gold == receipt.gold and prior.fragment == receipt.fragment)
	assert(prior.slots.map(func(s): return s.rolled) == receipt.slots.map(func(s): return s.rolled))
	j = T.reload_run(j,path)
	assert(j.visit == original and j.state.gold == wallet)
	var invalid := original.duplicate(true)
	invalid.loot.erase("pool_version")
	assert(not R.valid(invalid,j.book.history.back(),room,j.room.kind,catalog,"reward",1))
	invalid = original.duplicate(true)
	invalid.loot.slots[0].id = "curse.numb"
	invalid.offers[0] = "curse.numb"
	assert(not R.valid(invalid,j.book.history.back(),room,j.room.kind,catalog,"reward",1))
	# Reçu payé avant le catalogue général : aucun tirage ni crédit lors de la migration.
	j.visit.loot.provisional = true
	j.visit.loot.slots = prior.slots
	j.visit.offers = prior.slots.map(func(s): return s.id)
	assert(not R.valid(j.visit,j.book.history.back(),room,j.room.kind,catalog,"reward",1))
	j.visit.loot.erase("pool_version")
	var frozen: Dictionary = j.visit.duplicate(true)
	j = T.reload_run(j,path)
	assert(j.visit == frozen and j.state.gold == wallet)
	var id: String = frozen.offers.front() if take else ""
	var start: Array = j.book.active.deck.instances.duplicate(true)
	assert(j.reward(id) and not j.reward(id))
	frozen.reward = id
	j = T.reload_run(j,path)
	assert(j.visit == frozen and j.state.gold == wallet and j.book.active.deck.instances.size() == 10+int(take))
	if take:
		var added: Dictionary = j.book.active.deck.instances.back()
		assert(added.card_id == id and added.instance_id == 10)
		assert(start.any(func(card): return card.card_id == id and card.instance_id != added.instance_id))
	assert(j.travel(j.exits().front()))
	j = T.reload_run(j,path)
	assert(j.state.visits[room] == frozen and j.state.gold == wallet)
	return true
