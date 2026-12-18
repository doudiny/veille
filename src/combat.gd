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
var metrics: Dictionary

func _init(departure: Dictionary, combat_seed: int) -> void:
	_start = departure.duplicate(true)
	_seed = combat_seed
	restart()

func restart() -> void:
	metrics = {"damage_dealt": 0, "damage_taken": 0, "largest_hit": 0,
		"kills": 0, "cards_played": 0, "blocked": 0}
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
	var previous_hp := enemy_hp
	enemy_hp = maxi(0, enemy_hp - effect.damage)
	var dealt := previous_hp - enemy_hp
	metrics.damage_dealt += dealt
	metrics.largest_hit = maxi(metrics.largest_hit, dealt)
	metrics.cards_played += 1
	if enemy_hp == 0:
		metrics.kills += 1
		outcome = Outcome.VICTORY
	return true

func end_turn() -> bool:
	if outcome != Outcome.ACTIVE:
		return false
	discard.append_array(hand)
	hand.clear()
	var previous_hp := hp
	metrics.blocked += mini(block, intention())
	hp = maxi(0, hp - incoming_damage())
	metrics.damage_taken += previous_hp - hp
	if hp == 0:
		outcome = Outcome.DEFEAT
	else:
		_begin_turn()
	return true

func snapshot() -> Dictionary:
	# Les états 64 bits ne passent pas par les flottants de JSON.
	return {"turn": turn, "hp": hp, "enemy_hp": enemy_hp, "energy": energy,
		"block": block, "hand": hand.duplicate(), "draw_pile": draw_pile.duplicate(),
		"discard": discard.duplicate(), "rng_state": str(_rng.state)}

func restore(state: Dictionary, counters: Dictionary) -> void:
	turn = state.turn
	hp = state.hp
	enemy_hp = state.enemy_hp
	energy = state.energy
	block = state.block
	hand.assign(state.hand)
	draw_pile.assign(state.draw_pile)
	discard.assign(state.discard)
	_rng.state = state.rng_state.to_int()
	metrics = counters.duplicate()
