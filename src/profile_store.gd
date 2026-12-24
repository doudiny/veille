extends RefCounted

const Chronicle = preload("res://src/chronicle.gd")
const Rules = preload("res://src/departure.gd")
const Unlocks = preload("res://src/class_unlocks.gd")
const Catalog = preload("res://src/card_catalog.gd")
const Instance = preload("res://src/card_instance.gd")
const Passives = preload("res://src/passives.gd")
const VERSION = 2

var scenario := {}
var path: String
var notice := ""
var locked := false

func _init(directory: String) -> void:
	path = directory.path_join("profile.json")

func load_profile() -> Chronicle:
	var found := false
	var legacy := Chronicle.new().document()
	legacy.version = 1
	var empty_current := JSON.stringify(legacy)
	legacy.profile.erase("class_xp")
	legacy.profile.erase("legacy_classes")
	var empty_original := JSON.stringify(legacy)
	var empty_v1 := ""
	var only_empty_v1 := true
	for file in [path, path + ".bak", path + ".tmp"]:
		if not FileAccess.file_exists(file):
			continue
		found = true
		var data := _read(file)
		if locked:
			return Chronicle.new()
		if data.is_empty():
			# L'ancien profil vierge est le seul document sans somme récupérable.
			# Toute autre copie illisible empêche de le substituer à une progression.
			var text := FileAccess.get_file_as_string(file)
			if text not in [empty_original, empty_current]:
				only_empty_v1 = false
			elif empty_v1.is_empty():
				empty_v1 = text
			continue
		var book := Chronicle.new(data)
		if file == path + ".tmp" and data.version == VERSION:
			# Ne pas tronquer le seul exemplaire intact pendant sa restauration.
			if not _replace(path + ".bak", JSON.stringify(data)):
				locked = true
				notice = "Restauration impossible. Copie temporaire préservée."
				return Chronicle.new()
		if data.version == 1:
			return _migrate_v1(book, FileAccess.get_file_as_string(file))
		if file != path:
			if save(book) and notice.is_empty():
				notice = "Profil restauré depuis la copie de secours."
		elif FileAccess.get_file_as_string(path) != _backup_text():
			if not _replace(path + ".bak", JSON.stringify(data)):
				notice = "Profil chargé, copie de secours indisponible."
		return book
	var fresh := Chronicle.new()
	if found and only_empty_v1:
		return _migrate_v1(fresh, empty_v1)
	if found:
		locked = true
		notice = "Sauvegardes illisibles. Fichiers préservés, profil indisponible."
	else:
		save(fresh)
	return fresh

func _migrate_v1(book: Chronicle, original: String) -> Chronicle:
	var archive := path + ".v1"
	if FileAccess.file_exists(archive) and FileAccess.get_file_as_string(archive) != original:
		archive += "." + original.sha256_text()
	if not _replace(archive, original) or not save(book):
		locked = true
		notice = "Migration interrompue. Profil v1 préservé."
		return Chronicle.new()
	notice = "Profil migré en v2. Original conservé."
	return book

func _backup_text() -> String:
	return FileAccess.get_file_as_string(path + ".bak") if FileAccess.file_exists(path + ".bak") else ""

func save(book: Chronicle) -> bool:
	if locked:
		return false
	notice = ""
	var data := book.document()
	data.version = VERSION
	data.checksum = JSON.stringify(data).sha256_text()
	var text := JSON.stringify(data)
	var directory := ProjectSettings.globalize_path(path.get_base_dir())
	if DirAccess.make_dir_recursive_absolute(directory) != OK or not _replace(path, text):
		notice = "Échec de sauvegarde. Réessaie avant de quitter."
		return false
	# Le fichier principal est déjà valide quand on renouvelle la copie.
	if not _replace(path + ".bak", text):
		notice = "Profil enregistré, copie de secours indisponible."
	return true

func _replace(target: String, text: String) -> bool:
	var temp := target + ".tmp"
	var handle := FileAccess.open(temp, FileAccess.WRITE)
	if handle == null:
		return false
	handle.store_string(text)
	handle.flush()
	var error := handle.get_error()
	handle.close()
	if error != OK or FileAccess.get_file_as_string(temp) != text:
		return false
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(temp), ProjectSettings.globalize_path(target)) == OK

