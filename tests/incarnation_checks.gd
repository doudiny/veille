extends SceneTree

const Sheet = preload("res://src/incarnation_sheet.gd")
const Paths = preload("res://tests/path_replays.gd")
const Events = Paths.Cases
const World = Paths.World
const T = Paths.T
const J = Paths.J
const R = J.Relics
const Passives = T.C.Passives

func _initialize() -> void:
	var path := "user://tests/incarnation_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	quit(0 if OS.is_debug_build() and check(path) else 1)

static func check(path: String) -> bool:
	assert(path.begins_with("user://tests/"))
	for hero in 3:
		assert(route(path.path_join(str(hero)),hero))
	assert(dialogue(path.path_join("dialogue")) and history(path.path_join("ancienne")))
	assert(wealth() and modifiers(path.path_join("effets")))
	assert(pending_effects(path.path_join("attente")))
	print("OK / Mon incarnation 3a.8b.1 · trois classes, sources, effets, offres, reprise, revanche et générateurs")
	return true

# Inclure les données hors sauvegarde. Tant que le premier dé du Reliquaire
# n'a pas roulé, son générateur ne figure pas encore dans le document.
static func state_of(j: J) -> Array:
	var data := [j.book.document(),j.run,j.state,j.book.test_mode]
	var f := j.fight
	if f:
		data.append_array([f.snapshot(),f.deck,f.metrics,f.gold,f._rng.state,f._crit_rng.state,
			f.rogue,f.mage.die_rng.state,f.mage.book_rng.state,f.relic_state.activations])
	return data.duplicate(true)

static func sources(sheet: Dictionary, key: String) -> String:
	var labels := PackedStringArray()
	for line in sheet.stats[key].lines:
		assert(line.label is String and line.value is String)
		labels.append(line.label+" "+line.value)
	return " ".join(labels)

static func read(j: J) -> Dictionary:
	var before := state_of(j)
	var out := Sheet.snapshot(j)
	assert(not out.is_empty() and Sheet.snapshot(j) == out)
	assert(state_of(j) == before,str("Consultation · ",j.run.seed," · ",j.state.path))
	var active: bool = j.state.mode == "combat"
	assert(out.hp == (j.fight.hp if active else j.state.hp))
	assert(out.max_hp == (j.fight.max_hp() if active else j.state.max_hp))
	assert(out.gold == (j.fight.gold if active else j.state.gold))
	var expected := j.fight.stats() if active else j.effective_stats()
	assert(out.stats.keys() == T.Rules.STAT_KEYS and out.pending is Array)
	for key in T.Rules.STAT_KEYS:
		var row: Dictionary = out.stats[key]
		assert(row.label == T.Rules.STAT_LABELS[key] and row.value is int and row.value == expected[key],str(key,row,expected))
		assert(not sources(out,key).is_empty())
	var items: Array = j.state.get("relics",[]).duplicate()
	if j.run.artifact.id not in items: items.push_front(j.run.artifact.id)
	assert(out.artifacts.size() == items.size())
	for i in items.size():
		assert(out.artifacts[i].name == R.name_of(items[i]) and out.artifacts[i].text == R.effect(items[i]))
	return out

