extends SceneTree

const Routes = preload("res://tests/finale_world_checks.gd")
const Abbot = preload("res://tests/abbot_checks.gd")
const Policies = preload("res://tests/balance_pilot_checks.gd")
const Choir = Routes.World.Choir
const T = Routes.T
const Q = Abbot.Q
const C = Q.C
const Multi = Q.Multi
const S = Q.S

func _initialize() -> void:
	var directory := "user://tests/balance_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	quit(0 if OS.is_debug_build() and check(directory) else 1)

static func check(directory: String) -> bool:
	assert(erasure(directory) and ledger(directory))
	for count in 4:
		assert(transition(count,directory.path_join("pages_"+str(count))))
	assert(transition(1,directory.path_join("poison"),true))
	for version in [7,8]:
		var path := directory.path_join(str(version))
		assert(adventure(version,path) and devourer(version,path) and survivors(version,path))
	assert(poison_before_theft(directory.path_join("poison_vol")))
	assert(Policies.check())
	print("OK / 3a.5b.2b · registre, vols, survivants, pilotes, reprises et revanches v7/v8")
	return true

static func battle(key: String, version := 8, n := 16, hero := 2) -> C:
	var options := Multi.Rules.generate(n)
	var run := Multi.Rules.start(n,options.classes[hero],options.artifacts[1])
	run.encounter = key
	run.formation = Q.E.group(key).positions
	if version == 8: run.encounter_version = version
	return C.new(run,n)

static func erasure(path: String) -> bool:
	var f := battle(Abbot.KEY)
	assert(Q.prediction(f).block == 12 and Q.step(f) and f.enemy_block == 12)
	var plan := Q.prediction(f)
	assert(plan.intent == "erase" and plan.erase and plan.erase_count == 2 and plan.damage == 6)
	assert(f.end_turn())
	var available := f.discard.duplicate()
	var copy := Multi.save(f,path.path_join("rature"))
	var hp := f.hp
	assert(f.advance_enemy() and copy.advance_enemy() and f.snapshot() == copy.snapshot())
	var removed: Array = f.focus.ai.erased
	assert(f.hp == hp-6 and removed.size() == 2 and removed[0] != removed[1])
	for id in removed: assert(id in available and id not in f.discard)
	assert(Abbot.conserved(f) and Multi.finish(f) and f.register_remaining() == 35)
	# Une seule carte éligible dans la défausse, puis recours à la pioche.
	# Quête, malédiction, cartes épuisées et main sont toutes hors de portée.
	for count in 3:
		f = battle(Abbot.KEY)
		assert(Q.step(f) and f.end_turn())
		f.hand.assign([0])
		f.deck.instances[1].quest = true
		f.discard.assign([1,C.Instance.create(f.deck,Abbot.CURSE)])
		f.deck.instances.back().temporary = true
		f.draw_pile.clear()
		f.exhausted.assign(range(2,10-count))
		if count >= 1: f.discard.append(9)
		if count == 2: f.draw_pile.append(8)
		hp = f.hp
		assert(f.advance_enemy() and f.hp == hp-6)
		assert(f.focus.ai.erased == [9,8].slice(0,count) and Abbot.conserved(f))
	return true

static func fill(f: C, count: int) -> bool:
	for turn in 80:
		if f.focus.ai.erased.size() == count: return true
		f.block = 100
		assert(Q.step(f) and Abbot.conserved(f))
	return false

static func ledger(path: String) -> bool:
	var f := battle(Abbot.KEY)
	assert(fill(f,3) and f.register_remaining() == 35)
	var order: Array = f.focus.ai.erased.duplicate()
	for turn in 12:
		assert(f.intentions().foe_1.intent in ["quill","sentence","correction"])
		f.block = 100
		assert(Q.step(f) and f.focus.ai.erased == order)
	f.enemy_block = 5
	Choir.hit(f,0,5)
	assert(f.register_remaining() == 35)
	Choir.hit(f,0,34)
	assert(f.register_remaining() == 1 and f.focus.ai.erased == order)
	f = Multi.save(f,path.path_join("seuil"))
	f._hit(S.ENEMY,1,S.RETALIATION,S.PLAYER)
	assert(f.hand.back() == order[0] and f.register_remaining() == 35)
	Choir.hit(f,0,41)
	assert(f.hand.back() == order[1] and f.focus.ai.erased == [order[2]])
	assert(f.register_remaining() == 29 and Abbot.conserved(f))
	f = battle(Abbot.KEY)
	assert(fill(f,3))
	order = f.focus.ai.erased.duplicate()
	f.enemy_block = 0
	Choir.hit(f,0,70)
	assert(f.hand.slice(-2) == order.slice(0,2) and f.focus.ai.erased == [order[2]])
	return f.register_remaining() == 35 and Abbot.conserved(f)

