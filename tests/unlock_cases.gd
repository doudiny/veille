extends RefCounted

const P = preload("res://tests/progression_checks.gd")
const U = preload("res://src/class_unlocks.gd")
const C = P.T.C
const J = P.J
const Book = P.Book
const Loot = P.Loot

# Référence de la fiche 3a.5c.2, indépendante du catalogue de production.
const CARDS = {
	"warrior":{3:["c06","r03"],5:["c12","r06"],7:["c03","r02"],10:["l05"]},
	"mage":{3:["c13","r07"],5:["c11","r06"],7:["c05","r08"],10:["l07"]},
	"rogue":{3:["c09","r15"],5:["c11","r13"],7:["c13","r11"],10:["l10"]},
}
const RELICS = {
	"warrior":{4:"watch_gauntlet",8:"rampart_spur"},
	"mage":{4:"vigil_inkwell",8:"fourth_seal"},
	"rogue":{2:"gold_tooth",4:"gravedigger_shovel",8:"mortician_needle"},
}
const COMMON = ["watch_gauntlet","vigil_inkwell","gold_tooth"]
const BASE = {"warrior":[9,5,4],"mage":[9,9,5],"rogue":[13,13,5]}

static func rewards(id: String, level: int) -> Array:
	var result := []
	for suffix in CARDS[id].get(level,[]):
		result.append({"kind":"card","id":id+"."+suffix,"level":level})
	if RELICS[id].has(level):
		result.append({"kind":"relic","id":RELICS[id][level],"level":level})
	return result

# Profils en mémoire pour les contrôles unitaires. Les tests de stockage
# utilisent exclusivement de vraies clôtures ci-dessous.
static func profile(level: int) -> Dictionary:
	var p := Book.empty_profile()
	p.legacy_classes = true
	for id in P.CLASSES: p.class_xp[id] = P.THRESHOLDS[level-1]
	return p

static func catalog(id: String, content: Dictionary) -> Dictionary:
	return U.apply_to(C.Catalog.starting(id),content)

static func win(book: Book, id: String) -> J:
	var j := P.begin_run(book,id)
	assert(P.reach(j,15) and Loot.World.clear_fight(j) and j.state.mode == "reward")
	return j

static func campaign(id: String, count: int) -> Book:
	var book := Book.new()
	for hero in P.CLASSES:
		for i in (count if hero == id else 1):
			assert(win(book,hero).claim_boss(0))
			assert(book.profile.class_xp[hero] == (i+1)*100)
		if hero == id: break
	return book
