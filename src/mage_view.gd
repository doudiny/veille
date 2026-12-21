extends RefCounted

const PAGE_SIZE = 3
const GOLD = Color("f1cc8b")
const MINT = Color("91d8c5")

# Le choix et le paiement appartiennent au combat. Seule la page de défausse
# affichée est locale à cette rangée.
static func choices(page: Control, row: Control, combat, kind: String) -> void:
	var options := HBoxContainer.new()
	options.add_theme_constant_override("separation", 8)
	row.add_child(options)
	if kind == "duality":
		_duality(page, options, combat)
	elif kind == "memory":
		_memory(page, options, combat, 0)

static func _button(row: Control, key: String, title: String, action: Callable) -> Button:
	var button := Button.new()
	button.name = key
	button.text = title
	button.custom_minimum_size.y = 32
	button.add_theme_font_size_override("font_size", 15)
	button.pressed.connect(action)
	row.add_child(button)
	return button

static func _title(row: Control, title: String) -> void:
	var label := Label.new()
	label.text = title
	label.add_theme_font_size_override("font_size", 15)
	label.add_theme_color_override("font_color", GOLD)
	row.add_child(label)

static func _duality(page: Control, row: Control, combat) -> void:
	var model: Dictionary = combat.model_for(combat.casting.choice.card)
	_title(row, "Dualité  ·  "+model.name)
	for mode in 2:
		var plan: Dictionary = combat.duality_preview(mode)
		var title := "Immédiat" if mode == 0 else "Différé"
		var reason: String = plan.get("reason", "")
		if not reason.is_empty():
			title += "  ·  "+reason
		else:
			if mode == 1:
				title += "  ·  %d tour%s" % [plan.delay, "s" if plan.delay > 1 else ""]
			title += "  ·  %d dégâts" % plan.damage
			if plan.target == "all_enemies": title += " à tous"
		var key := "DualityNow" if mode == 0 else "DualityLater"
		var button := _button(row, key, title, Callable(page, "choose_card").bind(mode))
		button.disabled = not reason.is_empty()
		button.add_theme_color_override("font_color", MINT if mode == 0 else GOLD)
		button.tooltip_text = model.description
		button.accessibility_name = model.name+" · "+title
		if mode == 0 and not button.disabled: button.grab_focus()

static func _memory(page: Control, row: Control, combat, start: int) -> void:
	for child in row.get_children():
		row.remove_child(child)
		child.queue_free()
	var count: int = combat.discard.size()
	_title(row, "Reprise  ·  0 énergie + Épuisement ce tour")
	if count > PAGE_SIZE:
		var previous := _button(row, "MemoryPrevious", "‹", _memory.bind(page,row,combat,start-PAGE_SIZE))
		previous.custom_minimum_size.x = 32
		previous.accessibility_name = "Exemplaires précédents"
		previous.disabled = start == 0
	var end := mini(start+PAGE_SIZE,count)
	# Présenter les plus récents d'abord, sans modifier l'ordre réel de la pile.
	for i in range(start,end):
		var id: int = combat.discard[count-1-i]
		var model: Dictionary = combat.model_for(id)
		var title := "%s n°%d" % [model.name,id]
		var button := _button(row, "Memory_"+str(id), title, Callable(page, "choose_card").bind(id))
		button.custom_minimum_size.x = 212
		button.clip_text = true
		var font := button.get_theme_font("font")
		var size_px := 15
		while size_px > 10 and font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,size_px).x > 194:
			size_px -= 1
		button.add_theme_font_size_override("font_size",size_px)
		button.accessibility_name = "Récupérer "+title
		button.tooltip_text = (title+"\n"+model.get("description",model.get("hint",""))).strip_edges()
		if i == start: button.grab_focus()
	if count > PAGE_SIZE:
		var next := _button(row, "MemoryNext", "›", _memory.bind(page,row,combat,end))
		next.custom_minimum_size.x = 32
		next.accessibility_name = "Exemplaires suivants"
		next.disabled = end == count
		_title(row,"%d–%d / %d" % [start+1,end,count])
