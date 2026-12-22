extends "res://veille_visuals/enemies/procession.gd"

# Aperçu du laboratoire. L'acteur reçoit les actions déjà résolues.
const Enemies = preload("cycle_enemies.gd")
const Elites = preload("cycle_elites.gd")
const Boss = preload("cycle_boss.gd")
const Choir = preload("choir_enemies.gd")
const ChoirElites = preload("choir_elites.gd")
const CLIPS = {
	"mourner": ["lament","sob","despair"],
	"blind_copyist": ["strike_out","quill","annotation","tear"],
	"choir_knight": ["guard","strike","stance","sweep"],
	"dissonant_cantor": ["war_song","litany","false_note","howl"],
	"confessor": ["accuse","sentence","repent"],
	"headless_saint": ["march","prayer","gaze","command","behead","frenzy","blind_march"],
	"matron": ["tend","incite","shelter","hit","mourn","flurry","maul","cover"],
	"name_devourer": ["steal","hit","drain","armor","restore"],
	"scribe": ["accuse","protect","hit","rip","sentence","finish"],
	"eraser": ["hit","steal","slash","rip","cleave","advance"],
	"pit_hound": ["bite", "rend", "growl"],
	"penitent": ["scourge", "punish"],
	"undertaker": ["dig", "earth", "shovel"],
	"chain_monk": ["bind", "whip", "strangle"],
	"wax_child": ["flicker", "melt", "combustion"],
	"executioner": ["sharpen", "sentence", "execute", "stagger", "recover"],
	"prior": ["silence", "prayer", "weak_vow", "punish", "meditate"],
	"great_ringer": ["swing", "clapper", "first_bell", "silence", "cracked", "volley",
		"second_bell", "swing_ii", "last_bell"]
}

var model_id := ""
var painter: RefCounted

func configure(id: String) -> void:
	assert(CLIPS.has(id))
	model_id = id
	actions = CLIPS[id].duplicate()
	match id:
		"mourner","blind_copyist","choir_knight","dissonant_cantor","confessor","headless_saint":
			painter = Choir.new()
		"matron","name_devourer","scribe","eraser": painter = ChoirElites.new()
		"executioner", "prior": painter = Elites.new()
		"great_ringer": painter = Boss.new()
		_: painter = Enemies.new()
	sync_state({})

func seek_action(elapsed: float):
	if clip in ["cracked","command","mourn","rip"] and elapsed >= length:
		phase = 2
	super.seek_action(elapsed)

func _draw():
	if painter != null:
		painter.render(self, model_id)
