extends SceneTree
## Planche d’atelier, sans profil ni ouverture de partie.
const Bar = preload("res://src/artifact_bar_view.gd")
const Art = preload("res://veille_visuals/relics/relic_art.gd")
const FACE = preload("res://veille_visuals/Lora_700Bold.ttf")
const STUDIES := [
	["wax","Cœur de cire","Commun"],
	["bell","Cloche fendue","Commun"],
	["thread","Fil d’argent","Commun"],
	["bronze_shard","Éclat de bronze","Sonneur noyé"],
	["forgotten_seal","Sceau des oubliés","Frère sans visage"],
	["broken_oath","Serment brisé","Dernier fidèle"],
]
const ROW := [
	"wax","coffin_nail","beggar_coin","gate_buckle","bronze_shard","watch_gauntlet",
	"thread","hound_fang","bedside_gargoyle","forgotten_seal","rampart_spur","copyist_marker",
	"bell","pilgrim_bread","crossed_missal","hospice_chalice","broken_oath","vespers_hourglass",
	"vigil_inkwell","fourth_seal","gold_tooth","gravedigger_shovel","mortician_needle",
	"dead_kings_treasure","belfry_pendulum",
]
const IVORY := Color("fff3d7")
const GOLD := Color("edbd72")
const MIST := Color("b9d6d6")
const BRASS := Color("89704a")
var sheet := SubViewport.new()
var board := ColorRect.new()

func _initialize() -> void:
	if "--test-profile" not in OS.get_cmdline_user_args() or DisplayServer.get_name() == "headless":
		quit(1)
		return
	sheet.size = Vector2i(1440,970)
	sheet.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(sheet)
	board.size = sheet.size
	board.color = Color("0b1823")
	sheet.add_child(board)
	board.draw.connect(_ornaments)
	_label("V  E  I  L  L  E",164,65,18,GOLD)
	_label("Artefacts de l’abbaye",720,62,41,IVORY,true)
	_label("A T E L I E R     /     3 a . 6 a",1252,65,15,GOLD)
	for i in STUDIES.size():
		var entry: Array = STUDIES[i]
		var x := 280+(i%3)*440
		var y := 237 if i<3 else 557
		_icon(entry[0],Vector2(x,y),202)
		_label(entry[1],x,y+139,28,IVORY,true)
		_label(entry[2],x,y+174,18,MIST if i<3 else GOLD)
	_label("En jeu",720,803,26,GOLD,true)
	var bar := Bar.new()
	bar.position = Vector2(98,841)
	bar.size = Vector2(1244,44)
	board.add_child(bar)
	bar.setup(ROW,{"bronze_shard":"Sonneur noyé"},{},false,Callable())
	_label("25 artefacts     ·     44 px",720,918,16,MIST)
	_finish.call_deferred(bar)

func _demo(bar: Bar) -> void:
	bar.update_states({"bronze_shard":{"count":2},"gate_buckle":{"spent":true}})
	bar.get_node("Artifact_bronze_shard").grab_focus()
	bar.pulse("forgotten_seal")
	bar.arrive("broken_oath",Vector2(1160,557))

func _label(text: String, x: int, y: int, px: int, tint: Color, serif := false) -> void:
	var label := Label.new()
	label.size = Vector2(530,60)
	label.position = Vector2(x,y)-label.size*.5
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.text = text
	label.add_theme_color_override("font_color",tint)
	label.add_theme_font_size_override("font_size",px)
	if serif: label.add_theme_font_override("font",FACE)
	board.add_child(label)

func _icon(id: String, center: Vector2, side: int) -> void:
	var art := Art.new(id)
	art.size = Vector2.ONE*side
	art.position = center-art.size*.5
	board.add_child(art)

func _ornaments() -> void:
	for inset in [16,22]:
		board.draw_rect(Rect2(Vector2.ZERO,board.size).grow(-inset),BRASS if inset == 16 else Color("594934"),false,1)
	board.draw_line(Vector2(60,105),Vector2(1380,105),BRASS)
	for side in [-1,1]:
		board.draw_line(Vector2(720+side*90,805),Vector2(720+side*660,805),BRASS)
		board.draw_line(Vector2(720+side*220,128),Vector2(720+side*220,744),Color("293a45"))
	for i in STUDIES.size():
		var center := Vector2(280+(i%3)*440,237 if i<3 else 557)
		var tint := MIST if i<3 else GOLD
		board.draw_circle(center,103,Color(tint,.04))
		for k in 32:
			var u := Vector2.from_angle(k*TAU/32.0)
			board.draw_line(center+u*56,center+u*(94 if k%2 else 113),Color(tint,.23),1,true)
		for r in [98,103]: board.draw_circle(center,r,Color(tint,.26),false,1,true)

func _finish(bar: Bar) -> void:
	await process_frame
	if "--inventory" in OS.get_cmdline_user_args():
		sheet.size = Vector2i(1280,720)
		var inventory := preload("res://src/relic_inventory_view.gd").new()
		var sample := ["bronze_shard","forgotten_seal","broken_oath","dead_kings_treasure",
				"belfry_pendulum","mortician_needle","gravedigger_shovel","crossed_missal","coffin_nail"]
		var origins := {"dead_kings_treasure":"Boss · 15a","belfry_pendulum":"Boss · 15a","coffin_nail":"Sanctuaire"}
		for i in range(3,6): origins[STUDIES[i][0]] = STUDIES[i][2]
		inventory.open(board,sample,246,origins)
		await process_frame
	elif "--details" in OS.get_cmdline_user_args():
		_demo(bar)
		await create_timer(.23).timeout
	await RenderingServer.frame_post_draw
	var path := "user://tests/artefacts_%d_%d.png" % [OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute("user://tests")
	if sheet.get_texture().get_image().save_png(path) != OK:
		quit(1)
		return
	print("OK / Atelier · ",ProjectSettings.globalize_path(path))
	quit()
