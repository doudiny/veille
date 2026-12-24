extends Node

# La fiche ne reconstruit jamais l'écran couvert. La commande suit la page
# qui la porte et disparaît avec elle, y compris au retour au sanctuaire.
const Sheet = preload("res://src/incarnation_sheet.gd")
const View = preload("res://src/incarnation_view.gd")
var shortcut: Button
var panel: Control
var _focus: Control
var _previous_mode: ProcessMode

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func button(parent: Control) -> Button:
	shortcut = Button.new()
	shortcut.name = "OpenIncarnation"
	shortcut.text = "Personnage  ·  P"
	shortcut.tooltip_text = "Mon incarnation (P) · Caractéristiques, passif et effets en attente"
	shortcut.custom_minimum_size = Vector2(158,36)
	shortcut.add_theme_font_size_override("font_size",16)
	shortcut.add_theme_color_override("font_color",Color("f3cf8b"))
	shortcut.pressed.connect(open)
	parent.add_child(shortcut)
	return shortcut

func _input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo: return
	var toggle: bool = event.keycode == KEY_P and not event.is_command_or_control_pressed() and not event.alt_pressed
	if panel != null:
		# Le deck ou l’inventaire au premier plan traite lui-même Échap.
		if panel.visible and (toggle or event.is_action_pressed("ui_cancel")):
			get_viewport().set_input_as_handled()
			close()
	elif toggle and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and available():
		get_viewport().set_input_as_handled()
		open()

func available() -> bool:
	if not is_instance_valid(shortcut) or not shortcut.is_visible_in_tree() or not shortcut.can_process():
		return false
	var ui = get_parent()
	if ui.journey == null or ui.book.active.is_empty() or ui.artifacts.delivering or ui.finishing or ui.dice != null:
		return false
	if ui.aim.held or (is_instance_valid(ui.spells.socket) and ui.spells.socket.is_moving()):
		return false
	var fight = ui.journey.fight
	return ui.journey.state.mode != "combat" or (fight != null and not fight.formation.phase)

func open() -> void:
	if panel != null or not available(): return
	var ui = get_parent()
	var data := Sheet.snapshot(ui.journey)
	_focus = get_viewport().gui_get_focus_owner()
	_previous_mode = ui.process_mode
	ui.process_mode = Node.PROCESS_MODE_DISABLED
	panel = View.new()
	panel.open(ui,data,ui.stage.impacts.reduced,close,_browse.bind("DeckView"),_browse.bind("RelicInventory"))

func _browse(screen: String) -> void:
	var ui = get_parent()
	if screen == "DeckView":
		ui.browse_cards()
	else:
		ui.browse_relics()
	var child: Control = ui.get_node_or_null(screen)
	if child != null:
		panel.hide()
		# Les deux navigateurs rendent le focus après leur retrait de l’arbre.
		child.tree_exited.connect(panel.show,CONNECT_ONE_SHOT)

func close() -> void:
	var ui = get_parent()
	ui.remove_child(panel)
	panel.queue_free()
	panel = null
	ui.process_mode = _previous_mode
	if is_instance_valid(_focus) and _focus.is_visible_in_tree():
		_focus.grab_focus()
	_focus = null
