extends RefCounted

const FONT = preload("res://veille_visuals/Lora_700Bold.ttf")
const WAX := Color("ffca73")
const PAPER := Color("f0e5ca")
const DIM := Color("a6baba")
const PANEL := Color("101920")
var _legend: Button
var _overview: Button
var _home: Button

func _button(chart: Control, key: String, action: Callable) -> Button:
	var b := Button.new()
	b.name = key
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_override("font",FONT)
	b.add_theme_font_size_override("font_size",15)
	b.add_theme_color_override("font_color",WAX)
	for state in ["normal","hover","pressed","focus","hover_pressed"]:
		var box := StyleBoxFlat.new()
		box.bg_color = Color("203039") if state == "normal" else Color("30414a")
		box.border_color = Color("646452") if state == "normal" else WAX
		box.set_border_width_all(1)
		box.set_corner_radius_all(3)
		b.add_theme_stylebox_override(state,box)
	b.pressed.connect(action)
	chart.add_child(b)
	return b

func setup(chart) -> void:
	_legend = _button(chart,"ToggleLegend",chart.toggle_legend)
	_overview = _button(chart,"ToggleOverview",chart.toggle_zoom)
	_home = _button(chart,"Recenter",chart.recenter)

func layout(chart) -> void:
	_legend.text = "Légende    −" if chart.legend else "Légende    +"
	_overview.text = "Vue complète" if chart.zoom else "Agrandir"
	_home.text = "Recentrer sur moi"
	var x: float = chart.field+15.0
	_legend.position = Vector2(x,291 if chart.model.has("boss_id") else 147)
	_overview.position = Vector2(x,chart.size.y-91)
	_home.position = Vector2(x,chart.size.y-49)
	for b in [_legend,_overview,_home]:
		b.size = Vector2(218,35)

func _line(chart, title: String, baseline: float, px: int, tint: Color) -> void:
	var width: float = chart.size.x-chart.field-20
	px = mini(px,floori(width*px/maxf(1.0,FONT.get_string_size(title,0,-1,px).x)))
	chart.draw_string(FONT,Vector2(chart.field+10,baseline),title,HORIZONTAL_ALIGNMENT_CENTER,width,px,tint)

func paint(chart) -> void:
	var x: float = chart.field
	var h: float = chart.size.y
	var m: Dictionary = chart.model
	var border := Color("b5a17585")
	chart.draw_rect(Rect2(x,0,chart.size.x-x,h),PANEL)
	chart.draw_line(Vector2(x,0),Vector2(x,h),border)
	_line(chart,"L’ABBAYE",33,23,WAX)
	_line(chart,"Étape %02d   /   %02d" % [m.step,m.total_steps],62,17,PAPER)
	_line(chart,"Rencontre finale" if m.get("legacy_mini",false) else "Boss de l’abbaye",96,13,DIM)
	_line(chart,m.boss_label,123,17,PAPER)
	if chart.legend:
		var top := _legend.position.y+41.0
		var pitch := minf(32.0,(_overview.position.y-6.0-top) / maxi(1,m.legend.size()))
		var y := top + pitch*.5
		for key in m.legend:
			var tint := WAX if key == "boss" else PAPER
			chart._draw_symbol(key,Vector2(x+57,y),minf(25.0,pitch*.89),tint)
			chart.draw_string(FONT,Vector2(x+90,y+5),m.legend[key],HORIZONTAL_ALIGNMENT_LEFT,150,15,tint)
			y += pitch
	if chart.zoom and chart.camera.limit > 0:
		# La poignée suit la portion de carte visible sans masquer de sceau.
		var length := h - 48.0
		var thumb: float = length*h/(h+chart.camera.limit)
		var start: float = 24+(length-thumb)*(1-chart.camera.offset/chart.camera.limit)
		chart.draw_rect(Rect2(x-19,24,5,length),Color("071017bb"))
		chart.draw_rect(Rect2(x-18,start,3,thumb),Color("ddc088ca"))

func caption(chart, p: Vector2, title: String) -> void:
	if title.is_empty(): return
	var w := minf(chart.field-48,FONT.get_string_size(title,0,-1,16).x+32)
	var margin := 38.0 if chart.zoom else 23.0
	var y := p.y-margin-36 if p.y > margin+48 else p.y+margin
	var rect := Rect2(clampf(p.x-w*.5,12,chart.field-w-24),y,w,36)
	chart.draw_rect(rect,Color("0c1720f9"))
	chart.draw_rect(rect,WAX,false,1)
	chart.draw_string(FONT,rect.position+Vector2(0,24),title,HORIZONTAL_ALIGNMENT_CENTER,w,16,PAPER)
