extends SceneTree

var game
var failures := 0
var seen := {}
var hosts := [0,0,0]
var expected_route := ["Ağız","Yutak","Yemek borusu","Mide","İnce bağırsak","Kalın bağırsak","Sağ kalp","Akciğer kılcalları","Sol kalp ve aort","Vücut kılcalları","Bowman kapsülü","Nefron kanalcığı","Üreter","Mesane ve üretra","Bağışıklık","Sinir sistemi"]

func _initialize():
	call_deferred("run")

func verify(condition: bool, message: String):
	if not condition:
		push_error(message)
		failures += 1

func check_layout():
	await process_frame
	await process_frame
	for layer in game.layers:
		if layer.has_node("Root/Card"):
			var rect = layer.get_node("Root/Card").get_global_rect()
			verify(Rect2(0,0,1280,720).encloses(rect),layer.name+" exceeds viewport")

func key(action: String, held: bool):
	if Input.is_action_pressed(action) == held:
		return
	if held:
		Input.action_press(action)
	else:
		Input.action_release(action)

func stop():
	for action in ["run_left","run_right","run_up","run_down","run_leap","run_fire"]:
		key(action,false)

func tick(n: int):
	for i in n:
		await physics_frame

func check_bank():
	var deck := preload("res://run/science.gd").new()
	var prompts := {}
	var previous := -1
	for i in 24:
		var q := deck.draw()
		verify(q.host!=previous and not prompts.has(q.prompt),"Repeated host or prompt")
		previous = q.host
		prompts[q.prompt] = true
		verify(q.options.count(q.answer)==1 and q.options.size()==3,"Ambiguous answer")
		var panel = preload("res://run/challenge.gd").new()
		root.add_child(panel)
		panel.hide()
		panel.setup(q,"Kalın bağırsak")
		await process_frame
		await process_frame
		panel.present()
		var answer_index = q.options.find(q.answer)
		panel.choose((answer_index+1)%3)
		await process_frame
		await process_frame
		verify(Rect2(0,0,1280,720).encloses(panel.card.get_global_rect()),"Hint overflow: "+q.prompt)
		panel.choose(answer_index)
		await process_frame
		await process_frame
		verify(Rect2(0,0,1280,720).encloses(panel.card.get_global_rect()),"Panel overflow: "+q.prompt)
		verify(panel.solved and panel.feedback.text.contains(q.fact),"Missing explanation")
		panel.queue_free()
	print("Science bank: ",prompts.size())

func solve_encounter(run):
	var popup = game.challenge
	var data = popup.question
	var correct = data.options.find(data.answer)
	verify(correct>=0 and data.options.size()==3,"Invalid choices")
	verify(not seen.has(data.prompt),"Repeated question")
	seen[data.prompt] = true
	hosts[data.host] += 1
	var before = run.player.position
	var stage = game.stage
	var n = run.next_stop
	var energy = game.energy
	verify(not popup.visible and run.player.visible,"Guard should appear on the road first")
	key("run_up",true)
	key("run_leap",true)
	await tick(57)
	stop()
	verify(run.player.position==before and popup.visible,"Interaction not locked through camera transition")
	verify(run.encounter_camera.current and run.guardian.visible,"Missing surprise host")
	popup.choices[(correct+1)%3].pressed.emit()
	popup.proceed()
	game.quiz()
	game.advance()
	game.resume_course()
	game.toggle_pause()
	key("run_left",true)
	key("run_leap",true)
	key("run_up",true)
	await tick(24)
	stop()
	verify(run.state==run.State.BLOCKED and not run.paused and run.player.position==before,"Guard bypassed")
	verify(not popup.solved and not popup.resume_button.visible and not run.guardian.approved,"Incorrect answer opened road")
	verify(game.energy<energy and popup.feedback.text.contains(data.hint),"Missing hint or penalty")
	verify(Rect2(0,0,1280,720).encloses(popup.card.get_global_rect()),"Guard panel overflow: "+data.prompt)
	var event := InputEventKey.new()
	event.keycode = KEY_1 + correct
	event.pressed = true
	root.push_input(event,true)
	await process_frame
	event = event.duplicate()
	event.pressed = false
	root.push_input(event,true)
	verify(popup.solved and popup.resume_button.visible and run.guardian.approved,"Correct answer rejected")
	popup.resume_button.pressed.emit()
	verify(run.state==run.State.RUNNING and run.camera.current,"Did not restore the runner")
	verify(game.stage==stage and run.next_stop==n+1 and run.course.door.collision_layer!=0,"Guard opened the organ gate")
	if seen.size()==1:
		key("run_down",true)
		await tick(10)
		stop()
		verify(run.player.position.z>before.z,"Cannot backtrack after a challenge")

