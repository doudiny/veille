extends RefCounted

const Statuses = preload("res://src/statuses.gd")
const Relics = preload("res://src/event_relics.gd")
const Catalog = preload("res://src/card_catalog.gd")
const Instance = preload("res://src/card_instance.gd")
const Resolver = preload("res://src/card_resolver.gd")
const Data = preload("res://data/duel.gd")
const Passives = preload("res://src/passives.gd")
const Effects = preload("res://src/combat_effects.gd")
const Rogue = preload("res://src/rogue_state.gd")
const RogueActions = preload("res://src/rogue_actions.gd")
const RogueEffects = preload("res://src/rogue_effects.gd")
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
# Impacts élémentaires pour le geste en cours. Ni sauvegardés ni rejoués.
var visual_hits := []
var card_motion := preload("res://src/card_motion_log.gd").new()
const DiceLog = preload("res://src/dice_log.gd")
var dice_log := DiceLog.new()
const RelicState = preload("res://src/combat_relics.gd")
var relic_state := RelicState.new()
var relics := []
var bronze_attacks := 0
var oath_spent := false
var draw_pile: Array[int] = []
var hand: Array[int] = []
var discard: Array[int] = []
var hp: int
const Formation = preload("res://src/formation.gd")
const Register = preload("res://src/boss_register.gd")
var formation := Formation.new()
var _event_options := {}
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
var rogue := Rogue.fresh()
var choice := {}
var gold: int = 0:
	set(value):
		gold = value
		# Inclut les variations intermédiaires d'un même geste du Pilleur.
		if relic_state.meter != null and Relics.TREASURE in relics and outcome == Outcome.ACTIVE:
			relic_state.meter.treasure(value)
var bounty_gold := 0
var energy_credit := 0
var turn: int
var outcome: Outcome
var metrics: Dictionary
var passive_id: String
var effects: Effects
var mage := preload("res://src/mage_state.gd").new()
var casting := preload("res://src/incantations.gd").new()
var modifiers := preload("res://src/stat_modifiers.gd").new()

func base_stats(life := -1, maximum := -1, consuming := false) -> Dictionary:
	# Une consommation est payée avant les dégâts. Projeter aussi un éventuel
	# franchissement de palier du Trésor, sans toucher au solde ni aux usages.
	var balance := gold + (relic_state.corpse_gold(relics) if consuming else 0)
	var base: Dictionary = Relics.with_treasure(_start.hero.stats, relics, balance)
	if deck.deck_id == Catalog.ROGUE_DECK:
		if outcome == Outcome.ACTIVE: base.dexterity += relic_state.needle_dex
		if consuming: base.dexterity += relic_state.corpse_dex(relics)
		return RogueEffects.adjusted_stats(self, base, life, maximum, balance)
	return base

func stats() -> Dictionary:
	return modifiers.effective(base_stats())

func show_fouille() -> bool:
	return RogueActions.show_fouille(self)

func dig_cost() -> int:
	return 0 if RelicState.SHOVEL in relics else 1

func can_fouille() -> bool:
	return RogueActions.ready(self) and choice.is_empty() and not rogue.searched and rogue.corpses == 0 and energy >= dig_cost() and show_fouille()

func fouille() -> bool:
	if not can_fouille(): return false
	var cost := dig_cost()
	if cost == 0: relic_state.mark(RelicState.SHOVEL)
	energy -= cost
	if relic_state.meter != null:
		if cost == 0: relic_state.meter.grant(RelicState.SHOVEL, 1)
		relic_state.meter.paid(energy)
	rogue.searched = true
	rogue.corpses += 1
	resolved_hits.clear()
	visual_hits.clear()
	return true

func rogue_preview(id: int) -> Dictionary:
	return RogueActions.preview(self, id)

# Une paire déjà engagée se consulte à l'identique, même après reprise.
# L'index, et non la valeur, distingue deux faces éventuellement égales.
func pending_dice() -> Dictionary:
	if choice.get("kind") != "die": return {}
	var rolls := []
	for index in choice.options:
		var plan := rogue_preview(index)
		if plan.is_empty(): return {}
		rolls.append(DiceLog.roll(choice.dice[index],choice.values[index],choice.luck,plan))
	return {"card":choice.card, "target":choice.target, "rolls":rolls}

func choose_rogue(id: int) -> bool:
	return RogueActions.choose(self, id)

func _bodies_released(actor: String, count: int) -> void:
	if deck.deck_id != Catalog.ROGUE_DECK: return
	var unit := formation.find(actor)
	if not unit.is_empty() and unit.summoned_by.is_empty():
		rogue.corpses += count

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
	if formation.encounter == Formation.Finals.ABBOT:
		Register.release(formation.units.front().ai,discard)
		if casting.choice.get("kind") == "oblivion": casting.choice.clear()
	if formation.encounter == "name_devourer" and formation.models.name_devourer.get("active_only",false):
		var ai: Dictionary = formation.units.front().ai
		ai.held = 0
		ai.theft_loss = 0
	if outcome == Outcome.VICTORY: RogueEffects.reimburse(self, true)
	rogue = Rogue.fresh()
	choice.clear()
	formation.phase = false
	formation.bound = false
	formation.pending.clear()
	energy_credit = 0
	effects.next_attack = 0
	effects.pacts.clear()
	modifiers.finish()
	mage.cleanup(deck, [draw_pile, hand, discard, exhausted], casting.entries)
	if effects.discounted != null and effects.discounted not in hand:
		effects.discounted = null

