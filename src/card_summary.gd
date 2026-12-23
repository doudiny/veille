extends RefCounted

# Présentation seule : le résolveur a déjà appliqué réductions, bonus et statuts.
const Rogue = preload("res://src/rogue_summary.gd")
const Statuses = preload("res://src/statuses.gd")
const Modifiers = preload("res://src/stat_modifiers.gd")
const SOURCES = {"warrior":"Guerrier", "mage":"Reliquaire", "rogue":"Pilleur", "race":"Peuple",
	"curse":"Malédiction", "neutral":"Neutre", "test":"Essai"}
const RARITIES = {"common":1, "rare":2, "legendary":3}
const REFUSALS = {"Énergie insuffisante":"Énergie requise", "Aucune incantation":"Aucun sort",
	"Pacte déjà actif":"Pacte actif", "Choix en attente":"Choix en cours"}

static func description(effect: Dictionary) -> String:
	if effect.get("id") != "mage.c10":
		return effect.get("description", "")
	return "À la résolution du sort, le jeu lance automatiquement un D20. " \
		+ "Ta Chance ajuste le résultat. Ajoute à 8 la moitié du résultat ajusté, arrondie vers le bas. " \
		+ "Un jet ajusté de 13 donne 8 + 6 = 14 dégâts avant modificateurs."

static func build(effect: Dictionary, model: Dictionary = {}) -> Dictionary:
	var id: String = effect.get("id", model.get("id", ""))
	var curse: bool = effect.get("curse", model.get("curse", false)) or id.begins_with("curse.")
	var origin: String = model.get("class_id", effect.get("class_id", id.get_slice(".", 0)))
	if id in ["bash", "guard", "counter"]: origin = "warrior"
	if curse: origin = "curse"
	var rank: String = model.get("rarity", effect.get("rarity", "common"))
	var upgrade = effect.get("upgrade_id", model.get("upgrade_id"))
	var sacrifice: int = effect.get("sacrifice", 0)
	var discard: bool = effect.get("discard_choice", false)
	var reason: String = "" if discard else effect.get("reason", "")
	var lines := _summary(effect, model)
	if effect.has("bronze_wave"):
		lines.insert(1, "+%d sur le 1er" % effect.bronze_wave)
	if lines.is_empty(): lines.append("Technique")
	# Le coût en PV et le motif de refus restent visibles même sur trois lignes.
	if id == "curse.oblivion" and (discard or not reason.is_empty()):
		# Les deux lignes de la consigne doivent rester consécutives.
		var status: String = "Défausser" if discard else REFUSALS.get(reason,reason)
		if reason == "Aucune autre carte à défausser": status = "Injouable seule"
		lines.push_front(status)
	elif discard:
		lines.insert(1, "Défausser")
	else:
		if not reason.is_empty(): lines.insert(1, REFUSALS.get(reason, reason))
		if sacrifice > 0:
			var payment := ("Surcharge −%d PV" if model.get("overload", false) else "Sacrifice %d PV") % sacrifice
			if effect.has("insurance"):
				payment = "%d PO + %d PV" % [effect.gold_cost, sacrifice]
			lines.insert(1, payment)
	var hint: String = effect.get("hint", "")
	if effect.get("target") == "all_enemies" and hint == "Tous les ennemis": hint = ""
	if lines.size() == 1 and not hint.is_empty() and hint.length() <= 16 and hint != lines[0]:
		lines.append(hint)
	return {
		"id":id, "title":effect.get("name", model.get("name", "")),
		"cost":int(effect.get("cost", model.get("cost", 0))),
		"cost_label":"—" if model.get("unplayable",false) else str(effect.get("cost",model.get("cost",0))),
		"value":lines[0], "hint":lines[1] if lines.size() > 1 else "",
		"extra":lines[2] if lines.size() > 2 else "",
		"source":SOURCES.get(origin, "Neutre"), "rarity":0 if curse else RARITIES.get(rank, 1),
		"upgraded":effect.get("upgraded", model.get("upgraded", upgrade != null and upgrade != "")),
		"disabled":not reason.is_empty(), "reason":reason, "sacrifice":sacrifice
	}

