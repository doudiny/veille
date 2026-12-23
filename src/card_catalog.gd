extends RefCounted

const Statuses = preload("res://src/statuses.gd")
const Rules = preload("res://src/departure.gd")
const DECK_ID = "prototype.warrior"
const MAGE_VERSION = 3
const MAGE_DECK = "prototype.mage"
const ROGUE_VERSION = 4
const ROGUE_DECK = "prototype.rogue"
const ROGUE_CURSES := ["curse.numb","curse.omen","curse.greed"]
const ENEMY_CURSES := ["curse.guilt","curse.oblivion"]
const COMBAT_CURSES := ROGUE_CURSES + ENEMY_CURSES
const ROGUE_RANKS := {
	"common":"c01 c02 c03 c04 c05 c13 c07 c08 c09 c10 c11 c14 c15 c16 c17 c18",
	"rare":"l04 r09 r10 r11 r12 r13 c06 r14 r15 r16 r04 r17 r18 r19 r20 r21",
	"legendary":"l05 l06 l07 l08 l09 l10"
}
const ROGUE_PACTS := {"l04":"ledger","r09":"wealth","r10":"interest","r11":"purse",
	"r13":"reflex","r18":"overdue","r20":"cornered","l05":"last_contract","l08":"fate"}
const MASTERY := {"warrior":"warrior.l05","mage":"mage.l07","rogue":"rogue.l10"}
const DECK_CLASSES = {DECK_ID:"warrior", MAGE_DECK:"mage", ROGUE_DECK:"rogue"}
static var _cache := {}

static func starting(class_id: String) -> Dictionary:
	if class_id == "rogue":
		return revision(ROGUE_VERSION)
	return revision(MAGE_VERSION) if class_id == "mage" else current()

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
	var deck_id := DECK_ID
	if version in [MAGE_VERSION, ROGUE_VERSION]:
		deck_id = MAGE_DECK if version == MAGE_VERSION else ROGUE_DECK
		var shared := revision(2)
		if shared.is_empty():
			return {}
		for id in shared.race_cards.values():
			documents[0].cards.append(shared.models[id])
	# Les événements peuvent ajouter une Malédiction aux trois classes, jamais au départ.
	if version in [2, MAGE_VERSION, ROGUE_VERSION]:
		var curses = JSON.parse_string(FileAccess.get_file_as_string("res://data/cards/curses_v1.json"))
		if not _fields(curses, ["schema_version","cards"]) or curses.schema_version != 1 or not curses.cards is Array or curses.cards.size() != ROGUE_CURSES.size() + 1:
			push_error("Catalogue des Malédictions invalide")
			return {}
		var missing := ROGUE_CURSES.duplicate()
		missing.append("curse.drowned")
		for curse in curses.cards:
			if not curse is Dictionary or curse.get("id") not in missing:
				push_error("Malédiction inconnue ou en double")
				return {}
			missing.erase(curse.id)
			if version == ROGUE_VERSION or curse.id == "curse.drowned":
				documents[0].cards.append(curse)
		# La pioche aléatoire du Pilleur et les offres gardent leur liste d’origine.
		for id in ENEMY_CURSES:
			var path := "res://data/cards/%s_v1.json" % id.trim_prefix("curse.")
			var enemy = JSON.parse_string(FileAccess.get_file_as_string(path))
			if not _fields(enemy, ["schema_version","cards"]) or enemy.schema_version != 1 \
					or not enemy.cards is Array or enemy.cards.size() != 1 \
					or not enemy.cards[0] is Dictionary or enemy.cards[0].get("id") != id:
				push_error("Malédiction ennemie invalide · "+id)
				return {}
			documents[0].cards.append(enemy.cards[0])
	# Extensions additives. Les anciens decks et les offres déjà payées gardent leur révision.
	var general := []
	if version in [2, MAGE_VERSION, ROGUE_VERSION]:
		var path := "res://data/cards/%s_general_v1.json" % DECK_CLASSES[deck_id]
		var extension = JSON.parse_string(FileAccess.get_file_as_string(path))
		if not _fields(extension,["schema_version","catalog_version","cards"]) or extension.schema_version != 1 or extension.catalog_version != version or not extension.cards is Array:
			push_error("Catalogue de récompenses invalide")
			return {}
		general = extension.cards
		documents[0].cards.append_array(general)
	var result := parse(documents[0], documents[1], version, deck_id)
	if result.has("error"):
		push_error("prototype_v%d.json — %s" % [version, result.error])
		return {}
	if version in [2, MAGE_VERSION, ROGUE_VERSION]:
		# La révision historique garde ses modèles et sa liste de tirage. Seul
		# un départ ayant acquis la maîtrise rend cette carte éligible.
		result.mastery = _mastery(DECK_CLASSES[deck_id])
		if result.mastery.is_empty() or result.models.has(result.mastery.id):
			push_error("Catalogue de maîtrise invalide · " + deck_id)
			return {}
		result.general = []
		var counts := {"common":0, "rare":0, "legendary":0}
		for item in general:
			var model: Dictionary = result.models[item.id]
			if model.get("class_id") != DECK_CLASSES[deck_id] or not model.has("rarity") or item.id in result.order or not item.id.begins_with(DECK_CLASSES[deck_id]+"."):
				push_error("Modèle de récompense invalide")
				return {}
			counts[model.rarity] += 1
			result.general.append(model)
		if version == MAGE_VERSION and counts != {"common":12, "rare":12, "legendary":5}:
			push_error("Répartition des cartes générales du Reliquaire invalide")
			return {}
		if version == ROGUE_VERSION and counts != {"common":16, "rare":16, "legendary":5}:
			push_error("Répartition des cartes générales du Pilleur invalide")
			return {}
	# Seul un ennemi peut créer cet exemplaire. La révision hors combat
	# garde exactement les modèles historiques des trois classes.
	if result.models.has("curse.guilt"):
		var combat := result.duplicate()
		combat.models = result.models.duplicate()
		for id in ENEMY_CURSES: result.models.erase(id)
		_freeze(combat)
		_cache["combat_%d" % version] = combat
	_freeze(result)
	_cache[version] = result
	return result

