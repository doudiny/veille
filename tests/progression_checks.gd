extends SceneTree

const XP = preload("res://src/class_progression.gd")
const Saves = preload("res://tests/progression_saves.gd")
const Loot = preload("res://tests/special_reward_checks.gd")
const T = Loot.T
const J = T.J
const Book = T.Store.Chronicle
const Rules = T.Rules
const THRESHOLDS = [0,100,200,325,475,650,850,1075,1325,1600]
const CLASSES = ["warrior","mage","rogue"]

func _initialize() -> void:
	var dir := "user://tests/class_xp_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	quit(0 if OS.is_debug_build() and check(dir) else 1)

static func check(dir: String) -> bool:
	assert(dir.begins_with("user://tests/"))
	assert(levels() and bodies())
	assert(Saves.legacy(dir.path_join("migration")))
	assert(excluded(dir.path_join("exclus")))
	assert(separate_statistics(dir.path_join("statistiques")) != null)
	assert(abandons(dir.path_join("abandons")))
	assert(campaign(dir.path_join("cumul")))
	assert(mastery(dir.path_join("maitrise")))
	print("OK / XP 3a.5c.1 · dix niveaux, corps, migration, reprises, exclusions et clôture unique")
	return true

static func levels() -> bool:
	var p := Book.empty_profile()
	assert(p.class_xp == {"warrior":0,"mage":0,"rogue":0} and not p.legacy_classes)
	for id in CLASSES:
		assert(XP.status(p,id).unlocked == (id == "warrior"))
	for i in THRESHOLDS.size():
		var floor_xp: int = THRESHOLDS[i]
		var ceiling: int = THRESHOLDS[i+1] if i < 9 else 0
		assert(XP.threshold(i+1) == floor_xp and XP.level(floor_xp) == i+1)
		if i > 0: assert(XP.level(floor_xp-1) == i)
		for id in CLASSES:
			p.class_xp[id] = floor_xp
			var s := XP.status(p,id)
			assert(s.id == id and s.level == i+1 and s.xp == floor_xp)
			assert(s.floor_xp == floor_xp and s.next_xp == ceiling)
	assert(XP.level(1700) == 10)
	return true

# Les nouveaux tirages restent reproductibles et distincts des profils
# historiques du duel. Aucun tirage de classe ne modifie le profil permanent.
static func bodies() -> bool:
	var p := Book.empty_profile()
	var doubles := {"warrior":0,"mage":0}
	for count in range(1,4):
		if count > 1: p.class_xp[CLASSES[count-2]] = 100
		var frozen := p.duplicate(true)
		for n in range(1,101):
			var offers := Rules.generate_progression(n,p)
			assert(offers == Rules.generate_progression(n,p) and offers.classes.size() == 3,str(n))
			var races := []
			var ids := []
			for hero in offers.classes:
				assert(hero.id in CLASSES.slice(0,count) and Rules.valid_profile(hero))
				assert(offers.races[hero.race_id].initial and hero.race_id not in races)
				races.append(hero.race_id)
				ids.append(hero.id)
				assert(Rules.total(hero.generated_stats) in range(57,64))
				for key in Rules.STAT_KEYS:
					assert(hero.stats[key] == hero.generated_stats[key]+hero.race_modifiers.get(key,0))
			for id in CLASSES.slice(0,count):
				assert(id in ids)
				if count == 2 and ids.count(id) == 2: doubles[id] += 1
		assert(p == frozen)
	assert(doubles.warrior > 0 and doubles.mage > 0 and doubles.warrior+doubles.mage == 100)
	print("XP · graines 1 à 100, 300 offres · doublons à deux classes ",doubles)
	var old := Rules.generate(2)
	var book := Book.new()
	var j := J.new(book)
	assert(not j.start(Rules.start(2,old.classes[1],old.artifacts[1]),8,true,true))
	assert(book.document() == Book.new().document())
	return true

static func begin_run(book: Book, id := "warrior", n := 2, custom := false) -> J:
	var options := Rules.generate_progression(n,book.profile)
	var index: int = options.classes.find_custom(func(h): return h.id == id)
	assert(index >= 0,id)
	var run := Rules.start(n,options.classes[index],options.artifacts[1])
	var j := J.new(book)
	assert(j.start(run,8,true,true,custom))
	assert(j.state.progression and j.state.get("custom_seed",false) == custom)
	assert(book.history.back().id == book.profile.started and not book.history.back().has("experience"))
	return j

