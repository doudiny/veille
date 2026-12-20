extends SceneTree
const Encounters = preload("res://tests/encounter_checks.gd")
const Stage = preload("res://src/duel_stage.gd")
var stage = Stage.new()

func _initialize():
	call_deferred("run")

func advance(f):
	var before = f.block
	assert(f.advance_enemy())
	var saved = f.snapshot()
	stage.present(f,before,not f.last_enemy_hit.is_empty())
	assert(saved == f.snapshot())

func run():
	root.add_child(stage)
	var view = stage.view
	for key in ["dernier_office","office_noye"]:
		var f = Encounters.fight(key)
		stage.sync(f,"human")
		for action in ["lift","knell","rest"]:
			assert(f.end_turn())
			advance(f)
			var actor = view.figures.foe_1
			assert(actor.clip == action)
			view._process(0.08)
			stage.sync(f,"human")
			actor = view.figures.foe_1
			assert(actor.clip == "" and actor.stance == ("" if action == "rest" else action))
			advance(f)
			assert(actor.clip == "")
	var fight = Encounters.fight("derniere_procession")
	stage.sync(fight,"human")
	assert(view.figures.size() == 3)
	assert(fight.end_turn())
	advance(fight)
	advance(fight)
	assert(view.figures.foe_2.clip == "weaken")
	advance(fight)
	assert(view.figures.foe_3.clip == "march")
	fight.formation.units[0].hp = 6
	advance(fight)
	assert(fight.end_turn())
	advance(fight)
	advance(fight)
	var sister = view.figures.foe_2
	assert(sister.clip == "rescue")
	assert(is_equal_approx((sister.transform*sister.goal).x,view.figures.foe_1.position.x))
	fight = Encounters.fight("le_fardeau",2)
	stage.sync(fight,"human")
	for card in fight.hand.duplicate():
		if fight.metrics.cards_played < 3 and fight.model_for(card).id == "warrior.sword":
			assert(fight.play(card))
			stage.present(fight,0,false)
			assert(view.delayed.has("foe_1"))
			for i in 5: view._process(0.09)
			assert(view.figures.foe_1.clip == "hurt")
	assert(fight.end_turn())
	advance(fight)
	assert(view.figures.foe_1.clip == "free")
	stage.sync(fight,"human")
	assert(view.figures.foe_1.phase == 2 and view.figures.foe_1.clip == "")
	stage.sync(Encounters.fight("les_fideles"),"human")
	assert(view.figures.size() == 1 and view.figures.has("foe_2"))
	stage.free()
	print("OK / Acteurs de l’abbaye, actions, impacts, cibles et reprise sans rejeu")
	quit()
