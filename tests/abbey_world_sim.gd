extends SceneTree

const T = preload("res://tests/map_checks.gd")
const J = T.J
const C = T.C
const CLASSES = ["Pilleur","Reliquaire","Guerrier"]
const TURN_LIMIT = 50
const ACTION_LIMIT = 600
const ROUTES = {
	"soins":["rest","merchant","sanctuary","event","combat","elite","boss"],
	"combats":["elite","combat","rest","merchant","sanctuary","event","boss"]
}

# --script tests/abbey_world_sim.gd -- [nombre de graines] [première graine]
# Simulation en mémoire sur une chronique neuve par aventure, sans sauvegarde.
func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if not OS.is_debug_build() or args.size() > 2:
		quit(1)
		return
	for arg in args:
		if not arg.is_valid_int() or arg.to_int() <= 0:
			printerr("Nombre de graines et première graine strictement positifs.")
			quit(1)
			return
	var count := args[0].to_int() if not args.is_empty() else 100
	var first := args[1].to_int() if args.size() > 1 else 1
	print("Graines ",first," à ",first+count-1," · Cloche fendue · 1c puis première sortie de la catégorie prioritaire ",ROUTES)
	print("Choix de soin, offre de rareté maximale à gauche, cible aux PV + armure les plus bas. ",
		"Limites par salle ",TURN_LIMIT," tours et ",ACTION_LIMIT," actions. IC Wilson 95 % indicatifs.")
	for route in ROUTES:
		for hero in 3:
			var stats := {"arrivals":0,"wins":0,"deaths":{},"limits":0,"fights":0,"elites":0,
				"hp":0,"deck":0,"min_deck":999,"max_deck":0,"boss_turns":0,"won_hp":0}
			for n in range(first,first+count):
				if not run_route(n,hero,route,stats):
					printerr("Décision refusée ",[n,CLASSES[hero],route])
					quit(1)
					return
			assert(stats.arrivals <= count and stats.wins <= stats.arrivals)
			print(route," · ",CLASSES[hero]," · boss ",rate(stats.arrivals,count),
				" · victoires ",rate(stats.wins,count)," · parmi les arrivées ",rate(stats.wins,stats.arrivals),
				" · PV et cartes moyens à l’entrée ",average(stats.hp,stats.arrivals)," / ",average(stats.deck,stats.arrivals),
				" · bornes du deck ",[stats.min_deck,stats.max_deck] if stats.arrivals else [],
				" · tours au boss ",average(stats.boss_turns,stats.arrivals)," · PV après victoire ",average(stats.won_hp,stats.wins),
				" · combats ",stats.fights," dont élites ",stats.elites," · morts par rang ",stats.deaths," · limites ",stats.limits)
	print("OK / Abbaye 3a.1 · ",count*CLASSES.size()*ROUTES.size()," parcours · graines ",first," à ",first+count-1)
	quit(0)

static func average(total: int, count: int) -> String:
	return "%.2f" % (float(total)/count) if count else "—"

static func rate(wins: int, count: int) -> String:
	if count == 0: return "—"
	var p := float(wins)/count
	var z := 1.96
	var middle := p+z*z/(2*count)
	var delta := z*sqrt(p*(1-p)/count+z*z/(4.0*count*count))
	var scale := 100/(1+z*z/count)
	return "%d/%d (%.1f %% [%.1f, %.1f])" % [wins,count,100*p,(middle-delta)*scale,(middle+delta)*scale]

# Un seul regard sur les catégories visibles. Même trajet pour les trois
# classes jusqu'à la défaite, à graine et politique de déplacement égales.
static func destination(j: J, route: String) -> String:
	if j.state.path.size() == 1: return "1c"
	var exits := j.exits()
	for kind in ROUTES[route]:
		for id in exits:
			if j.state.world.rooms[id].kind == kind: return id
	return ""

static func scene_choice(j: J) -> int:
	if j.room.get("scene") == "well": return 0
	var best := 0
	var score := -1
	for i in j.visit.options.size():
		var item: Dictionary = j.visit.options[i]
		if item.has("curse"): continue
		var heal := mini(item.get("heal",0),j.state.max_hp-j.state.hp)
		var value: int = 20*heal+item.get("gold",0)-item.get("price",0)
		if value > score:
			score = value
			best = i
	return best

