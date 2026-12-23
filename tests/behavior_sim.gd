extends SceneTree

# -- [nombre] [première graine] [profil|all] [classe|all] [summary|runs|trace] [3|4|5|6|7|8] [legacy|special] [classic|modern]
# Un départ par graine et par cellule, toujours en mémoire. Les profils
# partagent des graines. Ne pas les compter comme des échantillons indépendants.
const Pilot = preload("res://src/behavior_pilot.gd")
const Witness = preload("res://tests/abbey_world_sim.gd")
const T = Witness.T
const Meter = preload("res://src/behavior_artifacts.gd")
const HEROES = ["rogue", "mage", "warrior"]
const COUNTERS = ["fights", "elites", "offers", "skips", "searches", "purchases", "risks", "decisions"]

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var options := parse(args)
	if not OS.is_debug_build() or options.is_empty():
		printerr("Godot avec assertions requis. Arguments attendus : ",
			"[nombre > 0] [première graine > 0] [all|beginner|intermediate|experienced] ",
			"[all|rogue|mage|warrior] [summary|runs|trace] [3|4|5|6|7|8] [legacy|special] [classic|modern]")
		quit(1)
		return
	print("Abbaye v",options.version," · Cloche fendue · graines ",options.first," à ",options.first+options.count-1,
		" · IC Wilson 95 % indicatifs par profil et classe · limites par combat ",
		Witness.TURN_LIMIT," tours et ",Witness.ACTION_LIMIT," actions.")
	if options.version == 8 or options.policy == "modern": print("Pilote · ",options.policy)
	if options.special: print("Récompenses 3a.5a · premier don confirmé hors mesure")
	var departures := 0
	var interrupted := 0
	for profile in Pilot.PROFILES:
		if options.profile != "all" and profile != options.profile: continue
		for hero in HEROES.size():
			if options.hero != "all" and HEROES[hero] != options.hero: continue
			var stats := cohort(profile,HEROES[hero])
			for n in range(options.first,options.first+options.count):
				var row := run_one(n,hero,profile,options.output == "trace",Witness.ACTION_LIMIT,options.version,options.special,options.policy)
				if options.output != "summary": print("RUN ",JSON.stringify(row))
				if row.result in ["limit","invalid"]:
					printerr("Parcours interrompu ",JSON.stringify(row))
					interrupted += 1
				add_result(stats,row)
				departures += 1
			print("SUMMARY ",JSON.stringify(stats))
			if stats.limits + stats.invalid == 0:
				print(profile," · ",Witness.CLASSES[hero],
					" · rang 8 ",Witness.rate(stats.half,stats.starts),
					" · boss ",Witness.rate(stats.arrivals,stats.starts),
					" · victoires ",Witness.rate(stats.wins,stats.starts),
					" · parmi les arrivées ",Witness.rate(stats.wins,stats.arrivals))
	if interrupted > 0 or departures == 0:
		printerr(interrupted," arrêt(s) technique(s) sur ",departures," départs. Campagne incomplète.")
		quit(1)
		return
	var series: String = {3:"3a.1b",4:"3a.2",5:"3a.3",6:"3a.4",7:"3a.5b.2a",8:"3a.5b.2b"}[options.version]
	if options.special and options.version == 6: series = "3a.5a"
	print("OK / Abbaye ",series," · ",departures," parcours · graines ",options.first," à ",options.first+options.count-1)
	quit(0)

