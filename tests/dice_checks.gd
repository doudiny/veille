extends SceneTree

const Q = preload("res://tests/rogue_card_checks.gd")
const Checks = preload("res://tests/casting_ui_checks.gd")
const C = Q.C

func _initialize() -> void:
	var path := "user://tests/dice_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	quit(0 if OS.is_debug_build() and check(path) else 1)

static func check(path: String) -> bool:
	assert(path.begins_with("user://tests/"))
	assert(singles() and pairs(path) and spells(path) and redirect(path) and replay())
	print("OK / D20 3a.6c · Chance, seuils, paire, reprise, séries, redirection et revanche")
	return true

# Avancer une copie du flux historique du Pilleur jusqu’à la première
# occurrence voulue. Le jeu lance les vrais dés à partir de cet état.
static func position_rolls(f: C, faces: Array) -> RandomNumberGenerator:
	var probe := RandomNumberGenerator.new()
	probe.seed = f._seed ^ C.Rogue.DIE_SALT
	for i in 20000:
		var start := probe.state
		var found := true
		for face in faces:
			if probe.randi_range(1,20) != face:
				found = false
				break
		if found:
			f.rogue.die_state = str(start)
			probe.state = start
			return probe
	assert(false,str("Séquence non trouvée ",faces))
	return null

static func event(f: C, cursor: int, id: int, target: String, size := 1) -> Dictionary:
	var entries: Array = f.dice_log.since(cursor)
	assert(not entries.is_empty() and entries.size() == f.dice_log.serial-cursor)
	var entry: Dictionary = entries.front()
	assert(entry.serial == cursor+1 and entry.card == id and entry.target == target,str(entry))
	assert(entry.rolls.size() == size and f.dice_log.since(f.dice_log.serial).is_empty())
	return entry

static func consequence(roll: Dictionary, natural: int, adjustment: int, kind: String) -> int:
	var value := clampi(natural+adjustment,1,20)
	var amount := value
	match kind:
		"c08": amount = 13 if value >= 11 else 5
		"r04": amount = 20 if value >= 11 else 5
		"c10": amount = 8+floori(value/2.0)
	assert(roll.natural == natural and roll.adjustment == adjustment and roll.value == value,str(roll))
	assert(roll.attack == (kind != "c08") and roll.amount == amount,str(roll))
	return amount

static func singles() -> bool:
	var keys := ["c07","c08","r04"]
	# Toutes les frontières de la Chance, les deux bornes et les seuils 10/11.
	for row in [[0,-1,1],[5,-1,2],[6,0,1],[11,0,20],[12,1,10],[15,1,19],
			[16,2,19],[19,2,20],[20,3,17],[23,3,1],[24,4,18],[30,4,20]]:
		var f := Q.battle(keys,15,row[0])
		f.enemy_hp = 100
		var probe := position_rolls(f,[row[2]])
		assert(f.dice_log.serial == 0 and f.dice_log.presented == 0 and f.pending_dice().is_empty())
		var before := Checks.state(f)
		for i in 8:
			for id in f.hand: f.preview(id)
		assert(not f.play(10,"absent") and Checks.state(f) == before and f.dice_log.since(0).is_empty())
		for i in 3:
			var life := f.enemy_hp
			var armor := f.block
			var natural := probe.randi_range(1,20)
			assert(f.play(10+i) and f.pending_dice().is_empty())
			var entry := event(f,i,10+i,"")
			var amount := consequence(entry.rolls[0],natural,row[1],keys[i])
			assert(f.enemy_hp == maxi(0,life-(amount if i != 1 else 0)))
			assert(f.block == armor+(amount if i == 1 else 0) and f.energy == 2-i)
			assert(f.rogue.die_state == str(probe.state) and f.rogue.random_state.is_empty())
			assert(f._rng.state == before[3] and f._crit_rng.state == before[4] and f.mage.die_rng.state == before[5])
			entry.rolls[0].amount = -1
			assert(event(f,i,10+i,"").rolls[0].amount == amount and f.dice_log.presented == 0)
		assert(f.dice_log.serial == 3 and not f.snapshot().has("dice_log"))
	for key in ["c08","r04"]:
		for natural in [9,10]:
			var f := Q.battle([key],15,12)
			position_rolls(f,[natural])
			assert(f.play(10))
			var amount := consequence(event(f,0,10,"").rolls[0],natural,1,key)
			assert((f.block if key == "c08" else 38-f.enemy_hp) == amount)
	# La conséquence inclut le bonus préparé et précède l’absorption.
	var boosted := Q.battle(["feint","c07"])
	position_rolls(boosted,[10])
	boosted.enemy_block = 4
	assert(boosted.play(10) and boosted.dice_log.serial == 0 and boosted.play(11))
	assert(event(boosted,0,11,"").rolls[0].amount == 13 and boosted.enemy_hp == 29)
	return true