func _read(file: String) -> Dictionary:
	var parser := JSON.new()
	if parser.parse(FileAccess.get_file_as_string(file)) != OK or not parser.data is Dictionary:
		return {}
	var data: Dictionary = parser.data
	if data.get("version") != 1 and data.get("version") != VERSION:
		if data.has("version") and typeof(data.version) in [TYPE_FLOAT, TYPE_INT]:
			locked = true
			notice = "Version de sauvegarde incompatible. Fichiers préservés."
		return {}
	if not _normalize(data):
		return {}
	var checksum = data.get("checksum")
	data.erase("checksum")
	if checksum != JSON.stringify(data).sha256_text():
		return {}
	if data.get("active") is Dictionary and not data.active.is_empty():
		if data.version == 1:
			var historical := Catalog.revision(1)
			if historical.is_empty():
				return _unavailable("prototype v1")
			data.active.deck = Instance.initial(historical)
		var journey = data.active.get("journey")
		if journey is Dictionary and journey.get("world") is Dictionary:
			var abbey := preload("res://src/abbey.gd")
			if not abbey.supports(journey.world):
				return _unavailable("version de l’abbaye")
		var deck = data.active.get("deck")
		if not deck is Dictionary or not deck.get("catalog_version") is int:
			return {}
		var catalog := Catalog.revision(deck.catalog_version) if scenario.is_empty() else scenario
		if catalog.is_empty() or deck.get("deck_id") != catalog.deck_id or deck.catalog_version != catalog.version:
			return _unavailable(str(deck.get("deck_id")) + " v" + str(deck.catalog_version))
		if data.active.has("combat"): catalog = Catalog.for_combat(catalog)
		if journey is Dictionary and journey.has("content"):
			if not Unlocks.valid_snapshot(journey.content): return {}
			catalog = Unlocks.apply_to(catalog, journey.content)
		if deck.get("instances") is Array:
			for item in deck.instances:
				if item is Dictionary and not catalog.models.has(item.get("card_id")):
					return _unavailable(str(item.get("card_id")))
		var combat = data.active.get("combat")
		if combat is Dictionary:
			for field in ["player_statuses", "enemy_statuses"]:
				if not Catalog.Statuses.valid(combat.get(field, {})):
					return _unavailable("statuts invalides")
			if not combat.get("enemy_block", 0) is int:
				return {}
		if not Instance.valid(deck, catalog):
			return {}
		for item in deck.instances:
			if not item.has("temporary"):
				if item.card_id in Catalog.COMBAT_CURSES: return {}
				continue
			if item.temporary != true or not data.active.has("combat"):
				return {}
			if item.card_id in Catalog.ENEMY_CURSES: continue
			if catalog.deck_id == Catalog.ROGUE_DECK:
				if item.card_id == "rogue.r21": return {}
			elif catalog.deck_id != Catalog.MAGE_DECK or not catalog.models[item.card_id].has("rarity") or item.card_id == "mage.l06":
				return {}
		if data.active.has("combat") and not _valid_powers(combat, deck, catalog):
			return {}
		if data.active.has("combat") and not preload("res://src/incantations.gd").valid(combat, deck, catalog):
			return {}
	if data.get("history") is Array:
		var choices := Rules.generate_base(1)
		var classes: Array = choices.classes.map(func(h): return h.id)
		var artifacts: Array = choices.artifacts.map(func(a): return a.id)
		for entry in data.history:
			if not entry is Dictionary:
				return {}
			if entry.has("artifact_version") and entry.artifact_version != Rules.Artifacts.VERSION:
				return _unavailable("version des artefacts")
			var known: bool = entry.get("artifact_id") in artifacts
			if entry.has("artifact_version"):
				known = known or Rules.Artifacts.Catalog.models.has(entry.get("artifact_id"))
			if entry.get("class_id") not in classes or not known:
				return _unavailable("classe ou artefact")
			if entry.has("passive_id") and not Passives.catalog().has(entry.passive_id):
				return _unavailable(str(entry.passive_id))
	if not _valid(data):
		return {}
	data.checksum = checksum
	return data

func _unavailable(reference: String) -> Dictionary:
	locked = true
	notice = "Référence indisponible (%s). Sauvegarde préservée." % reference
	return {}

# JSON décode les entiers en flottants. Les graines et états RNG sont des chaînes.
static func _normalize(container: Variant) -> bool:
	var keys: Array = container.keys() if container is Dictionary else range(container.size())
	for key in keys:
		var value = container[key]
		if value is Dictionary or value is Array:
			if not _normalize(value):
				return false
		elif value is float:
			if not is_finite(value) or value != floor(value) or value < 0 or value > 9007199254740991:
				return false
			container[key] = int(value)
	return true

