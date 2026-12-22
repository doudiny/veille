extends SceneTree

const Cases = preload("res://tests/event_world_checks.gd")
const World = Cases.World
const T = Cases.T
const M = Cases.M
const J = Cases.J
const C = T.C
const S = C.Statuses
const R = J.Relics
const Expected = {
	"drowned_bell":["bronze_shard","Éclat de bronze"],
	"faceless_brother":["forgotten_seal","Sceau des oubliés"],
	"last_faithful":["broken_oath","Serment brisé"]
}

func _initialize() -> void:
	var path := "user://tests/relics_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	quit(0 if OS.is_debug_build() and check(path) else 1)

static func check(path: String) -> bool:
	assert(acquisition(path.path_join("gains")) and legacy(path.path_join("avant")))
	assert(peace(path.path_join("paix")) and bronze() and seal() and oath())
	print("OK / Reliques 3a.3b · trois victoires, paix, historique v4 et v5, impacts, reprise et revanche")
	return true

static func start_event(key: String, version := 5) -> J:
	if key == "drowned_bell":
		var j := T.start(2,2,version)
		assert(World.reach(j,M.WELL) and j.travel(M.WELL) and j.choose(0))
		assert(World.reach(j,M.BELL) and j.travel(M.BELL))
		return j
	var brother := key == "faceless_brother"
	var j := Cases.prepare("confessional" if brother else "votive",2,2)
	assert(Cases.pick(j,"listen" if brother else "snuff"))
	return j

static func acquisition(path: String) -> bool:
	for key in Expected:
		var id: String = Expected[key][0]
		assert(R.for_encounter(key) == id and R.name_of(id) == Expected[key][1])
		assert(not R.effect(id).is_empty())
		var j := start_event(key)
		var dir := path.path_join(key)
		var artifact: Dictionary = j.run.artifact.duplicate(true)
		assert(j.visit.encounter == key and j.fight.relics.is_empty())
		assert(World.clear_fight(j) and not j.record())
		assert(j.state.mode == "reward" and j.visit.relic == id)
		assert(j.state.relics == [id] and j.visit.loot.fragment and j.visit.loot.source == key)
		var receipt: Dictionary = j.visit.duplicate(true)
		var wallet: int = j.state.gold
		j = T.reload_run(j,dir)
		assert(j.state.relics == [id] and j.visit == receipt and j.run.artifact == artifact)
		var tampered := j.state.duplicate(true)
		tampered.relics.append(id)
		assert(not J.valid(tampered,j.book.history.back(),j.book.active))
		assert(j.reward("") and not j.reward(receipt.offers[0]) and j.state.gold == wallet)
		j = T.reload_run(j,dir)
		assert(j.state.relics == [id] and j.state.gold == wallet)
		# Rejoindre la finale en déclinant toute autre rencontre évitable.
		var lane: int = j.room.lane
		for rank in range(j.room.depth+1,15):
			assert(Cases.advance(j,M.Routes.key(rank,lane)))
		assert(j.travel(M.END) and j.fight.relics == [id])
		var f := j.fight
		if id == R.BRONZE:
			Cases.CombatTests.ready_attacks(f)
			assert(f.play(0) and f.play(1) and f.bronze_attacks == 2 and j.record())
		elif id == R.OATH:
			f._hit(S.PLAYER,7,S.ATTACK,S.ENEMY)
			assert(f.oath_spent and j.record())
		else:
			assert(World.Bestiary.step(f) and f.turn == 2 and j.record())
		j = T.reload_run(j,dir)
		assert(j.fight.relics == [id] and j.fight.snapshot() == f.snapshot())
		if id == R.BRONZE:
			assert(j.fight.preview(2) == f.preview(2) and j.fight.play(2) and f.play(2))
			assert(j.fight.bronze_attacks == 3 and j.fight.snapshot() == f.snapshot())
		elif id == R.OATH:
			var hp := j.fight.hp
			j.fight._hit(S.PLAYER,7,S.ATTACK,S.ENEMY)
			assert(j.fight.hp == hp-7)
		else:
			assert(World.Bestiary.step(j.fight) and World.Bestiary.step(f))
			assert(j.fight.turn == 3 and j.fight.snapshot() == f.snapshot())
		assert(World.clear_fight(j) and j.state.mode == "complete" and j.book.active.is_empty())
		var next := J.new(j.book)
		var choices := T.Rules.generate(2)
		assert(next.start(T.Rules.start(2,choices.classes[2],choices.artifacts[1])))
		assert(next.state.get("relics",[]).is_empty())
	return true

static func legacy(path: String) -> bool:
	var j := start_event("drowned_bell",4)
	assert(j.visit.encounter == "office_noye" and World.clear_fight(j))
	j = T.reload_run(j,path.path_join("v4"))
	assert(not j.visit.has("relic") and j.state.get("relics",[]).is_empty())
	# Schéma v5 de 3a.3 avant les reliques. Ne jamais réécrire les fixtures.
	j = start_event("drowned_bell")
	assert(World.clear_fight(j))
	j.visit.erase("relic")
	j.state.erase("relics")
	j.book.history.back().erase("relics")
	j.state.journal = j.state.journal.filter(func(line): return not line.begins_with("Relique reçue ·"))
	var receipt: Dictionary = j.visit.duplicate(true)
	var gold: int = j.state.gold
	j = T.reload_run(j,path.path_join("v5"))
	assert(j.visit == receipt and j.state.gold == gold and j.state.get("relics",[]).is_empty())
	assert(j.reward("") and not j.reward("") and j.state.get("relics",[]).is_empty())
	return true

