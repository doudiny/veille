extends RefCounted

const T = preload("res://tests/map_checks.gd")
const R = T.J.Rewards
const Stats = preload("res://tests/reward_stats.gd")

static func check(path: String) -> bool:
	assert(distributions() and eligibility())
	for seed_value in [219,17]:
		for pass_card in [true,false]:
			assert(payment(path,seed_value,pass_card))
	for version in [1,2]: assert(legacy(path,version))
	var j := T.start(2,1,2)
	assert(j.travel("1c"))
	j.fight.modifiers.add("luck",3,"run","Essai persistant")
	j.fight.modifiers.add("luck",2,"combat","Essai temporaire")
	j.fight.formation.spawn("helper","foe_1")
	j.fight._hit(T.C.Statuses.ENEMY,999,T.C.Statuses.CARD,T.C.Statuses.PLAYER)
	assert(j.record() and j.visit.loot.luck==j.run.hero.stats.luck+3)
	assert(j.visit.loot.gold==14 and not j.visit.loot.fragment)
	print("OK / Récompenses, Chance, exclusions, fragments, primes, reprises et offres historiques")
	return true

static func distributions() -> bool:
	assert(R.weights(1,5)==[7950,1925,125])
	assert(R.weights(1,10)==[7500,2300,200])
	assert(R.weights(1,20)==[6600,3050,350])
	assert(R.weights(2,20)==[5600,3850,550])
	assert(R.weights(3,20)==[4600,4550,850])
	var service := Stats.fixture()
	for world in [1,2,3]:
		for luck in range(201)+[9223372036854775807]:
			var w := R.weights(world,luck)
			assert(w.min()>=0 and w[0]+w[1]+w[2]==10000)
			if w[0]>0: assert(R.rank_for(w,w[0]-1)==0)
			assert(R.rank_for(w,w[0])==1 and R.rank_for(w,w[0]+w[1]-1)==1)
			assert(R.rank_for(w,w[0]+w[1])==2 and R.rank_for(w,9999)==2)
		for category in ["ordinary","elite","mini","boss"]:
			var bounds: Array = R.rules.gold[category][world-1]
			var seen := {}
			for n in range(1,401):
				var receipt := service.generate(n,world,"3a",category,10,["watcher"])
				seen[receipt.gold] = true
				assert(receipt.has("fragment")== (category=="ordinary"))
				assert(receipt.has("slots")== (category=="ordinary"))
			assert(seen.keys().min()==bounds[0] and seen.keys().max()==bounds[1])
	for n in [219,17]:
		var one := service.generate(n,1,"1c","ordinary",5,["watcher"])
		var five := service.generate(n,1,"1c","ordinary",200,T.C.Formation.scenario(5))
		assert(one.fragment==(n==219) and one.fragment==five.fragment and one.gold==five.gold)
		if one.fragment:
			assert(one.source=="watcher" and five.source in T.C.Formation.scenario(5))
		else: assert(not one.has("source") and not five.has("source"))
	return true

