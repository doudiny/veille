extends SceneTree
const R = preload("res://src/rewards.gd")
const Catalog = preload("res://src/card_catalog.gd")
const N = 100000

static func fixture() -> R:
	var catalog := {"version":4,"models":{},"race_cards":{}}
	var candidates := []
	for rarity in R.RANKS:
		for index in 3:
			var id := "test.%s_%d" % [rarity,index]
			catalog.models[id] = {"class_id":"rogue"}
			candidates.append({"id":id,"rarity":rarity})
	return R.new(catalog,"rogue",candidates)

func _initialize() -> void:
	if not OS.is_debug_build():
		quit(1)
		return
	quit(0 if measure() else 1)

func measure() -> bool:
	var full := fixture()
	var live := R.new(Catalog.revision(4),"rogue")
	var old := Catalog.revision(4).duplicate(true)
	old.erase("general")
	var prior := R.new(old,"rogue")
	var warrior := R.new(Catalog.current(),"warrior")
	var mage := R.new(Catalog.revision(3),"mage")
	for world in [1,2,3]:
		var theoretical := R.weights(world,10)
		var general := [0,0,0]
		var ids := {}
		var spells := {}
		var mage_ranks := [0,0,0]
		var rogue_ids := {}
		var rogue_ranks := [0,0,0]
		var rolls := [0,0,0]
		var actual := [0,0,0]
		var substitutions := 0
		var offers_legendary := 0
		var fragments := 0
		var gold := 0
		for n in range(1,N+1):
			var a := full.generate(n,world,"1c","ordinary",10,["bell_ringer"])
			var b := prior.generate(n,world,"1c","ordinary",10,["bell_ringer"])
			var c := warrior.generate(n,world,"1c","ordinary",10,["bell_ringer"])
			var d := mage.generate(n,world,"1c","ordinary",10,["bell_ringer"])
			var e := live.generate(n,world,"1c","ordinary",10,["bell_ringer"])
			assert(not e.provisional and e.pool_version==1 and e.slots.size()==3 and e.fragment==a.fragment and e.gold==a.gold)
			assert(b.provisional and not b.has("pool_version"))
			assert(not d.provisional and d.slots.size()==3 and d.fragment==a.fragment and d.gold==a.gold)
			assert(not c.provisional and c.slots.size()==3 and c.fragment==a.fragment and c.gold==a.gold)
			assert(a.slots.size()==3 and b.slots.size()==3 and a.fragment==b.fragment and a.gold==b.gold)
			fragments += int(a.fragment)
			gold += a.gold
			var legendary := false
			var seen := {}
			for i in 3:
				var card: Dictionary = a.slots[i]
				var spell: Dictionary = d.slots[i]
				assert(spell.rank == card.rolled and spell.rank == spell.rolled and not seen.has(spell.id))
				assert(spell.id in mage.pools[spell.rank] and spell.id != "curse.drowned")
				spells[spell.id] = true
				seen[spell.id] = true
				mage_ranks[spell.rank] += 1
				var model: Dictionary = c.slots[i]
				assert(model.rank==card.rolled and model.rank==model.rolled and not seen.has(model.id))
				seen[model.id] = true
				ids[model.id] = true
				general[model.rank] += 1
				var current: Dictionary = e.slots[i]
				assert(current.rank==card.rolled and current.rolled==current.rank and not seen.has(current.id))
				assert(current.id in live.pools[current.rank])
				seen[current.id] = true
				rogue_ids[current.id] = true
				rogue_ranks[current.rank] += 1
				var fallback: Dictionary = b.slots[i]
				assert(card.rank==card.rolled and card.rolled==fallback.rolled)
				assert(not seen.has(card.id) and not seen.has(fallback.id))
				seen[card.id] = true
				seen[fallback.id] = true
				rolls[card.rolled] += 1
				actual[fallback.rank] += 1
				substitutions += int(fallback.rank!=card.rolled)
				legendary = legendary or card.rank==2
			offers_legendary += int(legendary)
		assert(ids.size()==24 and general==rolls)
		assert(spells.size()==29 and mage_ranks==rolls)
		assert(rogue_ids.size()==37 and rogue_ranks==rolls)
		assert(actual==[3*N,0,0] and substitutions==rolls[1]+rolls[2])
		print("Pilleur ",rogue_ranks," · 37 modèles, 0 substitution")
		print("Reliquaire ",mage_ranks," · 29 modèles, 0 substitution")
		print("Guerrier ",general," · 0 substitution")
		print("Monde ",world," · tirages ",rolls," · avec légendaire ",offers_legendary,
			" · ancien Pilleur ",actual," · substitutions ",substitutions," · fragments ",fragments," · or moyen ",float(gold)/N)
		for i in 3:
			assert(absf(float(rolls[i])/(3*N)-theoretical[i]/10000.0)<0.005)
		assert(absf(float(fragments)/N-0.30)<0.01)
		assert(absf(float(offers_legendary)/N-(1-pow(1-theoretical[2]/10000.0,3)))<0.01)
	print("OK / 100 000 offres par monde et par catalogue")
	return true
