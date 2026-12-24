extends Node3D
## A clot ball or virus that comes towards the runner between two obstacles, again and again.
const Parts = preload("res://run/parts.gd")
const RADIUS := 0.72
const LANES := [-2.2,0.0,2.2]
const WARNING := 0.55
var art := Parts.new()
var body := Node3D.new()
var course
var from: float
var until: float
var speed: float
var distance: float
var age := 0.0
var lane := 0
var twin
var start: float
var entry := Vector2.ZERO
var sway := 0.0
var active := false

func build(track, first: float, end: float, virus: bool):
	course = track
	from = first
	until = end
	speed = 3.2+course.level*0.15
	add_child(body)
	if virus:
		art.ball(body,Vector3.ZERO,Vector3.ONE*1.3,"7a2fc4")
		for i in 18:
			var y := 1.0-2.0*(i+0.5)/18
			var a := i*2.4
			var dir := Vector3(cos(a)*sqrt(1-y*y),y,sin(a)*sqrt(1-y*y))
			art.ball(body,dir*0.72,Vector3.ONE*0.24,"ff7ad1")
	else:
		art.ball(body,Vector3.ZERO,Vector3.ONE*1.36,"8b1630")
		for i in 3:
			var band := art.ring(body,Vector3.ZERO,Vector3(0.71,0.5,0.71),"+ffe2b8")
			band.rotation = Vector3(i*1.1,0,i*0.9)
	# The face stays towards the runner while the body rolls.
	for side in [-1,1]:
		art.ball(self,Vector3(side*0.24,0.12,0.6),Vector3(0.31,0.35,0.2),"fffbe6")
		art.ball(self,Vector3(side*0.2,0.09,0.7),Vector3(0.13,0.17,0.08),"291632")
		art.block(self,Vector3(side*0.24,0.35,0.68),Vector3(0.36,0.08,0.07),"291632").rotation.z = side*0.45
	restart()

func restart():
	# Every attack starts somewhere else: another depth, lane and wall or the ceiling.
	start = from-randf_range(0,0.35)*(from-until)
	distance = start
	entry = [Vector2(-4.6,2.4),Vector2(4.6,2.4),Vector2(0,5.2),Vector2(-3.6,4.4),Vector2(3.6,4.4)].pick_random()
	sway = randf_range(-0.6,0.6)
	age = 0
	active = false
	hide()
	lane = (lane+randi_range(1,2))%3
	# A pair always leaves one free lane.
	if twin != null:
		sway = 0
		if twin.lane == lane:
			lane = (lane+randi_range(1,2))%3

func advance(dt: float, runner: float):
	# Wake up when the runner gets close. Never appear right in front of them.
	if age == 0 and (runner < until-7.0 or runner > start-4.5):
		return
	if age > 0 and (distance <= until or distance < runner-3.0):
		restart()
		return
	age += dt
	show()
	scale = Vector3.ONE*clampf(age/WARNING,0.05,1.0)
	active = age >= WARNING
	if active:
		distance -= speed*dt
		body.rotation.x += speed*dt/RADIUS
	# Drop in from the vessel wall, then roll along the lane. Single ones also weave.
	var landed := smoothstep(0.0,WARNING,age)
	var x: float = LANES[lane]+sway*sin((start-distance)*1.1)
	position = course.point(lerpf(entry.x,x,landed),lerpf(entry.y,RADIUS,landed),distance)

func touches(player: Vector3) -> bool:
	if not active:
		return false
	# Closest point on the runner's upright body, slightly smaller than it looks.
	var near := Vector3(player.x,clampf(position.y,player.y+0.35,player.y+1.25),player.z)
	return near.distance_to(position) < RADIUS+0.26
