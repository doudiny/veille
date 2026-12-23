extends RefCounted

const Rewards = preload("res://src/behavior_rewards.gd")

static func _action(kind: String, choice: Variant, reason: String, context: Dictionary, risk := false) -> Dictionary:
	return {"kind":kind, "choice":choice, "reason":reason, "context":context, "risk":risk}

# Une cible accessible et une seule projection par carte. Un débutant se
# concentre sur les PV. Les autres voient aussi l'armure et l'attaque annoncée.
static func _victim(f, profile: String, plans: Dictionary, priority := "") -> Dictionary:
	if not f.group:
		return {"id":f.living_targets().front(), "model":"watcher", "hp":f.enemy_hp,
			"block":f.enemy_block, "statuses":f.enemy_statuses}
	# L'ordre est fixé pour la rencontre, même lors du reciblage d'un sort.
	var wanted := priority
	if priority == "child":
		wanted = "candle_child" if _alive(f,"candle_child") else "candle_widow"
	elif priority == "one":
		wanted = "pit_hound" if f.formation.units[0].hp > 0 and f.formation.units[2].hp > 0 else "matron"
	if not wanted.is_empty():
		for unit in f.formation.units:
			if unit.hp > 0 and unit.model == wanted: return unit
	var selected := {}
	var value := 0
	for unit in f.formation.units:
		if unit.hp <= 0: continue
		var score: int = unit.hp
		if profile != "beginner": score += unit.block
		if profile == "experienced":
			var intent: Dictionary = plans.get(unit.id, {})
			score -= mini(6, intent.get("loss", 0))
			if intent.has("fatal") or intent.get("suicide", false): score += 12
		if selected.is_empty() or score < value:
			selected = unit
			value = score
	return selected

static func _alive(f, model: String) -> bool:
	return f.formation.units.any(func(u): return u.model == model and u.hp > 0)

static func _pick_card(f, ids: Array, source: String) -> int:
	var best: int = ids.back()
	var score := -100
	for id in ids:
		var model: Dictionary = f.model_for(id)
		var value: int = model.cost + (3 if model.type == "attack" else 0)
		if model.get("curse", false) or model.get("unplayable", false): value -= 12
		if source == "copy" and model.cost > f.energy: value -= 6
		if source == "discard": value = -value
		if value > score:
			best = id
			score = value
	return best

# Les choix déjà ouverts ont leurs propres listes de candidats légaux.
static func _pending(f, profile: String, context: Dictionary, priority: String) -> Dictionary:
	if not f.choice.is_empty():
		var rogue_kind: String = f.choice.kind
		var options: Array = f.choice.options
		var answer: int = options.back()
		context.source = rogue_kind
		var why := "Confirmer la dépense annoncée."
		match rogue_kind:
			"die":
				answer = f.choice.values.find(f.choice.values.max())
				why = "Choisir le meilleur des dés affichés."
			"corpses":
				if profile == "experienced":
					for count in options:
						if f.rogue_preview(count).block >= context.loss:
							answer = count
							break
				why = "Affecter les corps à la défense."
			"copy","heritage":
				answer = _pick_card(f, options, rogue_kind)
				why = "Privilégier une attaque pour la réduction."
		return _action("choice", answer, why, context, rogue_kind in ["debt","heritage"])
	var source: String = f.casting.choice.kind
	context.source = source
	match source:
		"target":
			var target := _victim(f, profile, {}, priority)
			return _action("target", target.id, "Rediriger le sort vers une cible vivante.", context)
		"duality":
			var delayed: Dictionary = f.duality_preview(1)
			var immediate: Dictionary = f.duality_preview(0)
			var target: Dictionary = _victim(f, profile, {}, priority)
			var wait: bool = profile != "beginner" and delayed.reason.is_empty() and context.loss < f.hp
			wait = wait and immediate.damage < target.hp + target.block
			if delayed.target == "all_enemies": wait = wait and f.living_targets().size() > 1
			return _action("choice", int(wait), "Différer le sort." if wait else "Frapper immédiatement.", context)
		"accelerate":
			var spell: Dictionary = f.casting.entries.front()
			for entry in f.casting.entries:
				if entry.remaining < spell.remaining: spell = entry
			return _action("choice", spell.instance_id, "Avancer le sort le plus proche.", context)
		"discard":
			return _action("choice", _pick_card(f, f.hand, source), "Défausser une option secondaire.", context)
		"oblivion":
			var others: Array = f.hand.duplicate()
			others.erase(f.casting.choice.card)
			return _action("choice", _pick_card(f, others, "discard"), "Défausser une autre carte pour épuiser la Malédiction.", context)
		"memory":
			return _action("choice", _pick_card(f, f.discard, source), "Reprendre une carte de la défausse.", context)
	return {}

