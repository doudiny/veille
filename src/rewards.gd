extends RefCounted

const Encounters = preload("res://src/encounters.gd")
const Special = preload("res://src/special_rewards.gd")
const Unlocks = preload("res://src/class_unlocks.gd")
const RANKS = ["common","rare","legendary"]
const LABELS = ["Commune","Rare","Légendaire"]
const SYMBOLS = ["◆","◆◆","◆◆◆"]
const SCALE = 10000
static var rules := Encounters.read("rewards")
var pools := [[],[],[]]
var provisional := false
var version: int
# Version de la réserve de modèles, indépendante du flux commun de salle.
const MAGE_POOL_VERSION := 1
const ROGUE_POOL_VERSION := 1
const POOL_VERSIONS := {"mage":MAGE_POOL_VERSION, "rogue":ROGUE_POOL_VERSION}
var pool_version := 0

# Liste positive de modèles. Aucune exploration du deck ni des autres catalogues.
func _init(catalog: Dictionary, class_id: String, candidates: Variant = null) -> void:
	version = catalog.version
	if catalog.has("general") and candidates == null:
		pool_version = POOL_VERSIONS.get(class_id, 0)
	var entries: Array = [] if candidates == null else candidates
	if candidates == null and catalog.has("general"):
		entries = catalog.general
	elif candidates == null and rules.starter_fallback.has(str(version)):
		provisional = true
		for id in rules.starter_fallback[str(version)]:
			entries.append({"id":id,"rarity":"common"})
	var seen := {}
	for item in entries:
		var model: Dictionary = catalog.models.get(item.id,{})
		var rank := RANKS.find(item.rarity)
		if rank < 0 or seen.has(item.id) or model.get("class_id") != class_id: continue
		if item.id in catalog.race_cards.values() or not item.get("eligible",true): continue
		if item.get("origin","class") != "class" or model.get("origin","class") != "class": continue
		if not model.get("reward_eligible",true): continue
		seen[item.id] = true
		pools[rank].append(item.id)
	for pool in pools: pool.sort()

static func weights(world: int, luck: int) -> Array:
	var base: Array = rules.rarity[world-1]
	# Saturer le transfert avant la multiplication, sans plafonner la Chance.
	var transfer: int = base[0]
	if luck < 10+ceili(base[0]/90.0):
		transfer = 90*(maxi(luck,0)-10)
	var rare := roundi(transfer*5.0/6.0)
	return [base[0]-transfer,base[1]+rare,base[2]+transfer-rare]

static func rank_for(weights_by_rank: Array, roll: int) -> int:
	if roll < weights_by_rank[0]: return 0
	return 1 if roll < weights_by_rank[0]+weights_by_rank[1] else 2

static func key(seed_value: int, world: int, room: String) -> String:
	return "reward/%d/%d/%d/%s/" % [rules.version,seed_value,world,room]

static func draw(prefix: String, purpose: String, low: int, high: int) -> int:
	return Special.draw(prefix,purpose,low,high)

func generate(seed_value: int, world: int, room: String, category: String, luck: int, initial: Array,
		owned: Array = [], special := false, content := {}) -> Dictionary:
	var prefix := key(seed_value,world,room)
	var bounds: Array = rules.gold[category][world-1]
	var result := {"version":rules.version,"catalog":version,"category":category,
		"gold":draw(prefix,"gold",bounds[0],bounds[1]),"paid":false}
	var elite := special and category == "elite"
	if special and category in ["elite","boss"]:
		result.relic_version = Special.Catalog.VERSION
		result.luck = luck
		if category == "boss":
			result.boss_offers = Special.boss_offers(prefix,luck,owned,content)
			result.fragment = true
			if not initial.is_empty(): result.source = initial[0]
			return result
		var rank := rank_for(Special.elite_weights(luck),draw(prefix,"relic/rank",0,SCALE-1))
		result.relic_roll = rank
		result.relic = Special.choose_relic(prefix+"relic/",rank,owned,content)
		if result.relic.is_empty(): result.gold += Special.RESERVE_GOLD
	if category != "ordinary" and not elite: return result
	result.luck = luck
	# À la victoire tous les membres initiaux sont vaincus. Les invocations
	# n'appartiennent jamais à cette liste, même après réutilisation d'une place.
	var guaranteed: bool = initial.size() == 1 and Encounters.events.models.has(initial[0])
	result.fragment = guaranteed or draw(prefix,"fragment",0,SCALE-1) < (Special.FRAGMENT if elite else rules.fragment)
	if guaranteed:
		result.source = initial[0]
	elif result.fragment and not initial.is_empty():
		result.source = initial[draw(prefix,"source",0,initial.size()-1)]
	var distribution := Special.card_weights(luck) if elite else weights(world,luck)
	var rolls := []
	for slot in 3:
		rolls.append(rank_for(distribution,draw(prefix,"rank/%d" % slot,0,SCALE-1)))
	result.slots = choose(prefix+"catalog/%d/" % version,rolls)
	result.provisional = provisional
	if pool_version:
		result.pool_version = pool_version
	return result