# Trajet réel sans élite. Les combats préparatoires sont abrégés comme
# dans la recette des dons. Le barème est indépendant des PV et des victimes.
static func reach(j: J, depth: int) -> bool:
	var route := Loot.way(j,T.M.END)
	assert(route.size() == 15)
	var previous: Dictionary = j.book.profile.class_xp.duplicate()
	assert(Loot.enter(j,route.slice(0,depth)))
	assert(j.book.profile.class_xp == previous and not j.book.history.back().has("experience"))
	return j.book.history.back().depth == depth

static func receipt(book: Book, result: String, id: String, depth: int, before: int,
		boss := false, unlocked := []) -> bool:
	var entry: Dictionary = book.history.back()
	assert(book.active.is_empty() and entry.result == result and entry.id == book.history.size())
	assert(entry.class_id == id and entry.depth == depth)
	var gain := depth*5 + (25 if boss else 0)
	var xp: Dictionary = entry.experience
	assert(xp.class_id == id and xp.depth == depth and xp.boss == boss and xp.unlocked == unlocked)
	assert(xp.before == before and xp.gained == gain and xp.after == mini(1600,before+gain))
	assert(book.profile.class_xp[id] == xp.after)
	var frozen := book.document().duplicate(true)
	assert(not book.abandon() and book.resume().is_empty() and book.document() == frozen)
	return true

static func excluded(dir: String) -> bool:
	var book := Book.new()
	var j := begin_run(book,"warrior",2,true)
	assert(reach(j,15) and Loot.World.clear_fight(j))
	j = T.reload_run(j,dir.path_join("graine"))
	assert(j.state.custom_seed and j.claim_boss(0))
	book = j.book
	assert(book.history.back().result == "world_test" and not book.history.back().has("experience"))
	assert(book.profile.class_xp == Book.empty_profile().class_xp and not XP.status(book.profile,"mage").unlocked)
	var options := Rules.generate(2)
	var run := Rules.start(2,options.classes[2],options.artifacts[1])
	var fight := T.C.new(run,2)
	assert(book.begin(run,fight))
	fight.sacrifice(fight.hp)
	assert(book.record(fight) and book.history.back().result == "death")
	assert(not book.history.back().has("experience") and book.profile.class_xp == Book.empty_profile().class_xp)
	assert(book.statistics(false).deaths == 1 and book.statistics(true).deaths == 0)
	var frozen := book.document().duplicate(true)
	book.replay(fight)
	fight.sacrifice(fight.hp)
	assert(not book.record(fight) and not book.abandon() and book.document() == frozen)
	return Saves.closed(book,dir.path_join("duel"))

# Garder la même graine et le même trajet. Seul le mode distingue les statistiques.
# Une découverte pendant un essai personnalisé ne débloque rien au profil.
static func separate_statistics(dir: String) -> Book:
	var book := Book.new()
	for custom in [true,false]:
		var j := begin_run(book,"warrior",2,custom)
		assert(Loot.enter(j,Loot.way(j,T.M.WELL)) and j.choose(0))
		assert(Loot.enter(j,Loot.way(j,T.M.BELL)) and j.visit.encounter == "drowned_bell")
		assert(not book.profile.events.get("knocks",false))
		Loot.Routes.Cases.CombatTests.ready_attacks(j.fight)
		for id in 3: assert(j.fight.play(id) and j.record())
		assert(j.fight.intentions().foe_1.intent == "listen")
		j = T.reload_run(j,dir.path_join("avant_"+str(custom)))
		assert(Loot.World.Bestiary.step(j.fight) and j.record())
		j = T.reload_run(j,dir.path_join("apres_"+str(custom)))
		book = j.book
		assert(j.fight.heard_knocks() and book.profile.events.get("knocks",false) == (not custom))
		if custom:
			assert(book.abandon() and not book.history.back().has("experience"))
			assert(book.statistics(false).started == 0)
		else:
			j.fight.sacrifice(j.fight.hp)
			assert(j.record() and receipt(book,"death","warrior",8,0))
	var disk := T.Store.new(dir.path_join("mixte"))
	assert(disk.save(book))
	for current in [book,disk.load_profile()]:
		assert(not disk.locked and current.document() == book.document())
		for index in 2:
			var seeded := index == 0
			var counters: Dictionary = current.statistics(seeded)
			assert(counters.started == 1 and counters.abandons == int(seeded) and counters.deaths == int(not seeded))
			assert(counters.victories == 0 and counters.duel_wins == 0)
			for key in Book.COUNTERS: assert(counters[key] == current.history[index].metrics[key])
		assert(current.profile.class_xp.warrior == 40 and current.profile.events.knocks)
	return book

