extends ColorRect

const Art = preload("res://veille_visuals/relics/relic_art.gd")
const Relics = preload("res://src/event_relics.gd")
const FontTitle = preload("res://veille_visuals/Lora_700Bold.ttf")
const Tip = preload("res://src/artifact_tip_view.gd")
const INK := Color("0d1b24")
const GOLD := Color("f3cf8b")

var former_mode: ProcessMode
var former_focus: Control

static func shortcut(host, parent: Control, owned: Array) -> Button:
	var b := Button.new()
	b.name = "RelicInventoryButton"
	b.text = "◆  Artefacts  ·  %d" % owned.size()
	b.custom_minimum_size = Vector2(134,32)
	b.add_theme_font_size_override("font_size",15)
	b.add_theme_color_override("font_color",GOLD)
	b.tooltip_text = "Consulter les artefacts et leurs effets"
	b.pressed.connect(host.browse_relics)
	parent.add_child(b)
	return b

func caption(parent: Control, value: String, box: Rect2, px: int, tint: Color, title := false) -> Label:
	var l := Label.new()
	l.position = box.position
	l.size = box.size
	l.text = value
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_color_override("font_color",tint)
	l.add_theme_font_size_override("font_size",px)
	if title: l.add_theme_font_override("font",FontTitle)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(l)
	return l

func tile(grid: GridContainer, id: String, amount: int, origin: String) -> void:
	var rank: String = Relics.rarity(id)
	var tint: Color = Tip.TINTS.get(rank,GOLD)
	var item := Panel.new()
	item.custom_minimum_size = Vector2(378,137)
	var plate := StyleBoxFlat.new()
	plate.bg_color = Color("162a35")
	plate.border_color = tint.darkened(.54)
	plate.set_border_width_all(1)
	plate.border_width_left = 3
	plate.set_corner_radius_all(6)
	item.add_theme_stylebox_override("panel",plate)
	grid.add_child(item)
	var title: String = Relics.name_of(id)
	var detail: String = Relics.effect(id)
	var image := Art.new(id)
	# Les graduations du Balancier dépassent le carré de la gravure.
	var side := 64.0 if id == "belfry_pendulum" else 86.0
	image.size = Vector2.ONE * side
	image.position = Vector2(49,65) - image.size * 0.5
	item.add_child(image)
	var line: String = Tip.TITLES.get(rank,"Événement")
	if id == "dead_kings_treasure": line += "   ·   +%d DEX et CHC" % floori(amount/100.0)
	caption(item,line.to_upper(),Rect2(98,10,270,18),12,tint)
	caption(item,title,Rect2(98,30,272,27),18,Color("fff3d7"),true)
	var body := caption(item,detail,Rect2(98,58,266,1),15,Color("ccdcdd"))
	# Une longue condition de déclenchement peut occuper quatre lignes.
	body.add_theme_constant_override("line_spacing",0)
	var end := 58 + body.get_line_count()*body.get_line_height()
	item.tooltip_text = title+"\n"+line+"\n"+detail
	if not origin.is_empty():
		var source := "Origine · "+origin
		caption(item,source,Rect2(98,end+5,266,18),13,tint)
		item.tooltip_text += "\n"+source
		end += 23
	item.custom_minimum_size.y = maxf(137,end+9)
	item.accessibility_name = item.tooltip_text

func open(host: Control, owned: Array, gold: int, origins := {}) -> void:
	name = "RelicInventory"
	former_mode = host.process_mode
	former_focus = host.get_viewport().gui_get_focus_owner()
	process_mode = Node.PROCESS_MODE_ALWAYS
	host.add_child(self)
	host.process_mode = Node.PROCESS_MODE_DISABLED
	z_index = 20
	size = Vector2(1280,720)
	color = INK
	caption(self,"Artefacts de l’incarnation",Rect2(48,15,620,46),30,GOLD,true)
	caption(self,"Effets automatiques    ·    %d PO" % gold, Rect2(50,64,840,24),16,Color("9ddacb"))
	var done := Button.new()
	done.name = "Close"
	done.text = "Fermer    ×"
	done.position = Vector2(1070,34)
	done.size = Vector2(150,40)
	done.pressed.connect(close)
	add_child(done)
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(48,105)
	scroll.size = Vector2(1186,588)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation",14)
	grid.add_theme_constant_override("v_separation",11)
	scroll.add_child(grid)
	for id in owned: tile(grid,id,gold,origins.get(id,""))
	done.grab_focus()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()

func close() -> void:
	var host := get_parent()
	host.process_mode = former_mode
	host.remove_child(self)
	queue_free()
	if is_instance_valid(former_focus) and former_focus.is_visible_in_tree():
		former_focus.grab_focus()