func play_course(level: int):
	var run = game.runner
	# The respiration question sits between the last vessel and the first kidney course.
	var index: int = level if level<10 else level-1
	verify(run.course.stage==index,"Wrong course")
	var track = run.course.track
	verify(run.course.finish==(98+14*index if index<6 else ([112,112,126,126][(index-6)%4] if index<14 else [126,140][index-14])),"Course length")
	for j in range(1,track.size()):
		verify(track[j][0]-track[j-1][0]>=12,"Obstacles too close")
	verify(run.course.stops.size()==[1,1,1,2,2,2,0,0,0,0,0,0,0,0,0,0][index],"Missing stops")
	verify(game.Q[level][0] == expected_route[index],"Wrong stop")
	verify(run.course.door.collision_layer != 0,"Gate initially open")
	verify(game.chosen == 11 and run.mascot.torso.get_child_count()>0,"Lost runner")
	game.quiz()
	game.advance()
	verify(not game.active and game.stage==level,"Bypassed track")
	await tick(3)
	if index==0:
		key("run_up",true)
		await tick(145)
		verify(run.distance>12.9 and run.distance<14,"A hurdle must stop the runner")
		var before = run.distance
		game.toggle_pause()
		await tick(8)
		verify(is_equal_approx(before,run.distance),"Pause failed")
		game.toggle_pause()
	var in_kidney: bool = index>=run.course.FIRST_KIDNEY
	var in_vessel: bool = index>=run.course.FIRST_VESSEL and not in_kidney
	var removed_before: int = game.removed
	var energy_before: int = game.energy
	var oxygen_before: int = game.oxygen
	if in_kidney:
		verify(run.mascot.cell_parts.is_empty(),"Runner should have no blood colours")
		await check_valve(run)
		await check_mouse(run)
		await check_lives(run)
		run = game.runner
		track = run.course.track
		game.lives = 5
	if index==run.course.TUBULE:
		check_urea(run)
		energy_before = game.energy
	if in_vessel:
		verify(run.mascot.cell_parts.size()==2,"Runner should be a red blood cell")
		await check_valve(run)
		await check_mouse(run)
		await check_lives(run)
		run = game.runner
		track = run.course.track
		game.lives = 5
	if index==0:
		stop()
		await check_lives(run)
		run = game.runner
		track = run.course.track
		game.lives = 5
	if index<run.course.FIRST_VESSEL:
		for wall in run.course.moving_walls:
			var d: float = -wall.position.z
			verify(not run.course.deadly(wall.position+Vector3(0,-1.5,0.9)) and run.course.stops_shot(wall.position.x-run.course.center(d),d),"Gut walls are solid but harmless")
	verify(run.team.foods==game.squad if run.team!=null else game.squad.is_empty(),"Survivors should follow in the chosen order")
	var jumped := false
	var lateral := false
	var previous_wall_x := 0.0
	if not run.course.moving_walls.is_empty():
		var wall = run.course.moving_walls[0]
		previous_wall_x = wall.position.x
		# Watch every frame, two samples alone may straddle a turning point.
		var moved := 0.0
		for i in 18:
			await tick(1)
			moved = maxf(moved,absf(previous_wall_x-wall.position.x))
		verify(moved>0.01,"Wall not moving")
	for frame in 3100:
		if run.state == run.State.BLOCKED:
			stop()
			await solve_encounter(run)
			continue
		if run.state == run.State.QUESTION:
			break
		var target := 0.0
		var should_jump := false
		for obstacle in track:
			var ahead: float = obstacle[0]-run.distance
			if ahead < -1.1:
				continue
			target = 3.20 if obstacle[1]==run.course.MOVING else (0.0 if obstacle[1]==run.course.VALVE else obstacle[1]*2.79)
			should_jump = obstacle[1]==0 and ahead>0 and ahead<2.9 and run.player.is_on_floor()
			break
		if run.next_stop < run.course.stops.size():
			var to_guard: float = run.course.stops[run.next_stop] - run.distance
			if to_guard < 2.0 and to_guard>1.5:
				should_jump = true
		var wait := false
		if in_vessel or in_kidney:
			for germ in run.course.moving_walls:
				var ahead: float = -germ.position.z-run.distance
				var shift: float = germ.position.x-run.course.center(-germ.position.z)
				if ahead>-1.0 and ahead<6.0:
					target = -3.3 if shift>0 else 3.3
					wait = ahead>1.2 and ahead<3.2 and absf(shift)<0.75
		# Shoot what is in reach and dodge what gets too close.
		key("run_fire",run.course.microbes().any(func(m): return -m.position.z-run.distance<16.0 and -m.position.z>run.distance))
		for h in run.course.hazards:
			if h.active and h.distance-run.distance>-1.0 and h.distance-run.distance<4.0:
				target = 2.6 if h.position.x<run.course.center(h.distance) else -2.6
		var x: float = run.player.position.x-run.course.center(run.distance)
		key("run_up",not wait)
		key("run_leap",should_jump)
		key("run_right",x<target-0.32)
		key("run_left",x>target+0.32)
		await physics_frame
		jumped = jumped or run.player.position.y>1.25
		lateral = lateral or absf(x)>1.75
	stop()
	verify(run.next_stop==run.course.stops.size(),"Skipped guard")
	if run.team != null:
		for friend in run.team.members:
			var behind: float = run.distance+friend.position.z
			verify(run.team.visible and behind>1.0 and behind<3.6 and absf(friend.position.x-run.course.center(-friend.position.z))<4.3,"Friend lost the runner")
	verify(jumped and lateral,"Need to jump and strafe")
	verify(game.active and run.state==run.State.QUESTION,"Missed question at "+str(run.player.position))
	verify(run.collected_count>0,"ATP not collected")
	for v in run.course.valves:
		verify(v.passed and v.open==0.0,"Valve should seal behind the runner")
	for clot in run.course.clots:
		verify(is_equal_approx(clot.position.y,clot.get_meta("height")*0.5),"Clot never rose")
	if index==run.course.LUNG:
		verify(game.oxygen==run.collected_count and game.energy==energy_before,"Lungs should load oxygen only")
	elif index==run.course.TISSUE:
		verify(game.oxygen==oxygen_before-run.collected_count and game.oxygen>=0,"Oxygen not delivered")
		verify(game.energy==energy_before+2*run.collected_count and game.delivered==run.collected_count,"Cells made no ATP")
	elif index==run.course.IMMUNE:
		verify(game.caught==run.collected_count,"Germs not counted")
	elif index==run.course.NERVE:
		verify(game.energy==energy_before+run.collected_count,"Sodium gave no points")
	elif index>=run.course.URETER:
		verify(game.removed==removed_before+run.collected_count and game.energy==energy_before,"Urea not carried out")
	elif index==run.course.CAPSULE:
		verify(game.energy==energy_before+run.collected_count,"Filtrate gave no points")
	verify(game.lives>0,"Course is not survivable")
	print("  lives left ",game.lives,"  friends ",game.squad.size())
	print(expected_route[index],"  distance=",run.distance,"  pickups=",run.collected_count)

