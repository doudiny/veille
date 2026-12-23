extends RefCounted

const Encounters = preload("res://src/encounters.gd")
const VERSION := 1
const RANKS := ["common", "rare", "legendary"]
static var models := _load()

static func _load() -> Dictionary:
	var data := Encounters.read("relics")
	if not valid(data):
		push_error("Catalogue de reliques invalide")
		return {}
	var index := {}
	for model in data.models:
		index[model.id] = model
	return index

static func valid(data: Dictionary) -> bool:
	if data.get("version") != VERSION or not data.get("models") is Array: return false
	var seen := {}
	var tiers := {}
	for model in data.models:
		if not model is Dictionary or model.get("rarity") not in RANKS: return false
		for key in ["id", "name", "effect"]:
			if not model.get(key) is String or model[key].strip_edges().is_empty(): return false
		if seen.has(model.id) or not model.id.is_valid_ascii_identifier(): return false
		seen[model.id] = true
		tiers[model.rarity] = true
	return tiers.size() == RANKS.size()

static func ids(rank: int) -> Array:
	var result := []
	if rank >= 0 and rank < RANKS.size():
		for id in models:
			if models[id].rarity == RANKS[rank]: result.append(id)
		result.sort()
	return result
