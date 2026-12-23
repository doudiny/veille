extends RefCounted

const Map = preload("res://src/abbey.gd")
const Rules = preload("res://src/departure.gd")
const Instance = preload("res://src/card_instance.gd")
const SCENES = ["confessional","votive"]
const FRAGMENTS = {"drowned_bell":"Écho des profondeurs", "faceless_brother":"Souvenir", "last_faithful":"Dernière bénédiction",
	"great_ringer":"Dernier glas", "faceless_abbot":"Souvenir", "candle_widow":"Dernière bénédiction"}
const OBJECTS = {"drowned_bell":"Battant rouillé", "faceless_brother":"Visage de cire", "last_faithful":"La dernière flamme"}
const FACTS = {"drowned_bell":"rusty_clapper", "faceless_brother":"wax_face", "last_faithful":"last_flame"}
const CHECKS = {
	"listen":["intelligence","INT",14], "confess":["charisma","CHA",13],
	"snuff":["dexterity","DEX",14], "offer":["charisma","CHA",13],
	"inspect":["intelligence","INT",15]
}
const LABELS = {
	"listen":"Écouter jusqu’au bout", "confess":"Confesser une faute",
	"snuff":"Éteindre les trois cierges", "offer":"Déposer trois offrandes",
	"inspect":"Examiner les inscriptions"
}
const EFFECTS = {
	"listen":"Combat · le Frère vole 1 point en cas de réussite, 3 en cas d’échec.",
	"confess":"Réussite · retire la Malédiction et soigne 6 PV. Échec · aucun effet.",
	"snuff":"Combat · +1 énergie au premier tour en cas de réussite. Échec · combat normal.",
	"offer":"Paix · 10 PO en cas de réussite, 15 PO en cas d’échec.",
	"inspect":"Réussite · paix gratuite. Échec · les autres choix restent ouverts."
}
const CANDLES = "« Trois pour la nef. Comme chaque matin. Il faudra bien qu’un jour quelqu’un lui dise. »"
const BELL = "« Où avez-vous trouvé cela ? Je lui avais pourtant ordonné de ne jamais répondre. »"
const ABBOT = "« Ah. Vous avez retrouvé l’un de vos visages. »\n« Nous en conservons encore beaucoup d’autres. »"
const WIDOW = "« Cette flamme… Il a donc trouvé le chemin du retour. »"
const PEACE = "« Vous êtes le premier à donner quelque chose depuis que les cloches se sont tues. »\nIl détache de sa poitrine une petite lanterne. « Prenez-la. Je crois que je peux rentrer maintenant. »"
const PEDDLER = "Qui apporte les cierges ? « Le même homme depuis trois cents ans. Il refuse toujours que je le paie. »"

# Le texte et les pourcentages sont publics. Aucun de ces calculs ne lit les dés.
static func bonus(action: String, stats: Dictionary, dialogue: int) -> int:
	return stats[CHECKS[action][0]] + (dialogue if CHECKS[action][0] == "charisma" else 0)

static func option(action: String, stats: Dictionary, dialogue: int) -> Dictionary:
	var base := bonus(action,stats,dialogue)
	var threshold: int = CHECKS[action][2]
	var chance := roundi(100.0 * clampi(7+base-threshold,0,6) / 6.0)
	var roll_text := "%s %d" % [CHECKS[action][1],stats[CHECKS[action][0]]]
	if CHECKS[action][0] == "charisma" and dialogue: roll_text += " + %d" % dialogue
	return {"action":action, "label":LABELS[action], "hint":EFFECTS[action],
		"check":"%s + D6 ≥ %d   ·   %d %%" % [roll_text,threshold,chance]}

static func options(scene: String, stats: Dictionary, dialogue: int, wallet: int, curse_id: int, examined: bool) -> Array:
	var choices := []
	if scene == "confessional":
		choices.append(option("listen",stats,dialogue))
		if curse_id >= 0:
			var purge := option("confess",stats,dialogue)
			purge.instance_id = curse_id
			choices.append(purge)
		choices.append({"action":"leave","label":"Quitter le confessionnal"})
	else:
		choices.append(option("snuff",stats,dialogue))
		if wallet >= 15:
			choices.append(option("offer",stats,dialogue))
		if not examined: choices.append(option("inspect",stats,dialogue))
		choices.append({"action":"leave","label":"Respecter son recueillement"})
	return choices

