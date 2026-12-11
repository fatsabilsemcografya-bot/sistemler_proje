extends SceneTree

var game
var failures := 0
var expected_route := ["Ağız","Yutak","Yemek borusu","Mide","İnce bağırsak","Kalın bağırsak"]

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
	for action in ["run_left","run_right","run_up","run_down","run_jump"]:
		key(action,false)

func tick(n: int):
	for i in n:
		await physics_frame

func play_course(index: int):
	var run = game.runner
	var track = run.course.TRACKS[index]
	verify(game.Q[index][0] == expected_route[index],"Wrong stop")
	verify(run.course.door.collision_layer != 0,"Gate initially open")
	verify(game.chosen == 11 and run.mascot.torso.get_child_count()>0,"Lost runner")
	game.quiz()
	game.advance()
	verify(not game.active and game.stage==index,"Bypassed track")
	await tick(3)
	if index==0:
		key("run_up",true)
		await tick(110)
		verify(run.distance>8.9 and run.distance<10,"A hurdle must stop the runner")
		var before = run.distance
		game.toggle_pause()
		await tick(8)
		verify(is_equal_approx(before,run.distance),"Pause failed")
		game.toggle_pause()
	var jumped := false
	var lateral := false
	for frame in 1600:
		if run.state == run.State.QUESTION:
			break
		var target := 0.0
		var should_jump := false
		for obstacle in track:
			var ahead: float = obstacle[0]-run.distance
			if ahead < -1.1:
				continue
			target = obstacle[1]*2.6
			should_jump = obstacle[1]==0 and ahead>0 and ahead<2.9 and run.player.is_on_floor()
			break
		var x: float = run.player.position.x-run.course.center(run.distance)
		key("run_up",true)
		key("run_jump",should_jump)
		key("run_right",x<target-0.32)
		key("run_left",x>target+0.32)
		await physics_frame
		jumped = jumped or run.player.position.y>1.25
		lateral = lateral or absf(x)>1.75
	stop()
	verify(jumped and lateral,"Need to jump and strafe")
	verify(game.active and run.state==run.State.QUESTION,"Missed question at "+str(run.player.position))
	verify(run.collected_count>0,"ATP not collected")
	print(expected_route[index],"  distance=",run.distance,"  pickups=",run.collected_count)
	if not game.active:
		quit(1)
		await process_frame

func solve(index: int):
	game.answer("x")
	game.advance()
	verify(game.active and not game.solved and game.stage==index and not game.go.visible,"Incorrect answer advanced")
	if game.runner != null:
		var run = game.runner
		var before = run.distance
		key("run_up",true)
		key("run_jump",true)
		await tick(45)
		stop()
		verify(run.distance==before and run.course.door.collision_layer!=0,"Movement bypassed quiz")
	await check_layout()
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
	if index<6:
		verify(game.stage==index and game.runner.course.door.collision_layer==0,"Must exit through open gate")
		key("run_up",true)
		for frame in 65:
			await physics_frame
			if game.stage!=index:
				break
		stop()
	verify(game.stage==index+1,"Stage did not advance exactly once")

func run():
	game = load("res://Main.tscn").instantiate()
	root.add_child(game)
	await check_layout()
	game.lab()
	game.choose(0)
	game.undo()
	verify(game.go.disabled and game.deck.is_empty(),"Lab undo failed")
	for i in 13:
		game.choose(1)
	game.choose(7)
	game.choose(12)
	game.start()
	game.pick_runner(11)
	verify(game.chosen==1 and game.roster_buttons.size()==3,"Allowed unselected runner")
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
	game.go.pressed.emit()
	for i in game.Q.size():
		if i < 6:
			await play_course(i)
		elif i<10:
			await check_layout()
			game.quiz()
		verify(game.stage==i,"Wrong index")
		await solve(i)
	await check_layout()
	verify(game.layers.back().name=="Report" and game.mistakes==11,"Incorrect report")
	game.menu()
	game.quick_start()
	game.go.pressed.emit()
	await tick(4)
	game.toggle_pause()
	game.abandon()
	verify(game.runner==null and game.stage==0 and game.backdrop.visible,"Restart failed")
	print("PASS" if failures==0 else "FAIL: %d" % failures)
	quit(0 if failures==0 else 1)
