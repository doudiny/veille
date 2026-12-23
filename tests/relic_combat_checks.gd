extends SceneTree

const Q = preload("res://tests/bestiary_checks.gd")
const C = Q.C
const Rules = preload("res://src/departure.gd")
const TIME = ["vespers_hourglass","belfry_pendulum"]

func _initialize() -> void:
	quit(0 if OS.is_debug_build() and check() else 1)

static func check() -> bool:
	assert(health() and attacks() and defenses() and turns() and treasure())
	print("OK / Reliques passives 3a.5a · PV d’entrée, dégâts, blocage, pioche, énergie, fortune, prévisions et reprise")
	return true

# Écarter les passifs de peuple pendant les tests unitaires. Les parcours
# dans special_reward_checks conservent les vrais profils et leurs passifs.
static func battle(owned: Array, kind := "combat", life := 60, enemies := ["watcher"], gold := 0) -> C:
	var options := Rules.generate(16)
	var run := Rules.start(16,options.classes[1],options.artifacts[0])
	run.passive_id = ""
	run.max_hp = 60
	run.hp = life
	run.room_kind = kind
	run.relics = owned
	run.gold = gold
	run.formation = enemies
	return C.new(run,16)

static func restored(f: C) -> C:
	var other := C.new(f._start,f._seed,f.deck)
	other.restore(f.snapshot(),f.metrics.duplicate(true))
	assert(other.snapshot() == f.snapshot())
	return other

static func health() -> bool:
	for pair in [["pilgrim_bread","hospice_chalice"],["hospice_chalice","pilgrim_bread"]]:
		for kind in ["elite","boss","combat","event"]:
			for life in [28,30,31,58,60]:
				var f := battle(pair,kind,life)
				var expected := mini(60,life + (3 if life <= 30 else 0) + (5 if kind in ["elite","boss"] else 0))
				assert(f.hp == expected and f.max_hp() == 60,str(pair,kind,life,f.hp))
				assert(restored(f).hp == expected)
				f.restart()
				assert(f.hp == expected)
	return true

static func given(f: C, cards: Array) -> void:
	f.draw_pile.append_array(f.hand)
	f.hand.clear()
	for id in cards: f.hand.append(C.Instance.create(f.deck,"mage."+id))
	f.energy = 8

static func attacks() -> bool:
	# Deux cibles à mi-vie et une invocation saine. Le Clou se déclenche
	# pour chacune des deux cibles initiales, le Croc une seule fois.
	var f := battle(["coffin_nail","hound_fang"],"combat",60,["watcher","watcher"])
	given(f,["c07","c04"])
	for unit in f.formation.units: unit.hp = 19
	assert(not f.formation.spawn("helper","foe_1").is_empty())
	var snap := f.snapshot().duplicate(true)
	for _i in 3:
		assert(f.preview(10,"foe_1").damage == 17)
		assert(f.preview(10,"foe_2").damage == 13)
		assert(f.preview(10,"foe_3").damage == 11)
	assert(f.snapshot() == snap and f.play(10))
	assert(f.resolved_hits.map(func(hit): return hit.amount) == [17,13,11])
	var copy := restored(f)
	assert(copy.preview(11,"foe_2").damage == 9)
	# Une triple frappe ne reçoit les deux bonus que sur son premier impact.
	f = battle(["coffin_nail","hound_fang"])
	given(f,["c04","c04"])
	f.enemy_hp = 19
	f.enemy_block = 15
	assert(f.preview(10).damage == 15 and f.play(10))
	assert(f.resolved_hits.map(func(hit): return hit.amount) == [9,3,3])
	assert(f.preview(11).damage == 9)
	assert(Q.step(f))
	given(f,["c04"])
	assert(f.preview(12).damage == 13 and f.play(12))
	# Sort différé. La cible n'est blessée qu'après le lancement.
	f = battle(["hound_fang","bedside_gargoyle"])
	given(f,["c08"])
	assert(f.play(10) and f.choose_card(1) and f.spell_preview(10).damage == 18)
	f.enemy_hp = 19
	assert(f.spell_preview(10).damage == 22)
	assert(f.end_turn() and f.block == 0 and f.advance_enemy())
	f.enemy_block = 22
	assert(Q.Multi.finish(f))
	assert(f.turn == 2 and f.enemy_hp == 19)
	assert(f.end_turn() and f.block == 5)
	return true