# Le cas à une carte déclenche une restitution sur l’impact qui fait passer
# l’Abbé de 88 à 87 PV. L’armure dépend du registre APRÈS la restitution.
static func transition(count: int, path: String, poison := false) -> bool:
	var f := battle(Abbot.KEY)
	var start := f.snapshot().duplicate(true)
	Choir.hit(f,0,53+int(poison) if count == 1 else 87)
	assert(fill(f,2 if count == 1 else count))
	f.enemy_block = 0
	if count == 1:
		Choir.hit(f,0,34-int(poison))
		assert(f.register_remaining() == 1+int(poison))
	assert(f.enemy_hp == 88 and not f.focus.ai.pending)
	Choir.hit(f,0,1)
	var left: Array = f.focus.ai.erased.duplicate()
	assert(f.enemy_hp == 87 and f.focus.ai.pending and left.size() == count+int(poison))
	if poison:
		S.apply(f.enemy_statuses,"poison",1,S.PLAYER)
		left.pop_front()
	var plan := Q.prediction(f)
	assert(plan.intent == "missing_page" and plan.get("block",0) == 6*count)
	f = Multi.save(f,path.path_join("annonce"))
	assert(Q.prediction(f) == plan)
	var hp := f.hp
	assert(f.end_turn() and f.advance_enemy() and f.hp == hp and f.enemy_block == 6*count)
	assert(f.focus.ai.phase == 2 and f.focus.ai.erased.is_empty() and f.focus.ai.progress == 0)
	assert(f.register_remaining() == 0 and f.enemy_statuses.rage.value == 2 and Abbot.conserved(f))
	assert(f.enemy_hp == 87-int(poison))
	for id in left: assert(id in f.discard)
	f = Multi.save(f,path.path_join("dechire"))
	assert(Multi.finish(f) and f.enemy_block == 6*count and Abbot.conserved(f))
	f.restart()
	return f.snapshot() == start

static func devourer(version: int, path: String) -> bool:
	var f := battle("name_devourer",version)
	f.modifiers.add("strength",30-f.stats().strength,"combat","Essai")
	f.modifiers.add("intelligence",29-f.stats().intelligence,"combat","Essai")
	Choir.hit(f,0,24)
	assert(f.focus.ai.theft_loss == (0 if version == 8 else 24))
	assert(Q.step(f) and f.focus.ai.held == 1 and f.stats().strength == 27)
	Choir.hit(f,0,1)
	if version == 7:
		return f.focus.ai.held == 0 and f.focus.ai.theft_loss == 0 and f.stats().strength == 30
	assert(f.focus.ai.held == 1 and f.focus.ai.theft_loss == 1)
	Choir.hit(f,0,23)
	assert(Q.step(f) and Q.step(f) and f.stats().intelligence == 26)
	assert(f.focus.ai.held == 2 and f.focus.ai.theft_loss == 24)
	var copy := Multi.save(f,path.path_join("vols"))
	copy.enemy_block = 4
	Choir.hit(copy,0,4)
	assert(copy.focus.ai.theft_loss == 24)
	Choir.hit(copy,0,8)
	assert(copy.focus.ai.held == 1 and copy.focus.ai.theft_loss == 7)
	assert(copy.stats().strength == 30 and copy.stats().intelligence == 26)
	Choir.hit(copy,0,20)
	assert(copy.focus.ai.held == 0 and copy.focus.ai.theft_loss == 0 and copy.stats().intelligence == 29)
	Choir.hit(copy,0,1)
	assert(copy.focus.ai.theft_loss == 0)
	var defeat := Multi.save(f,path.path_join("defaite"))
	defeat._hit(S.PLAYER,999,S.ATTACK,S.ENEMY)
	assert(defeat.outcome == C.Outcome.DEFEAT and defeat.focus.ai.held == 0 and defeat.focus.ai.theft_loss == 0)
	assert(Q.step(f) and f.enemy_block == 10 and Q.prediction(f).restore and Q.step(f))
	return f.focus.ai.held == 0 and f.focus.ai.theft_loss == 0

