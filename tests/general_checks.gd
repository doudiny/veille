extends RefCounted

const T = preload("res://tests/map_checks.gd")
const Multi = preload("res://tests/multi_checks.gd")
const C = T.C
const S = C.Statuses
const R = T.J.Rewards

static func battle(ids: Array, enemies := ["watcher"], passive := "") -> C:
	var run := preload("res://tests/warrior_checks.gd").run(2)
	run.formation = enemies
	run.passive_id = passive
	run.hero.stats.charisma = 10
	run.hero.stats.strength = 13
	var f := C.new(run,2)
	f.draw_pile.append_array(f.hand)
	f.hand.clear()
	for id in ids: f.hand.append(C.Instance.create(f.deck,"warrior."+id))
	return f

static func check(path: String) -> bool:
	assert(offense() and costs(path) and responses(path) and passives())
	assert(rewards(path))
	assert(preload("res://tests/warrior_route.gd").route(2))
	print("OK / 24 modèles, cinq passifs, sacrifices, séries, ripostes, reprise et anciennes offres")
	return true

static func offense() -> bool:
	var f := battle(["r01","c01"])
	f.block = 16
	assert(f.play(10) and f.block==28 and f.preview(11).damage==28)
	assert(f.play(11) and f.block==28 and f.enemy_hp==10)
	f = battle(["r01","c01","c02"])
	assert(f.preview(10).block==0 and f.preview(11).damage==0)
	assert(f.play(12) and f.block==12 and f.hand.size()==3)
	f = battle(["c08","r03","c06","c06","r03"],["watcher","watcher","watcher"])
	assert(f.preview(12).damage==3 and f.preview(11).damage==5)
	assert(f.play(10) and f.formation.units.all(func(u): return u.hp==28))
	assert(f.effects.attacks==1 and f.preview(11).damage==9 and f.preview(12).damage==6)
	assert(f.play(11,"foe_1") and f.play(12,"foe_2") and f.play(13,"foe_2"))
	assert(f.effects.attacks==4 and f.preview(14).damage==17)
	f = battle(["c05","c05","r08"])
	assert(f.play(10) and f.hand.size()==2 and f.preview(12).draw==2)
	assert(f.play(11) and f.hand.size()==2 and f.preview(12).draw==3)
	assert(f.play(12) and f.hand.size()==4 and f.exhausted==[12])
	f = battle(["c07","r04"])
	assert(f.preview(10).damage==16 and f.preview(11).damage==29)
	f.modifiers.add("strength",2,"next","Essai")
	assert(f.preview(10).damage==18 and f.play(10) and f.enemy_hp==20)
	f = battle(["r04"])
	assert(f.play(10) and f.energy==0 and f.enemy_hp==9)
	f = battle(["r04"],["helper","watcher"])
	assert(f.play(10,"foe_1") and f.energy==1 and f.metrics.kills==1)
	f = battle(["c11","r06","c12"],["watcher","watcher"])
	assert(not f.preview(12).has("draw") and f.preview(11,"foe_2").damage==10)
	assert(f.play(10,"foe_1") and f.enemy_hp==33 and f.enemy_statuses.vulnerable.value==1)
	S.apply(f.formation.units[1].statuses,"weakness",1,S.PLAYER)
	assert(f.preview(11,"foe_2").damage==20 and f.preview(11,"foe_1").damage==15)
	assert(f.play(11,"foe_2") and f.enemy_hp==18 and f.play(12) and f.hand.size()==1 and f.block==7)
	f = battle(["l03","c08","c06","c06","c06"],["watcher","watcher"])
	assert(f.play(10) and f.hand.size()==5)
	var before := f.snapshot()
	assert(f.preview(11).damage==15 and not f.play(12,"missing") and before==f.snapshot())
	assert(f.play(11) and f.formation.units.all(func(u): return u.hp==23))
	assert(f.play(12,"foe_1") and f.play(13,"foe_2") and f.preview(14).damage==6)
	assert(f.formation.units.all(func(u): return u.hp==12))
	f = battle(["l04"],["watcher","watcher"])
	assert(f.play(10) and f.formation.units.all(func(u): return u.hp==23 and u.statuses.weakness.value==1))
	return true

