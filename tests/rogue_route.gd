extends SceneTree

const T = preload("res://tests/map_checks.gd")
const ROOMS = ["1a","2a","3a","4a","5a","6b","7c","8c","9c","10b"]
const PICKS = {"5a":"rogue.l04","8c":"rogue.r21","10b":"rogue.l09"}

func _initialize() -> void:
	if not OS.is_debug_build():
		quit(1)
		return
	quit(0 if replay() else 1)

func finish_turn(j: T.J) -> bool:
	assert(j.fight.end_turn() and j.record())
	for i in 6:
		if not j.fight.formation.phase: break
		assert(j.fight.advance_enemy() and j.record())
	return not j.fight.formation.phase and j.state.mode == "combat"

# Route du premier abus observé. Les cartes sont prises dans les vraies récompenses.
# On s'arrête au premier rejeu désormais impossible, sans imposer une main au tour 13.
func replay() -> bool:
	var path := "user://tests/rogue_route_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	var j := T.start(19,0,2)
	assert(j.run.hero.race_id == "human")
	for room in ROOMS:
		assert(j.travel(room),room)
		if j.state.mode == "scene":
			assert(j.choose(0))
		elif j.state.mode == "combat":
			for step in 130:
				if j.state.mode != "combat": break
				assert(T.turn(j.fight) and j.record(),room)
			assert(j.visit.has("loot") and j.visit.loot.paid,room)
			if room in PICKS:
				assert(j.state.mode == "reward" and j.reward(PICKS[room]),room)
			else:
				assert(not j.visit.has("offers") and j.room.kind in ["mini","elite"],room)
		assert(j.state.mode == "map")
	assert(j.travel("11b") and j.visit.encounter == "les_fideles")
	assert(j.fight.hp == 26 and j.fight.deck.instances.size() == 13)
	assert(j.fight.model_for(11).id == PICKS["8c"] and j.fight.model_for(12).id == PICKS["10b"])
	for id in [9,4]:
		assert(j.fight.play(id) and j.record())
	assert(finish_turn(j) and j.fight.turn == 2)
	assert(j.fight.play(11) and j.record())
	j = T.reload_run(j,path)
	assert(j.fight.choice.kind == "copy" and j.fight.choose_rogue(10) and j.record())
	assert(j.fight.model_for(13).id == PICKS["5a"] and j.fight.preview(13).cost == 0)
	assert(11 in j.fight.exhausted and 10 in j.fight.hand)
	for id in [13,8,5,6]:
		assert(j.fight.play(id) and j.record(),str(id))
	assert(finish_turn(j) and j.fight.turn == 3)
	j = T.reload_run(j,path)
	var f := j.fight
	var before := f.snapshot()
	assert(11 in f.exhausted and 13 in f.exhausted and f.effects.pacts.size() == 1)
	assert(11 not in f.hand and 11 not in f.draw_pile and 11 not in f.discard)
	assert(not f.play(11) and f.snapshot() == before and f.deck.instances.size() == 14)
	print("OK / Pilleur · graine 19 · 11b les_fideles · copie 11→10 au tour 2, rejeu refusé au tour 3 après reprise")
	return true
