extends Node3D
## A microbe that walks along the road from its far end towards the runner.
const Parts = preload("res://run/parts.gd")
const RADIUS := 0.72
const LANES := [-2.2,0.0,2.2]
var art := Parts.new()
var body := Node3D.new()
var course
var speed: float
var distance := 0.0
var travelled := 0.0
var lane := 0
var sway := 0.0
var active := false

func build(track, virus: bool):
	course = track
	speed = 2.4+course.level*0.1
	add_child(body)
	if virus:
		art.ball(body,Vector3.ZERO,Vector3.ONE*1.3,"7a2fc4")
		for i in 18:
			var y := 1.0-2.0*(i+0.5)/18
			var a := i*2.4
			var dir := Vector3(cos(a)*sqrt(1-y*y),y,sin(a)*sqrt(1-y*y))
			art.ball(body,dir*0.72,Vector3.ONE*0.24,"ff7ad1")
	else:
		art.ball(body,Vector3.ZERO,Vector3(1.42,1.3,1.3),"4f9d2f")
		for i in 14:
			var a := i*TAU/14
			art.disk(body,Vector3(0.5*(1 if i%2 else -1),cos(a)*0.66,sin(a)*0.66),Vector3(0.1,0.3,0.1),"86d13f").rotation.x = a
	# The face stays towards the runner while the body rolls.
	for side in [-1,1]:
		art.ball(self,Vector3(side*0.24,0.12,0.6),Vector3(0.31,0.35,0.2),"fffbe6")
		art.ball(self,Vector3(side*0.2,0.09,0.7),Vector3(0.13,0.17,0.08),"291632")
		art.block(self,Vector3(side*0.24,0.35,0.68),Vector3(0.36,0.08,0.07),"291632").rotation.z = side*0.45
	rest()

func rest():
	active = false
	hide()

func launch(start: float, new_lane: int):
	distance = start
	travelled = 0
	lane = new_lane
	sway = randf_range(-0.6,0.6)
	active = true
	place()
	show()

func advance(dt: float, runner: float):
	if not active:
		return
	distance -= speed*dt
	travelled += speed*dt
	body.rotation.x += speed*dt/RADIUS
	if distance < runner-3.0:
		rest()
		return
	place()

func place():
	var x: float = LANES[lane]+sway*sin(travelled*0.7)
	var y := RADIUS
	for spec in course.track:
		var gap := absf(distance-spec[0])
		if gap > 4.0:
			continue
		# Take the open side of plaque and the middle of a valve.
		if spec[1] in [-1,1,course.VALVE]:
			var way: float = 0.0 if spec[1]==course.VALVE else spec[1]*2.79
			x = lerpf(x,way,1-smoothstep(1.0,4.0,gap))
		elif spec[1] == 0 and course.clots.is_empty():
			# Hop over low obstacles.
			y += 1.15*(1-smoothstep(0.6,2.2,gap))
	if course.stage < course.FIRST_VESSEL:
		# Slip past sliding walls on their open side.
		for wall in course.moving_walls:
			var gap := absf(distance+wall.position.z)
			var shift: float = wall.position.x-course.center(-wall.position.z)
			x = lerpf(x,-clampf(shift*3.0,-1,1)*2.9,1-smoothstep(1.0,4.0,gap))
	for clot in course.clots:
		var top: float = clot.position.y+clot.get_meta("height")*0.5
		y += maxf(0,top)*(1-smoothstep(0.6,2.2,absf(distance+clot.position.z)))
	position = course.point(x,y,distance)

func touches(player: Vector3) -> bool:
	if not active:
		return false
	# Closest point on the runner's upright body, slightly smaller than it looks.
	var near := Vector3(player.x,clampf(position.y,player.y+0.35,player.y+1.25),player.z)
	return near.distance_to(position) < RADIUS+0.26
