extends RefCounted

const Cases = preload("res://tests/artifact_cases.gd")
const Access = Cases.Access
const A = Cases.A
const R = Cases.R
const P = Cases.P
const S = Cases.Loot.S
const Rewards = Cases.J.Rewards

static func check() -> bool:
	var ids := Cases.all_ids()
	assert(ids.size() == 25)
	for id in ids:
		assert(ids.count(id) == 1 and not R.name_of(id).is_empty() and not R.effect(id).is_empty())
		if id in Cases.EXCLUSIVE: assert(R.rarity(id) == "event")
		if id in Cases.STARTERS: assert(R.rarity(id) == "common")
	for id in P.CLASSES:
		for level in range(1,11):
			assert(schedule(Access.profile(level),id,level))
	# Les déblocages universels dépendent du Guerrier, y compris pour les deux autres classes.
	for id in ["mage","rogue"]:
		var mixed := Access.profile(1)
		mixed.class_xp.warrior = 1075
		assert(schedule(mixed,id,1))
		mixed = Access.profile(10)
		mixed.class_xp.warrior = 100
		assert(schedule(mixed,id,10))
	assert(invalid_start())
	print("Artefacts · 34 profils × graines 1 à 64 · sanctuaire, salles ordinaires, élites et boss, Chance 10")
	return true

# Liste attendue indépendante du code d’éligibilité et du tirage du sanctuaire.
static func schedule(profile: Dictionary, id: String, level: int) -> bool:
	var frozen := profile.duplicate(true)
	var content := Cases.U.snapshot(profile,id)
	var original := content.duplicate(true)
	var commons: Array = Cases.Loot.Expected[0].duplicate()
	if profile.class_xp.warrior >= 325: commons.append("watch_gauntlet")
	if id == "mage" and level >= 4: commons.append("vigil_inkwell")
	if id == "rogue" and level >= 2: commons.append("gold_tooth")
	var expected := commons + Cases.STARTERS
	commons.sort()
	expected.sort()
	assert(S.Catalog.ids(0,content) == commons)
	assert(S.Catalog.ids(0,content,true) == expected)
	var all := expected.duplicate()
	for rank in [1,2]:
		assert(S.Catalog.ids(rank,content,true) == S.Catalog.ids(rank,content))
		all.append_array(S.Catalog.ids(rank,content))
	for key in Cases.STARTERS:
		var rest := all.duplicate()
		rest.erase(key)
		assert(S.choose_relic("qa/",2,rest,content,true) == key)
		assert(S.choose_relic("qa/",2,rest,content).is_empty())
	assert(S.choose_relic("qa/",1,all,content,true).is_empty())
	assert(S.boss_offers("qa/",10,all,content,true).all(func(o): return o.has("stat")))
	var service := Rewards.new(Access.catalog(id,content),id)
	var seen := []
	for n in range(1,65):
		var offers := A.offers(n,content)
		assert(offers.size() == 3 and offers == A.offers(n,content))
		var offered := []
		var historical := 0
		for item in offers:
			assert(item.id in expected and item.id not in offered,str(id,level,n,item))
			assert(item.name == R.name_of(item.id) and not item.description.strip_edges().is_empty())
			historical += int(item.id in Cases.STARTERS)
			offered.append(item.id)
			if item.id not in seen: seen.append(item.id)
		assert(historical == 1)
		assert(rewards(service,n,content,[offered[n%3]]))
	seen.sort()
	assert(seen == expected,str(id,level,seen,expected))
	return content == original and profile == frozen

# À tirage de rareté identique, seul le modèle peut changer. La main et la
# composition des trophées n’influencent ni l’or ni les fragments.
static func rewards(service: Rewards, n: int, content: Dictionary, owned: Array) -> bool:
	var frozen := owned.duplicate()
	for kind in ["ordinary","elite","boss"]:
		var origin := service.generate(n,1,"7b",kind,10,["watcher"],owned,true,content)
		var drop := service.generate(n,1,"7b",kind,10,["watcher"],owned,true,content,true)
		for field in ["gold","fragment","source","slots","relic_roll","luck"]:
			assert(drop.get(field) == origin.get(field))
		if kind == "ordinary":
			assert(not drop.has("relic") and not drop.has("boss_offers"))
		elif kind == "elite":
			assert(drop.relic not in owned and drop.relic in S.Catalog.ids(drop.relic_roll,content,true))
			assert(not drop.has("boss_offers"))
		else:
			assert(drop.boss_offers.size() == 3 and S.valid_offers(drop.boss_offers,owned,content,true))
			var seen := owned.duplicate()
			for i in 3:
				var item: Dictionary = drop.boss_offers[i]
				var old: Dictionary = origin.boss_offers[i]
				if not old.has("relic"):
					assert(item == old)
					continue
				assert(item.has("relic") and item.relic not in seen and item.relic not in Cases.EXCLUSIVE)
				assert(R.rarity(item.relic) == R.rarity(old.relic))
				seen.append(item.relic)
	return owned == frozen

static func invalid_start() -> bool:
	var book := Cases.Book.new()
	var empty := book.document().duplicate(true)
	var options := P.Rules.generate_progression(2,book.profile)
	var provided := A.offers(2,Cases.U.snapshot(book.profile,"warrior"))
	var invalid: Dictionary = provided[0].duplicate(true)
	invalid.id = "bronze_shard"
	var foreign: Dictionary = options.artifacts.filter(func(o):
		return not provided.any(func(item): return item.id == o.id)
	).front()
	for item in [invalid,foreign]:
		var j := Cases.J.new(book)
		assert(not j.start(P.Rules.start(2,options.classes[0],item),8,true,true,false,true))
		assert(book.document() == empty)
	return true
