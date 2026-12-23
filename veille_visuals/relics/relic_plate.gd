extends SceneTree
## Rendu autonome sur le profil de test. Aucune partie chargée.
const Art = preload("res://veille_visuals/relics/relic_art.gd")
const LABELS := [
	["coffin_nail", "Clou de cercueil"], ["gate_buckle", "Boucle du portier"],
	["copyist_marker", "Signet du copiste"], ["pilgrim_bread", "Pain du pèlerin"],
	["beggar_coin", "Obole du quêteur"], ["hound_fang", "Croc du limier"],
	["bedside_gargoyle", "Gargouille de chevet"], ["crossed_missal", "Missel raturé"],
	["hospice_chalice", "Calice de l’hospice"], ["vespers_hourglass", "Sablier des vêpres"],
	["dead_kings_treasure", "Le Trésor des rois morts"], ["belfry_pendulum", "Le Balancier du beffroi"]
]

var plate := SubViewport.new()

func _initialize():
	if not "--test-profile" in OS.get_cmdline_user_args() or DisplayServer.get_name() == "headless":
		quit(1)
		return
	var portrait := "--gargoyle" in OS.get_cmdline_user_args()
	plate.size = Vector2i(980,520) if portrait else Vector2i(1600,1040)
	plate.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(plate)
	if portrait:
		var page := ColorRect.new()
		page.color = Color("0c1821")
		page.size = plate.size
		plate.add_child(page)
		for i in 3:
			var side: int = [440,128,64][i]
			var icon := Art.new("bedside_gargoyle")
			icon.size = Vector2(side,side)
			icon.position = Vector2([250,605,840][i],240)-icon.size*.5
			page.add_child(icon)
			var note := Label.new()
			note.text = ["Gargouille de chevet","128 px","64 px"][i]
			note.position = Vector2([250,605,840][i]-125,448)
			note.size.x = 250
			note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			note.add_theme_color_override("font_color",Color("e3af66"))
			note.add_theme_font_size_override("font_size",21)
			page.add_child(note)
		finish.call_deferred()
		return
	var board := Plate.new()
	board.size = plate.size
	plate.add_child(board)
	for i in LABELS.size():
		var icon := Art.new(LABELS[i][0])
		icon.size = Vector2(192,192)
		icon.position = board.at(i)-Vector2(96,98)
		board.add_child(icon)
	finish.call_deferred()

func finish():
	await process_frame
	await RenderingServer.frame_post_draw
	var file := "user://tests/reliques_%s_%s.png" % [OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute("user://tests")
	if plate.get_texture().get_image().save_png(file) != OK:
		quit(1)
		return
	print("OK / Atelier · ",ProjectSettings.globalize_path(file))
	quit()

class Plate extends Control:
	const GOLD := Color("e3af66")
	const PAPER := Color("f1e8d5")
	func at(i:int) -> Vector2:
		return Vector2(239+374*(i%4),234+296*floori(i/4.0))
	var face := FontFile.new()
	func _draw():
		face.data = FileAccess.get_file_as_bytes("res://veille_visuals/Lora_700Bold.ttf")
		var sans := ThemeDB.fallback_font
		draw_rect(Rect2(0,0,1600,1040),Color("0c1821"))
		for k in [20,25]:
			draw_rect(Rect2(k,k,1600-2*k,1040-2*k),Color("836445") if k == 20 else Color("554636"),false,1)
		draw_string(face,Vector2(0,80),"Les douze reliques",HORIZONTAL_ALIGNMENT_CENTER,1600,43,PAPER)
		draw_string(sans,Vector2(60,73),"V  E  I  L  L  E",HORIZONTAL_ALIGNMENT_LEFT,400,18,GOLD)
		draw_string(sans,Vector2(1050,73),"A B B A Y E    D E S    A B S E N T S",HORIZONTAL_ALIGNMENT_RIGHT,480,15,GOLD)
		for i in LABELS.size():
			var o := at(i)
			var grade := 0 if i<5 else 1 if i<10 else 2
			var c: Color = [Color("b1c5c5"), Color("80bfff"), GOLD][grade]
			var tier: String = ["C O M M U N E","R A R E","L É G E N D A I R E"][grade]
			draw_line(o+Vector2(-187,-119),o+Vector2(187,-119),Color("554636"),1)
			for k in 47:
				draw_circle(o,117-k*2,Color(c,.0035))
			for k in 32:
				var u := Vector2.from_angle(TAU*k/32)
				draw_line(o+u*36,o+u*(87 if k%2 else 97),Color(c,.24),1,true)
			draw_arc(o,88,0,TAU,100,Color(c,.3),1,true)
			draw_arc(o,92,0,TAU,100,Color(c,.16),1,true)
			draw_string(face,o+Vector2(-183,122),LABELS[i][1],HORIZONTAL_ALIGNMENT_CENTER,366,24,PAPER)
			draw_string(sans,o+Vector2(-180,151),tier,HORIZONTAL_ALIGNMENT_CENTER,360,14,c)
