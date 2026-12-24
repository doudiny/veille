extends RefCounted

const Rules = preload("res://src/departure.gd")
const Events = preload("res://src/event_journey.gd")
const Relics = preload("res://src/event_relics.gd")
const Modifiers = preload("res://src/stat_modifiers.gd")
const RogueSummary = preload("res://src/rogue_summary.gd")

static func _add(lines: Array, label: String, amount: int) -> void:
	lines.append({"label":label, "value":("%+d" % amount).replace("-", "−")})

# Le tirage et le résultat après le peuple sont figés dans l'historique.
# Ne pas appliquer les bonus du catalogue actuel à une ancienne incarnation.
static func _body(key: String, entry: Dictionary, race_name: String, current: int) -> Array:
	var initial: int = entry.stats[key]
	var lines := []
	if entry.get("generated_stats", {}).has(key) and entry.has("race_id"):
		var drawn: int = entry.generated_stats[key]
		lines.append({"label":"Tirage du corps · incarnation", "value":str(drawn)})
		_add(lines, "Peuple · %s · incarnation" % race_name, initial - drawn)
	else:
		lines.append({"label":"Valeur de départ enregistrée", "value":str(initial)})
	if current != initial:
		var label := "Variation de l’incarnation"
		if entry.get("boss_choice", {}).get("stat") == key:
			label = "Récompense du boss · incarnation"
		_add(lines, label, current - initial)
	return lines

static func _theft(fight, source: Dictionary) -> String:
	var actor: Dictionary = fight.formation.find(source.owner)
	var model: Dictionary = fight.formation.models.get(actor.get("model", ""), {})
	var label := "Vol · " + str(source.source)
	if model.has("name"):
		label += " · " + str(model.name)
	label += " · jusqu’à restitution ou mort du voleur"
	if model.has("release_every"):
		var left: int = model.release_every - actor.ai.theft_loss
		label += " · encore %d PV à retirer pour le vol le plus ancien" % left
	if source.stat == "vitality":
		label += " · PV max rétablis sans soin"
	return label

static func _modifier_label(fight, source: Dictionary) -> String:
	if source.has("owner"):
		return _theft(fight, source)
	var label: String = source.source
	var duration: String = Modifiers.DURATIONS[source.duration]
	if source.has("instance_id") or source.has("curse_id") or source.has("knowledge_id"):
		var id: int = source.get("instance_id", source.get("curse_id", source.get("knowledge_id")))
		var model: Dictionary = fight.model_for(id)
		label += " · %d énergie%s" % [model.cost, "s" if model.cost > 1 else ""]
		if source.has("curse_id"):
			duration = "jusqu’à la fin du combat ou à sa neutralisation en jouant la carte"
		elif source.has("knowledge_id"):
			label += " · " + str(model.hint) + " · PV perdus non rendus"
		elif model.pact.trigger == "stat_per_turn":
			label += " · +%d par tour" % model.pact.amount
	if source.has("reserve"):
		label += " · %d PV temporaires restants" % source.reserve
	return label + " · " + duration

static func _modifiers(stats: Dictionary, fight) -> void:
	for source in fight.modifiers.sources:
		_add(stats[source.stat].lines, _modifier_label(fight, source), Modifiers.delta(source))
	var swap: Dictionary = fight.modifiers.swap
	if not swap.is_empty():
		# Le décalage enregistré reste fixe même si un autre effet arrive ensuite.
		var label := "Inversion %s ↔ %s · écart figé jusqu’au prochain tour ou à la mort de l’auteur" % [
			Rules.STAT_LABELS[swap.a], Rules.STAT_LABELS[swap.b]]
		_add(stats[swap.a].lines, label, swap.gain_a - swap.loss_a)
		_add(stats[swap.b].lines, label, swap.gain_b - swap.loss_b)
	for key in stats:
		if stats[key].value == 0:
			stats[key].lines.append({"label":"Minimum de la caractéristique", "value":"0"})

# Le moteur applique ces Pactes avant les autres modificateurs. Relever ses
# écarts, y compris si une condition de solde ou de vie n'est plus remplie.
static func _rogue(stats: Dictionary, fight, with_treasure: Dictionary) -> void:
	var needle: int = fight.relic_state.needle_dex
	if needle:
		_add(stats.dexterity.lines, Relics.name_of(fight.RelicState.NEEDLE) + " · combat", needle)
	var wealth := []
	var cornered := []
	var earned := []
	for pact in fight.effects.pacts:
		if pact.trigger not in ["wealth", "cornered", "purse", "last_contract"]:
			continue
		var model: Dictionary = fight.catalog.models[pact.card_id]
		var label := "%s · %d énergie%s · %s" % [model.name, model.cost,
			"s" if model.cost > 1 else "", " ".join(RogueSummary.pact(pact))]
		match pact.trigger:
			"wealth": wealth.append(label)
			"cornered": cornered.append(label)
			_: earned.append(label)
	var base: Dictionary = fight.base_stats()
	if not wealth.is_empty():
		_add(stats.strength.lines, " / ".join(wealth) + " · combat", base.strength - with_treasure.strength)
	if not cornered.is_empty():
		var bonus: int = base.luck - with_treasure.luck
		for key in ["dexterity", "luck"]:
			_add(stats[key].lines, " / ".join(cornered) + " · combat", bonus)
	# Les paiements et les contrats alimentent un compteur commun dans la sauvegarde.
	if not earned.is_empty():
		_add(stats.dexterity.lines, " / ".join(earned) + " · cumul du combat", fight.rogue.bonus_dex)

static func describe(journey, entry: Dictionary, race_name: String, fight) -> Dictionary:
	var hero: Dictionary = journey.run.hero
	var outside: Dictionary = journey.effective_stats()
	var values: Dictionary = fight.stats() if fight else outside
	var raw: Dictionary = fight._start.hero.stats if fight else hero.stats
	var owned: Array = fight.relics if fight else journey.state.get("relics", [])
	var adjusted := Relics.with_treasure(raw, owned, fight.gold) if fight else outside
	var stats := {}
	for key in Rules.STAT_KEYS:
		var lines := _body(key, entry, race_name, raw[key])
		if Relics.TREASURE in owned and key in ["dexterity", "luck"]:
			var label := Relics.name_of(Relics.TREASURE) + " · +1 par tranche de 100 PO détenues"
			_add(lines, label, adjusted[key] - raw[key])
		stats[key] = {"label":Rules.STAT_LABELS[key], "value":int(values[key]), "lines":lines}
	if fight:
		if fight.deck.deck_id == fight.Catalog.ROGUE_DECK:
			_rogue(stats, fight, adjusted)
		_modifiers(stats, fight)
	var dialogue: int = journey.run.dialogue_bonus
	if dialogue:
		var lines: Array = stats.charisma.lines
		_add(lines, Relics.name_of("thread") + " · dialogue uniquement · incarnation", dialogue)
		var total := Events.bonus("confess", outside, dialogue)
		lines.append({"label":"Total de dialogue hors combat avant le dé", "value":str(total)})
	return stats
