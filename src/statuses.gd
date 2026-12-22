extends RefCounted

# Une table d'états par porteur. L'identifiant de source reste indépendant de la cible.
const PLAYER = "player"
const ENEMY = "watcher"
const CARD = "card_attack"
const ATTACK = "enemy_attack"
const POISON = "poison"
# Origines réservées pour les futurs événements de perte de PV.
const RETALIATION = "retaliation"
const RELIC = "relic"
const SACRIFICE = "sacrifice"
const ENVIRONMENT = "environment"
const SELF_LOSS = "enemy_self_loss"
const PHASES = {"impact":["add","combat_end"], "death":["replace","enemy_end"], "turn_start":["add","after_tick"], "attack":["max","action_end"], "received":["max","after_poison"]}
static var _definitions := {}

static func index(rows: Variant) -> Dictionary:
	if not rows is Array:
		return {}
	var result := {}
	for row in rows:
		if not row is Dictionary:
			return {}
		var definition: Dictionary = row.duplicate()
		for field in ["id", "name", "short", "description", "kind", "trigger", "expiry", "stack"]:
			if not definition.get(field) is String or definition[field].strip_edges().is_empty():
				return {}
		if result.has(row.id) or not row.id.is_valid_ascii_identifier() or row.kind not in ["positive","negative"]:
			return {}
		if PHASES.get(row.trigger) != [row.stack, row.expiry]:
			return {}
		for field in ["factor", "divisor"]:
			var value = definition.get(field)
			if typeof(value) not in [TYPE_INT, TYPE_FLOAT] or value < 1 or value > 1000 or value != floor(value):
				return {}
			definition[field] = int(value)
		definition.make_read_only()
		result[row.id] = definition
	result.make_read_only()
	return result

static func catalog() -> Dictionary:
	if _definitions.is_empty():
		_definitions = index(JSON.parse_string(FileAccess.get_file_as_string("res://data/statuses.json")))
		if not _definitions.has_all(["poison", "weakness", "vulnerable", "resistance", "contract", "rage"]):
			push_error("Catalogue de statuts incomplet ou invalide.")
			return {}
	return _definitions

static func valid(states: Variant) -> bool:
	if not states is Dictionary:
		return false
	for id in states:
		var state = states[id]
		if not catalog().has(id) or not state is Dictionary or state.size() != 2:
			return false
		if not state.get("value") is int or state.value <= 0 or state.get("source") not in [PLAYER, ENEMY]:
			return false
	return true

static func apply(states: Dictionary, id: String, value: int, source: String) -> void:
	if value <= 0:
		return
	if states.has(id):
		if catalog()[id].stack == "add":
			value += states[id].value
		elif catalog()[id].stack == "max" and states[id].value >= value:
			return
	states[id] = {"value": value, "source": source}

static func negative(states: Dictionary) -> bool:
	for id in states:
		if catalog()[id].kind == "negative":
			return true
	return false

static func expire(states: Dictionary, phase: String, hold := "") -> void:
	for id in states.keys():
		if id != hold and catalog()[id].expiry == phase:
			states[id].value -= 1
			if states[id].value == 0:
				states.erase(id)

# Un seul quotient après les bonus fixes et tous les multiplicateurs.
static func damage(base: int, kind: String, attacker: Dictionary, target: Dictionary, factor := 1, divisor := 1) -> int:
	if kind == SACRIFICE or (factor == divisor and attacker.is_empty() and target.is_empty()):
		return base
	if kind in [CARD, ATTACK]:
		base += attacker.get("rage",{}).get("value",0)
	var numerator := base * factor
	var definitions := catalog()
	for id in definitions:
		var rule: Dictionary = definitions[id]
		var outgoing: bool = rule.trigger == "attack" and kind in [CARD, ATTACK] and attacker.has(id)
		var incoming: bool = rule.trigger == "received" and target.has(id)
		if outgoing or incoming:
			numerator *= rule.factor
			divisor *= rule.divisor
	@warning_ignore("integer_division")
	return numerator / divisor

static func tick(states: Dictionary) -> Dictionary:
	for id in states:
		var rule: Dictionary = catalog()[id]
		if rule.trigger == "turn_start":
			@warning_ignore("integer_division")
			var base: int = states[id].value * rule.factor / rule.divisor
			return {"amount": damage(base, POISON, {}, states), "source": states[id].source}
	return {}
