extends "res://veille_visuals/battle_view.gd"

# Les zones et le décor suivent la même ligne de sol à toutes les résolutions.
const FIELD_SHIFT := 32
const DUEL_ZONE := Rect2(775,111+FIELD_SHIFT,409,326)

# Les adversaires historiques gardent le dessin du Guetteur.
var lineup := []
var actor_id := ""
var impacts := []
var drawing_enemy := false
var origin := Vector2.ZERO
var zoom := 1.0

const ENEMIES = {
	"bell_ringer": preload("res://veille_visuals/enemies/bell_ringer.tscn"),
	"ash_sister": preload("res://veille_visuals/enemies/ash_sister.tscn"),
	"bearer": preload("res://veille_visuals/enemies/bearer.tscn"),
	"drowned_ringer": preload("res://veille_visuals/enemies/drowned_ringer.tscn"),
}
const TrialActor = preload("res://veille_visuals/enemies/abbey_cycles.tscn")
# Assurer un intervalle entre la pointe des coiffes et l'intention pendant le mouvement.
const HEIGHT_LIMITS = {"bell_ringer":.62,"drowned_ringer":.64,"bearer":.65,
	"faceless_abbot":.62,"candle_widow":.62,
	"drowned_bell":.62,"faceless_brother":.62,"last_faithful":.62,
	"great_ringer":.63,"chain_monk":.65,"undertaker":.65,
	"choir_knight":.62,"headless_saint":.64,"name_devourer":.62,"dissonant_cantor":.63,
	"confessor":.62,"eraser":.64,"scribe":.64,"matron":.64}
# En formation serrée, laisser la place au museau, à la queue et à l’encensoir.
# La petite silhouette de cire garde sa taille de duel.
const WIDTHS = {"pit_hound":320.0,"ash_sister":270.0,"wax_child":166.0,
	"candle_widow":315.0,"candle_father":180.0,"candle_mother":180.0,"candle_child":150.0,
	"choir_knight":303.0,"headless_saint":309.0,"dissonant_cantor":292.0,"confessor":302.0}
const Cycles = preload("res://veille_visuals/enemies/abbey_cycles.gd")
var figures := {}
var played := {}
var action_seconds := 0.0
var delayed := {}
const WATCHER_FALL := .64
var watcher_falls := {}
var living_candles := {}
const CANDLES := ["candle_father","candle_mother","candle_child"]
var captions := Node2D.new()

const Arena = preload("res://src/combat_arena.gd")
var arena := preload("res://veille_visuals/arenas/arena_view.gd").new()
var arena_id: String:
	get: return arena.id
var arena_elite: bool:
	get: return arena.elite

func set_arena(room: Dictionary, encounter: String) -> void:
	var place := Arena.resolve(room, encounter)
	arena.select(place.id, place.elite)
	queue_redraw()

func stage() -> void:
	if arena.texture == null:
		super.stage()
		return
	# Le décor couvre la fenêtre. Les acteurs conservent le repère du duel.
	draw_set_transform(Vector2(0, -FIELD_SHIFT))
	arena.paint(self, time if motion else 0.0, Vector2(px, py) if motion else Vector2.ZERO)
	draw_set_transform(Vector2.ZERO)
	oval(286, 431, 110, 5, "#070d17bd")
	oval(965, 431, 150, 6, "#070d17bd")

func _ready() -> void:
	add_child(captions)
	captions.z_index = 2
	captions.draw.connect(_draw_impacts)

# Une reprise efface toute action en attente, même si les identifiants sont réutilisés.
func restore_lineup(units: Array) -> void:
	for figure in figures.values():
		figure.free()
	figures.clear()
	played.clear()
	delayed.clear()
	watcher_falls.clear()
	living_candles.clear()
	for unit in units:
		if unit.model in CANDLES and unit.hp > 0: living_candles[unit.id] = true
		if unit.hp <= 0: watcher_falls[unit.id] = 1.0
	action_seconds = 0.0
	lineup = units
	_refresh_slots()

func _refresh_slots() -> void:
	var current := {}
	for unit in lineup:
		var trial: bool = Cycles.CLIPS.has(unit.model)
		if not trial and not ENEMIES.has(unit.model):
			continue
		current[unit.id] = true
		var created := not figures.has(unit.id)
		if created:
			var figure = TrialActor.instantiate() if trial else ENEMIES[unit.model].instantiate()
			if trial:
				figure.configure(unit.model)
			add_child(figure)
			figure.set_process(false)
			figures[unit.id] = figure
			played[unit.id] = unit.action
		var actor = figures[unit.id]
		var place := placement(unit,lineup.size())
		actor.place(place.x,place.y)
		# Le décalage de respiration dépend de l’emplacement, y compris à la reprise.
		if created: actor.sync_state(unit)
		if unit.model in ["drowned_bell","faceless_brother"]:
			actor.event_state(unit.ai)
		if unit.model == "choir_knight":
			actor.stance = "guard" if unit.block > 0 else ""
		var factor: float = minf(actor.scale.y,HEIGHT_LIMITS.get(unit.model,1.0))
		if place.y >= 4 and WIDTHS.has(unit.model):
			factor = minf(HEIGHT_LIMITS.get(unit.model,.68),actor.targeting.size.x/WIDTHS[unit.model])
		if not is_equal_approx(actor.scale.y,factor):
			actor.scale = Vector2.ONE*factor
			actor.get_node("Intent").position.y = -232/actor.scale.y
	for id in figures.keys():
		if not current.has(id):
			figures[id].free()
			figures.erase(id)
			played.erase(id)

