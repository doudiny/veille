extends RefCounted

# Conserver l’ordre de tirage pour reproduire les graines du duel.
const STAT_KEYS = ["intelligence", "vitality", "luck", "strength", "charisma"]
const STAT_LABELS = {
	"intelligence": "Intelligence",
	"vitality": "Vitalité",
	"luck": "Chance",
	"strength": "Force",
	"charisma": "Charisme",
}
const TRANSFERS = 4
const MAX_ATTEMPTS = 64

static func valid_profile(hero: Dictionary) -> bool:
	if not hero.get("base") is Dictionary or hero.base.size() != STAT_KEYS.size():
		return false
	if not STAT_KEYS.has(hero.get("stat")):
		return false
	for key in STAT_KEYS:
		var value = hero.base.get(key)
		if typeof(value) not in [TYPE_INT, TYPE_FLOAT] or value != floori(value):
			return false
	return hero.base[hero.stat] == hero.base.values().max()

static func _transfer(hero: Dictionary, stats: Dictionary, source: String, target: String) -> bool:
	if source == target or stats[source] <= hero.base[source] - 2 or stats[target] >= hero.base[target] + 2:
		return false
	stats[source] -= 1
	stats[target] += 1
	if stats[hero.stat] == stats.values().max():
		return true
	stats[source] += 1
	stats[target] -= 1
	return false

static func _move_point(hero: Dictionary, stats: Dictionary, rng: RandomNumberGenerator) -> bool:
	for attempt in MAX_ATTEMPTS:
		var source: String = STAT_KEYS[rng.randi_range(0, STAT_KEYS.size() - 1)]
		var target: String = STAT_KEYS[rng.randi_range(0, STAT_KEYS.size() - 1)]
		if _transfer(hero, stats, source, target):
			return true
	# En cas de rejets répétés, essayer chaque paire une seule fois.
	for source in STAT_KEYS:
		for target in STAT_KEYS:
			if _transfer(hero, stats, source, target):
				return true
	return false

static func generate(run_seed: int) -> Dictionary:
	var content: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/start.json"))
	var rng := RandomNumberGenerator.new()
	rng.seed = run_seed
	for hero in content.classes:
		if not valid_profile(hero):
			push_error("Profil de départ invalide " + str(hero.get("id")))
			content.classes = []
			return content
		var stats: Dictionary = hero.base.duplicate()
		for move in TRANSFERS:
			if not _move_point(hero, stats, rng):
				break
		hero.stats = stats
	return content

static func damage(hero: Dictionary) -> int:
	return 4 + floori(hero.stats[hero.stat] / 3.0)

static func start(run_seed: int, hero: Dictionary, artifact: Dictionary) -> Dictionary:
	return {
		"seed": run_seed, "hero": hero, "artifact": artifact, "world": 1,
		"max_hp": int(30 + 2 * hero.stats.vitality + artifact.get("hp", 0)),
		"first_hand": int(5 + artifact.get("draw", 0)),
		"dialogue_bonus": int(artifact.get("dialogue", 0))
	}
