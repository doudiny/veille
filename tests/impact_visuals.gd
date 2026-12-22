extends "res://tests/event_visuals.gd"

const Checks = preload("res://tests/relic_checks.gd")
const C = Tests.C
const S = C.Statuses
var bursts := []
var offsets := []

func _initialize() -> void:
	if not OS.is_debug_build() or not windowed or "--test-profile" not in OS.get_cmdline_user_args():
		quit(1)
		return
	create_timer(180).timeout.connect(func(): quit(1))
	call_deferred("check")

func check() -> void:
	var base := "user://tests/impacts_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	print("Captures 3a.3b · ",ProjectSettings.globalize_path(base))
	for size in SIZES:
		root.size = size
		folder = base.path_join("promesses")
		await promises()
		for mode in ["attaque","poison","defaite"]:
			folder = base.path_join(mode)
			await last_move(mode)
		folder = base.path_join("reprise")
		await interrupt()
		folder = base.path_join("hors_offres")
		await summaries()
		folder = base.path_join("impacts")
		await multiple_hits()
		await critical_hits()
		folder = base.path_join("guetteur")
		await watcher()
		print("OK / Impacts 3a.3b ",size," · annonces, option, victoire directe et indirecte, défaite, reprise, finale, élite, revanche et chute du Guetteur")
	scene.free()
	quit(0)

func labels() -> String:
	var lines := PackedStringArray()
	for item in scene.page.find_children("*","Label",true,false):
		if item.is_visible_in_tree():
			lines.append(item.text)
	return "\n".join(lines)

func promised(key: String) -> bool:
	var text := labels()
	assert(Checks.Expected[key][1] in text,text)
	var number: String = {"drowned_bell":"8","faceless_brother":"2","last_faithful":"6"}[key]
	for line in scene.page.find_children("*","Label",true,false):
		if not line.is_visible_in_tree() or Checks.Expected[key][1] not in line.text: continue
		assert(line.get_visible_line_count() == line.get_line_count())
		for b in scene.page.find_children("*","Button",true,false):
			if b.is_visible_in_tree() and not b.is_ancestor_of(line):
				assert(not control_bounds(b).intersects(control_bounds(line)),str(key," / ",b.name))
		return number in line.text or Checks.R.effect(Checks.Expected[key][0]) in text
	return false

func promises() -> void:
	var j := Tests.start(2,2,5)
	assert(World.reach(j,Map.WELL) and j.travel(Map.WELL))
	await restore(j)
	await capture("puits")
	assert(promised("drowned_bell"))
	for key in ["faceless_brother","last_faithful"]:
		j = Cases.prepare("confessional" if key == "faceless_brother" else "votive",2,2)
		await restore(j)
		await capture(key)
		assert(promised(key) and paragraphs(true))

func result_box() -> Control:
	var box := scene.page.find_child("CombatResult",true,false) as Control
	return box if box and box.is_visible_in_tree() else null

func effect(kind: String, hero: bool) -> bool:
	return bursts.any(func(e): return e.kind == kind and (e.at.x < 640.0) == hero)

# capture() stabilise d’abord le nouvel éventail pendant 320 ms, plus long
# que certains éclats. Ici, photographier le contact avant la fin de l’effet.
func contact(key: String, frames: int) -> void:
	for frame in frames: await process_frame
	await RenderingServer.frame_post_draw
	assert(scene.stage.impacts.busy(),key)
	var picture := root.get_texture().get_image()
	assert(picture.get_size() == root.size)
	assert(picture.save_png(folder.path_join("%s-%d.png" % [key,root.size.x])) == OK)

func survivor_visible(defeat: bool) -> bool:
	var box := result_box()
	var panel: Rect2 = box.get_global_transform()*box.get("panel")
	# Le visage et le torse du vainqueur doivent rester hors du panneau.
	var torso := Rect2(849,265,140,160) if defeat else Rect2(205,210,164,204)
	return not panel.intersects(torso) and Rect2(0,0,1280,720).encloses(panel)

func persisted() -> Dictionary:
	var disk := Store.new(scene.store.path.get_base_dir())
	var saved := disk.load_profile()
	assert(not disk.locked and saved.document() == scene.book.document(),disk.notice)
	return saved.document().duplicate(true)

func set_reduced(reduced: bool) -> void:
	var b := scene.page.find_child("ReduceEffects",true,false) as BaseButton
	assert(b and b.is_visible_in_tree() and not b.disabled)
	var before: Dictionary = scene.combat.snapshot().duplicate(true)
	if scene.stage.impacts.reduced != reduced:
		assert(point(b,true))
		await layout()
	assert(scene.stage.impacts.reduced == reduced and scene.combat.snapshot() == before)

