extends SceneTree
## Planche d’atelier indépendante des catalogues et du profil.
const Art = preload("res://veille_visuals/relics/relic_art.gd")
const Motifs = preload("res://veille_visuals/folio/motifs.gd")
const CARDS := [
	["warrior.l05","Guerrier","Sortie de siège","Gagne 12 d’armure. Au début de ton prochain tour, avant la perte de l’armure, inflige à tous les ennemis le double de l’armure restante. Épuisement."],
	["mage.l07","Reliquaire","Messe de minuit","Incantation 1. Inflige 12 dégâts à tous les ennemis. Si une autre incantation attend à la résolution, inflige de nouveau 12 dégâts à tous. Épuisement."],
	["rogue.l10","Pilleur de tombes","Le grand partage","Inflige 14 dégâts à tous les ennemis. Gagne 10 PO par ennemi non invoqué tué par cette attaque. Épuisement."]
]
const RELICS := [
	["watch_gauntlet","Gantelet du guet","Guerrier   ·   Niv. 4",false],
	["rampart_spur","Éperon du rempart","Guerrier   ·   Niv. 8",true],
	["vigil_inkwell","Encrier de veille","Reliquaire   ·   Niv. 4",false],
	["fourth_seal","Quatrième sceau","Reliquaire   ·   Niv. 8",true],
	["gold_tooth","Dent en or","Pilleur   ·   Niv. 2",false],
	["gravedigger_shovel","Pelle du Fossoyeur","Pilleur   ·   Niv. 4",true],
	["mortician_needle","Aiguille du croque-mort","Pilleur   ·   Niv. 8",true]
]
const GOLD := Color("edbd72")
const IVORY := Color("f4efdc")
const SILVER := Color("c9dfdc")
const BRASS := Color("917148")
var sheet := SubViewport.new()
var face := FontFile.new()
var board := ColorRect.new()

func _initialize() -> void:
	if "--test-profile" not in OS.get_cmdline_user_args() or DisplayServer.get_name() == "headless":
		quit(1)
		return
	face.data = FileAccess.get_file_as_bytes("res://veille_visuals/Lora_700Bold.ttf")
	sheet.size = Vector2i(1600,1130)
	sheet.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(sheet)
	board.size = sheet.size
	board.color = Color("0b1823")
	sheet.add_child(board)
	board.draw.connect(_ornaments)
	_label("V  E  I  L  L  E",190,66,290,18,GOLD)
	_label("Gravures de maîtrise",800,66,900,42,IVORY,true)
	_label("A B B A Y E",1400,66,300,16,GOLD)
	for i in CARDS.size():
		var entry: Array = CARDS[i]
		var x := 304+i*496
		_label(entry[1].to_upper()+"    ·    NIVEAU 10",x,134,460,16,GOLD)
		_emblem(x,260,211,entry[0])
		_label(entry[2],x,386,478,28,IVORY,true)
		_label("Légendaire   ·   2 énergies",x,420,462,18,GOLD)
		_label(entry[3],x,490,445,18,SILVER,false,114)
	_label("Artefacts",800,584,390,27,GOLD,true)
	for i in RELICS.size():
		var entry: Array = RELICS[i]
		var x := 233+i*378 if i<4 else 304+(i-4)*496
		var y := 706 if i<4 else 947
		var icon := Art.new(entry[0])
		icon.size = Vector2(176,176)
		icon.position = Vector2(x,y)-icon.size*.5
		board.add_child(icon)
		_label(entry[1],x,y+111,375,23,IVORY,true)
		var rank := "Rare" if entry[3] else "Commun"
		_label(entry[2]+"   ·   "+rank,x,y+141,375,16,Color("94c6ff") if entry[3] else SILVER)
	_finish.call_deferred()

func _label(text: String, x:int, y:int, w:int, px:int, tint:Color, serif:=false, h:=42) -> void:
	var label := Label.new()
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size = Vector2(w,h)
	label.position = Vector2(x,y) - label.size*.5
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.text = text
	label.add_theme_color_override("font_color",tint)
	label.add_theme_constant_override("line_spacing",0)
	label.add_theme_font_size_override("font_size",px)
	if serif: label.add_theme_font_override("font",face)
	board.add_child(label)

func _emblem(x:int, y:int, side:int, id:String) -> void:
	var icon := Control.new()
	icon.size = Vector2.ONE*side
	icon.position = Vector2(x,y)-icon.size*.5
	board.add_child(icon)
	icon.draw.connect(Motifs.paint.bind(icon, Rect2(Vector2.ZERO,icon.size),Motifs.Mastery.EMBLEMS[id],3))

func _ornaments() -> void:
	for inset in [16,22]:
		board.draw_rect(Rect2(Vector2.ZERO,board.size).grow(-inset),BRASS if inset == 16 else Color("594934"),false,1)
	board.draw_line(Vector2(60,106),Vector2(1540,106),BRASS)
	for side in [-1,1]:
		board.draw_line(Vector2(800+side*248,130),Vector2(800+side*248,533),Color("36444e"))
		board.draw_line(Vector2(800+side*95,584),Vector2(800+side*740,584),BRASS)
	for i in CARDS.size(): _halo(Vector2(304+i*496,260),106,GOLD)
	for i in RELICS.size():
		var x := 233+i*378 if i<4 else 304+(i-4)*496
		_halo(Vector2(x,706 if i<4 else 947),90,Color("94c6ff") if RELICS[i][3] else SILVER)

func _halo(center:Vector2, radius:float, ink:Color) -> void:
	board.draw_circle(center,radius,Color(ink,.04))
	for k in 32:
		var u := Vector2.from_angle(k*TAU/32.0)
		board.draw_line(center+u*radius*.48,center+u*radius*(.9 if k%2 else 1.08),Color(ink,.25),1,true)
	for r in [radius*.95,radius]: board.draw_circle(center,r,Color(ink,.26),false,1,true)

func _finish() -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var path := "user://tests/maitrise_%d_%d.png" % [OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute("user://tests")
	if sheet.get_texture().get_image().save_png(path) != OK:
		quit(1)
		return
	print("OK / Atelier · ",ProjectSettings.globalize_path(path))
	quit()
