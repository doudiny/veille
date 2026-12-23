extends RefCounted

const M = preload("res://tests/mage_checks.gd")
const C = M.Combat
const Deck = preload("res://src/deck_index.gd")
const CURSE = "curse.drowned"

# Reliquaire humain, sans bonus de dégâts. Main arrangée pour isoler les règles de chaque modèle.
static func battle(ids: Array, enemies := [], catalog := {}) -> C:
	var run := M.start(16)
	run.hero.stats.merge({"strength":6,"dexterity":9,"vitality":10,"intelligence":15,"luck":10,"charisma":11},true)
	run.max_hp = 50
	if not enemies.is_empty(): run.formation = enemies
	var f := C.new(run,16,{},catalog)
	M.hand(f,[])
	for key in ids:
		f.hand.append(C.Instance.create(f.deck,"mage."+key))
	return f

static func check(path: String) -> bool:
	assert(basics() and duality(path) and casting(path))
	assert(chance(path) and overload(path) and memory(path))
	assert(pacts(path) and curses(path) and book(path))
	print("OK / Reliquaire 2c.2d, Dualité, Surcharge, D20, accélération, Distorsion, Mémoire, Pactes et Malédiction")
	return true

static func basics() -> bool:
	var f := battle(["c02"])
	assert(f.play(10) and f.enemy_hp == 23 and f.block == 4)
	f = battle(["c03","c11","r06"])
	assert(f.play(10) and f.block == 5)
	assert(f.play(11) and f.block == 10 and f.enemy_statuses.weakness.value == 1)
	assert(f.play(12) and f.enemy_hp == 27 and f.enemy_statuses.vulnerable.value == 1)
	f = battle(["r06","r01","c04"])
	assert(f.play(10) and f.enemy_statuses.is_empty())
	assert(f.play(11) and f.block == 6)
	assert(f.play(12) and f.resolved_hits.size() == 3 and f.enemy_hp == 18)
	assert(f.resolved_hits.all(func(hit): return hit.amount == 3))
	f = battle(["c05","c06","r04"])
	assert(f.play(10) and f.hp == 47 and f.energy == 4 and f.exhausted == [10])
	assert(f.play(11) and f.hp == 45 and f.block == 13)
	assert(f.play(12) and f.hp == 43 and f.hand.size() == 2 and f.exhausted == [10,12])
	f = battle(["c07"],["watcher","watcher"])
	assert(f.play(10) and f.formation.units.all(func(u): return u.hp == 27))
	return true

static func duality(path: String) -> bool:
	var f := battle(["c08","l01"])
	var before := f.snapshot()
	assert(f.play(10) and f.casting.choice.kind == "duality" and f.energy == 3)
	assert(not f.choose_card(2) and not f.end_turn() and f.cancel_choice() and f.snapshot() == before)
	assert(f.play(10))
	f = M.saved(f,path.path_join("duality"))
	assert(f.choose_card(0) and not f.choose_card(0) and f.enemy_hp == 32 and f.energy == 2)
	assert(f.casting.entries.is_empty() and 10 in f.discard)
	assert(f.play(11) and f.choose_card(0) and f.enemy_hp == 18 and f.energy == 0)
	f = battle(["c13","explosion","explosion","explosion","c08"])
	for n in 4:
		assert(f.preview(10).damage == 5 + 4*n)
		if n < 3: assert(f.play(11+n))
	f.energy = 1
	assert(f.casting.full() and f.play(14) and not f.choose_card(1))
	assert(f.energy == 1 and 14 in f.hand and f.choose_card(0) and f.enemy_hp == 32)
	f = battle(["c12"],["watcher","watcher"])
	assert(f.play(10,"foe_1") and f.choose_card(0))
	assert(f.formation.units[0].hp == 27 and f.formation.units[1].hp == 38)
	f = battle(["c12","r02"],["watcher","watcher"])
	assert(f.play(10,"foe_1") and f.choose_card(1) and f.play(11))
	assert(f.formation.units.all(func(u): return u.hp == 23) and f.casting.entries.is_empty())
	# La redirection suspend Fontaine et la pioche. Aucun second paiement à la reprise.
	f = battle(["c08","r07","projectile"],["watcher","watcher","watcher"])
	f.formation.units[0].hp = 1
	assert(f.play(10,"foe_1") and f.choose_card(1) and f.play(11) and f.play(12,"foe_1"))
	assert(f.end_turn())
	while f.formation.phase: assert(f.advance_enemy())
	assert(f.casting.choice.kind == "target" and f.hand.is_empty() and f.energy == 3)
	f = M.saved(f,path.path_join("target"))
	assert(not f.choose_target("foe_1") and f.choose_target("foe_3"))
	assert(f.formation.find("foe_3").hp == 20 and f.formation.find("foe_2").hp == 38)
	assert(f.energy == 5 and f.hand.size() == 5 and f.metrics.cards_played == 3)
	return true

