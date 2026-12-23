extends RefCounted

# Les offres et les possessions appartiennent à l’aventure. Ici, on ne conserve
# que les consommations nécessaires pour reprendre un combat au même instant.
const NAIL := "coffin_nail"
const BUCKLE := "gate_buckle"
const MARKER := "copyist_marker"
const BREAD := "pilgrim_bread"
const FANG := "hound_fang"
const GARGOYLE := "bedside_gargoyle"
const MISSAL := "crossed_missal"
const CHALICE := "hospice_chalice"
const HOURGLASS := "vespers_hourglass"
const PENDULUM := "belfry_pendulum"
const GAUNTLET := "watch_gauntlet"
const SPUR := "rampart_spur"
const INKWELL := "vigil_inkwell"
const SEAL := "fourth_seal"
const TOOTH := "gold_tooth"
const SHOVEL := "gravedigger_shovel"
const NEEDLE := "mortician_needle"
const LIMITED := [GAUNTLET, SPUR, INKWELL, TOOTH, NEEDLE]
const Statuses = preload("res://src/statuses.gd")

var meter
var nailed := []
var buckle_spent := false
var marker_spent := false
var fang_spent := false
var played := 0
var spent := {}
var needle_dex := 0
# Seuls les soins réellement reçus assombrissent les objets d’entrée.
var entry_heals := []

# Notifications éphémères. Aucune consommation, sauvegarde ou décision
# ne dépend de la présence d’une vue. Une salve peut frapper plusieurs cibles.
var activations := []

func mark(id: String) -> void:
	if id not in activations: activations.append(id)
	if id in [BREAD,CHALICE] and id not in entry_heals: entry_heals.append(id)

func take_activations() -> Array:
	var pending := activations
	activations = []
	return pending

static func entry_hp(owned: Array, hp: int, maximum: int, kind: String, observer = null, feedback = null) -> int:
	var heal := 3 if BREAD in owned and hp * 2 <= maximum else 0
	if feedback != null and heal > 0 and hp < maximum: feedback.mark(BREAD)
	if observer != null and heal > 0: observer.heal(BREAD,heal,maximum-hp)
	if CHALICE in owned and kind in ["elite", "boss"]:
		if feedback != null and hp + heal < maximum: feedback.mark(CHALICE)
		if observer != null: observer.heal(CHALICE,5,maximum-hp-heal)
		heal += 5
	return mini(maximum, hp + heal)

static func energy_bonus(owned: Array, turn: int, previous: int, observer = null, feedback = null) -> int:
	var bonus := 1 if PENDULUM in owned and turn % 2 == 0 else 0
	if feedback != null and bonus > 0: feedback.mark(PENDULUM)
	if observer != null and bonus > 0: observer.energy(PENDULUM)
	if HOURGLASS in owned and turn > 1 and previous > 0:
		if feedback != null: feedback.mark(HOURGLASS)
		if observer != null: observer.energy(HOURGLASS)
		bonus += 1
	return bonus

func begin_turn(owned: Array, turn: int) -> int:
	var draw := 1 if MISSAL in owned and turn > 1 and played <= 2 else 0
	if draw > 0: mark(MISSAL)
	if meter != null and draw > 0: meter.schedule(MISSAL)
	played = 0
	fang_spent = false
	spent.erase(NEEDLE)
	return draw

func reshuffle(owned: Array) -> int:
	if marker_spent or MARKER not in owned:
		return 0
	marker_spent = true
	mark(MARKER)
	if meter != null: meter.schedule(MARKER)
	return 1

func defense(owned: Array, gain: int, consume := false) -> int:
	if gain <= 0 or buckle_spent or BUCKLE not in owned:
		return gain
	if consume:
		buckle_spent = true
		mark(BUCKLE)
		if meter != null: meter.block(BUCKLE,3)
	return gain + 3

func end_block(fight) -> int:
	if GARGOYLE in fight.relics and fight.effects.attacks == 0:
		return defense(fight.relics, 5)
	return 0

func available(owned: Array, id: String) -> bool:
	return id in owned and not spent.has(id)