static func restored(f: C, path: String) -> C:
	var pending := f.pending_dice()
	var other := Checks.restore(f,path)
	assert(other.dice_log.since(0).is_empty() and other.pending_dice() == pending)
	assert(other.dice_log.serial == other.dice_log.presented)
	return other

static func pairs(path: String) -> bool:
	for key in ["c07","c08","r04"]:
		for index in 2:
			var f := Q.battle(["l08",key,"c08"],15,16,["watcher","watcher"])
			var faces := [12,12] if key == "c07" else [8,19]
			var probe := position_rolls(f,faces)
			assert(f.play(10) and f.dice_log.serial == 0 and f.energy == 1)
			assert(f.rogue.die_state == str(probe.state) and f.pending_dice().is_empty())
			var target := "" if key == "c08" else "foe_2"
			assert(f.play(11,target) and f.choice.options == [0,1] and f.choice.dice == faces)
			var entry := event(f,0,11,target,2)
			var pending := f.pending_dice()
			assert(pending.card == 11 and pending.target == target and pending.rolls == entry.rolls)
			for j in 2: consequence(entry.rolls[j],probe.randi_range(1,20),2,key)
			assert(str(probe.state) == f.rogue.die_state and f.energy == 1 and f.metrics.cards_played == 1)
			var before := Checks.state(f)
			pending.rolls[0].value = -1
			assert(not f.cancel_choice() and not f.end_turn() and not f.play(12) and not f.choose_rogue(2))
			for i in 10:
				f.rogue_preview(i%2)
				assert(f.pending_dice().rolls == entry.rolls)
			assert(Checks.state(f) == before and f.dice_log.serial == 1)
			var copy := restored(f,path.path_join("%s_%d" % [key,index]))
			for game in [f,copy]:
				var cursor: int = game.dice_log.serial
				assert(game.choose_rogue(index) and game.pending_dice().is_empty() and not game.choose_rogue(index))
				assert(game.dice_log.serial == cursor and game.rogue.die_state == str(probe.state))
				assert(game.energy == 0 and game.metrics.cards_played == 2 and game.discard.count(11) == 1)
				var amount: int = entry.rolls[index].amount
				assert(game.formation.find("foe_1").hp == 38)
				assert(game.formation.find("foe_2").hp == 38-(0 if key == "c08" else amount))
				assert(game.block == (amount if key == "c08" else 0))
			assert(Checks.state(f) == Checks.state(copy))
			var paid := restored(f,path.path_join("paid_%s_%d" % [key,index]))
			assert(not paid.choose_rogue(index) and not paid.play(12) and paid.dice_log.since(0).is_empty())
	return true

static func sequence() -> C:
	var f := Checks.General.battle(["c10","c10"])
	assert(f.play(11) and f.play(10) and f.energy == 1)
	return f

