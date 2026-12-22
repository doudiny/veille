extends RefCounted

const Q = preload("res://tests/rogue_card_checks.gd")
const C = Q.C
const Index = preload("res://src/deck_index.gd")
const Save = preload("res://tests/mage_checks.gd")

static func check(path: String) -> bool:
	assert(purse() and bets(path) and debt(path) and insurance(path) and free_turn())
	return true

static func purse() -> bool:
	var f := Q.battle(["c03","c04","r09","c13"])
	for amount in [0,19,20,29,30,99,100,1000]:
		f.gold = amount
		var deck := Index.new(f.deck,f._start.hero,null,amount)
		var damage := 10+floori(amount/20.0)
		var armor := 4+floori(amount/30.0)
		assert(f.preview(10).damage == damage and deck.piles.deck[10].plan.damage == damage)
		assert(f.preview(11).block == armor and deck.piles.deck[11].plan.block == armor)
	f.gold = 100
	assert(f.play(12) and f.stats().strength == 9)
	assert(f.play(13) and f.gold == 90 and f.stats().strength == 8 and f.block == 8 and f.hand.size() == 3)
	f = Q.battle(["r10","r10","c13","c01","c02"])
	f.gold = 119
	assert(f.play(10) and f.rogue.interest == 5)
	f.energy = 3
	assert(not f.play(11) and not f.preview(11).reason.is_empty())
	f.enemy_hp = 14
	assert(f.play(12) and f.play(13) and f.play(14) and f.outcome == C.Outcome.VICTORY)
	assert(f.gold == 124 and f.bounty_gold == 10 and not f.play(14) and f.gold == 124)
	f = Q.battle(["r10"])
	f.gold = 100
	assert(f.play(10))
	f.sacrifice(999)
	assert(f.outcome == C.Outcome.DEFEAT and f.gold == 100)
	return true

static func bets(path: String) -> bool:
	for hp in [10,11]:
		var f := Q.battle(["c01","c05"])
		f.gold = 9
		f.enemy_hp = hp
		assert(f.play(10))
		var before := f.snapshot()
		assert(not f.play(11) and f.snapshot() == before and f.preview(11).reason != "")
		f.gold = 10
		assert(f.play(11) and f.gold == (35 if hp == 10 else 0))
		assert(f.bounty_gold == (10 if hp == 10 else 0))
	for hurt in [false,true]:
		var f := Q.battle(["r11","c06"])
		f.gold = 15
		assert(f.play(10) and f.play(11) and f.block == 12 and f.gold == 0 and f.stats().dexterity == 15)
		if hurt: f.sacrifice(1)
		f = Save.saved(f,path.path_join("refund_"+str(hurt)))
		assert(f.end_turn() and f.gold == (0 if hurt else 15) and f.stats().dexterity == 15)
		assert(f.end_turn() and f.gold == (0 if hurt else 15))
	var insured := Q.battle(["c06","c02"])
	insured.gold = 15
	insured.enemy_hp = 7
	assert(insured.play(10) and insured.play(11) and insured.gold == 15)
	for hp in [9,10]:
		var f := Q.battle(["r17"])
		f.enemy_hp = hp
		assert(f.play(10) and f.gold == (15 if hp == 10 else 0) and 10 in f.exhausted)
	var hire := Q.battle(["r14"],15,10,["watcher","watcher"])
	hire.gold = 30
	assert(hire.play(10) and hire.gold == 0 and 10 in hire.exhausted)
	for turn in 4:
		hire.block = 100
		assert(hire.end_turn() and Q.Multi.finish(hire))
		for unit in hire.formation.units: assert(unit.hp == 38-8*mini(turn+1,3))
	return true

static func debt(path: String) -> bool:
	for gold in [0,4,5,9]:
		var f := Q.battle(["r11","r19","c13"])
		f.gold = gold
		var hp := f.hp
		var loss := 2 if gold < 5 else 1
		assert(f.play(10) and f.play(11) and f.rogue.debt)
		var before := f.snapshot()
		assert(f.play(12) and f.choice.kind == "debt" and f.choice.gold_cost == gold and f.choice.sacrifice == loss)
		assert(not f.choose_rogue(0) and f.cancel_choice() and f.snapshot() == before)
		assert(f.play(12) and f.gold == gold and f.hp == hp and f.block == 0)
		f = Save.saved(f,path.path_join("debt_"+str(gold)))
		assert(f.choose_rogue(1) and not f.choose_rogue(1) and f.gold == 0 and f.hp == hp-loss)
		assert(f.stats().dexterity == 14+int(gold > 0) and f.block == 8 and not f.rogue.debt)
	var fatal := Q.battle(["r19","c05"])
	fatal.hp = 2
	assert(fatal.play(10) and fatal.play(11) and fatal.choice.sacrifice == 2)
	assert(fatal.choose_rogue(1) and fatal.outcome == C.Outcome.DEFEAT and fatal.enemy_hp == 38)
	var expired := Q.battle(["r19","c02","c05"])
	assert(expired.play(10) and expired.play(11) and not expired.play(12))
	return true