func choose(prefix: String, rolls: Array) -> Array:
	var slots := []
	var remaining := pools.duplicate(true)
	for i in rolls.size():
		var wanted: int = rolls[i]
		var rank := wanted
		while rank >= 0 and remaining[rank].is_empty(): rank -= 1
		if rank < 0:
			rank = wanted+1
			while rank < remaining.size() and remaining[rank].is_empty(): rank += 1
		if rank == remaining.size(): break
		var pool: Array = remaining[rank]
		var index := draw(prefix,"model/%d" % i,0,pool.size()-1)
		slots.append({"id":pool.pop_at(index),"rolled":wanted,"rank":rank})
	return slots

# Lire le reçu sauvegardé sans relancer un tirage, même si le vivier s'étoffe.
static func valid(v: Dictionary, entry: Dictionary, room: String, kind: String, catalog: Dictionary, mode: String, world: int,
		owned: Array = []) -> bool:
	if not entry.get("content",{}) is Dictionary: return false
	var content: Dictionary = entry.get("content",{})
	var category := "ordinary" if kind == "combat" else kind
	var enhanced: bool = entry.get("special",false) and category in ["elite","boss"]
	if not v.loot is Dictionary or (not enhanced and category not in ["ordinary","elite","mini"]): return false
	var receipt: Dictionary = v.loot
	if receipt.get("version") not in [1,rules.version] or receipt.get("catalog") != catalog.version: return false
	if receipt.get("run_id") != entry.id or receipt.get("room") != room or receipt.get("category") != category: return false
	var bounds: Array = rules.gold[category][world-1]
	if receipt.get("paid") != true or not receipt.get("gold") is int: return false
	if not receipt.get("bounty") is int or receipt.bounty < 0 or receipt.bounty > entry.bounty_gold: return false
	var gold: int = receipt.gold
	if enhanced:
		if receipt.get("relic_version") != Special.Catalog.VERSION or not receipt.get("luck") is int or receipt.luck < 0: return false
		if category == "elite":
			if not receipt.get("relic") is String or receipt.relic in owned or receipt.get("relic_roll") not in [0,1,2]: return false
			if receipt.relic == "":
				if not Special.Catalog.models.keys().all(func(key): return key in owned or not Unlocks.allows_relic(key,content)): return false
				gold -= Special.RESERVE_GOLD
			elif not Special.Catalog.models.has(receipt.relic) or not Unlocks.allows_relic(receipt.relic,content): return false
		elif mode != "reward" or v.has("reward") or v.get("offers") != []: return false
	elif receipt.has("relic_version") or receipt.has("relic") or receipt.has("boss_offers"): return false
	if gold < bounds[0] or gold > bounds[1]: return false
	if category == "boss":
		return receipt.get("fragment") == true and receipt.get("source") == v.encounter and Special.valid_offers(receipt.get("boss_offers"),owned,content)
	if category != "ordinary" and not enhanced:
		return mode == "map" and not v.has("offers") and not v.has("reward") and not receipt.has("fragment")
	if not receipt.get("luck") is int or receipt.luck < 0 or not receipt.get("fragment") is bool: return false
	if receipt.fragment != receipt.has("source"): return false
	if Encounters.events.groups.has(v.encounter) and receipt.get("source") != v.encounter: return false
	if receipt.fragment and receipt.source not in Encounters.group(v.encounter).get("positions",[]): return false
	if not entry.get("fragment_rolls") is Dictionary or entry.fragment_rolls.get(room) != receipt.get("source",""): return false
	if not receipt.get("slots") is Array or not v.get("offers") is Array or receipt.slots.size() != v.offers.size() or v.offers.size() > 3: return false
	if not receipt.get("provisional") is bool: return false
	for i in v.offers.size():
		var slot = receipt.slots[i]
		var id = v.offers[i]
		if not slot is Dictionary or slot.get("id") != id or v.offers.find(id) != i: return false
		if not id is String or not Unlocks.allows_card(id,content): return false
		if not catalog.models.has(id) or catalog.models[id].get("class_id") != entry.class_id or id in catalog.race_cards.values(): return false
		if slot.get("rank") not in [0,1,2] or slot.get("rolled") not in [0,1,2]: return false
		if receipt.provisional and (slot.rank != 0 or id not in rules.starter_fallback.get(str(catalog.version),[])): return false
		if not receipt.provisional and (slot.rank != slot.rolled or catalog.models[id].get("rarity") != RANKS[slot.rank]): return false
	# Avant les catalogues généraux, le Reliquaire et le Pilleur recevaient des cartes de départ.
	# Leurs rangs et paiements sont déjà figés, y compris pour les visites quittées.
	var pool: int = POOL_VERSIONS.get(entry.class_id, 0) if catalog.has("general") else 0
	if receipt.has("pool_version"):
		if not pool or receipt.pool_version != pool or receipt.version != rules.version or receipt.provisional:
			return false
	elif pool and not receipt.provisional:
		return false
	if catalog.has("general") and receipt.version == rules.version:
		if v.offers.size() != 3 or (receipt.provisional and not pool):
			return false
	if mode == "reward": return not v.has("reward")
	return mode == "map" and (v.get("reward") == "" or v.get("reward") in v.offers)
