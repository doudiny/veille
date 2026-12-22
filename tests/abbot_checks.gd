extends RefCounted

const Q = preload("res://tests/bestiary_checks.gd")
const C = Q.C
const S = Q.S
const Multi = Q.Multi
const KEY = "faceless_abbot"
const CURSE = "curse.oblivion"

static func check(path: String) -> bool:
	assert(opening(path) and eligibility() and ledger(path) and threshold(path))
	for hero in 3: assert(oblivion(hero,path.path_join(str(hero))))
	assert(death(path.path_join("mort")))
	print("OK / Abbé · séquence, exclusions, restitution, transformation, choix différé et reprise des trois classes")
	return true

static func conserved(f: C) -> bool:
	var piles: Array = f.hand + f.discard + f.exhausted + f.draw_pile
	piles.append_array(f.focus.ai.erased)
	piles.sort()
	var ids: Array = f.deck.instances.map(func(item): return item.instance_id)
	ids.sort()
	return piles == ids

static func opening(path: String) -> bool:
	var f := Q.battle(KEY,16)
	var plan := Q.prediction(f)
	assert(plan.intent == "read" and plan.block == 12 and f.register_remaining() == 0)
	assert(Q.step(f) and f.enemy_block == 12)
	plan = Q.prediction(f)
	assert(plan.intent == "erase" and plan.erase and plan.damage == 6)
	assert(f.end_turn())
	var before := f.discard.duplicate()
	var copy := Multi.save(f,path.path_join("rature"))
	var hp := f.hp
	assert(f.advance_enemy() and copy.advance_enemy() and f.hp == hp-6)
	assert(f.snapshot() == copy.snapshot() and f.focus.ai.erased.size() == 1)
	var card: int = f.focus.ai.erased[0]
	assert(card in before and card not in f.discard and conserved(f))
	assert(Multi.finish(f) and f.register_remaining() == 25)
	plan = Q.prediction(f)
	assert(plan.intent == "quill" and plan.damage == 3 and plan.hits == 5)
	hp = f.hp
	assert(Q.step(f) and f.hp == hp-15)
	plan = Q.prediction(f)
	assert(plan.intent == "correction" and plan.block == 8 and plan.status == "weakness" and plan.duration == 1)
	assert(Q.step(f) and f.enemy_block == 8 and f.player_statuses.weakness.value == 1)
	return true

# Isoler les piles après la défausse de fin de tour. Aucun tirage de pioche
# ne doit intervenir entre la recherche d’une cible et l’impact à 6.
static func eligibility() -> bool:
	var targets := {}
	for n in range(1,33):
		var f := Q.battle(KEY,n)
		assert(Q.step(f) and f.end_turn())
		f.hand.assign([0])
		f.exhausted.assign([1,2,3,4,5])
		f.draw_pile.assign([6])
		f.discard.assign([7,8,9])
		assert(f.advance_enemy() and f.focus.ai.erased.size() == 1)
		var id: int = f.focus.ai.erased[0]
		assert(id in [7,8,9] and conserved(f))
		targets[id] = true
	assert(targets.size() == 3)
	for fallback in [false,true]:
		var f := Q.battle(KEY,16)
		assert(Q.step(f) and f.end_turn())
		f.hand.assign([0])
		f.exhausted.assign([1,2,3,4,5,6,7])
		f.deck.instances[8].quest = true
		f.draw_pile.clear()
		if fallback: f.draw_pile.append(9)
		else: f.exhausted.append(9)
		f.discard.assign([8,C.Instance.create(f.deck,CURSE)])
		f.deck.instances.back().temporary = true
		var hp := f.hp
		assert(f.advance_enemy() and f.hp == hp-6)
		assert(f.focus.ai.erased == ([9] if fallback else []) and conserved(f))
	return true