func check_urea(run):
	# Urea costs one point, never blocks the runner and does not count as collected.
	var waste = run.course.pickups.filter(func(t): return run.course.is_waste(t))
	verify(waste.size()==7 and run.course.useful_count()==run.course.pickups.size()-7,"Missing urea")
	var home = waste[0].position
	var before: int = game.energy
	waste[0].position = run.player.position+Vector3.UP*0.85
	run.update_pickups()
	verify(not waste[0].visible and run.collected_count==0 and game.energy==maxi(0,before-1),"Urea has no effect")
	waste[0].position = home

func mouse(at: Vector2, button := 0, held := false):
	var event: InputEventMouse
	if button == 0:
		event = InputEventMouseMotion.new()
	else:
		event = InputEventMouseButton.new()
		event.button_index = button
		event.pressed = held
	event.position = at
	event.global_position = at
	root.push_input(event,true)

func click(at: Vector2):
	mouse(at,MOUSE_BUTTON_LEFT,true)
	mouse(at,MOUSE_BUTTON_LEFT,false)

func check_mouse(run):
	click(Vector2(850,400))
	await tick(30)
	verify(run.distance>1.5 and run.player.position.x-run.course.center(run.distance)>0.5,"Mouse does not steer")
	verify(run.player.position.y<0.1,"First click should only start running")
	click(Vector2(850,400))
	await tick(6)
	verify(run.player.position.y>0.3,"Click does not jump")
	mouse(Vector2(850,700))
	await tick(55)
	var rest = run.distance
	click(Vector2(850,700))
	await tick(6)
	verify(is_equal_approx(rest,run.distance) and run.player.position.y<0.1,"Low cursor does not stop")
	key("run_down",true)
	await tick(2)
	stop()
	verify(not run.mouse_run,"Keyboard should take over")
	mouse(Vector2(60,130),MOUSE_BUTTON_LEFT,true)
	mouse(Vector2(60,130),MOUSE_BUTTON_LEFT,false)
	verify(run.paused and not run.mouse_run,"Pause button")
	game.toggle_pause()

