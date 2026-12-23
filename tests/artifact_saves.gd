extends RefCounted

const Cases = preload("res://tests/artifact_cases.gd")
const Gains = preload("res://tests/artifact_combat.gd")
const T = Cases.T
const P = Cases.P
const Book = Cases.Book
const J = Cases.J
const Loot = Cases.Loot
const R = Cases.R

static func check(dir: String) -> bool:
	assert(legacy(dir.path_join("ancienne")))
	assert(starts(dir.path_join("sanctuaire")))
	assert(entry_heals(dir.path_join("soins")))
	assert(invalid(dir.path_join("rejets")))
	for id in Cases.STARTERS:
		assert(Gains.elite(id,dir.path_join("elite_"+id)))
		assert(Gains.boss(id,dir.path_join("boss_"+id)))
	return event(dir.path_join("rencontre"))

# Une offre en attente sur une traversée v8 déjà dotée de ses accès reste
# valable avec la même graine et le même historique, sans changer de format.
static func legacy(dir: String) -> bool:
	var j := P.begin_run(Book.new(),"warrior",2)
	var site := ""
	for id in j.state.world.rooms:
		if j.state.world.rooms[id].kind == "elite" and not Loot.way(j,id).is_empty():
			site = id
			break
	assert(not site.is_empty() and Loot.enter(j,Loot.way(j,site)) and Loot.World.clear_fight(j))
	var offer := j.visit.duplicate(true)
	var old: Dictionary = j.book.document().duplicate(true)
	assert(not old.active.journey.has("artifact_version") and old.active.journey.relics.is_empty())
	assert(not old.history.back().has("artifact_version") and old.history.back().relics.is_empty())
	assert(offer.loot.relic not in Cases.STARTERS)
	j = T.reload_run(j,dir.path_join("offre"))
	assert(j.book.document() == old and j.visit == offer)
	assert(R.origins(j.book.history.back()).bell == "Sanctuaire")
	assert(j.claim_elite("",true) and not j.claim_elite("",true))
	j = T.reload_run(j,dir.path_join("choix"))
	var entry: Dictionary = j.book.history.back()
	assert(j.run.artifact.id == "bell" and entry.relics == [offer.loot.relic] and j.state.relics == entry.relics)
	assert(R.origins(entry).get(offer.loot.relic) == "Élite · "+site)
	assert(j.book.abandon())
	var history := entry.duplicate(true)
	var next := Cases.start(2,j.book,"warrior",Cases.A.offers(2,Cases.U.snapshot(j.book.profile,"warrior"))[0].id)
	next = T.reload_run(next,dir.path_join("mixte"))
	return next.book.history.front() == history and next.book.history.size() == 2

# Les onze départs admissibles, dont les trois communs de niveau. Les livres
# utilisés au-dessus du niveau 1 proviennent de véritables clôtures.
static func starts(dir: String) -> bool:
	var keys: Array = Cases.STARTERS + Loot.Expected[0] + Cases.Access.COMMON
	for key in keys:
		var id: String = {"vigil_inkwell":"mage","gold_tooth":"rogue"}.get(key,"warrior")
		var book := Book.new()
		if key in Cases.Access.COMMON:
			book = Cases.Access.campaign(id,1 if id == "rogue" else 4)
		var content := Cases.U.snapshot(book.profile,id)
		var n := 1
		while n <= 64 and not Cases.A.offers(n,content).any(func(o): return o.id == key):
			n += 1
		assert(n <= 64,key)
		var j := Cases.start(n,book,id,key,true)
		var maximum := P.Rules.max_hp(j.run.hero) + (8 if key == "wax" else 0)
		var expected := [key]
		assert(j.state.hp == maximum and j.state.max_hp == maximum and j.state.custom_seed)
		j = T.reload_run(j,dir.path_join(key+"_carte"))
		assert(Cases.owned(j,expected) and j.run.dialogue_bonus == (2 if key == "thread" else 0))
		assert(j.travel("1c") and j.fight.hp == maximum and j.fight.max_hp() == maximum)
		var opening := 5 + j.fight.effects.opening_draw() + int(key == "bell")
		assert(j.fight.hand.size() == opening and Cases.owned(j,expected),str(key,n))
		j = T.reload_run(j,dir.path_join(key+"_combat"))
		assert(Cases.owned(j,expected) and j.fight.hand.size() == opening)
		assert(Loot.World.clear_fight(j) and not j.visit.loot.has("relic"))
		var cash: int = j.state.gold
		assert(j.reward("") and not j.reward("") and j.state.gold == cash+(4 if key == "beggar_coin" else 0))
		assert(j.book.abandon() and not j.book.history.back().has("experience"))
		assert(P.Saves.closed(j.book,dir.path_join(key+"_fin")))
		print("Départ · ",id," · ",key," · graine ",n)
	return true

