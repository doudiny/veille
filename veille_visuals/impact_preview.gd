extends SceneTree
## Atelier indépendant, sans accès au profil de jeu.
const FX = preload("res://veille_visuals/combat_impacts.gd")
const ACTOR = preload("res://veille_visuals/enemies/abbey_cycles.tscn")
const FACE = preload("res://veille_visuals/Lora_700Bold.ttf")
const LABELS := {
	"slash":"Entaille", "critical":"Critique", "shield":"Armure", "block":"Blocage", "break":"Rupture",
	"heal":"Soin","poison":"Poison","magic":"Sort","debuff":"Malus","rage":"Rage"
}

var fx := FX.new()
var shaken := false
var amount := 0
var out := ""

func _initialize() -> void:
	if not OS.is_debug_build() or "--test-profile" not in OS.get_cmdline_user_args() or DisplayServer.get_name() == "headless":
		quit(1)
		return
	create_timer(30).timeout.connect(func(): quit(1))
	call_deferred("sheet")

func target(i: int) -> Vector2:
	return Vector2(160+240*(i%5),202+284*floori(i/5.0))

func text(value: String, center: Vector2, pt: int, color: Color) -> Label:
	var line := Label.new()
	line.text = value
	line.add_theme_font_override("font",FACE)
	line.add_theme_font_size_override("font_size",pt)
	line.add_theme_color_override("font_color",color)
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	line.size = Vector2(680,43)
	line.position = center-line.size*.5
	root.add_child(line)
	return line

func prepare() -> void:
	var bg := ColorRect.new()
	bg.size = Vector2(1280,720)
	bg.color = Color("101b29")
	root.add_child(bg)
	for i in LABELS.size():
		var point := target(i)
		var tile := ColorRect.new()
		tile.color = Color("385162")
		tile.size = Vector2(234,224)
		tile.position = point-tile.size*.5
		root.add_child(tile)
		var actor = ACTOR.instantiate()
		root.add_child(actor)
		actor.configure("faceless_brother")
		actor.position = point+Vector2(0,100)
		actor.scale = Vector2(.58,.58)
		actor.motion = false
		actor.set_process(false)
		actor.sync_state({"ai":{"phase":1}})
		text(LABELS[LABELS.keys()[i]],point+Vector2(0,147),20,Color("fff0ca"))
	root.add_child(fx)
	fx.emitted.connect(func(_kind, _at): amount += 1)
	fx.shake.connect(func(offset): shaken = shaken or offset != Vector2.ZERO)

func sheet() -> void:
	root.size = Vector2i(1280,720)
	out = "user://tests/impacts_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	assert(DirAccess.make_dir_recursive_absolute(out) == OK)
	print(ProjectSettings.globalize_path(out))
	prepare()
	var title := text("",Vector2(640,53),30,Color("f6ce82"))
	for quiet in [false,true]:
		title.text = "Veille   ·   "+("Effets réduits" if quiet else "Impacts de combat")
		await process_frame
		amount = 0
		shaken = false
		fx.reduced = quiet
		for i in LABELS.size(): fx.burst(LABELS.keys()[i],target(i))
		assert(fx.busy() and amount == LABELS.size())
		for i in 8: await process_frame
		await RenderingServer.frame_post_draw
		var sheet_image := root.get_texture().get_image()
		assert(sheet_image.save_png(out.path_join("reduits.png" if quiet else "impacts.png")) == OK)
		for i in 30: await process_frame
		assert(shaken != quiet and not fx.busy())
		amount = 0
		for i in 5: fx.burst("slash",target(0),-1)
		assert(fx.busy() and amount == 5)
		for i in 21: await process_frame
		assert(fx.busy())
		fx.clear()
		assert(not fx.busy())
	print("OK / Atelier 3a.3b · dix impacts, mode réduit, salve et arrêt")
	quit(0)
