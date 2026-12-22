extends ColorRect

const Index = preload("res://src/deck_index.gd")
const Card = preload("res://src/card_button.gd")
const FONT = preload("res://veille_visuals/Lora_700Bold.ttf")
const GOLD = Color("ffce82")
const MINT = Color("8ddacb")
const PAPER = Color("e8efec")
const MUTED = Color("a6c1c3")
var inventory: Index
var pile := ""
var tabs := {}
var search := LineEdit.new()
var order := OptionButton.new()
var direction := Button.new()
var filter := OptionButton.new()
var results := Label.new()
var grid := GridContainer.new()
var scroll := ScrollContainer.new()
var heading: Label
var body := RichTextLabel.new()
var preview: Button
var selected: Button
var former_mode: ProcessMode
var previous_focus: Control

static func shortcut(parent: Control, title: String, callback: Callable, emblem := false) -> Button:
	var b := Button.new()
	b.text = title
	b.add_to_group("deck_shortcuts")
	b.add_theme_font_size_override("font_size",16)
	b.add_theme_color_override("font_color",GOLD if emblem else MUTED)
	if emblem:
		b.custom_minimum_size = Vector2(115,32)
		b.alignment = HORIZONTAL_ALIGNMENT_RIGHT
		b.tooltip_text = "Consulter le deck et les piles"
		b.draw.connect(func():
			var y := roundf(b.size.y/2)-8
			b.draw_rect(Rect2(10,y-2,12,16),MINT,false,1.5)
			b.draw_rect(Rect2(14,y+1,12,16),Color("152b36"))
			b.draw_rect(Rect2(14,y+1,12,16),GOLD,false,1.5))
	b.pressed.connect(callback)
	parent.add_child(b)
	return b

func place(item: Control, x: int, y: int, w: int, h: int) -> void:
	add_child(item)
	item.position = Vector2(x,y)
	item.size = Vector2(w,h)

func label(text: String, x: int, y: int, w: int, px: int, tint: Color) -> Label:
	var item := Label.new()
	item.text = text
	item.add_theme_font_size_override("font_size",px)
	item.add_theme_color_override("font_color",tint)
	place(item,x,y,w,px+8)
	return item

func open(host: Control, source: Index, key: String) -> void:
	inventory = source
	name = "DeckView"
	process_mode = Node.PROCESS_MODE_ALWAYS
	previous_focus = host.get_viewport().gui_get_focus_owner()
	former_mode = host.process_mode
	host.add_child(self)
	host.process_mode = Node.PROCESS_MODE_DISABLED
	z_index = 20
	color = Color("091621")
	size = Vector2(1280,720)
	var title := label("Cartes de l’incarnation",38,17,650,30,PAPER)
	title.add_theme_font_override("font",FONT)
	label("EN COMBAT" if source.in_combat else "AVENTURE",435,31,230,14,MINT)
	var close_button := Button.new()
	close_button.name = "Close"
	close_button.text = "Fermer    ×"
	close_button.pressed.connect(close)
	place(close_button,1090,18,152,39)
	var x := 38
	for id in source.piles:
		var b := Button.new()
		b.text = "%s   %d" % [Index.PILES[id],source.piles[id].size()]
		b.toggle_mode = true
		var style := StyleBoxFlat.new()
		style.bg_color = Color("112938")
		style.border_color = Color("38606a")
		style.border_width_bottom = 2
		b.add_theme_stylebox_override("normal",style)
		var active := style.duplicate()
		active.bg_color = Color("243d46")
		active.border_color = GOLD
		b.add_theme_stylebox_override("pressed",active)
		b.add_theme_stylebox_override("hover_pressed",active)
		b.add_theme_color_override("font_pressed_color",GOLD)
		b.add_theme_color_override("font_hover_pressed_color",GOLD)
		b.pressed.connect(switch_to.bind(id))
		place(b,x,76,194,39)
		x += 202
		tabs[id] = b
	search.placeholder_text = "Nom ou #numéro"
	search.clear_button_enabled = true
	search.text_changed.connect(func(_s): refresh())
	place(search,38,134,240,36)
	filter.fit_to_longest_item = false
	filter.item_selected.connect(func(_i): refresh())
	place(filter,290,134,244,36)
	label("Trier par",551,140,75,16,MUTED)
	order.item_selected.connect(func(_i): refresh())
	place(order,626,134,159,36)
	direction.toggle_mode = true
	direction.text = "↑"
	direction.tooltip_text = "Inverser le tri"
	direction.toggled.connect(func(back):
		direction.text = "↓" if back else "↑"
		refresh())
	place(direction,794,134,50,36)
	results.add_theme_color_override("font_color",MUTED)
	place(results,38,180,810,28)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	place(scroll,38,216,809,463)
	scroll.add_child(grid)
	grid.columns = 4
	grid.add_theme_constant_override("h_separation",14)
	grid.add_theme_constant_override("v_separation",14)
	heading = label("",900,144,330,20,GOLD)
	heading.add_theme_font_override("font",FONT)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.focus_mode = Control.FOCUS_ALL
	body.accessibility_name = "Détail de l’exemplaire"
	body.add_theme_color_override("default_color",PAPER)
	body.add_theme_constant_override("line_separation",3)
	body.add_theme_font_size_override("normal_font_size",15)
	place(body,901,409,320,249)
	switch_to(key)
	close_button.grab_focus()

