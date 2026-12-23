extends "res://tests/artifact_bar_visuals.gd"

# Lancement hérité, assertions actives, vraie fenêtre et --test-profile exigés.
# Une seule chronique par scénario et résolution, toujours sous user://tests/.
func check() -> void:
	isolate_pointer()
	folder = "user://tests/artifact_ui_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	print("Captures des artefacts · ",ProjectSettings.globalize_path(folder))
	var elite := Samples.elite("wax")
	var final := Samples.boss("bell")
	var rite := Samples.event()
	for size in SIZES:
		root.size = size
		assert(await sanctuary())
		assert(await claim(elite,false,false))
		assert(await claim(elite,true,false))
		assert(await claim(elite,true,true))
		assert(await encounter(rite))
		assert(await finale(final))
		assert(await activation(false) and await activation(true))
		assert(await full_row() and root.size == size)
		print("OK / Artefacts 3a.6a · ",size," · sanctuaire, carte, événement, gain, refus, reprises, activation et 25 icônes")
	scene.free()
	quit(0)

func shown_offers() -> Array:
	var ids := []
	for i in 3:
		var panel := scene.page.find_child("Starter_%d" % i,true,false) as Control
		var take := scene.page.find_child("TakeStarter_%d" % i,true,false) as Button
		assert(panel and take and take.is_visible_in_tree() and point(take))
		var id: String = take.get_meta("artifact_id")
		assert(panel.get_meta("artifact_id") == id and id not in ids)
		var art := panel.find_child("StarterIcon",true,false) as Control
		assert(art and art.is_visible_in_tree() and VIEW.encloses(control_bounds(art)))
		ids.append(id)
	return ids

func sanctuary() -> bool:
	assert(await open_profile("sanctuaire"))
	scene.stage.reduce_effects(false)
	var empty: Dictionary = scene.book.document().duplicate(true)
	await click("Choisir")
	await layout()
	var expected := Samples.A.offers(2,Samples.U.snapshot(scene.book.profile,scene.hero.id))
	var ids := shown_offers()
	assert(ids == expected.map(func(o): return o.id))
	await capture("sanctuaire")
	assert(await tap("TakeStarter_0") and visible_node("ConfirmedArtifact"))
	assert(scene.book.document() == empty and not visible_node("ArtifactFlight"))
	await click("Changer d’objet")
	await layout()
	assert(shown_offers() == ids)
	await click("Retour aux profils")
	await click("Choisir")
	await layout()
	assert(shown_offers() == ids)
	var chosen := ids.find_custom(func(id): return id not in Samples.STARTERS)
	var first: String = ids[chosen]
	assert(await tap("TakeStarter_%d" % chosen))
	assert(scene.run.artifact.id == first and scene.book.document() == empty)
	assert(not visible_node("ArtifactFlight"))
	await click("Entrer dans l’abbaye")
	assert(scene.journey.state.relics == [first] and scene.book.history.size() == 1)
	assert(await arrival(first,"arrivee_sanctuaire"))
	await layout()
	assert(on_map([first]))
	await capture("carte")
	assert(await tap("RelicInventoryButton") and await inventory([first],"inventaire_carte"))
	assert(on_map([first]) and take_exit("1c"))
	await layout()
	assert(first == "pilgrim_bread" and scene.combat.hp == scene.combat.max_hp())
	assert(combat_layout([first]) and await tip(first,"Sanctuaire"))
	assert(not icon(first).get_meta("is_spent") and "Utilisé" not in icon(first).tooltip_text)
	assert(bar().get_meta("last_pulse","") == "")
	await capture("survol_depart")
	assert(point(icon(first),true))
	await layout()
	assert(await inventory([first],"inventaire_combat"))
	assert(combat_layout([first]) and not visible_node("ArtifactFlight"))
	return true

func resume_offer(key: String, source: Tests.J, reduced: bool) -> bool:
	assert(await open_profile(key,source.book))
	scene.stage.reduce_effects(reduced)
	await click("Reprendre l’aventure")
	await layout()
	await create_timer(.24).timeout
	assert(unchanged(source.book.document()) and not visible_node("ArtifactFlight"))
	assert(ribbon(source.state.relics) and bar().get_meta("last_arrival","") == "")
	return true

