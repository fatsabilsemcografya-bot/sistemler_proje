extends Node3D
## A Y-shaped antibody. It follows the bend of the vessel and leans towards nearby microbes.
const SPEED := 26.0
const REACH := 32.0
const FRIEND_REACH := 11.0
var course
var distance: float
var lateral: float
var left := REACH

func build(track, from: float, side: float, height: float):
	course = track
	distance = from
	lateral = side
	position = course.point(side,height,from)
	course.art.block(self,Vector3(0,-0.16,0),Vector3(0.13,0.34,0.13),"+fff6a8")
	for s in [-1,1]:
		course.art.block(self,Vector3(s*0.13,0.12,0),Vector3(0.12,0.36,0.12),"+7dfff0").rotation.z = -s*0.7

## Returns the microbe it hit. Frees itself on a hit, on a solid obstacle or out of range.
func fly(dt: float) -> Node3D:
	var step := SPEED*dt
	distance += step
	left -= step
	var aim: Node3D = null
	for microbe in course.microbes():
		var ahead: float = -microbe.position.z-distance
		var reach := 2.0 if microbe is AnimatableBody3D else 1.05
		var off: float = microbe.position.x-course.center(-microbe.position.z)-lateral
		if absf(ahead) < 0.75 and absf(off) < reach:
			queue_free()
			return microbe
		if ahead > 0 and ahead < 18.0 and absf(off) < 2.0 and (aim == null or microbe.position.z > aim.position.z):
			aim = microbe
	if aim != null:
		lateral = move_toward(lateral,aim.position.x-course.center(-aim.position.z),dt*5.0)
	position = course.point(lateral,lerpf(position.y,1.0,minf(1,dt*4)),distance)
	rotation.z += dt*9
	if left <= 0 or distance > course.finish or course.stops_shot(lateral,distance):
		queue_free()
	return null
