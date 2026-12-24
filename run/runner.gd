extends Node3D
signal encounter
signal host_ready
signal reached_gate
signal crossed_gate
signal collected
signal polluted
signal pause_requested
signal hurt
signal zapped
signal friend_lost(food: int)
signal fell

enum State { RUNNING, BLOCKED, QUESTION, EXIT, FINISHED, HURT }
const SPEED := 7.8
const JUMP := 8.9
const GRAVITY := 22.0
const BINDINGS = {
	"run_up":[KEY_W,KEY_UP], "run_down":[KEY_S,KEY_DOWN],
	"run_left":[KEY_A,KEY_LEFT], "run_right":[KEY_D,KEY_RIGHT],
	"run_jump":[KEY_SPACE], "run_leap":[KEY_E], "run_fire":[KEY_SPACE], "run_pause":[KEY_ESCAPE]
}
@onready var player: CharacterBody3D = $Player
@onready var course = $Course
@onready var mascot = $Player/Mascot
@onready var camera: Camera3D = $Camera
var state := State.RUNNING
var paused := false
var distance := 0.0
var collected_count := 0
var oxygen := 0
var next_stop := 0
var guardian
var encounter_camera: Camera3D
var clock := 0.0
var jump_buffer := 0.0
var grace := 0.0
var jump_lock := true
var safe_time := 0.0
# Space shoots from the bloodstream on, so jumping moves to E there.
var jump_action := "run_jump"
var fire_wait := 0.0
var shots: Array[Node3D] = []
var mouse_run := false
var team
# The friend in the air: {friend, threat, from, time}. Empty when nobody is leaping.
var rescue := {}
const RESCUE_TIME := 1.0
const RESCUE_SPEED := 0.1
const FOV := 59.0
# The camera steps back when a team follows, so everyone fits in the view.
var camera_back := 5.36
var camera_height := 3.62
var pointer_inside := true
var pointer := Vector2.ZERO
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

func start(stage: int, food: int, carried_oxygen := 0, friends := []):
	oxygen = carried_oxygen
	course.build(stage)
	if stage >= course.FIRST_VESSEL:
		jump_action = "run_leap"
	course.move_walls(0.0,0.0)
	mascot.build(food)
	if not friends.is_empty():
		team = preload("res://run/team.gd").new()
		add_child(team)
		team.build(course,friends)
		camera_back = 7.3
		camera_height = 4.45
	mascot.oxygenate(oxygen>0)
	update_view(1.0)

func _input(event: InputEvent):
	if event is InputEventMouse:
		pointer = event.position
		pointer_inside = true

func _unhandled_input(event: InputEvent):
	# One-button mouse play: the first click starts running, the next ones jump.
	# Only unhandled clicks count, so buttons on top of the game keep working.
	if not event is InputEventMouseButton or not event.pressed or paused:
		return
	if state not in [State.RUNNING,State.EXIT]:
		return
	if event.button_index == MOUSE_BUTTON_LEFT and not mouse_run:
		mouse_run = true
	elif event.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT] and not pointer_low():
		jump_buffer = 0.18

func _notification(what: int):
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		mouse_run = false
	elif what == NOTIFICATION_WM_MOUSE_EXIT:
		pointer_inside = false

func pointer_low() -> bool:
	return pointer.y > get_viewport().get_visible_rect().size.y*0.86

func mouse_axis() -> Vector2:
	# Resting the cursor at the bottom edge, or outside the game, makes the runner wait.
	if pointer_low() or not pointer_inside:
		return Vector2.ZERO
	# Run towards the point under the cursor, measured at the runner's depth.
	var view := get_viewport().get_visible_rect().size
	var depth := camera_back+0.14
	var x := (pointer.x/view.x*2-1)*depth*tan(deg_to_rad(camera.fov/2))*view.x/view.y
	var target := camera.position+camera.basis*Vector3(x,0,-depth)
	var gap := target.x-player.position.x
	return Vector2(0.0 if absf(gap)<0.12 else clampf(gap*1.6,-1,1),-1)

func shoot(dt: float):
	if course.stage < course.FIRST_VESSEL:
		return
	fire_wait = maxf(0,fire_wait-dt)
	var wanted := Input.is_action_pressed("run_fire") and not jump_lock
	if wanted and fire_wait == 0 and state == State.RUNNING:
		fire_wait = 0.32
		var shot := preload("res://run/shot.gd").new()
		add_child(shot)
		shot.build(course,distance+0.7,player.position.x-course.center(distance),player.position.y+1.0)
		shots.append(shot)
		if team != null:
			# Friends shoot too. Their small antibodies do not reach as far.
			for friend in team.members:
				var small := preload("res://run/shot.gd").new()
				add_child(small)
				var from: float = -friend.position.z
				small.build(course,from+0.3,friend.position.x-course.center(from),friend.position.y+0.45)
				small.scale = Vector3.ONE*0.55
				small.left = small.FRIEND_REACH
				shots.append(small)
		chirp(980,420,0.09)
	for shot in shots.duplicate():
		var hit: Node3D = shot.fly(dt)
		if shot.is_queued_for_deletion():
			shots.erase(shot)
		if hit != null:
			sparkle(hit.position)
			course.destroy(hit)
			chirp(260,760,0.18)
			zapped.emit()

