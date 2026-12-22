extends RefCounted

const Instance = preload("res://src/card_instance.gd")
const DIE_SALT := 0x4D41474544494531
const BOOK_SALT := 0x4D414745424F4F4B

# Les identifiants concernent uniquement la copie de combat du deck.
var memory := []
var spent := []
var launched := false
var die_rng := RandomNumberGenerator.new()
var book_rng := RandomNumberGenerator.new()
var rolled := false
var generated := false

func restore(seed_value: int, state: Dictionary) -> void:
	var saved: Dictionary = state.get("mage", {})
	memory = saved.get("memory", []).duplicate()
	spent = saved.get("spent", []).duplicate()
	launched = saved.get("launched", false)
	die_rng.seed = seed_value ^ DIE_SALT
	book_rng.seed = seed_value ^ BOOK_SALT
	rolled = saved.has("die_state")
	generated = saved.has("grimoire_state")
	if rolled: die_rng.state = saved.die_state.to_int()
	if generated: book_rng.state = saved.grimoire_state.to_int()

func save_into(state: Dictionary) -> void:
	var saved := {}
	if not memory.is_empty(): saved.memory = memory.duplicate()
	if not spent.is_empty(): saved.spent = spent.duplicate()
	if launched: saved.launched = true
	if rolled: saved.die_state = str(die_rng.state)
	if generated: saved.grimoire_state = str(book_rng.state)
	if not saved.is_empty(): state.mage = saved

func roll_die() -> int:
	rolled = true
	return die_rng.randi_range(1, 20)

func grimoire(deck: Dictionary, catalog: Dictionary, hand: Array, copies: int) -> void:
	if copies == 0: return
	var pool: Array = catalog.general.filter(func(m): return m.id != "mage.l06")
	pool.sort_custom(func(a, b): return a.id < b.id)
	for i in copies:
		var model: Dictionary = pool[book_rng.randi_range(0, pool.size() - 1)]
		var id := Instance.create(deck, model.id)
		deck.instances.back().temporary = true
		hand.append(id)
		generated = true

# Retirer les exemplaires temporaires avant la transmission du deck à la salle suivante.
func cleanup(deck: Dictionary, piles: Array, spells: Array) -> void:
	var kept := []
	var minimum_next := 0
	for item in deck.instances:
		if item.get("temporary", false):
			deck.next_instance_id = mini(deck.next_instance_id, item.instance_id)
			for pile in piles: pile.erase(item.instance_id)
			for spell in spells:
				if spell.instance_id == item.instance_id:
					spells.erase(spell)
					break
		else:
			kept.append(item)
			minimum_next = maxi(minimum_next, item.instance_id + 1)
	deck.instances = kept
	deck.next_instance_id = maxi(deck.next_instance_id, minimum_next)
	memory.clear()
	spent.clear()
	generated = false

static func valid(state: Dictionary, deck: Dictionary, catalog: Dictionary) -> bool:
	var saved = state.get("mage", {})
	if not saved is Dictionary or not saved.get("launched", false) is bool:
		return false
	for key in ["die_state", "grimoire_state"]:
		if saved.has(key) and (not saved[key] is String or str(saved[key].to_int()) != saved[key]):
			return false
	# Mémoire suit l'exemplaire jusqu'à son utilisation ou la fin du tour.
	# Une défausse choisie et un remélange peuvent le faire changer de pile.
	for key in ["memory", "spent"]:
		var ids = saved.get(key, [])
		if not ids is Array: return false
		if ids.is_empty(): continue
		var piles := ["hand", "discard", "draw_pile"] if key == "memory" else ["exhausted"]
		for id in ids:
			if not id is int or ids.count(id) != 1 or Instance.find(deck, id).is_empty():
				return false
			var occurrences := 0
			for pile in piles:
				if not state.get(pile, []) is Array: return false
				occurrences += state.get(pile, []).count(id)
			if occurrences != 1: return false
	var temporary := false
	var curses := {}
	var curse_stats := {"curse.drowned":"intelligence","curse.numb":"dexterity","curse.omen":"luck"}
	for item in deck.instances:
		if not item.get("temporary", false) is bool: return false
		# Une Malédiction ennemie ne déclenche aucune génération du Grimoire.
		if item.card_id in Instance.Catalog.ENEMY_CURSES:
			if not item.get("temporary", false): return false
			continue
		if item.get("temporary", false) and catalog.deck_id != "prototype.rogue":
			var model: Dictionary = catalog.models[item.card_id]
			if not catalog.has("general") or model not in catalog.general or model.get("class_id") != "mage" or model.id == "mage.l06":
				return false
			temporary = true
		if curse_stats.has(item.card_id):
			curses[item.instance_id] = curse_stats[item.card_id]
	if temporary != saved.has("grimoire_state"): return false
	for source in state.get("modifiers", {}).get("sources", []):
		if source.has("curse_id"):
			if source.curse_id not in curses or source.get("stat") != curses[source.curse_id] or source.curse_id in state.get("exhausted", []):
				return false
			curses.erase(source.curse_id)
	return true
