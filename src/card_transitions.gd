extends RefCounted

const Flight = preload("res://src/card_flight.gd")
const DRAW_INTERVAL := 0.05
const SCALE := Vector2(0.14,0.14)
const SIZE := Vector2(148,160)

# Les causes restent ordonnées, même si une carte est défaussée, remélangée
# puis piochée par le même geste. Les départs indépendants sont simultanés.
static func play(fan, events: Array, memory: Dictionary, new_turn: bool) -> void:
	var piles: Dictionary = fan.pile_centers()
	var ready := {}
	var next_draw := 0.0
	for event in events:
		var kind: String = event.kind
		if not Flight.DURATIONS.has(kind): continue
		var card: int = event.card
		var delay: float = ready.get(card,0.0)
		var route: Dictionary
		match kind:
			"shuffle":
				for id in event.cards: delay = maxf(delay,ready.get(id,0.0))
				route = _route(piles.discard,piles.draw)
			"draw":
				if not fan.awaiting_draw(card): continue
				delay = maxf(delay,next_draw)
				next_draw = delay + (0.0 if fan.reduced else DRAW_INTERVAL)
				var slot: Dictionary = fan.landing(card)
				route = _route(piles[event.source],slot.center)
				route.size = slot.size
				route.model = slot.model
				route.scale = Vector2.ONE*0.36
				route.to_scale = Vector2.ONE
				route.angle = -0.24
				route.to_angle = slot.angle
			_:
				if fan._slots.has(card) and not fan.awaiting_draw(card): continue
				var target: Vector2 = fan.ring_slots.get(card,fan.ring_center) if kind == "cast" else piles[kind]
				route = _departure(fan,event,memory,target)
		if route.is_empty(): continue
		route.delay = delay
		var flight := Flight.new()
		fan.add_child(flight)
		flight.configure(event,route,fan.reduced,fan.glyph_painter)
		if kind == "draw": fan.track_draw(card,flight)
		var finish := delay+flight.duration
		# La main précédente s'éloigne en une vague avant la pioche du tour.
		# En cours de tour, seule une vraie dépendance retarde une carte.
		if new_turn and kind == "discard" and event.source == "hand":
			next_draw = maxf(next_draw,finish)
		if kind == "shuffle":
			for id in event.cards: ready[id] = finish
		else:
			ready[card] = finish

static func _route(start: Vector2, end: Vector2) -> Dictionary:
	return {"start":start,"end":end,"angle":0.0,"to_angle":0.22,"scale":Vector2.ONE,
		"to_scale":SCALE,"size":SIZE,"model":{}}

static func _departure(fan, event: Dictionary, memory: Dictionary, target: Vector2) -> Dictionary:
	var old: Dictionary = memory.get("cards",{}).get(event.card,{})
	if old.is_empty(): old = memory.get("hidden",{}).get(event.card,{})
	if event.source == "ring":
		var origin: Vector2 = memory.get("ring_slots",{}).get(event.card,memory.get("ring_center",fan.ring_center))
		var route := _route(origin if origin != Vector2.ZERO else fan.ring_center,target)
		route.model = memory.get("spell_views",{}).get(event.card,old.get("model",{}))
		route.scale = Vector2.ONE*0.42
		return route
	if old.is_empty(): return {}
	if old.get("pending",false) and event.kind == "discard" and event.source == "hand": return {}
	var route := _route(old.screen_center,target)
	route.angle = old.angle
	route.size = old.size
	route.scale = old.scale
	route.model = old.model
	if event.kind == "cast": route.to_angle = -0.26
	return route
