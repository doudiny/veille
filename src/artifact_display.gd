extends RefCounted

# Les données viennent de l'aventure. Cette vue ne vit que jusqu'au prochain
# changement de page et n'est jamais reconstruite à partir du journal des gains.
const Art = preload("res://veille_visuals/relics/relic_art.gd")
const Bar = preload("res://src/artifact_bar_view.gd")
const Relics = preload("res://src/event_relics.gd")
const Usage = preload("res://src/combat_relics.gd")
var bar: Bar
var delivering := false
var pending_event := ""
var reward_pulses := []
var trial_origins := {}
var last_fight := 0
var last_steps := 0

func clear() -> void:
	if is_instance_valid(bar):
		bar.get_parent().remove_child(bar)
		bar.queue_free()
	bar = null

func reset() -> void:
	clear()
	pending_event = ""
	reward_pulses.clear()
	trial_origins.clear()
	last_fight = 0

func icon(parent: Control, id: String, key: String, side: int) -> void:
	var art := Art.new(id)
	art.name = key
	art.custom_minimum_size = Vector2(side,side)
	art.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	parent.add_child(art)

func origins(ui) -> Dictionary:
	if ui.trial_active: return trial_origins
	if ui.journey == null or ui.book.history.is_empty(): return {}
	return Relics.origins(ui.book.history.back())

func owned(ui) -> Array:
	if ui.journey == null: return ui.combat.relics.duplicate() if ui.combat else []
	var items: Array = ui.journey.state.get("relics",[]).duplicate()
	var starter: String = ui.journey.run.artifact.id
	if starter not in items: items.push_front(starter)
	return items

func acquired(j, previous: int) -> String:
	var items: Array = j.state.get("relics",[])
	return items.back() if j.state.has("artifact_version") and items.size() > previous else ""

func triggered(j, kind: String, gold: int) -> Array:
	var result := []
	if not j.state.has("artifact_version"): return result
	if kind in ["reward","elite_reward"] and j.visit.get("obol",0) > 0:
		result.append(Relics.OBOL)
	if kind == "choice" and "thread" in j.state.relics and j.visit.has("choice"):
		var choice: Dictionary = j.visit.options[j.visit.choice]
		if choice.has("test") or choice.get("action","") in ["offer","confess"]:
			result.append("thread")
	if Relics.TREASURE in j.state.relics and floori(gold/100.0) != floori(j.state.gold/100.0):
		result.append(Relics.TREASURE)
	return result

func _states(items: Array, gold: int, fight = null) -> Dictionary:
	var result := {}
	for id in items:
		var spent := false
		var count := floori(gold/100.0) if id == Relics.TREASURE else -1
		if fight:
			var usage: Usage = fight.relic_state
			spent = usage.spent.has(id)
			match id:
				Usage.NAIL:
					count = usage.nailed.size()
					spent = count >= (fight.formation.initial.size() if fight.group else 1)
				Usage.BUCKLE: spent = usage.buckle_spent
				Usage.MARKER: spent = usage.marker_spent
				Usage.FANG: spent = usage.fang_spent
				Usage.NEEDLE: count = usage.needle_dex
				Usage.SHOVEL: spent = fight.rogue.searched
				Usage.MISSAL: count = usage.played
				Usage.BREAD, Usage.CHALICE: spent = id in usage.entry_heals
				"bell": spent = true
				Relics.OATH: spent = fight.oath_spent
				Relics.SEAL: spent = fight.turn >= 2
				Relics.BRONZE:
					count = fight.bronze_attacks
					spent = count >= 3
		result[id] = {"spent":spent, "count":count}
	return result

func _show(ui, items: Array, gold: int, fight = null) -> void:
	clear()
	if items.is_empty(): return
	bar = Bar.new()
	bar.combat_layout = fight != null
	bar.name = "ArtifactBar"
	bar.position = Vector2(8,48 if fight else 0)
	bar.size = Vector2(mini(1060,items.size()*50),44)
	ui.add_child(bar)
	bar.setup(items,origins(ui),_states(items,gold,fight),ui.stage.impacts.reduced,ui.browse_relics)

func _pulse(id: String) -> void:
	bar.set_meta("last_pulse",id)
	bar.pulse(id)

func in_combat(ui, fight) -> void:
	var items: Array = fight.relics.duplicate()
	if ui.journey != null and ui.journey.run.artifact.id not in items:
		items.push_front(ui.journey.run.artifact.id)
	_show(ui,items,fight.gold,fight)
	var signals: Array = fight.relic_state.take_activations()
	var steps := floori(fight.gold/100.0)
	if fight.get_instance_id() == last_fight and steps != last_steps and Relics.TREASURE in items:
		signals.append(Relics.TREASURE)
	last_steps = steps
	last_fight = fight.get_instance_id()
	for id in signals:
		if id in items: _pulse(id)

# Garder la place exacte des commandes centrales (choix, fouille, phase ennemie).
func reserve(controls: Control, margin: float) -> void:
	if not bar: return
	var width := controls.get_combined_minimum_size().x
	if width == 0 or (1280-width)*.5 >= bar.size.x+20: return
	var left := minf(1084.0-width,bar.size.x+20)
	if left < bar.size.x+20: bar.size.x = maxf(1,left-20)
	controls.position.x = maxf(left,margin)-margin
	controls.size.x = 1084.0-maxf(left,margin)

func _arrive(ui, id: String) -> void:
	var source := ui.find_child("SourceArtifact_"+id,true,false) as Control
	if source == null: source = ui.find_child("ConfirmedArtifact",true,false) as Control
	var center := source.get_global_rect().get_center() if source else Vector2(640,260)
	bar.set_meta("last_arrival",id)
	bar.arrive(id,center)
	if source and delivering and not ui.stage.impacts.reduced:
		source.modulate.a = 0
		if source.name != "ConfirmedArtifact":
			source.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).tween_property(source,"modulate:a",1.0,.15).set_delay(.35)

func present(ui) -> void:
	_show(ui,owned(ui),ui.journey.state.gold)
	for id in reward_pulses: _pulse(id)
	reward_pulses.clear()
	if not pending_event.is_empty():
		var event := pending_event
		pending_event = ""
		# L'offre apparue avec la victoire reste figée pendant le trajet.
		_lock(ui)
		_arrive(ui,event)
		await _release(ui,.50)

# Le gain a déjà été enregistré. Maintenir l'écran source le temps du trajet,
# sans accepter un second choix ni reporter l'attribution à la fin du mouvement.
func deliver(ui, arrival: String, triggered: Array) -> void:
	_lock(ui)
	present(ui)
	if not arrival.is_empty(): _arrive(ui,arrival)
	for id in triggered: _pulse(id)
	await _release(ui,.51 if not arrival.is_empty() else .28)

func _lock(ui) -> void:
	delivering = true
	ui.page.process_mode = Node.PROCESS_MODE_DISABLED

func _release(ui, delay: float) -> void:
	if not ui.stage.impacts.reduced:
		await ui.get_tree().create_timer(delay).timeout
	ui.page.process_mode = Node.PROCESS_MODE_INHERIT
	delivering = false
