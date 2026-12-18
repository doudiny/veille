extends RefCounted

const Statuses = preload("res://src/statuses.gd")
const Catalog = preload("res://src/card_catalog.gd")
const Instance = preload("res://src/card_instance.gd")
const Resolver = preload("res://src/card_resolver.gd")
const Data = preload("res://data/duel.gd")
const Passives = preload("res://src/passives.gd")
const Effects = preload("res://src/combat_effects.gd")
enum Outcome { ACTIVE, VICTORY, DEFEAT }

var catalog: Dictionary
var deck: Dictionary
var _start: Dictionary
var _seed: int
var _rng := RandomNumberGenerator.new()
var draw_pile: Array[int] = []
var hand: Array[int] = []
var discard: Array[int] = []
var hp: int
var enemy_hp: int
var block: int
var enemy_block: int
var player_statuses := {}
var enemy_statuses := {}
var last_damage := {}
var energy: int
var turn: int
var outcome: Outcome
var metrics: Dictionary
var passive_id: String
var effects: Effects

func _init(departure: Dictionary, combat_seed: int, saved_deck := {}, scenario := {}) -> void:
	catalog = scenario
	if catalog.is_empty():
		catalog = Catalog.current() if saved_deck.is_empty() else Catalog.revision(saved_deck.catalog_version)
	deck = Instance.initial(catalog) if saved_deck.is_empty() else saved_deck.duplicate(true)
	_start = departure.duplicate(true)
	if departure.has("passive_id"):
		passive_id = departure.passive_id
	else:
		passive_id = Passives.for_hero(departure.hero).get("id", "")
	_seed = combat_seed
	restart()

func restart() -> void:
	effects = Effects.new(Passives.catalog().get(passive_id, {}))
	metrics = {"damage_dealt": 0, "damage_taken": 0, "largest_hit": 0,
		"kills": 0, "cards_played": 0, "blocked": 0}
	_rng.seed = _seed
	hp = _start.max_hp
	enemy_hp = Data.WATCHER.max_hp
	turn = 0
	block = 0
	enemy_block = 0
	player_statuses.clear()
	enemy_statuses.clear()
	last_damage.clear()
	outcome = Outcome.ACTIVE
	hand.clear()
	discard.clear()
	draw_pile.assign(range(deck.instances.size()))
	_shuffle()
	_begin_turn()

func _shuffle() -> void:
	# Array.shuffle() utiliserait le générateur global.
	for i in range(draw_pile.size() - 1, 0, -1):
		var j := _rng.randi_range(0, i)
		var tmp := draw_pile[i]
		draw_pile[i] = draw_pile[j]
		draw_pile[j] = tmp

func _begin_turn(remaining_block := 0, unhurt := false) -> void:
	turn += 1
	var bonus := effects.on_turn_start(remaining_block, unhurt)
	block = bonus.block
	energy = 3
	var count: int = _start.first_hand if turn == 1 else 5
	count += bonus.draw
	for i in count:
		if draw_pile.is_empty():
			draw_pile.assign(discard)
			discard.clear()
			_shuffle()
		hand.append(draw_pile.pop_back())

func intention() -> int:
	var cycle: Array = Data.WATCHER.attacks
	return Statuses.damage(cycle[(turn - 1) % cycle.size()], Statuses.ATTACK, enemy_statuses, player_statuses)

func enemy_survives_start() -> bool:
	return Statuses.tick(enemy_statuses).get("amount", 0) < enemy_hp + enemy_block

func incoming_damage() -> int:
	if not enemy_survives_start():
		return 0
	var poison: int = Statuses.tick(player_statuses).get("amount", 0)
	return maxi(0, intention() + poison - block)

func model_for(card: int) -> Dictionary:
	return catalog.models[deck.instances[card].card_id]

func preview(card: int) -> Dictionary:
	if not hand.has(card):
		return {}
	var result := Resolver.plan(model_for(card), _start.hero.stats, block, effects, player_statuses, enemy_statuses)
	if outcome != Outcome.ACTIVE:
		result.reason = "Combat terminé"
	elif energy < result.cost:
		result.reason = "Énergie insuffisante"
	return result