func sacrifice(amount: int) -> void:
	if outcome == Outcome.ACTIVE and amount > 0:
		_hit(Statuses.PLAYER, amount, Statuses.SACRIFICE, Statuses.PLAYER)

func _init(departure: Dictionary, combat_seed: int, saved_deck := {}, scenario := {}, observer = null) -> void:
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
	catalog = Catalog.for_combat(catalog)
	catalog = preload("res://src/class_unlocks.gd").apply_to(catalog, departure.get("content", {}))
	_start = departure.duplicate(true)
	modifiers.restore(departure.get("run_modifiers", catalog.get("run_modifiers", {})))
	if departure.has("passive_id"):
		passive_id = departure.passive_id
	else:
		passive_id = Passives.for_hero(departure.hero).get("id", "")
	formation.bodies_released.connect(_bodies_released)
	formation.encounter = departure.get("encounter","")
	formation.select_version(departure.get("encounter_version",7))
	formation.initial = departure.get("formation", []).duplicate()
	_seed = combat_seed
	restart(true,observer)

func restart(initial := false, observer = null) -> void:
	card_motion.reset()
	dice_log.reset()
	casting.motion = card_motion
	relic_state = RelicState.new()
	relic_state.meter = observer
	relics = _start.get("relics", []).duplicate()
	bronze_attacks = 0
	oath_spent = false
	# À la construction les temporaires sauvegardées seront reprises par restore().
	if not initial:
		mage.cleanup(deck, [draw_pile, hand, discard, exhausted], casting.entries)
	rogue = Rogue.fresh()
	choice.clear()
	mage.restore(_seed, {})
	casting.restore({"relics":relics})
	effects = Effects.new(Passives.catalog().get(passive_id, {}))
	gold = _start.get("gold", effects.starting_gold())
	bounty_gold = 0
	energy_credit = 0
	metrics = {"damage_dealt": 0, "damage_taken": 0, "largest_hit": 0,
		"kills": 0, "cards_played": 0, "blocked": 0}
	_rng.seed = _seed
	_crit_rng.seed = _seed ^ CRIT_SALT
	exhausted.clear()
	resolved_hits.clear()
	visual_hits.clear()
	modifiers.finish()
	if observer != null: observer.begin_fight()
	hp = RelicState.entry_hp(relics, _start.get("hp",max_hp()), max_hp(), _start.get("room_kind",""),observer,relic_state)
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
	draw_pile.assign(deck.instances.filter(func(item): return not item.get("temporary", false)).map(func(item): return item.instance_id))
	_shuffle()
	_begin_turn()
	if group and Formation.Encounters.events.models.has(focus.model):
		energy += Formation.Events.configure(focus,_event_options,_start.hero.id)

# Les jets de l’événement sont déjà figés. Un nouvel appel, notamment après
# une reprise, ne doit pas rendre l’énergie déjà dépensée au premier tour.
func configure_event(options: Dictionary) -> void:
	if not group or not Formation.Encounters.events.models.has(focus.model): return
	if turn != 1 or formation.phase or not _event_options.is_empty() or outcome != Outcome.ACTIVE: return
	_event_options = options.duplicate()
	energy += Formation.Events.configure(focus,_event_options,_start.hero.id)

func heard_knocks() -> bool:
	return focus.get("model") == "drowned_bell" and focus.ai.heard

func register_remaining() -> int:
	if formation.encounter != Formation.Finals.ABBOT: return 0
	var ai: Dictionary = formation.units.front().ai
	return 0 if ai.erased.is_empty() else formation.models.faceless_abbot.return_every-ai.progress

func _shuffle() -> void:
	# Array.shuffle() utiliserait le générateur global.
	for i in range(draw_pile.size() - 1, 0, -1):
		var j := _rng.randi_range(0, i)
		var tmp := draw_pile[i]
		draw_pile[i] = draw_pile[j]
		draw_pile[j] = tmp

func _begin_turn(remaining_block := 0, unhurt := false) -> void:
	turn += 1
	# Le Poison de début de tour a déjà été résolu. Chaque exemplaire épuise
	# sa propre réaction, avant la conservation ou la perte de l’armure.
	if remaining_block > 0 and not effects.reactions.is_empty():
		for item in effects.reactions.duplicate():
			if item.mode == "siege":
				effects.reactions.erase(item)
				retaliation_wave(remaining_block * item.amount, item.card)
				if outcome != Outcome.ACTIVE: return
	if deck.deck_id == Catalog.ROGUE_DECK: RogueEffects.begin(self)
	mage.launched = false
	mage.grimoire(deck, catalog, hand, effects.total("grimoire"))
	for pact in effects.pacts:
		if pact.trigger == "stat_per_turn":
			modifiers.grow(pact.instance_id, pact.amount)
	var bonus := effects.on_turn_start(remaining_block, unhurt)
	var retained := mini(remaining_block, effects.amount) if effects.effect == "retain_block" else 0
	if relic_state.meter != null: relic_state.meter.begin_turn(retained)
	block = retained
	gain_block(bonus.block - retained)
	energy = 3 + energy_credit - int(formation.bound) + RelicState.energy_bonus(relics, turn, energy, relic_state.meter, relic_state)
	formation.bound = false
	energy_credit = 0
	effects.discounted = null
	var count: int = _start.first_hand + effects.opening_draw() if turn == 1 else 5
	if turn == 1 and "bell" in relics: relic_state.mark("bell")
	if turn == 2 and Relics.SEAL in relics:
		relic_state.mark(Relics.SEAL)
		count += Relics.SEAL_DRAW
	casting.draw_due = count + bonus.draw + relic_state.begin_turn(relics, turn)
	casting.tick()
	_resolve_ready()