static func parse(args: PackedStringArray) -> Dictionary:
	var defaults := ["100","1","all","all","summary","4","legacy",""]
	if args.size() > defaults.size(): return {}
	for i in args.size(): defaults[i] = args[i]
	for i in 2:
		if not defaults[i].is_valid_int() or defaults[i].to_int() <= 0: return {}
	var count: int = defaults[0].to_int()
	var first: int = defaults[1].to_int()
	if first + count <= first: return {}
	if defaults[2] != "all" and defaults[2] not in Pilot.PROFILES: return {}
	if defaults[3] != "all" and defaults[3] not in HEROES: return {}
	if defaults[4] not in ["summary","runs","trace"]: return {}
	if defaults[5] not in ["3","4","5","6","7","8"]: return {}
	if defaults[6] not in ["legacy","special"] or (defaults[6] == "special" and defaults[5] not in ["6","7","8"]): return {}
	if args.size() < 8: defaults[7] = "modern" if defaults[5] == "8" else "classic"
	if defaults[7] not in ["classic","modern"]: return {}
	return {"count":count,"first":first,"profile":defaults[2],"hero":defaults[3],"output":defaults[4],
		"version":int(defaults[5]),"special":defaults[6] == "special","policy":defaults[7]}

static func cohort(profile: String, hero: String) -> Dictionary:
	var totals := {"profile":profile,"hero":hero,"starts":0,"half":0,"arrivals":0,
		"wins":0,"deaths":{},"limits":0,"invalid":0,"finals":{}}
	for field in COUNTERS: totals[field] = 0
	return totals

static func add_result(totals: Dictionary, row: Dictionary) -> void:
	totals.starts += 1
	totals.half += int(row.depth >= 8)
	totals.arrivals += int(row.depth == 15)
	if not totals.finals.has(row.boss):
		totals.finals[row.boss] = {"starts":0,"arrivals":0,"wins":0}
	var counts: Dictionary = totals.finals[row.boss]
	counts.starts += 1
	counts.arrivals += int(row.depth == 15)
	counts.wins += int(row.result == "complete")
	for field in COUNTERS: totals[field] += row[field]
	match row.result:
		"complete": totals.wins += 1
		"death": totals.deaths[row.depth] = totals.deaths.get(row.depth,0)+1
		"limit": totals.limits += 1
		_: totals.invalid += 1

# Les décisions du joueur excluent les avancées automatiques de la phase ennemie.
static func observe(row: Dictionary, pilot: Pilot, trace: bool, turn := 0) -> void:
	if pilot.last.kind == "enemy": return
	row.decisions += 1
	row.risks += int(pilot.last.risk)
	row.searches += int(pilot.last.kind == "search")
	if trace:
		print("CHOICE ",JSON.stringify({"seed":row.seed,"profile":row.profile,"hero":row.hero,
			"depth":row.depth,"turn":turn,"decision":pilot.last}))

static func stop(row: Dictionary, reason: String, limit := false) -> Dictionary:
	row.result = "limit" if limit else "invalid"
	row.error = reason
	return row

static func run_one(n: int, hero: int, profile: String, trace := false,
		action_limit := Witness.ACTION_LIMIT, version := 4, special := false, policy := "") -> Dictionary:
	return simulate(n,hero,profile,trace,action_limit,version,special,Meter.new() if special else null,policy)

# Les contrôles peuvent rejouer la variante à l’identique sans observateur.
static func simulate(n: int, hero: int, profile: String, trace: bool, action_limit: int,
		version: int, special: bool, meter: Meter, policy := "") -> Dictionary:
	var row := {"seed":n,"hero":HEROES[hero],"profile":profile,"depth":0,"path":[],
		"hp":0,"boss":"","boss_hp":0,"boss_deck":0,"won":false,"result":"invalid",
		"special":special,"rooms":[],"artifacts":[],"boss_choice":{},"effects":{}}
	for field in COUNTERS: row[field] = 0
	if policy not in ["","classic","modern"]: return stop(row,"Pilote inconnu")
	var modern := version >= 8 if policy.is_empty() else policy == "modern"
	var options := T.Rules.generate(n)
	var j := T.J.new(T.Store.Chronicle.new())
	if not j.start(T.Rules.start(n,options.classes[hero],options.artifacts[1]),version,special):
		return stop(row,"Départ refusé")
	if j.run.hero.id != HEROES[hero] or j.run.artifact.id != "bell":
		return stop(row,"Départ inattendu")
	if meter: meter.attach(j)
	row.hp = j.state.hp
	row.boss = j.state.world.boss
	var result := play_route(j,Pilot.new(profile,n,modern),row,trace,action_limit)
	# La fin du combat est la borne de mesure. Le don et l'essai libre
	# n'apportent rien au parcours qui les a débloqués.
	result.artifacts = j.state.get("relics",[]).duplicate()
	if meter: result.effects = meter.result()
	if special and result.won:
		if not j.claim_boss(0) or j.state.mode != "complete" or not j.book.active.is_empty():
			return stop(result,"Clôture du boss refusée")
		result.boss_choice = j.book.history.back().boss_choice.duplicate()
	return result

