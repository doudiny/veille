extends RefCounted

const Start = preload("res://tests/rogue_checks.gd")
const C = Start.Combat
const S = C.Statuses
const Multi = preload("res://tests/multi_checks.gd")

# Conserver la graine du départ pour les reprises. DEX 14, FOR 8, CHA 12.
static func battle(keys: Array, n := 15, luck := 10, enemies := []) -> C:
	var run := Start.start(n)
	run.hero.stats.merge({"dexterity":14,"strength":8,"charisma":12,"luck":luck},true)
	if not enemies.is_empty(): run.formation = enemies
	var f := C.new(run,n)
	f.draw_pile.append_array(f.hand)
	f.hand.clear()
	for key in keys:
		f.hand.append(C.Instance.create(f.deck,"rogue."+key))
	return f

static func check() -> bool:
	assert(attacks() and contracts() and bodies() and dice())
	return true

static func attacks() -> bool:
	var f := battle(["c01","c02","c16"])
	assert(f.preview(11).damage == 7 and f.play(10) and f.enemy_statuses.contract.value == 2)
	assert(f.preview(11).damage == 14 and f.play(11) and f.enemy_hp == 24)
	assert(f.play(12) and f.enemy_hp == 18 and f.enemy_statuses.weakness.value == 1)
	f = battle(["c16","c18"])
	assert(f.play(10) and f.enemy_statuses.is_empty())
	assert(f.play(11) and f.enemy_statuses.weakness.value == 1 and f.enemy_statuses.vulnerable.value == 1)
	f = battle(["c18"])
	f._start.hero.stats.charisma = 11
	assert(f.play(10) and f.enemy_statuses.weakness.value == 1 and not f.enemy_statuses.has("vulnerable"))
	f = battle(["c15"])
	f.enemy_block = 8
	assert(f.play(10) and f.enemy_block == 0 and f.enemy_hp == 23)
	f = battle(["c14","c11","c14"],15,22)
	assert(f.play(10) and f.hand.size() == 2 and f.block == 7)
	assert(f.preview(11).critical.chance == 100 and f.play(11) and f.enemy_hp == 28 and f.hand.size() == 2)
	assert(f.play(12) and f.block == 14 and f.hand.size() == 2)
	f = battle(["r13","feint","r12","c11"],15,23)
	f.energy = 5
	assert(f.play(10) and f.play(11) and f.play(12))
	assert(f.resolved_hits.map(func(hit): return hit.amount) == [14,8,8])
	assert(f.block == 7 and f.play(13) and f.block == 7)
	f = battle(["r12"])
	assert(f.preview(10).critical.chance == 15)
	var clone := RandomNumberGenerator.new()
	clone.state = f._crit_rng.state
	var expected := []
	for i in 3: expected.append(8 if clone.randi_range(1,100) <= 15 else 4)
	assert(f.play(10) and f.resolved_hits.map(func(hit): return hit.amount) == expected)
	assert(f._crit_rng.state == clone.state)
	f = battle(["r20"])
	assert(f.play(10))
	f.hp = ceili(f.max_hp()*0.3)
	assert(f.stats().dexterity == 14 and f.stats().luck == 10)
	f.sacrifice(1)
	assert(f.stats().dexterity == 19 and f.stats().luck == 15)
	f.hp = f.max_hp()
	assert(f.stats().dexterity == 14 and f.stats().luck == 10)
	return true