func spare_microbe(run):
	# Kidney and nerve courses only have large microbes. Lend them a walking one.
	if run.course.hazards.is_empty():
		var extra = preload("res://run/hazard.gd").new()
		run.course.add_child(extra)
		extra.build(run.course,true)
		run.course.hazards.append(extra)

func crash(run):
	# Put a real oncoming hazard onto the runner.
	run.safe_time = 0
	spare_microbe(run)
	var h = run.course.hazards[0]
	run.player.position.x = run.course.center(run.distance)
	h.launch(run.distance+0.5,1)
	h.sway = 0
	h.place()
	await tick(2)
	if not run.rescue.is_empty():
		await check_rescue(run)

func check_rescue(run):
	# The friend sails over the runner in slow motion and the microbe waits until then.
	verify(Engine.time_scale<0.2 and run.course.hazards[0].active,"Rescue is not in slow motion")
	var friend = run.rescue.friend
	var peak := 0.0
	var frames := 0
	var ahead := false
	while not run.rescue.is_empty() and frames<200:
		if frames==20:
			game.toggle_pause()
			var time: float = run.rescue.time
			for i in 4:
				await process_frame
			verify(run.rescue.time==time and Engine.time_scale==1.0,"Pause must hold the rescue")
			game.toggle_pause()
		await process_frame
		frames += 1
		peak = maxf(peak,friend.position.y)
		ahead = friend.position.z<run.player.position.z
		if frames>30 and not run.rescue.is_empty():
			verify(run.course.hazards[0].position.z<run.player.position.z-1.0,"Microbe slipped past the runner")
	verify(frames>45 and frames<90 and peak>2.0 and ahead,"Friend should take about a second to leap in front")
	verify(Engine.time_scale==1.0 and Engine.physics_ticks_per_second==60,"Slow motion did not end")

