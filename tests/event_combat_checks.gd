extends RefCounted

const Q = preload("res://tests/bestiary_checks.gd")
const C = Q.C
const S = Q.S
const Multi = Q.Multi
const Mage = preload("res://tests/mage_general_checks.gd")
const Warrior = preload("res://tests/general_checks.gd")
const Integrity = preload("res://tests/bestiary_save_checks.gd")
const LIFE = {"drowned_bell":58,"faceless_brother":64,"last_faithful":76}

static func check(directory: String) -> bool:
	assert(catalog(directory))
	assert(cycles(directory) and listening(directory) and spells())
	assert(brother(directory) and gold(directory) and faithful(directory))
	print("OK / Bestiaire 3a.3 · trois coups, contres, trois imitations, restitution, Rage et reprises")
	return true

static func catalog(directory: String) -> bool:
	assert(Q.E.valid_events(Q.E.events) and Q.E.events == Q.E.read("bestiary_v3"))
	assert(Q.E.events.models.size() == LIFE.size() and Q.E.events.groups.size() == LIFE.size())
	for key in LIFE:
		assert(Q.E.trials[key] == Q.E.events.groups[key] and Q.E.group(key).positions == [key])
		var f := Q.battle(key,5,0)
		assert(f.enemy_hp == LIFE[key] and f.focus.model == key)
		var bodies := []
		f.formation.bodies_released.connect(func(actor,count): bodies.append([actor,count]))
		f._hit(S.ENEMY,999,S.CARD,S.PLAYER)
		assert(f.outcome == C.Outcome.VICTORY and bodies == [["foe_1",1]])
	for row in [["drowned_bell","refluxes",4],["faceless_brother","stolen_gold",-1],["last_faithful","phase_start",2]]:
		assert(Integrity.invalid(Q.battle(row[0]),"ai",row[1],row[2],directory.path_join(row[0])))
	return true

static func cycles(directory: String) -> bool:
	for hero in 3:
		var f := Q.battle("drowned_bell",16,hero)
		for i in 4:
			var plan := Q.prediction(f)
			assert(plan.intent == "flow" and plan.damage == [6,7,9,11][i])
			f.block = 40
			assert(Q.step(f) and f.player_statuses.weakness.value == 1)
			assert(Q.prediction(f).intent == "inhale" and Q.step(f) and f.enemy_block == 8)
			assert(not f.player_statuses.has("weakness"))
			plan = Q.prediction(f)
			assert(plan.intent == "toll" and plan.hits == 4 and plan.damage*4 == [12,16,24,32][i])
			f.block = 40
			assert(Q.step(f))
			plan = Q.prediction(f)
			assert(plan.intent == "reflux" and plan.block == 6 and plan.rage == (1 if i == 0 else 2))
			assert(Q.step(f) and f.enemy_block == 6 and f.focus.ai.refluxes == i+1)
			assert(f.enemy_statuses.rage.value == 1+i*2)
			if i == 1: f = Multi.save(f,directory.path_join("rage_"+str(hero)))
	return true

# Isoler la décision sans ajouter de cartes au deck. Les trois coups suivants
# passent bien par play(), y compris les dégâts absorbés par l’armure.
static func ready_attacks(f: C) -> void:
	for id in [0,1,2]:
		if id in f.hand: continue
		f.discard.erase(id)
		f.draw_pile.erase(id)
		f.hand.append(id)

