extends RefCounted

const Rules = preload("res://src/departure.gd")
const Passives = preload("res://src/passives.gd")
const Relics = preload("res://src/event_relics.gd")
const Sources = preload("res://src/incarnation_sources.gd")

# Ne consulter que les objets déjà reçus. Avant l'inventaire unifié,
# l'artefact de départ était conservé à part.
static func _artifacts(journey) -> Array:
	var owned: Array = journey.state.get("relics", []).duplicate()
	var starter: String = journey.run.artifact.id
	if starter not in owned:
		owned.push_front(starter)
	var result := []
	for id in owned:
		result.append({"name":Relics.name_of(id), "text":Relics.effect(id)})
	return result

static func _combat_pending(lines: Array, fight) -> void:
	var next: int = fight.turn + 1
	if fight.energy_credit:
		lines.append("Contrats honorés · +%d énergie%s au tour %d." % [
			fight.energy_credit, "s" if fight.energy_credit > 1 else "", next])
	if fight.formation.bound:
		lines.append("Entrave ennemie · −1 énergie au tour %d." % next)
	if fight.effects.extra_draw:
		lines.append("Attaque bloquée · +%d carte%s au tour %d." % [
			fight.effects.extra_draw, "s" if fight.effects.extra_draw > 1 else "", next])
	if fight.effects.next_attack:
		lines.append("Attaque préparée · +%d dégâts à la prochaine attaque de ce tour." % fight.effects.next_attack)
	for boost in fight.effects.boosts:
		lines.append("Renfort d’attaque · +%d dégâts par attaque ce tour. Utilisations restantes · %d." % [
			boost.amount, boost.charges])
	var guilt: int = fight.guilt_loss()
	if guilt > 0:
		lines.append("Malédiction en main · %d dégâts en fin de tour, hors armure, avant les autres protections." % guilt)
	if fight.rogue.free:
		lines.append("Achats du Pilleur · gratuits ce tour, gains nets uniquement.")
	if fight.rogue.debt:
		lines.append("Prochaine carte de ce tour · 1 PV par tranche entamée de 5 PO manquantes.")
	if fight.rogue.insurance:
		lines.append("Mise du Pilleur · +%d PO au tour %d ou à la victoire si tu ne perds aucun PV." % [
			fight.rogue.insurance, next])
	if fight.rogue.interest:
		lines.append("Intérêts du Pilleur · +%d PO à la victoire." % fight.rogue.interest)
	for hire in fight.rogue.mercenaries:
		var model: Dictionary = fight.model_for(hire.card)
		lines.append("Renfort payé · %d dégâts de base à tous à chaque fin de ton tour. Déclenchements restants · %d." % [
			model.effects[0].value.base, hire.remaining])

static func _pending(state: Dictionary, fight) -> Array:
	var lines := []
	if "pain" in state.facts:
		lines.append("Ration de pain · +12 PV supplémentaires à la prochaine halte.")
	if "last_flame" in state.facts and "flame_spent" not in state.facts:
		lines.append("La dernière flamme · jusqu’à +15 PV après une victoire sous 25 % des PV, une fois par monde.")
	if Relics.SEAL in state.get("relics", []) and (not fight or fight.turn < 2):
		var when := "au tour 2" if fight else "au tour 2 du prochain combat"
		lines.append("%s · +%d cartes %s." % [Relics.name_of(Relics.SEAL), Relics.SEAL_DRAW, when])
	if fight:
		_combat_pending(lines, fight)
	return lines

static func snapshot(journey) -> Dictionary:
	if journey == null or journey.run.is_empty() or journey.state.is_empty():
		return {}
	var state: Dictionary = journey.state
	var hero: Dictionary = journey.run.hero
	var entry: Dictionary = journey.book.history.back()
	# Le dernier combat peut rester chargé derrière la récompense, alors
	# que le soin, l'or et les nouvelles possessions appartiennent au trajet.
	var fight = journey.fight if state.mode == "combat" else null
	var race_id: String = entry.get("race_id", "")
	var races := Rules.Races.catalog(Rules.STAT_KEYS)
	var race_name: String = races.get(race_id, {}).get("name", "Peuple inconnu")
	var passive: Dictionary = Passives.catalog().get(entry.get("passive_id", ""), {})
	var explanation := "Aucun effet enregistré pour cette incarnation."
	if not passive.is_empty():
		explanation = Passives.description(passive)
		if passive.has("requires"):
			explanation = Passives.status(passive) + " · " + explanation
	return {
		"race_id":race_id, "race_name":race_name,
		"class_id":hero.id, "class_name":hero.name,
		"hp":fight.hp if fight else state.hp,
		"max_hp":fight.max_hp() if fight else state.max_hp,
		"gold":fight.gold if fight else state.gold,
		"passive_name":passive.get("name", "Aucun passif"), "passive_text":explanation,
		"stats":Sources.describe(journey, entry, race_name, fight),
		"pending":_pending(state, fight), "artifacts":_artifacts(journey),
	}
