extends RefCounted

const STATS = ["Intelligence", "Vitalité", "Chance", "Force", "Charisme"]

static func generate(run_seed: int) -> Dictionary:
	var content: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/start.json"))
	var rng := RandomNumberGenerator.new()
	rng.seed = run_seed
	for hero in content.classes:
		var stats: Array = hero.base.duplicate()
		var moves := 0
		# Transfers preserve a 50-point budget. The main attribute stays highest.
		while moves < 4:
			var a := rng.randi_range(0, 4)
			var b := rng.randi_range(0, 4)
			if a == b or stats[a] <= hero.base[a] - 2 or stats[b] >= hero.base[b] + 2:
				continue
			var next := stats.duplicate()
			next[a] -= 1
			next[b] += 1
			if next[hero.stat] < next.max():
				continue
			stats = next
			moves += 1
		hero.stats = stats
	return content

static func damage(hero: Dictionary) -> int:
	return 4 + floori(hero.stats[hero.stat] / 3.0)

static func start(run_seed: int, hero: Dictionary, artifact: Dictionary) -> Dictionary:
	return {
		"seed": run_seed, "hero": hero, "artifact": artifact, "world": 1,
		"max_hp": int(30 + 2 * hero.stats[1] + artifact.get("hp", 0)),
		"first_hand": int(5 + artifact.get("draw", 0)),
		"dialogue_bonus": int(artifact.get("dialogue", 0))
	}
