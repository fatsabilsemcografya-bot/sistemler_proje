extends Node
## Only added to the browser test build. Lets the page jump to a course and send touch input.
var game
var callbacks := []

func _ready():
	expose("oyunaGit",jump)
	expose("oyunTusu",press)
	expose("oyunMenu",home)
	JavaScriptBridge.eval("window.oyunHazir && window.oyunHazir()",true)

func expose(js_name: String, method: Callable):
	# Keep a reference, otherwise the callback is freed.
	var callback = JavaScriptBridge.create_callback(method)
	callbacks.append(callback)
	JavaScriptBridge.get_interface("window")[js_name] = callback

func reset():
	game = get_tree().current_scene
	if game.runner != null:
		game.remove_course()
	game.solved = false
	game.backdrop.show()

func home(_args):
	reset()
	game.menu()

func jump(args):
	game = get_tree().current_scene
	# Reuse the team the player built, otherwise preview a ready one.
	var built: bool = game.custom_team and game.deck.size()==game.TEAM_SIZE
	var foods: Array = game.deck.duplicate()
	var leader: int = game.chosen if built else 11
	reset()
	if args.size()>1 and bool(args[1]):
		game.lab()
		game.balanced()
		if built:
			game.deck = foods
			game.refresh()
		game.start()
	else:
		game.quick_start()
	game.pick_runner(leader)
	game.stage = int(args[0])
	if not game.is_course(game.stage):
		game.stage = 0
	# Courses after the lungs start with cargo so delivery can be tried directly.
	game.oxygen = 8 if game.stage > game.LUNGS-3 else 0
	if game.custom_team and game.stage == game.FIRST_OTHER_SYSTEM:
		game.choose_order()
	else:
		game.begin_course()

func press(args):
	var action := "run_"+str(args[0])
	game = get_tree().current_scene
	# Space means fire from the bloodstream on, so the jump button uses the other action there.
	if action == "run_jump" and game.stage >= game.FIRST_OTHER_SYSTEM:
		action = "run_leap"
	if not InputMap.has_action(action):
		return
	if args[1]:
		Input.action_press(action)
	else:
		Input.action_release(action)