# Après le soin d’ouverture, les PV repassent au-dessus du seuil. Le lecteur
# doit conserver l’usage passé, sans le recalculer ni rejouer l’activation.
static func entry_heals(dir: String) -> bool:
	var bread := "pilgrim_bread"
	var cup := "hospice_chalice"
	var j := Cases.start(2,Book.new(),"warrior",bread)
	assert(j.travel("1c") and j.fight.hp == j.fight.max_hp())
	assert(j.fight.relic_state.entry_heals.is_empty() and j.fight.relic_state.take_activations().is_empty())
	j = T.reload_run(j,dir.path_join("pleine_vie"))
	assert(j.fight.relic_state.entry_heals.is_empty())
	var half := floori(j.fight.max_hp()/2.0)
	j.fight.sacrifice(j.fight.hp-half)
	assert(Loot.World.clear_fight(j) and j.reward("") and j.state.hp == half)
	assert(j.travel("2c") and j.fight.hp == half+3)
	assert(j.fight.relic_state.entry_heals == [bread] and j.fight.relic_state.take_activations() == [bread])
	j = T.reload_run(j,dir.path_join("ouverture"))
	assert(j.fight.hp == half+3 and j.fight.relic_state.entry_heals == [bread])
	assert(j.fight.relic_state.take_activations().is_empty())
	assert(Loot.World.Bestiary.step(j.fight) and j.record())
	j = T.reload_run(j,dir.path_join("tour2"))
	assert(j.fight.turn == 2 and j.fight.relic_state.entry_heals == [bread])
	for kind in ["combat","elite","boss"]:
		for hp in [30,58,60]:
			var f := preload("res://tests/relic_combat_checks.gd").battle([bread,cup],kind,hp)
			var used := []
			if hp == 30: used.append(bread)
			if hp < 60 and kind != "combat": used.append(cup)
			assert(f.relic_state.entry_heals == used and f.relic_state.take_activations() == used)
			var copy := preload("res://tests/relic_combat_checks.gd").restored(f)
			assert(copy.relic_state.entry_heals == used and copy.relic_state.take_activations().is_empty())
	return true

static func invalid(dir: String) -> bool:
	var j := Cases.elite("wax")
	var here: String = j.state.path.back()
	var first: String = j.run.artifact.id
	for id in [first,"bronze_shard","watch_gauntlet"]:
		var bad: Dictionary = j.book.document().duplicate(true)
		bad.active.journey.visits[here].loot.relic = id
		assert(P.Saves.rejected(bad,dir.path_join("offre_"+id)))
	assert(j.claim_elite("",true))
	for reason in ["doublon","ordre","version","pv","origine","depart","offres"]:
		var bad: Dictionary = j.book.document().duplicate(true)
		var state: Dictionary = bad.active.journey
		var entry: Dictionary = bad.history.back()
		match reason:
			"doublon": state.relics.append("wax")
			"ordre": state.relics.reverse()
			"version": state.artifact_version = 99
			"pv": state.max_hp += 8
			"origine": entry.relic_awards.erase(here)
			"depart": entry.artifact_id = "thread"
			"offres": entry.artifact_offers[1] = entry.artifact_offers[2]
		entry.relics = state.relics.duplicate()
		assert(P.Saves.rejected(bad,dir.path_join(reason)))
	return true

static func event(dir: String) -> bool:
	var j := Cases.event()
	var first: String = j.run.artifact.id
	assert(Cases.Events.pick(j,"listen") and j.visit.encounter == "faceless_brother")
	var copy := T.reload_run(j,dir.path_join("avant"))
	for attempt in [j,copy]:
		assert(Loot.World.clear_fight(attempt) and not attempt.record())
		assert(attempt.visit.relic == "forgotten_seal" and not attempt.visit.loot.has("relic"))
		assert(Cases.owned(attempt,[first,"forgotten_seal"]))
	assert(j.book.document() == copy.book.document())
	j = T.reload_run(j,dir.path_join("offre"))
	assert(j.reward("") and not j.reward("") and Cases.owned(j,[first,"forgotten_seal"]))
	j = T.reload_run(j,dir.path_join("choix"))
	assert(j.book.abandon() and Cases.owned(j,[first,"forgotten_seal"]))
	return P.Saves.closed(j.book,dir.path_join("fin"))