static func open(j) -> void:
	var v: Dictionary = j.visit
	var id: String = j.state.path.back()
	v.version = 1
	v.wallet = j.state.gold
	v.roll = Map.local_seed(j.run.seed,"event",id)%6+1
	if j.room.scene == "votive":
		v.inspection_roll = Map.local_seed(j.run.seed,"inscriptions",id)%6+1
	else:
		# La stèle est l’unique source permanente en v5, un exemplaire maximum.
		for item in j.book.active.deck.instances:
			if item.card_id == "curse.drowned" and not item.get("temporary",false):
				v.curse_id = item.instance_id
	v.options = options(j.room.scene,j.effective_stats(),j.run.dialogue_bonus,v.wallet,v.get("curse_id",-1),false)

static func choose(j, index: int) -> bool:
	var v: Dictionary = j.visit
	var s: Dictionary = j.state
	var choice: Dictionary = v.options[index]
	var action: String = choice.action
	if action == "leave":
		v.choice = index
		s.journal.append(choice.label+" · Tu repars en silence.")
		s.mode = "map"
		return true
	var curse := {}
	if action == "confess":
		curse = Instance.find(j.book.active.deck,choice.instance_id)
		if curse.get("card_id") != "curse.drowned" or curse.get("temporary",false): return false
	if action == "offer" and s.gold < 15: return false
	if action == "inspect" and v.has("examined"): return false
	var die: int = v.inspection_roll if action == "inspect" else v.roll
	var score := bonus(action,j.effective_stats(),j.run.dialogue_bonus)+die
	var ok: bool = score >= CHECKS[action][2]
	var note := "%s · D6 %d · total %d/%d · %s" % [choice.label,die,score,CHECKS[action][2],"Réussite" if ok else "Échec"]
	if action == "inspect":
		v.examined = true
		if not ok:
			v.inspection_note = note+"\nLes inscriptions restent indéchiffrables."
			v.options.remove_at(index)
			s.journal.append(v.inspection_note)
			return true
	v.choice = index
	v.success = ok
	match action:
		"listen","snuff":
			var detail := "Vol initial réduit à 1 point." if ok else "Vol initial de 3 points."
			if action == "snuff": detail = "Une énergie supplémentaire au premier tour." if ok else "Le fidèle t’a entendu."
			v.result_text = note+"\n"+detail
			s.journal.append(v.result_text)
			return j.begin_encounter("faceless_brother" if action == "listen" else "last_faithful")
		"confess":
			if ok:
				j.book.active.deck.instances.erase(curse)
				s.facts.append("purified")
				var healed := mini(6,s.max_hp-s.hp)
				s.hp += healed
				note += "\nLa Malédiction quitte ton deck. +%d PV." % healed
			else:
				note += "\nTa faute reste sans absolution. La Malédiction demeure, sans soin."
		"offer","inspect":
			var cost := (10 if ok else 15) if action == "offer" else 0
			s.gold -= cost
			v.offering = cost
			note += (" · −%d PO" % cost if cost else " · Rituel gratuit")+"\n"+PEACE
			if met_peddler(s): note += "\n"+PEDDLER
			grant(j,"last_faithful")
			note += "\nLa dernière flamme et le fragment Dernière bénédiction reçus."
	v.result_text = note
	s.journal.append(note)
	s.mode = "map"
	j.sync_wallet()
	return true

static func met_peddler(s: Dictionary) -> bool:
	return "feu" in s.facts or "suif" in s.facts

static func recognize(j) -> void:
	var s: Dictionary = j.state
	match s.world.boss:
		"great_ringer":
			if "rusty_clapper" not in s.facts: return
			j.visit.result_text = BELL
			s.journal.append("Le Grand Sonneur reconnaît le battant. "+BELL)
		"faceless_abbot":
			if "wax_face" not in s.facts: return
			j.visit.result_text = ABBOT
			s.journal.append("L’Abbé reconnaît le Visage de cire. "+ABBOT)
		"candle_widow":
			if "last_flame" not in s.facts: return
			j.visit.result_text = WIDOW
			s.journal.append("La Veuve reconnaît La dernière flamme. "+WIDOW)

static func grant(j, source: String) -> void:
	var s: Dictionary = j.state
	var id: String = s.path.back()
	if s.fragments.has(id): return
	s.fragments[id] = source
	if FACTS.has(source): s.facts.append(FACTS[source])
	var entry: Dictionary = j.book.history.back()
	entry.fragments = s.fragments.duplicate()
	match source:
		"drowned_bell":
			s.journal.append("Battant rouillé · Un lourd morceau de bronze rongé par l’eau. À ton oreille, quelqu’un frappe contre une paroi.")
		"faceless_brother":
			s.journal.append(mask(j.book.history))
		"last_faithful":
			s.journal.append("La dernière flamme · Une petite lanterne dont la mèche semble ne jamais se consumer. « Tant qu’une seule lumière demeure, quelqu’un attend encore. »")

