extends SceneTree

# Mesure du tirage des récompenses, sans pilote ni réglage de difficulté.
# Chaque classe conserve sa propre liste de cartes. Les rangs, l’or et les
# fragments doivent être déterministes pour la même salle et la même Chance.
const J = preload("res://src/journey.gd")
const S = preload("res://src/special_rewards.gd")
const Rules = preload("res://src/departure.gd")
const HOSTS = ["watcher","watcher","bell_ringer"]
const N = 20000

func _initialize() -> void:
	if not OS.is_debug_build():
		quit(1)
		return
	var ok := sample() and boundaries()
	if ok: print("OK / Distributions 3a.5a · élite et boss · graines 1 à ",N)
	quit(0 if ok else 1)

static func boundaries() -> bool:
	assert(S.elite_weights(10) == [6500,3300,200])
	assert(S.card_weights(10) == [4500,5000,500])
	assert(S.boss_weights(10) == [4500,500,1500,3400,100])
	assert(S.elite_weights(5) == [7000,2850,150])
	assert(S.card_weights(5) == [4950,4625,425])
	assert(S.boss_weights(5) == [4625,375,1750,3175,75])
	assert(S.elite_weights(12) == [6300,3480,220])
	assert(S.card_weights(12) == [4320,5150,530])
	assert(S.boss_weights(12) == [4450,550,1400,3490,110])
	for luck in range(201)+[9223372036854775807]:
		for w in [S.elite_weights(luck),S.card_weights(luck),S.boss_weights(luck)]:
			assert(w.min() >= 0 and w.reduce(func(a,b): return a+b) == 10000)
			if w.size() == 5: assert(w[0]+w[1] == 5000)
	return true

static func matches(label: String, observed: Array, expected: Array) -> bool:
	var total: int = observed.reduce(func(a,b): return a+b)
	assert(total > 0 and observed.size() == expected.size())
	print(label," · effectif ",total," · attendu (sur 10 000) ",expected," · observé ",observed)
	for i in expected.size():
		var p: float = expected[i]/10000.0
		# Seuil de détection d'un écart structurel sur cet échantillon fixe.
		assert(absf(observed[i]-p*total) <= 5*sqrt(total*p*(1-p))+1,label)
	return true

static func sample() -> bool:
	var cards := [0,0,0]
	var elite := [0,0,0]
	var bosses := [0,0,0,0,0]
	var splits := [0,0,0,0]
	var fragments := [0,0]
	var sources := [0,0]
	var service := J.Rewards.new(J.C.Catalog.starting("warrior"),"warrior")
	for n in range(1,N+1):
		var loot := service.generate(n,1,"7b","elite",10,HOSTS,[],true)
		assert(loot.gold in range(20,31) and loot.slots.size() == 3)
		var rank := J.Rewards.RANKS.find(J.Relics.rarity(loot.relic))
		assert(rank >= 0)
		elite[rank] += 1
		fragments[int(loot.fragment)] += 1
		if loot.fragment:
			assert(loot.source in HOSTS)
			sources[int(loot.source == "bell_ringer")] += 1
		var ids := {}
		for slot in loot.slots:
			cards[slot.rolled] += 1
			ids[slot.id] = true
		assert(ids.size() == 3)
		var boss := service.generate(n,1,"15a","boss",10,["great_ringer"],[],true)
		assert(boss.gold in range(50,76) and boss.boss_offers.size() == 3)
		var stats := {}
		var relics := {}
		for offer in boss.boss_offers:
			if offer.has("stat"):
				assert(offer.stat in Rules.STAT_KEYS and offer.amount in [2,3])
				stats[offer.stat] = true
				bosses[offer.amount-2] += 1
			else:
				var tier := J.Rewards.RANKS.find(J.Relics.rarity(offer.relic))
				assert(tier >= 0)
				relics[offer.relic] = true
				bosses[tier+2] += 1
		assert(stats.size()+relics.size() == 3)
		splits[relics.size()] += 1
	assert(matches("Élite · rang des cartes",cards,[4500,5000,500]))
	assert(matches("Élite · rang de la relique",elite,[6500,3300,200]))
	assert(matches("Élite · absence / présence de fragment",fragments,[5000,5000]))
	assert(matches("Source du fragment · doublon, unique",sources,[6667,3333]))
	assert(matches("Boss · +2, +3, commune, rare, légendaire",bosses,[4500,500,1500,3400,100]))
	assert(matches("Boss · zéro à trois reliques",splits,[1250,3750,3750,1250]))
	return true