func check_lives(run):
	if run.course.stage==0:
		verify(game.squad==[12,0,7,2,9],"Chosen order was not applied")
	# A retry returns to the points from the start of the course.
	var energy: int = game.course_start.energy
	game.energy += 7
	var friends: int = game.squad.size()
	if friends>0:
		var next: Array = game.squad.slice(1)
		await crash(run)
		verify(game.squad==next and run.team.foods==next,"Friends must go in the chosen order")
		verify(run.state==run.State.RUNNING and game.lives==5 and run.team.members.size()==friends-1 and game.squad.size()==friends-1,"A friend must take the hit")
		# A lone microbe may already be walking in again from the far end.
		var left = run.course.hazards[0]
		verify(not left.active or left.distance>run.distance+12,"The microbe should be gone too")
		# Leave exactly one, so the switch to losing lives is covered.
		while run.team.members.size()>1:
			game.squad.pop_front()
			run.team.volunteer().free()
		await crash(run)
		verify(game.lives==5 and run.team.members.is_empty() and game.squad.is_empty(),"The last friend must also protect")
	for i in 5:
		game.lives = 5-i
		await crash(run)
		verify(run.state==run.State.HURT and game.lives==4-i,"Contact must cost one life")
		await tick(60)
		if i<4:
			verify(run.state==run.State.RUNNING and run.safe_time>0 and is_equal_approx(run.mascot.scale.x,1.0),"No respawn")
	verify(game.layers.back().name=="Menu" and game.go.text.contains("yeniden dene"),"No game over screen")
	await check_layout()
	game.go.pressed.emit()
	await tick(3)
	verify(game.runner!=run and game.lives==5 and game.energy==energy and game.squad.size()==friends and game.runner.distance==0,"Retry is not clean")
	# Microbes are deadly, clots and plaque are only solid.
	var c = game.runner.course
	if not c.moving_walls.is_empty():
		verify(c.deadly(c.moving_walls[0].position+Vector3(0,-1.5,0.9)),"Microbe is harmless")
	for b in c.barriers:
		if b.get_meta("kind")!=c.MOVING:
			verify(not c.deadly(b.position+Vector3(0,-0.5,0.9)),"Static obstacle kills")
	await check_shots(game.runner)

func check_shots(run):
	var c = run.course
	var lent: bool = c.hazards.is_empty()
	spare_microbe(run)
	# Space shoots without jumping. E jumps.
	c.calm(500.0)
	c.last_lane = 0
	var h = c.hazards[0]
	h.launch(9.0,1)
	h.sway = 0
	var before: int = game.zapped
	key("run_fire",true)
	await tick(3)
	verify(run.shots.size()==1+(run.team.members.size() if run.team!=null else 0) and run.player.position.y<0.1,"Space should shoot, not jump")
	key("run_fire",false)
	await tick(30)
	verify(not h.active and game.zapped==before+1,"One shot must stop a walking microbe")
	key("run_leap",true)
	await tick(5)
	key("run_leap",false)
	verify(run.player.position.y>0.3,"E should jump")
	# Friends copy the jump shortly after, then land with the runner.
	var peak := 0.0
	for i in 20:
		await tick(1)
		if run.team!=null:
			peak = maxf(peak,run.team.members[0].position.y)
	verify(run.team==null or peak>1.0,"Friends should jump along")
	await tick(60)
	# The large microbe also falls to one shot and stops blocking the road.
	if not c.moving_walls.is_empty():
		var germ = c.moving_walls[0]
		var shot = preload("res://run/shot.gd").new()
		run.add_child(shot)
		shot.build(c,-germ.position.z-3.0,germ.position.x-c.center(-germ.position.z),1.0)
		run.shots.append(shot)
		var count: int = c.moving_walls.size()
		await tick(20)
		verify(c.moving_walls.size()==count-1 and not is_instance_valid(germ) and game.zapped==before+2,"One shot must stop a large microbe")
	for spec in c.track:
		if spec[1] in [-1,1]:
			verify(c.stops_shot(0.0,spec[0]) and not c.stops_shot(spec[1]*2.79,spec[0]),"Plaque should stop shots only on its side")
	# Arrivals start far away on the ground.
	c.calm(-5.0)
	c.move_hazards(0.02,0.0)
	var newcomer = c.hazards.filter(func(m): return m.active)
	verify(newcomer.size()==1 and newcomer[0].distance>30.0 and newcomer[0].position.y<2.2,"Microbes must walk in from the far end")
	c.calm(run.distance)
	if lent:
		c.hazards.pop_back().queue_free()

