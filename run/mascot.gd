extends Node3D
## Local +Z is the face. Each model shares the same foot and hand rig.
const Parts = preload("res://run/parts.gd")
const INK = "291632"
const CREAM = "fff6dc"
const RED_CELL = 15
const DROP = 16
const WHITE_CELL = 17
const SIGNAL = 18
# Oxygen-poor blood is dark red, never blue.
const BLOOD = ["92203f","f5263a"]
var cell_parts: Array[MeshInstance3D] = []
var art := Parts.new()
var torso := Node3D.new()
var arms: Array[Node3D] = []
var legs: Array[Node3D] = []
var stride := 0.0
var idle := 0.0

func build(food: int):
	add_child(torso)
	torso.position.y = 0.91
	var front := 0.50
	var face_y := 0.0
	match food:
		0: # Apple
			for side in [-1,1]:
				part(side*0.19,0,0,0.85,1.09,1.02,"f22c46").rotation.z = -side*0.18
			part(0,0.59,0,0.09,0.42,0.09,"763d23").rotation.z = -0.18
			part(0.22,0.68,0,0.48,0.21,0.24,"77d833").rotation.z = 0.48
		1: # Bread with a rounded crust
			for layer in 2:
				var color = ["b95720","ffdd92"][layer]
				var size = 1.0-0.13*layer
				art.block(torso,Vector3(0,-0.08,0),Vector3(0.98*size,0.86*size,0.57+layer*0.02),color)
				part(0,0.32,0,1.23*size,0.63*size,0.82+layer*0.04,color)
			front = 0.31
			face_y = -0.09
		2: # Banana
			for i in 13:
				var t := (i-6)/6.0
				var r := 0.595-0.245*t*t
				part(t*0.55,t*t*0.47-0.19+t*0.15,0,r,r,r,"ffce16")
			for side in [-1,1]:
				part(side*0.56,0.39+side*0.15,0,0.18,0.28,0.22,"93531b")
			front = 0.29
			face_y = -0.18
		3,6,7,14:
			var bowl = {3:"159eb0",6:"b37dee",7:"be4e2c",14:"3ac3cd"}[food]
			var grain = {3:"efb465",6:"fff5e8",7:"ec792d",14:"32243c"}[food]
			part(0,0.02,0,1.2,1.1,1.2,bowl)
			art.ring(torso,Vector3(0,0.28,0),Vector3(0.63,0.63,0.63),CREAM)
			part(0,0.34,0,1.08,0.43,1.08,grain)
			for i in 26:
				var t := i * 2.4
				var r := 0.49*sqrt(i/26.0)
				part(cos(t)*r,0.55-0.45*r*r,sin(t)*r,0.15,0.12,0.12,grain if food!=6 else "6a449b")
			front = 0.59
			face_y = -0.06
		4: # Pasta
			part(0,-0.02,0,1.15,1.0,1.1,"ffbc26")
			for i in 5:
				var noodle := art.ring(torso,Vector3(0,i*0.14-0.22,0),Vector3(0.59,1.12,0.59),"ffbc26")
				noodle.rotation.z = sin(i*3.5)*0.21
			part(0,0.39,0,0.91,0.39,0.91,"e9331d")
			part(0,0.59,0,0.48,0.19,0.24,"54a430").rotation.z = -0.35
			front = 0.575
		5:
			part(0,0.1,0,1.08,1.29,0.99,CREAM)
			part(0,0.32,0,0.93,0.99,0.87,CREAM)
			part(0,0,0.345,0.8,0.82,0.54,"ffab14")
			front = 0.60
		8: # Fish
			part(0,0,0,1.27,1.04,0.87,"41bde4")
			for side in [-1,1]:
				part(-0.65,side*0.15,0,0.42,0.47,0.22,"128ac0").rotation.z = side*0.6
			part(0.03,0.46,0,0.48,0.31,0.13,"168dc4")
			front = 0.43
		9:
			part(0,0.08,0,0.99,1.28,0.9,"b55221")
			part(0,0.46,0,0.71,0.74,0.64,"b55221")
			for i in [-1,0,1]:
				part(i*0.23,0.1,-0.34,0.066,0.98,0.23,"de8138")
			front = 0.44
		10:
			part(0,-0.04,0,1.08,0.99,1.04,"a1bd17")
			art.disk(torso,Vector3(0,0.43,0),Vector3(0.4,0.5,0.4),"b7cb29")
			art.disk(torso,Vector3(0,0.73,0),Vector3(0.49,0.2,0.49),"a35d21")
			art.ring(torso,Vector3(0,0.52,0),Vector3(0.26,0.48,0.26),"ffdd42")
			front = 0.515
		11:
			for i in 2:
				var c = ["2c802d","b7ed51"][i]
				part(0,-0.02,0.16*i,1.18-i*0.15,1.1-i*0.1,1.0,c)
				part(0,0.32,0.16*i,0.93-i*0.15,1.0-i*0.12,0.81,c)
			part(0,-0.18,0.53,0.68,0.65,0.46,"aa521e")
			front = 0.605
			face_y = 0.25
		12:
			part(0,0,0,1.1,1,1,"ae5c31")
			for i in 16:
				var t := i*TAU/16.0
				part(0.46*cos(t),0.4*sin(t),0,0.35,0.34,0.78,"d48940")
			art.ring(torso,Vector3.ZERO,Vector3(0.65,0.9,0.56),"ffac53").rotation.x = PI/2
			front = 0.475
		13:
			art.block(torso,Vector3.ZERO,Vector3(1.08,0.82,0.8),"ffcf35")
			part(0,0.45,0,0.68,0.32,0.62,"ffe777")
			part(0.08,0.59,0,0.48,0.18,0.43,"ffe777").rotation.z = 0.25
			front = 0.41
			art.disk(torso,Vector3(0,-0.43,0),Vector3(1.47,0.11,1.22),CREAM)
		RED_CELL:
			# Thin centre and thick rim: a biconcave disc.
			cell_parts.append(part(0,0,0,1.12,1.08,0.38,BLOOD[0]))
			var rim := art.ring(torso,Vector3.ZERO,Vector3(0.68,1.75,0.66),BLOOD[0])
			rim.rotation.x = PI/2
			cell_parts.append(rim)
			front = 0.19
		DROP:
			# Water drop: a round belly that tapers to a point.
			for i in 9:
				var t := i/8.0
				var r := lerpf(1.06,0.1,pow(t,0.85))
				part(0.05*t*t,-0.06+t*0.86,0,r,r,r*0.95,"35b4f7")
			part(-0.27,0.2,0.36,0.13,0.25,0.1,"+d9f5ff").rotation.z = -0.35
			front = 0.475
		WHITE_CELL:
			# Pale bumpy cell with a lobed purple nucleus showing through.
			part(0,0,0,1.1,1.08,1.02,"f3ecff")
			for i in 16:
				var y := 0.9-1.8*(i+0.5)/16
				var a := i*2.4
				var r := sqrt(1-y*y)
				part(cos(a)*r*0.5,y*0.5,minf(sin(a)*r*0.47,0.3),0.24,0.24,0.24,"e2d4fb")
			for spot in [Vector3(-0.25,-0.06,-0.36),Vector3(0,0.1,-0.42),Vector3(0.25,-0.06,-0.36)]:
				part(spot.x,spot.y,spot.z,0.42,0.4,0.34,"8a54c7")
			front = 0.5
		SIGNAL:
			# A nerve impulse: a glowing spark with a bolt on its back.
			part(0,0,0,0.98,0.98,0.92,"ffd21f")
			for i in 8:
				var a := i*TAU/8+0.2
				part(cos(a)*0.53,sin(a)*0.53,-0.05,0.2,0.2,0.2,"+fff6a8")
			for i in 3:
				art.block(torso,Vector3([0.12,0,-0.12][i],[0.24,0,-0.24][i],-0.46),Vector3(0.16,0.36,0.08),"+ffffff").rotation.z = [-0.5,1.0,-0.5][i]
			front = 0.45
	for side in [-1,1]:
		part(side*0.192,face_y+0.04,front-0.03,0.158,0.19,0.15,INK)
		part(side*0.192-0.02,face_y+0.071,front+0.04,0.047,0.047,0.03,"+ffffff")
		var arm := Node3D.new()
		torso.add_child(arm)
		arm.position = Vector3(side*0.52,-0.09,0)
		art.ball(arm,Vector3(side*0.09,-0.05,0),Vector3(0.15,0.32,0.15),INK).rotation.z = side*0.55
		art.ball(arm,Vector3(side*0.16,-0.17,0),Vector3.ONE*0.23,CREAM)
		arms.append(arm)
		var leg := Node3D.new()
		add_child(leg)
		leg.position = Vector3(side*0.24,0.5,0)
		art.ball(leg,Vector3(0,-0.15,0),Vector3(0.15,0.41,0.15),INK)
		art.ball(leg,Vector3(0,-0.36,0.07),Vector3(0.35,0.27,0.5),"073c5a")
		art.ball(leg,Vector3(0,-0.42,0.07),Vector3(0.36,0.17,0.51),"30ffd3")
		legs.append(leg)
	for i in range(-3,4):
		part(i*0.03,face_y-0.105+0.005*i*i,front+0.005,0.05,0.05,0.06,INK)

func oxygenate(rich: bool):
	for piece in cell_parts:
		piece.material_override = art.material(BLOOD[1 if rich else 0])

func part(x,y,z,w,h,d,color) -> MeshInstance3D:
	return art.ball(torso,Vector3(x,y,z),Vector3(w,h,d),color)

func animate(dt: float, velocity: Vector3, grounded: bool):
	var speed := Vector2(velocity.x,velocity.z).length()
	var running := speed > 0.2
	stride += dt * speed * 2.48
	idle += dt
	if running:
		rotation.y = lerp_angle(rotation.y,atan2(velocity.x,velocity.z),1.0-exp(-16*dt))
	var swing := sin(stride) if running else 0.0
	if not grounded:
		swing = 0.76
	torso.position.y = 0.91 + absf(swing)*0.09 + 0.018*sin(idle*4)
	torso.rotation.z = 0.09*swing
	for i in 2:
		var phase := swing*(2*i-1)
		legs[i].rotation.x = phase*0.91
		arms[i].rotation.x = -phase*1.14
		arms[i].rotation.z = (2*i-1)*(0.2 if grounded else 1.48)