func _finish_draw() -> void:
	casting.draw_due = 0
	if casting.extra_draw:
		casting.extra_draw = false
		return
	if effects.effect == "random_turn_discount":
		var eligible := hand.filter(func(id): return _base_cost(model_for(id), id) > 0)
		if not eligible.is_empty():
			# Un seul tirage par tour, indépendant des mélanges et des critiques.
			var rng := RandomNumberGenerator.new()
			rng.seed = _seed ^ 0x4D414745 ^ (turn << 32)
			effects.discounted = eligible[rng.randi_range(0, eligible.size() - 1)]

func _draw_one() -> bool:
	if draw_pile.is_empty():
		if discard.is_empty(): return false
		card_motion.shuffle(discard)
		draw_pile.assign(discard)
		discard.clear()
		_shuffle()
		casting.draw_due += relic_state.reshuffle(relics)
	var card: int = draw_pile.pop_back()
	hand.append(card)
	card_motion.move("draw",card,"draw")
	if relic_state.meter != null: relic_state.meter.drawn(casting.draw_due)
	var model := model_for(card)
	if model.get("curse", false):
		RogueEffects.curse_drawn(self, card, model)
		casting.tick(effects.total("catalyst"))
	return true

func _draw(count: int) -> void:
	if count <= 0: return
	# Une accélération à la pioche peut demander une nouvelle cible.
	# La fin de la pioche est alors sauvegardée sans réactiver le passif gobelin.
	if relic_state.meter != null: relic_state.meter.reset_draw()
	casting.draw_due = count
	casting.extra_draw = true
	_resolve_ready()

func guilt_loss() -> int:
	if not catalog.models.has("curse.guilt"): return 0
	var total := 0
	for id in hand:
		if Instance.find(deck,id).card_id == "curse.guilt":
			total += catalog.models["curse.guilt"].effects[0].value.base
	return total

func oath_ready() -> bool:
	return not oath_spent and Relics.OATH in relics

func guilt_hp_loss() -> int:
	var loss := maxi(0, guilt_loss() - modifiers.temporary_hp())
	return loss - Relics.prevented(loss, 0) if oath_ready() else loss

func gain_block(amount: int) -> void:
	block += relic_state.defense(relics,amount,true)

func intentions(ending := false) -> Dictionary:
	var amount := guilt_loss() if ending and not formation.phase else 0
	var reserve := modifiers.temporary_hp()
	var saved := Relics.prevented(amount, reserve) if oath_ready() else 0
	var protection := block + (relic_state.end_block(self) if ending and not formation.phase else 0)
	return formation.intentions(player_statuses, protection, maxi(0,reserve-amount), effects.turn_state(),
		hp-maxi(0,amount-reserve-saved), energy, ending, self, oath_ready() and saved == 0)

func next_bell(unit: Dictionary) -> Dictionary:
	return formation.next_bell(unit, player_statuses)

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
	var hit := intention()
	var protection := block + modifiers.temporary_hp() + relic_state.end_block(self)
	var saved := 0
	if oath_ready():
		saved = Relics.prevented(hit, protection) if hit > protection else Relics.prevented(poison, protection-hit)
	return maxi(0, hit + poison - protection - saved)

func model_for(card: int) -> Dictionary:
	return catalog.models[Instance.find(deck, card).card_id]

func _base_cost(model: Dictionary, card: int) -> int:
	if card in mage.memory: return 0
	if deck.deck_id == Catalog.ROGUE_DECK:
		return Rogue.copy_cost(rogue, card, model.cost)
	# Seules les créations du Grimoire bénéficient de la remise des temporaires.
	if model.id in Catalog.ENEMY_CURSES: return model.cost
	return maxi(0, model.cost - int(Instance.find(deck, card).get("temporary", false)))

func _plan(card: int, resolving := false, target := "") -> Dictionary:
	return plan_instance(model_for(card),card,resolving,target)

