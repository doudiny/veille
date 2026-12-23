extends RefCounted

const Cases = preload("res://tests/unlock_cases.gd")
const P = Cases.P
const T = P.T
const C = Cases.C
const U = Cases.U
const Book = Cases.Book
const J = Cases.J
const R = J.Rewards
const Loot = Cases.Loot

static func check(dir: String) -> bool:
	assert(legacy(dir.path_join("avant")))
	assert(legacy_discount(dir.path_join("remise")))
	assert(locked(dir.path_join("verrous")))
	for id in P.CLASSES:
		var book := Cases.campaign(id,16)
		assert(receipts(book,id,dir.path_join(id)))
		assert(acquire(book,id,dir.path_join(id)))
	return true

# Chercher une vraie offre dans la salle 1c, sans modifier le tirage de salle.
static func seed_for(book: Book, id: String, wanted: String, content: Dictionary) -> int:
	var service := R.new(Cases.catalog(id,content),id)
	for n in range(1,2501):
		var options := P.Rules.generate_progression(n,book.profile)
		var hero: Dictionary = options.classes.filter(func(h): return h.id == id).front()
		var drop := service.generate(n,1,"1c","ordinary",hero.stats.luck,["watcher"],[],true,content)
		if drop.slots.any(func(slot): return slot.id == wanted): return n
	assert(false,wanted)
	return -1

# Une partie démarrée en 3a.5c.1 possède progression et custom_seed mais
# aucun instantané de contenu. Préserver une offre qui serait verrouillée.
static func legacy(dir: String) -> bool:
	var book := Book.new()
	var key := "warrior.c06"
	var n := seed_for(book,"warrior",key,{})
	var j := P.begin_run(book,"warrior",n)
	j.state.erase("content")
	j.run.erase("content")
	book.history.back().erase("content")
	j = T.reload_run(j,dir.path_join("avant_combat"))
	assert(j.travel("1c") and j.fight.catalog.general.size() == 24)
	assert(Loot.World.clear_fight(j) and key in j.visit.offers)
	var offer := j.visit.duplicate(true)
	j = T.reload_run(j,dir.path_join("offre"))
	assert(j.visit == offer and j.reward(key) and not j.reward(key))
	j = T.reload_run(j,dir.path_join("choix"))
	assert(j.book.active.deck.instances.back().card_id == key and j.book.abandon())
	assert(j.book.profile.class_xp.warrior == 5)
	var saved: Dictionary = j.book.history.back().duplicate(true)
	assert(not saved.has("content") and saved.experience.get("rewards",[]).is_empty())
	j = P.begin_run(j.book)
	assert(j.travel("1c") and j.fight.catalog.general.size() == 18)
	j = T.reload_run(j,dir.path_join("suivant"))
	assert(j.book.history.front() == saved and j.book.abandon())
	print("Migration 3a.5c.1 · offre conservée en 1c, graine ",n)
	return P.Saves.closed(j.book,dir.path_join("mixte"))

# Ancien Reliquaire gobelin. La remise subsistait dans la défausse pendant
# l'action ennemie. Conserver le document et la retirer du combat repris.
static func legacy_discount(dir: String) -> bool:
	var book := Cases.campaign("mage",1)
	for entry in book.history:
		entry.erase("content")
		entry.experience.erase("rewards")
	var j := P.begin_run(book,"mage",60)
	j.state.erase("content")
	j.run.erase("content")
	book.history.back().erase("content")
	assert(j.travel("1c") and j.fight.passive_id == "mage.goblin")
	var discounted = j.fight.effects.discounted
	assert(discounted != null and discounted in j.fight.hand)
	var player := book.document().duplicate(true)
	player.active.combat.hand.erase(discounted)
	player.active.combat.discard.append(discounted)
	assert(P.Saves.rejected(player,dir.path_join("phase_joueur")))
	assert(j.fight.end_turn() and j.record() and j.fight.effects.discounted == null)
	assert(j.fight.formation.phase and discounted in j.fight.discard)
	var draw := book.document().duplicate(true)
	draw.active.combat.passive_state.discounted = draw.active.combat.draw_pile.front()
	assert(P.Saves.rejected(draw,dir.path_join("pioche")))
	var old := book.document().duplicate(true)
	old.active.combat.passive_state.discounted = discounted
	var disk := T.Store.new(dir.path_join("archive"))
	assert(disk.save(Book.new(old)))
	var copy := disk.load_profile()
	assert(not disk.locked and copy.document() == old,disk.notice)
	var restored := J.new(copy)
	restored.resume()
	assert(restored.fight.effects.discounted == null and restored.fight.snapshot() == j.fight.snapshot())
	assert(copy.document() == old)
	for attempt in [j,restored]:
		while attempt.fight.formation.phase:
			assert(attempt.fight.advance_enemy() and attempt.record())
	assert(j.fight.turn == 2 and j.fight.snapshot() == restored.fight.snapshot())
	return book.document() == copy.document()