static func contracts() -> bool:
	var f := battle(["l04","c01","c02"],15,10,["watcher","watcher"])
	f.formation.units[0].hp = 10
	assert(f.play(10) and f.play(11,"foe_1") and f.play(12,"foe_1"))
	assert(f.gold == 10 and f.block == 5 and f.hand.size() == 2 and f.energy == 2)
	assert(f.rogue.corpses == 1 and f.end_turn() and Multi.finish(f) and f.rogue.corpses == 1)
	f = battle(["r18","c01"])
	f.enemy_hp = 12
	assert(f.play(10) and f.play(11) and f.end_turn() and f.end_turn())
	assert(f.outcome == C.Outcome.VICTORY and f.gold == 0 and f.bounty_gold == 0)
	f = battle(["l05","l05"],15,10,["watcher","watcher"])
	assert(f.play(10) and not f.preview(11).reason.is_empty())
	assert(f.end_turn() and Multi.finish(f))
	var marked := f.formation.units.filter(func(u): return u.statuses.has("contract"))
	assert(marked.size() == 1)
	f.focus = marked[0]
	f._hit(S.ENEMY,99,S.CARD,S.PLAYER)
	assert(f.stats().dexterity == 15 and f.gold == 10 and f.rogue.corpses == 1)
	return true

static func bodies() -> bool:
	var f := battle(["c09"])
	assert(not f.show_fouille() and not f.fouille())
	f = battle(["c10","c17","r15","r16","l07"])
	for id in [11,12,13,14]: assert(not f.preview(id).reason.is_empty() and not f.play(id))
	assert(f.play(10) and f.choice.is_empty() and f.block == 6)
	var count: int = f.metrics.cards_played
	assert(f.show_fouille() and f.can_fouille() and f.fouille())
	assert(f.energy == 1 and f.rogue.corpses == 1 and f.rogue.searched and f.metrics.cards_played == count)
	assert(not f.can_fouille() and f.play(11) and f.rogue.corpses == 0 and f.energy == 2)
	assert(f.hand.size() == 4 and not f.fouille() and f.end_turn() and f.can_fouille())
	f = battle(["c09","c10","c10"])
	assert(f.play(10) and 10 in f.exhausted and f.rogue.corpses == 2 and not f.fouille())
	assert(f.play(11) and f.choice.options == [0,1] and f.choose_rogue(0))
	assert(f.block == 6 and f.rogue.corpses == 2 and f.play(12) and f.choose_rogue(1))
	assert(f.block == 20 and f.rogue.corpses == 1)
	f = battle(["c09","c09","r16"])
	assert(f.play(10) and f.play(11) and f.rogue.corpses == 4 and f.play(12))
	assert(f.choice.options == [1,2,3] and not f.choose_rogue(4) and f.choose_rogue(3))
	assert(f.block == 12 and f.hand.size() == 3 and f.rogue.corpses == 1)
	f = battle(["c09","feint","l07"],15,22,["watcher","watcher"])
	assert(f.play(10) and f.play(11) and f.play(12))
	assert(f.resolved_hits.map(func(hit): return hit.amount) == [24,18])
	assert(f.rogue.corpses == f.metrics.kills and 12 in f.exhausted)
	f = battle(["c01","c05"],15,10,["watcher"])
	var summoned := f.formation.spawn("helper","foe_1")
	summoned.hp = 5
	f.gold = 10
	assert(f.play(10,summoned.id) and f.play(11,summoned.id))
	assert(f.rogue.corpses == 0 and f.gold == 0 and f.bounty_gold == 0 and f.energy == 2)
	assert(not preload("res://tests/mage_checks.gd").fight(2).show_fouille())
	return true

static func dice() -> bool:
	for pair in [[5,45],[6,50],[11,50],[12,55],[16,60],[20,65],[24,70]]:
		var f := battle(["c07","c08","r04"],15,pair[0])
		var before := f.snapshot()
		var crit := f._crit_rng.state
		var draw := f._rng.state
		for i in 8:
			assert(f.preview(11).chance_d20 == pair[1] and f.preview(12).chance_d20 == pair[1])
		assert(f.snapshot() == before)
		var damage := f.preview(10)
		assert(f.play(10) and 38-f.enemy_hp in range(damage.damage_min,damage.damage_max+1))
		assert(f.play(11) and f.block in [5,13])
		var life := f.enemy_hp
		assert(f.play(12) and life-f.enemy_hp in [5,20])
		assert(f._crit_rng.state == crit and f._rng.state == draw)
	return true
