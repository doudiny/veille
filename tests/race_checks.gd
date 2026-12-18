extends RefCounted

const Rules = preload("res://src/departure.gd")
const Races = preload("res://src/races.gd")
const Store = preload("res://src/profile_store.gd")
const Combat = preload("res://src/combat.gd")
const EXPECTED = {
	"human": {"charisma": 1}, "elf": {"intelligence": 2, "vitality": -1},
	"dwarf": {"vitality": 2, "luck": -1}, "orc": {"strength": 2, "intelligence": -1},
	"goblin": {"luck": 2, "charisma": -1}, "vampire": {"charisma": 2, "vitality": -1},
	"skeleton": {"luck": 2, "strength": -1}, "revenant": {"vitality": 2, "charisma": -1},
	"werewolf": {"strength": 2, "charisma": -1}, "cursed_blood": {"intelligence": 2, "luck": -1},
}

static func run_checks(directory: String) -> bool:
	var catalog := Races.catalog(Rules.STAT_KEYS)
	assert(catalog.size() == 10 and Races.available(catalog, []).size() == 5)
	var cards := {}
	for id in EXPECTED:
		assert(catalog[id].modifiers == EXPECTED[id])
		assert(catalog[id].initial == (id in ["human", "elf", "dwarf", "orc", "goblin"]))
		assert(not cards.has(catalog[id].card_id))
		cards[catalog[id].card_id] = true
	assert(Races.display_name(catalog, "") == "Race inconnue")
	var all_unlocks := catalog.keys().map(func(id): return "race." + id)
	var all_pairs := {}
	for seed_value in 100:
		for hero in Rules.generate(seed_value, all_unlocks).classes:
			all_pairs[hero.id + "." + hero.race_id] = true
			assert(hero.stats == Races.final_stats(hero.generated_stats, EXPECTED[hero.race_id]))
	assert(all_pairs.size() == 30)
	var store := Store.new(directory.path_join("races"))
	var book := store.load_profile()
	book.profile.unlocks.append("race.vampire")
	assert(store.save(book))
	book = store.load_profile()
	assert(Races.available(catalog, book.profile.unlocks).size() == 6)
	var found := false
	for i in 100:
		var normal := Rules.generate(i)
		var unlocked := Rules.generate(i, book.profile.unlocks)
		for j in 3:
			var h: Dictionary = unlocked.classes[j]
			assert(h.generated_stats == normal.classes[j].generated_stats)
			assert(catalog[h.race_id].initial or h.race_id == "vampire")
			assert(h.race_modifiers == EXPECTED[h.race_id])
			if h.id != "warrior" or h.race_id != "vampire" or found:
				continue
			found = true
			assert(h.stats.vitality == h.generated_stats.vitality - 1)
			assert(h.stats.charisma == h.generated_stats.charisma + 2)
			var run := Rules.start(i, h, unlocked.artifacts[1])
			var fight := Combat.new(run, i)
			assert(book.begin(run, fight))
			assert(fight.play(fight.hand[0]) and book.record(fight))
			assert(fight.end_turn() and book.record(fight))
			# La position et la race survivent à un changement des choix disponibles.
			book.profile.unlocks.clear()
			for reload_index in 2:
				assert(store.save(book))
				book = store.load_profile()
				assert(not store.locked and book.history.size() == 1)
				assert(book.history[0].race_id == "vampire" and book.history[0].stats == h.stats)
				var session := book.resume()
				assert(session.run.hero.generated_stats == h.generated_stats)
				assert(session.run.hero.race_modifiers == h.race_modifiers)
				assert(session.run.hero.stats == h.stats and session.run.max_hp == run.max_hp)
				assert(session.combat.snapshot() == fight.snapshot())
				assert(session.combat.metrics == fight.metrics)
				for card in fight.hand:
					assert(session.combat.preview(card) == fight.preview(card))
	assert(found)
	preload("res://tests/save_checks.gd").clean(store.path)
	return true
