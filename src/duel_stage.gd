extends Node2D

const Combat = preload("res://src/combat.gd")
const BattleView = preload("res://src/group_view.gd")
var view = BattleView.new()
var pending := ""
var spell_pop := ""
var spell_critical := false
var guard_before := 0

func _ready() -> void:
	position.y = BattleView.FIELD_SHIFT
	add_child(view)
	suspend()

func suspend() -> void:
	pending = ""
	hide()
	view.set_process(false)
	set_process(false)

func sync(fight: Combat, race_id: String, class_id: String = "warrior") -> void:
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
	var action := ""
	var caption := ""
	var loss := 0
	var critical := false
	if enemy_turn:
		if not fight.last_enemy_hit.is_empty():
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
	if enemy_turn and not fight.resolved_hits.is_empty():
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
	set_process(not pending.is_empty())

func _process(_delta: float) -> void:
	# Suivre la phase réelle du composant, y compris si sa vitesse change.
	if view.phase == "ready" and not pending.is_empty():
		if pending in ["spell", "spell_win"]:
			view.present("strike", view.shield, view.shield, 0, spell_pop, spell_critical)
			pending = "won" if pending == "spell_win" else ""
			set_process(not pending.is_empty())
			return
		if pending == "guard":
			view.present("guard", guard_before, view.shield, 0, "Garde · %d" % view.shield)
		else:
			view.present(pending, view.shield, view.shield)
		pending = ""
		set_process(false)