func check_order():
	game.go.pressed.emit()
	verify(game.runner==null and game.go.disabled and game.friend_buttons.size()==5,"Order must be asked before the first run")
	await check_layout()
	for i in [4,1,0]:
		game.friend_buttons[i].pressed.emit()
	game.toggle_order(1)
	game.confirm_order()
	verify(game.runner==null and game.go.disabled,"Started with an incomplete order")
	for i in [2,1,3]:
		game.toggle_order(i)
	await check_layout()
	var expected := [12,0,7,2,9]
	verify(game.order.map(func(i): return game.squad[i])==expected and not game.go.disabled,"Wrong order")

func check_variety():
	var layouts := {}
	for i in 12:
		var c = preload("res://run/course.gd").new()
		root.add_child(c)
		c.build(6+i%4)
		layouts[str(c.track)] = true
		for j in range(1,c.track.size()):
			verify(c.track[j][0]-c.track[j-1][0]>=12,"Shuffled obstacles too close")
			verify(c.track[j][1]<2 or c.track[j][1]!=c.track[j-1][1],"Unfair pair")
		c.free()
	verify(layouts.size()>8,"Courses repeat themselves")

func check_valve(run):
	# Sample whole beats far from the runner, then return the clock to its start.
	for v in run.course.valves:
		var low := 1.0
		var high := 0.0
		for i in 60:
			run.course.move_walls(i*0.05,0.0)
			low = minf(low,v.open)
			high = maxf(high,v.open)
		verify(low==0.0 and high==1.0,"Valve must fully open and close")
		# A runner between the leaflets keeps them open.
		v.open = 1.0
		for i in 60:
			run.course.move_walls(i*0.05,v.d)
			verify(v.open==1.0,"Valve closed on the runner")
		v.open = 0.0
	for v in run.course.valves:
		v.passed = false
	if run.course.stage==run.course.TISSUE:
		# An empty cell must not deliver.
		var cargo = run.oxygen
		var token = run.course.pickups[0]
		var home = token.position
		run.oxygen = 0
		token.position = run.player.position+Vector3.UP*0.85
		run.update_pickups()
		verify(token.visible and run.collected_count==0,"Delivered without oxygen")
		token.position = home
		run.oxygen = cargo

func solve(index: int):
	game.answer("x")
	game.advance()
	verify(game.active and not game.solved and game.stage==index and not game.go.visible,"Incorrect answer advanced")
	if game.runner != null:
		var run = game.runner
		var before = run.distance
		key("run_up",true)
		key("run_leap",true)
		await tick(45)
		stop()
		verify(run.distance==before and run.course.door.collision_layer!=0,"Movement bypassed quiz")
	await check_layout()
	verify(not game.feedback.text.contains(game.Q[index][5]) and (index==3 or not game.feedback.text.contains(game.Q[index][2])),"Wrong answer revealed the solution")
	var stack = game.feedback.get_parent()
	if index == 0:
		stack.get_child(1)._drop_data(Vector2.ZERO,"Amilaz")
	elif index == game.STOMACH:
		stack.get_child(2).value = 2
		stack.get_child(3).pressed.emit()
	else:
		for b in stack.find_children("*","Button",true,false):
			if b.text == game.Q[index][2]:
				b.pressed.emit()
	verify(not game.active and game.solved and game.go.visible,"Correct answer ignored")
	await check_layout()
	game.go.pressed.emit()
	if game.is_course(index):
		verify(game.stage==index and game.runner.course.door.collision_layer==0,"Must exit through open gate")
		key("run_up",true)
		for frame in 65:
			await physics_frame
			if game.stage!=index:
				break
		stop()
	verify(game.stage==index+1,"Stage did not advance exactly once")

