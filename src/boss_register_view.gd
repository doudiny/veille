extends Control

# Instantané des exemplaires absents des piles. Le survol ne demande pas au
# combat de les jouer et ne crée aucun nouvel exemplaire.
const Card = preload("res://src/card_button.gd")
const Hud = preload("res://src/combat_hud_view.gd")
const GOLD = Color("f2c982")
var preview: Control
var current := -1

func open(ui, frame: Control, abbot: Dictionary) -> void:
	name = "BossRegister"
	position = Vector2(770,81) - ui.page.position
	size = Vector2(318,58)
	frame.add_child(self)
	var remaining: int = ui.combat.register_remaining()
	var label := "Registre  ·  %d PV à retirer avant restitution" % remaining if remaining else "Registre  ·  Trois emplacements"
	if abbot.ai.phase == 2: label = "Registre déchiré"
	var title: Label = ui.label_at(self,label,14,GOLD)
	title.add_theme_stylebox_override("normal",Hud._plate(Hud.NIGHT,Hud.BRONZE,5))
	title.size.x = size.x
	if abbot.ai.phase == 2: title.position.y = 32
	if abbot.ai.phase == 2: return
	for i in 3:
		var slot := Button.new()
		slot.name = "Erased%d" % i
		slot.text = ["I","II","III"][i]
		slot.position = Vector2(i*107,26)
		slot.size = Vector2(104,31)
		slot.clip_text = true
		slot.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		slot.add_theme_font_size_override("font_size",13)
		add_child(slot)
		var empty: bool = i >= abbot.ai.erased.size()
		slot.disabled = empty
		var skin := Hud._plate(Hud.NIGHT, Hud.SLATE if empty else Hud.BRONZE,4)
		for key in ["normal","disabled","pressed"]: slot.add_theme_stylebox_override(key,skin)
		slot.add_theme_stylebox_override("hover",Hud._plate(Color("53332a"),GOLD,4))
		if empty: continue
		var id: int = abbot.ai.erased[i]
		var model: Dictionary = ui.combat.model_for(id)
		var plan: Dictionary = ui.combat.plan_instance(model,id,false,abbot.id)
		slot.text = model.name
		slot.accessibility_name = "%s n°%d · %d énergie · %s" % [model.name,id,plan.cost,model.get("description",model.get("hint",""))]
		slot.mouse_entered.connect(_show_card.bind(i,plan,model,id))
		slot.mouse_exited.connect(_clear.bind(i))
		slot.focus_entered.connect(_show_card.bind(i,plan,model,id))
		slot.focus_exited.connect(_clear.bind(i))

func _clear(i: int) -> void:
	if current == i and is_instance_valid(preview):
		# La sortie du focus peut se produire pendant le retrait de la page.
		# Libérer le nom immédiatement sans modifier la liste des enfants.
		preview.hide()
		preview.name = "RetiringPreview%d" % preview.get_instance_id()
		preview.queue_free()
		preview = null
		current = -1

func _show_card(i: int, plan: Dictionary, model: Dictionary, id: int) -> void:
	if current == i: return
	_clear(current)
	current = i
	preview = Card.new(plan,false,"Abbé",0,model)
	preview.name = "ErasedPreview"
	preview.position = Vector2(-235,64)
	preview.size = Vector2(220,268)
	preview.z_index = 8
	preview.focus_mode = FOCUS_NONE
	preview.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(preview)
	var note := Label.new()
	note.text = "Exemplaire n°%d  ·  %s" % [id,"Prochain rendu" if i == 0 else "En attente"]
	note.add_theme_stylebox_override("normal",Hud._plate(Hud.NIGHT,Hud.BRONZE,4))
	note.add_theme_font_size_override("font_size",13)
	note.position.y = 271
	note.size = Vector2(220,27)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	note.mouse_filter = MOUSE_FILTER_IGNORE
	preview.add_child(note)
