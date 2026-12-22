extends RefCounted

const Q = preload("res://tests/bestiary_checks.gd")
const C = Q.C
const Multi = Q.Multi
const S = Q.S
const Store = Multi.Store

static func check(directory: String) -> bool:
	for id in Q.E.trials:
		var f := Q.battle(id)
		var copy := Multi.save(f,directory.path_join("before_"+id))
		assert(f.intentions() == copy.intentions() and f.intentions(true) == copy.intentions(true))
		assert(f.end_turn() and copy.end_turn() and f.advance_enemy() and copy.advance_enemy())
		assert(f.snapshot() == copy.snapshot())
		copy = Multi.save(f,directory.path_join("phase_"+id))
		assert(Multi.finish(f) and Multi.finish(copy) and f.snapshot() == copy.snapshot())
		assert(copy.intentions() == f.intentions() and copy.metrics == f.metrics)
	assert(announced(directory) and corrupted(directory) and historical(directory))
	print("OK / Bestiaire · intentions et sauvegardes avant décision et entre deux actions, rejets et reprise")
	return true

static func historical(directory: String) -> bool:
	var f := Q.battle("study_bearer")
	f._hit(S.ENEMY,24,S.CARD,S.PLAYER)
	var pending := Multi.save(f,directory.path_join("bearer_pending"))
	assert(pending.focus.ai.pending and pending.focus.ai.intent == "free")
	assert(Q.step(f) and Q.step(pending) and f.snapshot() == pending.snapshot())
	var copy := Multi.save(f,directory.path_join("bearer_freed"))
	assert(copy.focus.ai.phase == 2 and copy.focus.ai.released == 1)
	assert(Q.step(f) and Q.step(copy) and f.snapshot() == copy.snapshot())
	# Même PV, mêmes noms techniques d’actions mais deux rencontres différentes.
	assert(invalid(Q.battle("study_bell_ringer"),"formation","encounter","study_drowned_ringer",directory))
	return true

static func announced(directory: String) -> bool:
	var f := Q.battle("pit_pack")
	f._hit(S.ENEMY,20,S.CARD,S.PLAYER)
	f = Multi.save(f,directory.path_join("pack"))
	assert(f.intentions().foe_2.damage == 6 and Q.step(f) and f.intentions().foe_2.damage == 4)
	f = Q.battle("executioner")
	assert(Q.step(f) and Q.step(f))
	f._hit(S.ENEMY,19,S.CARD,S.PLAYER)
	f = Multi.save(f,directory.path_join("below"))
	assert(f.focus.ai.execution_damage == 19 and f.intentions().foe_1.damage == 27)
	f._hit(S.ENEMY,1,S.CARD,S.PLAYER)
	f = Multi.save(f,directory.path_join("stagger"))
	assert(f.intentions().foe_1.intent == "stagger" and Q.step(f) and f.metrics.damage_taken == 0)
	assert(f.focus.ai.intent == "recover")
	f = Q.battle("great_ringer",9,0)
	assert(f.play(8))
	f = Multi.save(f,directory.path_join("played"))
	assert(f.focus.ai.played and f.focus.ai.charges == 1 and f.next_bell(f.focus).damage == 8)
	f._hit(S.ENEMY,95,S.CARD,S.PLAYER)
	f = Multi.save(f,directory.path_join("cracked"))
	assert(f.focus.ai.pending and f.intentions().foe_1.intent == "cracked")
	assert(f.end_turn() and f.advance_enemy())
	f = Multi.save(f,directory.path_join("transition"))
	assert(f.focus.ai.phase == 2 and f.focus.ai.charges == 0 and Multi.finish(f))
	assert(f.intentions().foe_1.damage == 4 and f.next_bell(f.focus).damage == 9)
	assert(Q.step(f) and f.focus.ai.intent == "second_bell")
	f = Multi.save(f,directory.path_join("second"))
	assert(f.next_bell(f.focus).damage == 9 and f.enemy_statuses.rage.value == 1)
	return true

# Le stockage écrit lui-même la somme de contrôle. Le rejet doit venir des données du combat.
static func invalid(f: C, site: String, key: String, value: Variant, directory: String) -> bool:
	var disk := Store.new(directory.path_join(site+"_"+key+"_"+str(value)))
	var book := disk.load_profile()
	assert(book.begin(f._start,f) and disk.save(book))
	assert(not disk._read(disk.path).is_empty())
	var formation: Dictionary = book.active.combat.formation
	var target: Dictionary = formation if site == "formation" else formation.units[0].ai
	target[key] = value
	assert(not C.Formation.valid(formation),str(key," ",value))
	assert(disk.save(book) and disk._read(disk.path).is_empty())
	return true

static func corrupted(directory: String) -> bool:
	var f := Q.battle("great_ringer")
	for entry in [["charges",-1],["charges",11],["played",1],["phase",3],["pending",true],
			["cursor",9],["intent","bite"],["target","foe_2"]]:
		assert(invalid(f,"ai",entry[0],entry[1],directory))
	assert(invalid(f,"formation","encounter","pit_pack",directory))
	assert(invalid(f,"formation","bound",true,directory))
	f = Q.battle("executioner")
	assert(invalid(f,"ai","execution_damage",-1,directory))
	assert(invalid(f,"ai","execution_damage",5,directory))
	return true
