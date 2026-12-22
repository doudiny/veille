extends SceneTree

const Q = preload("res://tests/bestiary_checks.gd")
const Multi = Q.Multi
const Saves = preload("res://tests/choir_saves.gd")
const Summary = preload("res://src/card_summary.gd")
const C = Q.C
const S = Q.S
const E = Q.E
const LIFE = {"mourner":22,"blind_copyist":30,"choir_knight":52,"dissonant_cantor":34,
	"confessor":40,"headless_saint":56,"matron":54,"name_devourer":88,"scribe":48,"eraser":48}
const TRIALS = ["mourner","blind_copyist","choir_knight","dissonant_cantor","confessor",
	"headless_saint","matron","name_devourer","twins"]
const GROUPS = {"matron":["pit_hound","matron","pit_hound"],"twins":["scribe","eraser"]}
const WEIGHTS = {
	"mourner":[{"sob":60,"despair":40}],
	"dissonant_cantor":[{"war_song":30,"litany":35,"false_note":35}],
	"headless_saint":[{"march":40,"prayer":30,"gaze":30},{"behead":35,"frenzy":40,"blind_march":25}],
	"matron":[{"tend":30,"incite":25,"shelter":25,"hit":20}]
}

func _initialize() -> void:
	var directory := "user://tests/choir_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	quit(0 if OS.is_debug_build() and check(directory) else 1)

static func check(directory: String) -> bool:
	assert(catalog() and voices() and knight() and saint(directory))
	assert(copyist() and devourer(directory) and matron(directory) and twins(directory))
	assert(temporary_curse() and Saves.check(directory))
	print("OK / Bestiaire 3a.2 · dix modèles, neuf rencontres, soutiens, vols, seuils, malédiction et reprises")
	return true

static func catalog() -> bool:
	assert(E.choir == E.read("bestiary_v2") and E.valid_choir(E.choir))
	assert(E.choir.groups.size() == 9 and E.choir.models.size() == 10)
	var bad: Dictionary = E.choir.duplicate(true)
	bad.groups.matron.positions.pop_back()
	assert(not E.valid_choir(bad))
	bad = E.choir.duplicate(true)
	bad.models.confessor.actions.accuse.erase("guilt")
	assert(not E.valid_choir(bad))
	for id in TRIALS:
		assert(E.group(id) == E.choir.groups[id] and E.group(id).positions == GROUPS.get(id,[id]))
		var f := Q.battle(id,5,0)
		var bodies := []
		f.formation.bodies_released.connect(func(actor,count): bodies.append([actor,count]))
		for unit in f.formation.units:
			assert(unit.hp == LIFE.merged(Q.LIFE)[unit.model])
			f.focus = unit
			f._hit(S.ENEMY,999,S.CARD,S.PLAYER)
		assert(f.outcome == C.Outcome.VICTORY and f.metrics.kills == f.formation.units.size())
		var expected: int = 0 if id in ["choir_knight","name_devourer"] else f.formation.units.size()
		assert(bodies.size() == expected and bodies.all(func(pair): return pair[1] == 1),id)
	for id in LIFE:
		assert(E.choir.models[id] == E.models[id] and E.models[id].max_hp == LIFE[id])
		if id not in WEIGHTS: continue
		for phase in WEIGHTS[id].size():
			var observed := {}
			for rule in E.models[id].phases[phase].weighted:
				assert(not observed.has(rule.action))
				observed[rule.action] = rule.weight
			assert(observed == WEIGHTS[id][phase],str(id," ",phase))
	return true

# Les trois classes reçoivent la même carte en combat. Son existence dans la main
# ne doit pas l'ajouter aux modèles permanents, même après plusieurs consultations.
static func temporary_curse() -> bool:
	for hero in 3:
		var f := Q.battle("confessor",16,hero)
		var permanent := C.Catalog.revision(f.deck.catalog_version)
		assert(not permanent.models.has(Saves.GUILT) and f.catalog.models.has(Saves.GUILT))
		var id := Saves.charge(f)
		var before := f.snapshot().duplicate(true)
		var preview := f.preview(id)
		var details := Summary.build(preview,f.model_for(id))
		assert(preview.cost == 1 and details.cost == 1 and details.cost_label == "1")
		assert(details.id == Saves.GUILT and details.source == "Malédiction" and details.rarity == 0)
		assert("−3 PV" in details.value and "fin de tour" in details.hint and not details.disabled)
		assert(f.snapshot() == before and not C.Catalog.revision(f.deck.catalog_version).models.has(Saves.GUILT))
	return true

