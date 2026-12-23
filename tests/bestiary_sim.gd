extends SceneTree

const Q = preload("res://tests/bestiary_checks.gd")
const C = Q.C
const N = 100
const TURN_LIMIT = 50
const CLASSES = ["Pilleur","Reliquaire","Guerrier"]

# Profils tirés par le jeu, pleine vie, Cloche fendue, dix cartes initiales.
# Le pilote voit les intentions et sa main. Aucune lecture de la pioche ou des tirages futurs.
func _initialize() -> void:
	if not OS.is_debug_build():
		quit(1)
		return
	var count := 0
	for id in Q.E.trials:
		for hero in 3:
			var wins := 0
			var losses := 0
			var turns := 0
			var remaining := 0
			for n in range(1,N+1):
				var f := Q.battle(id,n,hero)
				for action in 600:
					if f.outcome != C.Outcome.ACTIVE or f.turn > TURN_LIMIT: break
					if not decide(f):
						printerr("Décision refusée ",[id,hero,n,f.turn,action])
						quit(1)
						return
				wins += int(f.outcome == C.Outcome.VICTORY)
				losses += int(f.outcome == C.Outcome.DEFEAT)
				turns += mini(f.turn,TURN_LIMIT)
				remaining += f.hp if f.outcome == C.Outcome.VICTORY else 0
				count += 1
			print(id," · ",CLASSES[hero]," · victoires ",wins," · défaites ",losses," · limite ",N-wins-losses,
				" · tours moyens ",float(turns)/N," · PV moyens si victoire ",float(remaining)/wins if wins else "—")
	print("OK / Bestiaire · ",count," combats, graines 1 à ",N,", decks initiaux et limite ",TURN_LIMIT," tours")
	quit()

func decide(f: C) -> bool:
	if f.formation.phase: return f.advance_enemy()
	var alive := f.living_targets()
	var victim: Dictionary = f.formation.find(alive.front())
	for key in alive:
		var unit := f.formation.find(key)
		if unit.hp+unit.block < victim.hp+victim.block: victim = unit
	var target: String = victim.id
	match f.casting.choice.get("kind",""):
		"target": return f.choose_target(target)
		"accelerate": return f.choose_card(f.casting.entries.front().instance_id)
		"discard":
			var discard: int = f.hand.front()
			for id in f.hand:
				if f.model_for(id).cost > f.model_for(discard).cost: discard = id
			return f.choose_card(discard)
	var threat := 0
	for p in f.intentions(true).values(): threat += p.get("loss",0)
	var pass_value := 0
	# Conserver une énergie face au Prieur si le dernier achat rapporte moins de 6 dégâts.
	if victim.model == "prior" and f.energy > 0: pass_value = 6
	# Un tour blanc peut annuler les charges déjà accumulées.
	if victim.model == "great_ringer":
		var now: Dictionary = f.intentions().get(target,{})
		if now.get("loss",0)-threat >= 10: return f.end_turn()
	var best := -1
	var best_score := 0
	for id in f.hand:
		var plan := f.preview(id,target)
		if not plan.reason.is_empty(): continue
		var score: int = plan.damage*3+mini(plan.block,threat)*4
		if plan.has("delay"): score -= 3
		if plan.has("next_attack") or plan.has("draw"): score += 4
		if plan.has("focus") and not f.casting.entries.is_empty(): score += 30
		if plan.attack and not plan.has("delay") and plan.damage >= victim.hp+victim.block: score += 100
		if plan.cost == f.energy: score -= pass_value*3
		if plan.cost > 1: score = roundi(float(score)/plan.cost)
		if score > best_score:
			best_score = score
			best = id
	if best < 0: return f.end_turn()
	return f.play(best,target if f.model_for(best).target == "single_enemy" else "")