# Les incantations comptent au lancement, quelle que soit la date de l’impact.
func played_block(fight, plan: Dictionary, consume := false) -> int:
	var amount := 0
	for id in [GAUNTLET, INKWELL]:
		if not available(fight.relics, id): continue
		if id == GAUNTLET and (not plan.attack or fight.effects.attacks != 1): continue
		if id == INKWELL and not plan.has("delay"): continue
		amount += 4
		if consume:
			spent[id] = true
			mark(id)
			if meter != null: meter.block(id, 4)
	return amount

# Une rafale constitue une seule attaque. Les PV temporaires ne sont pas de
# l’armure. Les intentions disposent de leur propre copie des usages.
func respond(effects, owned: Array, total: int, absorbed: int, loss: int, statuses: Dictionary) -> Array:
	var hits: Array = effects.respond(total, absorbed, loss, statuses)
	if total > 0 and total == absorbed and available(owned, SPUR):
		spent[SPUR] = true
		mark(SPUR)
		var amount := Statuses.damage(10, Statuses.RELIC, {}, statuses)
		hits.push_front({"card":-1,"amount":amount,"kind":Statuses.RELIC})
		if meter != null: meter.grant(SPUR, amount)
	return hits

func corpse_gold(owned: Array) -> int:
	return 10 if available(owned, TOOTH) else 0

func corpse_dex(owned: Array) -> int:
	return 1 if available(owned, NEEDLE) else 0

func consume_corpses(fight) -> void:
	var coins := corpse_gold(fight.relics)
	var dex := corpse_dex(fight.relics)
	if coins > 0:
		spent[TOOTH] = true
		mark(TOOTH)
		fight.gold += coins
		if meter != null: meter.grant(TOOTH, coins)
	if dex > 0:
		spent[NEEDLE] = true
		mark(NEEDLE)
		needle_dex += dex
		if meter != null: meter.grant(NEEDLE, dex)

func eligible_fang(fight, unit: Dictionary) -> bool:
	if fang_spent or FANG not in fight.relics or unit.hp <= 0:
		return false
	var maximum: int = fight.Formation.MODELS[unit.model].max_hp if fight.group else fight.Data.WATCHER.max_hp
	return unit.hp * 2 <= maximum

func _nail(fight, unit: Dictionary) -> bool:
	if NAIL not in fight.relics: return false
	if not fight.group: return not fight.is_summoned() and fight.Data.WATCHER.id not in nailed
	return unit.summoned_by.is_empty() and unit.id not in nailed

# Le bonus fixe se place après les multiplicateurs. La projection n’écrit
# jamais dans les compteurs, même sur la vue de plusieurs cibles.
func preview(fight, plan: Dictionary, target: String, resolving := false) -> void:
	if not resolving:
		var extra_block := played_block(fight, plan)
		plan.block += extra_block
		if plan.has("block_min"):
			plan.block_min += extra_block
			plan.block_max += extra_block
	if plan.block > 0 and not buckle_spent and BUCKLE in fight.relics:
		plan.block = defense(fight.relics, plan.block)
		if plan.has("block_min"):
			plan.block_min = defense(fight.relics, plan.block_min)
			plan.block_max = defense(fight.relics, plan.block_max)
	if not plan.attack or (NAIL not in fight.relics and FANG not in fight.relics): return
	var unit: Dictionary = fight.formation.find(target) if fight.group else fight.focus
	if unit.is_empty() or unit.hp <= 0: return
	var fang := eligible_fang(fight, unit)
	if fang and fight.group and plan.target == "all_enemies":
		for actor in fight.formation.units:
			if actor.id == target: break
			if eligible_fang(fight, actor):
				fang = false
				break
	var extra := (2 if _nail(fight, unit) else 0) + (4 if fang else 0)
	if extra == 0: return
	for step in plan.steps:
		if step.op != "damage": continue
		step.relic_bonus = extra
		step.amount += extra
		plan.damage += extra
		if step.has("critical_damage"):
			step.critical_damage += extra
			plan.critical_damage += extra
		if plan.has("damage_min"):
			plan.damage_min += extra
			plan.damage_max += extra
		break

