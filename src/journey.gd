extends RefCounted

const Map = preload("res://src/abbey.gd")
const Rewards = preload("res://src/rewards.gd")
const Unlocks = preload("res://src/class_unlocks.gd")
const C = preload("res://src/combat.gd")
const Events = preload("res://src/event_journey.gd")
const Relics = preload("res://src/event_relics.gd")
const Rules = preload("res://src/departure.gd")
const Special = preload("res://src/special_rewards.gd")
var _trial := {}
# Hors de la sauvegarde. Seul le simulateur fournit un observateur.
var artifact_meter
var book
var run: Dictionary
var state: Dictionary
var fight: C
var room: Dictionary:
	get: return state.world.rooms[state.path.back()]
var visit: Dictionary:
	get: return state.visits[state.path.back()]

func _init(chronicle) -> void:
	book = chronicle

func start(departure: Dictionary, version := Map.VERSION, special := false, progression := false,
		custom_seed := false, unified := false) -> bool:
	if unified and (not progression or not special): return false
	var offered := []
	if progression:
		offered = Rules.validated_offers(departure,book.profile,unified)
		if offered.is_empty(): return false
	if special and (version not in Map.SPECIAL_VERSIONS or Relics.Catalog.models.is_empty()): return false
	var world := Map.generate(departure.seed,version)
	if world.has("error"):
		push_error(world.error)
		return false
	if progression:
		departure = departure.duplicate(true)
		departure.content = Unlocks.snapshot(book.profile, departure.hero.id)
	var initial := C.new(departure,departure.seed)
	if not book.begin(departure,initial):
		return false
	run = departure
	state = {"world":world,"path":[Map.START],"mode":"map","hp":initial.hp,"max_hp":initial.max_hp(),
		"gold":initial.gold,"bounty":0,"facts":[],"journal":[],"quest":"","visits":{}}
	_trial = {}
	book.active.journey = state
	if progression:
		state.content = departure.content.duplicate(true)
		book.history.back().content = departure.content.duplicate(true)
	# L’éligibilité dépend du départ, jamais des options de relance.
	if progression or custom_seed:
		state.progression = progression
		state.custom_seed = custom_seed
		book.history.back().progression = progression
		book.history.back().custom_seed = custom_seed
	if special:
		state.special = true
		book.history.back().special = true
		book.history.back().relic_awards = {}
		book.history.back().relics = []
	if version >= 5:
		state.fragments = {}
		state.relics = []
	if unified:
		var entry: Dictionary = book.history.back()
		state.artifact_version = Rules.Artifacts.VERSION
		entry.artifact_version = state.artifact_version
		entry.artifact_offers = offered.map(func(item): return item.id)
		state.relics.append(entry.artifact_id)
		entry.relics = state.relics.duplicate()
	book.active.erase("combat")
	book.history.back().adventure = true
	if version >= 6: book.history.back().adventure_version = version
	sync_wallet()
	return true

# Les sauvegardes initiales de 2c.1 contiennent les textes des options et du journal.
const OLD_NOTES = {
	"Une cloche sonne sous terre. Chercher le beffroi.": "Une cloche sonne sous terre.",
	"La cloche se tait. Tu gardes la corde nouée. Chercher le beffroi.": "La cloche se tait. Tu gardes la corde nouée.",
	"Une ration pour la prochaine halte. Elle rendra 12 PV de plus.": "Tu gardes une ration de pain."
}

static func current_options(options: Array) -> Array:
	var result := options.duplicate(true)
	for option in result:
		if OLD_NOTES.has(option.get("note")):
			option.note = OLD_NOTES[option.note]
	return result

func resume() -> void:
	_trial = {}
	state = book.active.journey
	state.journal = state.journal.filter(func(line): return line != "Le sentier du beffroi est désormais hors d’atteinte.")
	state.journal = state.journal.map(func(line): return OLD_NOTES.get(line,line))
	for saved in state.visits.values():
		if saved.has("options"):
			saved.options = current_options(saved.options)
	var session: Dictionary = book.resume()
	run = session.run
	fight = session.combat
	if fight:
		fight.gold = state.gold

func sync_wallet() -> void:
	var entry: Dictionary = book.history.back()
	entry.gold = state.gold
	entry.bounty_gold = state.bounty
	entry.depth = state.path.size()-1
	if artifact_meter != null and Relics.TREASURE in state.relics and room.kind != "boss":
		artifact_meter.treasure(state.gold)

