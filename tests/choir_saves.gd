extends RefCounted

const Q = preload("res://tests/bestiary_checks.gd")
const Multi = Q.Multi
const Corruption = preload("res://tests/bestiary_save_checks.gd")
const Mage = preload("res://tests/mage_general_checks.gd")
const C = Q.C
const S = Q.S
const GUILT = "curse.guilt"

static func check(directory: String) -> bool:
	for hero in 3:
		assert(accusation(hero,directory.path_join(str(hero))))
	assert(discard() and catalyst() and double_loss() and death(directory.path_join("mort")))
	assert(rejects(directory.path_join("rejets")))
	return true

# Partir de l'action réelle puis placer l'exemplaire au sommet de la prochaine pioche.
static func charge(f: C) -> int:
	assert(f.end_turn() and f.advance_enemy())
	var item: Dictionary = f.deck.instances.back()
	assert(item.card_id == GUILT and item.temporary and item.instance_id in f.discard)
	assert(f.guilt_loss() == 0 and f.focus.ai.accusations == 1)
	f.discard.erase(item.instance_id)
	f.draw_pile.append(item.instance_id)
	assert(Multi.finish(f) and item.instance_id in f.hand)
	return item.instance_id

static func accusation(hero: int, directory: String) -> bool:
	var f := Q.battle("confessor",16,hero)
	var initial := f.snapshot().duplicate(true)
	var start_deck := f.deck.duplicate(true)
	var stats := f.stats()
	assert(Q.prediction(f).guilt and GUILT not in C.Catalog.ROGUE_CURSES)
	assert(not f.catalog.general.any(func(m): return m.id == GUILT))
	var id := charge(f)
	assert(f.stats() == stats and f.model_for(id).cost == 1 and f.model_for(id).curse)
	assert(f.guilt_loss() == 3 and Q.prediction(f).damage == 11)
	var paid := Multi.save(f,directory.path_join("hand"))
	var cost: int = paid.preview(id).cost
	assert(cost == (0 if paid.effects.discounted == id else 1))
	var energy := paid.energy
	assert(paid.play(id) and paid.energy == energy-cost and paid.guilt_loss() == 0)
	assert(id in paid.exhausted and id not in paid.discard and not paid.play(id))
	paid = Multi.save(paid,directory.path_join("paid"))
	var health := paid.hp
	assert(paid.end_turn() and paid.hp == health and Multi.finish(paid))
	var plan := Q.prediction(paid)
	assert(plan.intent == "repent" and plan.status == "vulnerable" and plan.duration == 1)
	paid._hit(S.ENEMY,999,S.CARD,S.PLAYER)
	assert(paid.outcome == C.Outcome.VICTORY and paid.deck == start_deck)
	f.block = 40
	assert(f.end_turn() and f.block == 40 and f.hp == health-3)
	var resumed := Multi.save(f,directory.path_join("charged"))
	assert(Multi.finish(f) and Multi.finish(resumed) and f.hp == health-3)
	assert(resumed.snapshot() == f.snapshot() and f.metrics == resumed.metrics)
	resumed.restart()
	assert(resumed.deck == start_deck and resumed.snapshot() == initial)
	return true

static func discard() -> bool:
	var f := Q.battle("confessor",16,1)
	var id := charge(f)
	if 8 not in f.hand:
		f.draw_pile.erase(8)
		f.discard.erase(8)
		f.hand.append(8)
	assert(f.play(8) and f.casting.choice.kind == "discard" and not f.end_turn())
	assert(f.choose_card(id) and id in f.discard and f.guilt_loss() == 0)
	var hp := f.hp
	assert(f.end_turn() and hp == f.hp)
	return true

static func catalyst() -> bool:
	var f := Mage.battle(["r10","l01"])
	assert(f.play(10) and f.play(11) and f.choose_card(1))
	var id := C.Instance.create(f.deck,GUILT)
	f.deck.instances.back().temporary = true
	f.draw_pile.append(id)
	var before := f.stats()
	f._draw(1)
	assert(f.stats() == before and f.casting.find(11).remaining == 1 and f.guilt_loss() == 3)
	return true

static func double_loss() -> bool:
	for hp in [20,6]:
		var f := Q.battle("confessor")
		for i in 2:
			f.hand.append(C.Instance.create(f.deck,GUILT))
			f.deck.instances.back().temporary = true
		f.hp = hp
		f.block = 15
		assert(f.guilt_loss() == 6 and f.end_turn() and f.hp == hp-6 and f.block == 15)
		if hp == 6:
			assert(f.outcome == C.Outcome.DEFEAT and not f.advance_enemy() and f.deck.instances.size() == 10)
	return true

# La malédiction fatale est retirée avant l'écriture de la chronique. Vérifier
# qu'elle reste la cause de la mort et que la revanche ne la comptabilise pas deux fois.
static func death(path: String) -> bool:
	var f := Q.battle("confessor",16,2)
	var disk := Multi.Store.new(path)
	var book := disk.load_profile()
	assert(book.begin(f._start,f) and charge(f) >= 0)
	f.hp = 3
	assert(book.record(f) and disk.save(book))
	book = disk.load_profile()
	f = book.resume().combat
	assert(f.guilt_loss() == 3 and f.end_turn() and f.outcome == C.Outcome.DEFEAT)
	assert(f.deck.instances.size() == 10 and book.record(f) and not book.record(f))
	assert(book.history.back().death_cause == GUILT and book.profile.deaths == 1)
	assert(disk.save(book) and disk.load_profile().document() == book.document())
	var previous := book.document().duplicate(true)
	book.replay(f)
	assert(f.outcome == C.Outcome.ACTIVE and f.guilt_loss() == 0 and f.deck.instances.size() == 10)
	assert(charge(f) >= 0)
	f.hp = 3
	assert(f.end_turn() and f.outcome == C.Outcome.DEFEAT and not book.record(f))
	assert(book.document() == previous)
	return true

static func rejects(path: String) -> bool:
	for row in [["confessor","accusations",1],["blind_copyist","held",2],["name_devourer","theft_loss",25],
			["headless_saint","phase_start",1],["twins","pending",true]]:
		assert(Corruption.invalid(Q.battle(row[0]),"ai",row[1],row[2],path.path_join(row[0])))
	return true
