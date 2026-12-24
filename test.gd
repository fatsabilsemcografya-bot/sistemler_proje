extends SceneTree

func _initialize():
	call_deferred("run")

func check_layout(game):
	await process_frame
	await process_frame
	for l in game.layers:
		var r = l.get_node("Root/Card").get_global_rect()
		print(l.name,r)
		assert(Rect2(0,0,1280,720).encloses(r))

func run_nephron(game):
	var track = game.feedback.get_parent().get_children().filter(func(c): return c.has_signal("finished"))[0]
	var reserve = game.reserve
	track.move(1)
	track.add("Üre",1)
	track.items[0].x = track.RUNNER_X
	track.step(0.01)
	assert(game.mistakes == 9 and track.collected == 0 and game.active)
	for frame in 6000:
		if track.over:
			break
		# Atıklar geçmeden şerit değiştirme.
		if not track.items.any(func(it): return absf(it.x-track.RUNNER_X) < 45):
			for item in track.items:
				if item.id in track.USEFUL and item.x > track.RUNNER_X:
					track.move(item.lane)
					break
		track.step(1.0/60)
	assert(track.over and track.collected == track.GOAL)
	assert(game.mistakes == 9 and game.reserve == reserve)

func run():
	var game = load("res://Main.tscn").instantiate()
	root.add_child(game)
	await check_layout(game)
	game.lab()
	game.choose(0)
	game.undo()
	assert(game.go.disabled and game.deck.is_empty())
	game.balanced()
	assert(not game.go.disabled)
	await check_layout(game)
	game.start()
	for i in 10:
		if game.layers.back().name == "Map":
			await check_layout(game)
			game.quiz()
		assert(game.stage == i)
		game.answer("x")
		assert(game.active and game.combo == 0)
		if i == 0:
			game.feedback.get_parent().get_child(1)._drop_data(Vector2.ZERO,"Amilaz")
		elif i == 2:
			var stack = game.feedback.get_parent()
			stack.get_child(2).value = 2
			stack.get_child(3).pressed.emit()
		elif i == 7:
			run_nephron(game)
		else:
			game.answer(game.Q[i][2])
		assert(not game.active and game.go.visible)
		await check_layout(game)
		game.go.pressed.emit()
	await check_layout(game)
	assert(game.layers.back().name == "Report" and game.mistakes == 11)
	print("PASS")
	quit()
