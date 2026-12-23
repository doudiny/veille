extends SceneTree

const Motion = preload("res://tests/card_motion_checks.gd")
const Abbot = preload("res://tests/abbot_checks.gd")
const Multi = Abbot.Multi
const C = Multi.C
const Mage = preload("res://tests/mage_checks.gd")
const General = preload("res://tests/mage_general_checks.gd")

func _initialize() -> void:
	var path := "user://tests/casting_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	quit(0 if OS.is_debug_build() and check(path) else 1)

static func check(path: String) -> bool:
	assert(path.begins_with("user://tests/"))
	assert(Motion.check() and focus(path) and oblivion(path))
	assert(uncertain(path) and redirect(path) and select_spell(path))
	print("OK / Incantations 3a.6b · trajets, choix, D20, redirection, reprise et revanche")
	return true

# L’état des générateurs doit aussi rester identique au premier aperçu,
# avant qu’un dé ou un grimoire n’ait inscrit sa position dans la sauvegarde.
static func state(f: C) -> Array:
	return [f.snapshot().duplicate(true),f.metrics.duplicate(true),f.deck.duplicate(true),
		f._rng.state,f._crit_rng.state,f.mage.die_rng.state,f.mage.book_rng.state]

static func restore(f: C, path: String) -> C:
	var before := state(f)
	var saved := f.snapshot()
	assert(not saved.has("card_motion") and not saved.has("selected"))
	var copy := Multi.save(f,path)
	assert(copy.card_motion.since(0).is_empty() and state(copy) == before)
	return copy

# Les deux exemplaires sont volontairement identiques et leurs délais égaux.
static func paired() -> C:
	var f := General.battle(["l01","l01","c03","r08","focus","r02"])
	f.energy = 5
	for card in [12,13,14,15]: assert(not f.needs_spell_target(card))
	for id in [10,11]: assert(f.play(id) and f.choose_card(1))
	assert(f.energy == 1 and f.hp == 50)
	return f

static func select_spell(path: String) -> bool:
	var f := paired()
	var before := state(f)
	var cursor: int = f.card_motion.serial
	for card in [12,13,14]:
		assert(f.needs_spell_target(card) and not f.needs_spell_target(15))
		assert(f.play(card) and f.casting.choice == {"kind":"accelerate","card":card})
		var pending := state(f)
		assert(not f.choose_card(-1) and not f.choose_card(12) and not f.end_turn())
		assert(state(f) == pending and f.cancel_choice() and state(f) == before)
		assert(f.card_motion.since(cursor).is_empty())
	assert(f.play(12))
	var copy := restore(f,path.path_join("cercle"))
	for game in [f,copy]:
		assert(game.choose_card(10) and not game.choose_card(11))
		assert(game.energy == 0 and game.block == 5 and game.hp == 50)
		assert(game.casting.find(10).remaining == 1 and game.casting.find(11).remaining == 2)
		assert(game.play(13) and game.hp == 50 and game.metrics.cards_played == 3)
	assert(state(f) == state(copy))
	copy = restore(f,path.path_join("cercle_immediat"))
	assert(f.choose_card(11) and copy.choose_card(11) and state(f) == state(copy))
	assert(f.hp == 46 and f.enemy_hp == 4 and f.casting.find(10).remaining == 1)
	assert(f.casting.find(11).is_empty() and f.metrics.cards_played == 4)
	assert(Motion.cards(f,cursor,"resolve") == [11] and not copy.choose_card(11))
	return true

static func focus(path: String) -> bool:
	var f := Mage.fight(16)
	var drawn: int = f.draw_pile.back()
	var cursor: int = f.card_motion.serial
	assert(f.play(8) and f.hand.back() == drawn and f.hand.size() == 8)
	assert(Motion.sequence(f,cursor) == [["draw",drawn],["discard",8]])
	var pending := state(f)
	cursor = f.card_motion.serial
	assert(not f.cancel_choice() and not f.choose_card(8) and not f.end_turn())
	assert(state(f) == pending and f.card_motion.since(cursor).is_empty())
	var copy := restore(f,path.path_join("obligation"))
	assert(f.choose_card(drawn) and copy.choose_card(drawn) and not copy.choose_card(drawn))
	assert(Motion.sequence(copy,0) == [["discard",drawn]] and state(copy) == state(f))
	assert(copy.discard == [8,drawn] and copy.metrics.cards_played == 1 and copy.energy == 3)
	return true

static func oblivion(path: String) -> bool:
	var f := Abbot.Q.battle(Abbot.KEY,16)
	var curse := Abbot.draw_curse(f)
	var other: int = f.hand[1] if f.hand[0] == curse else f.hand[0]
	var before := state(f)
	var cursor: int = f.card_motion.serial
	assert(f.play(curse) and not f.choose_card(curse) and not f.end_turn())
	var copy := restore(f,path.path_join("facultatif"))
	assert(copy.cancel_choice() and state(copy) == before and copy.play(curse))
	assert(copy.card_motion.since(0).is_empty() and f.card_motion.since(cursor).is_empty())
	assert(f.choose_card(other) and copy.choose_card(other) and not copy.choose_card(other))
	assert(Motion.sequence(copy,0) == [["discard",other],["exhaust",curse]])
	assert(state(f) == state(copy) and f.discard.count(other) == 1 and f.exhausted.count(curse) == 1)
	return true

static func uncertain(path: String) -> bool:
	var f := General.battle(["c10","r13","r07"])
	f.enemy_hp = 100
	for id in [10,11,12]: assert(f.play(id))
	var copy := restore(f,path.path_join("tirages"))
	var paid := state(f)
	var cursor: int = f.card_motion.serial
	for i in 32:
		for id in [10,11,12]:
			var plan := f.spell_preview(id)
			assert(not plan.is_empty() and plan == f.spell_preview(id))
	assert(f.card_motion.since(cursor).is_empty() and state(f) == paid)
	assert(f.end_turn() and copy.end_turn() and state(f) == state(copy))
	assert(f.mage.rolled and f.metrics.cards_played == 3 and f.energy == 5)
	assert(Motion.cards(f,cursor,"resolve") == [10,11,12] and Motion.cards(f,cursor,"exhaust") == [12])
	assert(Motion.cards(f,cursor,"discard") == [10,11] and Motion.cards(f,cursor,"draw") == f.hand)
	return true

static func redirect(path: String) -> bool:
	var f := Multi.fight(4,5,1)
	for id in [7,6,0]: assert(f.play(id,"foe_2"))
	var cursor: int = f.card_motion.serial
	assert(f.end_turn() and Multi.finish(f) and f.casting.choice.kind == "target")
	assert(Motion.cards(f,cursor,"resolve").is_empty() and Motion.cards(f,cursor,"draw").is_empty())
	var copy := restore(f,path.path_join("redirection"))
	assert(not copy.choose_target("foe_2") and copy.card_motion.since(0).is_empty())
	assert(f.choose_target("foe_3") and copy.choose_target("foe_3") and state(f) == state(copy))
	var events: Array = copy.card_motion.since(0)
	assert(events.front().kind == "resolve" and events.front().target == "foe_3")
	assert(events.front().card == 7 and events.front().remaining == 0)
	assert(events[1].kind == "discard" and events[1].card == 7)
	assert(Motion.cards(copy,0,"draw") == copy.hand and copy.hand.size() == 5)
	return true
