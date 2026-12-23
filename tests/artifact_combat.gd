extends RefCounted

const Cases = preload("res://tests/artifact_cases.gd")
const T = Cases.T
const J = Cases.J
const Loot = Cases.Loot
const World = Loot.World
const R = Cases.R

# Deux branches du même reçu. À PV entamés, un soin au maximum ou un
# versement rejoué à la reprise serait observable sur la branche acceptée.
static func elite(id: String, dir: String) -> bool:
	var j := Cases.elite(id)
	var first: String = j.run.artifact.id
	var site: String = j.state.path.back()
	var pending: Dictionary = j.book.document().duplicate(true)
	var hp: int = j.state.hp
	var maximum: int = j.state.max_hp
	var cash: int = j.state.gold
	assert(hp < maximum and j.visit.offers.size() == 3)
	assert(j.reward_gold("",true) == 0 and j.reward_gold("",false) == 0)
	assert(not j.claim_elite("inconnue",true) and j.book.document() == pending)
	var accepted := T.reload_run(j,dir.path_join("avant"))
	var refused := T.reload_run(j,dir.path_join("avant_refus"))
	for branch in [accepted,refused]:
		var take: bool = branch == accepted
		var bonus := 8 if take and id == "wax" else 0
		var expected := [first,id] if take else [first]
		assert(branch.visit == j.visit and branch.claim_elite("",take) and not branch.claim_elite("",not take))
		assert(branch.state.hp == hp+bonus and branch.state.max_hp == maximum+bonus)
		assert(Cases.owned(branch,expected) and branch.state.mode == "map" and branch.state.gold == cash)
		assert(branch.run.dialogue_bonus == (2 if take and id == "thread" else 0))
		if take: assert(R.origins(branch.book.history.back())[id] == "Élite · "+site)
		var restored := T.reload_run(branch,dir.path_join("apres_"+str(take)))
		assert(Cases.owned(restored,expected) and not restored.claim_elite("",true))
		assert(restored.state.hp == hp+bonus and restored.run.max_hp == maximum+bonus)
		assert(restored.run.dialogue_bonus == branch.run.dialogue_bonus)
		if take: accepted = restored
		else: refused = restored
	assert(j.book.document() == pending)
	if id == "thread":
		assert(dialogue(accepted,refused,dir))
	else:
		assert(encounters(accepted,refused,id,dir))
	for branch in [accepted,refused]:
		assert(branch.book.abandon() and not branch.book.abandon())
		assert(Cases.P.Saves.closed(branch.book,dir.path_join("fin_"+str(branch == accepted))))
	return true

static func dialogue(accepted: J, refused: J, dir: String) -> bool:
	var route := Cases.ferry(accepted)
	assert(not route.is_empty() and route == Cases.ferry(refused))
	for branch in [accepted,refused]:
		assert(Loot.enter(branch,route) and branch.room.scene == "ferry")
		var extra := 2 if branch == accepted else 0
		var score: int = branch.run.hero.stats.charisma + branch.visit.roll + extra
		var cash: int = branch.state.gold
		var copy := T.reload_run(branch,dir.path_join("avant_jet_"+str(extra)))
		for attempt in [branch,copy]:
			assert(attempt.choose(0) and not attempt.choose(0))
			assert(attempt.visit.success == (score >= 13))
			assert("total %d." % score in attempt.state.journal.back())
			assert(attempt.state.gold == cash + (14 if score >= 13 else 0))
		assert(branch.book.document() == copy.book.document())
		var receipt: Dictionary = branch.visit.duplicate(true)
		copy = T.reload_run(branch,dir.path_join("apres_jet_"+str(extra)))
		assert(copy.visit == receipt and not copy.choose(0))
	assert(accepted.visit.roll == refused.visit.roll)
	return true

# Comparer les mains *en tenant compte du passif*. Un bonus d’ouverture
# ne doit pas augmenter la taille de la main au tour suivant.
static func encounters(accepted: J, refused: J, id: String, dir: String) -> bool:
	var route := Loot.way(accepted,T.M.END)
	assert(not route.is_empty() and route == Loot.way(refused,T.M.END))
	var combats := 0
	for site in route:
		if accepted.state.world.rooms[site].kind not in ["combat","boss"]:
			for branch in [accepted,refused]: assert(Cases.Events.advance(branch,site))
			continue
		for branch in [accepted,refused]: assert(branch.travel(site))
		assert(accepted.visit.encounter == refused.visit.encounter)
		var bonus := 8 if id == "wax" else 0
		assert(accepted.fight.max_hp() == refused.fight.max_hp()+bonus)
		assert(accepted.fight.hand.size() == 5+int(id == "bell") and refused.fight.hand.size() == 5)
		assert(accepted.fight.hand.slice(0,5) == refused.fight.hand)
		var again := T.reload_run(accepted,dir.path_join("ouverture_"+site))
		for branch in [accepted,refused,again]:
			assert(World.Bestiary.step(branch.fight) and branch.fight.turn == 2 and branch.record())
		assert(accepted.fight.hand.size() == refused.fight.hand.size())
		assert(accepted.book.document() == again.book.document())
		again = T.reload_run(accepted,dir.path_join("tour2_"+site))
		assert(again.fight.hand == accepted.fight.hand)
		combats += 1
		if combats == 2 or site == T.M.END: break
		for branch in [accepted,refused]:
			assert(World.clear_fight(branch) and branch.reward(""))
	return combats == 2

static func boss(id: String, dir: String) -> bool:
	var j := Cases.boss(id)
	var offers: Array = j.visit.loot.boss_offers.duplicate(true)
	assert(offers.size() == 3)
	var index := offers.find_custom(func(item): return item.get("relic") == id)
	assert(index >= 0 and not j.claim_boss(-1) and not j.claim_boss(3))
	var frozen: Dictionary = j.book.document().duplicate(true)
	var expected := [j.run.artifact.id,id]
	var maximum: int = j.state.max_hp+(8 if id == "wax" else 0)
	var preview := j.boss_preview(index)
	assert(preview == j.boss_preview(index) and j.book.document() == frozen)
	assert(preview.hp == maximum and preview.max_hp == maximum and preview.relics == expected)
	assert(preview.dialogue_bonus == (2 if id == "thread" else 0))
	j = T.reload_run(j,dir.path_join("avant"))
	assert(j.visit.loot.boss_offers == offers and j.claim_boss(index) and not j.claim_boss(index))
	assert(j.state.mode == "complete" and Cases.owned(j,expected))
	var entry: Dictionary = j.book.history.back()
	assert(entry.boss_choice == offers[index] and R.origins(entry)[id] == "Boss · "+T.M.END)
	var trial := j.trial_run()
	assert(trial.relics == expected and trial.deck == preview.deck and trial.hero.stats == preview.hero.stats)
	assert(trial.dialogue_bonus == preview.dialogue_bonus and trial.max_hp == maximum and trial.hp == maximum)
	var closed: Dictionary = j.book.document().duplicate(true)
	var f := T.C.new(trial,trial.seed,trial.deck)
	var first := f.snapshot()
	assert(f.hp == maximum and f.max_hp() == maximum and f.hand.size() == 5+int(id == "bell"))
	assert(f.end_turn())
	f.restart()
	assert(f.snapshot() == first and not j.book.record(f) and j.book.document() == closed)
	return Cases.P.Saves.closed(j.book,dir.path_join("fin"))
