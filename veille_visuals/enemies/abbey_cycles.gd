extends "res://veille_visuals/enemies/procession.gd"

# Aperçu du laboratoire. L'acteur reçoit les actions déjà résolues.
const Enemies = preload("cycle_enemies.gd")
const Elites = preload("cycle_elites.gd")
const Boss = preload("cycle_boss.gd")
const Choir = preload("choir_enemies.gd")
const ChoirElites = preload("choir_elites.gd")
const Ringer = preload("event_ringer.gd")
const Brother = preload("event_brother.gd")
const Faithful = preload("event_knight.gd")
const Abbot = preload("finale_abbot.gd")
const Widow = preload("finale_widow.gd")
const Candles = preload("finale_candles.gd")
const CLIPS = {
	"faceless_abbot": ["read","erase","quill","correction","sentence","missing_page",
		"parasites","ink","tear","last_correction"],
	"candle_widow": ["light","embrace","tears","protect","lament","last_grief",
		"howl","hands","despair","ashes"],
	"candle_father": ["shield"],
	"candle_mother": ["mend"],
	"candle_child": ["strike"],
	"drowned_bell": ["flow","inhale","toll","reflux","listen"],
	"faceless_brother": ["confess","judgement","testimony","absolve","imitate","warrior","mage","rogue","defend"],
	"last_faithful": ["rampart","lance","prayer","extinguish","despair","frenzy","oath"],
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

# Gestes de mise en scène absents du catalogue et de la liste d’intentions.
const EXTRAS = {
	"great_ringer": ["entrance"],
	"faceless_abbot": ["entrance"],
	"candle_widow": ["entrance","loss"],
	"candle_father": ["appear","absorb"],
	"candle_mother": ["appear","absorb"],
	"candle_child": ["appear","absorb"]
}
const TRANSITIONS = ["cracked","command","mourn","rip","extinguish","imitate","missing_page","last_grief"]

var model_id := ""
var painter: RefCounted

func configure(id: String) -> void:
	assert(CLIPS.has(id))
	model_id = id
	actions = CLIPS[id].duplicate()
	match id:
		"faceless_abbot": painter = Abbot.new()
		"candle_widow": painter = Widow.new()
		"candle_father","candle_mother","candle_child": painter = Candles.new()
		"drowned_bell": painter = Ringer.new()
		"faceless_brother": painter = Brother.new()
		"last_faithful": painter = Faithful.new()
		"mourner","blind_copyist","choir_knight","dissonant_cantor","confessor","headless_saint":
			painter = Choir.new()
		"matron","name_devourer","scribe","eraser": painter = ChoirElites.new()
		"executioner", "prior": painter = Elites.new()
		"great_ringer": painter = Boss.new()
		_: painter = Enemies.new()
	sync_state({})

func seek_action(elapsed: float):
	if elapsed >= length:
		if clip in TRANSITIONS: phase = 2
		if clip == "absorb": hide()
	super.seek_action(elapsed)

func _draw():
	if painter != null:
		painter.render(self, model_id)

# La pose est également copiée telle quelle par le contour de ciblage.
func sync_state(unit: Dictionary):
	super.sync_state(unit)
	event_state(unit.get("ai",{}),false)

func event_state(ai: Dictionary, audible := true):
	if model_id == "faceless_brother":
		stance = ai.get("mimic","warrior")
	elif model_id == "drowned_bell":
		var listen: bool = ai.get("intent","") == "listen"
		if listen and stance != "listen" and audible and is_inside_tree():
			_knocks()
		stance = "listen" if listen else ""
	queue_redraw()

func play_action(key: String, destination := Vector2(325,336), duration := 1.08) -> bool:
	if clip in TRANSITIONS and key != clip:
		seek_action(length)
	if model_id == "faceless_brother" and key in ["warrior","mage","rogue"]:
		stance = key
	if key in EXTRAS.get(model_id,[]):
		if not visible: return false
		goal = transform.affine_inverse()*destination
		clip = key
		length = maxf(.001,duration)
		seek_action(0)
		return true
	return super.play_action(key,destination,duration)

# Trois résonances étouffées, sans ressource ni tirage partagé avec le jeu.
func _knocks():
	var stream := AudioStreamWAV.new()
	stream.mix_rate = 22050
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	var data := PackedByteArray()
	data.resize(2*15435)
	for i in 15435:
		var t := float(i % 5145) / stream.mix_rate
		var env := smoothstep(0,.002,t)*exp(-26*t)
		var tone := sin(TAU*143*t) + .6*sin(TAU*229*t) + .25*sin(TAU*493*t)
		data.encode_s16(i*2,roundi(6700*env*tone))
	stream.data = data
	var player := AudioStreamPlayer.new()
	player.stream = stream
	add_child(player)
	player.finished.connect(player.queue_free)
	player.play()