static func peace(path: String) -> bool:
	for action in ["offer","inspect","confess","leave"]:
		var j := Cases.prepare("votive",2,2) if action == "leave" else Cases.sample(action,15 if action == "inspect" else 13,1 if action == "inspect" else 2)
		assert(Cases.pick(j,action) and j.state.mode == "map")
		j = T.reload_run(j,path.path_join(action))
		assert(not j.visit.has("relic") and j.state.get("relics",[]).is_empty())
		if action in ["offer","inspect"]:
			assert("last_flame" in j.state.facts and j.state.fragments[j.state.path.back()] == "last_faithful")
	var defeat := start_event("last_faithful")
	defeat.fight._hit(S.PLAYER,999,S.ATTACK,S.ENEMY)
	assert(defeat.record() and defeat.state.mode == "death" and defeat.state.get("relics",[]).is_empty())
	return true

# Les tests unitaires isolent les bonus par comparaison à un départ identique.
static func battle(relics: Array, hero := 1, enemies := ["great_ringer"]) -> C:
	var options := T.Rules.generate(16)
	var run := T.Rules.start(16,options.classes[hero],options.artifacts[1])
	run.formation = enemies
	run.relics = relics
	return C.new(run,16)

static func mage(cards: Array, enemies := ["great_ringer"]) -> C:
	var f := battle([R.BRONZE],1,enemies)
	f.draw_pile.append_array(f.hand)
	f.hand.clear()
	for key in cards:
		f.hand.append(C.Instance.create(f.deck,"mage."+key))
	f.energy = 8
	return f

static func bronze() -> bool:
	var f := mage(["c04","c04","c04","c04"])
	f.enemy_block = 18
	assert(f.play(10) and f.play(11) and f.bronze_attacks == 2 and f.enemy_block == 0)
	var before := f.snapshot().duplicate(true)
	for i in 4:
		assert(f.preview(12).damage == 17)
		assert(not f.play(12,"inconnu"))
	assert(f.snapshot() == before and f.play(12) and f.bronze_attacks == 3)
	assert(f.resolved_hits.map(func(hit): return hit.amount) == [11,3,3])
	assert(f.preview(13).damage == 9 and f.play(13) and f.enemy_hp == 190-17-9)
	f.restart()
	assert(f.bronze_attacks == 0)
	f = mage(["c04","c04","c07"],["watcher","watcher"])
	assert(f.play(10,"foe_1") and f.play(11,"foe_2"))
	assert(f.preview(12,"foe_1").damage == 19 and f.preview(12,"foe_2").damage == 11)
	assert(f.play(12))
	assert(f.resolved_hits.map(func(hit): return hit.amount) == [19,11])
	f = mage(["c04","c04","c08"])
	assert(f.play(10) and f.play(11) and f.play(12) and f.cancel_choice() and f.bronze_attacks == 2)
	assert(f.play(12) and f.choose_card(1) and f.bronze_attacks == 3)
	assert(f.spell_preview(12).damage == 26)
	var copy := C.new(f._start,f._seed,f.deck)
	copy.restore(f.snapshot(),f.metrics.duplicate())
	assert(copy.spell_preview(12).damage == 26 and World.Bestiary.step(copy) and World.Bestiary.step(f))
	assert(f.snapshot() == copy.snapshot() and f.enemy_hp == 190-18-(26-10))
	return true

static func seal() -> bool:
	for hero in 3:
		var reference := battle([],hero)
		var f := battle([R.SEAL],hero)
		assert(f.hand == reference.hand)
		for turn in [2,3]:
			assert(World.Bestiary.step(reference) and World.Bestiary.step(f))
			assert(f.turn == turn and f.hand.size() == reference.hand.size()+(2 if turn == 2 else 0))
	return true

static func oath() -> bool:
	var f := battle([R.OATH])
	var hp := f.hp
	f.block = 10
	f._hit(S.PLAYER,10,S.ATTACK,S.ENEMY)
	assert(not f.oath_spent and f.hp == hp and f.block == 0)
	f.modifiers.add("vitality",2,"combat","Réserve")
	f._hit(S.PLAYER,4,S.ATTACK,S.ENEMY)
	assert(not f.oath_spent and f.hp == hp and f.modifiers.temporary_hp() == 0)
	f._hit(S.PLAYER,2,S.SACRIFICE,S.PLAYER)
	assert(f.hp == hp-2 and not f.oath_spent)
	f.block = 3
	f._hit(S.PLAYER,11,S.ATTACK,S.ENEMY)
	assert(f.hp == hp-4 and f.oath_spent and f.block == 0)
	f._hit(S.PLAYER,11,S.ATTACK,S.ENEMY)
	assert(f.hp == hp-15)
	f.restart()
	assert(not f.oath_spent)
	f._hit(S.PLAYER,2,S.POISON,S.ENEMY)
	assert(f.hp == hp and f.oath_spent)
	f._hit(S.PLAYER,2,S.ATTACK,S.ENEMY)
	assert(f.hp == hp-2)
	# Glas à quatre impacts de 3. Après 4 armure, seuls les deux points
	# du deuxième impact consomment le Serment. Les deux derniers passent.
	f = battle([R.OATH],1,["drowned_bell"])
	f.block = 6
	assert(World.Bestiary.step(f) and World.Bestiary.step(f) and not f.oath_spent)
	f.block = 4
	var before := f.snapshot().duplicate(true)
	assert(World.Bestiary.prediction(f).loss == 6 and f.snapshot() == before)
	assert(World.Bestiary.step(f) and f.hp == hp-6 and f.oath_spent)
	return true
