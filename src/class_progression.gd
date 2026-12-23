extends RefCounted

const Abbey = preload("res://src/abbey.gd")
const RANK_XP = 5
const BOSS_XP = 25
const Unlocks = preload("res://src/class_unlocks.gd")
const THRESHOLDS = Unlocks.THRESHOLDS
const MAX_LEVEL = 10
const REQUIREMENTS = {"mage": "warrior", "rogue": "mage"}
const UNLOCK_LEVEL = 2

# Lire les accès historiques sans altérer le profil ni l’incarnation en cours.
# Au prochain départ, figer ce choix AVANT l’incrément du compteur des vies.
static func _legacy(profile: Dictionary) -> bool:
	return profile.get("legacy_classes", not profile.has("class_xp") and profile.get("started", 0) > 0)

static func initialize(profile: Dictionary) -> void:
	if not profile.has("class_xp"):
		profile.legacy_classes = _legacy(profile)
		profile.class_xp = {"warrior": 0, "mage": 0, "rogue": 0}

static func threshold(rank: int) -> int:
	return THRESHOLDS[rank - 1] if rank >= 1 and rank <= MAX_LEVEL else 0

static func level(xp: int) -> int:
	return Unlocks.level(xp)

static func unlocked(profile: Dictionary, id: String) -> bool:
	if not REQUIREMENTS.has(id):
		return id == "warrior"
	var required_xp: int = profile.get("class_xp", {}).get(REQUIREMENTS[id], 0)
	return _legacy(profile) or required_xp >= threshold(UNLOCK_LEVEL)

static func status(profile: Dictionary, id: String) -> Dictionary:
	var xp := clampi(profile.get("class_xp", {}).get(id, 0), 0, threshold(MAX_LEVEL))
	var rank := level(xp)
	return {
		"id": id, "level": rank, "xp": xp, "floor_xp": threshold(rank),
		"next_xp": threshold(rank + 1), "unlocked": unlocked(profile, id),
	}

# Même calcul à la clôture et à la vérification du reçu, sans toucher au profil.
static func report(profile: Dictionary, entry: Dictionary) -> Dictionary:
	if not entry.get("progression", false) or entry.get("custom_seed", false):
		return {}
	if not entry.get("adventure", false) or entry.result not in ["death", "abandoned", "world_test", "final_win"]:
		return {}
	var id: String = entry.class_id
	var before: int = profile.class_xp[id]
	# Le fragment final fait foi même si l’on abandonne avant de choisir le don.
	var boss: bool = entry.result in ["world_test", "final_win"] or entry.get("fragments", {}).has(Abbey.END)
	var gained: int = entry.depth * RANK_XP + (BOSS_XP if boss else 0)
	var after := mini(before + gained, threshold(MAX_LEVEL))
	var opened := []
	var next_id = REQUIREMENTS.find_key(id)
	if next_id != null and not unlocked(profile, next_id) and after >= threshold(UNLOCK_LEVEL):
		opened.append(next_id)
	var receipt := {
		"class_id": id, "before": before, "after": after, "gained": gained,
		"depth": entry.depth, "boss": boss, "unlocked": opened,
	}
	# Les anciens bilans restent lisibles sans publicité rétroactive.
	if entry.has("content") or entry.has("unlock_version"):
		receipt.rewards = Unlocks.rewards(id, before, after)
	return receipt

# Rejouer uniquement les reçus d’XP, dans l’ordre des incarnations déjà
# contrôlé par le stockage. Les anciennes entrées restent sans crédit.
static func valid_history(profile: Dictionary, history: Array) -> bool:
	if profile.has("class_xp") != profile.has("legacy_classes"):
		return false
	if not profile.get("class_xp", {}) is Dictionary or not profile.get("legacy_classes", false) is bool:
		return false
	if profile.get("legacy_classes", false) and (history.is_empty() or history.front().has("progression")):
		return false
	var expected := {"legacy_classes": profile.get("legacy_classes", false)}
	initialize(expected)
	for entry in history:
		if entry.has("progression") or entry.has("custom_seed"):
			if entry.get("adventure") != true or not profile.has("class_xp"):
				return false
			if not entry.get("progression") is bool or not entry.get("custom_seed") is bool:
				return false
			if not entry.get("depth") is int or entry.depth < 0 or entry.depth >= Abbey.RANKS.size():
				return false
			if entry.progression and not unlocked(expected, entry.class_id):
				return false
		if entry.has("content"):
			if not entry.get("progression", false) or not entry.content is Dictionary: return false
			if entry.content != Unlocks.snapshot(expected, entry.class_id): return false
		if entry.has("unlock_version"):
			if entry.unlock_version != Unlocks.VERSION or entry.has("content") or entry.result == "active": return false
			if not entry.get("progression", false) or entry.get("custom_seed", false): return false
		for relic in entry.get("relics", []):
			if not Unlocks.allows_relic(relic, entry.get("content", {})): return false
		var receipt := report(expected, entry)
		if receipt.is_empty():
			if entry.has("experience"):
				return false
		else:
			if not entry.get("experience") is Dictionary or entry.experience != receipt:
				return false
			expected.class_xp[entry.class_id] = receipt.after
	return not profile.has("class_xp") or profile.class_xp == expected.class_xp