# Estimation grossière et volontairement bornée à ce que montre l'aperçu.
# Le minimum garantit une élimination. Le supplément potentiel ne la garantit pas.
static func _damage(p: Dictionary, profile: String) -> int:
	var value: int = p.damage
	if profile == "beginner": return value
	if p.has("critical"):
		value += roundi((p.critical_damage - p.damage) * p.critical.chance / 100.0)
	if p.has("damage_max"):
		value += roundi((p.damage_max - p.damage) * p.get("chance_d20", 50) / 100.0)
	return value

static func _support(f, p: Dictionary, view: Dictionary) -> int:
	var score := 0
	var pending: int = f.casting.entries.size()
	if p.has("pact"):
		var tags := Rewards.deck_tags(f.deck, f.catalog.models)
		var fit := Rewards.pact_fit(p.pact.trigger, tags, f.gold)
		if p.pact.trigger == "cornered" and f.hp * 3 < f.max_hp(): fit = 1
		if fit > 0: score += 24 * maxi(1, p.cost) if f.turn <= 3 else 14
		elif fit == 0 and f.turn <= 2: score += 10
	if p.has("focus"):
		if pending > 0: score += 32
		elif f.energy > 0 and f.hand.size() <= 3: score += 5
	if p.has("energy") and (f.hand.size() > 1 or p.has("delay")): score += 20
	if p.has("draw") and not p.has("next_attack") and f.energy > p.cost: score += 5
	for effect in p.steps:
		match effect.op:
			"attack_boost": score += 22 if view.attack else 9
			"reaction":
				if view.pressure > 0:
					score += mini(view.pressure, p.block) * 2 if effect.mode == "reflect" else effect.amount * 2
			"apply_status":
				match effect.status_id:
					"weakness","resistance": score += mini(view.pressure, 12)
					"vulnerable": score += 11 if view.attack else 4
					"contract":
						if not view.marked: score += 11 if view.contract else 3
			"accelerate","accelerate_all","resolve_spell":
				if pending > 0: score += 25 if effect.op != "accelerate" else 12
			"distort": score += pending * 15
			"memory": score += 21
			"neutralize": score += 6
			"mercenary": score += 45
			"break_block": score += 3 * mini(effect.amount, view.armor)
			"corpses":
				if view.need_body: score += 21
			"free":
				if view.price > 0: score += view.price
			"debt":
				if view.price > f.gold and f.hp > view.pressure + 6: score += 10
			"loot": score += 6
			"copy":
				if view.attack and f.energy >= 2: score += 17
			"heritage":
				if view.attack and f.turn <= 3: score += 20
	return score

