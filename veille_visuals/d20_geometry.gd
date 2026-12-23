extends RefCounted
## Le repère local de chaque triangle sert aussi à présenter sa face à la caméra.
const T := 1.61803398875
const VERTICES := [
	Vector3(-1,T,0),Vector3(1,T,0),Vector3(-1,-T,0),Vector3(1,-T,0),
	Vector3(0,-1,T),Vector3(0,1,T),Vector3(0,-1,-T),Vector3(0,1,-T),
	Vector3(T,0,-1),Vector3(T,0,1),Vector3(-T,0,-1),Vector3(-T,0,1)
]
const FACETS := [
	[0,11,5],[0,5,1],[0,1,7],[0,7,10],[0,10,11],
	[1,5,9],[5,11,4],[11,10,2],[10,7,6],[7,1,8],
	[3,9,4],[3,4,2],[3,2,6],[3,6,8],[3,8,9],
	[4,9,5],[2,4,11],[6,2,10],[8,6,7],[9,8,1]
]
# Deux faces opposées totalisent 21. Chacune possède sa gravure définitive.
const NUMBERS := [20,2,15,5,14,12,8,4,11,3,16,6,19,1,7,10,18,9,13,17]
# Distance au centre et relief du sertissage, en unités de rayon.
const PROFILE := [
	Vector2(1,0),Vector2(.974,.007),Vector2(.948,.008),
	Vector2(.923,-.003),Vector2(.863,.006),Vector2(.842,.006)
]

static var _mesh: ArrayMesh
static var _poses: Array[Basis] = []

static func face_pose(number: int) -> Basis:
	return _poses[NUMBERS.find(number)]

static func build() -> ArrayMesh:
	if _mesh: return _mesh
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in FACETS.size():
		var triangle: Array = FACETS[i]
		var a: Vector3 = VERTICES[triangle[0]].normalized()
		var b: Vector3 = VERTICES[triangle[1]].normalized()
		var c: Vector3 = VERTICES[triangle[2]].normalized()
		var center := (a+b+c)/3.0
		var normal := center.normalized()
		var up := (a-center).normalized()
		var axes := Basis(up.cross(normal),up,normal)
		_poses.append(axes.transposed())
		surface.set_uv2(Vector2(NUMBERS[i],0))
		var outer := [a,b,c]
		for j in range(1,PROFILE.size()):
			var profile: Vector2 = PROFILE[j]
			var inner: Array[Vector3] = []
			for point: Vector3 in [a,b,c]:
				inner.append(center+(point-center)*profile.x+normal*profile.y)
			for k in 3:
				var next := (k+1)%3
				_triangle(surface,axes,outer[k],outer[next],inner[k])
				_triangle(surface,axes,inner[k],outer[next],inner[next])
			outer = inner
		_triangle(surface,axes,outer[0],outer[1],outer[2])
	surface.index()
	_mesh = surface.commit()
	return _mesh

static func _triangle(surface: SurfaceTool, axes: Basis, a: Vector3, b: Vector3, c: Vector3) -> void:
	surface.set_normal((b-a).cross(c-a).normalized())
	for point: Vector3 in [a,c,b]:
		# La largeur d’une face vaut une unité dans la texture, sommet vers le haut.
		var local := axes.transposed()*point
		surface.set_uv(Vector2(local.x,local.y)*.9510565163)
		surface.add_vertex(point)
