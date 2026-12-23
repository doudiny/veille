extends RefCounted

const Cases = preload("res://tests/unlock_cases.gd")
const C = Cases.C
const P = Cases.P
const U = Cases.U
const Saved = preload("res://tests/relic_combat_checks.gd")
const Enemy = preload("res://tests/bestiary_checks.gd")

# Duel contrôlé. Les autres tests couvrent les vrais départs avec peuples,
# passifs et carte reçue en 1c. Les exemplaires ajoutés commencent à 10.
static func battle(id: String, cards: Array, relics := [], foes := ["watcher"]) -> C:
	var options := P.Rules.generate(16)
	var hero: Dictionary = options.classes.filter(func(h): return h.id == id).front()
	var run := P.Rules.start(16,hero,options.artifacts[0])
	run.content = U.snapshot(Cases.profile(10),id)
	run.passive_id = ""
	run.relics = relics
	run.formation = foes
	run.gold = 0
	var deck := C.Instance.initial(C.Catalog.starting(id),hero.race_id)
	for suffix in cards: C.Instance.create(deck,id+"."+suffix)
	var f := C.new(run,16,deck)
	f.draw_pile.append_array(f.hand)
	f.hand.clear()
	for i in cards.size():
		f.draw_pile.erase(10+i)
		f.hand.append(10+i)
	return f

static func preview(f: C, card: int) -> Dictionary:
	var frozen := f.snapshot().duplicate(true)
	var counters := f.metrics.duplicate(true)
	var plan := f.preview(card)
	assert(plan == f.preview(card) and f.snapshot() == frozen and f.metrics == counters)
	return plan

static func replay(f: C) -> bool:
	var fresh := C.new(f._start,f._seed,f.deck)
	f.restart()
	return f.snapshot() == fresh.snapshot() and f.deck == fresh.deck and f.metrics == fresh.metrics