static func casting(path: String) -> bool:
	var f := battle(["l01","c03","r08"])
	assert(f.play(10) and f.choose_card(1) and f.casting.find(10).remaining == 2)
	var before := f.snapshot()
	assert(f.play(11) and f.casting.choice.kind == "accelerate" and not f.choose_card(11))
	assert(f.cancel_choice() and f.snapshot() == before and f.play(11))
	f = M.saved(f,path.path_join("geste"))
	assert(f.choose_card(10) and f.casting.find(10).remaining == 1 and f.block == 5 and f.energy == 0)
	assert(f.play(12) and f.casting.choice.kind == "accelerate" and f.hp == 50)
	f = M.saved(f,path.path_join("rituel"))
	assert(f.choose_card(10) and f.hp == 46 and f.enemy_hp == 4 and f.casting.entries.is_empty())
	f = battle(["l01","r11","c08","r11","r08"])
	f.enemy_hp = 120
	assert(f.play(10) and f.choose_card(1) and f.spell_preview(10).damage == 34)
	f.energy = 3
	assert(f.play(11) and f.exhausted == [11])
	assert(f.casting.find(10).remaining == 3 and f.spell_preview(10).damage == 68)
	f = M.saved(f,path.path_join("distorsion"))
	assert(f.play(12) and f.choose_card(1))
	f.energy = 2
	assert(f.play(13) and f.casting.find(10).remaining == 3 and f.spell_preview(10).damage == 68)
	assert(f.casting.find(12).remaining == 2 and f.spell_preview(12).damage == 36)
	assert(f.play(14) and f.choose_card(10) and f.enemy_hp == 52 and f.hp == 46)
	assert(f.casting.entries.size() == 1 and f.casting.find(12).remaining == 2)
	f = battle(["r07","c08","r02"])
	assert(f.play(10) and f.play(11) and f.choose_card(1) and f.play(12))
	assert(f.casting.entries.is_empty() and f.energy == 2 and f.exhausted == [10] and f.enemy_hp == 20)
	f = battle(["r07"])
	assert(f.play(10) and f.end_turn() and f.energy == 5 and f.exhausted == [10])
	f = M.saved(f,path.path_join("fontaine"))
	assert(f.energy == 5 and f.end_turn() and f.energy == 3)
	return true

static func chance(path: String) -> bool:
	var f := battle(["c09","c10"])
	assert(f.preview(10).critical.chance == 25)
	f.modifiers.add("luck",12,"combat","Essai")
	assert(f.preview(10).critical.chance == 100 and f.play(10) and f.enemy_hp == 24)
	assert(f.play(11) and f.enemy_hp == 24)
	var before := f.snapshot()
	for i in 100: f.spell_preview(11)
	assert(before == f.snapshot())
	var resumed := M.saved(f,path.path_join("orage"))
	assert(f.end_turn() and resumed.end_turn() and f.snapshot() == resumed.snapshot())
	assert(24-f.enemy_hp in range(8,19))
	f = battle(["r13","l01"])
	f.enemy_hp = 100
	assert(f.preview(10).critical.chance == 30)
	f.modifiers.add("luck",10,"combat","Essai")
	assert(f.play(10) and f.play(11) and f.choose_card(1))
	assert(f.end_turn() and f.enemy_hp == 42 and f.casting.entries.is_empty())
	return true

static func overload(path: String) -> bool:
	var f := battle(["r03"])
	assert(f.play(10) and f.energy == 1 and f.hp == 50 and f.enemy_hp == 22)
	for energy in [0,1]:
		f = battle(["r03"])
		f.energy = energy
		f.block = 9
		C.Statuses.apply(f.player_statuses,"resistance",1,C.Statuses.PLAYER)
		var before := f.snapshot()
		assert(f.preview(10).cost == energy and f.preview(10).sacrifice == (2-energy)*3)
		assert(f.snapshot() == before and f.play(10))
		assert(f.energy == 0 and f.hp == 50-(2-energy)*3 and f.block == 9 and f.enemy_hp == 16)
	f = battle(["l05"])
	f.energy = 0
	assert(f.play(10) and f.hp == 44 and f.enemy_hp == 16 and f.enemy_statuses.weakness.value == 1)
	f = battle(["r03"])
	f.energy = 0
	f.hp = 6
	assert(f.play(10) and f.outcome == C.Outcome.DEFEAT and f.enemy_hp == 38)
	var elf := M.fight(2)
	elf.hand.append(C.Instance.create(elf.deck,"mage.r03"))
	elf.energy = 1
	var life := elf.hp
	assert(elf.play(10) and elf.hp == life and elf.energy == 0 and elf.effects.discount_used)
	elf = M.saved(elf,path.path_join("elf"))
	assert(elf.hp == life and elf.effects.discount_used)
	return true

