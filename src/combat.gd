extends RefCounted

const Statuses = preload("res://src/statuses.gd")
const Catalog = preload("res://src/card_catalog.gd")
const Instance = preload("res://src/card_instance.gd")
const Resolver = preload("res://src/card_resolver.gd")
const Data = preload("res://data/duel.gd")
const Passives = preload("res://src/passives.gd")
const Effects = preload("res://src/combat_effects.gd")
enum Outcome { ACTIVE, VICTORY, DEFEAT }

var catalog: Dictionary
var deck: Dictionary
var _start: Dictionary
var _seed: int
var _rng := RandomNumberGenerator.new()
# Domaine stable indépendant du mélange, même pour les graines 64 bits.
const CRIT_SALT = 0x435249545F563031
var _crit_rng := RandomNumberGenerator.new()
var exhausted: Array[int] = []
var resolved_hits := []
var draw_pile: Array[int] = []
var hand: Array[int] = []
var discard: Array[int] = []
var hp: int
const Formation = preload("res://src/formation.gd")
var formation := Formation.new()
var focus := {"hp":0, "block":0, "statuses":{}}
var group: bool:
	get: return not formation.initial.is_empty()

# Les accès historiques désignent le porteur en cours de résolution.
var enemy_hp: int:
	get: return focus.hp
	set(value): focus.hp = value
var block: int
var enemy_block: int:
	get: return focus.block
	set(value): focus.block = value
var player_statuses := {}
var enemy_statuses: Dictionary:
	get: return focus.statuses
	set(value): focus.statuses = value
var last_damage := {}
# Impact de l'attaque seule, même si le poison produit ensuite un autre impact.
var last_enemy_hit := {}
var energy: int
var gold := 0
var bounty_gold := 0
var energy_credit := 0
var turn: int
var outcome: Outcome
var metrics: Dictionary
var passive_id: String
var effects: Effects
var casting := preload("res://src/incantations.gd").new()
var modifiers := preload("res://src/stat_modifiers.gd").new()

func stats() -> Dictionary:
	return modifiers.effective(_start.hero.stats)

func max_hp() -> int:
	return modifiers.max_hp(_start.max_hp)

func exchange(a: String, b: String, owner: String) -> bool:
	return outcome == Outcome.ACTIVE and modifiers.exchange(_start.hero.stats, a, b, owner)

func steal(stat: String, amount: int, owner: String, ability: String) -> int:
	if outcome != Outcome.ACTIVE:
		return 0
	var taken := modifiers.steal(_start.hero.stats, stat, amount, owner, ability)
	if taken > 0 and stat == "vitality":
		hp = mini(hp, max_hp())
	return taken

func finish_effects() -> void:
	formation.phase = false
	formation.pending.clear()
	energy_credit = 0
	effects.next_attack = 0
	effects.pacts.clear()
	modifiers.finish()

func sacrifice(amount: int) -> void:
	if outcome == Outcome.ACTIVE and amount > 0:
		_hit(Statuses.PLAYER, amount, Statuses.SACRIFICE, Statuses.PLAYER)

func _init(departure: Dictionary, combat_seed: int, saved_deck := {}, scenario := {}) -> void:
	catalog = scenario
	if catalog.is_empty():
		catalog = Catalog.starting(departure.hero.id) if saved_deck.is_empty() else Catalog.revision(saved_deck.catalog_version)
	if saved_deck.is_empty():
		var race_id: String = departure.hero.get("race_id", "")
		# Profils sans peuple et peuples verrouillés des essais historiques.
		if not catalog.race_cards.is_empty() and not catalog.race_cards.has(race_id):
			catalog = Catalog.revision(1)
		deck = Instance.initial(catalog, race_id)
	else:
		deck = saved_deck.duplicate(true)
	_start = departure.duplicate(true)
	modifiers.restore(departure.get("run_modifiers", catalog.get("run_modifiers", {})))
	if departure.has("passive_id"):
		passive_id = departure.passive_id
	else:
		passive_id = Passives.for_hero(departure.hero).get("id", "")
	formation.encounter = departure.get("encounter","")
	formation.initial = departure.get("formation", []).duplicate()
	_seed = combat_seed
	restart()

