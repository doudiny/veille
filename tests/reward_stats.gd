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
	var warrior := R.new(Catalog.current(),"warrior")
	for world in [1,2,3]:
		var theoretical := R.weights(world,10)
		var general := [0,0,0]
		var ids := {}
		var rolls := [0,0,0]
		var actual := [0,0,0]
		var substitutions := 0
		var offers_legendary := 0
		var fragments := 0
		var gold := 0
		for n in range(1,N+1):
			var a := full.generate(n,world,"1c","ordinary",10,["bell_ringer"])
			var b := live.generate(n,world,"1c","ordinary",10,["bell_ringer"])
			var c := warrior.generate(n,world,"1c","ordinary",10,["bell_ringer"])
			assert(not c.provisional and c.slots.size()==3 and c.fragment==a.fragment and c.gold==a.gold)
			assert(a.slots.size()==3 and b.slots.size()==3 and a.fragment==b.fragment and a.gold==b.gold)
			fragments += int(a.fragment)
			gold += a.gold
			var legendary := false
			var seen := {}
			for i in 3:
				var card: Dictionary = a.slots[i]
				var model: Dictionary = c.slots[i]
				assert(model.rank==card.rolled and model.rank==model.rolled and not seen.has(model.id))
				seen[model.id] = true
				ids[model.id] = true
				general[model.rank] += 1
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
		print("Guerrier ",general," · 0 substitution")
		print("Monde ",world," · tirages ",rolls," · avec légendaire ",offers_legendary,
			" · jouable ",actual," · substitutions ",substitutions," · fragments ",fragments," · or moyen ",float(gold)/N)
		for i in 3:
			assert(absf(float(rolls[i])/(3*N)-theoretical[i]/10000.0)<0.005)
		assert(absf(float(fragments)/N-0.30)<0.01)
		assert(absf(float(offers_legendary)/N-(1-pow(1-theoretical[2]/10000.0,3)))<0.01)
	print("OK / 100 000 offres par monde et par catalogue")
	return true