static func costs(path: String) -> bool:
	var f := battle(["c03","c04","r02","c03"])
	f.block = 9
	f.modifiers.add("vitality",5,"turn","Réserve")
	S.apply(f.player_statuses,"resistance",1,S.PLAYER)
	var life := f.hp
	assert(f.play(10) and f.energy==4 and f.exhausted==[10] and 13 in f.hand)
	f = Multi.save(f,path.path_join("energy"))
	assert(f.play(11) and f.hp==life-5 and f.block==9 and f.modifiers.temporary_hp()==10)
	assert(f.enemy_hp==24 and f.effects.sacrificed==5 and f.preview(12).damage==23)
	assert(f.play(13) and f.preview(12).damage==23 and f.play(12) and f.enemy_hp==1)
	assert(f.end_turn() and Multi.finish(f) and f.effects.attacks==0 and f.effects.sacrificed==0)
	f = battle(["l03","c06","c06"])
	assert(f.play(10) and f.play(11))
	f = Multi.save(f,path.path_join("boost"))
	assert(f.preview(12).damage==11 and f.effects.boosts.front().charges==2)
	f = battle(["c03"])
	f.hp = 3
	f.block = 99
	f.modifiers.add("vitality",5,"combat","Réserve")
	assert(f.play(10) and f.outcome==C.Outcome.DEFEAT and f.energy==3 and f.exhausted==[10])
	f = battle(["l02"],["watcher","watcher"])
	life = f.hp
	assert(f.play(10) and f.hp==life-5 and f.exhausted==[10] and f.formation.units.all(func(u):return u.hp==13))
	f = battle(["l02"],["helper"])
	f.hp = 4
	assert(f.play(10) and f.hp==0 and f.enemy_hp==15 and f.metrics.damage_dealt==0)
	return true

static func responses(path: String) -> bool:
	C.Formation.MODELS["burst_test"] = {"max_hp":30,"attacks":[{"damage":3,"hits":3}]}
	var f := battle(["c09"],["burst_test"])
	var life := f.hp
	assert(f.play(10) and f.end_turn() and f.advance_enemy())
	assert(f.hp==life-4 and f.enemy_hp==25 and f.resolved_hits.size()==1 and f.effects.attacks==0)
	f = battle(["r05"],["watcher","burst_test"])
	assert(f.play(10) and f.end_turn() and Multi.finish(f))
	assert(f.metrics.damage_dealt==14 and f.metrics.damage_taken==7)
	C.Formation.MODELS.erase("burst_test")
	f = battle(["l01"],["watcher","guard"])
	f.formation.units[1].action = 1
	assert(f.play(10) and f.end_turn() and f.advance_enemy() and f.enemy_hp==32)
	var copy := Multi.save(f,path.path_join("bell"))
	for fight in [copy,f]:
		assert(fight.advance_enemy() and fight.enemy_hp==5 and fight.metrics.damage_taken==3)
		assert(fight.advance_enemy() and fight.effects.reactions.is_empty())
	assert(copy.snapshot()==f.snapshot() and copy.metrics==f.metrics)
	f = battle(["c10","c09"],["guard","helper","watcher"])
	S.apply(f.formation.units[1].statuses,"poison",1,S.PLAYER)
	assert(f.play(10) and f.play(11) and f.end_turn() and Multi.finish(f))
	assert(f.metrics.damage_dealt==6 and f.metrics.damage_taken==4)
	f = battle(["c10"],["helper"])
	f.modifiers.add("vitality",2,"turn","Essai")
	assert(f.play(10) and f.end_turn() and Multi.finish(f) and f.metrics.damage_dealt==0)
	f = battle(["c09","c10"])
	assert(f.play(10) and f.play(11) and f.end_turn() and f.advance_enemy())
	assert(f.resolved_hits.map(func(h):return h.amount)==[5,8] and f.metrics.damage_taken==1)
	f = battle(["c10"])
	f.hp = 1
	assert(f.play(10) and f.end_turn() and f.advance_enemy() and f.metrics.damage_dealt==0)
	f = battle(["r07","r07","c09"],["helper","helper","helper"])
	f.block = 15
	assert(f.play(10) and f.play(11) and f.play(12) and f.player_statuses.resistance.value==1)
	assert(f.end_turn() and f.advance_enemy() and f.effects.extra_draw==4)
	copy = Multi.save(f,path.path_join("draw"))
	assert(Multi.finish(f) and Multi.finish(copy) and f.hand.size()==9 and copy.snapshot()==f.snapshot())
	f = battle(["r07"])
	f.modifiers.add("vitality",5,"turn","Essai")
	assert(f.play(10) and f.end_turn() and Multi.finish(f) and f.hand.size()==5)
	f = battle(["c09"],["helper"])
	f.enemy_hp = 5
	f.formation.spawn("helper","foe_1")
	assert(f.play(10))
	var before := f.snapshot()
	var plans := f.formation.intentions({},5,0,f.effects.turn_state(),f.hp)
	assert(plans.foe_1.removed and plans.foe_2.cancelled and before==f.snapshot())
	assert(f.end_turn() and f.advance_enemy() and f.outcome==C.Outcome.VICTORY and f.metrics.kills==1)
	return true