func restart() -> void:
	casting.restore({})
	effects = Effects.new(Passives.catalog().get(passive_id, {}))
	gold = effects.starting_gold()
	bounty_gold = 0
	energy_credit = 0
	metrics = {"damage_dealt": 0, "damage_taken": 0, "largest_hit": 0,
		"kills": 0, "cards_played": 0, "blocked": 0}
	_rng.seed = _seed
	_crit_rng.seed = _seed ^ CRIT_SALT
	exhausted.clear()
	resolved_hits.clear()
	modifiers.finish()
	hp = max_hp()
	focus = {"hp":Data.WATCHER.max_hp,"block":0,"statuses":{}}
	if group:
		formation.reset(formation.initial,_seed)
		focus = formation.units.front()
	turn = 0
	block = 0
	enemy_block = 0
	player_statuses.clear()
	enemy_statuses.clear()
	last_damage.clear()
	last_enemy_hit = {}
	outcome = Outcome.ACTIVE
	hand.clear()
	discard.clear()
	draw_pile.assign(deck.instances.map(func(item): return item.instance_id))
	_shuffle()
	_begin_turn()

func _shuffle() -> void:
	# Array.shuffle() utiliserait le générateur global.
	for i in range(draw_pile.size() - 1, 0, -1):
		var j := _rng.randi_range(0, i)
		var tmp := draw_pile[i]
		draw_pile[i] = draw_pile[j]
		draw_pile[j] = tmp

func _begin_turn(remaining_block := 0, unhurt := false) -> void:
	turn += 1
	for pact in effects.pacts:
		if pact.trigger == "stat_per_turn":
			modifiers.grow(pact.instance_id, pact.amount)
	var bonus := effects.on_turn_start(remaining_block, unhurt)
	block = bonus.block
	energy = 3 + energy_credit
	energy_credit = 0
	effects.discounted = null
	var count: int = _start.first_hand + effects.opening_draw() if turn == 1 else 5
	casting.draw_due = count + bonus.draw
	casting.tick()
	_resolve_ready()

func _finish_draw() -> void:
	_draw(casting.draw_due)
	casting.draw_due = 0
	if effects.effect == "random_turn_discount":
		var eligible := hand.filter(func(id): return model_for(id).cost > 0)
		if not eligible.is_empty():
			# Un seul tirage par tour, indépendant des mélanges et des critiques.
			var rng := RandomNumberGenerator.new()
			rng.seed = _seed ^ 0x4D414745 ^ (turn << 32)
			effects.discounted = eligible[rng.randi_range(0, eligible.size() - 1)]

func _draw(count: int) -> void:
	for i in count:
		if draw_pile.is_empty():
			if discard.is_empty():
				break
			draw_pile.assign(discard)
			discard.clear()
			_shuffle()
		hand.append(draw_pile.pop_back())

func intention() -> int:
	var cycle: Array = Data.WATCHER.attacks
	var base: int = cycle[(turn - 1) % cycle.size()]
	if catalog.has("theft_attack"):
		var rule: Dictionary = catalog.theft_attack
		base = rule.base + modifiers.held(rule.owner, rule.ability, rule.stat)
	return Statuses.damage(base, Statuses.ATTACK, enemy_statuses, player_statuses)

func enemy_survives_start() -> bool:
	return Statuses.tick(enemy_statuses).get("amount", 0) < enemy_hp + enemy_block

func incoming_damage() -> int:
	if not enemy_survives_start():
		return 0
	var poison: int = Statuses.tick(player_statuses).get("amount", 0)
	return maxi(0, intention() + poison - block - modifiers.temporary_hp())

func model_for(card: int) -> Dictionary:
	return catalog.models[Instance.find(deck, card).card_id]

func _plan(card: int, resolving := false, target := "") -> Dictionary:
	return plan_instance(model_for(card),card,resolving,target)

# Même calcul pour une carte en main et pour les exemplaires consultés dans les piles.
func plan_instance(model: Dictionary, card: int, resolving := false, target := "") -> Dictionary:
	var states := enemy_statuses
	if group:
		var unit := formation.find(target)
		states = unit.statuses if not unit.is_empty() and unit.hp > 0 else {}
	return Resolver.plan(model, stats(), block, effects, player_statuses, states,
		not casting.entries.is_empty(), card, resolving,
		group and formation.units.any(func(u): return u.hp > 0 and u.statuses.has("weakness")))

func spell_preview(card: int, candidate := "") -> Dictionary:
	var spell := casting.find(card)
	return {} if spell.is_empty() else _plan(card, true, candidate if not candidate.is_empty() else spell.target)