static func _valid(data: Dictionary) -> bool:
	if not data.get("profile") is Dictionary or not data.get("history") is Array or not data.get("active") is Dictionary:
		return false
	var profile: Dictionary = data.profile
	if not profile.get("events") is Dictionary or not profile.get("unlocks") is Array:
		return false
	if not profile.events.get("knocks",false) is bool: return false
	for id in profile.unlocks:
		if not id is String:
			return false
	var expected := Chronicle.empty_profile()
	var running := false
	for entry in data.history:
		expected.started += 1
		if running or not entry is Dictionary or entry.get("id") != expected.started:
			return false
		if not _integer_string(entry.get("seed")):
			return false
		if not Chronicle.Combat.Relics.valid_history(entry): return false
		if not _valid_final_fragment(entry): return false
		if not entry.get("stats") is Dictionary or not entry.get("metrics") is Dictionary or not entry.get("death_cause") is String:
			return false
		if entry.has("gold") or entry.has("bounty_gold"):
			if not entry.get("gold") is int or not entry.get("bounty_gold") is int or entry.gold < (0 if entry.get("adventure") == true or entry.class_id == "rogue" else entry.bounty_gold) or entry.bounty_gold < 0:
				return false
		if entry.has("passive_id"):
			if not entry.get("race_id") is String or entry.passive_id != entry.class_id + "." + entry.race_id:
				return false
		# Extension facultative du format v1. Une ancienne entrée ne contient ni l’un ni l’autre.
		if entry.has("race_id") or entry.has("generated_stats"):
			if not entry.get("race_id") is String or entry.race_id.is_empty() or not entry.get("generated_stats") is Dictionary:
				return false
			for key in Rules.STAT_KEYS:
				if not entry.generated_stats.get(key) is int:
					return false
		for key in Rules.STAT_KEYS:
			if not entry.stats.get(key) is int:
				return false
		for field in Chronicle.COUNTERS:
			if not entry.metrics.get(field) is int:
				return false
			if field == "largest_hit":
				expected[field] = maxi(expected[field], entry.metrics[field])
			else:
				expected[field] += entry.metrics[field]
		if entry.get("result") == "active":
			running = true
		elif entry.get("result") == "world_test" and entry.get("adventure") == true and entry.get("depth") == 15:
			continue
		elif Chronicle.RESULTS.has(entry.get("result")):
			expected[Chronicle.RESULTS[entry.result]] += 1
		else:
			return false
	if not Chronicle.Progression.valid_history(profile, data.history):
		return false
	for field in expected:
		if expected[field] is int and profile.get(field) != expected[field]:
			return false
	if not running:
		return data.active.is_empty()
	if data.active.get("id") != profile.started:
		return false
	var last: Dictionary = data.history.back()
	var classes := Catalog.DECK_CLASSES
	var deck_id: String = data.active.deck.deck_id
	if classes.has(deck_id) and classes[deck_id] != last.class_id:
		return false
	if last.get("adventure") == true:
		if not preload("res://src/journey.gd").valid(data.active.get("journey"),last,data.active):
			return false
		if not data.active.has("combat"):
			return true
	elif data.active.has("journey"):
		return false
	if not _valid_combat(data.active.get("combat"),data.active.deck.instances):
		return false
	var state: Dictionary = data.active.combat
	var owned: Array = last.get("relics", []) if last.get("adventure") == true else []
	if not Chronicle.Combat.Relics.valid_combat(state, owned): return false
	if not Chronicle.Combat.RelicState.valid(state, owned): return false
	if state.has("formation"):
		for unit in state.formation.units:
			if unit.model == "faceless_brother" and unit.ai.mimic != last.class_id:
				return false
			if data.active.has("journey") and unit.model in ["faceless_brother","last_faithful"]:
				var journey: Dictionary = data.active.journey
				var visit: Dictionary = journey.visits[journey.path.back()]
				var effect := "extra_energy" if unit.model == "last_faithful" else "reduced_theft"
				if unit.ai.get(effect) != visit.get("success"): return false
	if not _valid_abbey_effects(state,data.active.deck,last.get("content",{})): return false
	if deck_id == Catalog.ROGUE_DECK:
		var rogue_catalog := Unlocks.apply_to(Catalog.for_combat(Catalog.revision(Catalog.ROGUE_VERSION)),last.get("content",{}))
		if not preload("res://src/rogue_state.gd").valid(state, data.active.deck, rogue_catalog):
			return false
		for key in ["gold", "bounty_gold", "next_attack", "energy_credit"]:
			if not state.get(key) is int or state[key] < 0:
				return false
		if state.gold != last.get("gold") or state.bounty_gold != last.get("bounty_gold"):
			return false
		if state.get("enemy_statuses", {}).get("contract", {}).get("value", 0) > 2:
			return false
	elif state.has("rogue") or state.has("rogue_choice") or state.has("bounty_gold") or state.has("gold") or state.has("next_attack") or state.has("energy_credit"):
		return false
	if not last.has("passive_id"):
		return not state.has("passive_state")
	var effects := Passives.Effects.new(Passives.catalog()[last.passive_id])
	if not effects.valid_state(state.get("passive_state")):
		return false
	var discount = state.passive_state.get("discounted")
	if discount == null or discount in state.hand: return true
	# Les anciennes salles ordinaires conservaient la remise du Gobelin
	# pendant la phase ennemie, après la défausse de la main entière.
	return last.passive_id == "mage.goblin" and last.get("adventure") == true \
		and not last.has("content") and state.get("formation",{}).get("phase") == true \
		and discount in state.discard