func run():
	await check_bank()
	check_variety()
	game = load("res://Main.tscn").instantiate()
	root.add_child(game)
	await check_layout()
	game.lab()
	game.choose(0)
	game.undo()
	verify(game.go.disabled and game.deck.is_empty(),"Lab undo failed")
	# Five cards make a team, even when they all come from one group.
	for i in 4:
		game.choose(6)
	verify(game.go.disabled,"Four cards should not start")
	for i in 3:
		game.choose(6)
	verify(not game.go.disabled and game.deck.size()==5,"Unbalanced team rejected")
	game.go.pressed.emit()
	verify(game.roster_buttons.size()==15 and game.chosen==0,"Runner should come from all foods")
	game.go.pressed.emit()
	game.auto_order()
	game.go.pressed.emit()
	await tick(4)
	verify(game.runner!=null and game.runner.team.foods==[6,6,6,6,6] and game.energy==0 and game.shield==15,"Unbalanced team cannot run")
	game.abandon()
	game.lab()
	game.balanced()
	verify(not game.go.disabled,"Balanced deck rejected")
	await check_layout()
	game.start()
	for i in 15:
		game.pick_runner(i)
		verify(game.chosen==i and game.preview.get_child_count()==1,"Model selection failed")
	game.pick_runner(11)
	await check_layout()
	await check_order()
	game.go.pressed.emit()
	for i in game.Q.size():
		if i == 6:
			verify(game.runner==null and game.layers.back().name=="Map","Circulation needs an introduction")
			await check_layout()
			game.quiz()
			verify(not game.active,"Quiz opened before the run")
			verify(game.lives==5,"Circulation should start with full lives")
			game.go.pressed.emit()
		if i == 11:
			verify(game.runner==null and game.layers.back().name=="Map","Excretion needs an introduction")
			await check_layout()
			game.quiz()
			verify(not game.active,"Quiz opened before the kidney run")
			game.go.pressed.emit()
		if i == 15:
			verify(game.runner==null and game.layers.back().name=="Map" and game.lives==5,"Last system needs an introduction")
			await check_layout()
			game.go.pressed.emit()
		if game.is_course(i):
			await play_course(i)
			if not game.active:
				quit(1)
				return
		else:
			await check_layout()
			game.quiz()
		verify(game.stage==i,"Wrong index")
		await solve(i)
	await check_layout()
	verify(game.layers.back().name=="Report" and game.mistakes==26 and game.cleared_guards==9 and hosts==[3,3,3],"Incorrect report")
	game.menu()
	game.quick_start()
	verify(game.squad==null and game.energy==20,"Old team kept")
	game.go.pressed.emit()
	await tick(4)
	verify(game.cleared_guards==0 and game.mistakes==0,"Stale challenges")
	verify(game.runner.team==null and game.squad.is_empty(),"Quick start should run without a team")
	game.toggle_pause()
	game.runner.set_pace(0.1)
	game.abandon()
	await process_frame
	verify(Engine.time_scale==1.0,"Slow motion outlived the run")
	verify(game.runner==null and game.stage==0 and game.backdrop.visible,"Restart failed")
	print("PASS" if failures==0 else "FAIL: %d" % failures)
	quit(0 if failures==0 else 1)