static func locked(dir: String) -> bool:
	var j := P.begin_run(Book.new(),"warrior",2,true)
	assert(j.travel("1c") and j.fight.catalog.general.size() == 18)
	var low := U.snapshot(j.book.profile,"warrior")
	assert(j.state.content == low and j.book.history.back().content == low)
	assert(Loot.World.clear_fight(j))
	j = T.reload_run(j,dir.path_join("graine"))
	var doc: Dictionary = j.book.document().duplicate(true)
	doc.active.journey.content = U.snapshot(Cases.profile(10),"warrior")
	assert(P.Saves.rejected(doc,dir.path_join("acces")))
	doc = j.book.document().duplicate(true)
	doc.active.journey.content = U.snapshot(Cases.profile(10),"warrior")
	doc.history.back().content = doc.active.journey.content.duplicate()
	assert(P.Saves.rejected(doc,dir.path_join("niveau")))
	doc = j.book.document().duplicate(true)
	var pending: Dictionary = doc.active.journey.visits["1c"]
	var slot: Dictionary = pending.loot.slots[0]
	var forbidden: String = ["warrior.c06","warrior.r03","warrior.l05"][slot.rank]
	pending.offers[0] = forbidden
	slot.id = forbidden
	assert(P.Saves.rejected(doc,dir.path_join("offre")))
	assert(not j.reward(forbidden) and j.reward(""))
	doc = j.book.document().duplicate(true)
	C.Instance.create(doc.active.deck,"warrior.c06")
	assert(P.Saves.rejected(doc,dir.path_join("deck")))
	assert(j.book.abandon() and not j.book.history.back().has("experience"))
	assert(j.book.profile.class_xp.warrior == 0)
	var boss := Cases.win(Book.new(),"warrior")
	doc = boss.book.document().duplicate(true)
	doc.active.journey.visits[T.M.END].loot.boss_offers[0] = {"relic":"watch_gauntlet"}
	assert(P.Saves.rejected(doc,dir.path_join("don")))
	return true

# Seize victoires abrégées par classe. Les trois dernières traversées
# encadrent le dernier déblocage, aucune sélection de voie au niveau 6 ou 9.
static func receipts(book: Book, id: String, dir: String) -> bool:
	var previous := 0
	for entry in book.history:
		if entry.class_id != id: continue
		var expected := []
		for rank in range(2,11):
			var threshold: int = P.THRESHOLDS[rank-1]
			if previous < threshold and threshold <= previous+100:
				expected.append_array(Cases.rewards(id,rank))
		assert(entry.experience.before == previous and entry.experience.after == previous+100)
		assert(entry.experience.get("rewards",[]) == expected,str(id,previous))
		assert(entry.content.level == P.XP.level(previous))
		previous += 100
	assert(previous == 1600)
	for change in ["manquant","double","classe","niveau"]:
		var doc := book.document().duplicate(true)
		var xp: Dictionary = doc.history.back().experience
		match change:
			"manquant": xp.erase("rewards")
			"double": xp.rewards.append(xp.rewards.front().duplicate())
			"classe": xp.rewards.front().id = "mage.l07" if id != "mage" else "rogue.l10"
			"niveau": xp.rewards.front().level = 9
		assert(P.Saves.rejected(doc,dir.path_join(change)))
	return P.Saves.closed(book,dir.path_join("maitrise"))

# Obtenir la nouvelle légendaire par un vrai choix, puis la jouer après
# relecture. Seul l'ordre de la main en 2c est aménagé pour isoler l'effet.
static func acquire(book: Book, id: String, dir: String) -> bool:
	var key: String = Cases.rewards(id,10)[0].id
	var content := U.snapshot(book.profile,id)
	var n := seed_for(book,id,key,content)
	var j := P.begin_run(book,id,n)
	assert(j.state.content == content and j.state.relics.is_empty())
	var fixed := C.Instance.initial(C.Catalog.starting(id),j.run.hero.race_id)
	assert(book.active.deck == fixed and j.travel("1c"))
	assert(j.fight.catalog.models.has(key) and Loot.World.clear_fight(j))
	var frozen := j.visit.duplicate(true)
	j = T.reload_run(j,dir.path_join("offre"))
	assert(j.visit == frozen and key in j.visit.offers and j.reward(key) and not j.reward(key))
	j = T.reload_run(j,dir.path_join("choix"))
	assert(j.book.active.deck.instances.size() == 11 and j.travel("2c"))
	assert(j.fight.model_for(10).id == key)
	if 10 not in j.fight.hand:
		assert(10 in j.fight.draw_pile)
		j.fight.draw_pile.erase(10)
		j.fight.draw_pile.append(j.fight.hand.pop_back())
		j.fight.hand.append(10)
	assert(j.record())
	var copy := T.reload_run(j,dir.path_join("avant"))
	for attempt in [j,copy]:
		assert(attempt.fight.play(10) and attempt.record())
	assert(j.book.document() == copy.book.document())
	if j.state.mode == "combat":
		j = T.reload_run(j,dir.path_join("effet"))
		if id != "rogue":
			var discounted = j.fight.effects.discounted
			if id == "mage":
				assert(n == 60 and j.fight.passive_id == "mage.goblin" and discounted == 7)
				assert(discounted in j.fight.hand)
			assert(j.fight.end_turn() and j.record())
			if id == "mage":
				assert(discounted in j.fight.discard and j.fight.effects.discounted == null)
				var changed: Dictionary = j.book.document().duplicate(true)
				changed.active.combat.passive_state.discounted = discounted
				assert(P.Saves.rejected(changed,dir.path_join("remise_expiree")))
			j = T.reload_run(j,dir.path_join("transition"))
			if id == "mage": assert(j.fight.effects.discounted == null)
			while j.state.mode == "combat" and j.fight.formation.phase:
				assert(j.fight.advance_enemy() and j.record())
			if j.state.mode == "combat": assert(10 in j.fight.exhausted)
	assert(j.book.abandon() and j.book.history.back().experience.get("rewards",[]).is_empty())
	print("Maîtrise · ",id," · graine ",n," · choix en 1c, reprise en 2c")
	return P.Saves.closed(j.book,dir.path_join("apres"))
