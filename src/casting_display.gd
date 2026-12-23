extends RefCounted

# Une présélection ne touche jamais au combat. À la reprise, le moteur seul
# détermine si un choix reste obligatoire ou si son utilisation est annulable.
const Ring = preload("res://src/casting_ring_view.gd")
const Socket = preload("res://src/discard_socket_view.gd")
const Glyphs = preload("res://veille_visuals/spell_glyphs.gd")
const Combat = preload("res://src/combat.gd")
const Summary = preload("res://src/card_summary.gd")
const RING_ORIGIN := Vector2(10,102)
const RING_SIZE := Vector2(140,144)
var selected := -1
var ring: Ring
var socket: Socket
var _card: Button
var _faces := {}
var _rows := []
var _last_fight := 0
var _serial := 0
var _duality_memory := {}

func detach() -> void:
	selected = -1
	_card = null
	socket = null
	ring = null

func memory(ui) -> Dictionary:
	var result := {}
	if is_instance_valid(ui.fan) and ui.fan.is_inside_tree() and ui.fan.fight == ui.combat:
		result = ui.fan.snapshot()
	elif ui.combat.get_instance_id() == _last_fight:
		result = _duality_memory
	_duality_memory = {}
	return result

func suspend_hand(snapshot: Dictionary) -> void:
	_duality_memory = snapshot

func _effect(plan: Dictionary) -> String:
	if plan.has("energy"): return "+%d énergie" % plan.energy
	if plan.has("damage_min"):
		return "%d–%d dégâts · D20 automatique" % [plan.damage_min,plan.damage_max]
	if not plan.attack: return "+%d armure" % plan.block
	var value := "%d dégâts" % plan.damage
	var hits := PackedStringArray()
	for step in plan.steps:
		if step.op == "damage": hits.append(str(step.amount))
	if hits.size() > 1: value += " · " + " + ".join(hits)
	if plan.has("critical"):
		value += " · %d %% de critique" % plan.critical.chance
	if plan.has("bronze_wave"): value += " · +%d sur la première cible" % plan.bronze_wave
	return value

func _row(fight: Combat, spell: Dictionary) -> Dictionary:
	var id: int = spell.instance_id
	var model := fight.model_for(id)
	var plan := fight.spell_preview(id)
	var target := "À rediriger"
	var targets := []
	if plan.target == "all_enemies":
		target = "Tous les ennemis"
		targets = fight.living_targets()
	elif plan.target == "self":
		target = "Soi"
		targets = ["self"]
	elif not fight.group and fight.enemy_hp > 0:
		target = Combat.Data.WATCHER.name
		targets = [Combat.Data.WATCHER.id]
	elif spell.target in fight.living_targets():
		var unit := fight.formation.find(spell.target)
		target = "%s · %d" % [Combat.Formation.MODELS[unit.model].name,unit.slot+1]
		targets = [spell.target]
	var effect := _effect(plan)
	var detail := Summary.description(plan)
	if plan.target == "all_enemies" and fight.group:
		var values := PackedStringArray()
		for key in targets:
			var unit := fight.formation.find(key)
			values.append("%s · %s" % [Combat.Formation.MODELS[unit.model].name,_effect(fight.spell_preview(id,key))])
		detail += "\n" + "\n".join(values)
	_faces[id] = Summary.build(plan,model)
	return {"instance_id":id, "id":model.id, "name":plan.name, "rarity":model.get("rarity","common"),
		"effect":effect, "detail":detail.strip_edges(), "target":target, "targets":targets, "delay":spell.remaining}

func _target(row: Dictionary, aim, health: PanelContainer) -> void:
	aim.spell_targets = row.get("targets",[])
	aim.queue_redraw()
	# Le corps peut se trouver sous la liste. Garder la cible visible sur la jauge.
	if is_instance_valid(health):
		var skin := health.get_theme_stylebox("panel") as StyleBoxFlat
		var on_self: bool = "self" in aim.spell_targets
		skin.border_color = Color.WHITE if on_self else Color("689197")
		skin.shadow_color = Color("fff7dccc") if on_self else Color.TRANSPARENT
		skin.shadow_size = 6 if on_self else 0

