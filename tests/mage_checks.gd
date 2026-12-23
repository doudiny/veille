extends RefCounted

const Combat = preload("res://src/combat.gd")
const Rules = preload("res://src/departure.gd")
const Store = preload("res://src/profile_store.gd")
const Saves = preload("res://tests/save_checks.gd")

# Seules les identités des cibles sont simulées. Aucun nouvel ennemi de production.
class SimulatedTargets extends Combat:
	var alive := ["A", "B"]
	func living_targets() -> Array:
		return alive

static func start(n: int, artifact := 1) -> Dictionary:
	var options := Rules.generate(n)
	return Rules.start(n, options.classes[1], options.artifacts[artifact])

static func fight(n: int) -> Combat:
	return Combat.new(start(n), n)

static func hand(f: Combat, ids: Array) -> void:
	f.hand.assign(ids)
	f.draw_pile.assign(range(10))
	for id in ids:
		f.draw_pile.erase(id)

static func saved(f: Combat, directory: String, scenario := {}) -> Combat:
	var store := Store.new(directory)
	store.scenario = scenario
	var book := store.load_profile()
	var live := Combat.new(f._start, f._seed, f.deck, scenario)
	assert(book.begin(f._start, live))
	live.restore(f.snapshot(), f.metrics)
	assert(book.record(live) and store.save(book))
	var reader := Store.new(directory)
	reader.scenario = scenario
	var loaded := reader.load_profile()
	assert(not reader.locked and not loaded.active.is_empty())
	var other: Combat = loaded.resume(scenario).combat
	if f._start.hero.id == "mage":
		assert(loaded.history.back().class_id == "mage")
		assert(other._start.hero.id == "mage" and other._start.hero.name == "Reliquaire")
	assert(other.snapshot() == f.snapshot() and other.metrics == f.metrics and other.deck == f.deck)
	Saves.clean(store.path)
	return other

static func _starts() -> bool:
	var covered := {}
	for n in range(1,101):
		var f := fight(n)
		assert(f._start.hero.id == "mage" and f._start.hero.name == "Reliquaire")
		var race: String = f._start.hero.race_id
		covered[race] = true
		assert(f.deck.deck_id == "prototype.mage" and f.deck.catalog_version == 3)
		assert(f.deck.instances.size() == 10 and f.hand.size() == (8 if race == "human" else 6))
		assert(f.catalog.order == ["mage.projectile","mage.projectile","mage.projectile",
			"mage.barrier","mage.barrier","mage.barrier","mage.word","mage.explosion","mage.focus"])
		var id: String = Combat.Catalog.revision(2).race_cards[race]
		assert(f.model_for(9) == Combat.Catalog.revision(2).models[id])
		assert(f.passive_id == "mage." + race and not f.effects.effect.is_empty())
		var before := f.snapshot()
		for card in f.hand:
			f.preview(card)
		assert(before == f.snapshot())
		f.restart()
		assert(f.snapshot() == before)
	assert(covered.size() == 5)
	assert(Combat.new(start(16,0),16).hand.size() == 7)
	return true

static func _spells(directory: String) -> bool:
	var f := fight(4)
	assert(f.stats().intelligence == 15)
	assert(f.preview(0).damage == 8 and f.preview(5).block == 6)
	assert(f.preview(6).damage == 7 and f.preview(6).block == 0 and f.preview(7).damage == 16)
	assert(f.play(7) and f.energy == 2 and f.enemy_hp == 38 and 7 not in f.discard)
	assert(f.preview(6).block == 3 and f.play(6) and f.block == 3)
	f.modifiers.add("intelligence",5,"combat","Essai")
	assert(f.spell_preview(7).damage == 18)
	assert(f.steal("intelligence",5,"A","Drain") == 5 and f.spell_preview(7).damage == 16)
	f = saved(f, directory.path_join("paid"))
	f.modifiers.release("A")
	assert(f.spell_preview(7).damage == 18)
	assert(f.end_turn() and f.metrics.damage_taken == 3 and f.enemy_hp == 13)
	assert(f.energy == 3 and f.metrics.cards_played == 2 and f.casting.entries.is_empty())
	assert(f.hand.size() == 5 and f.block == 0)
	f = fight(4)
	f.enemy_hp = 16
	assert(f.play(7))
	var draw := f.draw_pile.duplicate()
	assert(f.end_turn() and f.outcome == Combat.Outcome.VICTORY)
	assert(f.hand.is_empty() and f.draw_pile == draw and f.metrics.kills == 1)
	assert(f.metrics.damage_taken == 6 and not f.end_turn())
	return true