func exits() -> Array:
	return Map.exits(state.world,state.path.back(),state.facts)

func abandoned_by(id: String) -> bool:
	return state.quest == "open" and not Map.reaches_bell(state.world,id,state.facts)

# Même résolution au déplacement et à la validation d'une reprise.
# Les événements (y compris le Sonneur au beffroi) et les élites ne
# remplacent pas le dernier combat ordinaire du chemin choisi.
static func _encounter_on_path(s: Dictionary, index: int) -> String:
	var destination: Dictionary = s.world.rooms[s.path[index]]
	var previous := ""
	if destination.has("alternate"):
		for i in range(index-1,0,-1):
			var id: String = s.path[i]
			if s.world.rooms[id].kind != "combat": continue
			var key: String = s.visits[id].encounter
			if not Events.FACTS.has(key):
				previous = key
				break
	return Map.encounter(destination,s.facts,previous)

# Ignorer les actions tardives d’une incarnation déjà clôturée ou remplacée.
func _active() -> bool:
	return not book.test_mode and is_same(book.active.get("journey"), state)

func travel(id: String) -> bool:
	if not _active() or state.mode != "map" or id not in exits():
		return false
	var destination: Dictionary = state.world.rooms[id]
	if destination.has("scene") and not Map.allows_event(destination.scene,destination.depth,state.facts):
		return false
	if abandoned_by(id):
		state.quest = "abandoned"
	state.path.append(id)
	state.visits[id] = {}
	sync_wallet()
	if room.has("base"):
		if id == Map.END: Events.recognize(self)
		return begin_encounter(_encounter_on_path(state,state.path.size()-1))
	state.mode = "scene"
	if room.get("scene") in Events.SCENES:
		Events.open(self)
		return true
	if room.has("scene"):
		var event: Dictionary = Map.data.events[room.scene]
		visit.options = event.choices.duplicate(true)
		visit.version = event.version
		if event.choices.any(func(o): return o.has("test")):
			visit.roll = Map.local_seed(run.seed,"event",id)%6+1
	else:
		match room.kind:
			"rest":
				var amount := 38 if "pain" in state.facts else 26
				visit.options = [{"label":"Se reposer · +%d PV" % amount,"heal":amount,"remove":"pain","note":"Une nuit au calme."}]
			"merchant":
				visit.options = [{"label":"Continuer sans achat","note":"Le marchand replie son étal."}]
				if state.gold >= 6:
					visit.options.push_front({"label":"Acheter un baume · 6 PO pour 32 PV","price":6,"heal":32,"note":"Le baume apaise tes blessures."})
			"sanctuary":
				visit.options = [{"label":"Se recueillir · +15 PV","heal":15,"note":"La lumière revient."},
					{"label":"Prendre l’aumône · +10 PO","gold":10,"note":"Tu emportes dix pièces."}]
	return true

func begin_encounter(key: String) -> bool:
	visit.encounter = key
	visit.bounty_before = state.bounty
	visit.seed = Map.local_seed(run.seed,"combat",state.path.back())
	var departure := run.duplicate(true)
	departure.relics = state.get("relics", [])
	departure.encounter = key
	departure.encounter_version = 8 if state.world.version >= 8 else 7
	departure.formation = Map.E.group(key).positions
	if state.get("special",false):
		departure.hp = state.hp
		departure.gold = state.gold
		departure.room_kind = room.kind
	fight = C.new(departure,visit.seed,book.active.deck,{},artifact_meter)
	if state.get("special",false):
		state.hp = fight.hp
	else:
		fight.hp = state.hp
		fight.gold = state.gold
	fight.bounty_gold = state.bounty
	fight.metrics = book.history.back().metrics.duplicate()
	if Events.FACTS.has(key):
		fight.configure_event({"known_secret":book.profile.events.get("knocks",false),
			"reduced_theft":key == "faceless_brother" and visit.get("success",false),
			"extra_energy":key == "last_faithful" and visit.get("success",false)})
	book._fight = fight
	state.mode = "combat"
	return book.record(fight)

static func _dialogue_score(stats: Dictionary, dialogue: int, roll: int) -> int:
	return stats.charisma + dialogue + roll

