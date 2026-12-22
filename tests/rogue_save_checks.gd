extends RefCounted

const Q = preload("res://tests/rogue_card_checks.gd")
const C = Q.C
const Save = preload("res://tests/mage_checks.gd")
const Rewards = preload("res://tests/rogue_reward_checks.gd")

static func check(path: String) -> bool:
	assert(pending(path) and copies(path) and free_copy(path) and curses(path) and old_duel(path))
	assert(contract_during_phase(path))
	return true

static func pending(path: String) -> bool:
	var f := Q.battle(["c09","r16","c17"])
	assert(f.play(10))
	var before := f.snapshot()
	assert(f.play(11) and f.choice.kind == "corpses" and f.choice.options == [1,2])
	assert(not f.choose_rogue(3) and not f.end_turn() and f.cancel_choice() and before == f.snapshot())
	assert(f.play(11))
	f = Save.saved(f,path.path_join("quantity"))
	assert(f.choose_rogue(2) and f.block == 8 and f.hand.size() == 3 and f.rogue.corpses == 0)
	assert(f.fouille() and f.play(12))
	f = Save.saved(f,path.path_join("searched"))
	assert(f.rogue.searched and not f.fouille() and f.energy == 1)
	for index in [0,1]:
		f = Q.battle(["l08","c07"],15,16)
		assert(f.play(10) and f.play(11) and f.choice.kind == "die" and f.choice.options == [0,1])
		assert(not f.cancel_choice() and not f.end_turn() and not f.choose_rogue(2))
		var frozen := f.snapshot().duplicate(true)
		var face: int = f.choice.dice[index]
		var value: int = f.choice.values[index]
		assert(face in range(1,21) and value == mini(20,face+2))
		for i in 30: assert(f.rogue_preview(index).damage == value)
		assert(frozen == f.snapshot())
		var loaded := Save.saved(f,path.path_join("die_"+str(index)))
		assert(loaded.choice == f.choice and loaded.choose_rogue(index) and f.choose_rogue(index))
		assert(loaded.snapshot() == f.snapshot() and f.enemy_hp == 38-value and f.energy == 0)
		assert(not f.choose_rogue(index) and f.last_damage.die == value)
	return true

static func copies(path: String) -> bool:
	var f := Q.battle(["r21","r21"])
	assert(not f.play(10) and not f.play(11) and not f.preview(10).reason.is_empty())
	f = Q.battle(["r21","r21","c03"])
	assert("exhaust" in f.model_for(10).keywords and "exhaust" in f.preview(10).keywords)
	var permanent: int = f.deck.instances.size()
	var before := f.snapshot()
	assert(f.play(10) and f.choice.kind == "copy" and f.choice.options == [12])
	assert(f.rogue_preview(10).is_empty() and f.rogue_preview(11).is_empty())
	assert(not f.choose_rogue(11) and f.cancel_choice() and before == f.snapshot())
	assert(f.play(10))
	f = Save.saved(f,path.path_join("copy"))
	assert(f.rogue_preview(12).selected_cost == 1 and f.energy == before.energy and 10 not in f.exhausted)
	assert(f.choose_rogue(12) and 13 in f.hand and f.preview(13).cost == 1)
	assert(10 in f.exhausted and 12 in f.hand and f.energy == before.energy-1 and not f.choose_rogue(12))
	assert("exhaust" in f.preview(13).keywords and not f.play(10))
	assert(f.deck.instances.back().temporary and f.play(11) and 13 in f.choice.options and f.choose_rogue(13))
	assert(f.deck.instances.back().temporary and f.model_for(14).id == "rogue.c03")
	f = Save.saved(f,path.path_join("duplicate"))
	assert(10 in f.exhausted and 11 in f.exhausted and 13 in f.hand and 12 in f.hand)
	assert(f.preview(14).cost == 0 and f.play(14) and 14 in f.exhausted)
	assert(f.play(13) and 13 in f.exhausted and f.energy == 0 and 12 in f.hand)
	f.sacrifice(999)
	assert(f.deck.instances.size() == permanent and not f.deck.instances.any(func(item): return item.get("temporary",false)))
	return true

# Main entière, pioche et défausse vides. La pioche gratuite ne peut récupérer la source.
static func free_copy(path: String) -> bool:
	var f := Q.battle(["r21","l09"])
	f.hand.append_array(f.draw_pile)
	f.draw_pile.clear()
	assert(f.play(11) and f.choose_rogue(10))
	f._draw(1)
	assert(f.discard.is_empty() and f.draw_pile.is_empty() and 8 in f.hand)
	assert(f.preview(10).cost == 0 and "exhaust" in f.preview(10).keywords)
	var before := f.snapshot()
	assert(f.play(10) and f.rogue_preview(8).selected_cost == 0 and 10 not in f.exhausted)
	f = Save.saved(f,path.path_join("free_copy"))
	assert(f.cancel_choice() and f.snapshot() == before)
	assert(f.play(10) and f.choose_rogue(8) and 10 in f.exhausted and 8 in f.hand)
	assert(f.preview(13).cost == 0 and "exhaust" in f.preview(13).keywords)
	assert(f.play(13) and 13 in f.exhausted and f.effects.next_attack == 3 and f.energy == before.energy)
	f = Save.saved(f,path.path_join("free_copy_spent"))
	var spent := f.snapshot()
	assert(not f.play(10) and not f.play(13) and f.snapshot() == spent)
	assert(f.hand.has(8) and f.discard.is_empty() and f.draw_pile.is_empty())
	return true