static func memory(path: String) -> bool:
	var f := battle(["r12"])
	var empty := f.snapshot()
	assert(not f.preview(10).reason.is_empty() and not f.play(10) and f.snapshot() == empty)
	f.draw_pile.erase(0)
	f.draw_pile.erase(1)
	f.discard.assign([0,1])
	var before := f.snapshot()
	assert(f.play(10) and f.casting.choice.kind == "memory" and not f.choose_card(2))
	assert(f.cancel_choice() and f.snapshot() == before)
	assert(f.play(10) and f.energy == 3)
	f = M.saved(f,path.path_join("memory"))
	assert(f.choose_card(1) and not f.choose_card(0) and f.discard == [0] and f.hand == [1])
	assert(f.energy == 2 and f.exhausted == [10] and f.preview(1).cost == 0)
	f = M.saved(f,path.path_join("recovered"))
	assert(f.play(1) and f.energy == 2 and f.exhausted == [10,1])
	f = M.saved(f,path.path_join("temporary_exhaust"))
	assert(f.exhausted == [10,1])
	# La défausse forcée ne révoque ni la gratuité ni l’épuisement avant la fin du tour.
	for second in [false,true]:
		f = battle(["r12","focus","r12"])
		f.draw_pile.erase(0)
		f.discard.append(0)
		var original := f.deck.duplicate(true)
		assert(f.play(10) and f.choose_card(0) and f.preview(0).cost == 0)
		assert(f.play(11) and f.casting.choice.kind == "discard" and f.choose_card(0))
		assert(0 in f.discard and 0 not in f.hand)
		f = M.saved(f,path.path_join("memory_discard_"+str(second)))
		if second:
			assert(f.play(12) and f.choose_card(0))
		else:
			f._draw(f.draw_pile.size()+f.discard.size())
		assert(f.hand.count(0) == 1 and f.preview(0).cost == 0 and 0 not in f.discard)
		var remaining := f.energy
		assert(f.play(0) and f.energy == remaining and f.exhausted.count(0) == 1)
		assert(0 not in f.discard and f.deck == original)
	for key in ["projectile","r04"]:
		f = battle(["r12",key])
		f.hand.erase(11)
		f.discard.append(11)
		var permanent := f.deck.duplicate(true)
		assert(f.play(10) and f.choose_card(11) and f.end_turn())
		assert(11 in f.discard and f.deck == permanent)
		f.discard.erase(11)
		f.hand.append(11)
		assert(f.preview(11).cost == f.model_for(11).cost and f.play(11))
		assert((11 in f.exhausted) == (key == "r04") and f.deck == permanent)
	return true

static func pacts(path: String) -> bool:
	for life in [48,30]:
		var f := battle(["r09"])
		f.hp = life
		assert(f.play(10) and f.hp == mini(44,life) and f.max_hp() == 44)
		assert(f.stats().intelligence == 20 and f.stats().vitality == 7)
		assert(f.effects.sacrificed == 0 and f.metrics.damage_taken == 0)
		f = M.saved(f,path.path_join("knowledge_"+str(life)))
		f.finish_effects()
		assert(f.hp == mini(44,life) and f.max_hp() == 50 and f.stats().intelligence == 15)
	for mode in ["stack","unique"]:
		var lab := C.Catalog.revision(3).duplicate(true)
		lab.models["mage.r09"].pact.mode = mode
		lab.models["mage.r10"].pact.mode = mode
		var stacked: bool = mode == "stack"
		var knowledge := battle(["r09","r09"],[],lab)
		assert(knowledge.play(10) and knowledge.play(11) == stacked)
		assert(knowledge.max_hp() == (38 if stacked else 44))
		assert(knowledge.stats().intelligence == (25 if stacked else 20))
		var catalyst := battle(["r10","r10","l01"],[],lab)
		assert(catalyst.play(10) and catalyst.play(11) == stacked)
		catalyst.energy = 2
		assert(catalyst.play(12) and catalyst.choose_card(1))
		catalyst.draw_pile.append(C.Instance.create(catalyst.deck,CURSE))
		catalyst._draw(1)
		assert(catalyst.enemy_hp == (4 if stacked else 38))
		assert(catalyst.casting.entries.is_empty() == stacked)
		if not stacked: assert(catalyst.casting.find(12).remaining == 1)
		print("Essai Pactes Reliquaire ",mode," · INT ",knowledge.stats().intelligence," · PV max ",knowledge.max_hp()," · dégâts Météore ",38-catalyst.enemy_hp)
	var f := battle(["l02","c05","c06"])
	assert(f.play(10) and f.play(11) and f.block == 5)
	assert(f.play(12) and f.block == 18)
	assert(f.end_turn() and f.block == 0)
	f.hand.append(C.Instance.create(f.deck,"mage.c05"))
	assert(f.play(13) and f.block == 5)
	f = battle(["l04","explosion","explosion"])
	assert(f.play(10) and f.play(11) and f.enemy_hp == 22 and f.casting.entries.is_empty())
	f.energy = 1
	assert(f.play(12) and f.casting.find(12).remaining == 1)
	assert(f.end_turn() and f.enemy_hp == 6)
	f.hand.append(C.Instance.create(f.deck,"mage.c08"))
	assert(f.play(13) and f.choose_card(1) and f.outcome == C.Outcome.VICTORY)
	return true