static func _focus(directory: String) -> bool:
	var f := fight(19)
	assert(f.play(7))
	var paid := f.snapshot()
	assert(f.play(8) and f.casting.choice.kind == "accelerate")
	assert(not f.end_turn() and not f.choose_card(0) and not f.play(6))
	assert(f.cancel_choice() and f.snapshot() == paid)
	assert(f.play(8))
	f = saved(f,directory.path_join("acceleration"))
	assert(f.choose_card(7) and not f.choose_card(7))
	assert(f.energy == 2 and f.enemy_hp == 22 and f.preview(6).block == 0)
	assert(f.metrics.cards_played == 2 and f.discard == [8,7])
	for newly_drawn in [true,false]:
		f = fight(16)
		var top: int = f.draw_pile.back()
		assert(f.play(8) and f.hand.size() == 8 and f.hand.back() == top)
		assert(not f.end_turn() and not f.cancel_choice() and not f.choose_card(8))
		f = saved(f,directory.path_join("discard_" + str(newly_drawn)))
		var selected := top if newly_drawn else 0
		assert(f.choose_card(selected) and f.discard == [8,selected])
		assert(f.hand.size() == 7 and f.energy == 3 and f.metrics.cards_played == 1)
	f = fight(16)
	f.discard.assign(f.draw_pile)
	f.draw_pile.clear()
	assert(f.play(8) and f.hand.size() == 8 and 8 not in f.hand and f.choose_card(f.hand.back()))
	return true

static func _passives(directory: String) -> bool:
	var elf := fight(2)
	# Modèles de test hors des données livrées, y compris une incantation lourde.
	var lab := elf.catalog.duplicate(true)
	lab.models["mage.projectile"].cost = 2
	lab.models["mage.explosion"].cost = 2
	elf = Combat.new(start(2), 2, {}, lab)
	assert(elf.preview(0).cost == 1 and elf.play(3) and elf.preview(0).cost == 1)
	assert(elf.play(0) and elf.energy == 1 and elf.preview(1).cost == 2)
	elf = saved(elf,directory.path_join("elf"),lab)
	assert(elf.preview(1).cost == 2 and not elf.play(1))
	var dwarf := Combat.new(start(4),4,{},lab)
	assert(dwarf.play(7) and dwarf.block == 4)
	assert(dwarf.end_turn() and dwarf.block == 0 and dwarf.metrics.damage_taken == 2)
	assert(dwarf.metrics.cards_played == 1)
	dwarf = fight(10)
	assert(dwarf.preview(9).block == 15 and dwarf.play(9) and dwarf.block == 15)
	var orc := fight(15)
	assert(orc.play(3) and orc.play(7) and orc.spell_preview(7).damage == 15)
	assert(orc.end_turn() and orc.enemy_hp == 21)
	orc = fight(15)
	assert(orc.play(7) and orc.play(3) and orc.play(8) and orc.choose_card(7))
	assert(orc.enemy_hp == 23)
	var goblin := fight(19)
	assert(goblin.preview(6).cost == 0 and goblin.effects.discounted == 6)
	var copy := saved(goblin,directory.path_join("goblin"))
	assert(copy.preview(6).discount == 1 and copy.play(6) and copy.energy == 3)
	assert(copy.effects.discounted == null and goblin.play(6))
	assert(copy.end_turn() and goblin.end_turn() and copy.snapshot() == goblin.snapshot())
	assert(copy.effects.discounted in copy.hand and copy.model_for(copy.effects.discounted).cost > 0)
	return true