static func passives() -> bool:
	var f := battle(["l04"],["watcher","watcher"],"warrior.goblin")
	assert(f.play(10) and f.formation.units.all(func(u): return u.hp==20))
	f = battle(["c06","c06"],["watcher"],"warrior.orc")
	assert(f.play(10) and f.preview(11).damage==8)
	f = battle(["c09"],["helper"],"warrior.dwarf")
	assert(f.play(10) and f.end_turn() and Multi.finish(f) and f.block==2)
	f = battle(["c09"],["helper"],"warrior.elf")
	assert(f.play(10) and f.end_turn() and Multi.finish(f) and f.hand.size()==6)
	f = battle(["c07","c07"],["watcher"],"warrior.human")
	assert(f.preview(10).cost==1 and f.play(10) and f.preview(11).cost==2)
	return true

static func rewards(path: String) -> bool:
	var service := R.new(C.Catalog.current(),"warrior")
	for a in 3:
		for b in 3:
			for c in 3:
				var slots := service.choose("test/",[a,b,c])
				assert(slots.map(func(slot): return slot.rank)==[a,b,c])
				assert(slots[0].id!=slots[1].id and slots[1].id!=slots[2].id and slots[0].id!=slots[2].id)
	for hero in 3:
		var run := T.start(2,hero,2)
		assert(run.travel("1c") and T.finish_room(run))
		assert(run.visit.encounter=="dernier_office" and run.fight.formation.initial==["bell_ringer"])
		assert(run.visit.loot.gold==14 and not run.visit.loot.fragment)
		var group := R.new(run.fight.catalog,run.run.hero.id).generate(219,1,"1c","ordinary",hero*10,["helper","watcher","guard"])
		assert(group.source==service.generate(219,1,"1c","ordinary",10,["helper","watcher","guard"]).source)
	var j := T.start(2,2,2)
	assert(j.travel("1c") and T.finish_room(j))
	j.state.gold -= 2
	j.sync_wallet()
	var loot: Dictionary = j.visit.loot
	loot.version = 1
	loot.gold = 12
	loot.provisional = true
	j.visit.offers = ["warrior.taunt","warrior.guard","warrior.heavy"]
	for i in 3:
		loot.slots[i].id = j.visit.offers[i]
		loot.slots[i].rank = 0
	var frozen: Dictionary = j.visit.duplicate(true)
	j = T.reload_run(j,path.path_join("old"))
	assert(j.visit==frozen and j.reward("warrior.guard") and j.state.gold==12)
	return true