# Même calcul pour une carte en main et pour les exemplaires consultés dans les piles.
func plan_instance(model: Dictionary, card: int, resolving := false, target := "", natural_die := 0, selected := -1) -> Dictionary:
	if resolving: model = Resolver.delayed(model)
	var spell := casting.find(card)
	var item := Instance.find(deck, card)
	var context := {
		"cost":_base_cost(model, card), "energy":energy, "pending":casting.entries.size() - int(not spell.is_empty()),
		"exhaust":item.get("temporary", false) or card in mage.memory or spell.get("exhaust", false),
		"amplified":spell.get("amplified", false)
	}
	if deck.deck_id == Catalog.ROGUE_DECK:
		context.gold = gold
		context.rogue = rogue
		if selected >= 0: context.selected = selected
	if natural_die > 0: context.die = natural_die
	var states := enemy_statuses
	if group:
		var unit := formation.find(target)
		states = unit.statuses if not unit.is_empty() and unit.hp > 0 else {}
		# La destruction explicite d'armure précède les dégâts de cette attaque.
		if unit.get("model") == "choir_knight" and unit.block > 0 and model.type == "attack":
			for op in model.effects:
				if op.op == "break_block" and op.value.base >= unit.block:
					states = states.duplicate(true)
					_apply_breach(unit,states)
	var consuming: bool = model.has("consumption") and rogue.corpses > 0 \
		and RogueActions.Plan.consumption(model, rogue.corpses, selected) > 0
	var projected_stats := modifiers.effective(base_stats(-1, -1, true)) if consuming else stats()
	var plan := Resolver.plan(model, projected_stats, block, effects, player_statuses, states,
		not casting.entries.is_empty(), card, resolving,
		group and formation.units.any(func(u): return u.hp > 0 and u.statuses.has("weakness")),context)
	if plan.has("delay"):
		# Le Pacte agit au lancement. Ensuite, seule la file fait foi.
		if resolving:
			plan.cast_delay = spell.get("remaining", plan.delay)
		else:
			plan.cast_delay = maxi(0, plan.delay - (0 if mage.launched else effects.total("clock")))
	if not relics.is_empty(): relic_state.preview(self,plan,target,resolving)
	# Une incantation appartient au rang de son lancement, même après reciblage.
	var charged: bool = spell.get("bronze", false) if resolving else bronze_attacks == 2
	if plan.attack and charged and Relics.BRONZE in relics:
		plan.bronze = true
		if group and model.target == "all_enemies" and living_targets().size() > 1:
			# La vue globale garde la valeur commune et indique le supplément séparé.
			if target.is_empty() or target == Statuses.PLAYER: plan.bronze_wave = Relics.BRONZE_DAMAGE
			if target != living_targets().front(): return plan
		Relics.add_bronze(plan)
	return plan

func spell_preview(card: int, candidate := "") -> Dictionary:
	var spell := casting.find(card)
	return {} if spell.is_empty() else _plan(card, true, candidate if not candidate.is_empty() else spell.target)

func preview(card: int, target := "") -> Dictionary:
	if not hand.has(card):
		return {}
	if group and target.is_empty() and living_targets().size() == 1:
		target = living_targets()[0]
	var result := _plan(card,false,target)
	if deck.deck_id == Catalog.ROGUE_DECK:
		RogueActions.check_hand(self, model_for(card), card, result)
	if formation.phase:
		result.reason = "Phase ennemie"
	elif outcome != Outcome.ACTIVE:
		result.reason = "Combat terminé"
	elif not casting.choice.is_empty() or not choice.is_empty():
		result.reason = "Choix en attente"
	elif result.id == "curse.oblivion" and hand.size() < 2:
		result.reason = "Aucune autre carte à défausser"
	elif result.id == "mage.r12" and discard.is_empty():
		result.reason = "Défausse vide"
	elif result.id == "mage.r08" and casting.entries.is_empty():
		result.reason = "Aucune incantation"
	elif result.has("delay") and casting.full():
		result.reason = "File complète"
	elif result.reason.is_empty() and energy < result.cost:
		result.reason = "Énergie insuffisante"
	return result

func duality_preview(mode: int) -> Dictionary:
	if casting.choice.get("kind") != "duality" or mode not in [0, 1]: return {}
	var card: int = casting.choice.card
	var model := model_for(card)
	if mode == 1: model = Resolver.delayed(model)
	var plan := plan_instance(model, card, false, casting.choice.target)
	if mode == 1 and casting.full(): plan.reason = "File complète"
	elif energy < plan.cost: plan.reason = "Énergie insuffisante"
	return plan

func _roll(chance: int) -> bool:
	return chance == 100 or (chance > 0 and _crit_rng.randi_range(1, 100) <= chance)

# La visée et l'engagement de la carte partagent cette condition de file.
# Lire les opérations du modèle évite de recalculer un aperçu au survol.
func needs_spell_target(card: int) -> bool:
	if casting.entries.is_empty() or card not in hand: return false
	var model := model_for(card)
	return model.id in ["mage.c03","mage.r08"] or model.effects.any(func(op): return op.op == "focus")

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
	if model.id == "curse.oblivion":
		casting.choice = {"kind":"oblivion","card":card}
		return true
	if deck.deck_id == Catalog.ROGUE_DECK and RogueActions.request(self, card, model, effect, target):
		return true
	if model.has("duality"):
		casting.choice = {"kind":"duality","card":card,"target":target}
		return true
	if model.id == "mage.r12":
		casting.choice = {"kind":"memory","card":card}
		return true
	if needs_spell_target(card):
		casting.choice = {"kind":"accelerate", "card":card}
		return true
	_commit(card, effect, target)
	return true

func _put_away(card: int, exhaust: bool, source := "hand") -> void:
	var item := Instance.find(deck, card)
	if item.is_empty(): return # Temporaire retirée à la fin du combat.
	card_motion.move("exhaust" if exhaust else "discard",card,source)
	if not exhaust:
		discard.append(card)
		return
	var model := model_for(card)
	if not item.get("temporary", false) and not model.has("pact") and "exhaust" not in model.get("keywords", []):
		mage.spent.append(card)
	exhausted.append(card)

