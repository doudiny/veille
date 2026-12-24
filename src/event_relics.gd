extends RefCounted

# Une victoire d'événement donne un seul objet, en plus du butin et du récit.
const Catalog = preload("res://src/relic_catalog.gd")
const Rules = preload("res://src/departure.gd")
const Abbey = preload("res://src/abbey.gd")
const TREASURE := "dead_kings_treasure"
const OBOL := "beggar_coin"
const PASS_GOLD := 4
const BRONZE := "bronze_shard"
const SEAL := "forgotten_seal"
const OATH := "broken_oath"
const ENCOUNTERS := {"drowned_bell":BRONZE, "faceless_brother":SEAL, "last_faithful":OATH}
const NAMES := {BRONZE:"Éclat de bronze", SEAL:"Sceau des oubliés", OATH:"Serment brisé"}
const BRONZE_DAMAGE := 8
const SEAL_DRAW := 2
const OATH_GUARD := 6

static func for_encounter(key: String) -> String:
	return ENCOUNTERS.get(key, "")

static func name_of(id: String) -> String:
	if Catalog.starters.has(id): return Catalog.starters[id].name
	return NAMES.get(id,Catalog.models.get(id,{}).get("name",""))

static func rarity(id: String) -> String:
	if Catalog.starters.has(id): return "common"
	if NAMES.has(id): return "event"
	return Catalog.models.get(id,{}).get("rarity","")

# Les anciennes aventures conservaient l'objet initial à part. Réunir les
# provenances pour la consultation sans modifier leurs possessions sauvegardées.
static func origins(entry: Dictionary) -> Dictionary:
	var result := {}
	if entry.has("artifact_id"): result[entry.artifact_id] = "Sanctuaire"
	for id in entry.get("relics",[]):
		if result.has(id): continue
		if NAMES.has(id):
			result[id] = Catalog.Encounters.models[ENCOUNTERS.find_key(id)].name
		else:
			var room = entry.get("relic_awards",{}).find_key(id)
			if room != null:
				result[id] = ("Boss" if room == Abbey.END else "Élite") + " · " + room
	return result

static func with_treasure(stats: Dictionary, owned: Array, gold: int) -> Dictionary:
	var result := stats.duplicate()
	if TREASURE in owned:
		@warning_ignore("integer_division")
		var steps := maxi(0,gold) / 100
		result.dexterity += steps
		result.luck += steps
	return result

static func bonus_gold(card: String, owned: Array) -> int:
	return PASS_GOLD if card == "" and OBOL in owned else 0

static func effect(id: String) -> String:
	if Catalog.starters.has(id): return Catalog.starters[id].description
	match id:
		BRONZE: return "3e attaque · +%d dégâts au premier impact, une seule cible." % BRONZE_DAMAGE
		SEAL: return "Tour 2 · Pioche %d cartes supplémentaires." % SEAL_DRAW
		OATH: return "−%d aux premiers dégâts aux PV après protections, hors sacrifice." % OATH_GUARD
	return Catalog.models.get(id,{}).get("effect","")

static func grant(j) -> void:
	var id := for_encounter(j.visit.encounter)
	if id.is_empty() or id in j.state.get("relics", []): return
	# Un parcours v5 antérieur peut continuer sans recevoir les gains déjà passés.
	if not j.state.has("relics"): j.state.relics = []
	j.visit.relic = id
	acquire(j,id)

static func acquire(j, id: String) -> void:
	if id in j.state.relics: return
	var unified: bool = j.state.has("artifact_version")
	if not NAMES.has(id):
		if not j.state.get("special",false) or not Catalog.allows(id,j.state.get("content",{}),unified): return
	var entry: Dictionary = j.book.history.back()
	j.state.relics.append(id)
	entry.relics = j.state.relics.duplicate()
	if not NAMES.has(id):
		entry.relic_awards[j.state.path.back()] = id
	if Catalog.starters.has(id):
		Rules.apply_artifacts(j.run,j.state.relics)
		# Le Cœur conserve les PV manquants. Seule cette acquisition soigne.
		j.state.hp += j.run.max_hp - j.state.max_hp
		j.state.max_hp = j.run.max_hp
	var label := "Artefact reçu" if unified else "Relique reçue"
	j.state.journal.append("%s · %s · %s" % [label, name_of(id), effect(id)])