func show_ring(ui, frame: Control) -> void:
	var fight: Combat = ui.combat
	var previous := _rows if _last_fight == fight.get_instance_id() else []
	if _last_fight != fight.get_instance_id(): _serial = 0
	_last_fight = fight.get_instance_id()
	var animate := false
	for event in fight.card_motion.since(_serial):
		if event.kind in ["tick","resolve","cast"]: animate = true
	_serial = fight.card_motion.serial
	_rows = []
	_faces = {}
	for spell in fight.casting.entries:
		_rows.append(_row(fight,spell))
	if _rows.is_empty() and (not animate or previous.is_empty()): return
	var health := frame.get_node_or_null("HeroVitals") as PanelContainer
	ring = Ring.new()
	ring.name = "CastingRing"
	ring.position = RING_ORIGIN - ui.page.position
	ring.size = RING_SIZE
	frame.add_child(ring)
	ui.aim.spell_scope = ring
	# Laisser libres les trois emplacements du registre de l’Abbé.
	var register := frame.get_node_or_null("BossRegister") as Control
	ui.aim.spell_summary.size.x = register.global_position.x - ui.aim.spell_summary.position.x - 8 if register else 416
	ring.setup(_rows,fight.casting.capacity,ui.stage.impacts.reduced,_target.bind(ui.aim,health))
	if animate: ring.animate(previous)

func prepare_hand(ui) -> void:
	ui.fan.reduced = ui.stage.impacts.reduced
	ui.fan.ring_center = RING_ORIGIN + RING_SIZE*.5
	if is_instance_valid(ring):
		for row in _rows:
			ui.fan.ring_slots[row.instance_id] = ring.slot_center(row.instance_id)
	ui.fan.spell_views = _faces
	ui.fan.glyph_painter = Glyphs.paint

func set_reduced(reduced: bool, ui) -> void:
	if is_instance_valid(ui.fan): ui.fan.reduced = reduced
	if is_instance_valid(ring): ring.set_reduced(reduced)
	if is_instance_valid(socket): socket.set_reduced(reduced)

# Le socle est temporaire. Les intentions reviennent à leurs places normales
# dès la reconstruction suivante, sans recalculer les actions des ennemis.
func _clear_socket(ui, frame: Control) -> void:
	var panels := frame.find_children("Intent_*","PanelContainer",false,false)
	if panels.is_empty(): return
	var right := Socket.CARD.end.x+20
	if panels.size() == 1:
		var solo := panels[0] as Control
		solo.position.x = maxf(solo.position.x,right-ui.page.position.x)
		return
	var covered: Array[Control] = []
	var width := 0.0
	for node in panels:
		var panel := node as Control
		if panel.position.x+ui.page.position.x < right:
			covered.append(panel)
			width += panel.size.x+6
	if covered.is_empty(): return
	covered.sort_custom(func(a,b): return a.position.x < b.position.x)
	var factor := minf(1.0,490.0/width)
	var x := Socket.CARD.position.x-32-width*factor
	for panel in covered:
		panel.position = Vector2(roundf(x),274) - ui.page.position
		panel.scale = Vector2.ONE*factor
		x += (panel.size.x+6)*factor

func show_socket(ui, frame: Control) -> void:
	_clear_socket(ui,frame)
	socket = Socket.new()
	socket.name = "DiscardSocket"
	socket.position = -ui.page.position
	socket.size = Vector2(1280,720)
	frame.add_child(socket)
	socket.setup(ui.stage.impacts.reduced,_return_card,_confirm.bind(ui))

func _restore_button() -> void:
	if is_instance_valid(_card):
		_card.disabled = false
		_card.get_node("Folio").show()
	selected = -1
	_card = null

func _return_card() -> void:
	if not is_instance_valid(socket): return
	_restore_button()
	socket.clear_selection()

func select(id: int, button: Button, ui) -> void:
	if not is_instance_valid(socket) or button.disabled or id not in ui.combat.hand: return
	var choice: Dictionary = ui.combat.casting.choice
	if choice.get("kind") not in ["discard","oblivion"] or id == choice.card: return
	ui.fan.finish_draw(id)
	_restore_button()
	selected = id
	_card = button
	var folio := button.get_node("Folio")
	var center := button.get_global_transform() * (button.size*.5)
	socket.select_card(id,folio.model,center)
	folio.hide()
	button.disabled = true

func _confirm(ui) -> void:
	if selected < 0 or not is_instance_valid(socket) or not is_instance_valid(_card): return
	var id := selected
	var fight: Combat = ui.combat
	var choice: Dictionary = fight.casting.choice
	if choice.get("kind") not in ["discard","oblivion"] or id not in fight.hand or id == choice.card:
		_return_card()
		return
	var rect := socket.card_rect()
	selected = -1
	ui.fan.set_discard_origin(id,rect)
	ui.choose_card(id)
	if is_instance_valid(socket): _return_card()
