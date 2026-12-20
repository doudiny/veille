extends "res://veille_visuals/battle_view.gd"

# Conserver le dessin, les poses et les acteurs du relais. La formation ne
# transforme que les appels de dessin du Guetteur, autour de ses pieds.
var lineup := []
var actor_id := ""
var impacts := []
var drawing_enemy := false
var origin := Vector2.ZERO
var zoom := 1.0

static func center(slot: int, count: int) -> float:
	return 928.0 if count == 1 else 436.0 + (slot + 0.5) * 828.0 / count

static func zone(slot: int, count: int) -> Rect2:
	var width := minf(244,828.0/count - 4)
	return Rect2(center(slot,count)-width/2,115,width,321)

func oval(x,y,w,h,col):
	if not lineup.is_empty() and x == 965 and y == 431:
		for unit in lineup:
			if unit.hp > 0:
				super.oval(center(unit.slot,lineup.size()),431,mini(94,385/lineup.size()),5,col)
		return
	super.oval(x,y,w,h,col)

func watcher():
	if lineup.is_empty():
		super.watcher()
		return
	var current := phase
	var now := time
	zoom = minf(0.68,2.65/lineup.size())
	for unit in lineup:
		var struck := impacts.any(func(h): return h.get("target_id") == unit.id)
		if unit.hp <= 0 and not (struck and current == "strike" and age < 0.41):
			continue
		phase = current if (current == "enemy" and actor_id == unit.id) or (current == "strike" and struck) else "ready"
		time = now + unit.slot * 0.79
		origin = Vector2(center(unit.slot,lineup.size()),432) - zoom * Vector2(966,434)
		draw_set_transform(origin,0,Vector2.ONE*zoom)
		drawing_enemy = true
		super.watcher()
		drawing_enemy = false
		draw_set_transform(Vector2.ZERO)
	phase = current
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

func ln(x,y,x2,y2,col,th):
	if not lineup.is_empty() and phase == "strike" and x2 == 1032 and y2 == 333:
		for unit in lineup:
			if impacts.any(func(h): return h.get("target_id") == unit.id):
				var shift := center(unit.slot,lineup.size()) - 980
				super.ln(x+shift,y+40,x2+shift,y2+40,col,th)
		return
	super.ln(x,y,x2,y2,col,th)

func actors():
	var separate := not lineup.is_empty() and not impacts.is_empty() and phase == "strike"
	var elapsed := popage
	if separate:
		popage = 1.0
	super.actors()
	if separate:
		popage = elapsed
		if elapsed < 0.83:
			for unit in lineup:
				var hits := impacts.filter(func(h): return h.get("target_id") == unit.id)
				if hits.is_empty():
					continue
				var amount := 0
				for impact in hits:
					amount += impact.hp_lost
				var crit := hits.any(func(h): return h.critical)
				var caption := "−%d" % amount + (" !" if crit else "")
				var x := center(unit.slot,lineup.size())
				var y := 294-elapsed*64
				txt(caption,x+2,y+2,29,ink)
				txt(caption,x,y,29,"#ffcf52" if crit else white)
