extends RefCounted

const F = preload("res://tests/unlock_combat.gd")
const C = F.C
const S = C.Statuses
const DUO = ["watcher","watcher"]

static func check() -> bool:
	for id in F.P.CLASSES:
		var key: String = F.Cases.rewards(id,10)[0].id
		var low := F.Cases.catalog(id,F.U.snapshot(F.Cases.profile(9),id))
		assert(not low.models.has(key))
		var f := F.battle(id,[key.get_slice(".",1)])
		var model := f.model_for(10)
		assert(model.id == key and model.rarity == "legendary" and model.class_id == id)
		assert(model.cost == 2 and "exhaust" in model.keywords)
		f.energy = 1
		var before := f.snapshot()
		assert(not F.preview(f,10).reason.is_empty() and not f.play(10) and f.snapshot() == before)
	assert(siege() and midnight() and share())
	return true

static func siege() -> bool:
	# Deux attaques de 6, puis le poison, puis la riposte de début de tour.
	for extra in [0,5,7]:
		var f := F.battle("warrior",["l05"],[],DUO)
		if extra == 7: S.apply(f.player_statuses,"poison",2,S.ENEMY)
		f.block = extra
		assert(F.preview(f,10).block == 12 and f.play(10))
		assert(f.block == extra+12 and f.energy == 1 and f.exhausted == [10])
		assert(f.end_turn() and f.advance_enemy() and f.advance_enemy())
		assert(f.block == extra and f.formation.pending.is_empty() and f.metrics.damage_dealt == 0)
		var copy := F.Saved.restored(f)
		for attempt in [f,copy]:
			assert(attempt.advance_enemy() and attempt.turn == 2 and attempt.block == 0)
			var damage := 0 if extra == 0 else 10
			assert(attempt.formation.units.all(func(u): return u.hp == 38-damage))
			assert(attempt.resolved_hits.size() == (0 if extra == 0 else 2))
			assert(attempt.effects.reactions.is_empty())
			attempt.block = 25
			assert(F.Enemy.step(attempt) and attempt.metrics.damage_dealt == damage*2)
		assert(f.snapshot() == copy.snapshot() and F.replay(f))
	return true

static func midnight() -> bool:
	for cards in [["l07"],["l07","r07"],["r07","l07"]]:
		var f := F.battle("mage",cards,[],DUO)
		var spell: int = 10+cards.find("l07")
		for i in cards.size(): assert(f.play(10+i))
		assert(f.casting.find(spell).remaining == 1 and f.metrics.damage_dealt == 0)
		assert(spell not in f.exhausted and f.energy == (1 if cards.size() == 1 else 0))
		assert(f.end_turn() and f.advance_enemy() and f.advance_enemy())
		var copy := F.Saved.restored(f)
		for attempt in [f,copy]:
			assert(attempt.advance_enemy() and attempt.casting.entries.is_empty())
			var waves := 2 if cards == ["l07","r07"] else 1
			assert(attempt.formation.units.all(func(u): return u.hp == 38-waves*12))
			assert(attempt.resolved_hits.size() == waves*2 and spell in attempt.exhausted)
			assert(attempt.resolved_hits.all(func(hit): return hit.amount == 12))
		assert(f.snapshot() == copy.snapshot() and F.replay(f))
	# L'autre sort attend encore un tour lors de la première résolution.
	var longer := F.battle("mage",["l07","r07"])
	assert(longer.play(11))
	longer.casting.distort()
	assert(longer.play(10))
	assert(F.Enemy.step(longer) and longer.enemy_hp == 14 and longer.casting.entries.size() == 1)
	return true

static func share() -> bool:
	for kills in 3:
		var f := F.battle("rogue",["l10"],[],DUO)
		for i in 2: f.formation.units[i].hp = 14 if i < kills else 15
		var summon := f.formation.spawn("helper","foe_1")
		summon.hp = 14
		var copy := F.Saved.restored(f)
		for attempt in [f,copy]:
			var plan := F.preview(attempt,10)
			assert(plan.damage == 14 and plan.payout == 10)
			assert(attempt.play(10) and attempt.energy == 1 and 10 in attempt.exhausted)
			assert(attempt.gold == 10*kills and attempt.metrics.kills == kills+1)
			assert((attempt.outcome == C.Outcome.VICTORY) == (kills == 2))
			assert(not attempt.play(10) and attempt.gold == 10*kills)
		assert(f.snapshot() == copy.snapshot() and F.replay(f))
	return true
