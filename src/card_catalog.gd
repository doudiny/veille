extends RefCounted

const Statuses = preload("res://src/statuses.gd")
const Rules = preload("res://src/departure.gd")
const DECK_ID = "prototype.warrior"
static var _cache := {}

static func current() -> Dictionary:
	if not _cache.has("current"):
		var manifest = JSON.parse_string(FileAccess.get_file_as_string("res://data/decks/current.json"))
		if not _fields(manifest, ["schema_version", "catalog_version"]) or manifest.schema_version != 1 or not _number(manifest, "catalog_version", 1):
			push_error("data/decks/current.json invalide")
			return {}
		_cache["current"] = revision(manifest.catalog_version)
	return _cache["current"]

static func revision(version: int) -> Dictionary:
	if _cache.has(version):
		return _cache[version]
	var documents := []
	for folder in ["cards", "decks"]:
		var path := "res://data/%s/prototype_v%d.json" % [folder, version]
		if not FileAccess.file_exists(path):
			return {}
		var parser := JSON.new()
		if parser.parse(FileAccess.get_file_as_string(path)) != OK:
			push_error("%s ligne %d — %s" % [path, parser.get_error_line(), parser.get_error_message()])
			return {}
		documents.append(parser.data)
	var result := parse(documents[0], documents[1], version)
	if result.has("error"):
		push_error("prototype_v%d.json — %s" % [version, result.error])
		return {}
	_freeze(result)
	_cache[version] = result
	return result

static func _freeze(value: Variant) -> void:
	if value is Dictionary or value is Array:
		for item in (value.values() if value is Dictionary else value):
			_freeze(item)
		value.make_read_only()

static func _fields(row: Variant, required: Array, optional := []) -> bool:
	if not row is Dictionary or not row.has_all(required):
		return false
	for key in row:
		if key not in required and key not in optional:
			return false
	return true

# JSON produit des flottants. Convertir uniquement après contrôle du domaine.
static func _number(row: Dictionary, field: String, minimum := 0) -> bool:
	var n = row.get(field)
	if not (n is int or n is float) or not is_finite(n) or n < minimum or n > 9007199254740991 or n != floor(n):
		return false
	row[field] = int(n)
	return true

static func identifier(value: Variant) -> bool:
	if not value is String or value.is_empty() or value != value.to_lower():
		return false
	for part in value.split("."):
		if not part.is_valid_ascii_identifier():
			return false
	return true

static func _formula(v: Variant) -> bool:
	if not v is Dictionary or not _number(v, "base"):
		return false
	if v.size() == 1:
		return true
	if not _fields(v, ["base", "source", "key", "factor", "divisor"]):
		return false
	if not _number(v, "factor") or not _number(v, "divisor", 1):
		return false
	return (v.source == "stat" and v.key in Rules.STAT_KEYS) or (v.source == "state" and v.key == "block")

static func _card_error(card: Dictionary) -> String:
	if not _fields(card, ["id", "name", "type", "cost", "target", "effects"], ["class_id", "hint", "icon"]):
		return "champs manquants ou inconnus"
	if not card.name is String or card.name.strip_edges().is_empty() or not card.get("hint", "") is String:
		return "name/hint"
	if card.has("class_id") and card.class_id not in ["warrior", "mage", "rogue"]:
		return "class_id"
	if card.get("icon", "strike") not in ["strike", "shield", "cross"]:
		return "icon"
	if not _number(card, "cost"):
		return "cost"
	if not card.effects is Array or card.effects.is_empty():
		return "effects"
	var offensive := false
	var has_status := false
	for i in card.effects.size():
		var effect = card.effects[i]
		if effect is Dictionary and effect.get("op") == "apply_status":
			has_status = true
			if not _fields(effect, ["op", "value", "status_id"], ["target"]) or not Statuses.catalog().has(effect.status_id):
				return "effects[%d].status_id" % i
			if effect.get("target", card.target) not in ["self", "single_enemy"]:
				return "effects[%d].target" % i
		elif not _fields(effect, ["op", "value"]) or effect.op not in ["damage", "gain_block"]:
			return "effects[%d].op" % i
		if not _formula(effect.value):
			return "effects[%d].value" % i
		offensive = offensive or effect.op == "damage"
	if not offensive and has_status and card.type == "skill" and card.target in ["self", "single_enemy"]:
		return ""
	if card.type != ("attack" if offensive else "defense") or card.target != ("single_enemy" if offensive else "self"):
		return "type/target"
	return ""

static func parse(cards: Variant, deck: Variant, version := 1, deck_id := DECK_ID) -> Dictionary:
	if not _fields(cards, ["schema_version", "catalog_version", "cards"]) or not _fields(deck, ["schema_version", "catalog_version", "cards", "id", "preview_id"]):
		return {"error": "structure du catalogue ou du deck"}
	for doc in [cards, deck]:
		if doc.schema_version != 1 or doc.catalog_version != version or version < 1:
			return {"error": "schema_version/catalog_version"}
		if not doc.cards is Array or doc.cards.is_empty():
			return {"error": "cards"}
	var models := {}
	for raw in cards.cards:
		if not raw is Dictionary or not identifier(raw.get("id")) or models.has(raw.id):
			return {"error": "id invalide ou en double — " + str(raw)}
		var card: Dictionary = raw.duplicate(true)
		var problem := _card_error(card)
		if not problem.is_empty():
			return {"error": card.id + " — " + problem}
		models[card.id] = card
	if deck.id != deck_id:
		return {"error": "deck.id"}
	if not deck.preview_id is String or not models.has(deck.preview_id) or models[deck.preview_id].type != "attack":
		return {"error": "deck.preview_id"}
	var order := []
	for row in deck.cards:
		if not _fields(row, ["card_id", "count"]) or not row.card_id is String or not models.has(row.card_id):
			return {"error": "deck.card_id — " + str(row)}
		var entry: Dictionary = row.duplicate()
		if not _number(entry, "count", 1) or entry.count > 10000 - order.size():
			return {"error": "deck.count — " + row.card_id}
		for i in entry.count:
			order.append(row.card_id)
	if order.size() < 6:
		return {"error": "deck trop court pour la Cloche"}
	return {"deck_id": deck.id, "preview_id": deck.preview_id, "models": models, "order": order, "version": version}