static func curses(path: String) -> bool:
	var seen := {}
	for n in range(1,101):
		if seen.size() == 3: break
		var f := Q.battle(["l09","c03","r21"],n)
		f.gold = 8
		assert(f.play(10) and f.choice.kind == "heritage" and 11 in f.choice.options)
		var before := f.snapshot()
		for i in 10: f.rogue_preview(11)
		assert(before == f.snapshot())
		var copy := Save.saved(f,path.path_join("heritage"))
		assert(f.choose_rogue(11) and copy.choose_rogue(11) and copy.snapshot() == f.snapshot() and copy.deck == f.deck)
		assert(f.preview(11).cost == 0 and 10 in f.exhausted and f.discard == [13])
		var id: String = f.model_for(13).id
		assert(id in Rewards.CURSES and f.deck.instances.back().temporary)
		if seen.has(id): continue
		seen[id] = true
		assert(reject_permanent(f,path.path_join("invalid_"+id)))
		f = Save.saved(f,path.path_join(id))
		assert(f.model_for(13).id == id and f.preview(11).cost == 0)
		f.discard.erase(13)
		f.draw_pile.append(13)
		f._draw(1)
		assert(f.stats().dexterity == (12 if id == "curse.numb" else 14))
		assert(f.stats().luck == (8 if id == "curse.omen" else 10))
		assert(f.gold == (3 if id == "curse.greed" else 8))
		var drawn := f.stats()
		var wallet := f.gold
		f.hand.erase(13)
		f.draw_pile.append(13)
		f._draw(1)
		assert(drawn == f.stats() and wallet == f.gold)
		f = Save.saved(f,path.path_join("drawn_"+id))
		assert(f.play(12) and 13 in f.choice.options and f.choose_rogue(13))
		assert(f.model_for(14).id == id and f.deck.instances.back().temporary)
		if id == "curse.greed":
			assert(not f.play(13) and not f.play(14))
		else:
			assert(f.preview(13).cost == 1 and f.play(13) and 13 in f.exhausted)
			assert(f.stats().dexterity == 14 and f.stats().luck == 10)
		f = Save.saved(f,path.path_join("copied_"+id))
		f._hit(Q.S.ENEMY,999,Q.S.CARD,Q.S.PLAYER)
		assert(f.outcome == C.Outcome.VICTORY and f.deck.instances.size() == 13)
	return seen.size() == 3

static func old_duel(path: String) -> bool:
	var start := Q.Start.start(9)
	var f := C.new(start,9)
	var book := Q.Start.Store.Chronicle.new()
	assert(book.begin(start,f))
	book.active.combat.erase("rogue")
	book.active.combat.erase("rogue_choice")
	var store := Q.Start.Store.new(path.path_join("v4"))
	assert(store.save(book))
	var restored: C = store.load_profile().resume().combat
	assert(restored.snapshot() == f.snapshot() and restored.gold == 40 and restored.deck == f.deck)
	assert(restored.play(7))
	restored.restart()
	assert(restored.snapshot() == f.snapshot())
	return true

# Un mercenaire tue une cible marquée à la fin du tour. La seconde reste à jouer.
static func contract_during_phase(path: String) -> bool:
	var f := Q.battle(["l04","c01","r14"],15,10,["watcher","watcher"])
	f.gold = 30
	f.formation.units[0].hp = 8
	assert(f.play(10) and f.play(11,"foe_1") and f.play(12))
	assert(f.gold == 0 and f.end_turn() and f.formation.phase)
	assert(f.metrics.kills == 1 and f.block == 5 and f.hand.size() == 2)
	assert(f.formation.units[1].hp == 30 and f.gold == 10 and f.bounty_gold == 10 and f.energy_credit == 1)
	var retained := f.hand.duplicate()
	var resumed := Q.Multi.save(f,path.path_join("contract_phase"))
	assert(resumed.formation.phase and resumed.hand == retained and resumed.energy_credit == 1)
	assert(Q.Multi.finish(f) and Q.Multi.finish(resumed) and resumed.snapshot() == f.snapshot())
	assert(resumed.turn == 2 and resumed.energy == 4 and resumed.energy_credit == 0)
	assert(resumed.hand.size() == 7 and retained.all(func(id): return id in resumed.hand))
	assert(resumed.gold == 10 and resumed.bounty_gold == 10 and resumed.metrics.kills == 1)
	assert(resumed.end_turn() and Q.Multi.finish(resumed))
	assert(resumed.turn == 3 and resumed.energy == 3 and resumed.gold == 10 and resumed.bounty_gold == 10)
	return true

# Même profil et même exemplaire, avec puis sans le marqueur de durée de vie.
static func reject_permanent(f: C, directory: String) -> bool:
	var disk := Q.Start.Store.new(directory)
	var book := disk.load_profile()
	var fresh := C.new(f._start,f._seed,f.deck)
	assert(book.begin(f._start,fresh))
	fresh.restore(f.snapshot(),f.metrics)
	assert(book.record(fresh) and disk.save(book))
	assert(not disk._read(disk.path).is_empty())
	assert(book.active.deck.instances.back().erase("temporary"))
	assert(disk.save(book) and disk._read(disk.path).is_empty())
	return true