# Le gain fixe s'ajoute après les multiplicateurs, une seule fois par résolution.
# Ne jamais modifier le modèle de carte ni les états des autres projections.
static func add_bronze(plan: Dictionary) -> void:
	for step in plan.steps:
		if step.op != "damage": continue
		step.amount += BRONZE_DAMAGE
		plan.damage += BRONZE_DAMAGE
		if step.has("critical_damage"):
			step.critical_damage += BRONZE_DAMAGE
			plan.critical_damage += BRONZE_DAMAGE
		if plan.has("damage_min"):
			plan.damage_min += BRONZE_DAMAGE
			plan.damage_max += BRONZE_DAMAGE
		return

# Avec plusieurs impacts identiques, la réduction ne porte que sur le premier
# ayant traversé l'armure et les PV temporaires. Aucun report du reliquat.
static func prevented(amount: int, protection: int, hits := 1) -> int:
	if amount * hits <= protection: return 0
	return mini(OATH_GUARD, amount - protection % amount)

static func valid_history(entry: Dictionary) -> bool:
	var unified := entry.has("artifact_version")
	if unified:
		if not Rules.Artifacts.valid_start(entry) or not entry.get("depth") is int: return false
	elif entry.has("artifact_offers"): return false
	var special: bool = entry.get("special") == true
	if special:
		if entry.get("adventure_version") not in Abbey.SPECIAL_VERSIONS or not entry.get("relic_awards") is Dictionary: return false
		if (entry.get("result") == "world_test") != entry.has("boss_choice"): return false
		if entry.has("boss_choice") and not preload("res://src/special_rewards.gd").valid_choice(entry.boss_choice,unified): return false
	elif entry.has("special") or entry.has("relic_awards") or entry.has("boss_choice"):
		return false
	if not entry.has("relics"): return not special
	if not entry.relics is Array or entry.get("adventure") != true: return false
	if not entry.get("fragments", {}) is Dictionary: return false
	if unified:
		if entry.relics.is_empty() or entry.relics.front() != entry.artifact_id: return false
		if not entry.get("fragment_rolls",{}) is Dictionary: return false
		for source in entry.get("fragment_rolls",{}).values():
			if ENCOUNTERS.has(source) and ENCOUNTERS[source] not in entry.relics: return false
	var awards: Dictionary = entry.get("relic_awards",{}).duplicate()
	var depth := 0
	for id in entry.relics:
		if not id is String or entry.relics.count(id) != 1: return false
		if unified and id == entry.artifact_id: continue
		var room
		if NAMES.has(id):
			room = entry.get("fragments",{}).find_key(ENCOUNTERS.find_key(id))
		else:
			if not Catalog.models.has(id) and not (unified and Catalog.starters.has(id)): return false
			room = awards.find_key(id)
			awards.erase(room)
		if not room is String: return false
		if unified:
			# Une résolution pacifique peut offrir le fragment sans l'artefact.
			# Seules les victoires portent un reçu de combat dans fragment_rolls.
			if room != Abbey.END:
				if not entry.get("fragment_rolls",{}).has(room): return false
				if NAMES.has(id) and entry.fragment_rolls[room] != ENCOUNTERS.find_key(id): return false
			var rank := int(room.left(-1))
			if rank <= depth or rank > entry.depth: return false
			depth = rank
	return awards.is_empty()

static func valid_combat(state: Dictionary, owned: Array) -> bool:
	if not state.get("relics", []) is Array or state.get("relics", []) != owned: return false
	if owned.is_empty():
		return not state.has("bronze_attacks") and not state.has("oath_spent")
	if not state.get("bronze_attacks") is int or state.bronze_attacks not in range(4): return false
	if not state.get("oath_spent") is bool or (state.oath_spent and OATH not in owned): return false
	return BRONZE in owned or state.bronze_attacks == 0
