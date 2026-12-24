extends RefCounted

# Toutes les vues emploient les mêmes coordonnées logiques, mesurées depuis
# le haut du champ. Le défilement vers le sommet augmente offset.
const SCALE := 3.0
const TOP := 56.0
const BOTTOM := 32.0

var gap := 0.0
var offset := 0.0
var limit := 0.0
var _base := 0.0
var _home := 0.0

func configure(view_height: float, total_steps: int, current_step: int, zoom: bool) -> void:
	var span := maxf(0.0,view_height-TOP-BOTTOM)
	var scale := SCALE if zoom else 1.0
	gap = span*scale/maxi(1,total_steps)
	# Le cadrage complet garde la place du titre au sommet. La carte
	# rapprochée répartit cette marge de part et d’autre des grands sceaux.
	_base = view_height - ((TOP+BOTTOM)*0.5 if zoom else BOTTOM)
	limit = span*(scale-1.0)
	_home = clampf(view_height*0.75+current_step*gap-_base,0.0,limit)
	center()

func center() -> void:
	offset = _home

func scroll_by(delta: float) -> void:
	offset = clampf(offset+delta,0.0,limit)

func y(rank: int) -> float:
	return _base+offset-rank*gap