static func eligibility() -> bool:
	var full := Stats.fixture()
	var triple := full.choose("test/",[2,2,2])
	assert(triple.size()==3 and triple.all(func(slot): return slot.rank==2))
	assert(triple[0].id!=triple[1].id and triple[1].id!=triple[2].id and triple[0].id!=triple[2].id)
	var catalog := {"version":4,"models":{},"race_cards":{"elf":"race"}}
	var items := []
	for key in ["neutral","race","funeral","forbidden","other","excluded","first","second","first"]:
		catalog.models[key] = {"class_id":"mage" if key=="other" else "rogue"}
		items.append({"id":key,"origin":key if key in ["neutral","funeral","forbidden"] else "class",
			"rarity":"legendary" if key=="second" else "common","eligible":key!="excluded"})
	var limited := R.new(catalog,"rogue",items)
	var slots := limited.choose("limited/",[1,1,1])
	assert(slots.size()==2 and slots[0].id=="first" and slots[1].id=="second")
	assert(R.new(catalog,"rogue",[]).choose("none/",[0,1,2]).is_empty())
	for hero in ["warrior","mage","rogue"]:
		var live := T.C.Catalog.starting(hero)
		var pool := R.new(live,hero)
		var expected: Array = {"warrior":[12,8,4],"mage":[12,12,5],"rogue":[16,16,5]}[hero]
		assert(not pool.provisional and pool.pools.map(func(p): return p.size())==expected)
		for group in pool.pools:
			for id in group: assert(id not in live.order and id not in live.race_cards.values())
		if hero == "rogue":
			var old := live.duplicate(true)
			old.erase("general")
			var fallback := R.new(old,hero)
			assert(fallback.provisional and fallback.pools[0].size()>=3)
			for id in fallback.pools[0]:
				assert(id in live.order and id not in live.race_cards.values() and live.models[id].class_id==hero)
	return true

static func payment(path: String, seed_value: int, pass_card: bool) -> bool:
	var j := T.start(seed_value,0,2)
	assert(j.state.gold==40 and j.travel("1c"))
	j = T.reload_run(j,path)
	var base: int = j.run.hero.stats.luck
	var f := j.fight
	f.modifiers.pact({"name":"Essai","pact":{"stat":"luck","amount":2}},99)
	assert(f.stats().luck==base+2)
	# Le Contrat est soldé par le moteur sur le dernier ennemi naturel.
	f.enemy_statuses.contract = {"value":2}
	f._hit(T.C.Statuses.ENEMY,999,T.C.Statuses.CARD,T.C.Statuses.PLAYER)
	assert(f.gold==50 and f.stats().luck==base and j.record())
	assert(j.state.mode=="reward" and not j.record() and j.state.gold==62)
	var loot: Dictionary = j.visit.loot.duplicate(true)
	assert(loot.paid and loot.gold==12 and loot.bounty==10 and loot.luck==base)
	assert(loot.fragment==(seed_value==219))
	if loot.fragment: assert(loot.source=="bell_ringer")
	assert(not j.reward("race.adaptation"))
	j = T.reload_run(j,path)
	assert(j.visit.loot==loot and j.state.gold==62)
	var id: String = "" if pass_card else j.visit.offers[0]
	var original: Array = j.book.active.deck.instances.duplicate(true)
	assert(j.reward(id) and not j.reward(id) and not j.reward(""))
	j = T.reload_run(j,path)
	assert(j.visit.reward==id and j.visit.loot==loot and not j.reward(id))
	assert(j.state.gold==62 and j.book.history.back().fragment_rolls=={"1c":loot.get("source","")})
	assert(j.book.active.deck.instances.size()==10+int(not pass_card))
	if not pass_card:
		var added: Dictionary = j.book.active.deck.instances.back()
		assert(added.card_id==id and id not in T.C.Catalog.revision(4).order)
		assert(original.all(func(card): return card.instance_id!=added.instance_id and card.card_id!=id))
	return true

static func legacy(path: String, version: int) -> bool:
	var j := T.start(2,2,version)
	var id := "1b" if version==1 else "1c"
	assert(j.travel(id) and T.finish_room(j))
	# Simuler le format d'une ancienne offre sans toucher aux références du dépôt.
	j.state.gold -= j.visit.loot.gold
	j.sync_wallet()
	j.book.history.back().erase("fragment_rolls")
	j.visit.erase("loot")
	j.visit.erase("bounty_before")
	var old := T.M.offers(2,id,j.fight.catalog.order)
	j.visit.offers = old
	j = T.reload_run(j,path)
	assert(j.visit.offers==old and not j.visit.has("loot") and j.state.gold==0)
	assert(j.reward("") and not j.reward(old[0]) and j.state.gold==5)
	j = T.reload_run(j,path)
	assert(j.state.gold==5 and j.visit.reward=="")
	return true