# Le compteur avance aussi pour les soins et les changements de posture.
# L’intention exécutée reste sur l’unité jusqu’à l’annonce du tour suivant.
func resolved_lineup(units: Array) -> void:
	action_seconds = 0.0
	lineup = units
	_refresh_slots()
	# Les emplacements restent stables après l’invocation. Une seule réaction
	# pour tous les cierges touchés par une même attaque de zone.
	var loss: bool = not lineup.is_empty() and lineup[0].model == "candle_widow" and _candles(lineup[0])
	for unit in lineup:
		var id: String = unit.id
		var struck := impacts.any(func(h): return h.get("target_id") == id)
		if not figures.has(id):
			# Le Guetteur est dessiné par le plateau. Dater sa chute au
			# contact, même si un autre adversaire agit juste après.
			if unit.hp <= 0 and not watcher_falls.has(id):
				var contact := (1.48 if not actor_id.is_empty() else .4) if struck else 0.0
				watcher_falls[id] = -contact / WATCHER_FALL
			continue
		var figure = figures[id]
		if delayed.has(id):
			figure.sync_state(unit)
		var acted: bool = unit.action > played[id]
		# Si sa propre action l’a achevé, laisser voir le geste avant la disparition.
		var last_gesture: bool = acted and not struck and unit.hp <= 0 and unit.ai.intent in ["combustion","scourge"]
		if struck:
			delayed[id] = "death" if unit.hp <= 0 else "hurt"
		else:
			delayed.erase(id)
			if unit.hp <= 0 and not last_gesture and figure.visible and figure.clip not in ["death","absorb"]:
				figure.play_action("death",Vector2.ZERO,0.46)
		if acted and (unit.hp > 0 or last_gesture):
			var key: String = unit.ai.intent
			var aim := Vector2(325,336)
			if unit.model in ["candle_father","candle_mother"]:
				aim = Vector2(unit_center(lineup[0],lineup.size()),337)
			elif key in ["rescue","mend","purify"]:
				var allies := lineup.filter(func(a): return a.id == unit.ai.target and a.hp > 0)
				if allies.is_empty():
					played[id] = unit.action
					continue
				aim = Vector2(unit_center(allies[0],lineup.size()),335)
			# Les transformations terminent leur mouvement avant l'intention suivante.
			var duration := 1.08 if actor_id == id else .96 if key in ["free","cracked","command","mourn","rip","imitate","extinguish","missing_page","last_grief","light"] else .72
			if figure.play_action(key,aim,duration):
				action_seconds = maxf(action_seconds,duration)
		played[id] = unit.action
	if loss:
		var widow_id: String = lineup[0].id
		if impacts.is_empty():
			figures[widow_id].play_action("loss",Vector2.ZERO,.4)
		else:
			delayed[widow_id] = "loss"
	captions.queue_redraw()

func _candles(widow: Dictionary) -> bool:
	var mourning: bool = widow.ai.intent == "last_grief" and widow.action > played.get(widow.id,0)
	var lost := false
	var heart := Vector2(unit_center(widow,lineup.size()),337)
	for unit in lineup:
		if unit.model not in CANDLES or not figures.has(unit.id): continue
		if unit.hp > 0 and not living_candles.has(unit.id):
			living_candles[unit.id] = true
			figures[unit.id].play_action("appear",heart,.82)
		elif unit.hp == 0 and living_candles.erase(unit.id):
			if mourning:
				figures[unit.id].play_action("absorb",heart,.85)
			elif widow.hp > 0:
				lost = true
	return lost and figures.has(widow.id)

func _process(delta):
	super._process(delta)
	for id in watcher_falls:
		watcher_falls[id] = minf(1.0,watcher_falls[id]+minf(delta,.1)*speed/WATCHER_FALL)
	if phase == "strike" and hit and not delayed.is_empty():
		for id in delayed:
			if figures.has(id):
				figures[id].play_action(delayed[id],Vector2.ZERO,0.4)
		delayed.clear()
	for unit in lineup:
		if not figures.has(unit.id): continue
		var figure = figures[unit.id]
		var fading: bool = unit.hp <= 0 and figure.clip in ["combustion","scourge"]
		figure.motion = motion
		figure._process(minf(delta,0.1)*speed)
		if fading:
			if figure.clip.is_empty():
				figure.hide()
			else:
				figure.modulate.a = 1.0-smoothstep(.55,.95,figure.u)
	captions.queue_redraw()