static func _score(f, p: Dictionary, view: Dictionary, profile: String) -> int:
	var damage := _damage(p, profile)
	if p.target == "all_enemies": damage *= view.count
	var protection: int = p.block
	if p.has("block_max") and profile != "beginner":
		protection += roundi((p.block_max - p.block) * p.get("chance_d20", 50) / 100.0)
	var defense_weight := 3 if view.push else 5
	var score: int = 3 * damage + defense_weight * mini(protection, view.pressure)
	score -= 4 * p.get("sacrifice", 0)
	if p.has("delay"): score -= 5 if profile == "beginner" else 2
	if profile != "beginner":
		score += _support(f, p, view)
		if view.prior and p.cost == f.energy and p.cost > 0:
			if not (view.allow_block and p.block > 0 and view.pressure > 0): score -= 19
		if p.block > 0 and view.pressure >= f.hp: score += 18
		if view.bell and p.damage == 0 and p.block <= 2: score -= 6
		if p.get("gold_cost", 0) > 0 and f.gold < 20 and not view.push: score -= 5
	else:
		if p.has("draw") or p.has("focus"): score += 5
		if p.has("energy"): score += 8
	if p.has("next_attack"):
		if f.energy == 0 or f.effects.next_attack >= 9: return 0
		if view.attack and view.prepare: return 80
		score = 5
	# Une défense optionnelle bénéficie d'un corps seulement après confirmation.
	if p.id == "rogue.c10" and f.rogue.corpses > 0 and p.block < view.pressure: score += 9
	if p.id == "rogue.c17" and f.energy == 0: score += 8
	if p.cost > 1: score = roundi(float(score) / p.cost)
	return score

# Seuls les minimums visibles de deux exemplaires jouables comptent. La
# seconde attaque est réévaluée après la première, jamais jouée à l'avance.
static func _plain_attack(p: Dictionary) -> bool:
	return p.attack and p.damage > 0 and not p.has("delay") and not p.has("duality") \
		and p.get("sacrifice",0) == 0 and not p.has("corpses") and not p.has("gold_price")

static func _finish(f, cards: Dictionary, first: int, remaining: int) -> bool:
	var a: Dictionary = cards[first]
	if not _plain_attack(a) or f.effects.next_attack or not f.effects.boosts.is_empty(): return false
	for id in cards:
		if id == first: continue
		var b: Dictionary = cards[id]
		if not _plain_attack(b) or b.damage >= remaining: continue
		var cost: int = b.cost
		# Une remise consommée par la première attaque ne profite plus à l'autre.
		if f.effects.effect in ["first_heavy_discount","first_attack_discount"] and a.discount > 0:
			cost = maxi(cost, f._base_cost(f.model_for(id),id))
		if a.cost + cost > f.energy: continue
		var damage: int = a.damage + b.damage
		for hit in b.steps: damage -= hit.get("relic_bonus",0)
		if b.get("bronze",false): damage -= f.Relics.BRONZE_DAMAGE
		if damage >= remaining: return true
	return false