func save_runner(threat: Node3D):
	var food: int = team.foods.front()
	var friend: Node3D = team.volunteer()
	rescue = {friend=friend,threat=threat,from=friend.position,time=0.0}
	safe_time = 0
	set_pace(RESCUE_SPEED)
	chirp(260,520,0.6)
	friend_lost.emit(food)

func set_pace(pace: float):
	# More physics steps per second keep the slow motion smooth.
	Engine.time_scale = pace
	Engine.physics_ticks_per_second = roundi(60/pace)

func _process(dt: float):
	# The world almost stops while one friend sails over the runner in real time.
	if rescue.is_empty():
		return
	if paused:
		set_pace(1.0)
		return
	set_pace(RESCUE_SPEED)
	rescue.time += dt/RESCUE_SPEED if rescue.time > 0 else 0.001
	var t: float = minf(rescue.time/RESCUE_TIME,1.0)
	var friend: Node3D = rescue.friend
	# Land just in front of the runner, wherever the runner is by then.
	var goal := Vector3(player.position.x,player.position.y+0.75,player.position.z-1.0)
	friend.position = rescue.from.lerp(goal,smoothstep(0.0,1.0,t))+Vector3.UP*sin(PI*t)*2.0
	friend.scale = Vector3.ONE*lerpf(team.SIZE,0.8,t)
	friend.animate(dt,Vector3(0,0,-1),false)
	friend.rotation.x = lerpf(-0.5,0.25,t)
	camera.fov = lerpf(FOV,50.0,sin(PI*minf(t,0.5)))
	if course.hazards.has(rescue.threat) and rescue.threat.active:
		# Keep the microbe in front, so it cannot slip through the runner meanwhile.
		var walker = rescue.threat
		walker.distance = maxf(walker.distance,lerpf(walker.distance,distance+1.8,minf(t*4,1.0)))
		walker.place()
	if t < 1.0:
		return
	var threat = rescue.threat
	rescue = {}
	set_pace(1.0)
	create_tween().tween_property(camera,"fov",FOV,0.35)
	# A shot may have removed the microbe in the meantime.
	if is_instance_valid(threat) and not threat.is_queued_for_deletion() and absf(threat.position.z-player.position.z) < 5.0:
		course.destroy(threat)
	sparkle(friend.position)
	chirp(620,200,0.25)
	team.farewell(friend)

func _exit_tree():
	set_pace(1.0)

func check_danger(dt: float):
	safe_time = maxf(0,safe_time-dt)
	mascot.visible = safe_time==0 or fmod(safe_time,0.24)<0.15
	if state != State.RUNNING or not rescue.is_empty():
		return
	if team != null and not team.members.is_empty():
		# A friend steps in just before contact, so no life is lost.
		var threat: Node3D = course.attacker(player.position)
		if threat == null:
			threat = course.attacker(player.position+Vector3(0,0,-0.9))
		if threat != null:
			save_runner(threat)
		return
	if safe_time > 0 or not course.deadly(player.position):
		return
	state = State.HURT
	player.velocity = Vector3.ZERO
	jump_buffer = 0
	chirp(420,90,0.5)
	sparkle(player.position+Vector3.UP)
	hurt.emit()
	var fall := create_tween().set_trans(Tween.TRANS_QUAD)
	fall.tween_property(mascot,"rotation:x",-PI/2,0.35)
	fall.tween_property(mascot,"scale",Vector3.ONE*0.05,0.4)
	fall.tween_callback(fell.emit)

func respawn():
	distance = course.respawn_point(distance)
	player.position = course.point(0,0.02,distance)
	player.velocity = Vector3.ZERO
	mascot.rotation = Vector3.ZERO
	mascot.scale = Vector3.ONE
	course.calm(distance)
	safe_time = 2.0
	mouse_run = false
	state = State.RUNNING
	update_view(1.0)

