extends SceneTree

const World = preload("res://tests/abbey_world_checks.gd")
const T = World.T
const M = World.M
const Q = World.Bestiary
const S = Q.S

func _initialize() -> void:
	var directory := "user://tests/abbey_v4_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	quit(0 if OS.is_debug_build() and check(directory) else 1)

static func check(directory: String) -> bool:
	assert(M.VERSION == 9 and World.graphs(4))
	assert(not M.supports({"version":4,"catalog":2}) and not M.supports({"version":3,"catalog":3}))
	assert(M.supports({"version":4,"catalog":3}) and M.generate(219,M.VERSION + 1).has("error"))
	for hero in 3:
		assert(World.payment(hero,directory,4))
	assert(World.quest(directory,4) and World.groups(directory,4))
	for key in World.ELITES:
		assert(World.special(key,directory,4))
	for key in ["matron","name_devourer","twins"]:
		assert(elite(key,directory))
	assert(World.finale(directory,4))
	print("OK / Abbaye 3a.2 · départs v4, quête, groupes, cinq élites, récompenses, boss et reprises")
	return true

# Des rencontres réellement tirées. Aucune substitution au passage sur la carte.
static func elite(key: String, directory: String) -> bool:
	var found := World.locate(key,0,4)
	assert(not found.is_empty(),key)
	var j := T.start(found.seed,2,4)
	assert(World.reach(j,found.id) and T.projection(j))
	var gold: int = j.state.gold
	assert(j.travel(found.id) and j.visit.encounter == key)
	var f := j.fight
	assert(f.formation.initial == M.E.group(key).positions)
	assert(f.end_turn() and f.advance_enemy() and j.record())
	var loaded := T.reload_run(j,directory)
	assert(Q.Multi.finish(f) and Q.Multi.finish(loaded.fight))
	assert(f.snapshot() == loaded.fight.snapshot() and f.metrics == loaded.fight.metrics)
	assert(j.record())
	j = T.reload_run(j,directory)
	assert(World.clear_fight(j) and not j.record())
	var loot: Dictionary = j.visit.loot.duplicate(true)
	assert(j.state.mode == "map" and loot.category == "elite" and loot.paid)
	assert(loot.gold in range(20,31) and not loot.has("slots") and not loot.has("fragment"))
	assert(not j.visit.has("offers") and not j.reward(""))
	assert(not j.book.active.deck.instances.any(func(card): return card.get("temporary",false)))
	j = T.reload_run(j,directory)
	assert(j.visit.loot == loot and j.state.gold == gold+loot.gold and not j.reward(""))
	print("Reprise de ",key," · ",found)
	return true
