extends RefCounted

const Catalog = preload("res://src/relic_catalog.gd")
const Stats = preload("res://src/departure.gd").STAT_KEYS
const ORDER := [[0,1,2], [1,0,2], [2,1,0]]
const RESERVE_GOLD := 30
const FRAGMENT := 5000

# Les poids sont en points de base. Borner le transfert avant le produit,
# indépendamment pour chaque famille du boss, même à Chance extrême.
static func card_weights(luck: int) -> Array:
	var delta := clampi(luck,0,60)-10
	return [4500-90*delta,5000+75*delta,500+15*delta]

static func elite_weights(luck: int) -> Array:
	var delta := clampi(luck,0,75)-10
	return [6500-100*delta,3300+90*delta,200+10*delta]

static func boss_weights(luck: int) -> Array:
	var stat := clampi(luck,0,190)-10
	var relic := clampi(luck,0,40)-10
	return [4500-25*stat,500+25*stat,1500-50*relic,3400+45*relic,100+5*relic]

static func draw(prefix: String, purpose: String, low: int, high: int) -> int:
	var rng := RandomNumberGenerator.new()
	rng.seed = (prefix+purpose).hash()
	return rng.randi_range(low,high)

static func tier(weights: Array, roll: int) -> int:
	for i in weights.size():
		if roll < weights[i]: return i
		roll -= weights[i]
	return -1

# Une réserve vide change le rang servi sans modifier le jet d’origine.
static func choose_relic(prefix: String, rank: int, owned: Array, content := {}) -> String:
	if rank < 0 or rank >= ORDER.size(): return ""
	for available in ORDER[rank]:
		var pool := Catalog.ids(available,content).filter(func(id): return id not in owned)
		if not pool.is_empty():
			return pool[draw(prefix,"item",0,pool.size()-1)]
	return ""

static func boss_offers(prefix: String, luck: int, owned: Array, content := {}) -> Array:
	var weights := boss_weights(luck)
	var excluded := owned.duplicate()
	var remaining := Stats.duplicate()
	var offers := []
	for i in 3:
		var key := prefix+"boss/%d/" % i
		var kind := tier(weights,draw(key,"quality",0,9999))
		if kind >= 2:
			var id := choose_relic(key,kind-2,excluded,content)
			if not id.is_empty():
				offers.append({"relic":id})
				excluded.append(id)
				continue
			# Sécurité uniquement si l’intégralité du catalogue est indisponible.
			kind = tier(weights,draw(key,"fallback",0,4999))
		var index := draw(key,"stat",0,remaining.size()-1)
		offers.append({"stat":remaining.pop_at(index),"amount":2+kind})
	return offers

static func valid_choice(offer: Variant) -> bool:
	if not offer is Dictionary: return false
	if offer.has("relic"):
		return offer.size() == 1 and offer.relic is String and Catalog.models.has(offer.relic)
	return offer.size() == 2 and offer.get("stat") in Stats and offer.get("amount") is int and offer.amount in [2,3]

static func valid_offers(offers: Variant, owned: Array, content := {}) -> bool:
	if not offers is Array or offers.size() != 3: return false
	var excluded := owned.duplicate()
	for offer in offers:
		if not valid_choice(offer): return false
		if offer.has("relic") and not Catalog.Unlocks.allows_relic(offer.relic,content): return false
		var key: String = offer.get("relic",offer.get("stat"))
		if key in excluded: return false
		excluded.append(key)
	return true
