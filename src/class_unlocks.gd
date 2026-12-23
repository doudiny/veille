extends RefCounted

# Révision des accès, indépendante de la version des mondes et des decks.
# Les parties sans instantané gardent les listes complètes de 3a.5c.1.
const VERSION := 1
const THRESHOLDS := [0, 100, 200, 325, 475, 650, 850, 1075, 1325, 1600]
const CARDS := {
	"warrior": {3:["warrior.c06","warrior.r03"], 5:["warrior.c12","warrior.r06"],
		7:["warrior.c03","warrior.r02"], 10:["warrior.l05"]},
	"mage": {3:["mage.c13","mage.r07"], 5:["mage.c11","mage.r06"],
		7:["mage.c05","mage.r08"], 10:["mage.l07"]},
	"rogue": {3:["rogue.c09","rogue.r15"], 5:["rogue.c11","rogue.r13"],
		7:["rogue.c13","rogue.r11"], 10:["rogue.l10"]},
}
const RELICS := {
	"warrior": {4:"watch_gauntlet", 8:"rampart_spur"},
	"mage": {4:"vigil_inkwell", 8:"fourth_seal"},
	"rogue": {2:"gold_tooth", 4:"gravedigger_shovel", 8:"mortician_needle"},
}
# Le choix en cours de traversée et ses passifs seront traités au lot 4.
const PATHS := {
	"warrior": {1:"guardian", 6:"weapon_master", 9:"berserker"},
	"mage": {1:"elementalist", 6:"illusionist", 9:"necromancer"},
	"rogue": {1:"bounty_hunter", 6:"desecrator", 9:"gambler"},
}

static func level(xp: int) -> int:
	for rank in range(THRESHOLDS.size(), 1, -1):
		if xp >= THRESHOLDS[rank - 1]:
			return rank
	return 1

static func snapshot(profile: Dictionary, id: String) -> Dictionary:
	if not CARDS.has(id): return {}
	var xp: Dictionary = profile.get("class_xp", {})
	# Les deux objets du Guerrier sont universels, les autres exigent la
	# mécanique de leur classe. Aucun accès ne dépend du profil en combat.
	return {"version": VERSION, "class_id": id, "level": level(xp.get(id, 0)),
		"warrior_level": level(xp.get("warrior", 0))}

static func valid_snapshot(content: Variant) -> bool:
	if not content is Dictionary or content.size() != 4: return false
	if content.get("version") != VERSION or not CARDS.has(content.get("class_id")): return false
	for key in ["level", "warrior_level"]:
		if not content.get(key) is int or content[key] < 1 or content[key] > THRESHOLDS.size(): return false
	return content.class_id != "warrior" or content.level == content.warrior_level

static func rewards(id: String, before: int, after: int) -> Array:
	var result := []
	if not CARDS.has(id): return result
	for rank in range(level(before) + 1, level(after) + 1):
		for card in CARDS[id].get(rank, []):
			result.append({"kind":"card", "id":card, "level":rank})
		if RELICS[id].has(rank):
			result.append({"kind":"relic", "id":RELICS[id][rank], "level":rank})
	return result

static func allows_relic(id: String, content: Dictionary) -> bool:
	for owner in RELICS:
		var rank = RELICS[owner].find_key(id)
		if rank == null: continue
		if content.get("version") != VERSION: return false
		if owner == "warrior":
			return content.get("warrior_level", 0) >= rank
		return content.get("class_id") == owner and content.get("level", 0) >= rank
	return true

static func allows_card(id: String, content: Dictionary) -> bool:
	var owner := id.get_slice(".", 0)
	if not CARDS.has(owner): return true
	for rank in CARDS[owner]:
		if id not in CARDS[owner][rank]: continue
		if content.is_empty(): return rank < 10
		return content.get("version") == VERSION and content.get("class_id") == owner and content.get("level", 0) >= rank
	return true

# Ne jamais modifier les dictionnaires du cache partagé. La même liste
# gouverne les offres de salle et les créations aléatoires du Reliquaire.
static func apply_to(catalog: Dictionary, content: Dictionary) -> Dictionary:
	if content.is_empty() or not catalog.has("general"): return catalog
	var result := catalog.duplicate()
	var pool: Array = catalog.general.filter(func(model): return allows_card(model.id, content))
	var mastery: Dictionary = catalog.get("mastery", {})
	if not mastery.is_empty() and allows_card(mastery.id, content) and not catalog.models.has(mastery.id):
		result.models = catalog.models.duplicate()
		result.models[mastery.id] = mastery
		result.models.make_read_only()
		pool.append(mastery)
	pool.make_read_only()
	result.general = pool
	result.make_read_only()
	return result