# Laisser l’IA jouer normalement jusqu’au troisième effacement. Une armure
# de test évite qu’une partie se termine avant l’observation des poids.
static func full() -> C:
	var f := Q.battle(KEY,16)
	for turn in 80:
		if f.focus.ai.erased.size() == 3: return f
		f.block = 100
		assert(Q.step(f) and conserved(f))
	assert(false,"Trois Ratures attendues")
	return null

static func ledger(path: String) -> bool:
	var f := full()
	var order: Array = f.focus.ai.erased.duplicate()
	var seen := {}
	for turn in 32:
		var plan: Dictionary = f.intentions().foe_1
		assert(plan.intent in ["quill","sentence","correction"])
		if plan.intent == "sentence": assert(plan.damage == 16)
		seen[plan.intent] = true
		f.block = 100
		assert(Q.step(f) and f.focus.ai.erased == order and conserved(f))
	assert(seen.size() == 3 and f.register_remaining() == 25)
	f.enemy_block = 13
	f._hit(S.ENEMY,13,S.CARD,S.PLAYER)
	assert(f.register_remaining() == 25)
	f._hit(S.ENEMY,24,S.CARD,S.PLAYER)
	assert(f.register_remaining() == 1 and order[0] not in f.hand)
	f = Multi.save(f,path.path_join("reste_un"))
	f._hit(S.ENEMY,35,S.RETALIATION,S.PLAYER)
	assert(f.hand.slice(-2) == order.slice(0,2) and f.focus.ai.erased == [order[2]])
	assert(f.focus.ai.progress == 9 and f.register_remaining() == 16 and conserved(f))
	f = Multi.save(f,path.path_join("surplus"))
	f._hit(S.ENEMY,17,S.CARD,S.PLAYER)
	assert(f.hand.back() == order[2] and f.focus.ai.progress == 0 and f.focus.ai.erased.is_empty())
	assert(f.register_remaining() == 0 and conserved(f))
	# Une restitution par Poison est possible alors que la main vient d’être défaussée.
	f = Q.battle(KEY,16)
	assert(Q.step(f) and Q.step(f))
	var erased: int = f.focus.ai.erased[0]
	f._hit(S.ENEMY,24,S.CARD,S.PLAYER)
	S.apply(f.enemy_statuses,"poison",1,S.PLAYER)
	assert(f.end_turn() and f.advance_enemy() and f.hand == [erased])
	var copy := Multi.save(f,path.path_join("poison"))
	assert(Multi.finish(f) and Multi.finish(copy) and f.snapshot() == copy.snapshot() and conserved(copy))
	return true

static func threshold(path: String) -> bool:
	var f := Q.battle(KEY,16)
	f._hit(S.ENEMY,87,S.CARD,S.PLAYER)
	assert(f.enemy_hp == 88 and not f.focus.ai.pending and Q.step(f) and Q.step(f))
	var card: int = f.focus.ai.erased[0]
	assert(f.register_remaining() == 25)
	f._hit(S.ENEMY,1,S.CARD,S.PLAYER)
	assert(f.focus.ai.pending and Q.prediction(f).intent == "missing_page")
	f = Multi.save(f,path.path_join("seuil"))
	var hp := f.hp
	assert(f.end_turn() and f.advance_enemy() and card in f.discard and f.hp == hp)
	assert(f.focus.ai.phase == 2 and f.enemy_statuses.rage.value == 2 and f.register_remaining() == 0)
	f = Multi.save(f,path.path_join("dechire"))
	assert(Multi.finish(f))
	var seen := {}
	for turn in 40:
		assert(f.focus.ai.erased.is_empty() and conserved(f))
		var plan: Dictionary = f.intentions().foe_1
		match plan.intent:
			"ink": assert(plan.damage == 6 and plan.hits == 4)
			"tear": assert(plan.damage == 20)
			"parasites": assert(plan.oblivion == 2)
			"last_correction": assert(plan.block == 10 and plan.status == "vulnerable" and plan.duration == 1)
			_: return false
		seen[plan.intent] = true
		if seen.size() == 4: break
		f.block = 100
		assert(Q.step(f))
		# Isoler les dégâts de base avec Rage pour le contrôle suivant.
		f.player_statuses.clear()
	return seen.size() == 4