static func abandons(dir: String) -> bool:
	var book := Book.new()
	var j := begin_run(book)
	assert(book.abandon() and receipt(book,"abandoned","warrior",0,0))
	j = begin_run(book)
	assert(j.travel("1c") and j.state.mode == "combat")
	assert(j.fight.end_turn() and j.record())
	j = T.reload_run(j,dir.path_join("combat"))
	book = j.book
	assert(book.abandon() and receipt(book,"abandoned","warrior",1,0))
	assert(not book.record(j.fight))
	for i in 2:
		j = begin_run(book)
		var before: int = book.profile.class_xp.warrior
		var route := Loot.way(j,T.M.END)
		for dest in route.slice(0,10): assert(Loot.Routes.Cases.advance(j,dest))
		assert(j.state.mode == "map" and book.profile.class_xp.warrior == before)
		assert(book.abandon() and receipt(book,"abandoned","warrior",10,before,false,["mage"] if i == 1 else []))
	assert(book.profile.abandons == 4 and book.profile.deaths == 0 and book.profile.victories == 0)
	assert(book.profile.class_xp == {"warrior":105,"mage":0,"rogue":0})
	return Saves.closed(book,dir.path_join("carte"))

static func before_unlock() -> Book:
	var book := Book.new()
	var j := begin_run(book)
	assert(reach(j,15) and j.state.mode == "combat")
	j.fight.sacrifice(j.fight.hp)
	assert(j.record() and receipt(book,"death","warrior",15,0))
	j = begin_run(book)
	assert(reach(j,4) and book.abandon() and receipt(book,"abandoned","warrior",4,75))
	assert(not XP.status(book.profile,"mage").unlocked)
	return book

static func campaign(dir: String) -> bool:
	var book := before_unlock()
	var j := begin_run(book)
	assert(j.travel("1c") and j.state.mode == "combat")
	j.fight.sacrifice(j.fight.hp-1)
	assert(j.record() and j.fight.hp == 1 and book.profile.class_xp.warrior == 95)
	assert(Saves.reject_active(book,dir))
	var resumed := T.reload_run(j,dir.path_join("avant_mort"))
	for attempt in [j,resumed]:
		assert(attempt.fight.hp == 1 and attempt.book.profile.class_xp.warrior == 95)
		attempt.fight.sacrifice(1)
		assert(attempt.record() and not attempt.record())
		assert(receipt(attempt.book,"death","warrior",1,95,false,["mage"]))
	assert(book.document() == resumed.book.document() and book.profile.deaths == 2)
	assert(Saves.closed(book,dir.path_join("apres_mort")) and Saves.reject_closed(book,dir))
	assert(XP.status(book.profile,"mage").unlocked and not XP.status(book.profile,"rogue").unlocked)
	j = begin_run(book,"mage")
	assert(reach(j,15) and Loot.World.clear_fight(j))
	assert(j.state.mode == "reward" and not j.book.history.back().has("experience"))
	var pending := j.visit.duplicate(true)
	assert(not j.boss_preview(0).is_empty() and j.visit == pending)
	var quit_after_boss := T.reload_run(j,dir.path_join("apres_boss"))
	assert(quit_after_boss.book.abandon())
	assert(receipt(quit_after_boss.book,"abandoned","mage",15,0,true,["rogue"]))
	assert(Saves.closed(quit_after_boss.book,dir.path_join("sans_don")))
	j = T.reload_run(j,dir.path_join("don"))
	book = j.book
	assert(j.visit == pending and book.profile.class_xp.mage == 0)
	assert(j.claim_boss(0) and not j.claim_boss(0))
	assert(receipt(book,"world_test","mage",15,0,true,["rogue"]))
	assert(book.profile.victories == 0 and book.profile.unlocks.is_empty())
	assert(book.profile.class_xp == {"warrior":100,"mage":100,"rogue":0})
	assert(Saves.closed(book,dir.path_join("victoire")))
	j = begin_run(book,"rogue")
	assert(j.travel("1c") and book.abandon())
	assert(receipt(book,"abandoned","rogue",1,0))
	assert(book.profile.class_xp == {"warrior":100,"mage":100,"rogue":5})
	return Saves.closed(book,dir.path_join("trois_classes"))

static func victories(count: int) -> Book:
	var book := Book.new()
	for i in count:
		var j := begin_run(book)
		assert(reach(j,15) and Loot.World.clear_fight(j) and j.claim_boss(0))
		assert(receipt(book,"world_test","warrior",15,i*100,true,["mage"] if i == 0 else []))
	return book

static func mastery(dir: String) -> bool:
	var book := victories(17)
	assert(book.profile.victories == 0 and book.profile.class_xp.warrior == 1600)
	assert(XP.status(book.profile,"warrior").next_xp == 0)
	return Saves.closed(book,dir)
