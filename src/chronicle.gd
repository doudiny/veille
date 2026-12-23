extends RefCounted

const Rules = preload("res://src/departure.gd")
const Progression = preload("res://src/class_progression.gd")
const Combat = preload("res://src/combat.gd")
const RESULTS = {"death": "deaths", "duel_win": "duel_wins", "final_win": "victories", "abandoned": "abandons"}
const COUNTERS = ["damage_dealt", "damage_taken", "largest_hit", "kills", "cards_played", "blocked"]

var profile: Dictionary
var history: Array
var active: Dictionary
var test_mode := false
var _fight: Combat

static func empty_profile() -> Dictionary:
	var values := {"started": 0, "unlocks": [], "events": {}}
	for field in RESULTS.values() + COUNTERS:
		values[field] = 0
	Progression.initialize(values)
	return values

func _init(data: Dictionary = {}) -> void:
	profile = data.get("profile", empty_profile())
	history = data.get("history", [])
	active = data.get("active", {})

func document() -> Dictionary:
	return {"profile": profile, "history": history, "active": active}

# Ventiler l’affichage depuis l’historique sans modifier les totaux de la sauvegarde v2.
func statistics(custom_seed: bool) -> Dictionary:
	var totals := {"started": 0}
	for field in RESULTS.values() + COUNTERS:
		totals[field] = 0
	for entry in history:
		if entry.get("custom_seed", false) != custom_seed:
			continue
		totals.started += 1
		if RESULTS.has(entry.result):
			totals[RESULTS[entry.result]] += 1
		for field in COUNTERS:
			if field == "largest_hit":
				totals[field] = maxi(totals[field], entry.metrics[field])
			else:
				totals[field] += entry.metrics[field]
	return totals

func begin(run: Dictionary, fight: Combat) -> bool:
	if not active.is_empty() or fight.outcome != Combat.Outcome.ACTIVE:
		return false
	test_mode = false
	_fight = fight
	Progression.initialize(profile)
	profile.started += 1
	history.append({
		"id": profile.started, "seed": str(run.seed), "class_id": run.hero.id,
		"stats": run.hero.stats.duplicate(), "artifact_id": run.artifact.id,
		"result": "active", "death_cause": "", "metrics": fight.metrics.duplicate(),
	})
	_record_gold(history.back(), fight)
	if not run.hero.race_id.is_empty():
		var entry: Dictionary = history.back()
		entry.race_id = run.hero.race_id
		entry.generated_stats = run.hero.generated_stats.duplicate()
		if not fight.passive_id.is_empty():
			entry.passive_id = fight.passive_id
	active = {"id": profile.started, "combat": fight.snapshot(), "deck": fight.deck.duplicate(true)}
	return true

func _record_gold(entry: Dictionary, fight: Combat) -> void:
	if fight.deck.deck_id == Combat.Catalog.ROGUE_DECK:
		entry.gold = fight.gold
		entry.bounty_gold = fight.bounty_gold

