extends RefCounted

const Catalog = preload("res://src/relic_catalog.gd")
const VERSION := 1

static func model(id: String) -> Dictionary:
	if Catalog.starters.has(id): return Catalog.starters[id].duplicate()
	if not Catalog.models.has(id): return {}
	var item: Dictionary = Catalog.models[id]
	return {"id":id, "name":item.name, "description":item.effect}

# Flux local du sanctuaire. Ni l'ordre des modèles dans les fichiers, ni
# les tirages des corps, du monde et des salles ne déplacent ces choix.
static func offers(seed_value: int, content: Dictionary) -> Array:
	if not Catalog.Unlocks.valid_snapshot(content): return []
	var historical := Catalog.starters.keys()
	var common := Catalog.ids(0,content)
	if historical.is_empty() or common.size() < 2: return []
	historical.sort()
	var rng := RandomNumberGenerator.new()
	rng.seed = ("artifact/%d/%d/%s" % [VERSION,seed_value,content.class_id]).hash()
	var result := [model(historical[rng.randi_range(0,historical.size()-1)])]
	for i in 2:
		result.append(model(common.pop_at(rng.randi_range(0,common.size()-1))))
	return result

# L'offre du sanctuaire est conservée par identifiants dans l'historique.
# Ne relancer aucun tirage à la lecture, même si le catalogue s'agrandit.
static func valid_start(entry: Dictionary) -> bool:
	if entry.get("artifact_version") != VERSION or entry.get("special") != true: return false
	if entry.get("progression") != true or not Catalog.Unlocks.valid_snapshot(entry.get("content")): return false
	if entry.get("class_id") != entry.content.class_id: return false
	var ids = entry.get("artifact_offers")
	if not ids is Array or ids.size() != 3 or entry.get("artifact_id") not in ids: return false
	if not Catalog.starters.has(ids[0]) or ids[1] == ids[2]: return false
	var pool := Catalog.ids(0,entry.content)
	return ids[1] in pool and ids[2] in pool

# Les effets de départ sont déduits de la collection à cet instant.
# Les PV déjà soignés n'en font pas partie.
static func bonuses(owned: Array) -> Dictionary:
	var result := {}
	for id in owned:
		if not Catalog.starters.has(id): continue
		var item: Dictionary = Catalog.starters[id]
		for key in ["hp","draw","dialogue"]:
			if item.has(key): result[key] = item[key]
	return result