# (colonne, nombre de colonnes) à l'écran. La Veuve agit en premier
# mais garde la dernière colonne, même avant d'allumer les trois cierges.
static func placement(unit: Dictionary, count: int) -> Vector2i:
	if unit.model == "candle_widow":
		return Vector2i(CANDLES.size(),CANDLES.size()+1)
	var candle := CANDLES.find(unit.model)
	if candle >= 0:
		return Vector2i(candle,CANDLES.size()+1)
	return Vector2i(unit.slot,count)

static func unit_center(unit: Dictionary, count: int) -> float:
	var place := placement(unit,count)
	return center(place.x,place.y)

static func unit_zone(unit: Dictionary, count: int) -> Rect2:
	var place := placement(unit,count)
	return zone(place.x,place.y)

static func center(slot: int, count: int) -> float:
	return 928.0 if count == 1 else 436.0 + (slot + 0.5) * 828.0 / count

static func zone(slot: int, count: int) -> Rect2:
	var width := minf(244,828.0/count - 4)
	return Rect2(center(slot,count)-width/2,115+FIELD_SHIFT,width,321)

func oval(x,y,w,h,col):
	if not lineup.is_empty() and x == 965 and y == 431:
		for unit in lineup:
			if unit.hp > 0:
				var radius := 42 if unit.model == "wax_child" else mini(94,385/lineup.size())
				super.oval(unit_center(unit,lineup.size()),431,radius,5,col)
		return
	super.oval(x,y,w,h,col)

func show_watcher(_id: String) -> bool:
	return true

func watcher():
	if lineup.is_empty():
		super.watcher()
		return
	var current := phase
	var elapsed := age
	var now := time
	zoom = minf(0.68,2.65/lineup.size())
	for unit in lineup:
		if figures.has(unit.id) or not show_watcher(unit.id):
			continue
		var struck := impacts.any(func(h): return h.get("target_id") == unit.id)
		var fall: float = watcher_falls.get(unit.id,1.0 if unit.hp <= 0 else -1.0)
		if fall >= 1.0: continue
		age = elapsed
		phase = current if (current == "enemy" and actor_id == unit.id) or (current == "strike" and struck) else "ready"
		if fall >= 0.0:
			phase = "won"
			age = fall
		time = now + unit.slot * 0.79
		origin = Vector2(unit_center(unit,lineup.size()),432) - zoom * Vector2(966,434)
		draw_set_transform(origin,0,Vector2.ONE*zoom)
		drawing_enemy = true
		super.watcher()
		drawing_enemy = false
		draw_set_transform(Vector2.ZERO)
	phase = current
	age = elapsed
	time = now

# Le projectile doit rejoindre le joueur dans le repère du plateau.
func glow(x,y,r,col):
	if drawing_enemy and r == 37:
		var progress := smoothstep(0.28,0.52,age)
		var goal := (origin + zoom * Vector2(x,y)) + progress*(Vector2(325,336)*(1-zoom)-origin)
		draw_set_transform(Vector2.ZERO)
		super.glow(goal.x,goal.y,r,col)
		super.dot(goal.x,goal.y,6,"#fff7b0")
		draw_set_transform(origin,0,Vector2.ONE*zoom)
		return
	super.glow(x,y,r,col)

func dot(x,y,r,col):
	if not drawing_enemy:
		super.dot(x,y,r,col)

func actors():
	var separate := not lineup.is_empty() and not impacts.is_empty() and phase == "strike"
	var elapsed := popage
	if separate:
		popage = 1.0
	super.actors()
	if separate:
		popage = elapsed

# Le texte de dégâts doit passer devant les scènes enfants.
func _draw_impacts() -> void:
	var elapsed := popage
	if phase == "strike" and not lineup.is_empty() and elapsed < 0.83:
		for unit in lineup:
			var hits := impacts.filter(func(h): return h.get("target_id") == unit.id)
			if hits.is_empty():
				continue
			var amount := 0
			for impact in hits:
				amount += impact.hp_lost
			var crit := hits.any(func(h): return h.critical)
			var caption := "−%d" % amount + (" !" if crit else "")
			var x := unit_center(unit,lineup.size())
			var y := 294-elapsed*64
			_label(caption,x+2,y+2,29,ink)
			_label(caption,x,y,29,"#ffcf52" if crit else white)
			if hits.size() > 1:
				var count := "%d coups" % hits.size()
				_label(count,x+1,y+22,16,ink)
				_label(count,x,y+21,16,white)

func _label(s,x,y,fs,col):
	var w = face.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x
	captions.draw_string(face,Vector2(round(x-w/2),round(y)),s,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,Color(col))