static func listening(directory: String) -> bool:
	var f := Warrior.battle(["c01","c06","c06","c06","c06","c12"],["drowned_bell"])
	assert(f.play(10) and f.focus.ai.knocks == 0)
	f.enemy_block = 8
	assert(f.play(11) and f.enemy_hp == 58 and f.focus.ai.knocks == 1)
	assert(f.play(12) and f.play(13) and Q.prediction(f).intent == "listen")
	assert(f.play(15) and Q.prediction(f).intent == "listen" and not f.heard_knocks())
	assert(f.play(14) and Q.prediction(f).intent == "flow" and Q.step(f))
	assert(not f.heard_knocks() and f.focus.ai.knocks == 0)
	# Une quatrième attaque annulait l'écoute, donc la seconde tentative reste possible.
	ready_attacks(f)
	assert(f.play(0) and f.play(1) and f.play(2) and Q.step(f))
	assert(f.heard_knocks() and f.enemy_block == 0 and Q.prediction(f).intent == "toll")
	for hero in 3:
		f = Q.battle("drowned_bell",16,hero)
		assert(Q.step(f) and Q.step(f) and Q.step(f))
		assert(Q.prediction(f).intent == "reflux")
		ready_attacks(f)
		assert(f.play(0) and f.play(1))
		f = Multi.save(f,directory.path_join("deux_"+str(hero)))
		assert(f.focus.ai.knocks == 2 and f.play(2) and Q.prediction(f).intent == "listen")
		f = Multi.save(f,directory.path_join("trois_"+str(hero)))
		assert(not f.heard_knocks() and f.end_turn() and f.advance_enemy())
		assert(f.enemy_block == 0 and f.focus.ai.refluxes == 0 and not f.enemy_statuses.has("rage"))
		f = Multi.save(f,directory.path_join("ecoute_"+str(hero)))
		assert(Multi.finish(f) and f.heard_knocks())
		assert(Q.prediction(f).intent == "flow" and Q.step(f))
		f.enemy_block = 40 # Les coups supplémentaires ne doivent pas achever le Sonneur.
		ready_attacks(f)
		assert(f.play(0) and f.play(1) and f.play(2) and Q.prediction(f).intent == "inhale")
		assert(Q.step(f) and Q.step(f) and Q.prediction(f).rage == 1 and Q.step(f))
		assert(f.enemy_statuses.rage.value == 1 and f.focus.ai.refluxes == 1)
		f.restart()
		assert(not f.heard_knocks() and f.focus.ai.refluxes == 0 and Q.prediction(f).intent == "flow")
	return true

static func spells() -> bool:
	var f := Mage.battle(["c04","c07"],["drowned_bell"])
	assert(f.play(10) and f.resolved_hits.size() == 3 and f.focus.ai.knocks == 1)
	assert(f.play(11) and f.focus.ai.knocks == 2)
	for source in [S.RETALIATION,S.POISON,S.RELIC]:
		f._hit(S.ENEMY,1,source,S.PLAYER)
	assert(Q.prediction(f).intent == "flow" and f.focus.ai.knocks == 2)
	f = Mage.battle(["c08"],["drowned_bell"])
	assert(f.play(10) and f.choose_card(1) and f.focus.ai.knocks == 0)
	assert(Q.step(f) and f.enemy_hp < 58 and f.focus.ai.knocks == 1)
	return true

static func brother(directory: String) -> bool:
	for reduced in [false,true]:
		var f := Q.battle("faceless_brother")
		f.configure_event({"reduced_theft":reduced})
		f.modifiers.add("vitality",30-f.stats().vitality,"combat","Réserve")
		var loss := 1 if reduced else 3
		var cap := f.max_hp()
		var reserve := f.modifiers.temporary_hp()
		var plan := Q.prediction(f)
		assert(plan.intent == "confess" and plan.stat == "vitality" and plan.steal == loss)
		assert(Q.step(f) and f.max_hp() == cap-2*loss and f.modifiers.temporary_hp() == reserve)
		assert(Q.prediction(f).damage == 10 and Q.step(f))
		assert(Q.prediction(f).guilt and f.end_turn() and f.advance_enemy())
		assert(f.deck.instances.back().card_id == "curse.guilt" and f.deck.instances.back().temporary)
		assert(f.deck.instances.back().instance_id in f.discard and Multi.finish(f))
		assert(Q.prediction(f).intent == "absolve" and Q.prediction(f).cleanse)
		for key in ["contract","poison","weakness","vulnerable"]:
			S.apply(f.enemy_statuses,key,2,S.PLAYER)
		assert(Q.step(f) and not S.negative(f.enemy_statuses) and f.enemy_block == 10)
		assert(f.stats().vitality == 30-loss and Q.prediction(f).intent == "judgement")
		var hp := f.hp
		f._hit(S.ENEMY,999,S.CARD,S.PLAYER)
		assert(f.outcome == C.Outcome.VICTORY and f.max_hp() == cap and f.hp == hp)
	for hero in 3:
		var f := Q.battle("faceless_brother",16,hero)
		var initial := f.stats()
		var opening := Q.prediction(f)
		assert(Q.step(f) and Q.step(f) and Q.step(f))
		f = Multi.save(f,directory.path_join("absolution_"+str(hero)))
		S.apply(f.enemy_statuses,"contract",2,S.PLAYER)
		f._hit(S.ENEMY,31,S.CARD,S.PLAYER)
		assert(Q.prediction(f).intent == "absolve" and f.enemy_hp == 33)
		f._hit(S.ENEMY,1,S.CARD,S.PLAYER)
		assert(Q.prediction(f).intent == "imitate" and f.focus.ai.pending)
		f = Multi.save(f,directory.path_join("visage_"+str(hero)))
		assert(Q.step(f) and f.focus.ai.phase == 2 and f.enemy_statuses.has("contract"))
		assert(f.stats()[opening.stat] == initial[opening.stat]-3 and f.enemy_block == 0)
		var attack := Q.prediction(f)
		assert(attack.intent == ["rogue","mage","warrior"][hero] and f.focus.ai.mimic == attack.intent)
		assert(attack.hits == [1,5,1][hero] and attack.damage == [9,3,12][hero])
		assert(Q.step(f) and f.enemy_block == [0,0,6][hero])
		assert(Q.prediction(f).intent == "defend" and Q.step(f) and f.enemy_block == 8)
		assert(Q.prediction(f).intent == attack.intent)
	return true