func prepare_last(mode: String) -> void:
	var j := Checks.start_event("drowned_bell")
	var f := j.fight
	# Les seuils sont réglés avant la reprise. Le coup fatal vient ensuite des
	# commandes de jeu, sans modifier l’écran ou le résultat dans le banc.
	Cases.CombatTests.ready_attacks(f)
	if 4 not in f.hand:
		f.draw_pile.erase(4)
		f.hand.append(4)
	if mode == "defaite":
		f.hp = 1
		f.block = 0
	else:
		f.enemy_hp = 1
		if mode == "poison": S.apply(f.enemy_statuses,"poison",1,S.PLAYER)
	assert(j.record())
	await restore(j)
	bursts.clear()
	offsets.clear()
	scene.stage.impacts.emitted.connect(func(kind,at): bursts.append({"kind":kind,"at":at}))
	scene.stage.impacts.shake.connect(func(offset): offsets.append(offset))
	assert(scene.stage.visible and not result_box())

func last_move(mode: String) -> void:
	await prepare_last(mode)
	var j: J = scene.journey
	var defeat := mode == "defaite"
	var figure = scene.stage.view.figures.foe_1
	if mode == "attaque":
		await set_reduced(true)
		scene.play_card(4)
		assert(j.fight.block > 0)
		for i in 24:
			if effect("shield",true): break
			await process_frame
		assert(effect("shield",true) and offsets.all(func(o): return o == Vector2.ZERO))
		await contact("bouclier",7)
		await set_reduced(false)
		scene.play_card(0,"foe_1")
	else:
		await set_reduced(false)
		await click("Terminer le tour")
	for i in 90:
		if j.state.mode != "combat": break
		await process_frame
	assert(j.state.mode == ("death" if defeat else "reward"))
	assert(scene.stage.visible and not result_box())
	var saved := persisted()
	# Un rechargement à cet instant doit déjà connaître le résultat.
	if defeat:
		assert(j.book.active.is_empty() and j.book.profile.deaths == 1)
	else:
		assert(j.visit.loot.paid and j.visit.relic == "bronze_shard")
		assert(j.state.relics == ["bronze_shard"] and j.visit.offers.size() == 3)
	var falling := false
	var frame := 0
	for i in 300:
		if result_box(): break
		assert(scene.stage.visible)
		frame += 1
		var dying: bool = scene.stage.view.phase == "lost" if defeat else figure.clip == "death"
		if dying and not falling:
			falling = true
			await capture("dernier-geste")
		await process_frame
	assert(result_box() and falling and frame >= 18,str(mode," délai ",frame))
	assert(scene.stage.visible and scene.book.document() == saved and survivor_visible(defeat))
	print("Dernier geste ",mode," · ",frame," images observées hors capture")
	await create_timer(.25).timeout
	await capture("dialogue")
	if defeat:
		assert(figure.is_visible_in_tree() and effect("slash",true))
		assert("Sonneur noyé" in labels() and "8" in labels())
		await click("Retour aux profils")
		await layout()
		assert(not scene.stage.visible and j.book.profile.deaths == 1)
	else:
		if mode == "poison":
			assert(effect("poison",false))
		else:
			assert(effect("slash",false) or effect("critical",false))
		assert("Éclat de bronze" in labels())
		assert(result_box().find_children("Offer*","Button",true,false).size() == 3)
		await click("Passer")
		await layout()
		assert(j.state.mode == "map" and not result_box() and not scene.stage.visible)
		assert(not j.reward("") and j.state.relics == ["bronze_shard"])

func interrupt() -> void:
	await prepare_last("attaque")
	scene.play_card(0,"foe_1")
	var j: J = scene.journey
	assert(j.state.mode == "reward" and not result_box())
	var saved := persisted()
	var wallet: int = j.state.gold
	var deck_size: int = j.book.active.deck.instances.size()
	# Remplacer toute la scène pendant le geste, sans attendre le dialogue.
	await open_map(2,true,2,5)
	assert(scene.book.document() == saved and result_box() and not scene.stage.impacts.busy())
	await create_timer(.25).timeout
	await capture("offre-figee")
	var offer := result_box().find_child("Offer0",true,false) as Button
	assert(offer and point(offer,true))
	await layout()
	j = scene.journey
	assert(j.state.mode == "map" and j.state.gold == wallet and j.state.relics == ["bronze_shard"])
	assert(j.book.active.deck.instances.size() == deck_size+1 and not j.reward(""))
	await open_map(2,true,2,5)
	assert(scene.journey.state.mode == "map" and scene.journey.state.gold == wallet)
	assert(scene.book.active.deck.instances.size() == deck_size+1 and not result_box())

func wait_summary(key: String) -> void:
	assert(scene.stage.visible and not result_box())
	for frame in 300:
		if result_box(): break
		await process_frame
	assert(result_box() and scene.stage.visible and not button("Passer"))
	assert(survivor_visible(false))
	await create_timer(.25).timeout
	await capture(key)