func preview(card: int, target := "") -> Dictionary:
	if not hand.has(card):
		return {}
	if group and target.is_empty() and living_targets().size() == 1:
		target = living_targets()[0]
	var result := _plan(card,false,target)
	if formation.phase:
		result.reason = "Phase ennemie"
	elif outcome != Outcome.ACTIVE:
		result.reason = "Combat terminé"
	elif not casting.choice.is_empty():
		result.reason = "Choix en attente"
	elif result.has("delay") and casting.full():
		result.reason = "File complète"
	elif result.reason.is_empty() and energy < result.cost:
		result.reason = "Énergie insuffisante"
	return result

func _roll(chance: int) -> bool:
	return chance == 100 or (chance > 0 and _crit_rng.randi_range(1, 100) <= chance)

func play(card: int, target := "") -> bool:
	if not hand.has(card) or formation.phase or outcome != Outcome.ACTIVE:
		return false
	var model := model_for(card)
	if group and model.target == "single_enemy":
		var alive := living_targets()
		if target.is_empty() and alive.size() == 1:
			target = alive.front()
		if target not in alive:
			return false
	elif not target.is_empty() and (model.target != "single_enemy" or target != Data.WATCHER.id):
		return false
	var effect := preview(card,target)
	if effect.is_empty() or not effect.reason.is_empty():
		return false
	if effect.has("focus") and not casting.entries.is_empty():
		casting.choice = {"kind":"accelerate", "card":card}
		return true
	_commit(card, effect, target)
	return true

func _commit(card: int, effect: Dictionary, target := "") -> void:
	var model := model_for(card)
	var projections := {}
	if group and model.target in ["all_enemies","random_enemy"]:
		for id in living_targets():
			projections[id] = _plan(card,false,id)
	modifiers.consume(model)
	energy -= effect.cost
	hand.erase(card)
	resolved_hits.clear()
	metrics.cards_played += 1
	effects.on_card_played(effect.attack, model.cost, card)
	if group and effect.attack:
		formation.remember("attack")
	if effect.has("delay"):
		var destination: String = target if group else Data.WATCHER.id
		casting.launch(card, effect.delay, destination if model.target == "single_enemy" else Statuses.PLAYER)
		block += effect.on_play_block
		return
	if effect.has("focus"):
		if casting.entries.is_empty():
			# L'exemplaire joué n'est pas encore recyclable pendant sa propre pioche.
			_draw(1)
			if not hand.is_empty():
				casting.choice = {"kind":"discard", "card":card}
		discard.append(card)
		return
	var exhaust: bool = "exhaust" in effect.keywords or effect.has("pact")
	# Les pioches avant défausse ne peuvent pas recycler la carte jouée.
	var deferred: bool = effect.has("next_attack") or effect.get("before_discard",false)
	if not exhaust and not deferred:
		discard.append(card)
	if effect.has("pact"):
		effects.pacts.append(Effects.pact_source(model_for(card), card))
		if effect.pact.has("stat"):
			modifiers.pact(model_for(card), card)
	_apply_steps(card, effect, target, projections)
	if exhaust:
		exhausted.append(card)
	elif deferred:
		discard.append(card)

func _apply_steps(card: int, effect: Dictionary, target_id := "", projections := {}) -> void:
	if group and target_id in living_targets():
		focus = formation.find(target_id)
	for index in effect.steps.size():
		if outcome != Outcome.ACTIVE:
			break
		var step: Dictionary = effect.steps[index]
		match step.op:
			"sacrifice": sacrifice(step.amount)
			"energy": energy += step.amount
			"reaction":
				var reaction := {"card":card,"mode":step.mode,"amount":step.amount}
				if step.mode != "blocked_draw" or reaction not in effects.reactions:
					effects.reactions.append(reaction)
			"attack_boost": effects.boosts.append({"card":card,"amount":step.amount,"charges":step.charges})
			"draw":
				if not step.on_critical or resolved_hits.back().critical:
					_draw(step.amount)
			"next_attack":
				effects.next_attack += step.amount
			"gain_block":
				block += step.amount
			"apply_status":
				if group and step.target == "all_enemies":
					for unit in formation.units:
						if unit.hp > 0: Statuses.apply(unit.statuses,step.status_id,step.amount,Statuses.PLAYER)
					continue
				if step.target != "self" and enemy_hp == 0: continue
				var states := player_statuses if step.target == "self" else enemy_statuses
				Statuses.apply(states, step.status_id, step.amount, Statuses.PLAYER)
			"damage":
				if not projections.is_empty():
					_wave(card,index,projections)
				else:
					if enemy_hp > 0:
						_impact(card,step,effect,target_id)
					if enemy_hp == 0 and not effect.get("before_discard",false): break