func _commit(card: int, effect: Dictionary, target := "", selected := -1) -> void:
	var model := model_for(card)
	var projections := {}
	if group and model.target in ["all_enemies","random_enemy"]:
		for id in living_targets():
			projections[id] = _plan(card,false,id)
	var cost := _base_cost(model, card)
	mage.memory.erase(card)
	modifiers.consume(model)
	energy -= effect.cost
	if relic_state.meter != null: relic_state.meter.paid(energy)
	if deck.deck_id == Catalog.ROGUE_DECK:
		RogueActions.pay(self, effect)
	hand.erase(card)
	resolved_hits.clear()
	visual_hits.clear()
	metrics.cards_played += 1
	if RelicState.MISSAL in relics: relic_state.played = mini(3,relic_state.played+1)
	if effect.attack and Relics.BRONZE in relics:
		bronze_attacks = mini(3, bronze_attacks + 1)
	if not relics.is_empty():
		gain_block(relic_state.played_block(self, effect, true))
	effects.on_card_played(effect.attack, cost, card)
	if group:
		formation.remember("card")
		if effect.attack: formation.remember("attack")
	var exhaust: bool = "exhaust" in effect.keywords or effect.has("pact")
	if effect.has("delay"):
		var destination: String = target if group else Data.WATCHER.id
		casting.launch(card, effect.cast_delay, destination if effect.target == "single_enemy" else Statuses.PLAYER)
		var spell := casting.find(card)
		if effect.get("bronze", false): spell.bronze = true
		if exhaust and "exhaust" not in model.get("keywords", []): spell.exhaust = true
		mage.launched = true
		gain_block(effect.on_play_block)
		_resolve_ready()
		return
	if effect.has("focus"):
		if casting.entries.is_empty():
			# L'exemplaire joué n'est pas encore recyclable pendant sa propre pioche.
			_draw(1)
			if not hand.is_empty():
				casting.choice = {"kind":"discard", "card":card}
		_put_away(card, exhaust)
		return
	# Les pioches avant défausse ne peuvent pas recycler la carte jouée.
	var deferred: bool = effect.has("next_attack") or effect.get("before_discard",false)
	if not exhaust and not deferred:
		card_motion.move("discard",card)
		discard.append(card)
	if effect.has("pact"):
		effects.pacts.append(Effects.pact_source(model_for(card), card))
		if effect.pact.has("stat"):
			modifiers.pact(model, card)
		elif effect.pact.trigger == "interest":
			@warning_ignore("integer_division")
			rogue.interest = gold * effect.pact.amount / 100
		elif effect.pact.trigger == "knowledge":
			modifiers.knowledge(model, card)
			hp = mini(hp, max_hp())
	_apply_steps(card, effect, target, projections, selected)
	if exhaust or deferred: _put_away(card, exhaust)
	if not casting.ready().is_empty() and casting.choice.is_empty():
		_resolve_ready()

func _apply_steps(card: int, effect: Dictionary, target_id := "", projections := {}, selected := -1) -> void:
	if group and target_id in living_targets():
		focus = formation.find(target_id)
	# Cette portée suit une résolution de carte, y compris une incantation arrivée
	# à échéance. Les effets déclenchés et chaque impact ne rajoutent aucun coup.
	var check_knock: bool = effect.attack and focus.get("model") == "drowned_bell"
	for index in effect.steps.size():
		if outcome != Outcome.ACTIVE:
			break
		var step: Dictionary = effect.steps[index]
		match step.op:
			"sacrifice": sacrifice(step.amount)
			"neutralize": modifiers.neutralize(card)
			"discard_other": _discard_choice(selected)
			"memory":
				discard.erase(selected)
				hand.append(selected)
				card_motion.move("draw",selected,"discard")
				if selected not in mage.memory:
					mage.memory.append(selected)
			"distort": casting.distort()
			"accelerate_all": casting.tick(step.amount)
			"accelerate", "resolve_spell":
				var spell := casting.find(selected)
				if not spell.is_empty():
					casting.set_remaining(spell,0 if step.op == "resolve_spell" else maxi(0, spell.remaining - step.amount))
			"energy":
				energy += step.amount
				if effect.id == "rogue.c17": rogue.extra_energy += step.amount
			"break_block", "debt", "free", "corpses", "loot", "insurance", "mercenary", "copy", "heritage":
				RogueActions.step(self, card, step, selected, effect)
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
				gain_block(step.amount)
			"apply_status":
				if group and step.target == "all_enemies":
					for unit in formation.units:
						if unit.hp > 0: Statuses.apply(unit.statuses,step.status_id,step.amount,Statuses.PLAYER)
					continue
				if step.target != "self" and enemy_hp == 0: continue
				var states := player_statuses if step.target == "self" else enemy_statuses
				Statuses.apply(states, step.status_id, step.amount, Statuses.PLAYER)
			"damage":
				var before := enemy_hp + enemy_block
				if not projections.is_empty():
					_wave(card,index,projections)
				else:
					if enemy_hp > 0:
						_impact(card,step,effect,target_id)
					if enemy_hp == 0 and not effect.get("before_discard",false) and not effect.id.begins_with("mage."): break
				if check_knock and enemy_hp > 0 and enemy_hp + enemy_block < before:
					Formation.Events.knock(focus, Formation.MODELS.drowned_bell)
					check_knock = false
	if not projections.is_empty() and outcome == Outcome.ACTIVE:
		formation.close_wave()