# Le poison peut restituer la Force juste avant le second vol. Le joueur voit
# alors la caractéristique réellement menacée, y compris après une reprise.
static func poison_before_theft(path: String) -> bool:
	var f := battle("name_devourer",8,16,2)
	f.modifiers.add("strength",30-f.stats().strength,"combat","Essai")
	f.modifiers.add("intelligence",29-f.stats().intelligence,"combat","Essai")
	assert(Q.step(f) and Q.step(f) and f.focus.ai.held == 1)
	Choir.hit(f,0,24)
	assert(f.stats().strength == 27 and f.stats().intelligence == 29 and f.focus.ai.theft_loss == 24)
	assert(Q.prediction(f).stat == "intelligence")
	S.apply(f.enemy_statuses,"poison",1,S.PLAYER)
	f.enemy_block = 1
	assert(Q.prediction(f).stat == "intelligence")
	f.enemy_block = 0
	var plan := Q.prediction(f)
	var copy := Multi.save(f,path)
	assert(Q.prediction(copy) == plan)
	assert(Q.step(f) and Q.step(copy) and f.snapshot() == copy.snapshot())
	assert(f.focus.ai.held == 1 and f.focus.ai.theft_loss == 0)
	assert(f.stats().strength == 27 and f.stats().intelligence == 29)
	assert(plan.stat == "strength",str("Second vol · Force attendue après restitution, prévision ",plan.stat))
	return true

static func survivors(version: int, path: String) -> bool:
	var f := battle("twins",version)
	Choir.hit(f,1,999)
	assert(f.intentions().foe_1.intent == "rip")
	f = Multi.save(f,path.path_join("scribe"))
	assert(Q.step(f) and f.enemy_statuses.rage.value == 2 and f.enemy_block == 10)
	assert(f.intentions().foe_1.intent == "accuse" and Q.step(f))
	var sentence: Dictionary = f.intentions().foe_1
	assert(sentence.intent == "sentence" and sentence.damage == (14 if version == 8 else 12))
	var hp := f.hp
	assert(Q.step(f) and f.hp == hp-sentence.damage and f.enemy_block == 6)
	f = battle("matron",version)
	Choir.hit(f,0,999)
	Choir.hit(f,2,999)
	assert(f.intentions().foe_2.intent == "mourn")
	f = Multi.save(f,path.path_join("deuil"))
	assert(Q.step(f) and f.enemy_statuses.rage.value == 4)
	var strike: Dictionary = f.intentions().foe_2
	assert(strike.hits == 4 and strike.damage == (6 if version == 8 else 7))
	hp = f.hp
	return Q.step(f) and f.hp == hp-4*strike.damage and f.intentions().foe_2.damage == 16

static func adventure(version: int, path: String) -> bool:
	var j := Routes.summit(Routes.seed_for(Abbot.KEY),version)
	assert(j.travel(Routes.M.END) and j.fight.formation.encounter_version == version)
	var initial := j.fight.snapshot().duplicate(true)
	assert(initial.formation.has("encounter_version") == (version == 8))
	assert(Q.step(j.fight) and Q.step(j.fight) and j.record())
	j = T.reload_run(j,path.path_join("aventure"))
	assert(j.fight.register_remaining() == (35 if version == 8 else 25))
	assert(j.fight.focus.ai.erased.size() == (2 if version == 8 else 1))
	j.fight._hit(S.PLAYER,999,S.ATTACK,S.ENEMY)
	assert(j.record() and j.state.mode == "death" and not j.record())
	var frozen: Dictionary = j.book.document().duplicate(true)
	j.book.replay(j.fight)
	assert(j.fight.snapshot() == initial and Q.step(j.fight) and Q.step(j.fight))
	assert(j.fight.register_remaining() == (35 if version == 8 else 25))
	return not j.record() and j.book.document() == frozen