static func play_route(j: T.J, pilot: Pilot, row: Dictionary, trace: bool, action_limit: int) -> Dictionary:
	var version: int = j.state.world.version
	for depth in range(1,16):
		var id := pilot.destination(j)
		if not j.travel(id): return stop(row,"Déplacement refusé vers "+id)
		row.depth = depth
		row.path.append(id)
		observe(row,pilot,trace)
		# L’inspection peut laisser un second choix. Une scène peut aussi
		# déclencher le combat du lieu sans avancer d’un rang.
		for attempt in 2:
			if j.state.mode != "scene": break
			var index := pilot.scene_choice(j)
			var wallet: int = j.state.gold
			if not j.choose(index): return stop(row,"Option refusée")
			row.hp = j.state.hp
			row.purchases += int(j.state.gold < wallet)
			observe(row,pilot,trace)
		if j.state.mode == "map": continue
		if j.state.mode != "combat": return stop(row,"Événement non résolu")
		var f := j.fight
		# Le Sonneur noyé, comme les deux autres rencontres événementielles,
		# compte comme événement même quand il occupe une salle ordinaire.
		var kind: String = "event" if T.J.Events.FACTS.has(j.visit.encounter) else j.room.kind
		var room := {"depth":depth,"kind":kind,"encounter":j.visit.encounter,
			"hp_in":f.hp,"hp_out":f.hp,"won":false}
		row.rooms.append(room)
		row.fights += 1
		row.elites += int(j.room.kind == "elite")
		if depth == 15:
			if row.boss not in T.M.BOSSES or (version < 6 and row.boss != "great_ringer") or j.visit.encounter != row.boss:
				return stop(row,"Boss inattendu")
			row.boss_hp = f.hp
			row.boss_deck = f.deck.instances.size()
		for action in action_limit:
			if j.state.mode != "combat" or f.turn > Witness.TURN_LIMIT: break
			var turn := f.turn
			if not pilot.decide(f) or not j.record():
				return stop(row,"Action refusée au tour %d, action %d" % [turn,action+1])
			row.hp = j.state.hp
			observe(row,pilot,trace,turn)
		room.hp_out = f.hp
		room.won = f.outcome == T.C.Outcome.VICTORY
		match j.state.mode:
			"combat":
				return stop(row,"Limite de tours ou d’actions atteinte au tour %d" % f.turn,true)
			"death","complete":
				if j.state.mode == "complete" and depth != 15: return stop(row,"Victoire prématurée")
				row.result = j.state.mode
				row.won = row.result == "complete"
				row.encounter = j.visit.encounter
				return row
			"reward":
				if kind == "boss":
					if not row.special or depth != 15 or not room.won: return stop(row,"Victoire incohérente")
					row.result = "complete"
					row.won = true
					row.hp = room.hp_out
					row.encounter = room.encounter
					return row
				var card := pilot.reward(j)
				var claimed := j.claim_elite(card,true) if kind == "elite" else j.reward(card)
				if not claimed: return stop(row,"Récompense refusée")
				row.offers += 1
				row.skips += int(card.is_empty())
				observe(row,pilot,trace)
			"map":
				if j.room.kind != "elite": return stop(row,"Retour inattendu à la carte")
			_: return stop(row,"État inconnu")
	return stop(row,"Parcours sans conclusion")