func _physics_process(dt: float):
	if state in [State.QUESTION,State.FINISHED,State.BLOCKED,State.HURT]:
		return
	if Input.is_action_just_pressed("run_pause"):
		pause_requested.emit()
		return
	if paused:
		return
	clock += dt
	# Holding forward continues through the gate. Ignore Space used on a menu.
	var axis := Input.get_vector("run_left","run_right","run_up","run_down")
	if axis != Vector2.ZERO:
		mouse_run = false
	elif mouse_run:
		axis = mouse_axis()
	if not Input.is_action_pressed("run_jump") and not Input.is_action_pressed("run_fire"):
		jump_lock = false
	course.move_walls(clock,distance)
	move_player(axis, dt)
	mascot.animate(dt,player.velocity,player.is_on_floor())
	update_view(dt)
	if team != null:
		team.follow(dt,distance,Vector3(player.position.x-course.center(distance),player.position.y,0),player.velocity,player.is_on_floor())
	update_pickups()
	course.move_hazards(dt,distance)
	shoot(dt)
	check_danger(dt)
	if state == State.HURT:
		return
	if state == State.RUNNING and next_stop < course.stops.size() and distance >= course.stops[next_stop]:
		# A distance crossing catches every lane, including jumps and fast runs.
		state = State.BLOCKED
		player.velocity = Vector3.ZERO
		jump_buffer = 0.0
		encounter.emit()
	elif state == State.RUNNING and distance >= course.finish-3.65:
		state = State.QUESTION
		player.velocity = Vector3.ZERO
		reached_gate.emit()
	elif state == State.EXIT and distance >= course.finish+0.65:
		state = State.FINISHED
		crossed_gate.emit()

func summon(host: int):
	guardian = preload("res://run/guardian.gd").new()
	add_child(guardian)
	guardian.position = course.point(0,0,distance+3.6)
	guardian.build(host)
	# Close-up leaves the right side of the view for the host's question.
	encounter_camera = Camera3D.new()
	add_child(encounter_camera)
	encounter_camera.position = guardian.position+Vector3(0,2.52,5.72)
	encounter_camera.fov = 56.0
	encounter_camera.look_at(guardian.position+Vector3(2.64,1.85,0))
	var close_up := encounter_camera.transform
	encounter_camera.transform = camera.transform
	encounter_camera.make_current()
	chirp(850,300,0.29)
	# Let the player see the host materialize across the track before zooming in.
	var entrance := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	entrance.tween_interval(0.45)
	entrance.tween_property(encounter_camera,"transform",close_up,0.34)
	entrance.tween_callback(player.hide)
	if team != null:
		entrance.tween_callback(team.hide)
	entrance.tween_callback($Shadow.hide)
	entrance.tween_callback(host_ready.emit)

func clear_encounter():
	if state != State.BLOCKED or not guardian.approved:
		return
	next_stop += 1
	state = State.RUNNING
	jump_lock = true
	camera.make_current()
	encounter_camera.queue_free()
	player.show()
	if team != null:
		team.show()
	$Shadow.show()
	sparkle(guardian.position+Vector3.UP*1.82)
	var leave: Tween = guardian.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	leave.tween_property(guardian,"scale",Vector3.ONE*0.01,0.27)
	leave.tween_callback(guardian.queue_free)
	guardian = null

func move_player(axis: Vector2, dt: float):
	# Brief jump buffering and edge grace keep timing comfortable for beginners.
	grace = 0.10 if player.is_on_floor() else maxf(0,grace-dt)
	jump_buffer = maxf(0,jump_buffer-dt)
	if (Input.is_action_just_pressed(jump_action) or (course.stage<course.FIRST_VESSEL and Input.is_action_just_pressed("run_leap"))) and not jump_lock:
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
	camera.position.y = camera_height+player.position.y*0.20
	camera.position.z = player.position.z+camera_back
	camera.look_at(Vector3(course.center(distance+3.0)+side*0.52,1.33,-distance-3.0))
	$Shadow.position = Vector3(player.position.x,0.02,player.position.z)
	$Shadow.scale = Vector3.ONE*(1.0-0.18*player.position.y)
	for obstacle in course.barriers:
		obstacle.visible = obstacle.position.z < player.position.z+0.87
		if obstacle.get_meta("kind")==0 and absf(obstacle.position.z-player.position.z)<0.68 and player.position.y>0.78:
			$Shadow.position.y = 0.93

func update_pickups():
	for token in course.pickups:
		if not token.visible:
			continue
		token.rotation.y = 0.56*sin(clock*3.3+token.position.z)
		if token.position.distance_squared_to(player.position+Vector3.UP*0.85)<1.04:
			if course.is_waste(token):
				# Urea must stay in the tubule. Touching it only costs a point.
				token.hide()
				chirp(300,150,0.15)
				polluted.emit()
				continue
			if course.stage == course.TISSUE:
				# Delivery needs cargo from the lungs.
				if oxygen == 0:
					continue
				oxygen -= 1
			elif course.stage == course.LUNG:
				oxygen += 1
			mascot.oxygenate(oxygen>0)
			token.hide()
			sparkle(token.position)
			collected_count += 1
			chirp(760,1200,0.12)
			collected.emit()

func unlock():
	if state != State.QUESTION:
		return
	course.unlock()
	course.calm(course.finish)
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
