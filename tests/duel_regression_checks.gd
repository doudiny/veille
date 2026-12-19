extends RefCounted

const Combat = preload("res://src/combat.gd")
const Rules = preload("res://src/departure.gd")
const ROOT = "res://tests/fixtures/"

# Le choix dépend exclusivement de la main visible et du numéro du scénario.
static func trace(fight: Combat, strategy: int) -> Array:
	var steps := []
	for step in 100:
		var state := fight.snapshot()
		state.metrics = fight.metrics.duplicate()
		state.outcome = fight.outcome
		state.previews = []
		var choice := -1
		for card in fight.hand:
			var view := fight.preview(card)
			var fields := []
			for key in ["id", "cost", "attack", "damage", "block", "reason", "bonus_damage", "discount"]:
				fields.append(view[key])
			state.previews.append(fields)
			if not view.reason.is_empty() or strategy == 0:
				continue
			if strategy == 1 and not view.attack:
				continue
			if strategy == 2 and fight.turn <= 5 and view.attack:
				continue
			if choice == -1 or strategy == 3:
				choice = card
		state.action = choice
		steps.append(state)
		if fight.outcome != Combat.Outcome.ACTIVE:
			return steps
		if choice == -1:
			fight.end_turn()
		else:
			fight.play(choice)
	assert(false, "Duel non terminé")
	return []

static func references() -> Dictionary:
	var details := []
	var hashes := []
	var covered := {}
	for n in range(1, 1001):
		var options := Rules.generate(n)
		var start := Rules.start(n, options.classes[2], options.artifacts[n % 3])
		var fight := Combat.new(start, n, {}, Combat.Catalog.revision(1))
		covered[fight.passive_id + "/" + start.artifact.id] = true
		var steps := trace(fight, n % 5)
		if steps.is_empty():
			return {}
		hashes.append(JSON.stringify(steps).sha256_text())
		if n <= 30:
			details.append({"seed": n, "artifact": start.artifact.id, "passive": fight.passive_id, "steps": steps})
	assert(covered.size() == 15)
	return {"details": details, "hashes": hashes}

static func check() -> bool:
	var expected: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(ROOT + "duels.json"))
	var actual := references()
	for i in 1000:
		if expected.hashes[i] != actual.hashes[i]:
			printerr("Divergence à la graine ", i + 1)
			return false
	# Godot relit 1 comme 1.0. Comparer les deux documents dans le même domaine JSON.
	var decoded: Array = JSON.parse_string(JSON.stringify(actual.details))
	for i in 30:
		if expected.details[i] != decoded[i]:
			printerr("Trace différente à la graine ", i + 1)
			return false
	print("OK / 1 000 duels, 30 traces détaillées, 15 couples passif-artefact")
	return true
