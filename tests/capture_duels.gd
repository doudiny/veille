extends SceneTree

const Reference = preload("res://tests/duel_regression_checks.gd")
const Store = preload("res://src/profile_store.gd")
const Book = preload("res://src/chronicle.gd")

func _initialize() -> void:
	if not OS.is_debug_build() or not OS.get_cmdline_user_args().has("--capture"):
		quit(1)
		return
	var results := Reference.references()
	if results.get("hashes", []).size() != 1000 or results.get("details", []).size() != 30:
		quit(1)
		return
	var file := FileAccess.open(Reference.ROOT + "duels.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(results, "\t") + "\n")
	file.close()
	# Les profils historiques ne peuvent être produits que par le moteur v1.
	if Store.VERSION == 1:
		for n in [1, 2, 7]:
			var options := Reference.Rules.generate_base(n) if n == 1 else Reference.Rules.generate(n)
			var start := Reference.Rules.start(n, options.classes[2], options.artifacts[1])
			var fight := Reference.Combat.new(start, n)
			var book := Book.new()
			assert(book.begin(start, fight))
			for card in fight.hand:
				if fight.preview(card).attack:
					assert(fight.play(card))
					break
			assert(book.record(fight))
			var store := Store.new("user://tests/capture_%d" % OS.get_process_id())
			assert(store.save(book))
			file = FileAccess.open(Reference.ROOT + "v1_%d.json" % n, FileAccess.WRITE)
			file.store_string(FileAccess.get_file_as_string(store.path))
			file.close()
	print("CAPTURE_OK")
	quit()
