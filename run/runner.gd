extends Node3D
signal reached_gate
signal crossed_gate
signal collected
signal pause_requested

enum State { RUNNING, QUESTION, EXIT, FINISHED }
const SPEED := 7.8
const JUMP := 8.9
const GRAVITY := 22.0
const BINDINGS = {
	"run_up":[KEY_W,KEY_UP], "run_down":[KEY_S,KEY_DOWN],
	"run_left":[KEY_A,KEY_LEFT], "run_right":[KEY_D,KEY_RIGHT],
	"run_jump":[KEY_SPACE], "run_pause":[KEY_ESCAPE]
}
@onready var player: CharacterBody3D = $Player
@onready var course = $Course
@onready var mascot = $Player/Mascot
@onready var camera: Camera3D = $Camera
var state := State.RUNNING
var paused := false
var distance := 0.0
var collected_count := 0
var clock := 0.0
var jump_buffer := 0.0
var grace := 0.0
var jump_lock := true
var sound := AudioStreamPlayer.new()
var tones := {}

func _ready():
	for action in BINDINGS:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
			for key in BINDINGS[action]:
				var event := InputEventKey.new()
				event.keycode = key
				InputMap.action_add_event(action,event)
	add_child(sound)

func start(stage: int, food: int):
	course.build(stage)
	mascot.build(food)
	update_view(1.0)

func _physics_process(dt: float):
	if state == State.QUESTION or state == State.FINISHED:
		return
	if Input.is_action_just_pressed("run_pause"):
		pause_requested.emit()
		return
	if paused:
		return
	clock += dt
	# Holding forward continues through the gate. Ignore Space used on a menu.
	var axis := Input.get_vector("run_left","run_right","run_up","run_down")
	if not Input.is_action_pressed("run_jump"):
		jump_lock = false
	move_player(axis, dt)
	mascot.animate(dt,player.velocity,player.is_on_floor())
	update_view(dt)
	update_pickups()
	if state == State.RUNNING and distance >= course.finish-3.65:
		state = State.QUESTION
		player.velocity = Vector3.ZERO
		reached_gate.emit()
	elif state == State.EXIT and distance >= course.finish+0.65:
		state = State.FINISHED
		crossed_gate.emit()

func move_player(axis: Vector2, dt: float):
	# Brief jump buffering and edge grace keep timing comfortable for beginners.
	grace = 0.10 if player.is_on_floor() else maxf(0,grace-dt)
	jump_buffer = maxf(0,jump_buffer-dt)
	if Input.is_action_just_pressed("run_jump") and not jump_lock:
		jump_buffer = 0.14
	if jump_buffer>0 and grace>0:
		player.velocity.y = JUMP
		grace = 0
		jump_buffer = 0
		chirp(310,580,0.13)
	else:
		player.velocity.y -= GRAVITY*dt
	var target_z := SPEED*axis.y
	if distance<=0 and target_z>0:
		target_z = 0
	player.velocity.z = move_toward(player.velocity.z,target_z,dt*50)
	var bend: float = (course.center(distance-player.velocity.z*dt)-course.center(distance))/dt
	player.velocity.x = move_toward(player.velocity.x,axis.x*7.4 + bend,dt*55)
	player.move_and_slide()
	player.position.z = minf(player.position.z,0)
	distance = -player.position.z
	var middle: float = course.center(distance)
	var limit: float = course.HALF_WIDTH - 0.68
	# Converge gently on the round portal opening, even from an outer lane.
	limit -= 1.6 * smoothstep(course.finish-4.0,course.finish,distance)
	player.position.x = clampf(player.position.x,middle-limit,middle+limit)

func update_view(dt: float):
	var side: float = player.position.x-course.center(distance)
	var target_x: float = course.center(distance)+side*0.60
	camera.position.x = lerpf(camera.position.x,target_x,1-exp(-8.0*dt))
	camera.position.y = 3.62+player.position.y*0.20
	camera.position.z = player.position.z+5.36
	camera.look_at(Vector3(course.center(distance+3.0)+side*0.52,1.33,-distance-3.0))
	$Shadow.position = Vector3(player.position.x,0.02,player.position.z)
	$Shadow.scale = Vector3.ONE*(1.0-0.18*player.position.y)
	for obstacle in course.barriers:
		obstacle.visible = obstacle.position.z < player.position.z+0.87
		if obstacle.position.y<1 and absf(obstacle.position.z-player.position.z)<0.68 and player.position.y>0.78:
			$Shadow.position.y = 0.93

func update_pickups():
	for token in course.pickups:
		if not token.visible:
			continue
		token.rotation.y = 0.56*sin(clock*3.3+token.position.z)
		if token.position.distance_squared_to(player.position+Vector3.UP*0.85)<1.04:
			token.hide()
			sparkle(token.position)
			collected_count += 1
			chirp(760,1200,0.12)
			collected.emit()

func unlock():
	if state != State.QUESTION:
		return
	course.unlock()
	state = State.EXIT
	jump_buffer = 0
	chirp(480,980,0.45)

func sparkle(at: Vector3):
	var burst := Node3D.new()
	burst.position = at
	add_child(burst)
	var anim := burst.create_tween().set_parallel()
	for i in 10:
		var angle := TAU*i/10
		var dot = course.art.ball(burst,Vector3.ZERO,Vector3.ONE*0.13,"+fff685")
		var end := Vector3(cos(angle),sin(angle),0.3)
		anim.tween_property(dot,"position",end,0.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		anim.tween_property(dot,"scale",Vector3.ONE*0.001,0.32)
	anim.chain().tween_callback(burst.queue_free)

func chirp(low: float, high: float, duration: float):
	if not tones.has(low):
		tones[low] = make_tone(low,high,duration)
	sound.stream = tones[low]
	sound.play()

func make_tone(low: float, high: float, duration: float) -> AudioStreamWAV:
	var wave := AudioStreamWAV.new()
	wave.mix_rate = 22050
	wave.format = AudioStreamWAV.FORMAT_16_BITS
	var data := PackedByteArray()
	var samples := int(duration*wave.mix_rate)
	data.resize(samples*2)
	for i in samples:
		var t := i/float(samples)
		var phase := TAU*duration*t*lerpf(low,high,t*0.5)
		data.encode_s16(i*2,int(4600*sin(phase)*sin(PI*t)))
	wave.data = data
	return wave