func resume(scenario := {}) -> Dictionary:
	if active.is_empty():
		return {}
	var entry: Dictionary = history.back()
	var seed_value: int = entry.seed.to_int()
	var choices := Rules.generate_base(seed_value)
	var hero: Dictionary = choices.classes.filter(func(h): return h.id == entry.class_id).front()
	var artifact: Dictionary
	if entry.has("artifact_version"):
		artifact = Rules.Artifacts.model(entry.artifact_id)
	else:
		artifact = choices.artifacts.filter(func(a): return a.id == entry.artifact_id).front()
	# Les deux instantanés font foi, même si le catalogue a changé depuis.
	hero.stats = entry.stats.duplicate()
	hero.generated_stats = entry.get("generated_stats", entry.stats).duplicate()
	hero.race_id = entry.get("race_id", "")
	for key in Rules.STAT_KEYS:
		var delta: int = hero.stats[key] - hero.generated_stats[key]
		if delta != 0:
			hero.race_modifiers[key] = delta
	var run := Rules.start(seed_value, hero, artifact)
	if entry.has("artifact_version"):
		Rules.apply_artifacts(run,entry.relics)
	# L’absence d’identifiant dans une ancienne incarnation vaut absence de passif.
	run.passive_id = entry.get("passive_id", "")
	if entry.has("content"): run.content = entry.content.duplicate(true)
	if active.has("journey"):
		if active.journey.mode != "combat":
			return {"run":run,"combat":null}
		seed_value = active.journey.visits[active.journey.path.back()].seed
	var start := run.duplicate(true)
	if active.get("journey",{}).get("special",false):
		start.relics = active.journey.relics
		start.gold = active.journey.gold
		start.room_kind = active.journey.world.rooms[active.journey.path.back()].kind
	_fight = Combat.new(start, seed_value, active.deck, scenario)
	_fight.restore(active.combat, entry.metrics)
	# Remise périmée des anciennes transitions. Préserver le document lu.
	if not entry.has("content") and entry.get("passive_id") == "mage.goblin" \
			and _fight.formation.phase and _fight.effects.discounted in _fight.discard:
		_fight.effects.discounted = null
	if active.has("journey"): _fight.gold = active.journey.gold
	test_mode = false
	return {"run": run, "combat": _fight}

func replay(fight: Combat) -> void:
	# La dernière position normale reste disponible, même en cours de duel.
	test_mode = true
	_fight = null
	fight.restart()

func record(fight: Combat) -> bool:
	if test_mode or active.is_empty() or fight != _fight:
		return false
	var entry: Dictionary = history.back()
	# Les deltas rendent un second enregistrement du même état sans effet.
	for field in COUNTERS:
		if field == "largest_hit":
			profile[field] = maxi(profile[field], fight.metrics[field])
		else:
			profile[field] += fight.metrics[field] - entry.metrics[field]
	_record_gold(entry, fight)
	entry.metrics = fight.metrics.duplicate()
	match fight.outcome:
		Combat.Outcome.VICTORY:
			if active.has("journey"):
				return true
			return _finish("duel_win")
		Combat.Outcome.DEFEAT:
			# Seule une défaite résolue après les éventuelles résurrections compte.
			var cause: String = fight.last_damage.get("kind", "")
			if fight.last_damage.has("cause"):
				cause = fight.last_damage.cause
			elif cause not in [Combat.Statuses.POISON, Combat.Statuses.SACRIFICE]:
				cause = Combat.Data.WATCHER.id if fight.formation.encounter.is_empty() else fight.focus.model
			return _finish("death", cause)
	active.combat = fight.snapshot()
	active.deck = fight.deck.duplicate(true)
	return true

func abandon() -> bool:
	if test_mode or active.is_empty():
		return false
	if _fight != null:
		_fight.finish_effects()
	return _finish("abandoned")

func _finish(result: String, cause := "") -> bool:
	if test_mode or active.is_empty():
		return false
	var entry: Dictionary = history.back()
	if entry.id != active.id or entry.result != "active" or entry.has("experience"):
		return false
	entry.result = result
	entry.death_cause = cause
	# Le reçu, le cumul et la fermeture appartiennent au même document.
	# Une aventure 3a.5c.1 reprise conserve ses anciens tirages, mais
	# rend compte des paliers franchis à sa clôture dans cette version.
	if entry.get("progression", false) and not entry.get("custom_seed", false) and not entry.has("content"):
		entry.unlock_version = Progression.Unlocks.VERSION
	var receipt := Progression.report(profile, entry)
	if not receipt.is_empty():
		entry.experience = receipt
		profile.class_xp[entry.class_id] = receipt.after
	if result != "world_test":
		profile[RESULTS[result]] += 1
	if not active.has("journey") and result == "death" and profile.deaths == 5 and not profile.events.has("gravedigger"):
		profile.events.gravedigger = "pending"
	active = {}
	_fight = null
	return true
