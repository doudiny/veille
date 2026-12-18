extends RefCounted

const Departure = preload("res://src/departure.gd")
const Data = preload("res://data/duel.gd")
enum Outcome { ACTIVE, VICTORY, DEFEAT }

var _start: Dictionary
var _seed: int
var _rng := RandomNumberGenerator.new()
var draw_pile: Array[int] = []
var hand: Array[int] = []
var discard: Array[int] = []
var hp: int
var enemy_hp: int
var block: int
var energy: int
var turn: int
var outcome: Outcome

func _init(departure: Dictionary, combat_seed: int) -> void:
	_start = departure.duplicate(true)
	_seed = combat_seed
	restart()

func restart() -> void:
	_rng.seed = _seed
	hp = _start.max_hp
	enemy_hp = Data.WATCHER.max_hp
	turn = 0
	outcome = Outcome.ACTIVE
	hand.clear()
	discard.clear()
	draw_pile.assign(range(Data.DECK.size()))
	_shuffle()
	_begin_turn()

func _shuffle() -> void:
	# Array.shuffle() utiliserait le générateur global.
	for i in range(draw_pile.size() - 1, 0, -1):
		var j := _rng.randi_range(0, i)
		var tmp := draw_pile[i]
		draw_pile[i] = draw_pile[j]
		draw_pile[j] = tmp

func _begin_turn() -> void:
	turn += 1
	block = 0
	energy = 3
	var count: int = _start.first_hand if turn == 1 else 5
	for i in count:
		if draw_pile.is_empty():
			draw_pile.assign(discard)
			discard.clear()
			_shuffle()
		hand.append(draw_pile.pop_back())

func intention() -> int:
	var cycle: Array = Data.WATCHER.attacks
	return cycle[(turn - 1) % cycle.size()]

func incoming_damage() -> int:
	return maxi(0, intention() - block)

func preview(card: int) -> Dictionary:
	if not hand.has(card):
		return {}
	var id: String = Data.DECK[card]
	var model: Dictionary = Data.CARDS[id]
	var damage := 0
	var shield := 0
	match id:
		"bash":
			damage = Departure.damage(_start.hero)
		"guard":
			shield = 4 + floori(_start.hero.stats.vitality / 4.0)
		"counter":
			damage = 6 + block
	var reason := ""
	if outcome != Outcome.ACTIVE:
		reason = "Combat terminé"
	elif energy < model.cost:
		reason = "Énergie insuffisante"
	return {
		"id": id, "name": model.name, "cost": model.cost,
		"damage": damage, "block": shield, "reason": reason,
	}

func play(card: int) -> bool:
	var effect := preview(card)
	if effect.is_empty() or not effect.reason.is_empty():
		return false
	energy -= effect.cost
	hand.erase(card)
	discard.append(card)
	block += effect.block
	enemy_hp = maxi(0, enemy_hp - effect.damage)
	if enemy_hp == 0:
		outcome = Outcome.VICTORY
	return true

func end_turn() -> bool:
	if outcome != Outcome.ACTIVE:
		return false
	discard.append_array(hand)
	hand.clear()
	hp = maxi(0, hp - incoming_damage())
	if hp == 0:
		outcome = Outcome.DEFEAT
	else:
		_begin_turn()
	return true
