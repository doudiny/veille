extends RefCounted
const Index = preload("res://src/deck_index.gd")
const C = Index.C
const MapTests = preload("res://tests/map_checks.gd")
const Mage = preload("res://tests/mage_checks.gd")
const Powers = preload("res://tests/power_checks.gd")

static func check() -> bool:
	for hero in 3:
		var j := MapTests.start(2,hero,2)
		var initial := Index.new(j.book.active.deck,j.run.hero)
		assert(initial.piles.deck.size()==10 and initial.piles.size()==1)
		assert(initial.piles.deck[0].number != initial.piles.deck[1].number)
		assert(initial.piles.deck[0].name == initial.piles.deck[1].name)
		assert("rarity" not in initial.fields("deck") and "upgrade" not in initial.fields("deck"))
		assert(j.travel("1c"))
		var f := j.fight
		var index := Index.new(j.book.active.deck,j.run.hero,f)
		assert(index.piles.size()==6 and index.piles.discard.is_empty())
		for row in index.piles.deck:
			assert(not index.details(row).is_empty())
			if row.number in f.hand:
				assert(row.plan.damage == f.preview(row.number).damage)
		var ids := index.select("draw").map(func(row): return row.number)
		f.draw_pile.reverse()
		assert(Index.new(f.deck,j.run.hero,f).select("draw").map(func(row): return row.number)==ids)
		f.draw_pile.reverse()
		if hero == 0:
			assert("Passif +10 pts" in index.details(index.piles.deck[0]))
			var before := f.snapshot().duplicate(true)
			var profile: Dictionary = j.book.document().duplicate(true)
			var rng := [f._rng.state,f._crit_rng.state,f.formation.random.state]
			for i in 1000:
				var read := Index.new(j.book.active.deck,j.run.hero,f)
				assert(read.select("draw","name",i%2==0).size()==ids.size())
				assert(read.details(read.piles.deck[i%10]) != "")
			assert(f.snapshot()==before and j.book.document()==profile)
			assert(rng == [f._rng.state,f._crit_rng.state,f.formation.random.state])
	var mage := Mage.fight(2)
	Mage.hand(mage,[7,8,6])
	assert(mage.play(7) and mage.play(8))
	var snapshot := mage.snapshot().duplicate(true)
	var spells := Index.new(mage.deck,mage._start.hero,mage)
	assert(spells.piles.casting.size()==1 and spells.piles.casting[0].number==7)
	assert(spells.piles.casting[0].plan == mage.spell_preview(7) and mage.snapshot()==snapshot)
	var powers := Powers.fight()
	assert(powers.play(9) and powers.play(3) and powers.play(0))
	var active := Index.new(powers.deck,powers._start.hero,powers)
	assert(active.piles.pacts.size()==3 and active.piles.exhausted.size()==3)
	var old := C.new(Powers.run(),4,{},C.Catalog.revision(1))
	assert(Index.new(old.deck,old._start.hero,old).piles.deck[0].model.id==old.model_for(0).id)
	var deck := mage.deck.duplicate(true)
	var temp := C.Instance.create(mage.deck,"mage.focus")
	mage.discard.append(temp)
	var transient := Index.new(deck,mage._start.hero,mage)
	assert(transient.piles.deck.size()==10 and transient.piles.discard.back().temporary)
	deck.instances[0].upgrade_id = "spectral_blade"
	deck.instances[1].card_id = "mage.barrier"
	for i in 190: C.Instance.create(deck,"mage.projectile")
	var original := deck.duplicate(true)
	var large := Index.new(deck,mage._start.hero)
	assert(large.piles.deck.size()==200 and large.piles.deck[1].model.id=="mage.barrier")
	assert(large.select("deck","cost",false,"",{"upgrade":"spectral_blade"}).size()==1)
	assert(large.select("deck","number",true,"PROJ")[0].number==199 and original==deck)
	print("OK / Deck, 1 000 consultations, piles, sorts, Pactes, exemplaires et révisions")
	return true
