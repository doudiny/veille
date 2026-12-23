extends "res://tests/deck_visuals.gd"

const MageRewards = preload("res://tests/mage_reward_checks.gd")

func choose_node(key: String) -> void:
	await layout()
	var item: Button = scene.page.find_child(key,true,false)
	assert(item and not item.disabled and point(item,true),key)
	await layout()

func choices() -> void:
	await open_map(1)
	await travel("1c")
	var f: Tests.C = scene.journey.fight
	# Main contrôlée dans le profil d’essai, puis clics et véritables reprises du combat.
	Mage.hand(f,[])
	f.hand.append(Tests.C.Instance.create(f.deck,"mage.c08"))
	f.hand.append(Tests.C.Instance.create(f.deck,"mage.r12"))
	scene.after_action()
	await capture("mage-main")
	var before := f.snapshot()
	assert(point(card("mage.c08"),true))
	await capture("mage-dualite")
	assert(f.casting.choice.kind == "duality" and f.energy == 3)
	await click("Annuler le choix")
	await layout()
	assert(f.snapshot() == before and point(card("mage.c08"),true))
	await choose_node("DualityNow")
	assert(f.energy == 2 and f.discard == [10] and f.casting.entries.is_empty())
	assert(point(card("mage.r12"),true))
	await capture("mage-memoire")
	assert(f.energy == 2 and f.casting.choice.kind == "memory")
	var pending := f.snapshot()
	await open_map(1,true)
	f = scene.journey.fight
	assert(f.snapshot() == pending)
	await choose_node("Memory_10")
	assert(f.energy == 1 and f.preview(10).cost == 0 and 11 in f.exhausted)
	assert(point(card("mage.c08"),true))
	await choose_node("DualityLater")
	assert(f.energy == 1 and f.casting.find(10).remaining == 1)
	await browse(12,"casting","mage-incantation")
	await open_map(1,true)
	assert(scene.journey.fight.snapshot() == f.snapshot())

func bargain() -> void:
	await open_map(2)
	var j: Tests.J = scene.journey
	assert(MageRewards.reach_stone(j))
	scene.save_progress()
	await capture("stele")
	var option: Button = scene.page.find_child("DrownedBargain",true,false)
	assert(option and "30 PO" in option.text and "Souvenir noyé" in option.text)
	var wallet: int = j.state.gold
	await choose_node("DrownedBargain")
	assert(j.state.gold == wallet+30 and j.book.active.deck.instances.size() == 11)
	await open_map(2,true)
	j = scene.journey
	assert(j.state.gold == wallet+30 and j.book.active.deck.instances.back().card_id == MageRewards.CURSE)
	await browse(11,"deck","stele-reprise")
	# Le prochain combat contient le véritable exemplaire issu du marché.
	while j.state.mode == "map":
		assert(j.travel(j.exits().front()))
		if j.state.mode == "scene": assert(j.choose(0))
	assert(j.state.mode == "combat")
	var f := j.fight
	var id: int = j.book.active.deck.instances.back().instance_id
	if id not in f.hand:
		f.draw_pile.erase(id)
		f.draw_pile.append(id)
		f._draw(1)
	assert(j.record())
	scene.save_progress()
	await capture("souvenir-noye")
	var intelligence: int = f._start.hero.stats.intelligence
	assert(f.stats().intelligence == maxi(0,intelligence-2) and point(card(MageRewards.CURSE),true))
	await capture("neutralisation")
	assert(f.energy == 2 and f.stats().intelligence == intelligence and id in f.exhausted)
	await open_map(2,true)
	assert(scene.journey.fight.snapshot() == f.snapshot())

func check() -> void:
	folder = "user://tests/mage_catalog_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	print(ProjectSettings.globalize_path(folder))
	for size in SIZES:
		if windowed: root.size = size
		await choices()
		await bargain()
		print("OK / Reliquaire 2c.2d ",size," · Dualité, annulation, Mémoire, neutralisation, stèle et reprise")
		if not windowed: break
	quit()
