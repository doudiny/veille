extends RefCounted

const World = preload("res://tests/abbey_world_checks.gd")
const CombatTests = preload("res://tests/event_combat_checks.gd")
const T = World.T
const M = T.M
const J = T.J
const S = T.C.Statuses
const Story = preload("res://src/event_journey.gd")

static func check(directory: String) -> bool:
	assert(World.graphs(5))
	assert(not M.supports({"version":5,"catalog":3}) and not M.supports({"version":4,"catalog":4}))
	assert(well(directory) and confession(directory) and offerings(directory) and snuff(directory))
	return true

static func index(j: J, action: String) -> int:
	for i in j.visit.options.size():
		if j.visit.options[i].get("action") == action: return i
	return -1

static func pick(j: J, action: String) -> bool:
	var i := index(j,action)
	return i >= 0 and j.choose(i)

static func room_id(world: Dictionary, scene: String) -> String:
	var locations := []
	for id in world.rooms:
		if world.rooms[id].get("scene") == scene: locations.append(id)
	assert(locations.size() == 1)
	return locations[0]

# Rejoindre une salle par une des quatre voies continues, sans modifier le graphe
# ni les dés. Abréger les combats intermédiaires comme en v3 et v4.
static func advance(j: J, id: String, cursed := false) -> bool:
	if not j.travel(id): return false
	match j.state.mode:
		"combat":
			if not World.clear_fight(j): return false
			if j.state.mode == "reward" and not j.reward(""): return false
		"scene":
			if j.room.get("scene") in ["confessional","votive"]:
				if not pick(j,"leave"): return false
			elif not j.choose(2 if (id == M.WELL or (cursed and j.room.get("scene") == "stone")) else 0):
				return false
		_: return false
	return j.state.mode == "map"

static func prepare(target: String, n: int, hero: int, artifact := 1, cursed := false, enter := true) -> J:
	var options := T.Rules.generate(n)
	var j := J.new(T.Store.Chronicle.new())
	assert(j.start(T.Rules.start(n,options.classes[hero],options.artifacts[artifact]),5))
	var id := room_id(j.state.world,target)
	var r: Dictionary = j.state.world.rooms[id]
	assert(j.state.world.version == 5 and r.depth == (10 if target == "confessional" else 14))
	for depth in range(1,r.depth): assert(advance(j,M.Routes.key(depth,r.lane),cursed))
	if enter: assert(j.travel(id) and j.state.mode == "scene")
	return j

# Choisir des profils réels au seuil et juste en dessous, y compris avec
# le bonus de dialogue. Pas de substitution au jet enregistré.
static func sample(action: String, score: int, artifact := 1, even_quarter := false) -> J:
	var scene := "confessional" if action in ["confess","listen"] else "votive"
	var stat: String = {"listen":"intelligence","confess":"charisma","inspect":"intelligence",
		"offer":"charisma","snuff":"dexterity"}[action]
	for n in range(1,251):
		var world := M.generate(n,5)
		var id := room_id(world,scene)
		var lane: int = world.rooms[id].lane
		if action == "confess" and world.rooms[M.Routes.key(9,lane)].get("scene") != "stone": continue
		var die := M.local_seed(n,"inscriptions" if action == "inspect" else "event",id)%6+1
		var options := T.Rules.generate(n)
		for hero in 3:
			var run := T.Rules.start(n,options.classes[hero],options.artifacts[artifact])
			if even_quarter and run.max_hp % 4 != 0: continue
			var total: int = run.hero.stats[stat]+die+(run.dialogue_bonus if stat == "charisma" else 0)
			if total != score: continue
			var j := prepare(scene,n,hero,artifact,action == "confess")
			if index(j,action) < 0: continue
			assert(die == j.visit["inspection_roll" if action == "inspect" else "roll"])
			print("Épreuve ",action," · total ",score," · graine ",n," · ",run.hero.id," · ",id)
			return j
	assert(false,str(action," total ",score))
	return null

static func loot(j: J, model: String, fact: String, directory: String) -> J:
	var id: String = j.state.path.back()
	var wallet: int = j.state.gold
	assert(World.clear_fight(j) and j.state.mode == "reward" and not j.record())
	var before: Dictionary = j.visit.duplicate(true)
	assert(before.loot.paid and before.loot.category == "ordinary" and before.loot.gold in range(10,16))
	assert(before.loot.fragment and before.loot.source == model and before.offers.size() == 3)
	assert(j.state.fragments[id] == model and j.state.facts.count(fact) == 1)
	assert(j.book.history.back().fragment_rolls[id] == model and j.book.history.back().fragments == j.state.fragments)
	j = T.reload_run(j,directory)
	assert(j.visit == before and j.state.gold == wallet+before.loot.gold)
	assert(j.reward("") and not j.reward("") and not j.record())
	j = T.reload_run(j,directory)
	assert(j.state.gold == wallet+before.loot.gold and j.state.facts.count(fact) == 1)
	assert(j.state.fragments[id] == model and not j.choose(0))
	return j