static func select_action(f, profile: String, roll: int, options := {}) -> Dictionary:
	var context := {"turn":f.turn, "energy":f.energy, "hp":f.hp, "loss":0}
	if f.formation.phase:
		return _action("enemy", "", "Résoudre l’intention annoncée.", context)
	var plans: Dictionary = f.intentions(true) if f.group else {}
	if f.group:
		for shown in plans.values(): context.loss += shown.get("loss", 0)
	else:
		context.loss = f.incoming_damage()
	var modern := not options.is_empty()
	var priority: String = options.get("priority","")
	if not f.choice.is_empty() or not f.casting.choice.is_empty():
		return _pending(f, profile, context, priority)
	var victim := _victim(f, profile, plans, priority)
	var boss: bool = victim.model == "great_ringer"
	var intent: Dictionary = plans.get(victim.id, {})
	var pressure: int = context.loss
	var saved := 0
	if boss and intent.get("bell", false):
		var current: Dictionary = f.intentions()[victim.id]
		saved = current.loss - context.loss
		if profile != "beginner":
			pressure = current.loss + (2 if current.charges < 10 else 0)
		context.charges = current.charges
		context.saved = saved
	var push: bool = roll < (38 if profile == "beginner" else 22 if profile == "intermediate" else 8)
	push = push and pressure > 0 and f.hp > pressure
	var view := {"pressure":pressure, "count":f.living_targets().size(), "armor":victim.block,
		"bell":intent.get("bell", false), "prior":victim.model == "prior", "push":push,
		"allow_block":modern and profile == "intermediate",
		"attack":false, "defense":false, "contract":false, "marked":victim.statuses.has("contract"),
		"prepare":profile == "experienced" or (profile == "intermediate" and roll >= 18),
		"price":0, "need_body":false}
	var cards := {}
	var search := false
	for id in f.hand:
		var p: Dictionary = f.preview(id, victim.id)
		if p.has("gold_price"): view.price = maxi(view.price, p.gold_price)
		if p.has("corpses") and f.rogue.corpses == 0 and f.model_for(id).consumption != "optional":
			view.need_body = true
			if p.cost < f.energy: search = true
		if not p.reason.is_empty() or p.get("sacrifice", 0) >= f.hp: continue
		cards[id] = p
		if p.block > 0: view.defense = true
		if p.id == "rogue.c02": view.contract = true
		if p.attack and p.damage > 0 and not p.has("delay"): view.attack = true
	var threshold := 8 if profile == "experienced" else 10 if profile == "intermediate" else 14
	var silence := saved >= threshold and not (push and profile != "experienced")
	var bell: bool = modern and intent.get("bell",false)
	if bell and context.loss >= f.hp: silence = false
	var see_phase := profile == "experienced" or bell
	var see_interrupt: bool = profile == "experienced" or options.get("interrupt",false)
	var look_for_pair: bool = options.get("pair",false) and view.count == 1
	var pair_selected := false
	var best := -1
	var points := 0
	var reason := ""
	var risk := false
	for id in cards:
		var p: Dictionary = cards[id]
		var immediate: bool = p.attack and not p.has("delay") and (p.target != "random_enemy" or view.count == 1)
		var lethal: bool = immediate and p.damage >= victim.hp + victim.block
		var phase: bool = boss and immediate and victim.hp > 95 and p.damage >= victim.hp + victim.block - 95
		var interrupt: bool = victim.model == "executioner" and intent.get("intent") == "execute" and immediate
		if interrupt:
			interrupt = p.damage - victim.block + victim.ai.execution_damage >= f.Formation.MODELS[victim.model].interrupt
		var pair := look_for_pair and not lethal and _finish(f,cards,id,victim.hp + victim.block)
		if silence and not lethal and not pair and not (phase and see_phase): continue
		var score := _score(f, p, view, profile)
		var why := "Préparer les effets suivants."
		var gamble: bool = p.get("sacrifice", 0) > 0
		if lethal:
			score += 500
			why = "Éliminer la cible avec les dégâts minimaux annoncés."
		elif pair:
			score += 230
			why = "Tenter de conclure en deux attaques."
		elif (phase and see_phase) or (interrupt and see_interrupt):
			score += 140
			why = "Provoquer la transition de phase." if phase else "Interrompre l’exécution."
		elif immediate and push and p.get("critical_damage", 0) >= victim.hp + victim.block:
			score += 21
			gamble = true
			why = "Tenter un critique décisif."
		elif p.has("next_attack"):
			why = "Préparer une attaque disponible." if view.attack else "Piocher pour trouver une attaque."
		elif p.block > 0 and pressure > 0:
			why = "Réduire les pertes annoncées."
		elif p.attack:
			if push and view.defense:
				score += 8
				gamble = true
				why = "Privilégier les dégâts malgré une défense possible."
			else:
				why = "Entamer la cible ou préparer un impact différé."
		if score > points:
			points = score
			best = id
			pair_selected = pair
			reason = why
			risk = gamble
	if best < 0:
		if silence: return _action("pass", "", "Dissiper les charges avant le glas.", context)
		if profile != "beginner" and f.can_fouille() and (search or profile == "experienced"):
			return _action("search", "", "Préparer un corps avec l’énergie restante.", context)
		return _action("pass", "", "Conserver les ressources ou terminer le tour.", context)
	var chosen: Dictionary = cards[best]
	if pair_selected: context.pair = true
	context.card = best
	context.target = victim.id if chosen.target == "single_enemy" else ""
	context.score = points
	return _action("play", chosen.id, reason, context, risk)