# Groupes de laboratoire. Les tests de carte s'appuient exclusivement sur les tirages réels.
static func team(models: Array, n := 5) -> C:
	var choices := Multi.Rules.generate(n)
	var run := Multi.Rules.start(n,choices.classes[2],choices.artifacts[1])
	run.formation = models
	return C.new(run,n)

static func hit(f: C, slot: int, amount: int) -> void:
	f.focus = f.formation.units[slot]
	f._hit(S.ENEMY,amount,S.CARD,S.PLAYER)

static func voices() -> bool:
	var f := Q.battle("mourner")
	assert(Q.prediction(f).intent == "lament" and Q.step(f) and f.player_statuses.weakness.value == 1)
	assert(Q.prediction(f).intent == "sob" and Q.prediction(f).damage == 5)
	f = Q.battle("dissonant_cantor")
	assert(Q.prediction(f).intent == "howl" and Q.prediction(f).damage == 12)
	var seen := {}
	for n in range(1,101):
		f = team(["mourner","watcher"],n)
		assert(Q.step(f))
		var plan := Q.prediction(f)
		assert(plan.intent in ["sob","despair"])
		if plan.intent == "despair":
			assert(plan.status == "vulnerable" and plan.duration == 1)
			seen.despair = true
		hit(f,1,999)
		assert(Q.prediction(f).intent == plan.intent and Q.step(f))
		assert(Q.prediction(f).intent == "lament" and Q.step(f) and Q.prediction(f).intent == "sob")
		f = team(["dissonant_cantor","watcher","watcher"],n)
		plan = Q.prediction(f)
		assert(plan.intent in ["war_song","litany","false_note"])
		seen[plan.intent] = true
		if plan.intent == "false_note":
			assert(plan.damage == 8)
		else:
			assert(plan.targets == ["foe_2","foe_3"])
			assert(f.end_turn() and f.advance_enemy())
			assert(f.formation.units[0].statuses.is_empty() and f.formation.units[0].block == 0)
			for slot in [1,2]:
				var ally: Dictionary = f.formation.units[slot]
				if plan.intent == "war_song": assert(ally.statuses.rage.value == 1)
				else: assert(ally.block == 5)
			assert(Multi.finish(f))
			if plan.intent == "war_song": assert(f.formation.units[0].ai.intent != "war_song")
		if seen.size() == 4: break
	assert(seen.has_all(["despair","war_song","litany","false_note"]))
	return true

static func knight() -> bool:
	var f := Q.battle("choir_knight")
	assert(Q.prediction(f).block == 14 and Q.step(f) and f.enemy_block == 14)
	hit(f,0,13)
	assert(f.enemy_block == 1 and not f.enemy_statuses.has("vulnerable"))
	hit(f,0,1)
	assert(f.enemy_hp == 52 and f.enemy_block == 0 and f.enemy_statuses.vulnerable.value == 1)
	assert(Q.prediction(f).damage == 12 and Q.step(f))
	assert(Q.prediction(f).resistance == 1 and Q.step(f))
	assert(f.enemy_block == 8 and f.enemy_statuses.resistance.value == 1)
	var plan := Q.prediction(f)
	assert(plan.intent == "sweep" and plan.hits == 5 and plan.damage == 3)
	var hp := f.hp
	assert(Q.step(f) and hp-f.hp == 15 and not f.enemy_statuses.has("vulnerable"))
	hit(f,0,1)
	assert(not f.enemy_statuses.has("vulnerable"))
	return true

static func saint(directory: String) -> bool:
	var seen := {}
	for n in range(1,101):
		var f := Q.battle("headless_saint",n)
		var plan := Q.prediction(f)
		seen[plan.intent] = true
		match plan.intent:
			"march": assert(plan.damage == 10)
			"prayer": assert(plan.block == 10)
			"gaze": assert(plan.status == "weakness" and plan.duration == 2)
			_: return false
		hit(f,0,27)
		assert(f.enemy_hp == 29 and f.focus.ai.intent == plan.intent)
		hit(f,0,1)
		assert(f.enemy_hp == 28 and f.focus.ai.pending and Q.prediction(f).intent == "command")
		if n == 1: f = Multi.save(f,directory.path_join("saint"))
		assert(Q.step(f) and f.focus.ai.phase == 2 and f.enemy_statuses.rage.value == 2)
		plan = Q.prediction(f)
		seen[plan.intent] = true
		match plan.intent:
			"behead": assert(plan.damage == 17)
			"frenzy": assert(plan.damage == 6 and plan.hits == 3)
			"blind_march": assert(plan.damage == 10 and plan.block == 6)
			_: return false
		if seen.size() == 6: break
	assert(seen.size() == 6)
	# Tuer le Saint pendant le commandement annoncé ou juste après celui-ci.
	# La tête ne produit ni seconde cible ni seconde dépouille.
	for resolved in [false,true]:
		var dying := Q.battle("headless_saint",5,0)
		var bodies := []
		dying.formation.bodies_released.connect(func(actor,count): bodies.append([actor,count]))
		hit(dying,0,28)
		assert(dying.focus.ai.pending)
		if resolved: assert(Q.step(dying) and dying.focus.ai.phase == 2)
		assert(dying.living_targets() == ["foe_1"] and bodies.is_empty())
		hit(dying,0,28)
		assert(dying.outcome == C.Outcome.VICTORY and not dying.focus.ai.pending)
		assert(dying.metrics.kills == 1 and bodies == [["foe_1",1]] and not dying.advance_enemy())
	return true