func _impact(card: int, step: Dictionary, effect: Dictionary, target_id: String, wave := false) -> void:
	var critical: bool = step.has("critical_damage") and _roll(effect.critical.chance)
	var value: int = step.critical_damage if critical else step.amount
	if effect.attack and not relics.is_empty():
		var first := true
		for op in effect.steps:
			if is_same(op, step): break
			if op.op == "damage":
				first = false
				break
		if first and effect.get("bronze",false): relic_state.mark(Relics.BRONZE)
		value += relic_state.impact(self,first) - step.get("relic_bonus",0)
	var payout: int = effect.get("payout", 0) if not is_summoned() else 0
	_hit(Statuses.ENEMY,value,Statuses.CARD,Statuses.PLAYER,card,false,wave,critical)
	gold += payout if enemy_hp == 0 else step.get("steal", 0)
	if enemy_hp == 0 and not (formation.encounter == Formation.Finals.WIDOW and is_summoned()):
		energy += step.get("kill_energy",0)
	if not target_id.is_empty():
		last_damage.target_id = target_id
	last_damage.critical = critical
	resolved_hits.append(last_damage)
	if effect.has("die"): last_damage.die = effect.die
	if critical:
		gain_block(effects.total("critical_hit"))
		if deck.deck_id == Catalog.ROGUE_DECK and outcome == Outcome.ACTIVE:
			RogueEffects.critical(self)

# Un plan par cible avant paiement. Le premier coup de chaque plan porte Feinte.
func _wave(card: int, index: int, projections: Dictionary) -> void:
	var targets := living_targets()
	if model_for(card).target == "random_enemy":
		targets = [targets[formation.random.randi_range(0,targets.size()-1)]]
	for id in targets:
		focus = formation.find(id)
		var plan: Dictionary = projections[id]
		_impact(card,plan.steps[index],plan,id,true)
	if not formation.has_natural(): _close_wave()

func _close_wave() -> void:
	if formation.has_natural():
		formation.close_wave()
		return
	for unit in formation.units:
		if unit.hp > 0:
			unit.hp = 0
			unit.statuses.clear()
			modifiers.release(unit.id)
	outcome = Outcome.VICTORY
	finish_effects()

func cancel_choice() -> bool:
	if not choice.is_empty():
		if choice.kind == "die": return false
		choice.clear()
		return true
	if casting.choice.get("kind") not in ["accelerate","duality","memory","oblivion"]:
		return false
	casting.choice.clear()
	return true

func _discard_choice(id: int) -> void:
	hand.erase(id)
	discard.append(id)
	card_motion.move("discard",id,"choice")
	if effects.discounted == id:
		effects.discounted = null

func choose_card(id: int) -> bool:
	if outcome != Outcome.ACTIVE:
		return false
	match casting.choice.get("kind"):
		"oblivion":
			var card: int = casting.choice.card
			if card == id or card not in hand or id not in hand or formation.phase: return false
			var plan := _plan(card)
			if plan.id != "curse.oblivion" or plan.cost > energy: return false
			casting.choice.clear()
			_commit(card,plan,"",id)
			return true
		"duality":
			var plan := duality_preview(id)
			if plan.is_empty() or not plan.reason.is_empty(): return false
			var card: int = casting.choice.card
			var target: String = casting.choice.target
			if card not in hand or (plan.target == "single_enemy" and group and target not in living_targets()):
				return false
			casting.choice.clear()
			_commit(card, plan, target)
			return true
		"memory":
			var card: int = casting.choice.card
			var plan := _plan(card)
			if id not in discard or card not in hand or plan.cost > energy: return false
			casting.choice.clear()
			_commit(card, plan, "", id)
			return true
		"discard":
			if id not in hand:
				return false
			_discard_choice(id)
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
			_commit(card, effect, "", id)
			if effect.has("focus"):
				casting.set_remaining(spell,spell.remaining - 1)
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
	while outcome == Outcome.ACTIVE and casting.choice.is_empty():
		var spell := casting.ready()
		if spell.is_empty():
			if casting.draw_due <= 0: return
			casting.draw_due -= 1
			if not _draw_one() or casting.draw_due == 0:
				_finish_draw()
			continue
		var living := living_targets()
		if living.is_empty():
			outcome = Outcome.VICTORY
			finish_effects()
			return
		var card: int = spell.instance_id
		var model := Resolver.delayed(model_for(card))
		if model.target == "single_enemy" and not casting.check_target(spell, living):
			return
		# Le D20 n'est tiré qu'après confirmation d'une cible valable.
		var die := mage.roll_die() if model.get("die", false) else 0
		var plan := plan_instance(model, card, true, spell.target, die)
		if die > 0: dice_log.single(card, spell.target, die, stats().luck, plan)
		var projections := {}
		if group and model.target == "all_enemies":
			for id in living:
				projections[id] = plan_instance(model, card, true, id, die)
		card_motion.spell("resolve",spell)
		casting.entries.erase(spell)
		_apply_steps(card, plan, spell.target, projections)
		if model.get("critical_advance", false) and last_damage.get("critical", false):
			casting.advance_next()
		_put_away(card, "exhaust" in plan.keywords,"ring")

static func _apply_breach(unit: Dictionary, states: Dictionary) -> void:
	if unit.get("model") == "choir_knight":
		Statuses.apply(states,"vulnerable",Formation.MODELS[unit.model].break_vulnerable,Statuses.PLAYER)

func break_guard(amount: int) -> void:
	var before := enemy_block
	enemy_block = maxi(0,enemy_block-amount)
	if before > 0 and enemy_block == 0: _apply_breach(focus,enemy_statuses)

