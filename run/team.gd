extends Node3D
## The chosen friends copy the runner: they run, turn, jump, stop and shoot a moment later.
## In the bloodstream they also jump in front of microbes, one friend for each attack.
const Mascot = preload("res://run/mascot.gd")
const SIZE := 0.42
const PER_ROW := 7
const ROW_GAP := 0.8
const FIRST_ROW := 1.3
var course
var members: Array[Node3D] = []
var foods: Array = []
# The runner's recent moves, newest last.
var moves: Array[Dictionary] = []
var clock := 0.0

func build(track, chosen_foods: Array):
	course = track
	foods = chosen_foods.duplicate()
	for food in foods:
		var friend := Mascot.new()
		# Small on screen, so fewer polygons are enough.
		friend.art._ball.radial_segments = 12
		friend.art._ball.rings = 7
		friend.art._ring.rings = 20
		friend.art._ring.ring_segments = 6
		friend.build(food)
		friend.scale = Vector3.ONE*SIZE
		add_child(friend)
		members.append(friend)
	follow(0.0,0.0,Vector3.ZERO,Vector3.ZERO,true)

func delay(i: int) -> float:
	# About the time the runner needs to cover the gap, plus a small ripple along the row.
	return 0.16+(i/PER_ROW)*0.1+(i%PER_ROW)*0.018

func move_at(time: float) -> Dictionary:
	for k in range(moves.size()-1,-1,-1):
		if moves[k].time <= time:
			return moves[k]
	return moves[0]

func spot(i: int, distance: float, move: Dictionary) -> Vector3:
	var row := i/PER_ROW
	var in_row := mini(PER_ROW,members.size()-row*PER_ROW)
	var d := distance-FIRST_ROW-row*ROW_GAP
	var half := (in_row-1)*0.5*0.84
	var side := clampf(move.side,half-3.8,3.8-half)+(i%PER_ROW)*0.84-half
	var y: float = move.height
	for spec in course.track:
		if spec[1] == 0:
			# Clear a hurdle even when the runner only just made it.
			y = maxf(y,1.35*(1-smoothstep(0.3,1.7,absf(d-spec[0]))))
	return course.point(side,y,d)

func follow(dt: float, distance: float, offset: Vector3, velocity: Vector3, grounded: bool):
	clock += dt
	moves.append({time=clock,side=offset.x,height=maxf(0,offset.y),velocity=velocity,grounded=grounded})
	while moves.size() > 2 and moves[1].time < clock-0.6:
		moves.pop_front()
	for i in members.size():
		var move := move_at(clock-delay(i))
		members[i].position = spot(i,distance,move)
		members[i].animate(dt,move.velocity,move.grounded)

## One friend leaps at the attacker. Returns the food that was lost.
func sacrifice(target: Vector3) -> int:
	var friend: Node3D = members.pop_front()
	var food: int = foods.pop_front()
	var leap := friend.create_tween()
	leap.tween_property(friend,"position",target,0.09)
	leap.tween_property(friend,"position",target+Vector3(randf_range(-1.6,1.6),2.6,-0.8),0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	leap.parallel().tween_property(friend,"rotation",Vector3(5.0,2.0,4.0),0.5)
	leap.parallel().tween_property(friend,"scale",Vector3.ONE*0.02,0.5).set_ease(Tween.EASE_IN)
	leap.tween_callback(friend.queue_free)
	return food
