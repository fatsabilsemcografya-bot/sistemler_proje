extends Node
## Only added to the browser test build. Lets the page jump to a course and send touch input.
var game
var callbacks := []
var runner := 11
var picks := []
var picked := false

func _ready():
	expose("oyunaGit",jump)
	expose("oyunTakim",choose_team)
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
	# The first visit asks for a runner and friends. Later jumps reuse that choice.
	game = get_tree().current_scene
	# The squad exists once the player has left the team screen. A choice in progress counts too.
	if game.squad != null or not game.friends.is_empty():
		picked = true
		runner = game.chosen
		picks = game.friends.duplicate()
	var known: bool = game.ordered
	open_tour(int(args[0]))
	if picked:
		game.pick_runner(runner)
		game.friends = picks.duplicate()
		game.team_chosen = true
		# The order is asked at the start of circulation, and once for a jump further in.
		if game.stage == game.FIRST_OTHER_SYSTEM or (game.stage > game.FIRST_OTHER_SYSTEM and not known):
			game.choose_order()
		else:
			game.ordered = known
			game.begin_course()

func choose_team(args):
	open_tour(int(args[0]))

func open_tour(stage: int):
	reset()
	game.quick_start()
	game.pick_runner(runner)
	game.stage = clampi(stage,0,game.RUN_STAGES-1)
	# Courses after the lungs start with cargo so delivery can be tried directly.
	game.oxygen = 8 if game.stage > game.LUNGS-3 else 0

func press(args):
	var action := "run_"+str(args[0])
	game = get_tree().current_scene
	# Space means fire in the bloodstream, so the jump button uses the other action there.
	if action == "run_jump" and game.stage >= game.FIRST_OTHER_SYSTEM:
		action = "run_leap"
	if not InputMap.has_action(action):
		return
	if args[1]:
		Input.action_press(action)
	else:
		Input.action_release(action)