static func defenses() -> bool:
	var f := battle(["gate_buckle"])
	var normal := battle([])
	given(f,["c03","c03"])
	given(normal,["c03","c03"])
	var amount: int = normal.preview(10).block
	var snap := f.snapshot().duplicate(true)
	assert(f.preview(10).block == amount+3 and f.preview(11).block == amount+3 and f.snapshot() == snap)
	assert(f.play(10) and f.block == amount+3)
	var copy := restored(f)
	assert(copy.preview(11).block == amount and copy.play(11) and copy.block == 2*amount+3)
	f = battle(["bedside_gargoyle","gate_buckle"])
	assert(f.end_turn() and f.block == 8 and Q.Multi.finish(f))
	assert(f.hp == 60 and f.end_turn() and f.block == 5)
	return true

static func turns() -> bool:
	var pendulum := battle(["belfry_pendulum"])
	for i in 6:
		if i > 0: assert(Q.step(pendulum))
		assert(pendulum.turn == i+1 and pendulum.energy == [3,4,3,4,3,4][i])
		if i == 1: pendulum = restored(pendulum)
	# Deux techniques et le lancement d’une incantation valent trois
	# cartes. Au tour de sa résolution, l’incantation ne compte plus.
	var incantation := battle(["crossed_missal"])
	given(incantation,["c03","c03","c08"])
	assert(incantation.play(10) and incantation.play(11))
	assert(incantation.play(12) and incantation.choose_card(1))
	incantation = restored(incantation)
	assert(Q.step(incantation) and incantation.hand.size() == 5)
	assert(Q.step(incantation) and incantation.hand.size() == 6)
	for leftover in 4:
		var f := battle(TIME)
		assert(f.energy == 3)
		f.energy = leftover
		assert(Q.step(f) and f.energy == (4 if leftover == 0 else 5))
		f = restored(f)
		assert(Q.step(f) and f.energy == 4)
		f.energy = 0
		assert(Q.step(f) and f.energy == 4)
		f.restart()
		assert(f.turn == 1 and f.energy == 3)
	var all := battle(TIME+["crossed_missal","bedside_gargoyle"])
	all.energy = 1
	assert(all.end_turn() and all.block == 5)
	all = restored(all)
	assert(Q.Multi.finish(all))
	assert(all.turn == 2 and all.hp == 59 and all.hand.size() == 6 and all.energy == 5)
	for count in 4:
		var f := battle(["crossed_missal"])
		assert(f.hand.size() == 5)
		given(f,["c03","c03","c03"])
		for i in count: assert(f.play(10+i))
		assert(Q.step(f) and f.hand.size() == (6 if count <= 2 else 5))
	var marker := battle(["copyist_marker"])
	assert(marker.hand.size() == 5 and Q.step(marker) and marker.hand.size() == 5)
	assert(marker.draw_pile.is_empty() and Q.step(marker) and marker.hand.size() == 6)
	marker = restored(marker)
	assert(Q.step(marker) and marker.hand.size() == 5)
	return true

static func treasure() -> bool:
	var f := battle(["dead_kings_treasure"],"combat",60,["watcher"],299)
	var base: Dictionary = f._start.hero.stats.duplicate()
	for gold in [299,300,199,99,0,50100]:
		f.gold = gold
		var expected := base.duplicate()
		for key in ["dexterity","luck"]: expected[key] += floori(gold / 100.0)
		assert(f.stats() == expected and f._start.hero.stats == base)
		# Le portefeuille d’un Reliquaire est relu par Journey (voir fortune()).
		assert(battle(["dead_kings_treasure"],"combat",60,["watcher"],gold).stats() == expected)
	return true