# Comparer à un second parcours sans consultation. La durée, la main, les
# tirages et le choix final sont identiques même après une reprise entre deux.
static func route(path: String, hero: int) -> bool:
	var j := T.start(2,hero,9)
	var control := T.start(2,hero,9)
	var body: Dictionary = j.run.hero
	var sheet := read(j)
	var passive := Passives.for_hero(body)
	assert(sheet.pending.is_empty())
	assert(sheet.class_id == body.id and sheet["class_name"] == body.name)
	assert(sheet.race_id == body.race_id and sheet.race_name == T.Rules.generate(2).races[body.race_id].name)
	assert(sheet.passive_name == passive.name and Passives.description(passive) in sheet.passive_text)
	for key in T.Rules.STAT_KEYS:
		var detail := sources(sheet,key)
		assert("Tirage du corps" in detail and str(body.generated_stats[key]) in detail,detail)
		var shift: int = body.race_modifiers.get(key,0)
		if shift != 0:
			assert("Peuple" in detail and (("+" if shift > 0 else "−")+str(absi(shift))) in detail,detail)
	j = T.reload_run(j,path.path_join("carte"))
	assert(read(j) == sheet)
	assert(j.travel("1c") and control.travel("1c"))
	var opening := read(j)
	for branch in [j,control]:
		assert(World.Bestiary.step(branch.fight) and branch.record())
	sheet = read(j)
	j = T.reload_run(j,path.path_join("tour"))
	assert(read(j) == sheet and j.fight.snapshot() == control.fight.snapshot())
	var replay := T.reload_run(j,path.path_join("revanche"))
	var original: Dictionary = replay.book.document().duplicate(true)
	replay.book.replay(replay.fight)
	assert(read(replay) == opening and not replay.record() and replay.book.document() == original)
	for branch in [j,control]:
		assert(World.clear_fight(branch) and branch.state.mode == "reward" and branch.visit.loot.paid)
	sheet = read(j)
	j = T.reload_run(j,path.path_join("offre"))
	assert(not j.fight and read(j) == sheet and j.visit == control.visit)
	for branch in [j,control]:
		var offer: String = branch.visit.offers.front()
		assert(branch.reward(offer) and not branch.reward(offer))
	return j.book.document() == control.book.document()

static func dialogue(path: String) -> bool:
	var j := Events.sample("offer",13,2)
	var before: Dictionary = j.visit.duplicate(true)
	var cash: int = j.state.gold
	var sheet := read(j)
	var details := sources(sheet,"charisma")
	var charisma: int = j.run.hero.stats.charisma
	assert(sheet.stats.charisma.value == charisma and j.run.dialogue_bonus == 2)
	assert("Fil d’argent" in details and "dialogue" in details.to_lower() and "+2" in details,details)
	assert(str(charisma+2) in details and charisma+2+j.visit.roll == 13,details)
	# Un autre jet privé et des options différentes ne doivent pas apparaître
	# dans la fiche. Modifier seulement une copie en mémoire.
	var hidden := J.new(T.Store.Chronicle.new(j.book.document().duplicate(true)))
	hidden.resume()
	hidden.visit.roll = 1 if before.roll != 1 else 6
	hidden.visit.inspection_roll = 1 if before.inspection_roll != 1 else 6
	hidden.visit.options.clear()
	hidden.state.world.rooms[T.M.END].base = "invisible"
	assert(read(hidden) == sheet)
	j = T.reload_run(j,path)
	assert(j.visit == before and read(j) == sheet and Events.pick(j,"offer") and not Events.pick(j,"offer"))
	assert(j.visit.success and j.state.gold == cash-10 and "La dernière flamme" in " ".join(read(j).pending))
	# Déclencher sur la victoire suivante avec moins de 25 % des PV.
	j.state.hp = 1
	assert(j.travel(T.M.END) and World.clear_fight(j))
	return "flame_spent" in j.state.facts and j.state.hp == 16 and "La dernière flamme" not in " ".join(read(j).pending)

static func history(path: String) -> bool:
	var j := T.start(2,2,1)
	var entry: Dictionary = j.book.history.back()
	for key in ["generated_stats","passive_id","race_id"]: entry.erase(key)
	j = T.reload_run(j,path)
	var sheet := read(j)
	assert(sheet.race_id == "" and sheet.passive_name == "Aucun passif")
	for key in T.Rules.STAT_KEYS:
		var detail := sources(sheet,key)
		assert(sheet.stats[key].value == entry.stats[key] and "Tirage du corps" not in detail and "Peuple" not in detail,detail)
	return not j.book.history.back().has("generated_stats")

