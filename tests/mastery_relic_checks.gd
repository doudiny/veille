extends RefCounted

const F = preload("res://tests/unlock_combat.gd")
const C = F.C
const Cast = preload("res://src/incantations.gd")
const DUO = ["watcher","watcher"]
const GRAVES = ["gold_tooth","gravedigger_shovel","mortician_needle"]

static func check() -> bool:
	assert(gauntlet() and spur() and queue() and shovel() and consume())
	return true

static func gauntlet() -> bool:
	var f := F.battle("warrior",["c06","c06","c06"],["watch_gauntlet"])
	assert(F.preview(f,10).block == 0 and f.play(10) and f.block == 0)
	f = F.Saved.restored(f)
	assert(F.preview(f,11).block == 4 and f.play(11) and f.block == 4)
	f = F.Saved.restored(f)
	assert(F.preview(f,12).block == 0 and f.play(12) and f.block == 4)
	var state := f.snapshot()
	assert(C.RelicState.valid(state,f.relics))
	state.relic_state.watch_gauntlet = false
	assert(not C.RelicState.valid(state,f.relics) and F.replay(f))
	# Deux attaques réparties sur deux tours ne suffisent pas.
	f = F.battle("warrior",["c06","c06"],["watch_gauntlet"])
	assert(f.play(10) and F.Enemy.step(f))
	var next := C.Instance.create(f.deck,"warrior.c06")
	f.hand.append(next)
	return f.play(next) and f.block == 0

static func spur() -> bool:
	# Le deuxième adversaire ne reçoit rien. Lire l’intention plusieurs fois
	# n’utilise pas la riposte et une absorption partielle la laisse disponible.
	var f := F.battle("warrior",[],["rampart_spur"],DUO)
	f.block = 12
	var fixed := f.snapshot()
	assert(f.intentions(true) == f.intentions(true) and f.snapshot() == fixed)
	assert(f.end_turn() and f.advance_enemy() and f.formation.units[0].hp == 28)
	f = F.Saved.restored(f)
	assert(f.advance_enemy() and f.formation.units[1].hp == 38 and f.block == 0)
	assert(C.RelicState.valid(f.snapshot(),f.relics) and F.replay(f))
	f = F.battle("warrior",[],["rampart_spur"])
	f.block = 5
	assert(F.Enemy.step(f) and f.enemy_hp == 38)
	f.block = 10
	assert(F.Enemy.step(f) and f.enemy_hp == 28)
	# Une rafale de trois coups doit être entièrement bloquée.
	for armor in [11,12]:
		f = F.battle("warrior",[],["rampart_spur"],["guard"])
		assert(F.Enemy.step(f))
		f.block = armor
		assert(F.Enemy.step(f))
		assert(f.formation.units[0].hp == (4 if armor == 12 else 14))
	return true

static func queue() -> bool:
	for slots in [3,4]:
		var owned := ["vigil_inkwell"]
		if slots == 4: owned.append("fourth_seal")
		var f := F.battle("mage",["r07","r07","r07","r07","r07"],owned)
		f.energy = 5
		assert(f.casting.capacity == slots)
		for i in slots:
			assert(F.preview(f,10+i).block == (4 if i == 0 else 0))
			assert(f.play(10+i) and f.block == 4 and f.casting.entries.size() == i+1)
			f = F.Saved.restored(f)
		assert(f.casting.capacity == slots and f.casting.full())
		var state := f.snapshot()
		assert(f.preview(10+slots).reason == "File complète" and not f.play(10+slots) and f.snapshot() == state)
		assert(Cast.valid(state,f.deck,f.catalog) and C.RelicState.valid(state,owned))
		if slots == 4:
			state.relics.erase("fourth_seal")
			assert(not Cast.valid(state,f.deck,f.catalog))
		state.relic_state.vigil_inkwell = false
		assert(not C.RelicState.valid(state,owned))
		assert(F.Enemy.step(f) and f.casting.entries.is_empty() and f.block == 0)
		assert(F.replay(f) and f.casting.capacity == slots)
	return true

static func shovel() -> bool:
	for free in [false,true]:
		var f := F.battle("rogue",["c17"],["gravedigger_shovel"] if free else [])
		f.energy = 0
		assert(f.dig_cost() == (0 if free else 1) and f.can_fouille() == free)
		if not free:
			assert(not f.fouille())
			f.energy = 1
		assert(f.fouille() and f.energy == 0 and f.rogue.corpses == 1)
		f = F.Saved.restored(f)
		assert(f.play(10) and f.rogue.corpses == 0 and not f.fouille())
		assert(F.Enemy.step(f) and f.fouille() and f.rogue.corpses == 1)
		assert(F.Enemy.step(f) and not f.fouille())
	return true

static func consume() -> bool:
	var f := F.battle("rogue",["c10","r16","c17"],GRAVES)
	var dex: int = f.stats().dexterity
	f.rogue.corpses = 4
	assert(f.play(10) and f.choose_rogue(0))
	assert(f.gold == 0 and f.stats().dexterity == dex and f.rogue.corpses == 4)
	assert(f.play(11) and f.choice.kind == "corpses")
	var pending := f.snapshot()
	assert(f.rogue_preview(3).block == 12 and not f.choose_rogue(4) and f.snapshot() == pending)
	f = F.Saved.restored(f)
	assert(f.choose_rogue(3) and f.rogue.corpses == 1)
	assert(f.gold == 10 and f.stats().dexterity == dex+1)
	var state := f.snapshot()
	assert(C.RelicState.valid(state,GRAVES))
	state.relic_state.needle_dex += 1
	assert(not C.RelicState.valid(state,GRAVES))
	f = F.Saved.restored(f)
	assert(f.play(12) and f.gold == 10 and f.stats().dexterity == dex+1)
	assert(F.Enemy.step(f) and f.fouille())
	var next := C.Instance.create(f.deck,"rogue.c17")
	f.hand.append(next)
	f = F.Saved.restored(f)
	assert(f.play(next) and f.gold == 10 and f.stats().dexterity == dex+2)
	assert(C.RelicState.valid(f.snapshot(),GRAVES))
	return F.replay(f) and f.gold == 0 and f.stats().dexterity == dex