static func _valid_final_fragment(entry: Dictionary) -> bool:
	var abbey := preload("res://src/abbey.gd")
	var fragments = entry.get("fragments",{})
	if not fragments is Dictionary: return false
	if not entry.has("adventure_version"):
		return not fragments.has(abbey.END)
	if entry.adventure_version not in abbey.SPECIAL_VERSIONS or entry.get("adventure") != true: return false
	if entry.get("special") == true:
		# Le fragment est versé avant le choix. Sauvegarder ou abandonner sur
		# l’écran du boss ne le transforme pas en victoire supplémentaire.
		if entry.get("relic_awards",{}).get(abbey.END) != entry.get("boss_choice",{}).get("relic"): return false
		if entry.get("result") in ["active","abandoned"] and fragments.has(abbey.END):
			return entry.get("depth") == 15 and fragments[abbey.END] == abbey.final_boss(entry.seed.to_int())
	if entry.get("result") != "world_test": return not fragments.has(abbey.END)
	return fragments.get(abbey.END) == abbey.final_boss(entry.seed.to_int())

static func _integer_string(value: Variant) -> bool:
	return value is String and value.is_valid_int() and str(value.to_int()) == value

# Une accusation crée exactement un exemplaire, conservé même après épuisement.
# Les copies du Pilleur sont contrôlées séparément par RogueState.
static func _valid_abbey_effects(state: Dictionary, deck: Dictionary, content: Dictionary) -> bool:
	var remaining := 0
	var oblivion := 0
	if state.has("formation"):
		var models := Chronicle.Combat.Formation.models_for(state.formation.get("encounter_version",7))
		if not Chronicle.Combat.Formation.Theft.valid(state,models): return false
		for unit in state.formation.units:
			if unit.model in ["confessor","scribe","faceless_brother"]:
				remaining += unit.ai.accusations
			if unit.model == "faceless_abbot":
				var model: Dictionary = models[unit.model]
				oblivion = unit.ai.parasites * model.actions.parasites.oblivion
				var catalog := Unlocks.apply_to(Catalog.for_combat(Catalog.revision(deck.catalog_version)),content)
				for id in unit.ai.erased:
					var item := Instance.find(deck,id)
					if not Chronicle.Combat.Register.eligible(item,catalog.models[item.card_id]): return false
	var rogue = state.get("rogue",{})
	if not rogue is Dictionary or not rogue.get("copies",[]) is Array: return false
	for item in deck.instances:
		if item.card_id not in Catalog.ENEMY_CURSES: continue
		if not item.get("temporary",false): return false
		if not rogue.get("copies",[]).any(func(row): return row is Dictionary and row.get("id") == item.instance_id):
			if item.card_id == "curse.guilt": remaining -= 1
			else: oblivion -= 1
	return remaining == 0 and oblivion == 0