# Recalcul à l’impact pour les incantations, les vagues et les cibles aléatoires.
func impact(fight, first: bool) -> int:
	var extra := 0
	if _nail(fight, fight.focus):
		nailed.append(fight.focus.id if fight.group else fight.Data.WATCHER.id)
		extra += 2
		mark(NAIL)
		if meter != null: meter.grant(NAIL,2)
	if first and eligible_fang(fight, fight.focus):
		fang_spent = true
		mark(FANG)
		extra += 4
		if meter != null: meter.grant(FANG,4)
	return extra

static func tracks(owned: Array) -> bool:
	for id in LIMITED:
		if id in owned: return true
	return NAIL in owned or BUCKLE in owned or MARKER in owned or FANG in owned or MISSAL in owned

func save_into(state: Dictionary, owned: Array) -> void:
	if not entry_heals.is_empty(): state.entry_heals = entry_heals.duplicate()
	if tracks(owned):
		state.relic_state = {"nailed":nailed.duplicate(), "buckle":buckle_spent,
			"marker":marker_spent, "fang":fang_spent, "played":played if MISSAL in owned else 0}
		for id in LIMITED:
			if id in owned: state.relic_state[id] = spent.has(id)
		if NEEDLE in owned: state.relic_state.needle_dex = needle_dex

func restore(state: Dictionary) -> void:
	activations.clear()
	entry_heals = state.get("entry_heals",[]).duplicate()
	var saved: Dictionary = state.get("relic_state", {})
	nailed = saved.get("nailed", []).duplicate()
	buckle_spent = saved.get("buckle", false)
	marker_spent = saved.get("marker", false)
	fang_spent = saved.get("fang", false)
	played = saved.get("played", 0)
	spent.clear()
	for id in LIMITED:
		if saved.get(id, false): spent[id] = true
	needle_dex = saved.get("needle_dex", 0)

static func valid(state: Dictionary, owned: Array) -> bool:
	if state.has("entry_heals"):
		if state.entry_heals not in [[BREAD],[CHALICE],[BREAD,CHALICE]]: return false
		for id in state.entry_heals:
			if id not in owned: return false
	if not tracks(owned): return not state.has("relic_state")
	if not state.get("relic_state") is Dictionary: return false
	var saved: Dictionary = state.relic_state
	if not saved.get("played") is int or saved.played < 0 or saved.played > 3: return false
	if saved.played and MISSAL not in owned: return false
	for id in LIMITED:
		if saved.has(id) != (id in owned) or not saved.get(id, false) is bool: return false
	if GAUNTLET in owned and not saved[GAUNTLET]:
		var effects = state.get("turn_effects", {})
		if not effects is Dictionary or not effects.get("attacks", 0) is int or effects.get("attacks", 0) >= 2:
			return false
	if INKWELL in owned and not saved[INKWELL]:
		var mage = state.get("mage", {})
		var casting = state.get("casting", {})
		if not mage is Dictionary or mage.get("launched", false) or not casting is Dictionary or casting.get("entries", []) != []:
			return false
	if saved.has("needle_dex") != (NEEDLE in owned): return false
	if NEEDLE in owned:
		if not saved.needle_dex is int or not state.get("turn") is int: return false
		var previous: int = saved.needle_dex - int(saved[NEEDLE])
		if previous < 0 or previous >= state.turn: return false
		if TOOTH in owned and saved[TOOTH] != (saved.needle_dex > 0): return false
	var flags := {"buckle":BUCKLE,"marker":MARKER,"fang":FANG}
	for key in flags:
		if not saved.get(key) is bool or (saved[key] and flags[key] not in owned): return false
	if not saved.get("nailed") is Array: return false
	if not saved.nailed.is_empty() and NAIL not in owned: return false
	var valid_ids := [preload("res://data/duel.gd").WATCHER.id]
	if state.has("formation"):
		valid_ids.clear()
		for i in state.formation.initial.size():
			valid_ids.append("foe_%d" % (i+1))
	for id in saved.nailed:
		if id not in valid_ids: return false
		valid_ids.erase(id)
	return true
