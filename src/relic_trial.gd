extends "res://src/abbey_view.gd"

const Rules = preload("res://src/departure.gd")
const Art = preload("res://veille_visuals/relics/relic_art.gd")

func open(host) -> void:
	ui = host
	j = host.journey
	ui.clear_page()
	ui.stage.suspend()
	name = "RelicTrial"
	ui.page.add_child(self)
	custom_minimum_size = Vector2(1120,630)
	text_at("A B B A Y E    /    M O N D E   I",0,32,1120,15,GREEN)
	text_at("L’abbaye traversée",0,67,1120,38,PALE,true)
	var choice: Dictionary = j.book.history.back().boss_choice
	if choice.has("relic"):
		var icon := Art.new(choice.relic)
		icon.position = Vector2(488,133)
		icon.size = Vector2(144,144)
		add_child(icon)
		text_at(J.Relics.name_of(choice.relic),0,278,1120,30,GOLD,true)
		var detail := text_at(J.Relics.effect(choice.relic),160,326,800,18,PALE)
		detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	else:
		text_at("+%d" % choice.amount,0,161,1120,68,GOLD,true)
		text_at(Rules.STAT_LABELS[choice.stat],0,261,1120,31,PALE,true)
		text_at("Caractéristique renforcée pour cette incarnation",0,322,1120,18,GREEN)
	text_at("Fragment reçu   ·   "+J.Events.FRAGMENTS[j.state.world.boss],0,398,1120,19,GOLD)
	text_at("Victoire enregistrée. Tu peux essayer ton gain face au Guetteur sans modifier ton bilan.",0,454,1120,17,MUTED)
	action("Essayer le gain",260,535,290,ui.start_relic_trial).name = "TrialButton"
	action("Retour aux profils",570,535,290,ui.show_classes)

func _draw() -> void:
	draw_line(Vector2(190,133),Vector2(930,133),Color("4b6263"),1)
	draw_line(Vector2(190,380),Vector2(930,380),Color("4b6263"),1)