func summaries() -> void:
	for boss in [false,true]:
		var j: J
		if boss:
			j = Cases.prepare("votive",2,2)
			assert(Cases.pick(j,"leave") and j.travel(Map.END))
		else:
			var room := World.locate("executioner",0,5)
			j = Tests.start(room.seed,2,5)
			assert(World.reach(j,room.id) and j.travel(room.id))
		Cases.CombatTests.ready_attacks(j.fight)
		j.fight._hit(S.ENEMY,j.fight.enemy_hp-1,S.CARD,S.PLAYER)
		assert(j.record())
		await restore(j)
		scene.play_card(0,"foe_1")
		var saved := persisted()
		await wait_summary("boss" if boss else "elite")
		assert(scene.journey.state.mode == ("complete" if boss else "map"))
		await click("Retour aux profils" if boss else "Continuer")
		await layout()
		assert(not scene.stage.visible and scene.book.document() == saved)
	start(2,"duel_%d" % root.size.x)
	view.set_process(true)
	scene.combat.enemy_hp = 1
	Cases.CombatTests.ready_attacks(scene.combat)
	scene.play_card(0)
	await wait_summary("duel")
	var history: Array = scene.book.history.duplicate(true)
	await click("Rejouer · même graine")
	await layout()
	assert(not result_box() and scene.combat.turn == 1 and scene.combat.outcome == C.Outcome.ACTIVE)
	assert(scene.book.history == history)

func multiple_hits() -> void:
	var j := Checks.start_event("drowned_bell")
	assert(World.Bestiary.step(j.fight) and World.Bestiary.step(j.fight))
	j.fight.block = 4
	assert(j.record())
	await restore(j)
	await set_reduced(false)
	bursts.clear()
	scene.stage.impacts.emitted.connect(func(kind,at): bursts.append({"kind":kind,"at":at,"frame":Engine.get_process_frames()}))
	await click("Terminer le tour")
	for frame in 180:
		if effect("break",true): break
		await process_frame
	await contact("rupture",5)
	for frame in 180:
		if not scene.combat.formation.phase: break
		await process_frame
	var strikes := bursts.filter(func(e): return e.kind == "slash" and e.at.x < 640)
	assert(strikes.size() == 4 and effect("block",true) and effect("break",true),str(bursts))
	for i in range(1,4): assert(strikes[i].frame > strikes[i-1].frame)

func critical_hits() -> void:
	# Retrouver un critique naturel en consultant une copie du générateur.
	# Rejouer le même coup dans les deux modes et comparer l’état complet.
	var j: J
	for seed_value in range(1,101):
		j = Cases.prepare("confessional",seed_value,0)
		assert(Cases.pick(j,"listen"))
		Cases.CombatTests.ready_attacks(j.fight)
		var sample := RandomNumberGenerator.new()
		sample.state = j.fight._crit_rng.state
		if sample.randi_range(1,100) <= j.fight.preview(0).critical.chance:
			break
	assert(j.record())
	var reference := {}
	for reduced in [false,true]:
		await restore(j)
		await set_reduced(reduced)
		bursts.clear()
		offsets.clear()
		scene.stage.impacts.emitted.connect(func(kind,at): bursts.append({"kind":kind,"at":at}))
		scene.stage.impacts.shake.connect(func(offset): offsets.append(offset))
		scene.play_card(0,"foe_1")
		assert(scene.combat.last_damage.critical)
		for frame in 60:
			if effect("critical",false): break
			await process_frame
		assert(effect("critical",false))
		await contact("critique-reduit" if reduced else "critique",4)
		assert(offsets.any(func(o): return o != Vector2.ZERO) == (not reduced))
		if not reduced:
			reference = persisted()
		else:
			assert(persisted() == reference)
	print("Critique identique et secousse optionnelle · graine ",j.run.seed)

# Le Guetteur est dessiné directement dans le plateau, sans acteur de galerie.
# Éliminer son allié avant la reprise et laisser le joueur porter le dernier coup.
func watcher() -> void:
	var room := World.locate("watch_dog",0,5)
	assert(not room.is_empty())
	var j := Tests.start(room.seed,2,5)
	assert(World.reach(j,room.id) and j.travel(room.id))
	var f := j.fight
	f.focus = f.formation.find("foe_2")
	assert(f.focus.model == "pit_hound")
	f._hit(S.ENEMY,999,S.CARD,S.PLAYER)
	f.focus = f.formation.find("foe_1")
	assert(f.focus.model == "watcher" and f.living_targets() == ["foe_1"])
	f._hit(S.ENEMY,f.enemy_hp-1,S.CARD,S.PLAYER)
	Cases.CombatTests.ready_attacks(f)
	assert(j.record())
	await restore(j)
	var field = scene.stage.view
	assert(not field.figures.has("foe_1"))
	scene.play_card(0,"foe_1")
	assert(scene.journey.state.mode == "reward" and not result_box())
	var saved := persisted()
	var waiting := false
	var captured := false
	var previous := -1.0
	for frame in 300:
		if result_box(): break
		assert(scene.stage.visible)
		var progress: float = field.watcher_falls.get("foe_1",1.0)
		assert(progress >= previous and progress <= 1.0)
		previous = progress
		if progress < 0: waiting = true
		if progress > .30 and progress < .60 and not captured:
			captured = true
			await capture("chute")
		await process_frame
	assert(waiting and captured and previous == 1.0 and result_box())
	assert(scene.book.document() == saved)
	await click("Passer")
	await layout()
	assert(not scene.stage.visible and scene.journey.state.mode == "map")
	print("Dernier Guetteur en groupe · graine ",room.seed," · ",room.id)