static func _mastery(class_id: String) -> Dictionary:
	var doc = JSON.parse_string(FileAccess.get_file_as_string("res://data/cards/mastery_v1.json"))
	if not _fields(doc, ["schema_version","cards"]) or doc.schema_version != 1 \
			or not doc.cards is Array or doc.cards.size() != MASTERY.size():
		return {}
	var models := {}
	for card in doc.cards:
		if not card is Dictionary or not MASTERY.has(card.get("class_id")) or models.has(card.class_id):
			return {}
		if card.get("id") != MASTERY[card.class_id] or card.get("rarity") != "legendary" \
				or card.get("keywords") != ["exhaust"] or not _card_error(card).is_empty():
			return {}
		var ops: Array = card.effects.map(func(step): return step.op)
		match card.class_id:
			"warrior":
				if card.type != "defense" or card.has("delay") or ops != ["gain_block","reaction"]: return {}
			"mage":
				if not card.has("delay") or card.target != "all_enemies" or ops != ["damage","damage"]: return {}
			"rogue":
				if card.has("delay") or card.target != "all_enemies" or ops != ["damage"]: return {}
		models[card.class_id] = card
	return models[class_id]

static func for_combat(catalog: Dictionary) -> Dictionary:
	var version: int = catalog.get("version",0)
	if not is_same(catalog,_cache.get(version)): return catalog
	return _cache.get("combat_%d" % version,catalog)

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
	if not _fields(v, ["base", "source", "key", "factor", "divisor"], ["cap"]):
		return false
	if not _number(v, "factor") or not _number(v, "divisor", 1):
		return false
	if v.has("cap") and not _number(v,"cap",1): return false
	return (v.source == "stat" and v.key in Rules.STAT_KEYS) or (v.source == "state" and v.key in ["block","attacks","sacrificed"])

