extends RefCounted

# Une victoire d'événement donne un seul objet, en plus du butin et du récit.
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
	return NAMES.get(id, "")

static func effect(id: String) -> String:
	match id:
		BRONZE: return "3e attaque · +%d dégâts au premier impact, une seule cible." % BRONZE_DAMAGE
		SEAL: return "Tour 2 · Pioche %d cartes supplémentaires." % SEAL_DRAW
		OATH: return "−%d aux premiers dégâts aux PV après protections, hors sacrifice." % OATH_GUARD
	return ""

static func grant(j) -> void:
	var id := for_encounter(j.visit.encounter)
	if id.is_empty() or id in j.state.get("relics", []): return
	# Un parcours v5 antérieur peut continuer sans recevoir les gains déjà passés.
	if not j.state.has("relics"): j.state.relics = []
	j.state.relics.append(id)
	j.visit.relic = id
	j.book.history.back().relics = j.state.relics.duplicate()
	j.state.journal.append("Relique reçue · %s · %s" % [name_of(id), effect(id)])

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
	if not entry.has("relics"): return true
	if not entry.relics is Array or entry.get("adventure") != true: return false
	if not entry.get("fragments", {}) is Dictionary: return false
	var sources: Array = entry.get("fragments", {}).values()
	for id in entry.relics:
		if not id is String or not NAMES.has(id) or entry.relics.count(id) != 1: return false
		if ENCOUNTERS.find_key(id) not in sources: return false
	return true

static func valid_combat(state: Dictionary, owned: Array) -> bool:
	if not state.get("relics", []) is Array or state.get("relics", []) != owned: return false
	if owned.is_empty():
		return not state.has("bronze_attacks") and not state.has("oath_spent")
	if not state.get("bronze_attacks") is int or state.bronze_attacks not in range(4): return false
	if not state.get("oath_spent") is bool or (state.oath_spent and OATH not in owned): return false
	return BRONZE in owned or state.bronze_attacks == 0