static func spells(path: String) -> bool:
	var f := sequence()
	var before := Checks.state(f)
	for i in 16:
		f.spell_preview(10)
		f.spell_preview(11)
	assert(Checks.state(f) == before and f.dice_log.serial == 0 and not f.mage.rolled)
	var copy := restored(f,path.path_join("ordered"))
	var probe := RandomNumberGenerator.new()
	probe.state = f.mage.die_rng.state
	assert(f.end_turn() and copy.end_turn() and Checks.state(copy) == Checks.state(f))
	assert(f.dice_log.serial == 2 and f.dice_log.since(0) == copy.dice_log.since(0))
	var life := 38
	for i in 2:
		var roll: Dictionary = event(f,i,11-i,C.Data.WATCHER.id).rolls[0]
		life -= consequence(roll,probe.randi_range(1,20),0,"c10")
	assert(f.mage.die_rng.state == probe.state and f.enemy_hp == life and f.metrics.cards_played == 2)
	assert(f.casting.entries.is_empty() and f.pending_dice().is_empty() and f.rogue.die_state.is_empty())
	assert(restored(f,path.path_join("resolved")).mage.die_rng.state == probe.state)
	# Le premier sort termine le duel. Le second n’a plus de cible.
	f = sequence()
	f.enemy_hp = 1
	assert(f.end_turn() and f.outcome == C.Outcome.VICTORY)
	assert(f.dice_log.serial == 1 and event(f,0,11,C.Data.WATCHER.id).rolls[0].amount >= 8)
	# Critiques et gains aléatoires ne sont pas des D20.
	f = Checks.General.battle(["c09"])
	assert(f.play(10) and f.dice_log.since(0).is_empty())
	f = Q.battle(["c09","r15"])
	assert(f.play(10) and f.play(11) and f.dice_log.since(0).is_empty())
	assert(not f.rogue.random_state.is_empty() and f.rogue.die_state.is_empty())
	return true

static func deferred() -> C:
	var f := Checks.General.battle(["c10","projectile"],["watcher","watcher","watcher"])
	f.formation.units[0].hp = 1
	assert(f.play(10,"foe_1") and f.play(11,"foe_1") and f.end_turn() and Q.Multi.finish(f))
	assert(f.casting.choice.kind == "target" and f.hand.is_empty() and f.casting.find(10).remaining == 0)
	return f

static func redirect(path: String) -> bool:
	var f := deferred()
	var copy := restored(f,path.path_join("redirect"))
	for game in [f,copy]:
		var before := Checks.state(game)
		game.spell_preview(10)
		assert(not game.choose_target("foe_1") and not game.choose_target("absent"))
		assert(Checks.state(game) == before and not game.mage.rolled and game.dice_log.serial == 0)
		var probe := RandomNumberGenerator.new()
		probe.state = game.mage.die_rng.state
		assert(game.choose_target("foe_3") and not game.choose_target("foe_2"))
		var roll: Dictionary = event(game,0,10,"foe_3").rolls[0]
		var amount := consequence(roll,probe.randi_range(1,20),0,"c10")
		assert(game.formation.find("foe_3").hp == 38-amount and game.formation.find("foe_2").hp == 38)
		assert(game.dice_log.serial == 1 and game.metrics.cards_played == 2 and game.energy == 3)
		assert(game.hand.size() == 5 and game.mage.die_rng.state == probe.state)
	return Checks.state(f) == Checks.state(copy)

static func replay() -> bool:
	var f := Q.battle(["l08","c07"])
	var first := {}
	for i in 2:
		if i == 1:
			f.restart()
			assert(f.dice_log.since(0).is_empty() and f.pending_dice().is_empty())
			assert(f.dice_log.serial == f.dice_log.presented and f.rogue.die_state.is_empty())
			f.hand.assign([10,11])
			f.draw_pile.assign(range(10))
		var cursor: int = f.dice_log.serial
		assert(f.play(10) and f.play(11))
		var entry := event(f,cursor,11,"",2)
		if i == 0:
			first = entry
		else:
			assert(entry.serial > first.serial and entry.rolls == first.rolls)
	return true
