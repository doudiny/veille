extends Control

# Les portraits et l'entrée n'utilisent que l'identité déjà tirée par la carte.
const Field = preload("res://src/formation.gd")
const Actor = preload("res://veille_visuals/enemies/abbey_cycles.tscn")
const FontTitle = preload("res://veille_visuals/Lora_700Bold.ttf")
const IVORY = Color("fff0d6")
const GOLD = Color("edbf78")
const CYAN = Color("9fd5d1")
const NIGHT = Color("09131df5")
const TIME := 2.1
const BOSSES = {
	"great_ringer":["Sommet du beffroi","« Chaque geste de ta main fait vibrer ma cloche. »",
		"Chaque carte renforce le Glas.\nPrépare des tours courts."],
	"faceless_abbot":["Salle des noms","« Ton nom est ici. Il me reste à le rayer. »",
		"Il efface tes cartes. Retire-lui\n%d PV pour en reprendre une."],
	"candle_widow":["Chapelle des absents","« Laisse-les brûler. Je reconnais encore leurs voix. »",
		"Ses cierges la protègent.\nLes briser nourrit sa Rage."]
}

var ui
var elapsed := 0.0
var done := false
var proclamation := Control.new()

static func portrait(board, id: String, cx: int) -> void:
	var miniature := Control.new()
	miniature.name = "BossPortrait"
	miniature.mouse_filter = MOUSE_FILTER_IGNORE
	miniature.position = Vector2(cx-103,97)
	miniature.size = Vector2(206,98)
	miniature.clip_contents = true
	board.add_child(miniature)
	miniature.draw.connect(func():
		miniature.draw_circle(Vector2(103,54),43,Color("39232a"))
		miniature.draw_arc(Vector2(103,54),43,0,TAU,60,Color("9f704e"),1.5,true)
		for x in [12,150]:
			miniature.draw_line(Vector2(x,55),Vector2(x+44,55),Color("81614a"),1.0))
	var icon = Actor.instantiate()
	icon.configure(id)
	icon.sync_state({})
	icon.motion = false
	icon.position = Vector2(109,96)
	icon.scale = Vector2.ONE*.28
	miniature.add_child(icon)
	icon.set_process(false)
	var text: String = BOSSES[id][2]
	if id == "faceless_abbot":
		text = text % Field.models_for(board.j.state.world.version).faceless_abbot.return_every
	var hint: Label = board.text_at(text,cx-118,198,236,14,CYAN)
	hint.name = "BossHint"

func open(host, key: String, line: String) -> void:
	ui = host
	name = "BossIntro"
	ui.page.add_child(self)
	custom_minimum_size = Vector2(1120,630)
	var actor = ui.stage.view.figures.get(ui.combat.formation.units[0].id)
	if actor:
		actor.play_action("entrance", Vector2(325,336),TIME)
	add_child(proclamation)
	proclamation.position = Vector2(-80,-8)
	proclamation.size = Vector2(1280,720)
	var info: Array = BOSSES[key]
	_line(info[0].to_upper(),24,122,675,30,16,GOLD)
	_line(ui.Encounters.group(key).name,24,162,675,67,43,IVORY,true)
	_line(info[1] if line.is_empty() else line,93,253,537,138,21,CYAN,true,true)
	var skip := Button.new()
	skip.name = "SkipIntro"
	skip.text = "Passer"
	skip.position = Vector2(916,552)
	skip.size = Vector2(172,44)
	skip.pressed.connect(finish)
	add_child(skip)
	skip.grab_focus()
	_animate()

func _line(value: String, x: int, y: int, w: int, h: int, px: int, tint: Color, serif := false, wrap := false) -> void:
	# Donner sa largeur au libellé vide avant que Godot calcule le minimum
	# d'une longue réplique sur une seule ligne.
	var label: Label = ui.label_at(proclamation,"",px,tint)
	if serif: label.add_theme_font_override("font",FontTitle)
	if wrap: label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.position = Vector2(x,y)
	label.size = Vector2(w,h)
	label.text = value

func _process(delta: float) -> void:
	elapsed += delta
	if elapsed >= TIME:
		finish()
	else:
		_animate()

func _animate() -> void:
	var progress := smoothstep(0,.23,elapsed)
	proclamation.position.x = -80 if ui.stage.impacts.reduced else -80-20*(1-progress)
	proclamation.modulate.a = (.58+.42*progress)*(1-smoothstep(TIME-.16,TIME,elapsed))
	queue_redraw()

func _draw() -> void:
	draw_set_transform(Vector2(-80,-45))
	draw_rect(Rect2(0,0,1280,720),Color("030b1448"))
	draw_rect(Rect2(0,0,1280,57),NIGHT)
	draw_rect(Rect2(0,547,1280,173),NIGHT)
	draw_colored_polygon(PackedVector2Array([Vector2(0,125),Vector2(656,125),Vector2(724,295),Vector2(656,483),Vector2(0,483)]),Color("09131d"))
	draw_polyline(PackedVector2Array([Vector2(0,132),Vector2(651,132),Vector2(716,295),Vector2(651,476),Vector2(0,476)]),Color("ab8051"),2,true)
	draw_line(Vector2(213,281),Vector2(510,281),GOLD)
	draw_line(Vector2(0,547),Vector2(1280*(1-elapsed/TIME),547),GOLD,2)
	draw_set_transform(Vector2.ZERO)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		finish()

func finish() -> void:
	if done: return
	done = true
	set_process(false)
	ui.stage.sync(ui.combat,ui.hero.race_id,ui.hero.id)
	ui.show_combat()