# Soldes de frontière injectés en mémoire, sans enregistrer de gain fictif.
static func wealth() -> bool:
	var j := T.start(2,0,9)
	j.state.relics.append(R.TREASURE)
	for active in [false,true]:
		if active: assert(j.travel("1c"))
		for balance in [99,100,199,200,99]:
			if active: j.fight.gold = balance
			else: j.state.gold = balance
			var sheet := read(j)
			assert(sheet.gold == balance)
			for key in ["dexterity","luck"]:
				assert(sheet.stats[key].value == j.run.hero.stats[key]+floori(balance/100.0))
				if balance >= 100:
					var detail := sources(sheet,key)
					assert(R.name_of(R.TREASURE) in detail and "100 PO" in detail,detail)
	return true

static func modifiers(path: String) -> bool:
	var j := T.start(2,2,9)
	assert(j.travel("1c"))
	var f := j.fight
	var holder: String = f.living_targets().front()
	f.modifiers.add("strength",4,"turn","Impulsion")
	f.modifiers.add("intelligence",2,"combat","Étude")
	f.modifiers.add("dexterity",1,"run","Entraînement")
	assert(f.steal("vitality",2,holder,"Drain") == 2)
	assert(f.exchange("strength","intelligence",holder))
	assert(f.max_hp() == j.state.max_hp-4 and j.record())
	var sheet := read(j)
	var strength := sources(sheet,"strength")
	var wit := sources(sheet,"intelligence")
	assert("Impulsion" in strength and "tour" in strength.to_lower() and "Inversion" in strength,strength)
	assert("Étude" in wit and "combat" in wit.to_lower() and "Inversion" in wit,wit)
	assert("Vol" in sources(sheet,"vitality") and "−2" in sources(sheet,"vitality"))
	assert("Entraînement" in sources(sheet,"dexterity") and "incarnation" in sources(sheet,"dexterity").to_lower())
	j = T.reload_run(j,path)
	assert(read(j) == sheet and World.Bestiary.step(j.fight))
	sheet = read(j)
	assert("Inversion" not in sources(sheet,"intelligence") and "Impulsion" not in sources(sheet,"strength"))
	assert("Étude" in sources(sheet,"intelligence"))
	j.fight.modifiers.release(holder)
	sheet = read(j)
	return "Vol" not in sources(sheet,"vitality") and sheet.max_hp == j.state.max_hp

static func pending_effects(path: String) -> bool:
	var j := T.start(2,2,9)
	# Cas préparé en mémoire. Consommer la ration par une vraie halte.
	var target := ""
	for id in j.state.world.rooms:
		if j.state.world.rooms[id].kind == "rest" and not Paths.route(j,id).is_empty():
			target = id
			break
	assert(not target.is_empty() and Paths.approach(j,target))
	j.state.facts.append("pain")
	assert(j.travel(target) and j.visit.options[0].heal == 38)
	var pending := " ".join(read(j).pending)
	assert("Ration de pain" in pending and "12" in pending and "halte" in pending,pending)
	assert(j.choose(0) and "Ration de pain" not in " ".join(read(j).pending))
	# Un objet réellement acquis, puis son déclenchement au deuxième tour.
	j = T.start(2,2,9)
	var site := Events.room_id(j.state.world,"confessional")
	assert(Paths.approach(j,site) and j.travel(site) and Events.pick(j,"listen"))
	assert(World.clear_fight(j) and R.SEAL in j.state.relics and j.reward(""))
	assert(R.name_of(R.SEAL) in " ".join(read(j).pending))
	assert(Paths.approach(j,T.M.END) and j.travel(T.M.END))
	j = T.reload_run(j,path)
	pending = " ".join(read(j).pending)
	assert(R.name_of(R.SEAL) in pending and "tour 2" in pending.to_lower(),pending)
	assert(World.Bestiary.step(j.fight) and j.fight.turn == 2)
	return R.name_of(R.SEAL) not in " ".join(read(j).pending)