# Faire apparaître les deux malédictions via le tirage réel, puis placer l’une
# d’elles au sommet de la pioche pour exercer son choix dans les trois classes.
static func draw_curse(f: C) -> int:
	f._hit(S.ENEMY,88,S.CARD,S.PLAYER)
	assert(Q.step(f))
	for turn in 80:
		if f.focus.ai.intent == "parasites": break
		f.block = 100
		assert(Q.step(f))
	assert(Q.prediction(f).intent == "parasites" and f.end_turn() and f.advance_enemy())
	var curses: Array = f.deck.instances.filter(func(item): return item.card_id == CURSE)
	assert(curses.size() == 2 and curses.all(func(item): return item.temporary and item.instance_id in f.discard))
	var id: int = curses[0].instance_id
	f.discard.erase(id)
	f.draw_pile.append(id)
	assert(Multi.finish(f) and id in f.hand and conserved(f))
	return id

static func oblivion(hero: int, path: String) -> bool:
	var f := Q.battle(KEY,16,hero)
	var deck := f.deck.duplicate(true)
	assert(not C.Catalog.revision(f.deck.catalog_version).models.has(CURSE))
	var id := draw_curse(f)
	var other: int = f.hand[1] if f.hand[0] == id else f.hand[0]
	assert(f.model_for(id).curse and f.preview(id).cost == 0)
	f.energy = 0
	var before := f.snapshot().duplicate(true)
	assert(f.play(id) and f.casting.choice == {"kind":"oblivion","card":id})
	assert(not f.choose_card(id) and not f.choose_card(-1) and not f.end_turn())
	f = Multi.save(f,path.path_join("choix"))
	assert(f.cancel_choice() and f.snapshot() == before and f.play(id))
	var copy := Multi.save(f,path.path_join("confirmer"))
	assert(copy.choose_card(other) and f.choose_card(other) and not copy.choose_card(other))
	assert(copy.snapshot() == f.snapshot() and f.energy == 0 and other in f.discard)
	assert(id in f.exhausted and id not in f.hand and conserved(f))
	f = Multi.save(f,path.path_join("epuise"))
	f._hit(S.ENEMY,999,S.CARD,S.PLAYER)
	assert(f.outcome == C.Outcome.VICTORY and f.deck == deck and conserved(f))
	# Même exemplaire, seul en main. Aucun paiement, aucune sélection prématurée.
	f = Q.battle(KEY,16,hero)
	id = draw_curse(f)
	f.discard.append_array(f.hand)
	f.discard.erase(id)
	f.hand.assign([id])
	before = f.snapshot().duplicate(true)
	assert(not f.preview(id).reason.is_empty() and not f.play(id) and f.snapshot() == before)
	return true

static func death(path: String) -> bool:
	for phase in [1,2]:
		var f := Q.battle(KEY,16)
		var initial := f.snapshot().duplicate(true)
		var disk := Multi.Store.new(path.path_join(str(phase)))
		var book := disk.load_profile()
		assert(book.begin(f._start,f))
		if phase == 1: assert(Q.step(f) and Q.step(f) and f.focus.ai.erased.size() == 1)
		else: assert(draw_curse(f) >= 0)
		assert(book.record(f) and disk.save(book))
		book = disk.load_profile()
		f = book.resume().combat
		f._hit(S.PLAYER,999,S.ATTACK,S.ENEMY)
		assert(f.deck.instances.size() == 10 and f.focus.ai.erased.is_empty() and conserved(f))
		assert(book.record(f) and not book.record(f) and book.profile.deaths == 1)
		var previous := book.document().duplicate(true)
		book.replay(f)
		assert(f.snapshot() == initial and not book.record(f) and book.document() == previous)
	return true