static func mask(history: Array) -> String:
	for i in range(history.size()-2,-1,-1):
		var old: Dictionary = history[i]
		if old.result != "death": continue
		var races := Rules.Races.catalog(Rules.STAT_KEYS)
		var people: String = races.get(old.get("race_id",""),{}).get("name","")
		var job: String = {"rogue":"Pilleur de tombes","warrior":"Guerrier","mage":"Reliquaire"}.get(old.class_id,"")
		var cause: String = Map.E.models.get(old.get("death_cause",""),{}).get("name","")
		var hint := " Tu te souviens du dernier coup du %s." % cause if not cause.is_empty() else ""
		if old.get("death_cause") == "poison": hint = " Tu retrouves sur ta langue le goût du poison."
		return "Visage de cire · Tu reconnais les traits de ton incarnation n°%d (%s). Tu as porté ce visage.%s" % [old.id,job+(" · "+people if people else ""),hint]
	return "Visage de cire · Un masque parfaitement lisse. Lorsque tu détournes le regard, tu entends quelqu’un respirer derrière."

static func victory(j) -> void:
	var s: Dictionary = j.state
	var v: Dictionary = j.visit
	if FACTS.has(v.encounter) or (s.world.version >= 6 and v.encounter == s.world.boss):
		grant(j,v.encounter)
		s.journal.append("Fragment reçu · "+FRAGMENTS[v.encounter])
		if v.encounter == "drowned_bell" and j.fight.heard_knocks():
			v.listened = true
			s.journal.append("Sous son nom, trois mots ont été inscrits d’une main tremblante. « Elle répond encore. »")
	if "last_flame" in s.facts and "flame_spent" not in s.facts and s.hp > 0 and 4*s.hp < s.max_hp:
		v.flame_heal = mini(15,s.max_hp-s.hp)
		s.hp += v.flame_heal
		s.facts.append("flame_spent")
		s.journal.append("La dernière flamme · +%d PV. La lanterne se rallumera au prochain monde." % v.flame_heal)

# Reconstituer les choix à partir des conditions d’entrée, jamais du solde après paiement.
static func valid_visit(scene: String, id: String, v: Dictionary, entry: Dictionary, mode: String, cursed: bool, owned: Array = []) -> bool:
	if v.get("version") != 1 or not v.get("wallet") is int or v.wallet < 0: return false
	if v.has("curse_id") != (cursed and scene == "confessional"): return false
	if v.has("curse_id") and (not v.curse_id is int or v.curse_id < 0): return false
	var seed_value: int = entry.seed.to_int()
	if v.get("roll") != Map.local_seed(seed_value,"event",id)%6+1: return false
	# Le Fil peut avoir été acquis après cette visite. Seuls les objets déjà
	# présents sur le chemin à cet instant modifient le test sauvegardé.
	var collection: Array = owned if entry.has("artifact_version") else [entry.artifact_id]
	var dialogue: int = Rules.Artifacts.bonuses(collection).get("dialogue",0)
	var stats := preload("res://src/event_relics.gd").with_treasure(entry.stats,owned,v.wallet)
	var failed := false
	if scene == "votive":
		if v.get("inspection_roll") != Map.local_seed(seed_value,"inscriptions",id)%6+1: return false
		if v.has("examined"):
			if v.examined != true: return false
			failed = stats.intelligence + v.inspection_roll < CHECKS.inspect[2]
	elif v.has("examined") or v.has("inspection_roll"): return false
	if v.get("options") != options(scene,stats,dialogue,v.wallet,v.get("curse_id",-1),failed): return false
	if not v.get("result_text","") is String or not v.get("inspection_note","") is String: return false
	if not v.has("encounter") and (v.has("loot") or v.has("offers") or v.has("reward")): return false
	if mode == "scene":
		return not v.has("choice") and not v.has("encounter") and not v.has("success") and not v.has("offering") and (not v.has("examined") or failed)
	if not v.get("choice") is int or v.choice not in range(v.options.size()): return false
	var action: String = v.options[v.choice].action
	if (v.has("examined") and not failed) != (action == "inspect"): return false
	if action == "leave":
		return mode == "map" and not v.has("success") and not v.has("encounter") and not v.has("offering")
	var die: int = v.inspection_roll if action == "inspect" else v.roll
	if v.get("success") != (bonus(action,stats,dialogue)+die >= CHECKS[action][2]): return false
	if action in ["listen","snuff"]:
		return not v.has("offering") and v.get("encounter") == ("faceless_brother" if action == "listen" else "last_faithful")
	if mode != "map" or v.has("encounter"): return false
	if action == "confess": return not v.has("offering")
	return v.get("offering") == (0 if action == "inspect" else 10 if v.success else 15)