static func gold(directory: String) -> bool:
	var f := Q.battle("faceless_brother",9,0)
	f.gold = 16
	f._hit(S.ENEMY,32,S.CARD,S.PLAYER)
	assert(Q.step(f) and Q.prediction(f).steal_gold == 10)
	f.block = 9
	assert(Q.step(f) and f.gold == 16 and Q.step(f))
	f.block = 8
	assert(Q.step(f) and f.gold == 6 and f.focus.ai.stolen_gold == 10 and Q.step(f))
	assert(Q.prediction(f).steal_gold == 6 and Q.step(f))
	f = Multi.save(f,directory.path_join("larcin"))
	assert(f.focus.ai.stolen_gold == 16 and f.gold == 0)
	f._hit(S.ENEMY,999,S.CARD,S.PLAYER)
	assert(f.gold == 16 and f.outcome == C.Outcome.VICTORY)
	f._hit(S.ENEMY,999,S.CARD,S.PLAYER)
	assert(f.gold == 16)
	f = Q.battle("faceless_brother",9,0)
	f.gold = 14
	f.modifiers.add("vitality",5,"combat","Réserve")
	f._hit(S.ENEMY,32,S.CARD,S.PLAYER)
	assert(Q.step(f) and Q.step(f) and f.gold == 14 and f.modifiers.temporary_hp() == 1)
	return true

static func faithful(directory: String) -> bool:
	var seen := {}
	var weights := [{"rampart":35,"lance":40,"prayer":25},{"despair":50,"frenzy":30,"oath":20}]
	for phase in 2:
		var observed := {}
		for row in Q.E.models.last_faithful.phases[phase].weighted:
			observed[row.action] = row.weight
		assert(observed == weights[phase])
	for n in range(1,65):
		var f := Q.battle("last_faithful",n)
		var first := f.intentions().foe_1 as Dictionary
		assert(first.intent in ["lance","rampart"])
		seen[first.intent] = true
		assert((first.intent == "lance" and first.damage == 12) or (first.intent == "rampart" and first.block == 12))
		f._hit(S.ENEMY,1,S.CARD,S.PLAYER)
		assert(Q.step(f))
		var next := f.intentions().foe_1 as Dictionary
		if next.intent == "prayer":
			assert(next.heal == 6 and Q.step(f) and f.enemy_hp == 76)
			assert(f.intentions().foe_1.intent != "prayer")
			seen.prayer = true
		f = Q.battle("last_faithful",n)
		f._hit(S.ENEMY,37,S.CARD,S.PLAYER)
		assert(f.enemy_hp == 39 and f.focus.ai.intent == first.intent)
		f._hit(S.ENEMY,1,S.CARD,S.PLAYER)
		assert(f.focus.ai.pending and Q.prediction(f).intent == "extinguish")
		if n == 1: f = Multi.save(f,directory.path_join("flamme"))
		assert(Q.step(f) and f.focus.ai.phase == 2 and f.enemy_statuses.rage.value == 3)
		var plan := Q.prediction(f)
		seen[plan.intent] = true
		match plan.intent:
			"despair": assert(plan.damage == 15)
			"frenzy": assert(plan.hits == 3 and plan.damage == 6)
			"oath": assert(plan.damage == 11 and plan.block == 8)
			_: return false
	assert(seen.has_all(["lance","rampart","prayer","despair","frenzy","oath"]))
	return true