func _impact(card: int, step: Dictionary, effect: Dictionary, target_id: String, wave := false) -> void:
	var critical: bool = step.has("critical_damage") and _roll(effect.critical.chance)
	var value: int = step.critical_damage if critical else step.amount
	_hit(Statuses.ENEMY,value,Statuses.CARD,Statuses.PLAYER,card,false,wave)
	if enemy_hp == 0: energy += step.get("kill_energy",0)
	if not target_id.is_empty():
		last_damage.target_id = target_id
	last_damage.critical = critical
	resolved_hits.append(last_damage)
	if critical:
		block += effects.total("critical_hit")

# Un plan par cible avant paiement. Le premier coup de chaque plan porte Feinte.
func _wave(card: int, index: int, projections: Dictionary) -> void:
	var targets := living_targets()
	if model_for(card).target == "random_enemy":
		targets = [targets[formation.random.randi_range(0,targets.size()-1)]]
	for id in targets:
		focus = formation.find(id)
		var plan: Dictionary = projections[id]
		_impact(card,plan.steps[index],plan,id,true)
	_close_wave()

func _close_wave() -> void:
	if formation.has_natural():
		return
	for unit in formation.units:
		if unit.hp > 0:
			unit.hp = 0
			unit.statuses.clear()
			modifiers.release(unit.id)
	outcome = Outcome.VICTORY
	finish_effects()

func cancel_choice() -> bool:
	if casting.choice.get("kind") != "accelerate":
		return false
	casting.choice.clear()
	return true

func choose_card(id: int) -> bool:
	if outcome != Outcome.ACTIVE:
		return false
	match casting.choice.get("kind"):
		"discard":
			if id not in hand:
				return false
			hand.erase(id)
			discard.append(id)
			if effects.discounted == id:
				effects.discounted = null
			casting.choice.clear()
			return true
		"accelerate":
			var spell := casting.find(id)
			if spell.is_empty():
				return false
			var card: int = casting.choice.card
			var effect := _plan(card)
			if card not in hand or effect.cost > energy:
				return false
			casting.choice.clear()
			_commit(card, effect)
			spell.remaining -= 1
			_resolve_ready()
			return true
	return false

func living_targets() -> Array:
	if group:
		return formation.living()
	return [Data.WATCHER.id] if enemy_hp > 0 else []

func choose_target(target: String) -> bool:
	if outcome != Outcome.ACTIVE or casting.choice.get("kind") != "target" or target not in living_targets():
		return false
	var spell := casting.ready()
	spell.target = target
	casting.choice.clear()
	_resolve_ready()
	return true

func _resolve_ready() -> void:
	while outcome == Outcome.ACTIVE:
		var spell := casting.ready()
		if spell.is_empty():
			if casting.draw_due > 0:
				_finish_draw()
			return
		var living := living_targets()
		if living.is_empty():
			outcome = Outcome.VICTORY
			finish_effects()
			return
		var card: int = spell.instance_id
		var model := model_for(card)
		if model.target == "single_enemy" and not casting.check_target(spell, living):
			return
		casting.entries.erase(spell)
		_apply_steps(card, _plan(card, true, spell.target), spell.target)
		if "exhaust" in model.get("keywords", []):
			exhausted.append(card)
		else:
			discard.append(card)

