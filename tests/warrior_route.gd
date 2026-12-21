extends SceneTree
const T = preload("res://tests/map_checks.gd")
const R = T.J.Rewards

func _initialize() -> void:
	if not OS.is_debug_build():
		quit(1)
		return
	create_timer(5).timeout.connect(func(): quit(1))
	verify()

func verify() -> void:
	for n in [1,2,3,4,5,6,7,8,9,10,11,60,65,84]:
		var j := T.start(n,2,2)
		var loot := R.new(T.C.Catalog.current(),"warrior").generate(n,1,"1c","ordinary",j.run.hero.stats.luck,["bell_ringer"])
		assert(j.travel("1c") and T.finish_room(j))
		assert(j.visit.loot.slots == loot.slots)
		print(n," 1c ",j.visit.offers)
		if n == 2: assert(route(n))
	quit()

static func route(n: int) -> bool:
	var j := T.start(n,2,2)
	var path := "user://tests/warrior_route_%d" % OS.get_process_id()
	var taken := {}
	var played := {}
	var log := {}
	for depth in range(1,16):
		var dest: String = "1c" if depth == 1 else j.exits().front()
		assert(j.travel(dest))
		if j.state.mode == "scene":
			assert(j.choose(0))
			continue
		var f := j.fight
		for i in 200:
			if j.state.mode != "combat": break
			var hand := f.hand.duplicate()
			assert(T.turn(f) and j.record())
			if f.formation.phase: continue
			for card in hand:
				var model := f.model_for(card)
				if card not in f.hand and model.has("rarity"):
					played[model.rarity] = model.id
		if j.state.mode == "death": return false
		if j.state.mode == "reward":
			j = T.reload_run(j,path)
			var best: Dictionary = j.visit.loot.slots.front()
			for slot in j.visit.loot.slots:
				if slot.rank+3*int(not taken.has(slot.rank)) > best.rank+3*int(not taken.has(best.rank)):
					best = slot
			taken[best.rank] = true
			log[dest] = best.id
			assert(j.reward(best.id))
			j = T.reload_run(j,path)
	if j.state.mode != "complete" or played.size()!=3: return false
	print("OK / Guerrier ",n," ",j.state.path," ",log," joué ",played," ",j.state.hp," PV ",j.state.gold," PO")
	return true
