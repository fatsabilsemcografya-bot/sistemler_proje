extends Node3D
## The rest of the team runs behind the leader and repeats the leader's path, jumps included.
const Mascot = preload("res://run/mascot.gd")
const SIZE := 0.56
# Sideways offset and distance behind the leader.
const PLACES = [[-1.0,1.15],[1.0,1.15],[-1.75,1.85],[1.75,1.85],[-0.6,2.1],[0.6,2.1]]
var course
var members: Array[Node3D] = []
var trail: Array[Vector3] = []

func build(track, foods: Array, kind: int, badges: Array):
	course = track
	for i in mini(foods.size(),PLACES.size()):
		var friend := Mascot.new()
		add_child(friend)
		friend.scale = Vector3.ONE*SIZE
		friend.idle = i*0.7
		friend.stride = i*1.3
		friend.build(foods[i] if kind<0 else kind)
		if kind >= 0:
			# Transformed teammates keep the picture of the food they started as.
			var badge := Sprite3D.new()
			badge.texture = badges[i]
			badge.pixel_size = 0.0027
			badge.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			badge.position.y = 2.25
			friend.add_child(badge)
		members.append(friend)
	reset(0.0)

func oxygenate(rich: bool):
	for friend in members:
		friend.oxygenate(rich)

func reset(distance: float):
	# Points are (offset from the road centre, height, distance).
	trail.clear()
	follow(0.0,Vector3(course.center(distance),0,-distance),distance)

func sample(d: float) -> Vector3:
	for i in range(trail.size()-1,-1,-1):
		if trail[i].z <= d:
			if i == trail.size()-1:
				return trail[i]
			return trail[i].lerp(trail[i+1],inverse_lerp(trail[i].z,trail[i+1].z,d))
	return trail[0] if not trail.is_empty() else Vector3.ZERO

func follow(dt: float, leader: Vector3, distance: float):
	while not trail.is_empty() and trail.back().z >= distance-0.02:
		trail.pop_back()
	trail.append(Vector3(leader.x-course.center(distance),leader.y,distance))
	while trail.size()>2 and trail[1].z < distance-4.0:
		trail.pop_front()
	for i in members.size():
		var friend := members[i]
		var d: float = distance-PLACES[i][1]
		var past := sample(d)
		var limit: float = course.HALF_WIDTH-0.45
		var x := clampf(past.x+PLACES[i][0],-limit,limit)
		var goal: Vector3 = course.point(x,past.y,d)
		var before := friend.position
		if dt == 0:
			friend.position = goal
			continue
		friend.position = Vector3(lerpf(before.x,goal.x,1-exp(-12*dt)),goal.y,goal.z)
		friend.animate(dt,(friend.position-before)/dt,past.y<0.12)
