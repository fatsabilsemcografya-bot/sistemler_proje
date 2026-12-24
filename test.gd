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
	assert(game.FOOD.size() == 15 and game.HERO.size() == 15 and game.CAST.size() == game.Q.size())
	game.start()
	for i in 10:
		if game.layers.back().name == "Map":
			await check_layout(game)
			game.quiz()
		assert(game.stage == i and not game.friend.visible)
		game.answer("x")
		assert(game.active and game.combo == 0)
		if i == 0:
			game.feedback.get_parent().get_child(1)._drop_data(Vector2.ZERO,"Amilaz")
		elif i == 2:
			var stack = game.feedback.get_parent()
			stack.get_child(2).value = 2
			stack.get_child(3).pressed.emit()
		else:
			game.answer(game.Q[i][2])
		assert(not game.active and game.go.visible and game.friend.visible)
		await check_layout(game)
		game.go.pressed.emit()
	await check_layout(game)
	assert(game.layers.back().name == "Report" and game.mistakes == 10)
	print("PASS")
	quit()