# Les anciens identifiants restent réservés, même si le rang change.
static func _rogue_error(card: Dictionary) -> String:
	var key: String = card.id.trim_prefix("rogue.")
	if key not in ROGUE_RANKS[card.rarity].split(" ") or not card.id.begins_with("rogue."):
		return "identifiant ou rareté du Pilleur"
	if card.has("pact") != ROGUE_PACTS.has(key): return "pact"
	if card.has("pact"):
		if not card.pact is Dictionary or card.pact.get("trigger") != ROGUE_PACTS[key]:
			return "pact.trigger"
		if (card.pact.get("mode") == "unique") != (key in ["r10","l05","l08"]): return "pact.mode"
	if card.has("gold_cost") != (key in ["c05","c13","c06","r14"]): return "gold_cost"
	if card.has("payout") != (key in ["c05","l10"]): return "payout"
	for field in ["gold_cost","payout"]:
		if card.has(field) and not _number(card,field,1): return field
	var dice := {"c07":"damage","c08":"block","r04":"threshold"}
	var bodies := {"c10":"optional","c17":"one","r15":"one","r16":"choice","l07":"all"}
	if dice.get(key) != card.get("d20"): return "d20"
	if bodies.get(key) != card.get("consumption"): return "consumption"
	return ""

static func _card_error(card: Dictionary) -> String:
	if not _fields(card, ["id", "name", "type", "cost", "target", "effects"], ["class_id", "hint", "icon", "critical", "keywords", "pact", "delay", "rarity", "description", "duality", "overload", "paid_bonus", "critical_advance", "pending_bonus", "die", "curse", "gold_cost", "payout", "consumption", "d20", "unplayable"]):
		return "champs manquants ou inconnus"
	if not card.name is String or card.name.strip_edges().is_empty() or not card.get("hint", "") is String:
		return "name/hint"
	if card.has("rarity") and (card.rarity not in ["common","rare","legendary"] or not card.get("description") is String):
		return "rarity/description"
	if card.has("class_id") and card.class_id not in ["warrior", "mage", "rogue"]:
		return "class_id"
	if card.get("icon", "strike") not in ["strike", "shield", "cross"]:
		return "icon"
	if card.has("delay") and (not _number(card, "delay", 1) or card.type == "power"):
		return "delay"
	if not _number(card, "cost"):
		return "cost"
	var mage: bool = card.get("class_id") == "mage" and card.has("rarity")
	if mage and card.id in ["mage.c01","mage.r05","mage.l03"]:
		return "identifiant historique réservé"
	var rogue: bool = card.get("class_id") == "rogue" and card.has("rarity")
	if rogue:
		var problem := _rogue_error(card)
		if not problem.is_empty(): return problem
	else:
		for field in ["gold_cost","payout","consumption","d20"]:
			if card.has(field): return field
	if card.has("unplayable") and card.id != "curse.greed": return "unplayable"
	if card.has("curse") or card.id.begins_with("curse."):
		if card.id != "curse.drowned" and card.id not in COMBAT_CURSES: return "curse.id"
		if card.get("curse") != true or card.has("class_id") or card.has("rarity") or card.type != "skill" or card.target != "self":
			return "curse"
		if not card.effects is Array or card.effects.size() != 1 or not card.effects[0] is Dictionary: return "curse.effects"
		if card.id == "curse.greed":
			if card.cost != 0 or card.get("unplayable") != true or card.effects[0].get("op") != "gold_loss": return "curse.greed"
		elif card.id == "curse.oblivion":
			if card.cost != 0 or card.get("keywords") != ["exhaust"] or card.effects[0].get("op") != "discard_other": return "curse.oblivion"
		elif card.cost != 1 or card.get("keywords") != ["exhaust"] or card.effects[0].get("op") != "neutralize": return "curse.neutralize"
	for flag in ["die","critical_advance","overload","duality","pending_bonus","paid_bonus"]:
		if card.has(flag) and not mage:
			return "extension du Reliquaire"
	for flag in ["die","critical_advance","overload"]:
		if card.has(flag) and (card[flag] != true or card.type != "attack"):
			return flag
	if card.has("die") and not card.has("delay"): return "die.delay"
	if card.has("critical_advance") and (not card.has("delay") or not card.has("critical")): return "critical_advance"
	if card.has("pending_bonus") and not _number(card,"pending_bonus",1): return "pending_bonus"
	if card.has("paid_bonus") and (not _number(card,"paid_bonus",1) or not card.has("overload")): return "paid_bonus"
	if card.has("duality"):
		var mode = card.duality
		if card.type != "attack" or card.has("delay") or not _fields(mode,["delay","target","effects"]) or not _number(mode,"delay",1) or mode.target not in ["single_enemy","all_enemies"]:
			return "duality"
		if not mode.effects is Array or mode.effects.size() != 1 or not _fields(mode.effects[0],["op","value"]) or mode.effects[0].op != "damage" or not _formula(mode.effects[0].value):
			return "duality.effects"
	var keywords = card.get("keywords", [])
	if not keywords is Array:
		return "keywords"
	for key in keywords:
		if key not in ["exhaust", "pact"] or keywords.count(key) > 1:
			return "keywords"
	if card.has("critical"):
		var crit = card.critical
		if card.type != "attack" or not _fields(crit, ["base_chance"], ["use_luck", "factor", "divisor"]):
			return "critical"
		if not _number(crit, "base_chance") or crit.base_chance > 100 or not crit.get("use_luck", false) is bool:
			return "critical.base_chance/use_luck"
		if crit.has("factor") or crit.has("divisor"):
			if not _number(crit, "factor", 1) or not _number(crit, "divisor", 1) or crit.factor < crit.divisor:
				return "critical.factor/divisor"
	if card.has("pact") != ("pact" in keywords):
		return "pact/keywords"
	if card.has("pact"):
		if card.type != "power" or card.target != "self" or card.effects != []:
			return "pact.type/target/effects"
		var pact = card.pact
		if pact is Dictionary and pact.get("trigger") in ["stat", "stat_per_turn"]:
			if not _fields(pact, ["trigger","stat","amount"], ["forge_amount"]) or pact.stat not in Rules.STAT_KEYS:
				return "pact.stat"
			if not _number(pact, "amount", 1) or (pact.has("forge_amount") and not _number(pact, "forge_amount", 1)):
				return "pact.amount"
			return ""
		if not _fields(pact, ["trigger", "amount"], ["mode"]) or not _number(pact, "amount", 1):
			return "pact.amount"
		var triggers := ["turn_started", "critical_hit", "attack_bonus"]
		if rogue: triggers.append_array(ROGUE_PACTS.values())
		if mage:
			triggers.append_array(["knowledge","catalyst","cathedral","clock","grimoire"])
		if pact.get("mode", "stack") not in ["stack", "unique"] or pact.trigger not in triggers:
			return "pact.mode/trigger"
		return ""
	if not card.effects is Array or card.effects.is_empty():
		return "effects"
	var offensive := false
	var has_support := false
	for i in card.effects.size():
		var effect = card.effects[i]
		if not effect is Dictionary or not effect.get("op") is String: return "effects[%d].op" % i
		if rogue:
			for field in ["gold_step","high","steal","corpse_bonus","maximum"]:
				if effect.has(field) and not _number(effect, field, 1): return field
		if effect.op == "apply_status":
			has_support = true
			if effect.has("when") and not (mage and effect.when == "weak"):
				if not rogue or effect.when not in ["negative","charisma"]: return "apply_status.when"
			if not _fields(effect, ["op", "value", "status_id"], ["target","when"]) or not Statuses.catalog().has(effect.status_id):
				return "effects[%d].status_id" % i
			if effect.get("target", card.target) not in ["self", "single_enemy", "all_enemies"]:
				return "effects[%d].target" % i
		elif effect is Dictionary and effect.get("op") == "draw":
			has_support = true
			if not _fields(effect, ["op", "value"], ["when","after_two_bonus","before_discard"]):
				return "effects[%d].draw" % i
			if not effect.get("before_discard",false) is bool: return "draw.before_discard"
			if effect.has("after_two_bonus") and not _number(effect,"after_two_bonus",1): return "draw.bonus"
			if effect.get("when") not in [null,"after_attack","any_weak"] and (effect.when != "critical" or not card.has("critical") or i == 0 or card.effects[i-1].op != "damage"):
				return "effects[%d].when" % i
		elif effect is Dictionary and effect.get("op") == "damage":
			var extras := ["unarmored_bonus","kill_energy","double_if"]
			if rogue: extras.append_array(["gold_step","high","steal"])
			if card.id == MASTERY.mage and i == 1:
				if effect.get("when") != "another_pending": return "damage.when"
				extras.append("when")
			if not _fields(effect, ["op", "value"], extras):
				return "effects[%d].damage" % i
			if effect.has("kill_energy") and not _number(effect,"kill_energy",1): return "kill_energy"
			if effect.has("double_if") and not Statuses.catalog().has(effect.double_if): return "double_if"
			if effect.has("unarmored_bonus") and not _number(effect, "unarmored_bonus", 1):
				return "effects[%d].unarmored_bonus" % i
		elif effect.op == "discard_other":
			if card.id != "curse.oblivion" or not _fields(effect,["op","value"]) or not _fields(effect.value,["base"]) or effect.value.base != 1: return "discard_other"
			has_support = true
		elif effect.op == "gold_loss":
			if card.id != "curse.greed" or not _fields(effect,["op","value"]): return "gold_loss"
			has_support = true
		elif rogue and effect.op in ["corpses","break_block","insurance","mercenary","loot","debt","copy","free","heritage"]:
			if not _fields(effect,["op","value"],["maximum"] if effect.op == "loot" else []): return effect.op
			if effect.op == "loot" and not effect.has("maximum"): return "loot.maximum"
			has_support = true
		elif rogue and effect.op == "gain_block":
			if not _fields(effect,["op","value"],["gold_step","high","corpse_bonus"]): return "gain_block"
		elif effect.op in ["sacrifice","energy","attack_boost","reaction"]:
			has_support = true
			if effect.op == "reaction":
				if not _fields(effect,["op","value","mode"]): return "reaction"
				if card.id == MASTERY.warrior:
					if effect.mode != "siege": return "reaction.mode"
				elif effect.mode not in ["next","wounded","each","reflect","blocked_draw"]:
					return "reaction.mode"
			elif effect.op == "attack_boost":
				if not _fields(effect,["op","value","charges"]) or not _number(effect,"charges",1): return "charges"
			elif not _fields(effect,["op","value"]): return effect.op
		elif effect is Dictionary and effect.get("op") in ["accelerate","accelerate_all","resolve_spell","distort","memory","neutralize"]:
			var neutralize: bool = effect.op == "neutralize"
			if (not mage and not neutralize) or neutralize != card.has("curse") or card.type != "skill" or card.target != "self":
				return "effects[%d].op" % i
			if not _fields(effect,["op","value"]) or not _fields(effect.value,["base"]) or not _number(effect.value,"base",1):
				return "effects[%d].value" % i
			has_support = true
		elif effect is Dictionary and effect.get("op") == "next_attack":
			if not _fields(effect, ["op","value"]) or card.type != "skill" or card.target != "self":
				return "next_attack"
			has_support = true
		elif effect is Dictionary and effect.get("op") == "focus":
			if not _fields(effect, ["op","value"]) or card.effects.size() != 1 or card.type != "skill" or card.target != "self" or card.has("delay") or not _fields(effect.value, ["base"]) or effect.value.base != 1:
				return "focus"
			has_support = true
		elif not _fields(effect, ["op", "value"], ["when"]) or effect.op != "gain_block" or effect.get("when", "casting") != "casting":
			return "effects[%d].op" % i
		if not _formula(effect.value):
			return "effects[%d].value" % i
		offensive = offensive or effect.op == "damage"
	if not offensive and has_support and card.type == "skill" and card.target in ["self", "single_enemy"]:
		return ""
	if card.type != ("attack" if offensive else "defense") or card.target not in (["single_enemy","all_enemies","random_enemy"] if offensive else ["self"]):
		return "type/target"
	return ""

static func parse(cards: Variant, deck: Variant, version := 1, deck_id := DECK_ID) -> Dictionary:
	if not _fields(cards, ["schema_version", "catalog_version", "cards"]) or not _fields(deck, ["schema_version", "catalog_version", "cards", "id", "preview_id"], ["add_race_card"]):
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
	var race_cards := {}
	if deck.has("add_race_card"):
		var class_id: String = DECK_CLASSES.get(deck_id, "warrior")
		if deck.add_race_card != true or order.size() != 9 or order.any(func(id): return models[id].get("class_id") != class_id):
			return {"error": "deck.add_race_card"}
		var races := Rules.Races.catalog(Rules.STAT_KEYS)
		for race in Rules.Races.available(races, []):
			if not models.has(race.card_id) or models[race.card_id].has("class_id") or race.card_id in race_cards.values():
				return {"error": "carte de peuple — " + race.id}
			race_cards[race.id] = race.card_id
		if race_cards.is_empty():
			return {"error": "aucun peuple initial"}
	var uses_crit := models.values().any(func(model): return model.has("critical"))
	return {"race_cards": race_cards, "uses_crit": uses_crit, "deck_id": deck.id, "preview_id": deck.preview_id, "models": models, "order": order, "version": version}
