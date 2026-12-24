extends RefCounted

const Abbey = preload("res://src/abbey.gd")
const ZONES = {"early":"cemetery", "middle":"cloister", "late":"nave"}
const SPECIAL = {
	"faceless_abbot":"archive", "candle_widow":"chapel", "great_ringer":"belfry",
	"drowned_bell":"flooded", "office_noye":"flooded", "study_drowned_ringer":"flooded",
	"faceless_brother":"confessional", "last_faithful":"altar"
}
const ELITE_TRIALS = {
	"executioner":"cemetery", "matron":"cemetery", "prior":"cloister",
	"name_devourer":"cloister", "twins":"nave"
}

# La rencontre enregistrée peut différer du groupe prévu, notamment au beffroi.
# Les positions des survivants changent pendant le combat et ne servent pas ici.
static func resolve(room: Dictionary, encounter: String) -> Dictionary:
	if SPECIAL.has(encounter):
		return {"id":SPECIAL[encounter], "elite":false}
	var depth: Variant = room.get("depth")
	if depth is int and depth >= 1 and depth <= 15:
		return {"id":ZONES[Abbey.segment(depth)], "elite":room.get("kind") == "elite"}
	if ELITE_TRIALS.has(encounter):
		return {"id":ELITE_TRIALS[encounter], "elite":true}
	return {"id":_trial_zone(encounter), "elite":false}

# Les duels du bestiaire ne possèdent pas de salle. Les essais historiques de
# groupes reprennent leur première zone disponible. Sans contexte, garder le quai.
static func _trial_zone(encounter: String) -> String:
	match encounter:
		"study_watcher", "study_bell_ringer", "pit_hound", "pit_pack", "penitent", "undertaker", "mourner":
			return "cemetery"
		"study_ash_sister", "study_bearer", "chain_monk", "wax_child", "blind_copyist":
			return "cloister"
		"choir_knight", "dissonant_cantor", "confessor", "headless_saint":
			return "nave"
	var group: Dictionary = Abbey.E.catalog.groups.get(encounter, {})
	for segment in group.get("segments", []):
		if ZONES.has(segment):
			return ZONES[segment]
	return ""
