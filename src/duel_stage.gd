extends Node2D

const Combat = preload("res://src/combat.gd")
const BattleView = preload("res://src/group_view.gd")
var view = BattleView.new()
var impacts := preload("res://veille_visuals/combat_impacts.gd").new()
var feedback := preload("res://src/impact_bridge.gd").new()
var pending := ""
var spell_pop := ""
var spell_critical := false
var guard_before := 0

func _ready() -> void:
	position.y = BattleView.FIELD_SHIFT
	add_child(view)
	impacts.name = "CombatImpacts"
	view.add_child(impacts)
	impacts.shake.connect(func(offset: Vector2): view.position = offset)
	suspend()

func clear_impacts() -> void:
	feedback.queue.clear()
	impacts.clear()
	view.position = Vector2.ZERO

func reduce_effects(value: bool) -> void:
	impacts.reduced = value
	view.motion = not value
	if value: view.position = Vector2.ZERO

func suspend() -> void:
	pending = ""
	clear_impacts()
	hide()
	view.set_process(false)
	set_process(false)

func sync(fight: Combat, race_id: String, class_id: String = "warrior") -> void:
	clear_impacts()
	feedback.previous = feedback.snapshot(fight)
	pending = ""
	set_process(false)
	show()
	view.set_process(true)
	var race := race_id if race_id in view.RACES else "human"
	view.restore_lineup(fight.formation.units)
	view.impacts = []
	view.actor_id = ""
	view.set_hero_class(class_id)
	view.sync_state(race, fight.block, _result(fight))

func restore_reward(hero: Dictionary) -> void:
	# L’offre a survécu à la fermeture. Aucune action de combat à rejouer.
	suspend()
	view.restore_lineup([])
	view.impacts = []
	view.set_hero_class(hero.id)
	view.sync_state(hero.get("race_id","human"),0,"won")
	view.set_process(true)
	show()

func finished() -> bool:
	if not pending.is_empty() or not view.ended() or not feedback.queue.is_empty() or impacts.busy():
		return false
	if view.phase == "lost": return view.age >= view.LENGTHS.lost
	if view.lineup.is_empty(): return view.age >= view.LENGTHS.won
	for progress in view.watcher_falls.values():
		if progress < 1.0: return false
	for figure in view.figures.values():
		if figure.visible and not figure.clip.is_empty(): return false
	return view.age >= .10

func _result(fight: Combat) -> String:
	match fight.outcome:
		Combat.Outcome.VICTORY: return "won"
		Combat.Outcome.DEFEAT: return "lost"
	return "ready"

# La résolution et l'enregistrement précèdent la présentation. Seule la disparition
# attend la fin du coup. Une nouvelle action annule toute attente précédente.
func present(fight: Combat, before: int, enemy_turn: bool) -> void:
	if not visible:
		return
	pending = ""
	set_process(false)
	view.impacts = fight.resolved_hits.duplicate(true)
	view.actor_id = fight.last_enemy_hit.get("actor","") if enemy_turn else ""
	view.resolved_lineup(fight.formation.units)
	var enemy_attack := enemy_turn and not fight.last_enemy_hit.is_empty()
	feedback.capture(fight,view,enemy_attack)
	set_process(true)
	var action := ""
	var caption := ""
	var loss := 0
	var critical := false
	if enemy_attack:
		action = "enemy"
		loss = fight.last_enemy_hit.hp_lost
		caption = "−%d" % loss if loss else "Bloqué"
	elif not fight.resolved_hits.is_empty():
		action = "strike"
		var dealt := 0
		for impact in fight.resolved_hits:
			dealt += impact.hp_lost
			critical = critical or impact.critical
		caption = "−%d" % dealt if dealt else "Bloqué"
		if critical:
			caption += " !"
	elif fight.block > before:
		action = "guard"
		caption = "+%d" % (fight.block - before)
	var result := _result(fight)
	if action.is_empty():
		if result == "ready":
			view.sync_state(view.RACES[view.race], fight.block)
		else:
			view.present(result, before, fight.block)
		return
	view.present(action, before, fight.block, loss, caption, critical)
	if enemy_attack and not fight.resolved_hits.is_empty() and result != "lost":
		var total := 0
		spell_critical = false
		for hit in fight.resolved_hits:
			total += hit.hp_lost
			spell_critical = spell_critical or hit.critical
		spell_pop = "−%d" % total + (" !" if spell_critical else "")
		pending = "spell_win" if result == "won" else "spell"
	elif result != "ready":
		pending = result
	elif (enemy_turn and not fight.formation.phase and fight.block > 0) or (action == "strike" and fight.block > before):
		# Le blocage final inclut déjà conservation et gains du nouveau tour.
		guard_before = 0 if enemy_turn else before
		pending = "guard"

func _process(delta: float) -> void:
	feedback.advance(impacts,minf(delta,.1)*view.speed)
	if pending.is_empty():
		set_process(not feedback.queue.is_empty())
		return
	# Suivre la phase réelle du composant, y compris si sa vitesse change.
	if view.phase == "ready":
		if pending in ["spell", "spell_win"]:
			view.present("strike", view.shield, view.shield, 0, spell_pop, spell_critical)
			pending = "won" if pending == "spell_win" else ""
			return
		if pending == "guard":
			view.present("guard", guard_before, view.shield, 0, "Garde · %d" % view.shield)
		else:
			view.present(pending, view.shield, view.shield)
		pending = ""