func claim(source: Tests.J, take: bool, reduced: bool) -> bool:
	var key := "elite_%s_%s" % [take,reduced]
	var expected: Array = source.state.relics.duplicate()
	assert(await resume_offer(key,source,reduced))
	assert(await tap("SkipCard") and await tap("TakeRelic"))
	assert(not visible_node("ArtifactFlight") and bar().get_meta("last_arrival","") == "")
	assert(scene.journey.state.relics == expected and unchanged(source.book.document()))
	if not take:
		assert(await tap("LeaveRelic"))
		await capture("refus")
	assert(point(scene.page.find_child("ConfirmReward",true,false),true))
	if take: expected.append("wax")
	assert(scene.journey.state.relics == expected)
	if take and not reduced:
		assert(visible_node("SpecialReward"))
		assert(await arrival("wax","arrivee_elite"))
	else:
		assert(not visible_node("ArtifactFlight"))
		await layout()
	assert(on_map(expected) and scene.journey.state.hp == source.state.hp+(8 if take else 0))
	var saved: Dictionary = scene.book.document().duplicate(true)
	assert(unchanged(saved) and await open_profile(key))
	await click("Reprendre l’aventure")
	await layout()
	assert(on_map(expected) and unchanged(saved))
	assert(await tap("RelicInventoryButton"))
	return await inventory(expected,key)

func encounter(source: Tests.J) -> bool:
	assert(await resume_offer("rituel",source,false))
	var first: String = source.run.artifact.id
	assert(await tip(first,"Sanctuaire") and point(scene.page.find_child("Event_listen",true,false)))
	await capture("evenement")
	assert(await tap("Event_listen") and ribbon([first]))
	assert(await tap("EventContinue") and combat_layout([first]))
	# Abréger uniquement le combat. Le traitement de la victoire passe par
	# le même enregistrement et la même vue que l’action du joueur.
	var f: Tests.C = scene.combat
	f._hit(Tests.C.Statuses.ENEMY,999,Tests.C.Statuses.CARD,Tests.C.Statuses.PLAYER)
	assert(f.outcome == Tests.C.Outcome.VICTORY)
	scene.after_action()
	var expected := [first,"forgotten_seal"]
	assert(scene.journey.state.relics == expected)
	assert(await arrival("forgotten_seal","arrivee_evenement"))
	assert(ribbon(expected) and await tip("forgotten_seal"))
	await capture("survol_evenement")
	var frozen: Dictionary = scene.book.document().duplicate(true)
	assert(await open_profile("rituel"))
	scene.stage.reduce_effects(false)
	await click("Reprendre l’aventure")
	await layout()
	assert(ribbon(expected) and not visible_node("ArtifactFlight"))
	assert(bar().get_meta("last_arrival","") == "" and unchanged(frozen))
	assert(await tap("Offer0") and on_map(expected))
	return true

func finale(source: Tests.J) -> bool:
	assert(await resume_offer("finale",source,false))
	var index: int = source.visit.loot.boss_offers.find_custom(func(o): return o.get("relic") == "bell")
	assert(index >= 0 and await tap("BossOffer%d" % index))
	assert(not visible_node("ArtifactFlight") and unchanged(source.book.document()))
	await capture("choix_final")
	assert(point(scene.page.find_child("ConfirmReward",true,false),true))
	assert(scene.book.active.is_empty() and scene.book.history.back().boss_choice.relic == "bell")
	assert(await arrival("bell","arrivee_finale"))
	var saved: Dictionary = scene.book.document().duplicate(true)
	await create_timer(1.5).timeout
	assert(await tap("ContinueXP") and await tap("TrialButton"))
	var expected: Array = source.state.relics + ["bell"]
	assert(combat_layout(expected) and scene.combat.hand.size() == 6)
	assert(await tip(expected[0],"Sanctuaire") and await tip("bell","Boss · "+Map.END))
	await click("Rejouer · même graine")
	await layout()
	assert(combat_layout(expected) and not visible_node("ArtifactFlight"))
	assert(await tip(expected[0],"Sanctuaire") and await tip("bell","Boss · "+Map.END))
	await capture("survol_revanche")
	return unchanged(saved)
