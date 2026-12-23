extends RefCounted

const Mage = preload("res://tests/mage_checks.gd")
const General = preload("res://tests/mage_general_checks.gd")
const C = Mage.Combat
const Rules = Mage.Rules

static func sequence(f: C, cursor: int) -> Array:
	var events: Array = f.card_motion.since(cursor)
	assert(events == f.card_motion.since(cursor))
	var previous := cursor
	for step in events:
		assert(step.serial > previous)
		previous = step.serial
	assert(previous == f.card_motion.serial or events.is_empty())
	return events.map(func(e): return [e.kind,e.card])

static func cards(f: C, cursor: int, kind: String) -> Array:
	var events: Array = f.card_motion.since(cursor)
	return events.filter(func(e): return e.kind == kind).map(func(e): return e.card)

static func check() -> bool:
	assert(openings() and shuffle() and advance() and recovery())
	return true

# Une ouverture et une revanche par couple classe/graine. Chaque position
# doit viser le bon exemplaire, même si un modèle est répété dans la main.
static func openings() -> bool:
	for n in range(1,33):
		var options := Rules.generate(n)
		for hero in options.classes:
			var f := C.new(Rules.start(n,hero,options.artifacts[1]),n)
			var dealt := f.hand.duplicate()
			var before := f.snapshot().duplicate(true)
			assert(cards(f,0,"draw") == dealt)
			var cursor: int = f.card_motion.serial
			for id in dealt: f.preview(id)
			assert(not f.play(-1) and f.card_motion.since(cursor).is_empty() and f.snapshot() == before)
			assert(f.end_turn() and cards(f,cursor,"discard") == dealt)
			assert(cards(f,cursor,"draw") == f.hand)
			f.restart()
			assert(f.snapshot() == before and f.hand == dealt)
			assert(cards(f,0,"draw").slice(-dealt.size()) == dealt)
	return true

static func shuffle() -> bool:
	var f := Mage.fight(16)
	var dealt := f.hand.duplicate()
	var remaining := f.draw_pile.duplicate()
	remaining.reverse()
	var cursor: int = f.card_motion.serial
	assert(f.end_turn() and f.hand.slice(0,2) == remaining)
	var events: Array = f.card_motion.since(cursor)
	assert(cards(f,cursor,"discard") == dealt and cards(f,cursor,"draw") == f.hand)
	assert(events.size() == dealt.size()+1+f.hand.size())
	var mix: Dictionary = events[dealt.size()+remaining.size()]
	assert(mix.kind == "shuffle" and mix.card == -1)
	var shuffled: Array = mix.cards.duplicate()
	shuffled.sort()
	dealt.sort()
	assert(shuffled == dealt and f.discard.is_empty())
	for id in f.hand.slice(2):
		assert(id in dealt and id not in f.draw_pile)
	return true

static func advance() -> bool:
	var f := Mage.fight(19)
	var cursor: int = f.card_motion.serial
	assert(f.play(7) and 7 not in f.discard)
	assert(sequence(f,cursor) == [["cast",7]])
	cursor = f.card_motion.serial
	assert(f.play(8) and f.cancel_choice() and f.play(8))
	assert(f.card_motion.since(cursor).is_empty() and f.choose_card(7))
	assert(sequence(f,cursor) == [["discard",8],["tick",7],["resolve",7],["discard",7]])
	assert(f.casting.entries.is_empty() and f.discard == [8,7])
	return true

static func recovery() -> bool:
	# L’exemplaire normal joué, repris puis rejoué gratuitement s’épuise.
	var f := General.battle(["projectile","r12"])
	var cursor: int = f.card_motion.serial
	assert(f.play(10) and f.play(11) and f.choose_card(10) and f.play(10))
	assert(sequence(f,cursor) == [["discard",10],["draw",10],["exhaust",11],["exhaust",10]])
	assert(f.card_motion.since(cursor)[1].source == "discard")
	assert(f.discard.is_empty() and f.exhausted == [11,10] and f.energy == 1)
	return true
