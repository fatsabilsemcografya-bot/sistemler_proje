extends Node3D
## The rest of the chosen food team hops behind the runner. In the bloodstream its members
## jump in front of microbes, one friend for each attack.
const Mascot = preload("res://run/mascot.gd")
const SIZE := 0.42
const PER_ROW := 7
const TRAIL_STEP := 0.25
# Each food is merged into one low-poly mesh, so fourteen friends cost fourteen draws.
static var baked := {}
var course
var members: Array[MeshInstance3D] = []
var foods: Array = []
var trail := {}
var clock := 0.0

func build(track, chosen_foods: Array):
	course = track
	foods = chosen_foods.duplicate()
	for food in foods:
		var friend := MeshInstance3D.new()
		friend.mesh = bake(food)
		friend.scale = Vector3.ONE*SIZE
		add_child(friend)
		members.append(friend)
	follow(0.0,0.0,0.0,0.0)
	for i in members.size():
		members[i].position = spot(i,0.0,0.0)

static func bake(food: int) -> ArrayMesh:
	if baked.has(food):
		return baked[food]
	var model := Mascot.new()
	model.art._ball.radial_segments = 12
	model.art._ball.rings = 7
	model.art._ring.rings = 20
	model.art._ring.ring_segments = 6
	model.art._cylinder.radial_segments = 12
	model.build(food)
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	for piece in model.find_children("*","MeshInstance3D",true,false):
		var place := Transform3D.IDENTITY
		var node: Node = piece
		while node != model:
			place = node.transform*place
			node = node.get_parent()
		var data: Array = piece.mesh.surface_get_arrays(0)
		var base := vertices.size()
		vertices.append_array(place*data[Mesh.ARRAY_VERTEX])
		var turn := place.basis.inverse().transposed()
		for n in data[Mesh.ARRAY_NORMAL]:
			normals.append((turn*n).normalized())
		var tint := PackedColorArray()
		tint.resize(data[Mesh.ARRAY_VERTEX].size())
		tint.fill(piece.material_override.albedo_color)
		colors.append_array(tint)
		for k in data[Mesh.ARRAY_INDEX]:
			indices.append(base+k)
	model.free()
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.roughness = 0.45
	mesh.surface_set_material(0,mat)
	baked[food] = mesh
	return mesh

func spot(i: int, distance: float, hop: float) -> Vector3:
	var row := i/PER_ROW
	var in_row := mini(PER_ROW,members.size()-row*PER_ROW)
	var d := distance-1.3-row*0.8
	# Friends retrace the runner's own line through every opening.
	var side: float = trail.get(roundi(d/TRAIL_STEP),0.0)
	var half := (in_row-1)*0.5*0.84
	side = clampf(side,half-3.8,3.8-half)+(i%PER_ROW)*0.84-half
	var y := hop
	for spec in course.track:
		if spec[1] == 0:
			y += 1.35*(1-smoothstep(0.3,1.7,absf(d-spec[0])))
	return course.point(side,y,d)

func follow(dt: float, distance: float, side: float, speed: float):
	clock += dt
	trail[roundi(distance/TRAIL_STEP)] = side
	var moving := absf(speed) > 0.3
	for i in members.size():
		var friend := members[i]
		var beat := absf(sin(clock*(8.5 if moving else 2.6)+i*1.7))
		var goal := spot(i,distance,beat*(0.24 if moving else 0.05))
		var x := lerpf(friend.position.x,goal.x,1-exp(-9.0*dt))
		friend.position = Vector3(x,goal.y,goal.z)
		# Run forwards or backwards with the runner and look at the player while waiting.
		var facing := PI if moving and speed < 0 else 0.0
		friend.rotation.y = lerp_angle(friend.rotation.y,facing,1-exp(-10.0*dt))
		friend.rotation.z = 0.1*sin(clock*8.5+i*1.7) if moving else 0.0

## One friend leaps at the attacker. Returns the food that was lost.
func sacrifice(target: Vector3) -> int:
	var friend: MeshInstance3D = members.pop_front()
	var food: int = foods.pop_front()
	var leap := friend.create_tween()
	leap.tween_property(friend,"position",target,0.09)
	leap.tween_property(friend,"position",target+Vector3(randf_range(-1.6,1.6),2.6,-0.8),0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	leap.parallel().tween_property(friend,"rotation",Vector3(5.0,2.0,4.0),0.5)
	leap.parallel().tween_property(friend,"scale",Vector3.ONE*0.02,0.5).set_ease(Tween.EASE_IN)
	leap.tween_callback(friend.queue_free)
	return food
