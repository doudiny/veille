extends Control
## Le gain est déjà acquis. La copie volante ne fait que rejoindre sa gravure.
const Art = preload("res://veille_visuals/relics/relic_art.gd")
const DURATION := .45
var source: Vector2
var target: Control
var icon := Art.new()
var flare := 0.0

func play(id: String, global_source: Vector2, destination: Control) -> void:
	name = "ArtifactFlight"
	z_index = 11
	mouse_filter = MOUSE_FILTER_IGNORE
	icon.relic_id = id
	add_child(icon)
	target = destination
	target.hide()
	source = get_parent().get_global_transform().affine_inverse()*global_source
	_pose(0)
	var tween := create_tween()
	tween.tween_method(_pose,0.0,1.0,DURATION)
	tween.tween_callback(queue_free)

func _pose(progress: float) -> void:
	var local: Transform2D = get_parent().get_global_transform().affine_inverse()
	var end := local*target.get_global_rect().get_center()
	var distance := end-source
	var rising := smoothstep(0.0,.15,progress)
	var travel := smoothstep(.15,.80,progress)
	var bounce := clampf((progress-.80)/.20,0,1)
	# L’arc s’incline même pour un trajet vertical. Son sommet reste dans l’écran.
	var normal := distance.orthogonal().normalized()
	if normal.y > 0: normal = -normal
	var bounds := local*get_viewport_rect().grow(-48)
	var control := source.lerp(end,.5)+normal*minf(154,distance.length()*.44)
	control = control.clamp(bounds.position,bounds.end)
	var center := source.lerp(control,travel).lerp(control.lerp(end,travel),travel)
	flare = sin(bounce*PI)
	var width := lerpf(78+10*rising,target.size.x,travel)*(1+.13*flare)
	size = Vector2.ONE*width
	position = center-size*.5
	icon.size = size
	queue_redraw()

func _draw() -> void:
	var center := size*.5
	var r := size.x*.5
	var gold := Color("ffca6c")
	for i in 4:
		draw_circle(center,r*(.8+.12*i),Color(gold,.05+.10*flare))
	for i in 8:
		var v := Vector2.from_angle(i*TAU/8.0)
		draw_line(center+v*r*.96,center+v*r*(1.17+.24*flare),Color(gold,.52+.48*flare),1.5,true)

func _exit_tree() -> void:
	if is_instance_valid(target):
		target.show()