func play(card: int) -> bool:
	var effect := preview(card)
	if effect.is_empty() or not effect.reason.is_empty():
		return false
	energy -= effect.cost
	hand.erase(card)
	discard.append(card)
	for step in effect.steps:
		match step.op:
			"gain_block":
				block += step.amount
			"apply_status":
				var states := player_statuses if step.target == "self" else enemy_statuses
				Statuses.apply(states, step.status_id, step.amount, Statuses.PLAYER)
			"damage":
				_hit(Statuses.ENEMY, step.amount, Statuses.CARD, Statuses.PLAYER, card)
				if enemy_hp == 0:
					break
	metrics.cards_played += 1
	effects.on_card_played(effect.attack)
	return true

# Le montant inclut déjà les multiplicateurs. Les compteurs mesurent les PV perdus.
func _hit(target: String, amount: int, kind: String, source: String, card := -1) -> void:
	var self_hit := target == Statuses.PLAYER
	var absorbed := mini(amount, block if self_hit else enemy_block)
	var loss := mini(amount - absorbed, hp if self_hit else enemy_hp)
	last_damage = {"kind": kind, "source": source, "target": target, "instance_id": card,
		"amount": amount, "absorbed": absorbed, "hp_lost": loss}
	if self_hit:
		hp -= loss
		metrics.blocked += absorbed
		metrics.damage_taken += loss
		if hp == 0:
			outcome = Outcome.DEFEAT
		else:
			# Le duel historique conserve le blocage affiché sur le coup fatal.
			block -= absorbed
	else:
		enemy_block -= absorbed
		enemy_hp -= loss
		metrics.damage_dealt += loss
		metrics.largest_hit = maxi(metrics.largest_hit, loss)
		if enemy_hp == 0:
			metrics.kills += 1
			outcome = Outcome.VICTORY

func _start_phase(target: String, states: Dictionary) -> bool:
	var tick := Statuses.tick(states)
	if not tick.is_empty():
		_hit(target, tick.amount, Statuses.POISON, tick.source)
		Statuses.expire(states, "after_tick")
		if outcome != Outcome.ACTIVE:
			return false
	Statuses.expire(states, "after_poison")
	return true

func end_turn() -> bool:
	if outcome != Outcome.ACTIVE:
		return false
	discard.append_array(hand)
	hand.clear()
	Statuses.expire(player_statuses, "action_end")
	if not _start_phase(Statuses.ENEMY, enemy_statuses):
		return true
	enemy_block = 0
	var previous_hp := hp
	_hit(Statuses.PLAYER, intention(), Statuses.ATTACK, Statuses.ENEMY)
	if outcome != Outcome.ACTIVE:
		return true
	Statuses.expire(enemy_statuses, "action_end")
	if _start_phase(Statuses.PLAYER, player_statuses):
		_begin_turn(block, hp == previous_hp)
	return true

func snapshot() -> Dictionary:
	# Les états 64 bits ne passent pas par les flottants de JSON.
	var state := {"turn": turn, "hp": hp, "enemy_hp": enemy_hp, "energy": energy,
		"block": block, "hand": hand.duplicate(), "draw_pile": draw_pile.duplicate(),
		"discard": discard.duplicate(), "rng_state": str(_rng.state)}
	if not player_statuses.is_empty():
		state.player_statuses = player_statuses.duplicate(true)
	if not enemy_statuses.is_empty():
		state.enemy_statuses = enemy_statuses.duplicate(true)
	if enemy_block > 0:
		state.enemy_block = enemy_block
	if not passive_id.is_empty():
		state.passive_state = effects.snapshot()
	return state

func restore(state: Dictionary, counters: Dictionary) -> void:
	player_statuses = state.get("player_statuses", {}).duplicate(true)
	enemy_statuses = state.get("enemy_statuses", {}).duplicate(true)
	enemy_block = state.get("enemy_block", 0)
	last_damage.clear()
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
	effects.restore(state.get("passive_state", {}))