static func _queue(directory: String) -> bool:
	var lab := Combat.Catalog.starting("mage").duplicate(true)
	lab.models["mage.explosion"].delay = 2
	lab.models["mage.explosion"].cost = 0
	lab.models["mage.explosion"].keywords = ["exhaust"]
	var f := Combat.new(start(4),4,{},lab)
	hand(f,[7,8,0])
	for i in 3:
		f.hand.append(Combat.Instance.create(f.deck,"mage.explosion"))
	f.enemy_hp = 100
	assert(f.play(7) and f.play(10) and f.play(11))
	var before := f.snapshot()
	assert(f.preview(12).reason == "File complète" and not f.play(12) and f.snapshot() == before)
	assert(f.play(8) and f.choose_card(10))
	assert(f.casting.find(10).remaining == 1 and f.casting.find(7).remaining == 2)
	f = saved(f,directory.path_join("three"),lab)
	assert(f.end_turn() and f.exhausted == [10] and f.enemy_hp == 84)
	assert(f.end_turn() and f.exhausted == [10,7,11] and f.enemy_hp == 52)
	assert(f.resolved_hits.map(func(hit): return hit.instance_id) == [7,11])
	assert(f.metrics.cards_played == 4 and f.casting.entries.is_empty())
	assert(Store._valid_combat(f.snapshot(),f.deck.instances))
	return true

static func _targets(directory: String) -> bool:
	var f := SimulatedTargets.new(start(4),4)
	f.hand.append(Combat.Instance.create(f.deck,"mage.explosion"))
	assert(f.play(7) and f.play(10) and f.end_turn())
	assert(f.casting.choice.kind == "target" and f.hand.is_empty() and f.enemy_hp == 38)
	assert(not f.choose_target("gone") and not f.end_turn())
	var other := saved(f,directory.path_join("target"))
	f.restore(other.snapshot(),other.metrics)
	assert(f.choose_target("B") and f.enemy_hp == 22 and f.casting.choice.card == 10)
	assert(f.last_damage.target_id == "B")
	assert(f.choose_target("A") and f.enemy_hp == 6 and f.hand.size() == 5)
	assert(f.metrics.cards_played == 2 and f.energy == 3 and f.last_damage.target_id == "A")
	f = SimulatedTargets.new(start(4),4)
	f.alive = ["A"]
	assert(f.play(7) and f.end_turn() and f.enemy_hp == 22 and f.hand.size() == 5)
	f = SimulatedTargets.new(start(4),4)
	assert(f.play(7))
	f.alive.clear()
	f._begin_turn()
	assert(f.outcome == Combat.Outcome.VICTORY and f.enemy_hp == 38 and f.metrics.damage_dealt == 0)
	return true

static func _validation() -> bool:
	var f := fight(19)
	assert(f.play(7) and f.play(8))
	var state := f.snapshot()
	var queue := f.casting
	assert(queue.valid(state,f.deck,f.catalog))
	for change in [{"remaining":2},{"target":""},{"instance_id":0},{"remaining":0}]:
		var bad := state.duplicate(true)
		bad.casting.entries[0].merge(change,true)
		assert(not queue.valid(bad,f.deck,f.catalog))
	var duplicate := state.duplicate(true)
	duplicate.discard.append(7)
	assert(not Store._valid_combat(duplicate, f.deck.instances))
	state.casting.choice.card = 0
	assert(not queue.valid(state,f.deck,f.catalog))
	return true

static func _history() -> bool:
	var book := Store.Chronicle.new()
	for win in [true,false]:
		var f := fight(4)
		var opening := f.snapshot()
		assert(book.begin(f._start,f))
		while f.outcome == Combat.Outcome.ACTIVE:
			var played := false
			if win:
				for id in f.hand:
					if f.preview(id).attack and f.play(id):
						played = true
						break
			if not played:
				assert(f.end_turn())
			assert(book.record(f))
		assert(book.history.back().class_id == "mage")
		assert(book.history.back().result == ("duel_win" if win else "death"))
		var permanent := JSON.stringify(book.document())
		book.replay(f)
		assert(f.snapshot() == opening and f.play(7) and not book.record(f))
		assert(permanent == JSON.stringify(book.document()))
	assert(book.profile.deaths == 1 and book.profile.duel_wins == 1 and book.profile.victories == 0)
	return true

static func check(directory: String) -> bool:
	assert(_starts() and _spells(directory) and _focus(directory))
	assert(_passives(directory) and _queue(directory) and _targets(directory) and _validation() and _history())
	print("OK / Reliquaire, 100 départs, cinq passifs, incantations, choix, cibles, reprise et revanche")
	return true