static func premium(plan: Dictionary, gold: int, loss: int, refund: int) -> bool:
	assert(plan.gold_cost == gold and plan.sacrifice == loss and plan.insurance == refund)
	var steps: Array = plan.steps.filter(func(op): return op.op == "insurance")
	assert(steps.size() == 1 and steps[0].amount == refund)
	return true

# Un sacrifice annule aussi la mise antérieure, même si l'armure couvre le coup suivant.
static func insurance(path: String) -> bool:
	for gold in [0,4,5,14]:
		for prior in [false,true]:
			for victory in [false,true]:
				var f := Q.battle(["c06","r19","c06","c02"])
				f.gold = gold + (15 if prior else 0)
				if prior:
					assert(premium(f.preview(10),15,0,15) and f.play(10) and f.rogue.insurance == 15)
				var loss := ceili((15-gold)/5.0)
				assert(f.play(11) and premium(f.preview(12),gold,loss,0))
				var before := f.snapshot()
				assert(f.play(12) and f.choice.kind == "debt" and not f.end_turn())
				assert(premium(f.rogue_preview(1),gold,loss,0))
				assert(f.cancel_choice() and f.snapshot() == before and f.play(12))
				f = Save.saved(f,path.path_join("premium_pending"))
				assert(f.gold == gold and f.hp == before.hp and f.rogue.insurance == (15 if prior else 0))
				assert(premium(f.rogue_preview(1),gold,loss,0) and f.choose_rogue(1))
				assert(f.hp == before.hp-loss and f.block == before.block+12 and f.energy == before.energy-1)
				assert(f.gold == 0 and f.rogue.insurance == 0 and not f.rogue.debt)
				f = Save.saved(f,path.path_join("premium_paid"))
				var paid := f.snapshot()
				assert(not f.choose_rogue(1) and not f.play(12) and f.snapshot() == paid)
				if victory:
					f.enemy_hp = 7
					assert(f.play(13) and f.outcome == C.Outcome.VICTORY)
				else:
					assert(f.end_turn() and f.turn == 2 and f.hp == paid.hp)
					assert(f.gold == 0 and f.end_turn())
				assert(f.gold == 0 and f.rogue.insurance == 0)
	var fatal := Q.battle(["r19","c06"])
	fatal.hp = 1
	fatal.gold = 14
	assert(fatal.play(10) and fatal.play(11) and premium(fatal.rogue_preview(1),14,1,0))
	fatal = Save.saved(fatal,path.path_join("premium_lethal"))
	assert(fatal.choose_rogue(1) and fatal.outcome == C.Outcome.DEFEAT and fatal.hp == 0)
	assert(fatal.gold == 0 and fatal.block == 0 and fatal.rogue.insurance == 0 and not fatal.choose_rogue(1))
	# Une mise gratuite ne crée pas de nouvelle créance et ne lèse pas la précédente.
	for victory in [false,true]:
		var f := Q.battle(["c06","l06","c06","c02"])
		f.energy = 4
		f.gold = 30
		assert(f.play(10) and f.play(11) and premium(f.preview(12),0,0,0))
		assert(f.play(12) and f.rogue.insurance == 15 and f.gold == 15 and f.block == 24)
		if victory:
			f.enemy_hp = 7
			assert(f.play(13) and f.outcome == C.Outcome.VICTORY)
		else:
			assert(f.end_turn() and f.gold == 30 and f.end_turn())
		assert(f.gold == 30 and f.rogue.insurance == 0)
	return true

static func free_turn() -> bool:
	var f := Q.battle(["r11","l06","c13","c06"])
	assert(f.play(10) and f.play(11) and 11 in f.exhausted)
	assert(f.play(12) and f.play(13) and f.block == 20 and f.stats().dexterity == 14)
	assert(f.end_turn() and f.gold == 0 and not f.rogue.free)
	for hp in [10,11]:
		f = Q.battle(["l06","c01","c05"])
		f.enemy_hp = hp
		assert(f.play(10) and f.play(11) and f.play(12))
		assert(f.gold == (25 if hp == 10 else 0) and f.bounty_gold == (10 if hp == 10 else 0))
	f = Q.battle(["l06","r14"])
	assert(f.play(10) and f.play(11) and f.end_turn() and f.gold == 0 and f.enemy_hp == 30)
	return true