static func copyist() -> bool:
	var seen := {}
	for n in range(1,33):
		var tie := Q.battle("blind_copyist",n)
		tie._start.hero.stats.strength = 30
		tie._start.hero.stats.intelligence = 30
		var plan := Q.prediction(tie)
		assert(plan.steal == 3 and plan.stat in ["strength","intelligence"])
		seen[plan.stat] = true
		assert(Q.step(tie) and tie.stats()[plan.stat] == 27)
		tie.restart()
		assert(Q.prediction(tie).stat == plan.stat)
	assert(seen.size() == 2)
	var f := Q.battle("blind_copyist")
	var before := f.stats()
	var first := Q.prediction(f)
	assert(before[first.stat] == before.values().max() and Q.step(f))
	assert(f.stats()[first.stat] == before[first.stat]-3 and Q.prediction(f).damage == 7)
	assert(Q.step(f) and Q.prediction(f).status == "weakness" and Q.step(f))
	assert(f.player_statuses.weakness.value == 1 and Q.prediction(f).damage == 11 and Q.step(f))
	assert(f.focus.ai.held == 1 and f.stats()[first.stat] == before[first.stat]-3)
	# Deux bénéficiaires distincts recalculent le meilleur score au moment de leur action.
	f = team(["blind_copyist","blind_copyist","watcher"])
	f.modifiers.add("vitality",30-f.stats().vitality,"combat","Réserve")
	f.modifiers.add("intelligence",29-f.stats().intelligence,"combat","Savoir")
	var cap := f.max_hp()
	var reserve := f.modifiers.temporary_hp()
	var plans := f.intentions()
	assert(plans.foe_1.stat == "vitality" and plans.foe_2.stat == "intelligence")
	assert(f.end_turn() and f.advance_enemy() and f.advance_enemy())
	assert(f.stats().vitality == 27 and f.stats().intelligence == 26)
	assert(f.hp == cap-6 and f.max_hp() == cap-6 and f.modifiers.temporary_hp() == reserve)
	hit(f,0,999)
	assert(f.stats().vitality == 30 and f.stats().intelligence == 26)
	assert(f.max_hp() == cap and f.hp == cap-6 and f.modifiers.temporary_hp() == reserve)
	hit(f,1,999)
	assert(f.stats().intelligence == 29 and f.hp == cap-6)
	return true

static func devourer(directory: String) -> bool:
	var f := Q.battle("name_devourer")
	f.modifiers.add("strength",30-f.stats().strength,"combat","Essai")
	f.modifiers.add("intelligence",29-f.stats().intelligence,"combat","Essai")
	assert(Q.prediction(f).stat == "strength" and Q.step(f) and f.stats().strength == 27)
	assert(Q.prediction(f).damage == 12 and Q.step(f))
	assert(Q.prediction(f).stat == "intelligence" and Q.step(f) and f.stats().intelligence == 26)
	hit(f,0,24)
	assert(f.focus.ai.theft_loss == 24 and f.focus.ai.held == 2)
	var copy := Multi.save(f,directory.path_join("oldest"))
	hit(copy,0,8)
	assert(copy.focus.ai.theft_loss == 7 and copy.focus.ai.held == 1)
	assert(copy.stats().strength == 30 and copy.stats().intelligence == 26)
	hit(copy,0,18)
	assert(copy.focus.ai.held == 0 and copy.focus.ai.theft_loss == 0 and copy.stats().intelligence == 29)
	assert(Q.prediction(f).block == 10 and Q.step(f) and f.enemy_block == 10)
	hit(f,0,10)
	assert(f.focus.ai.theft_loss == 24 and f.focus.ai.held == 2)
	var plan := Q.prediction(f)
	assert(plan.restore and plan.damage == 18 and Q.step(f))
	assert(f.focus.ai.held == 0 and f.stats().strength == 30 and f.stats().intelligence == 29)
	return true

