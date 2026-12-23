extends RefCounted

const Races = preload("res://src/races.gd")
const Progression = preload("res://src/class_progression.gd")
const Artifacts = preload("res://src/artifact_rules.gd")
const BODY_STREAM = 0x434c415353

const STAT_KEYS = ["strength", "dexterity", "vitality", "intelligence", "luck", "charisma"]
const STAT_LABELS = {
	"strength": "Force",
	"dexterity": "Dextérité",
	"vitality": "Vitalité",
	"intelligence": "Intelligence",
	"luck": "Chance",
	"charisma": "Charisme",
}
const BASE_TOTAL = 60
const BUDGET_SPREAD = 3
const MAX_DEVIATION = 2
const TRANSFERS = 4
const MAX_ATTEMPTS = 64

static func total(stats: Dictionary) -> int:
	var result := 0
	for key in STAT_KEYS:
		result += int(stats[key])
	return result

static func valid_profile(hero: Dictionary) -> bool:
	if not hero.get("base") is Dictionary or hero.base.size() != STAT_KEYS.size():
		return false
	if not STAT_KEYS.has(hero.get("stat")):
		return false
	for key in STAT_KEYS:
		var value = hero.base.get(key)
		if typeof(value) not in [TYPE_INT, TYPE_FLOAT] or value != floori(value):
			return false
	if not hero.get("damage") is Dictionary:
		return false
	for field in ["base", "factor", "divisor"]:
		var number = hero.damage.get(field)
		if typeof(number) not in [TYPE_INT, TYPE_FLOAT] or number != floori(number):
			return false
	return hero.damage.divisor > 0 and total(hero.base) == BASE_TOTAL and hero.base[hero.stat] == hero.base.values().max()

static func _vary_budget(hero: Dictionary, stats: Dictionary, rng: RandomNumberGenerator) -> void:
	# Six tirages binaires favorisent les totaux proches de 60.
	var delta := -BUDGET_SPREAD
	for roll in range(2 * BUDGET_SPREAD):
		delta += rng.randi_range(0, 1)
	var step := signi(delta)
	for point in absi(delta):
		var eligible: Array[String] = []
		for key in STAT_KEYS:
			if abs(stats[key] + step - hero.base[key]) > MAX_DEVIATION:
				continue
			stats[key] += step
			if stats[hero.stat] == stats.values().max():
				eligible.append(key)
			stats[key] -= step
		stats[eligible[rng.randi_range(0, eligible.size() - 1)]] += step

static func _transfer(hero: Dictionary, stats: Dictionary, source: String, target: String) -> bool:
	if source == target or stats[source] <= hero.base[source] - MAX_DEVIATION or stats[target] >= hero.base[target] + MAX_DEVIATION:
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

static func generate(run_seed: int, unlocks: Array = []) -> Dictionary:
	var content := generate_base(run_seed)
	content.races = Races.catalog(STAT_KEYS)
	Races.assign_races(content.classes, Races.available(content.races, unlocks), run_seed)
	return content

static func generate_progression(run_seed: int, profile: Dictionary) -> Dictionary:
	var content := generate_base(run_seed)
	content.races = Races.catalog(STAT_KEYS)
	var available: Array = content.classes.filter(func(hero): return Progression.unlocked(profile, hero.id))
	content.classes = available.duplicate()
	if available.is_empty():
		return content
	# Garder les profils de base. Les corps supplémentaires ont leurs propres
	# jets, sans toucher au tirage des peuples ni à celui des autres classes.
	var rng := RandomNumberGenerator.new()
	rng.seed = run_seed ^ BODY_STREAM
	while content.classes.size() < 3:
		var hero: Dictionary = available[rng.randi_range(0, available.size() - 1)].duplicate(true)
		for attempt in MAX_ATTEMPTS:
			hero.generated_stats = _roll_stats(hero, rng)
			if not content.classes.any(func(other): return other.id == hero.id and other.generated_stats == hero.generated_stats):
				break
		content.classes.append(hero)
	# Seuls les cinq peuples initiaux ont un deck et un passif jouables.
	Races.assign_races(content.classes, Races.available(content.races, []), run_seed, true)
	return content

static func valid_departure(run: Dictionary, profile: Dictionary, unified := false) -> bool:
	return not validated_offers(run,profile,unified).is_empty()

# L'aventure conserve précisément les trois choix qui ont servi à valider le départ.
static func validated_offers(run: Dictionary, profile: Dictionary, unified: bool) -> Array:
	if not run.get("seed") is int: return []
	var choices := generate_progression(run.seed, profile)
	if run.get("hero") not in choices.classes: return []
	var offered: Array = choices.artifacts
	if unified:
		offered = Artifacts.offers(run.seed,Progression.Unlocks.snapshot(profile,run.hero.id))
	if run.get("artifact") not in offered or run != start(run.seed,run.hero,run.artifact): return []
	return offered

static func _roll_stats(hero: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	var stats: Dictionary = hero.base.duplicate()
	_vary_budget(hero, stats, rng)
	# Les transferts diversifient aussi les profils dont le total reste à 60.
	for move in TRANSFERS:
		if not _move_point(hero, stats, rng):
			break
	return stats

static func generate_base(run_seed: int) -> Dictionary:
	var content: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/start.json"))
	var rng := RandomNumberGenerator.new()
	rng.seed = run_seed
	for hero in content.classes:
		if not valid_profile(hero):
			push_error("Profil de départ invalide " + str(hero.get("id")))
			content.classes = []
			return content
		# JSON décode les nombres en flottants. Garder des points entiers.
		for key in STAT_KEYS:
			hero.base[key] = int(hero.base[key])
		hero.generated_stats = _roll_stats(hero, rng)
		hero.stats = hero.generated_stats.duplicate()
		hero.race_id = ""
		hero.race_modifiers = {}
	return content

static func damage(hero: Dictionary) -> int:
	var formula: Dictionary = hero.damage
	return int(formula.base) + floori(hero.stats[hero.stat] * formula.factor / float(formula.divisor))

static func max_hp(hero: Dictionary, artifact: Dictionary = {}) -> int:
	return int(30 + 2 * hero.stats.vitality + artifact.get("hp", 0))

static func start(run_seed: int, hero: Dictionary, artifact: Dictionary) -> Dictionary:
	var run := {"seed":run_seed, "hero":hero, "artifact":artifact, "world":1}
	_apply_bonuses(run,artifact)
	return run

# Recalculer les valeurs permanentes sans jamais soigner à la reprise.
static func apply_artifacts(run: Dictionary, owned: Array) -> void:
	_apply_bonuses(run,Artifacts.bonuses(owned))

static func _apply_bonuses(run: Dictionary, bonuses: Dictionary) -> void:
	run.max_hp = max_hp(run.hero,bonuses)
	run.first_hand = int(5 + bonuses.get("draw",0))
	run.dialogue_bonus = int(bonuses.get("dialogue",0))
