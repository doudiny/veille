extends RefCounted

const Cases = preload("res://tests/event_world_checks.gd")
const World = Cases.World
const M = World.M
const T = World.T
const J = World.J
const Q = World.Bestiary
const S = Q.S
const KEYS = ["great_ringer","faceless_abbot","candle_widow"]
const OBJECTS = ["rusty_clapper","wax_face","last_flame"]
const LINES = [J.Events.BELL,J.Events.ABBOT,J.Events.WIDOW]

static func check(path: String) -> bool:
	assert(M.VERSION == 6 and M.BOSSES == KEYS and World.graphs(6))
	assert(not M.supports({"version":6,"catalog":4}) and not M.supports({"version":5,"catalog":5}))
	# Un passage supplémentaire et une reprise ne doivent pas changer l’offre.
	for hero in 3: assert(World.payment(hero,path.path_join("or"+str(hero)),6))
	for key in KEYS:
		var n := seed_for(key)
		print("Finale ",key," · graine ",n)
		assert(historical(n,path.path_join(key+"_v5")))
		assert(adventure(n,key,path.path_join(key)))
		assert(recognition(n,key,path.path_join(key+"_objet")))
	return true

static func seed_for(key: String) -> int:
	for n in range(1,1001):
		if M.final_boss(n) == key: return n
	assert(false,key)
	return -1

# Un axe continu réel du sanctuaire jusqu’à l’étape 14. Aucun changement
# de groupe. Seuls les combats intermédiaires sont abrégés.
static func summit(n: int, version := 6, recognize := false) -> J:
	var j := T.start(n,2,version)
	var key: String = j.state.world.boss
	var lane := 0
	if key != "great_ringer" and version == 6:
		var scene := "confessional" if key == "faceless_abbot" else "votive"
		lane = j.state.world.rooms[Cases.room_id(j.state.world,scene)].lane
	for rank in range(1,15):
		var id := M.Routes.key(rank,lane)
		var kind: String = j.state.world.rooms[id].get("scene","")
		if recognize and key == "great_ringer" and id == M.WELL:
			assert(j.travel(id) and j.choose(0))
		elif recognize and key == "faceless_abbot" and kind == "confessional":
			assert(j.travel(id) and Cases.pick(j,"listen") and World.clear_fight(j) and j.reward(""))
		elif recognize and key == "candle_widow" and kind == "votive":
			assert(j.travel(id) and Cases.pick(j,"offer"))
		else:
			assert(Cases.advance(j,id),str(n," ",id))
	assert(j.state.path.size() == 15 and j.exits() == [M.END] and T.projection(j))
	return j

static func historical(n: int, path: String) -> bool:
	var j := summit(n,5)
	j = T.reload_run(j,path)
	assert(j.state.world.boss == World.BOSS and j.travel(M.END) and j.visit.encounter == World.BOSS)
	assert(Q.step(j.fight) and j.record())
	j = T.reload_run(j,path)
	assert(j.fight.focus.ai.intent == "clapper" and World.clear_fight(j) and j.state.mode == "complete")
	assert(not j.book.history.back().get("fragments",{}).has(M.END) and not j.visit.has("loot"))
	return true

static func adventure(n: int, key: String, path: String) -> bool:
	var j := summit(n)
	assert(j.state.world.boss == key and j.book.history.back().adventure_version == 6)
	var changed := j.state.duplicate(true)
	changed.world.boss = KEYS[(KEYS.find(key)+1)%KEYS.size()]
	changed.world.rooms[M.END].base = changed.world.boss
	assert(not J.valid(changed,j.book.history.back(),j.book.active))
	j = T.reload_run(j,path)
	assert(j.travel(M.END) and j.visit.encounter == key and not j.travel(M.END))
	assert(j.fight.formation.initial == [key] and j.fight.enemy_hp == M.E.models[key].max_hp)
	assert(j.visit.get("result_text","") not in LINES and not j.state.fragments.has(M.END))
	assert(j.fight.end_turn() and j.record())
	var copy := T.reload_run(j,path)
	# La séquence des intentions reste la même après une fermeture au milieu du tour.
	for i in 2:
		assert(Q.Multi.finish(copy.fight) and Q.Multi.finish(j.fight))
		assert(j.fight.snapshot() == copy.fight.snapshot() and j.fight.metrics == copy.fight.metrics)
		if i == 0: assert(j.fight.end_turn() and copy.fight.end_turn())
	assert(j.record())
	j = T.reload_run(j,path)
	var gold: int = j.state.gold
	var extra: Array = j.state.relics.duplicate()
	var bodies := []
	j.fight.formation.bodies_released.connect(func(actor,count): bodies.append([actor,count]))
	j.fight.focus = j.fight.formation.units.front()
	j.fight._hit(S.ENEMY,999,S.CARD,S.PLAYER)
	assert(bodies == [["foe_1",1]] and j.record() and j.state.mode == "complete")
	var entry: Dictionary = j.book.history.back()
	assert(entry.result == "world_test" and entry.fragments == {M.END:key} and j.book.active.is_empty())
	assert(j.state.fragments == entry.fragments and j.state.gold == gold and j.state.relics == extra)
	assert(not j.visit.has("loot") and not j.visit.has("offers") and not j.reward(""))
	assert(j.book.profile.victories == 0 and j.book.profile.unlocks.is_empty())
	var disk := T.Store.new(path)
	var frozen: Dictionary = j.book.document().duplicate(true)
	assert(not j.record() and disk.save(j.book) and disk.load_profile().document() == frozen)
	return true

static func recognition(n: int, key: String, path: String) -> bool:
	var j := summit(n,6,true)
	var index := KEYS.find(key)
	assert(OBJECTS[index] in j.state.facts and j.travel(M.END))
	assert(j.visit.result_text == LINES[index])
	j = T.reload_run(j,path)
	assert(j.visit.result_text == LINES[index] and j.visit.encounter == key)
	if key == "candle_widow":
		# L’offrande modifie le portefeuille. La réplique ne modifie ni les
		# intentions ni l’état du combat du Guerrier, qui ne dépense pas d’or.
		var without := summit(n)
		assert(without.travel(M.END) and "last_flame" not in without.state.facts)
		assert(j.fight.snapshot() == without.fight.snapshot())
		assert(Q.step(j.fight) and Q.step(without.fight) and j.fight.snapshot() == without.fight.snapshot())
	j.fight._hit(S.PLAYER,999,S.ATTACK,S.ENEMY)
	assert(j.record() and j.state.mode == "death" and not j.record())
	assert(not j.book.history.back().fragments.has(M.END) and j.book.profile.deaths == 1)
	var disk := T.Store.new(path)
	return disk.save(j.book) and disk.load_profile().document() == j.book.document()