func choose(index: int) -> bool:
	if not _active() or state.mode != "scene" or index < 0 or index >= visit.options.size():
		return false
	if room.get("scene") in Events.SCENES:
		return Events.choose(self,index)
	var choice: Dictionary = visit.options[index]
	if choice.get("price",0) > state.gold:
		return false
	if choice.has("curse"):
		if room.get("scene") != "stone" or choice.curse != "curse.drowned":
			return false
		# Le changement de mode, l’exemplaire et les 30 PO font partie du même enregistrement.
		C.Instance.create(book.active.deck, choice.curse)
	var note: String = choice.note
	if state.world.version >= 5 and room.get("scene") == "candles":
		note += " "+Events.CANDLES
	visit.choice = index
	if choice.has("fact"):
		state.facts.append(choice.fact)
	if choice.has("remove"):
		state.facts.erase(choice.remove)
	if room.get("scene") == "well" and choice.fact != "appel_ignore":
		state.quest = "open"
	if choice.has("test"):
		var score := _dialogue_score(run.hero.stats,run.dialogue_bonus,visit.roll)
		visit.success = score >= choice.test
		note += " Jet %d, total %d. " % [visit.roll,score]
		if visit.success:
			state.gold += 14
			note += "Il te confie 14 PO."
		else:
			note += "Il reste silencieux."
	state.hp = mini(state.max_hp,state.hp+choice.get("heal",0))
	state.gold += choice.get("gold",0)-choice.get("price",0)
	state.journal.append(note)
	state.mode = "map"
	sync_wallet()
	return true

func record() -> bool:
	if not _active() or state.mode != "combat" or fight == null:
		return false
	state.hp = fight.hp
	state.gold = fight.gold
	state.bounty = fight.bounty_gold
	if visit.encounter == "drowned_bell" and not state.get("custom_seed", false) and fight.heard_knocks():
		book.profile.events.knocks = true
	sync_wallet()
	if not book.record(fight):
		return false
	if fight.outcome == C.Outcome.ACTIVE:
		return true
	if fight.outcome == C.Outcome.DEFEAT:
		state.mode = "death"
		return true
	# Le moteur a retiré les copies et les Malédictions temporaires de combat.
	book.active.deck = fight.deck.duplicate(true)
	book.active.erase("combat")
	book._fight = null
	if state.world.version >= 5:
		Events.victory(self)
		Relics.grant(self)
	var enhanced: bool = state.get("special",false)
	if room.kind == "boss":
		if not enhanced:
			state.mode = "complete"
			return book._finish("world_test")
		state.hp = state.max_hp
	if state.path.back() == Map.BELL and state.quest == "open":
		state.quest = "resolved"
		visit.revelation = "Le registre du noyé porte le nom de la fillette, rayé aujourd’hui." if "appel_repondu" in state.facts else "La corde nouée révèle le nom brodé au poignet du Sonneur, « Agathe »."
		state.journal.append(visit.revelation)
	# La catégorie de salle est indépendante du groupe réutilisé par le laboratoire.
	var category: String = "ordinary" if room.kind in ["combat","event"] else room.kind
	var rewards := Rewards.new(fight.catalog,run.hero.id)
	var loot := rewards.generate(run.seed,state.world.world,state.path.back(),category,
		fight.stats().luck,fight.formation.initial,state.get("relics",[]),enhanced,state.get("content",{}),
		state.has("artifact_version"))
	# Un seul enregistrement atomique après victoire, avant tout choix de carte.
	visit.loot = loot
	loot.run_id = book.active.id
	loot.room = state.path.back()
	loot.bounty = state.bounty-visit.get("bounty_before",state.bounty)
	state.gold += loot.gold
	loot.paid = true
	sync_wallet()
	if enhanced and category == "boss":
		visit.offers = []
		state.mode = "reward"
	elif category == "ordinary" or (enhanced and category == "elite"):
		var entry: Dictionary = book.history.back()
		if not entry.has("fragment_rolls"): entry.fragment_rolls = {}
		entry.fragment_rolls[loot.room] = loot.get("source","")
		if enhanced and loot.fragment and not state.fragments.has(loot.room):
			Events.grant(self,loot.source)
		visit.offers = loot.slots.map(func(slot): return slot.id)
		state.mode = "reward"
	else:
		state.mode = "map"
		fight = null
	return true