func _draw() -> void:
	draw_rect(Rect2(877,130,365,549),Color("102430"))
	draw_rect(Rect2(877,130,365,549),Color("426066"),false,1)
	draw_line(Vector2(38,697),Vector2(1242,697),Color("425559"),1)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()

func close() -> void:
	var host := get_parent()
	host.process_mode = former_mode
	host.remove_child(self)
	queue_free()
	if is_instance_valid(previous_focus) and previous_focus.is_visible_in_tree():
		previous_focus.grab_focus()

func switch_to(key: String) -> void:
	pile = key
	for id in tabs: tabs[id].set_pressed_no_signal(id == pile)
	filter.clear()
	filter.add_item("Tous les exemplaires")
	filter.set_item_metadata(0,{})
	order.clear()
	for field in inventory.fields(pile):
		order.add_item(Index.FIELDS[field])
		order.set_item_metadata(order.item_count-1,field)
		if field in ["number","name"]: continue
		var values := []
		for row in inventory.piles[pile]:
			if row.has(field) and row[field] not in values: values.append(row[field])
		values.sort()
		for value in values:
			filter.add_item(Index.FIELDS[field]+" · "+str(value))
			filter.set_item_metadata(filter.item_count-1,{field:value})
	if pile == "draw" and order.item_count > 1: order.select(1)
	direction.set_pressed_no_signal(false)
	direction.text = "↑"
	search.text = ""
	refresh()

func refresh() -> void:
	for node in grid.get_children():
		grid.remove_child(node)
		node.queue_free()
	selected = null
	clear_preview()
	scroll.scroll_vertical = 0
	var sort_key: String = order.get_selected_metadata() if order.item_count else "number"
	var rows := inventory.select(pile,sort_key,direction.button_pressed,search.text,filter.get_selected_metadata())
	results.text = "%d / %d cartes" % [rows.size(),inventory.piles[pile].size()]
	if pile == "draw": results.text += "     ·     L’ordre de pioche reste secret."
	if rows.is_empty():
		heading.text = "Aucune carte" if inventory.piles[pile].is_empty() else "Aucun résultat"
		return
	for row in rows:
		var b := make_card(row)
		b.custom_minimum_size.x = 185
		b.toggle_mode = true
		b.pressed.connect(inspect.bind(row,b))
		grid.add_child(b)
		if not selected: inspect(row,b)

func make_card(row: Dictionary) -> Button:
	var plan: Dictionary = row.plan.duplicate()
	plan.reason = ""
	if row.has("upgrade"): plan.upgrade_id = row.upgrade
	var b := Card.new(plan,false,"Cible",0,row.model)
	var title := "%s n°%d" % [row.name,row.number]
	b.accessibility_name = title+" · "+Card.payment(plan)
	b.tooltip_text = title+"\n"+b.tooltip_text
	return b

func clear_preview() -> void:
	if is_instance_valid(preview):
		remove_child(preview)
		preview.queue_free()
		preview = null
	body.text = ""
	body.accessibility_description = ""

func inspect(row: Dictionary, b: Button) -> void:
	if selected: selected.set_pressed_no_signal(false)
	selected = b
	selected.set_pressed_no_signal(true)
	clear_preview()
	heading.text = row.name
	var size_px := 20
	while size_px > 14 and FONT.get_string_size(row.name,HORIZONTAL_ALIGNMENT_LEFT,-1,size_px).x > 324:
		size_px -= 1
	heading.add_theme_font_size_override("font_size",size_px)
	preview = make_card(row)
	preview.focus_mode = Control.FOCUS_NONE
	preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place(preview,955,185,210,202)
	if row.model.id == "mage.c10":
		# Le descriptif du D20 est commun au Deck et au survol. Le catalogue reste intact.
		row = row.duplicate()
		row.model = row.model.duplicate()
		row.model.description = Card.Summary.description(row.plan)
	body.text = inventory.details(row)
	if row.model.has("pact") and not row.model.has("description"):
		body.text += "\n"+Card.pact_text(row.model.pact)
	body.accessibility_description = body.text
	body.scroll_to_line(0)
