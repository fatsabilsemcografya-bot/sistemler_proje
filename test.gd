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

# Koşuyu gerçek zamanı beklemeden, sabit adımlarla oynar
func play_run(game,kind):
	var r = game.run(kind)
	r.set_process(false)
	var wrong_done = false
	var steps = 0
	while not r.over:
		steps += 1
		assert(steps < 60*240)
		if r.gate:
			var target = r.gate.names.find(r.STOPS[r.stop][3][0])
			if not wrong_done and r.stop == 1:
				target = (target+1)%3
			if r.lane != target:
				r.move(signi(target-r.lane))
		else:
			for item in r.items: # Üç şeritten biri her zaman açık olmalı
				if item.block and item.lane == r.lane and item.node.position.x-r.HERO_X < 260 and item.node.position.x > r.HERO_X:
					var free = [0,1,2].filter(func(l): return not r.items.any(func(o): return o.block and o.lane == l and absf(o.node.position.x-item.node.position.x) < 200))
					assert(not free.is_empty())
					r.move(signi(free[0]-r.lane))
					break
		var before = r.wrong
		r.step(1.0/60)
		wrong_done = wrong_done or r.wrong > before
	assert(r.wrong == 1 and r.stop == r.STOPS.size() and game.loot[kind] > 0)
	print("RUN ",kind," ",steps/60," sn, toplanan ",game.loot[kind],", çarpma ",r.hits)
	assert(game.layers.back().name == "Quiz")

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
			if game.RUN_AT.has(i):
				play_run(game,game.RUN_AT[i])
			else:
				game.quiz()
		assert(game.stage == i and not game.friend.visible)
		game.answer("x")
		assert(game.active and game.combo == 0)
		if i == 0:
			game.feedback.get_parent().get_child(1)._drop_data(Vector2.ZERO,game.Q[0][2])
		elif i == 2:
			var stack = game.feedback.get_parent()
			stack.get_child(2).value = int(game.Q[2][2])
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
