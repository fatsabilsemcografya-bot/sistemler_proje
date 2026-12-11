extends Node3D
## Floating science hosts, modelled around the local +Z axis.
const Parts = preload("res://run/parts.gd")
const Science = preload("res://run/science.gd")
const NAVY = "0a2043"
const IVORY = "fff2ce"
var art := Parts.new()
var puppet := Node3D.new()
var head := Node3D.new()
var hands: Array[Node3D] = []
var field := Node3D.new()
var spinner := Node3D.new()
var eyes: Array[Node3D] = []
var age := 0.0
var host: int
var tint: String
var approved := false
var surprised := 0.0

func build(id: int):
	host = id
	tint = "+" + Science.COLORS[id]
	add_child(puppet)
	puppet.add_child(head)
	puppet.add_child(spinner)
	add_child(field)
	match host:
		0: volt()
		1: pof()
		2: kozmo()
	for side in [-1,1]:
		var hand := Node3D.new()
		puppet.add_child(hand)
		hand.position = Vector3(1.18*side,-0.26,0.41)
		hands.append(hand)
		art.ball(hand,Vector3.ZERO,Vector3(0.47,0.54,0.44),IVORY)
		for j in 3:
			var finger = art.ball(hand,Vector3((j-1)*0.138,0.22,0),Vector3(0.145,0.33,0.16),IVORY)
			finger.rotation.z = -(j-1)*0.17
		art.ball(hand,Vector3(-side*0.19,0.01,0.09),Vector3(0.22,0.28,0.21),IVORY)
		art.disk(hand,Vector3(0,-0.2,0),Vector3(0.5,0.18,0.44),NAVY)
		art.ring(hand,Vector3(0,-0.24,0),Vector3(0.26,0.39,0.24),tint)
	# Luminous stop line, with a pair of stacked levitation rings.
	for i in 3:
		art.block(field,Vector3(0,0.15+i*0.23,0.05),Vector3(8.45,0.041,0.053),tint)
	for i in 2:
		art.ring(field,Vector3(0,0.06+i*0.06,0),Vector3(1.62-i*0.42,0.52,1.62-i*0.42),tint)
	puppet.position.y = 1.96
	puppet.scale = Vector3.ONE*0.04
	var entry = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	entry.tween_property(puppet,"scale",Vector3.ONE,0.46)

func eye(side: int, z: float, color: String):
	var pivot := Node3D.new()
	pivot.position = Vector3(side*0.36,0.08,z)
	head.add_child(pivot)
	eyes.append(pivot)
	art.ball(pivot,Vector3.ZERO,Vector3(0.235,0.32,0.16),color)
	art.ball(pivot,Vector3(-0.046,0.067,0.066),Vector3.ONE*0.075,"+ffffff")

func smile(z: float):
	for i in range(-5,6):
		art.ball(head,Vector3(i*0.035,-0.20+0.0036*i*i,z),Vector3.ONE*0.064,tint if host==0 else NAVY)

func volt():
	art.ball(head,Vector3.ZERO,Vector3(2.15,1.77,1.68),"18c3c8")
	art.ball(head,Vector3(0,0,0.46),Vector3(1.95,1.39,1.02),IVORY)
	art.ball(head,Vector3(0,0,0.56),Vector3(1.83,1.27,0.98),NAVY)
	art.disk(head,Vector3(0,0.98,0),Vector3(0.115,0.53,0.115),NAVY)
	art.ball(head,Vector3(0,1.29,0),Vector3.ONE*0.33,"+fff26e")
	for side in [-1,1]:
		art.disk(head,Vector3(1.03*side,0,0),Vector3(0.8,0.3,0.8),"f5a124").rotation.z = PI/2
		art.disk(head,Vector3(1.19*side,0,0),Vector3(0.52,0.08,0.52),NAVY).rotation.z = PI/2
		eye(side,1.00,tint)
		art.block(head,Vector3(0.56*side,-0.18,0.907),Vector3(0.16,0.05,0.055),"+ff9ca7")
	smile(1.034)
	art.disk(head,Vector3(0,-0.82,0),Vector3(0.92,0.22,0.92),NAVY)
	art.ring(head,Vector3(0,-0.94,0),Vector3(0.42,0.49,0.42),tint)

func pof():
	art.ball(head,Vector3.ZERO,Vector3(1.94,1.96,1.85),"bc54d4")
	art.ball(head,Vector3(0,0,0.43),Vector3(1.71,1.6,1.21),"ff8ac6")
	for i in 12:
		var stalk := Node3D.new()
		head.add_child(stalk)
		stalk.rotation.z = TAU*i/12
		art.disk(stalk,Vector3(0,1.01,0),Vector3(0.13,0.41,0.13),"9247b1")
		art.ball(stalk,Vector3(0,1.22,0),Vector3(0.34,0.30,0.32),"ff6aa3" if i%2 else "ffbc6b")
	for side in [-1,1]:
		eye(side,0.986,NAVY)
		art.ball(head,Vector3(0.53*side,-0.15,0.88),Vector3(0.27,0.15,0.08),"ef4472")
		for i in 2:
			art.ball(head,Vector3(side*(0.22+0.19*i),0.49,0.84-i*0.07),Vector3.ONE*0.108,"fff1aa")
	smile(1.016)

func kozmo():
	art.ball(head,Vector3.ZERO,Vector3(1.9,1.87,1.9),"ffa12c")
	art.ball(head,Vector3(0,0.13,0.09),Vector3(1.82,1.47,1.80),"ffcf48")
	spinner.rotation.z = -0.17
	spinner.rotation.x = 0.08
	spinner.position.y = -0.63
	for i in 2:
		var r := 1.54+i*0.18
		art.ring(spinner,Vector3.ZERO,Vector3(r,0.6,r),["ac53df",tint][i])
	art.ball(spinner,Vector3(1.63,0.12,0),Vector3.ONE*0.35,"74bfea")
	for side in [-1,1]:
		art.ring(head,Vector3(0.36*side,0.08,0.935),Vector3(0.34,0.55,0.34),"6a368d").rotation.x = PI/2
		eye(side,0.96,NAVY)
	art.block(head,Vector3(0,0.08,0.963),Vector3(0.14,0.05,0.04),"6a368d")
	smile(0.97)

func react(correct: bool):
	approved = correct
	if correct:
		field.hide()
		puppet.create_tween().set_trans(Tween.TRANS_QUAD).tween_property(head,"rotation:y",TAU,0.53)
	else:
		surprised = 0.42

func _process(delta: float):
	age += delta
	surprised = maxf(0.0,surprised-delta)
	puppet.position.y = 1.97+0.075*sin(age*2.8)
	puppet.position.x = 0.34*surprised*sin(age*44.0)
	puppet.rotation.z = 0.038*sin(age*2.0)
	spinner.rotate_object_local(Vector3.UP,delta*1.24)
	for i in 2:
		eyes[i].scale.y = 0.1 if fmod(age,3.6)>3.47 else 1.0
		hands[i].position.y = (0.54 if approved else -0.16)+0.14*sin(age*3.7+i*2.2)
		hands[i].rotation.z = (1-2*i)*(0.31+0.15*sin(age*5))
