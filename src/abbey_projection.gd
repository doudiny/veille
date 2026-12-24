extends RefCounted

const M = preload("res://src/abbey.gd")
const VISIBLE_STEPS := 4
const ICONS = {"sanctuary":"shrine","mini":"miniboss","merchant":"shop"}
const LEGEND = {"start":"Départ","combat":"Combat","event":"Événement","elite":"Élite",
	"miniboss":"Mini-boss","shop":"Marchand","rest":"Halte","shrine":"Sanctuaire","boss":"Boss","unknown":"Brume"}

static func caption(id: String, room: Dictionary, boss: String) -> String:
	match id:
		M.START: return "Sanctuaire de départ"
		M.END: return boss
		M.WELL: return "Événement · Puits"
		M.BELL: return "Combat · Beffroi"
		M.SECRET: return "Sacristie inondée"
	match room.get("scene",""):
		"confessional": return "Événement · Confessionnal"
		"votive": return "Événement · Trois cierges"
	return M.TYPES[room.kind]

static func snapshot(s: Dictionary) -> Dictionary:
	var world: Dictionary = s.world
	var path: Array = s.path
	var here: String = path.back()
	var step := path.size()-1
	var boss: String = M.E.group(world.boss).name
	var model := {"nodes":[],"edges":[],"boss_label":boss,"step":step,"total_steps":15,
		"legacy_mini":world.version < 3}
	if world.version >= 6: model.boss_id = world.boss
	var states := {}
	var ranks := M.horizon(world,here,s.facts,15-step)
	for id in world.rooms:
		var r: Dictionary = world.rooms[id]
		var distance: int = r.depth-step
		var reachable: bool = distance > 0 and distance <= ranks.size() and id in ranks[distance-1]
		if id == M.SECRET and id not in path and (not reachable or distance > VISIBLE_STEPS): continue
		var status := "closed"
		if id == here: status = "current"
		elif id in path: status = "visited"
		elif reachable:
			status = "available" if distance == 1 else "visible" if distance <= VISIBLE_STEPS else "fog"
		states[id] = status
		var x := 0.5
		if r.depth in range(1,15):
			x = 0.075+r.lane*0.85/6.0 if r.has("lane") else (0.31 if id.ends_with("a") else 0.69 if id.ends_with("b") else 0.5)
			x += (M.local_seed(world.seed.to_int(),"layout",id)%401-200)/10000.0
		var node := {"id":id,"rank":r.depth,"x":x,"state":status,"icon":"unknown","label":""}
		# Au quatrième rang, ni le nom d’une scène ni les indices de quête
		# ne doivent parvenir aux infobulles ou au lecteur d’écran.
		if reachable and distance == VISIBLE_STEPS and id != M.END:
			node.icon = ICONS.get(r.kind,r.kind)
			node.label = M.TYPES[r.kind]
		elif status not in ["fog","closed"] or id == M.END:
			node.icon = "start" if id == M.START else "secret" if id == M.SECRET else ICONS.get(r.kind,r.kind)
			node.label = caption(id,r,boss)
			if id == M.BELL and "appel_repondu" in s.facts:
				node.hint = "Une trace de corde sur la porte."
		node.make_read_only()
		model.nodes.append(node)
	for id in states:
		for dest in world.rooms[id].edges:
			if not states.has(dest): continue
			var status := "closed"
			if id in path and dest in path:
				status = "traveled"
			elif id == here:
				status = "available"
			elif states[id] in ["available","visible","fog"]:
				status = "fog" if states[dest] == "fog" else "visible"
			var edge := {"from":id,"to":dest,"state":status}
			edge.make_read_only()
			model.edges.append(edge)
	# Les deux cartes partagent la même légende publique. Un secret invisible
	# ne doit pas être révélé par sa présence dans la liste des symboles.
	var legend := LEGEND.duplicate()
	if not model.legacy_mini:
		legend.erase("miniboss")
	if states.has(M.SECRET) and world.rooms[M.SECRET].depth-step < VISIBLE_STEPS:
		legend.secret = "Sacristie"
	legend.make_read_only()
	model.legend = legend
	model.nodes.make_read_only()
	model.edges.make_read_only()
	model.make_read_only()
	return model
