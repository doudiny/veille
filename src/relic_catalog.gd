extends RefCounted

const Encounters = preload("res://src/encounters.gd")
const Unlocks = preload("res://src/class_unlocks.gd")
const VERSION := 1
const RANKS := ["common", "rare", "legendary"]
static var models := _load()
static var starters := _load_starters()

# Les trois objets gardent leurs clés de départ, y compris pour les duels.
# Leur présence dans les récompenses dépend de la version de la traversée.
static func _load_starters() -> Dictionary:
	var items = Encounters.read("start").get("artifacts")
	var fields := {"wax":"hp", "bell":"draw", "thread":"dialogue"}
	if not items is Array or items.size() != fields.size(): return {}
	var index := {}
	for item in items:
		if not item is Dictionary or not fields.has(item.get("id")): return {}
		if index.has(item.id) or models.has(item.id) or not Encounters.positive(item.get(fields[item.id])): return {}
		for key in ["name","description"]:
			if not item.get(key) is String or item[key].strip_edges().is_empty(): return {}
		index[item.id] = item
	return index

static func _load() -> Dictionary:
	var data := Encounters.read("relics")
	var extra := Encounters.read("unlock_relics")
	if not valid(data) or extra.get("version") != VERSION or not extra.get("models") is Array:
		push_error("Données des artefacts absentes ou incompatibles")
		return {}
	var expected := []
	for tiers in Unlocks.RELICS.values(): expected.append_array(tiers.values())
	for model in extra.models:
		if not model is Dictionary or not model.get("id") in expected: return {}
		expected.erase(model.id)
	data.models = data.models + extra.models
	if not expected.is_empty() or not valid(data):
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

static func allows(id: String, content: Dictionary, unified: bool) -> bool:
	if unified and starters.has(id): return true
	return models.has(id) and Unlocks.allows_relic(id,content)

static func ids(rank: int, content := {}, unified := false) -> Array:
	var result := []
	if rank >= 0 and rank < RANKS.size():
		for id in models:
			if models[id].rarity == RANKS[rank] and Unlocks.allows_relic(id,content): result.append(id)
		if unified and rank == 0: result.append_array(starters.keys())
		result.sort()
	return result
