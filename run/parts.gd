extends RefCounted
## Tiny shared mesh library for the soft toy models and the course.

var _materials := {}
var _ball := SphereMesh.new()
var _cube := BoxMesh.new()
var _cylinder := CylinderMesh.new()
var _ring := TorusMesh.new()

func _init():
	_ball.radial_segments = 20
	_ball.rings = 12
	_cylinder.radial_segments = 24
	_cylinder.height = 1.0
	_ring.inner_radius = 0.84
	_ring.outer_radius = 1.0
	_ring.rings = 48
	_ring.ring_segments = 10

func material(color: String) -> StandardMaterial3D:
	if not _materials.has(color):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(color.trim_prefix("+"))
		mat.roughness = 0.45
		mat.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
		if color.begins_with("+"):
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_materials[color] = mat
	return _materials[color]

func piece(parent: Node3D, geometry: Mesh, at: Vector3, size: Vector3, color: String) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = geometry
	node.position = at
	node.scale = size
	node.material_override = material(color)
	parent.add_child(node)
	return node

func ball(parent, at, size, color) -> MeshInstance3D:
	return piece(parent,_ball,at,size,color)

func block(parent, at, size, color) -> MeshInstance3D:
	return piece(parent,_cube,at,size,color)

func disk(parent, at, size, color) -> MeshInstance3D:
	return piece(parent,_cylinder,at,size,color)

func ring(parent, at, size, color) -> MeshInstance3D:
	return piece(parent,_ring,at,size,color)