# Le montant inclut déjà les multiplicateurs. Les compteurs mesurent les PV perdus.
func _hit(target: String, amount: int, kind: String, source: String, card := -1, enemy_phase := false, wave := false) -> void:
	if outcome != Outcome.ACTIVE:
		return
	var self_hit := target == Statuses.PLAYER
	var absorbed := mini(amount, block if self_hit else enemy_block)
	var reserve := 0
	if self_hit:
		if kind == Statuses.SACRIFICE:
			absorbed = 0
		else:
			reserve = modifiers.absorb(amount - absorbed)
	var loss := mini(amount - absorbed - reserve, hp if self_hit else enemy_hp)
	last_damage = {"kind": kind, "source": source, "target": target, "instance_id": card,
		"amount": amount, "absorbed": absorbed, "hp_lost": loss}
	if self_hit:
		if reserve > 0:
			last_damage.temporary = reserve
		if kind == Statuses.SACRIFICE: effects.sacrificed += loss
		hp -= loss
		metrics.blocked += absorbed
		metrics.damage_taken += loss
		if hp == 0:
			outcome = Outcome.DEFEAT
		else:
			# Le duel historique conserve le blocage affiché sur le coup fatal.
			block -= absorbed
	else:
		enemy_block -= absorbed
		enemy_hp -= loss
		if group and loss > 0:
			formation.damaged(focus)
		metrics.damage_dealt += loss
		metrics.largest_hit = maxi(metrics.largest_hit, loss)
		if enemy_hp == 0 and loss > 0:
			metrics.kills += 1
			settle_contract(enemy_statuses, is_summoned(), enemy_phase)
			if group:
				modifiers.release(focus.id)
				formation.pending.erase(focus.id)
				if not wave:
					_close_wave()
				return
			if living_targets().is_empty():
				outcome = Outcome.VICTORY
	if outcome != Outcome.ACTIVE:
		finish_effects()

func is_summoned() -> bool:
	return not focus.summoned_by.is_empty() if group else Data.WATCHER.get("summoned", false)

# Retirer la marque de cette instance avant le paiement rend le règlement unique.
func settle_contract(states: Dictionary, summoned: bool, enemy_phase: bool) -> void:
	if outcome != Outcome.ACTIVE or not states.has("contract"):
		return
	states.erase("contract")
	if summoned:
		return
	var prize := effects.contract_gold()
	gold += prize
	bounty_gold += prize
	if enemy_phase:
		energy_credit += 1
	else:
		energy += 1

func _start_phase(target: String, states: Dictionary) -> bool:
	var tick := Statuses.tick(states)
	if not tick.is_empty():
		_hit(target, tick.amount, Statuses.POISON, tick.source, -1, target == Statuses.ENEMY)
		Statuses.expire(states, "after_tick")
		if outcome != Outcome.ACTIVE:
			return false
	Statuses.expire(states, "after_poison")
	return true

func _respond(total: int, absorbed: int, loss: int) -> void:
	if outcome != Outcome.ACTIVE or effects.reactions.is_empty(): return
	for hit in effects.respond(total,absorbed,loss,enemy_statuses):
		if outcome != Outcome.ACTIVE or enemy_hp <= 0: break
		_hit(Statuses.ENEMY,hit.amount,Statuses.RETALIATION,Statuses.PLAYER,hit.card,true)
		last_damage.critical = false
		if group: last_damage.target_id = focus.id
		resolved_hits.append(last_damage)

func end_turn() -> bool:
	if formation.phase or outcome != Outcome.ACTIVE or not casting.choice.is_empty():
		return false
	resolved_hits.clear()
	last_enemy_hit = {}
	effects.next_attack = 0
	discard.append_array(hand)
	hand.clear()
	Statuses.expire(player_statuses, "action_end")
	if group:
		formation.pending = living_targets()
		formation.phase = true
		formation.start_hp = hp
		return true
	if not _start_phase(Statuses.ENEMY, enemy_statuses):
		return true
	enemy_block = 0
	var previous_hp := hp
	_hit(Statuses.PLAYER, intention(), Statuses.ATTACK, Statuses.ENEMY)
	last_enemy_hit = last_damage.duplicate()
	_respond(last_enemy_hit.amount,last_enemy_hit.absorbed,last_enemy_hit.hp_lost)
	if outcome != Outcome.ACTIVE:
		return true
	Statuses.expire(enemy_statuses, "action_end")
	Statuses.expire(enemy_statuses, "enemy_end")
	if _start_phase(Statuses.PLAYER, player_statuses):
		modifiers.next_turn()
		_begin_turn(block, hp == previous_hp)
	return true