func effective_stats() -> Dictionary:
	return Relics.with_treasure(run.hero.stats,state.get("relics",[]),state.gold)

# Un aperçu ne verse rien. L’Obole nouvellement acceptée s’applique dès ce refus.
func reward_gold(card_id: String, take: bool) -> int:
	if state.mode != "reward" or room.kind == "boss" or not state.get("special",false): return 0
	var owned: Array = state.relics.duplicate()
	if take and room.kind == "elite":
		owned.append(visit.loot.relic)
	return Relics.bonus_gold(card_id,owned)

func claim_elite(card_id: String, take: bool) -> bool:
	if state.mode != "reward" or not state.get("special",false) or room.kind != "elite": return false
	var relic: String = visit.loot.relic
	if take and relic.is_empty(): return false
	if take and not Special.valid_relic(visit.loot,state.relics,state.get("content",{}),state.has("artifact_version")):
		return false
	return _claim_card(card_id,take)

func reward(card: String) -> bool:
	if state.mode != "reward" or room.kind in ["elite","boss"]: return false
	return _claim_card(card,false)

func _claim_card(card: String, take: bool) -> bool:
	if not _active() or visit.has("reward") or (card != "" and card not in visit.offers): return false
	if not Unlocks.allows_card(card, state.get("content", {})): return false
	if state.get("special",false):
		visit.obol = reward_gold(card,take)
		if room.kind == "elite":
			visit.take_relic = take
			if take: Relics.acquire(self,visit.loot.relic)
		if visit.obol:
			state.gold += visit.obol
			if artifact_meter != null: artifact_meter.grant(Relics.OBOL,visit.obol)
			state.journal.append("Obole du quêteur · +%d PO." % visit.obol)
	visit.reward = card
	if card != "":
		C.Instance.create(book.active.deck,card)
	if not visit.has("loot"): state.gold += 5 # Offre historique encore en attente.
	sync_wallet()
	state.mode = "map"
	fight = null
	return true

# La copie projetée sert aussi de départ pour l’essai hors historique.
# Les statistiques du Trésor seront appliquées par Combat selon le solde.
func boss_preview(index: int) -> Dictionary:
	if state.mode != "reward" or not state.get("special",false) or room.kind != "boss": return {}
	var offers: Array = visit.loot.boss_offers
	if index < 0 or index >= offers.size(): return {}
	if not Special.valid_offers(offers,state.relics,state.get("content",{}),state.has("artifact_version")): return {}
	var offer: Dictionary = offers[index]
	var preview := run.duplicate(true)
	preview.deck = book.active.deck.duplicate(true)
	preview.relics = state.relics.duplicate()
	preview.gold = state.gold
	preview.room_kind = "combat"
	if offer.has("relic"):
		preview.relics.append(offer.relic)
		if state.has("artifact_version"): Rules.apply_artifacts(preview,preview.relics)
	else:
		preview.hero.stats[offer.stat] += offer.amount
		if offer.stat == "vitality": preview.max_hp += 2 * offer.amount
	preview.hp = preview.max_hp
	return preview

func trial_run() -> Dictionary:
	return _trial.duplicate(true)

func claim_boss(index: int) -> bool:
	if not _active(): return false
	var preview := boss_preview(index)
	if preview.is_empty(): return false
	var offer: Dictionary = visit.loot.boss_offers[index]
	visit.boss_index = index
	var entry: Dictionary = book.history.back()
	entry.boss_choice = offer.duplicate()
	if offer.has("relic"):
		Relics.acquire(self,offer.relic)
	else:
		state.journal.append("%s · +%d." % [Rules.STAT_LABELS[offer.stat], offer.amount])
	# L’incarnation d’origine et l’entrée de départ du profil restent intactes.
	_trial = preview
	run = preview.duplicate(true)
	state.max_hp = preview.max_hp
	state.hp = preview.hp
	state.mode = "complete"
	fight = null
	return book._finish("world_test")