static func run_route(n: int, hero: int, route: String, stats: Dictionary) -> bool:
	var j := T.start(n,hero,3)
	var cards := 10
	for depth in range(1,16):
		var hp: int = j.state.hp
		if not j.travel(destination(j,route)): return false
		if j.state.mode == "scene":
			if not j.choose(scene_choice(j)): return false
			continue
		var f := j.fight
		assert(f.hp == hp and f.deck.instances.size() == cards)
		stats.fights += 1
		stats.elites += int(j.room.kind == "elite")
		if depth == 15:
			assert(j.visit.encounter == "great_ringer" and f.enemy_hp == 190 and cards > 10)
			stats.arrivals += 1
			stats.hp += f.hp
			stats.deck += cards
			stats.min_deck = mini(stats.min_deck,cards)
			stats.max_deck = maxi(stats.max_deck,cards)
		for action in ACTION_LIMIT:
			if j.state.mode != "combat" or f.turn > TURN_LIMIT: break
			if not decide(f) or not j.record():
				printerr("Arrêt ",[j.state.path,f.turn,action,f.hand,f.choice,f.casting.choice])
				return false
		if depth == 15: stats.boss_turns += mini(f.turn,TURN_LIMIT)
		match j.state.mode:
			"combat":
				stats.limits += 1
				print("Limite ",[route,hero,n,depth,j.visit.encounter,f.turn])
				return true
			"death":
				stats.deaths[depth] = stats.deaths.get(depth,0)+1
				return true
			"complete":
				stats.wins += 1
				stats.won_hp += j.state.hp
				return depth == 15 and j.book.profile.victories == 0
			"reward":
				var chosen: Dictionary = j.visit.loot.slots.front()
				for slot in j.visit.loot.slots:
					if slot.rank > chosen.rank: chosen = slot
				if not j.reward(chosen.id): return false
				cards += 1
			"map":
				if j.room.kind != "elite": return false
			_: return false
	return false

# Heuristique à un coup. Pas de lecture de la pioche, des jets à venir ou
# des rencontres masquées. Aucune réécriture de l'état pour aider le pilote.
static func decide(f: C) -> bool:
	if f.formation.phase: return f.advance_enemy()
	if not f.choice.is_empty():
		if f.choice.kind == "die":
			return f.choose_rogue(f.choice.values.find(f.choice.values.max()))
		return f.choose_rogue(f.choice.options.back())
	var alive := f.living_targets()
	var victim := f.formation.find(alive.front())
	for key in alive:
		var unit := f.formation.find(key)
		if unit.hp+unit.block < victim.hp+victim.block: victim = unit
	var target: String = victim.id
	match f.casting.choice.get("kind",""):
		"target": return f.choose_target(target)
		"duality": return f.choose_card(0)
		"accelerate": return f.choose_card(f.casting.entries.front().instance_id)
		"discard": return f.choose_card(f.hand.back())
		"memory": return f.choose_card(f.discard.back())
	var threat := 0
	for intent in f.intentions(true).values(): threat += intent.get("loss",0)
	if victim.model == "great_ringer" and f.intentions()[target].get("loss",0)-threat >= 10:
		return f.end_turn()
	var best := -1
	var best_score := 0
	for id in f.hand:
		var plan := f.preview(id,target)
		if not plan.reason.is_empty() or plan.get("sacrifice",0) >= f.hp: continue
		var damage: int = plan.damage*(alive.size() if plan.target == "all_enemies" else 1)
		var score: int = 3*damage+4*mini(plan.block,threat)-4*plan.get("sacrifice",0)
		if plan.attack and not plan.has("delay") and plan.damage >= victim.hp+victim.block:
			score += 100
		if plan.has("delay"): score -= 3
		if plan.has("next_attack") or plan.has("draw"): score += 4
		if plan.has("focus") and not f.casting.entries.is_empty(): score += 30
		if plan.has("energy"): score += 8
		if plan.cost == f.energy and f.energy > 0 and victim.model == "prior": score -= 18
		if plan.cost > 1: score = roundi(float(score)/plan.cost)
		if score > best_score:
			best = id
			best_score = score
	if best < 0: return f.end_turn()
	return f.play(best,target if f.model_for(best).target == "single_enemy" else "")
