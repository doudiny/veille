extends RefCounted

# Les frappes viennent du moteur. Les autres changements sont mesurés entre
# deux présentations, sans lancer une seconde résolution ni un jet.
const S = preload("res://src/statuses.gd")
const Watcher = preload("res://src/combat.gd").Data.WATCHER
var previous := {}
var queue := []

static func snapshot(fight) -> Dictionary:
	var rows := {S.PLAYER: {"hp":fight.hp, "block":fight.block, "states":fight.player_statuses.duplicate(true)}}
	if fight.group:
		for unit in fight.formation.units:
			rows[unit.id] = {"hp":unit.hp, "block":unit.block, "states":unit.statuses.duplicate(true)}
	else:
		rows[Watcher.id] = {"hp":fight.enemy_hp, "block":fight.enemy_block, "states":fight.enemy_statuses.duplicate(true)}
	return rows

static func center(view, id: String) -> Vector2:
	if id == S.PLAYER:
		return Vector2(286,431-132*view.HERO_HEIGHTS[view.race])
	for unit in view.lineup:
		if unit.id == id:
			var low: bool = unit.model in ["wax_child","pit_hound"]
			return Vector2(view.center(unit.slot,view.lineup.size()),375 if low else 345)
	return Vector2(953,335)

func schedule(view, id: String, effect: String, delay: float) -> void:
	queue.append({"kind":effect,"at":center(view,id),"side":-1.0 if id == S.PLAYER else 1.0,"delay":delay})

func capture(fight, view, enemy_attack: bool) -> void:
	var after := snapshot(fight)
	var absorbed := {}
	var hits := {}
	var hp_lost := {}
	var contact := .40 if not fight.resolved_hits.is_empty() else .18
	if enemy_attack: contact = .52
	for h in fight.visual_hits:
		var id: String = h.target_id
		var time: float = contact
		if h.kind == S.POISON: time = .04
		elif enemy_attack and h.kind in [S.CARD,S.RETALIATION]: time = 1.48
		time += mini(hits.get(id,0),5)*.066
		hits[id] = hits.get(id,0)+1
		hp_lost[id] = hp_lost.get(id,0)+h.hp_lost
		match h.kind:
			S.POISON: schedule(view,id,"poison",time)
			S.ENVIRONMENT,S.SACRIFICE: schedule(view,id,"debuff",time)
			S.SELF_LOSS: pass
			_:
				if h.get("critical",false): schedule(view,id,"critical",time)
				elif h.kind == S.CARD and view.show_mage: schedule(view,id,"magic",time)
				else: schedule(view,id,"slash",time)
		if h.absorbed > 0:
			absorbed[id] = absorbed.get(id,0)+h.absorbed
			var broken: bool = absorbed[id] >= previous.get(id,{}).get("block",0)
			schedule(view,id,"break" if broken else "block",time+.035)
		elif h.has("oath") or h.has("temporary"):
			schedule(view,id,"block",time+.035)
	for id in after:
		if not previous.has(id) or after[id].hp <= 0: continue
		var old: Dictionary = previous[id]
		var now: Dictionary = after[id]
		if now.hp > old.hp-hp_lost.get(id,0): schedule(view,id,"heal",contact)
		if now.block > old.block-absorbed.get(id,0): schedule(view,id,"shield",contact)
		for key in now.states:
			if now.states[key].value <= old.states.get(key,{}).get("value",0): continue
			if key in ["rage","poison"]: schedule(view,id,key,contact)
			elif S.catalog()[key].kind == "negative": schedule(view,id,"debuff",contact)
	previous = after

func advance(layer, delta: float) -> void:
	var retained := []
	for item in queue:
		item.delay -= delta
		if item.delay <= 0: layer.burst(item.kind,item.at,item.side)
		else: retained.append(item)
	queue = retained