# Une action atomique par appel. L'interface sauvegarde avant l'acteur suivant.
func advance_enemy() -> bool:
	if not formation.phase or outcome != Outcome.ACTIVE:
		return false
	last_enemy_hit = {}
	resolved_hits.clear()
	if formation.pending.is_empty():
		formation.phase = false
		for unit in formation.units:
			if unit.hp > 0:
				Statuses.expire(unit.statuses,"enemy_end")
		if _start_phase(Statuses.PLAYER,player_statuses):
			modifiers.next_turn()
			formation.announce()
			_begin_turn(block,hp == formation.start_hp)
		return true
	var id: String = formation.pending.pop_front()
	var unit := formation.find(id)
	if unit.is_empty() or unit.hp == 0:
		return true
	focus = unit
	if not _start_phase(Statuses.ENEMY,enemy_statuses) or enemy_hp == 0:
		return true
	enemy_block = 0
	var plan := formation.resolve(focus,player_statuses,formation.units)
	focus.action += 1
	if plan.has("block"):
		enemy_block += plan.block
	if plan.has("status"):
		Statuses.apply(player_statuses,plan.status,plan.duration,Statuses.ENEMY)
	if plan.has("damage"):
		var previous := hp
		var armor := block
		for i in plan.hits:
			_hit(Statuses.PLAYER,plan.damage,Statuses.ATTACK,Statuses.ENEMY)
			if outcome != Outcome.ACTIVE:
				break
		last_enemy_hit = last_damage.duplicate()
		last_enemy_hit.hp_lost = previous - hp
		last_enemy_hit.actor = id
		_respond(plan.hits * plan.damage,armor-block,previous-hp)
	if outcome == Outcome.ACTIVE:
		Statuses.expire(enemy_statuses,"action_end")
	return true

func snapshot() -> Dictionary:
	# Les états 64 bits ne passent pas par les flottants de JSON.
	var state := {"turn": turn, "hp": hp, "enemy_hp": enemy_hp, "energy": energy,
		"block": block, "hand": hand.duplicate(), "draw_pile": draw_pile.duplicate(),
		"discard": discard.duplicate(), "rng_state": str(_rng.state)}
	if catalog.has("general") and (effects.attacks or effects.sacrificed or effects.extra_draw or not effects.boosts.is_empty() or not effects.reactions.is_empty()):
		state.turn_effects = effects.turn_state()
	if deck.deck_id == Catalog.ROGUE_DECK:
		state.gold = gold
		state.bounty_gold = bounty_gold
		state.energy_credit = energy_credit
		state.next_attack = effects.next_attack
	if group:
		state.formation = formation.snapshot()
		state.erase("enemy_hp")
	casting.save_into(state)
	var active_modifiers := modifiers.snapshot()
	if not active_modifiers.is_empty():
		state.modifiers = active_modifiers
	if catalog.uses_crit:
		state.crit_rng_state = str(_crit_rng.state)
	if not exhausted.is_empty():
		state.exhausted = exhausted.duplicate()
	if not effects.pacts.is_empty():
		state.pacts = effects.pacts.duplicate(true)
	if not player_statuses.is_empty():
		state.player_statuses = player_statuses.duplicate(true)
	if not group and not enemy_statuses.is_empty():
		state.enemy_statuses = enemy_statuses.duplicate(true)
	if not group and enemy_block > 0:
		state.enemy_block = enemy_block
	if not passive_id.is_empty():
		state.passive_state = effects.snapshot()
	return state

func restore(state: Dictionary, counters: Dictionary) -> void:
	gold = state.get("gold", 0)
	bounty_gold = state.get("bounty_gold", 0)
	energy_credit = state.get("energy_credit", 0)
	effects.next_attack = state.get("next_attack", 0)
	effects.restore_turn(state.get("turn_effects",{}))
	casting.restore(state)
	modifiers.restore(state.get("modifiers", {}))
	exhausted.assign(state.get("exhausted", []))
	effects.pacts = state.get("pacts", []).duplicate(true)
	resolved_hits.clear()
	_crit_rng.seed = _seed ^ CRIT_SALT
	if state.has("crit_rng_state"):
		_crit_rng.state = state.crit_rng_state.to_int()
	player_statuses = state.get("player_statuses", {}).duplicate(true)
	if state.has("formation"):
		formation.restore(state.formation)
		focus = formation.find(formation.living().front())
	else:
		enemy_statuses = state.get("enemy_statuses", {}).duplicate(true)
		enemy_block = state.get("enemy_block", 0)
		enemy_hp = state.enemy_hp
	last_damage.clear()
	last_enemy_hit = {}
	turn = state.turn
	hp = state.hp
	energy = state.energy
	block = state.block
	hand.assign(state.hand)
	draw_pile.assign(state.draw_pile)
	discard.assign(state.discard)
	_rng.state = state.rng_state.to_int()
	metrics = counters.duplicate()
	effects.restore(state.get("passive_state", {}))