static func curses(path: String) -> bool:
	# Chercher une véritable main initiale contenant la Malédiction pour chacune des trois classes.
	for class_index in 3:
		var seen := false
		for n in range(1,101):
			var choices := M.Rules.generate(n)
			var hero: Dictionary = choices.classes[class_index]
			if hero.race_id != "human": continue
			var start := M.Rules.start(n,hero,choices.artifacts[1])
			var initial := C.new(start,n)
			var id := C.Instance.create(initial.deck,CURSE)
			var f := C.new(start,n,initial.deck)
			if id not in f.hand: continue
			var opening := f.snapshot()
			seen = true
			var base: int = hero.stats.intelligence
			assert(f.stats().intelligence == maxi(0,base-2))
			assert(f.preview(id).cost == 1 and f.play(id) and f.energy == 2)
			assert(f.stats().intelligence == base and id in f.exhausted)
			f = M.saved(f,path.path_join("curse_"+hero.id))
			f.restart()
			assert(f.snapshot() == opening)
			assert(id in f.hand and f.stats().intelligence == maxi(0,base-2))
			f.finish_effects()
			assert(f.stats().intelligence == base)
			break
		assert(seen)
	var f := battle(["r10","l01"])
	assert(f.play(10) and f.play(11) and f.choose_card(1))
	var id := C.Instance.create(f.deck,CURSE)
	f.draw_pile.append(id)
	f._draw(1)
	assert(f.stats().intelligence == 13 and f.casting.find(11).remaining == 1)
	f = M.saved(f,path.path_join("catalyst"))
	var state := f.snapshot()
	var index := Deck.new(f.deck,f._start.hero,f)
	for row in index.piles.deck: index.details(row)
	assert(f.snapshot() == state and f.enemy_hp == 38)
	f.hand.erase(id)
	f.discard.append(id)
	assert(f.stats().intelligence == 13)
	f.hand.append_array(f.draw_pile)
	f.draw_pile.clear()
	f._draw(1)
	assert(id in f.hand and f.stats().intelligence == 13 and f.enemy_hp == 4)
	assert(f.casting.entries.is_empty() and not f.play(id))
	f.finish_effects()
	assert(f.stats().intelligence == 15)
	return true

static func book(path: String) -> bool:
	var f := battle(["l06"])
	var permanent: Array = f.deck.instances.duplicate(true)
	assert(f.play(10) and f.hand.is_empty())
	f = M.saved(f,path.path_join("book_before"))
	assert(f.end_turn())
	var copies: Array = f.deck.instances.filter(func(item): return item.get("temporary",false))
	assert(copies.size() == 1 and copies.front().instance_id in f.hand)
	var id: int = copies.front().instance_id
	var model := f.model_for(id)
	assert(model.id != "mage.l06" and model in f.catalog.general and model.id != CURSE)
	assert(f.preview(id).cost == maxi(0,model.cost-1))
	assert("exhaust" in f.preview(id).keywords)
	var index := Deck.new(f.deck,f._start.hero,f)
	assert(index.piles.deck.size() == permanent.size())
	var resumed := M.saved(f,path.path_join("book_after"))
	assert(f.end_turn() and resumed.end_turn())
	assert(f.snapshot() == resumed.snapshot() and f.deck == resumed.deck)
	f.finish_effects()
	assert(f.deck.instances == permanent)
	return true
