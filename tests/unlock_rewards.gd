extends RefCounted

const Cases = preload("res://tests/unlock_cases.gd")
const P = Cases.P
const U = Cases.U
const C = Cases.C
const R = Cases.J.Rewards
const S = R.Special

static func check() -> bool:
	assert(S.Catalog.models.size() == 19)
	for rank in 3:
		var original: Array = Cases.Loot.Expected[rank].duplicate()
		original.sort()
		assert(S.Catalog.ids(rank) == original)
	for id in P.CLASSES:
		assert(schedule(id))
		for level in range(1,11):
			var p := Cases.profile(level)
			var before := p.duplicate(true)
			var content := U.snapshot(p,id)
			assert(not content.is_empty() and p == before)
			var frozen := content.duplicate(true)
			var view := Cases.catalog(id,content)
			var service := R.new(view,id)
			assert(pools(id,level,view,service))
			assert(relics(id,content,p))
			assert(draws(id,content,service))
			assert(content == frozen and p == before)
			if id == "mage": assert(grimoire(content,view))
		# Seul le niveau du Guerrier étend les offres de toutes les classes.
		var mixed := Cases.profile(1)
		mixed.class_xp.warrior = 1075
		assert(relics(id,U.snapshot(mixed,id),mixed))
		mixed = Cases.profile(10)
		mixed.class_xp.warrior = 100
		assert(relics(id,U.snapshot(mixed,id),mixed))
	print("Offres · 3 classes × 10 niveaux × graines 1 à 32 · Chance 10, ordinaires, élites et dons")
	return true

static func schedule(id: String) -> bool:
	var cumulative := []
	for level in range(2,11):
		var xp: int = P.THRESHOLDS[level-1]
		var expected := Cases.rewards(id,level)
		assert(U.rewards(id,xp-1,xp) == expected,str(id,level))
		assert(U.rewards(id,xp,xp).is_empty() and U.rewards(id,0,xp-1) == cumulative)
		cumulative.append_array(expected)
		assert(U.rewards(id,0,xp) == cumulative)
	return true

static func pools(id: String, level: int, view: Dictionary, service: R) -> bool:
	var base := C.Catalog.starting(id)
	var counts: Array = Cases.BASE[id].duplicate()
	for rank in Cases.CARDS[id]:
		for suffix in Cases.CARDS[id][rank]:
			var key: String = id+"."+suffix
			var index := ["c","r","l"].find(suffix.left(1))
			assert((key in service.pools[index]) == (rank <= level),str(level,key))
			if rank <= level: counts[index] += 1
	var total: int = counts[0]+counts[1]+counts[2]
	assert(view.general.size() == total and not service.provisional)
	assert(base.general.size() == Cases.BASE[id][0]+Cases.BASE[id][1]+Cases.BASE[id][2]+6)
	assert(base.order.size() == 9 and base.order == view.order and base.race_cards == view.race_cards)
	assert(view.models.has_all(base.models.keys()))
	for race in base.race_cards:
		assert(C.Instance.initial(view,race) == C.Instance.initial(base,race))
	for rank in 3:
		assert(service.pools[rank].size() == counts[rank])
		for key in service.pools[rank]:
			assert(view.models[key].class_id == id and view.models[key].rarity == R.RANKS[rank])
			assert(key not in base.order and key not in base.race_cards.values())
		var slots := service.choose("qa/",[rank,rank,rank])
		assert(unique(slots,service))
	return true

static func relics(id: String, content: Dictionary, p: Dictionary) -> bool:
	for rank in 3:
		var expected: Array = Cases.Loot.Expected[rank].duplicate()
		for source in Cases.RELICS:
			for level in Cases.RELICS[source]:
				var key: String = Cases.RELICS[source][level]
				var tier := 0 if key in Cases.COMMON else 1
				var eligible: bool = (source == "warrior" or source == id) and p.class_xp[source] >= P.THRESHOLDS[level-1]
				assert(U.allows_relic(key,content) == eligible,str(id,key,p.class_xp))
				assert(S.Catalog.models[key].rarity == R.RANKS[tier])
				if tier == rank and eligible: expected.append(key)
		expected.sort()
		assert(S.Catalog.ids(rank,content) == expected,str(id,rank,p.class_xp))
	# Épuiser tous les modèles sauf un pour vérifier aussi les replis.
	var offered := []
	for rank in 3: offered.append_array(S.Catalog.ids(rank,content))
	for key in offered:
		var owned := offered.duplicate()
		owned.erase(key)
		assert(S.choose_relic("qa/",2,owned,content) == key)
	assert(S.choose_relic("qa/",1,offered,content).is_empty())
	assert(S.boss_offers("qa/",10,offered,content).all(func(o): return o.has("stat")))
	return true

static func unique(slots: Array, service: R) -> bool:
	var seen := []
	for slot in slots:
		assert(slot.rank == slot.rolled and slot.id in service.pools[slot.rank] and slot.id not in seen)
		seen.append(slot.id)
	return seen.size() == 3

static func draws(id: String, content: Dictionary, service: R) -> bool:
	var original := R.new(C.Catalog.starting(id),id)
	var owned := ["coffin_nail","hound_fang"]
	for n in range(1,33):
		for kind in ["ordinary","elite","boss"]:
			var drop := service.generate(n,1,"7b",kind,10,["watcher"],owned,true,content)
			var old := original.generate(n,1,"7b",kind,10,["watcher"],owned,true)
			for field in ["gold","fragment","source","relic_roll"]:
				assert(drop.get(field) == old.get(field))
			if kind == "boss":
				assert(drop.boss_offers.size() == 3)
				var used := owned.duplicate()
				for i in 3:
					var item: Dictionary = drop.boss_offers[i]
					var was: Dictionary = old.boss_offers[i]
					if was.has("relic"):
						assert(item.has("relic") and item.relic not in used and U.allows_relic(item.relic,content))
						assert(S.Catalog.models[item.relic].rarity == S.Catalog.models[was.relic].rarity)
						used.append(item.relic)
					else: assert(was == item)
				continue
			if kind == "elite":
				assert(drop.relic not in owned and drop.relic in S.Catalog.ids(drop.relic_roll,content))
			assert(unique(drop.slots,service))
			for i in 3: assert(drop.slots[i].rolled == old.slots[i].rolled)
	return true

# Génération temporaire, vérification du tirage suivant après restauration
# puis suppression des exemplaires temporaires à la revanche.
static func grimoire(content: Dictionary, view: Dictionary) -> bool:
	var choices := P.Rules.generate(16)
	var run := P.Rules.start(16,choices.classes[1],choices.artifacts[0])
	run.content = content
	var f := C.new(run,16)
	assert(f.catalog.general == view.general)
	var original := f.deck.duplicate(true)
	f.mage.grimoire(f.deck,f.catalog,f.hand,16)
	var copy := preload("res://tests/relic_combat_checks.gd").restored(f)
	for fight in [f,copy]:
		fight.mage.grimoire(fight.deck,fight.catalog,fight.hand,16)
		for item in fight.deck.instances.slice(10):
			assert(item.temporary and item.card_id != "mage.l06" and view.models[item.card_id] in view.general)
	assert(f.deck == copy.deck and f.snapshot() == copy.snapshot() and f.deck.instances.size() == 42)
	f.restart()
	return f.deck == original