static func matron(directory: String) -> bool:
	var seen := {}
	for n in range(1,101):
		var f := Q.battle("matron",n)
		var plan: Dictionary = f.intentions().foe_2
		assert(plan.intent in ["incite","shelter","hit"])
		seen[plan.intent] = true
		if plan.intent == "hit": assert(plan.damage == 9)
		else: assert(plan.targets == ["foe_1","foe_3"])
		hit(f,0,6)
		hit(f,2,3)
		assert(f.end_turn() and f.advance_enemy() and f.advance_enemy())
		if plan.intent == "shelter" and not seen.has("saved"):
			f = Multi.save(f,directory.path_join("dogs"))
			seen.saved = true
		assert(Multi.finish(f))
		var dogs := [f.formation.units[0],f.formation.units[2]]
		if plan.intent == "shelter":
			assert(dogs[0].block == 7 and dogs[1].block == 7 and f.formation.units[1].block == 0)
		if f.formation.units[1].ai.intent == "tend":
			assert(Q.step(f) and dogs[0].hp == 19 and dogs[1].hp == 20)
			seen.tend = true
		if plan.intent == "incite":
			assert(f.formation.units[1].ai.intent != "incite")
			assert(dogs[0].statuses.rage.value == 1 and dogs[1].statuses.rage.value == 1)
			S.apply(dogs[0].statuses,"rage",2,S.ENEMY)
			hit(f,1,999)
			assert(dogs[0].statuses.rage.value == 2 and not dogs[1].statuses.has("rage"))
		if seen.size() == 5: break
	assert(seen.has_all(["saved","incite","hit","shelter","tend"]))
	var solo := Q.battle("matron")
	hit(solo,0,999)
	assert(solo.formation.units[1].statuses.rage.value == 2)
	hit(solo,2,999)
	assert(solo.intentions().foe_2.intent == "mourn")
	solo = Multi.save(solo,directory.path_join("mourning"))
	assert(Q.step(solo) and solo.focus.ai.phase == 2 and solo.enemy_statuses.rage.value == 4)
	var strike: Dictionary = solo.intentions().foe_2
	assert(strike.damage == 7 and strike.hits == 4)
	solo.block = 28
	assert(Q.step(solo) and solo.intentions().foe_2.damage == 16 and Q.step(solo))
	assert(solo.intentions().foe_2.block == 8 and Q.step(solo) and solo.enemy_block == 8)
	assert(solo.living_targets() == ["foe_2"] and solo.intentions().foe_2.intent == "flurry")
	return true

static func twins(directory: String) -> bool:
	var f := Q.battle("twins")
	assert(f.intentions().foe_1.guilt and f.intentions().foe_2.damage == 9 and Q.step(f))
	var plans := f.intentions()
	assert(plans.foe_1.block == 7 and plans.foe_2.steal == 2)
	var stat: String = plans.foe_2.stat
	var original: int = f.stats()[stat]
	assert(Q.step(f) and f.stats()[stat] == original-2)
	assert(f.formation.units.all(func(u): return u.block == 7))
	assert(f.intentions().foe_1.damage == 8 and f.intentions().foe_2.damage == 3 and f.intentions().foe_2.hits == 4)
	for survivor in 2:
		var copy := Multi.save(f,directory.path_join("twins_%d" % survivor))
		hit(copy,1-survivor,999)
		var id: String = copy.living_targets().front()
		if survivor == 0: assert(copy.stats()[stat] == original)
		assert(copy.intentions()[id].intent == "rip")
		copy = Multi.save(copy,directory.path_join("rip_%d" % survivor))
		assert(Q.step(copy) and copy.focus.ai.phase == 2 and copy.enemy_block == 10)
		assert(copy.enemy_statuses.rage.value == 2)
		var cycle := [["accuse",0,1,0],["sentence",12,1,6],["finish",16,1,0]] if survivor == 0 else [
			["cleave",14,1,0],["slash",5,4,0],["advance",10,1,8]]
		for row in cycle:
			var plan: Dictionary = copy.intentions()[id]
			assert(plan.intent == row[0] and plan.get("damage",0) == row[1] and plan.get("hits",1) == row[2])
			copy.block = 40
			assert(Q.step(copy) and copy.enemy_block == row[3] and copy.living_targets() == [id])
		assert(copy.intentions()[id].intent == cycle[0][0])
	hit(f,0,999)
	hit(f,1,999)
	assert(f.outcome == C.Outcome.VICTORY and f.formation.units.all(func(u): return u.ai.phase == 1 and not u.ai.pending))
	return true