# Le montant inclut déjà les multiplicateurs. Les compteurs mesurent les PV perdus.
func _hit(target: String, amount: int, kind: String, source: String, card := -1, enemy_phase := false,
		wave := false, critical := false) -> void:
	if outcome != Outcome.ACTIVE:
		return
	var self_hit := target == Statuses.PLAYER
	var absorbed := mini(amount, block if self_hit else enemy_block)
	if kind in [Statuses.SELF_LOSS,Statuses.ENVIRONMENT]: absorbed = 0
	var reserve := 0
	var saved := 0
	if self_hit:
		if kind == Statuses.SACRIFICE:
			absorbed = 0
		else:
			reserve = modifiers.absorb(amount - absorbed)
			if oath_ready():
				saved = Relics.prevented(amount, absorbed + reserve)
				if saved > 0:
					oath_spent = true
					relic_state.mark(Relics.OATH)
	var loss := mini(amount - absorbed - reserve - saved, hp if self_hit else enemy_hp)
	last_damage = {"kind": kind, "source": source, "target": target, "instance_id": card,
		"amount": amount, "absorbed": absorbed, "hp_lost": loss}
	if reserve > 0: last_damage.temporary = reserve
	if saved > 0: last_damage.oath = saved
	var impact := last_damage.duplicate()
	impact.target_id = Statuses.PLAYER if self_hit else focus.get("id", Data.WATCHER.id)
	impact.critical = critical
	if group and kind == Statuses.ATTACK: impact.actor = focus.id
	visual_hits.append(impact)
	if self_hit:
		if kind == Statuses.SACRIFICE:
			if effects.sacrificed == 0 and loss > 0 and hp > loss:
				for pact in effects.pacts:
					if pact.trigger == "cathedral":
						gain_block(floori(stats().vitality * pact.amount / 100.0))
			effects.sacrificed += loss
		hp -= loss
		if loss > 0: rogue.insurance = 0
		if relic_state.meter != null and absorbed > 0: relic_state.meter.absorbed(block-absorbed)
		metrics.blocked += absorbed
		metrics.damage_taken += loss
		if hp == 0:
			outcome = Outcome.DEFEAT
		else:
			# Le duel historique conserve le blocage affiché sur le coup fatal.
			block -= absorbed
	else:
		if kind == Statuses.CARD and source == Statuses.PLAYER:
			break_guard(absorbed)
		else:
			enemy_block -= absorbed
		enemy_hp -= loss
		if group and loss > 0:
			var player_loss := loss if source == Statuses.PLAYER and not formation.phase else 0
			formation.damaged(focus, player_loss, wave)
			if focus.model == Formation.Finals.ABBOT:
				Register.wounded(self,focus.ai,loss,formation.models[focus.model].return_every)
			if source == Statuses.PLAYER and focus.model == "name_devourer":
				Formation.Theft.wounded(focus,formation.models[focus.model],loss,modifiers)
		if kind != Statuses.SELF_LOSS:
			metrics.damage_dealt += loss
			metrics.largest_hit = maxi(metrics.largest_hit, loss)
		if enemy_hp == 0 and loss > 0:
			if kind != Statuses.SELF_LOSS: metrics.kills += 1
			# Les rencontres déclarées émettent déjà le nombre exact de corps.
			if deck.deck_id == Catalog.ROGUE_DECK and not is_summoned() and (not group or formation.encounter.is_empty()):
				rogue.corpses += 1
			if focus.get("model") == "faceless_brother":
				gold += focus.ai.stolen_gold
				focus.ai.stolen_gold = 0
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
	RogueEffects.honored(self)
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
	# La Sentence dure un tour entier, jusqu'après la prochaine attaque du Bourreau.
	var hold := "vulnerable" if target == Statuses.PLAYER and group and formation.holds_vulnerability() else ""
	Statuses.expire(states, "after_poison", hold)
	return true

# Les dégâts déclenchés ne jouent aucune attaque et ne consomment pas ses bonus.
func retaliate(amount: int, card: int, wave := false) -> void:
	var damage := Statuses.damage(amount, Statuses.RETALIATION, {}, enemy_statuses)
	_hit(Statuses.ENEMY, damage, Statuses.RETALIATION, Statuses.PLAYER, card, true, wave)
	last_damage.critical = false
	if group: last_damage.target_id = focus.id
	resolved_hits.append(last_damage)

func retaliation_wave(amount: int, card: int) -> void:
	if not group:
		retaliate(amount, card)
		return
	for id in living_targets():
		focus = formation.find(id)
		retaliate(amount, card, true)
	_close_wave()

func _respond(total: int, absorbed: int, loss: int) -> void:
	if outcome != Outcome.ACTIVE: return
	for hit in relic_state.respond(effects,relics,total,absorbed,loss,enemy_statuses):
		if outcome != Outcome.ACTIVE or enemy_hp <= 0: break
		_hit(Statuses.ENEMY,hit.amount,hit.get("kind",Statuses.RETALIATION),Statuses.PLAYER,hit.card,true)
		last_damage.critical = false
		if group: last_damage.target_id = focus.id
		resolved_hits.append(last_damage)