static func well(directory: String) -> bool:
	for secret in [false,true]:
		var j := T.start(2,2,5)
		assert(World.reach(j,M.WELL) and j.travel(M.WELL) and j.choose(0))
		assert(World.reach(j,M.BELL) and j.travel(M.BELL))
		assert(j.visit.encounter == "drowned_bell" and j.fight.enemy_hp == 58)
		if secret:
			CombatTests.ready_attacks(j.fight)
			for id in 3: assert(j.fight.play(id) and j.record())
			assert(not j.book.profile.events.get("knocks",false))
			j = T.reload_run(j,directory)
			assert(j.fight.intentions().foe_1.intent == "listen")
			assert(World.Bestiary.step(j.fight) and j.record())
			j = T.reload_run(j,directory)
			assert(j.book.profile.events.knocks and j.fight.heard_knocks())
		j = loot(j,"drowned_bell","rusty_clapper",directory)
		assert(j.state.quest == "resolved" and j.visit.revelation in j.state.journal)
		assert(j.state.journal.any(func(line): return "Elle répond encore" in line) == secret)
		for depth in range(9,15): assert(advance(j,M.Routes.key(depth,0)))
		assert(j.travel(M.END) and "Où avez-vous trouvé cela" in j.visit.result_text)
		j = T.reload_run(j,directory)
		assert(j.visit.encounter == "great_ringer" and j.fight.enemy_hp == 190)
	return true

static func confession(directory: String) -> bool:
	var j := prepare("confessional",2,0)
	assert(index(j,"confess") < 0 and pick(j,"leave") and not j.visit.has("success"))
	for score in [12,13]:
		j = sample("confess",score,2)
		j.state.hp -= 9
		var hp: int = j.state.hp
		var before: Dictionary = j.book.active.deck.duplicate(true)
		var id: int = j.visit.options[index(j,"confess")].instance_id
		assert(T.C.Instance.find(before,id).card_id == "curse.drowned")
		j = T.reload_run(j,directory)
		assert(pick(j,"confess") and not pick(j,"confess"))
		j = T.reload_run(j,directory)
		assert(j.visit.success == (score == 13) and ("purified" in j.state.facts) == j.visit.success)
		assert(j.state.hp == hp+(6 if score == 13 else 0))
		if score == 13: before.instances.erase(T.C.Instance.find(before,id))
		assert(j.book.active.deck == before)
	for score in [13,14]:
		j = sample("listen",score)
		assert(pick(j,"listen") and j.state.mode == "combat")
		j = T.reload_run(j,directory)
		assert(j.fight.intentions().foe_1.steal == (1 if score == 14 else 3))
		assert(World.Bestiary.step(j.fight) and j.record())
		j = T.reload_run(j,directory)
		j = loot(j,"faceless_brother","wax_face",directory)
		assert(j.state.journal.any(func(line): return "masque parfaitement lisse" in line))
	var prior := [{"id":1,"class_id":"mage","result":"death","death_cause":"poison"},
		{"id":2,"class_id":"warrior","result":"abandoned"},{"id":3,"result":"active"}]
	assert("Reliquaire" in Story.mask(prior) and "poison" in Story.mask(prior))
	return true

static func offerings(directory: String) -> bool:
	for score in [12,13]:
		var j := sample("offer",score,2)
		var before: int = j.state.gold
		var expected := 10 if score == 13 else 15
		j = T.reload_run(j,directory)
		assert(pick(j,"offer") and j.state.mode == "map" and not pick(j,"offer"))
		j = T.reload_run(j,directory)
		assert(j.state.gold == before-expected and j.visit.offering == expected)
		assert(not j.visit.has("loot") and not j.visit.has("offers") and not j.reward(""))
		assert(j.state.fragments[j.state.path.back()] == "last_faithful" and j.state.facts.count("last_flame") == 1)
		assert(j.state.journal.any(func(line): return "trois cents ans" in line) == Story.met_peddler(j.state))
	for score in [14,15]:
		var j := sample("inspect",score)
		var before: int = j.state.gold
		var die: int = j.visit.roll
		assert(pick(j,"inspect") and j.visit.examined)
		j = T.reload_run(j,directory)
		assert(not pick(j,"inspect") and j.state.gold == before and j.visit.roll == die)
		if score == 14:
			assert(j.state.mode == "scene" and not j.state.facts.has("last_flame"))
			assert(pick(j,"snuff") and j.state.mode == "combat")
			j = T.reload_run(j,directory)
			assert(j.visit.examined and j.fight.energy == (4 if j.run.hero.stats.dexterity+die >= 14 else 3))
		else:
			assert(j.state.mode == "map" and j.visit.offering == 0 and "last_flame" in j.state.facts)
			j.state.hp = 1
			assert(j.travel(M.END) and World.clear_fight(j))
			assert(j.state.hp == 16 and j.state.facts.count("flame_spent") == 1)
	return true

static func snuff(directory: String) -> bool:
	for score in [13,14]:
		var j := sample("snuff",score,1,true)
		assert(pick(j,"snuff") and j.state.mode == "combat")
		j = T.reload_run(j,directory)
		assert(j.fight.energy == (4 if score == 14 else 3))
		assert(World.Bestiary.step(j.fight) and j.fight.energy == 3)
		var hp := int(j.state.max_hp/4.0)-int(score == 14)
		j.fight.hp = hp
		assert(j.record())
		j = loot(j,"last_faithful","last_flame",directory)
		assert(j.state.hp == hp+(15 if score == 14 else 0))
		assert(("flame_spent" in j.state.facts) == (score == 14))
		j.state.hp = 1
		assert(j.travel(M.END) and World.clear_fight(j))
		assert(j.state.hp == (1 if score == 14 else 16))
		assert(j.state.facts.count("flame_spent") == 1)
	var death := sample("snuff",14)
	assert(pick(death,"snuff"))
	death.fight._hit(S.PLAYER,999,S.ATTACK,S.ENEMY)
	assert(death.record() and death.state.mode == "death" and death.state.hp == 0)
	assert(not death.state.facts.has("last_flame"))
	return true