static func _summary(e: Dictionary, model: Dictionary) -> Array:
	if e.get("id", model.get("id")) == "warrior.l05":
		return ["+%d armure" % e.block, "Tour suivant", "Reste ×2 sur tous"]
	if e.get("id", model.get("id")) == "mage.l07":
		var wait: int = e.get("cast_delay", e.get("delay", 1))
		var waves: Array = e.get("steps", []).filter(func(step): return step.op == "damage")
		var total := "%d dégâts · tous" % e.damage
		if waves.size() == 2: total = "%d + %d · tous" % [waves[0].amount, waves[1].amount]
		return [total, "Immédiat" if wait == 0 else "Incantation %d" % wait, "2e si autre sort"]
	if e.get("id", model.get("id")) == "curse.oblivion":
		return ["Défausse", "une autre carte", "Puis épuisement"]
	if e.get("id", model.get("id")) == "mage.c10" and e.has("damage_min"):
		var delay: int = e.get("cast_delay", e.get("delay", 1))
		var timing := "Immédiat" if delay == 0 else "Dans 1 tour" if delay == 1 else "Dans %d tours" % delay
		return ["%d à %d dégâts" % [e.damage_min, e.damage_max], timing, "D20 automatique"]
	if e.get("id", model.get("id")) == "curse.guilt":
		return ["−3 PV si en main", "en fin de tour", "Jouer ou défausser"]
	if (model.get("class_id") == "rogue" and model.has("rarity")) or model.get("id") in ["curse.numb","curse.omen","curse.greed"]:
		return Rogue.lines(e,model)
	var lines := []
	var steps: Array = e.get("steps", [])
	var id: String = e.get("id", "")
	var hint: String = e.get("hint", "")
	if e.has("pact"):
		lines = _pact(e.pact, hint)
		lines.append("Pacte unique" if e.pact.get("mode") == "unique" else "Pacte cumulable")
	elif e.has("focus"):
		if hint.begins_with("Avance un sort de "):
			lines = ["Avance un sort", "Délai −" + hint.trim_prefix("Avance un sort de ")]
		else:
			lines = ["Pioche", "Puis défausse"]
	elif e.has("damage_min"):
		lines.append("%d à %d dégâts" % [e.damage_min, e.damage_max])
	elif e.get("attack", false) or e.get("damage", 0) > 0:
		lines.append(("%d dégâts · tous" if e.get("target") == "all_enemies" else "%d dégâts") % e.damage)
	if e.get("block", 0) > 0 or steps.any(func(s): return s.op == "gain_block"):
		lines.append("+%d armure" % e.block)
	if e.has("energy"): lines.append("+%d énergie" % e.energy)
	if e.has("critical"):
		lines.append("Crit. %d %% · %d" % [e.critical.chance, e.critical_damage])
	if e.has("delay"):
		var shown_delay: int = e.get("cast_delay", e.delay)
		lines.append("Immédiat" if shown_delay == 0 else "Incantation %d" % shown_delay)
	elif e.get("duality", false):
		lines.append("Dualité")
		if model.has("duality"):
			var delay: int = model.duality.delay
			if model.duality.target == "all_enemies":
				lines.append("Tous après %d t." % delay)
			else:
				lines.append(("ou dans %d tour" if delay == 1 else "ou dans %d tours") % delay)
	var impacts := 0
	for step in steps:
		match step.op:
			"damage":
				impacts += 1
				if step.has("kill_energy"): lines.append("+%d énergie si KO" % step.kill_energy)
			"draw":
				lines.append(("Si crit. +%d carte" if step.on_critical else "Pioche %d") % step.amount)
			"next_attack": lines.append("Attaque +%d" % step.amount)
			"apply_status":
				var name: String = Statuses.catalog()[step.status_id].name
				lines.append("%s %d" % [name, step.amount])
			"attack_boost":
				lines.append("+%d dégâts" % step.amount)
				lines.append("%d attaques" % step.charges)
			"reaction":
				match step.mode:
					"reflect": lines.append_array(["Renvoie le choc", "absorbé"])
					"blocked_draw": lines.append_array(["Blocage total", "Pioche %d" % step.amount])
					_:
						lines.append("Riposte %d" % step.amount)
						lines.append({"wounded":"Si blessé", "each":"Par attaque", "next":"Une fois"}[step.mode])
			"accelerate": lines.append("Un sort −%d tour" % step.amount)
			"accelerate_all": lines.append_array(["Tous les sorts", "Délai −%d" % step.amount])
			"resolve_spell": lines.append_array(["Résous un sort", "Au choix"])
			"memory": lines.append_array(["Reprends %d carte" % step.amount, "de la défausse", "Gratuite ce tour"])
			"distort": lines.append_array(["Dégâts ×%d" % step.amount, "Délai +1 tour"])
			"neutralize": lines.append_array(["Neutraliser", "Malus de %d INT" % step.amount])
	if impacts > 1: lines.append("%d coups" % impacts)
	if e.get("bonus_damage", 0) > 0:
		lines.append("Bonus +%d inclus" % e.bonus_damage)
	elif e.get("discount", 0) > 0:
		lines.append("Coût réduit −%d" % e.discount)
	if "exhaust" in e.get("keywords", []) and not e.has("pact"):
		lines.append("Épuisement")
	if model.get("overload", false) and e.get("sacrifice", 0) == 0:
		lines.append("Surcharge")
	if lines.size() == 1:
		match id:
			"warrior.c01": lines.append("Garde l’armure")
			"warrior.c05": lines.append_array(["Après attaque", "Pioche bonus"])
			"warrior.c06": lines.append_array(["Bonus si déjà", "attaqué ce tour"])
			"warrior.c12": lines.append_array(["Si Faiblesse", "Pioche bonus"])
			"warrior.r01": lines.append("Selon l’armure")
			"warrior.r02": lines.append("PV sacrifiés")
			"warrior.r03": lines.append("Attaques jouées")
			"mage.c13": lines.append("Sorts en attente")
			"mage.r06": lines.append_array(["Si Faiblesse", "Vulnérabilité"])
			"mage.word": lines.append("Selon les sorts")
			"mage.projectile", "mage.barrier": lines.append("Selon l’INT")
			"rogue.dodge": lines.append("Selon la DEX")
			"warrior.guard", "guard": lines.append("Selon la VIT")
	return lines

static func _pact(pact: Dictionary, hint: String) -> Array:
	var value: int = pact.amount
	match pact.trigger:
		"stat", "stat_per_turn":
			var label := "+%d %s" % [value, Modifiers.SHORT[pact.stat]]
			return [label, "Par tour"] if pact.trigger == "stat_per_turn" else [label]
		"turn_started": return ["+%d armure" % value, "Par tour"]
		"critical_hit": return ["+%d armure" % value, "Par critique"]
		"attack_bonus": return ["+%d dégâts" % value, "Par attaque"]
		"knowledge": return [hint]
		"catalyst": return ["Délais −%d" % value, "Si Malédiction"]
		"cathedral": return ["%d %% VIT" % value, "en armure", "au 1er sacrifice"]
		"clock": return ["Délai −%d" % value, "Premier sort"]
		"grimoire": return ["+%d carte" % value, "Par tour"]
	return ["Pacte"]