func end_turn() -> bool:
	if formation.phase or outcome != Outcome.ACTIVE or not casting.choice.is_empty() or not choice.is_empty():
		return false
	resolved_hits.clear()
	visual_hits.clear()
	last_enemy_hit = {}
	effects.next_attack = 0
	mage.memory.clear()
	var guilt := guilt_loss()
	if guilt > 0:
		_hit(Statuses.PLAYER,guilt,Statuses.ENVIRONMENT,Statuses.ENEMY)
		last_damage.cause = "curse.guilt"
		if outcome != Outcome.ACTIVE: return true
	if RelicState.GARGOYLE in relics and effects.attacks == 0:
		relic_state.mark(RelicState.GARGOYLE)
		if relic_state.meter != null: relic_state.meter.block(RelicState.GARGOYLE,5)
		gain_block(5)
	for card in hand: card_motion.move("discard",card)
	discard.append_array(hand)
	hand.clear()
	effects.discounted = null
	Statuses.expire(player_statuses, "action_end")
	if deck.deck_id == Catalog.ROGUE_DECK:
		RogueEffects.end_player(self)
		if outcome != Outcome.ACTIVE: return true
	if group:
		for unit in formation.units:
			if unit.hp <= 0: continue
			var loss := Formation.Cycles.end_player(unit, Formation.MODELS[unit.model], energy)
			if loss > 0:
				focus = unit
				_hit(Statuses.ENEMY, loss, Statuses.SELF_LOSS, Statuses.ENEMY, -1, true)
				if outcome != Outcome.ACTIVE: return true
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
	RogueEffects.expire(self, focus)
	if outcome != Outcome.ACTIVE: return true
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
	visual_hits.clear()
	if formation.pending.is_empty():
		formation.phase = false
		for unit in formation.units:
			if unit.hp > 0:
				RogueEffects.expire(self, unit)
				if outcome != Outcome.ACTIVE: return true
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
	var plan := formation.resolve(focus,player_statuses,formation.units)
	focus.action += 1
	if focus.model == Formation.Finals.ABBOT:
		Register.resolve(self,focus,formation.models[focus.model],plan)
	for absorbed in plan.get("absorb",[]): modifiers.release(absorbed)
	if plan.has("self_loss"):
		_hit(Statuses.ENEMY, plan.self_loss, Statuses.SELF_LOSS, Statuses.ENEMY, -1, true)
		if enemy_hp == 0 or outcome != Outcome.ACTIVE: return true
	if plan.has("rage") and not plan.has("support"):
		Statuses.apply(enemy_statuses, "rage", plan.rage, Statuses.ENEMY)
	if plan.get("bind", false): formation.bound = true
	if plan.has("steal"):
		Formation.Theft.take(focus,plan,modifiers,base_stats())
		hp = mini(hp,max_hp())
	if plan.get("guilt",false):
		var curse := Instance.create(deck,"curse.guilt")
		deck.instances.back().temporary = true
		discard.append(curse)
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
		if plan.has("steal_gold"):
			var taken := Formation.Events.gold_taken(plan,previous-hp,gold)
			gold -= taken
			focus.ai.stolen_gold += taken
			last_enemy_hit.steal_gold = taken
		_respond(plan.hits * plan.damage,armor-block,previous-hp)
	if plan.get("restore",false):
		modifiers.release(id)
		unit.ai.held = 0
		if formation.models[unit.model].get("active_only",false): unit.ai.theft_loss = 0
	if outcome == Outcome.ACTIVE and enemy_hp > 0 and plan.get("suicide", false):
		_hit(Statuses.ENEMY, enemy_hp, Statuses.SELF_LOSS, Statuses.ENEMY, -1, true)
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
		Rogue.save_into(state, rogue, choice)
	if group:
		state.formation = formation.snapshot()
		state.erase("enemy_hp")
	casting.save_into(state)
	mage.save_into(state)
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
	if not relics.is_empty():
		state.relics = relics.duplicate()
		state.bronze_attacks = bronze_attacks
		state.oath_spent = oath_spent
		relic_state.save_into(state,relics)
	return state

func restore(state: Dictionary, counters: Dictionary) -> void:
	card_motion.reset()
	dice_log.reset()
	relics = state.get("relics", []).duplicate()
	relic_state.restore(state)
	if not relics.is_empty(): _start.relics = relics.duplicate()
	bronze_attacks = state.get("bronze_attacks", 0)
	oath_spent = state.get("oath_spent", false)
	rogue = Rogue.restore(state)
	choice = state.get("rogue_choice", {}).duplicate(true)
	gold = state.get("gold", 0)
	bounty_gold = state.get("bounty_gold", 0)
	energy_credit = state.get("energy_credit", 0)
	effects.next_attack = state.get("next_attack", 0)
	effects.restore_turn(state.get("turn_effects",{}))
	casting.restore(state)
	mage.restore(_seed, state)
	modifiers.restore(state.get("modifiers", {}))
	exhausted.assign(state.get("exhausted", []))
	effects.pacts = state.get("pacts", []).duplicate(true)
	resolved_hits.clear()
	visual_hits.clear()
	_crit_rng.seed = _seed ^ CRIT_SALT
	if state.has("crit_rng_state"):
		_crit_rng.state = state.crit_rng_state.to_int()
	player_statuses = state.get("player_statuses", {}).duplicate(true)
	if state.has("formation"):
		formation.restore(state.formation)
		if formation.encounter_version >= 8: _start.encounter_version = formation.encounter_version
		# Une reprise avant l'invocation doit redonner aux cierges le même flux.
		formation.combat_seed = _seed
		focus = formation.find(formation.living().front())
		if Formation.Encounters.events.models.has(focus.model):
			_event_options = {
				"known_secret":focus.ai.get("known_secret",false),
				"extra_energy":focus.ai.get("extra_energy",false),
				"reduced_theft":focus.ai.get("reduced_theft",false)
			}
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