static func valid(s: Variant, entry: Dictionary, active: Dictionary) -> bool:
	if not s is Dictionary or not s.get("world") is Dictionary or s.world.get("seed") != entry.seed:
		return false
	if not Map.supports(s.world):
		return false
	if s.world != Map.generate(entry.seed.to_int(),s.world.version) or not s.get("path") is Array or s.path.is_empty() or s.path[0] != Map.START:
		return false
	if not s.get("facts") is Array or not s.get("journal") is Array or not s.get("visits") is Dictionary:
		return false
	if s.get("mode") not in ["map","scene","reward","combat"] or s.get("quest") not in ["","open","abandoned","resolved"]:
		return false
	if not Map.E.positive(s.get("hp")) or not Map.E.positive(s.get("max_hp")) or s.hp > s.max_hp or s.get("gold") != entry.get("gold") or s.get("bounty") != entry.get("bounty_gold"):
		return false
	if not s.journal.all(func(line): return line is String) or not s.facts.all(func(key): return key is String):
		return false
	if s.path.size() == 1 and s.mode != "map":
		return false
	if (entry.has("depth") or entry.has("progression")) and entry.get("depth") != s.path.size() - 1:
		return false
	for flag in ["progression", "custom_seed"]:
		if entry.has(flag) != s.has(flag) or entry.get(flag) != s.get(flag):
			return false
		if s.has(flag) and not s[flag] is bool:
			return false
	if s.has("content") != entry.has("content") or s.get("content") != entry.get("content"): return false
	if s.has("content") and not s.content is Dictionary: return false
	var content: Dictionary = s.get("content", {})
	var catalog := Unlocks.apply_to(C.Catalog.revision(active.deck.catalog_version), content)
	for item in active.deck.instances:
		if not Unlocks.allows_card(item.card_id,content): return false
	if (s.mode == "combat") != active.has("combat") or s.visits.size() != s.path.size()-1:
		return false
	var enhanced: bool = s.get("special") == true
	if s.has("special") and (not s.special is bool or not s.special or s.world.version not in Map.SPECIAL_VERSIONS): return false
	if enhanced != entry.get("special",false): return false
	var unified := entry.has("artifact_version")
	if unified != s.has("artifact_version"): return false
	if unified and (s.artifact_version != Rules.Artifacts.VERSION or not Rules.Artifacts.valid_start(entry)): return false
	var awards := {}
	var rolls := {}
	var cursed := false
	var grants := {}
	# Reconstituer la collection dans l'ordre du chemin. Un gain ultérieur
	# ne modifie ni un jet de dialogue passé ni une offre déjà tranchée.
	var relics := [entry.artifact_id] if unified else []
	var purified := false
	var spent := false
	for i in range(1,s.path.size()):
		var id = s.path[i]
		if id not in Map.exits(s.world,s.path[i-1],s.facts) or not s.visits.get(id) is Dictionary:
			return false
		var r: Dictionary = s.world.rooms[id]
		var v: Dictionary = s.visits[id]
		var mode: String = s.mode if id == s.path.back() else "map"
		var special: bool = r.get("scene") in Events.SCENES
		if v.has("take_relic") and (not enhanced or r.kind != "elite" or mode != "map"): return false
		if v.has("obol") and (not enhanced or not v.has("loot") or not v.has("reward")): return false
		if v.has("boss_index"): return false
		if unified and v.has("loot") and Events.FACTS.has(v.get("encounter")) and not v.has("relic"):
			return false
		if v.has("relic"):
			if not r.has("base") and not special: return false
			if s.world.version < 5 or not v.has("loot") or not v.get("encounter") is String: return false
			var expected := Relics.for_encounter(v.encounter)
			if not v.relic is String or expected.is_empty() or expected != v.relic or expected in relics: return false
			relics.append(expected)
		if special:
			if not Events.valid_visit(r.scene,id,v,entry,mode,cursed,relics): return false
			if v.has("offering"): grants[id] = "last_faithful"
			if v.has("choice") and v.options[v.choice].action == "confess" and v.success:
				purified = true
			if not v.has("encounter"): continue
		if r.has("base") or special:
			if mode == "scene" or (not special and v.get("encounter") != _encounter_on_path(s,i)) or v.get("seed") != Map.local_seed(entry.seed.to_int(),"combat",id):
				return false
			if mode == "combat":
				if v.has("loot") or v.has("offers") or v.has("reward"): return false
				if v.has("bounty_before") and (not v.bounty_before is int or v.bounty_before < 0 or v.bounty_before > s.bounty): return false
				if not active.combat is Dictionary or active.combat.get("hp") != s.hp or not active.combat.get("formation") is Dictionary or active.combat.formation.get("encounter") != v.encounter:
					return false
				var formation: Dictionary = active.combat.formation
				if formation.get("encounter_version",7) != (8 if s.world.version >= 8 else 7): return false
				if s.world.version >= 3:
					if formation.get("initial") != Map.E.group(v.encounter).positions: return false
			elif v.has("loot"):
				if not Rewards.valid(v,entry,id,"combat" if special else r.kind,catalog,mode,s.world.world,relics): return false
				if enhanced:
					if v.loot.fragment: grants[id] = v.loot.source
					if r.kind == "boss":
						if s.hp != s.max_hp: return false
					else:
						rolls[id] = v.loot.get("source","")
						if mode == "map":
							if r.kind == "elite":
								if not v.get("take_relic") is bool: return false
								if v.take_relic:
									if v.loot.relic.is_empty(): return false
									awards[id] = v.loot.relic
									relics.append(v.loot.relic)
							if not v.get("obol") is int or v.obol != Relics.bonus_gold(v.reward,relics): return false
				elif Events.FACTS.has(v.encounter): grants[id] = v.encounter
				if v.has("flame_heal"):
					if spent or "last_faithful" not in grants.values() or not v.flame_heal is int or v.flame_heal not in range(1,16): return false
					spent = true
				if s.world.version >= 3 and (v.loot.version != Rewards.rules.version or v.loot.get("provisional",false)):
					return false
			# Depuis la v3, chaque victoire exige un reçu. Seules les anciennes offres peuvent encore payer à la prise.
			elif s.world.version >= 3 or r.kind == "boss" or v.get("offers") != Map.offers(entry.seed.to_int(),id,catalog.order) or (mode == "map") != v.has("reward"):
				return false
			elif v.has("reward") and v.reward != "" and v.reward not in v.offers:
				return false
		else:
			if mode not in ["map","scene"] or not v.get("options") is Array or (mode == "map") != v.has("choice"):
				return false
			if v.options.is_empty() or not v.options.all(func(o): return o is Dictionary and o.get("label") is String):
				return false
			if v.has("choice") and v.choice not in range(v.options.size()):
				return false
			if r.has("scene"):
				var event: Dictionary = Map.data.events[r.scene]
				# La stèle v1 garde ses deux choix d’origine, même si elle était encore ouverte.
				var old_stone: bool = r.scene == "stone" and v.get("version") == 1
				var choices: Array = event.choices.slice(0,2) if old_stone else event.choices
				if not old_stone and event.version != v.get("version"):
					return false
				if choices != current_options(v.options):
					return false
				if v.has("choice") and choices[v.choice].has("curse"):
					if cursed: return false
					cursed = true
				if event.choices.any(func(o): return o.has("test")):
					if v.get("roll") != Map.local_seed(entry.seed.to_int(),"event",id)%6+1: return false
					if unified:
						if mode == "map" and choices[v.choice].has("test"):
							var dialogue: int = Rules.Artifacts.bonuses(relics).get("dialogue",0)
							var score := _dialogue_score(entry.stats,dialogue,v.roll)
							if v.get("success") != (score >= choices[v.choice].test): return false
						elif v.has("success"): return false
	if enhanced and (entry.get("relic_awards") != awards or entry.get("fragment_rolls",{}) != rolls): return false
	if cursed != ("souvenir_noye" in s.facts): return false
	if not s.get("relics", []) is Array or not entry.get("relics", []) is Array: return false
	if relics != s.get("relics", []) or relics != entry.get("relics", []): return false
	if unified and s.max_hp != Rules.max_hp({"stats":entry.stats},Rules.Artifacts.bonuses(relics)): return false
	if s.world.version >= 6 and entry.get("adventure_version") != s.world.version: return false
	if s.world.version >= 5:
		if grants != s.get("fragments") or grants != entry.get("fragments",{}): return false
		if purified != ("purified" in s.facts) or spent != ("flame_spent" in s.facts): return false
		for model in Events.FACTS:
			if (Events.FACTS[model] in s.facts) != (model in grants.values()): return false
	var copies: Array = active.deck.instances.filter(func(item): return item.card_id == "curse.drowned" and not item.get("temporary",false))
	return copies.size() == int(cursed and not purified)