# Vérifier les sources d'après la révision sauvegardée sans déclencher leurs effets.
static func _valid_powers(state: Variant, deck: Dictionary, catalog: Dictionary) -> bool:
	if not state is Dictionary or not state.get("exhausted", []) is Array or not state.get("pacts", []) is Array:
		return false
	if state.has("turn_effects") and not _valid_turn(state.turn_effects,deck,catalog,state.get("exhausted")):
		return false
	if catalog.uses_crit or state.has("crit_rng_state"):
		if not _integer_string(state.get("crit_rng_state")):
			return false
	var expected := []
	var seen := {}
	var credits := 0
	var mage = state.get("mage", {})
	if not mage is Dictionary or not mage.get("spent", []) is Array:
		return false
	for id in state.get("exhausted", []):
		if not id is int:
			return false
		var item := Instance.find(deck, id)
		if item.is_empty():
			return false
		var model: Dictionary = catalog.models[item.card_id]
		for effect in model.effects:
			if effect.op == "energy": credits += effect.value.base
		if model.has("pact"):
			var source := Passives.Effects.pact_source(model, id)
			if source.mode == "unique" and seen.has(model.id):
				return false
			seen[model.id] = true
			expected.append(source)
		elif "exhaust" not in model.get("keywords", []) and not item.get("temporary",false):
			if catalog.deck_id != Catalog.MAGE_DECK or id not in mage.get("spent",[]):
				return false
	if not state.get("energy") is int: return false
	if catalog.deck_id == Catalog.ROGUE_DECK:
		var rogue = state.get("rogue",{})
		if not rogue is Dictionary or not rogue.get("extra_energy",0) is int or rogue.get("extra_energy",0) < 0: return false
		credits += rogue.get("extra_energy",0)
	var formation = state.get("formation",{})
	if state.get("turn") == 1 and formation is Dictionary and formation.get("encounter") == "last_faithful":
		var units = formation.get("units")
		if not units is Array or units.size() != 1 or not units[0] is Dictionary or not units[0].get("ai") is Dictionary:
			return false
		if units[0].ai.get("extra_energy") == true: credits += 1
	if state.energy > 3 + credits and (not state.get("bounty_gold") is int or state.bounty_gold < (state.energy - 3 - credits) * 10):
		return false
	if expected != state.get("pacts", []) or not state.get("turn") is int:
		return false
	return preload("res://src/stat_modifiers.gd").valid(state.get("modifiers", {}), expected, state.turn)

static func _valid_turn(turn: Variant, deck: Dictionary, catalog: Dictionary, exhausted: Variant) -> bool:
	if not catalog.has("general") or not turn is Dictionary: return false
	for key in ["attacks","sacrificed","extra_draw"]:
		if not turn.get(key) is int or turn[key] < 0: return false
	var sieges := []
	for key in ["reactions","boosts"]:
		if not turn.get(key) is Array: return false
		for item in turn[key]:
			if not item is Dictionary or not item.get("card") is int: return false
			var instance := Instance.find(deck,item.card)
			if instance.is_empty(): return false
			var valid := false
			for step in catalog.models[instance.card_id].effects:
				if step.value.base != item.get("amount"): continue
				if key == "reactions" and step.op == "reaction" and item.get("mode") == step.mode:
					if step.mode == "siege":
						if not item.get("amount") is int or not exhausted is Array: return false
						if item.card not in exhausted or item.card in sieges: return false
						sieges.append(item.card)
					valid = true
				if key == "boosts" and step.op == "attack_boost" and item.get("charges") is int and item.charges in range(1,step.charges+1):
					valid = true
			if not valid: return false
	return true

static func _valid_combat(state: Variant, instances: Array) -> bool:
	if not state is Dictionary or not _integer_string(state.get("rng_state")):
		return false
	if state.has("formation"):
		if not Chronicle.Combat.Formation.valid(state.formation):
			return false
		if state.formation.phase:
			if not state.get("hand") is Array or state.get("casting",{}).get("choice",{}) != {}: return false
			# Une restitution due au poison ou à une riposte précède la prochaine pioche.
			if state.formation.get("encounter") == "faceless_abbot":
				if state.hand.size() != state.formation.units.front().ai.returned: return false
			elif not state.hand.is_empty():
				var ledgers := 0
				for pact in state.get("pacts",[]):
					if pact.trigger == "ledger": ledgers += 1
				var paid = state.get("energy_credit")
				if not paid is int or paid < 1 or state.hand.size() > 2 * ledgers * paid: return false
	elif not state.get("enemy_hp") is int or state.enemy_hp < 1:
		return false
	for field in ["hp", "turn", "energy", "block"]:
		if not state.get(field) is int:
			return false
	if state.hp < 1 or state.turn < 1 or state.energy < 0:
		return false
	var cards: Array = state.get("exhausted", []).duplicate()
	if state.get("formation",{}).get("encounter") == "faceless_abbot":
		cards.append_array(state.formation.units.front().ai.erased)
	for spell in state.get("casting", {}).get("entries", []):
		cards.append(spell.instance_id)
	for pile in ["hand", "draw_pile", "discard"]:
		if not state.get(pile) is Array:
			return false
		for card in state[pile]:
			if not card is int:
				return false
			cards.append(card)
	cards.sort()
	var expected := instances.map(func(item): return item.instance_id)
	expected.sort()
	return cards == expected
