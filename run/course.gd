extends Node3D
## Course coordinates use positive distance down the track, negative world Z.
const Parts = preload("res://run/parts.gd")
const HALF_WIDTH := 4.2
const PALETTES = [
	["641634","ff8e92","e75570"], ["471640","f681ab","d24f7a"],
	["391747","c6669e","a94e89"], ["801438","ff9461","dc5355"],
	["6c2042","ffac7f","d96469"], ["3f1d57","ed81a2","b65586"],
	["3a0f33","b8476b","93305a"], ["4a2352","ffb3bd","c9617f"],
	["6e0f1e","ff6a55","d63a3f"], ["52203a","f59a8c","bf4f63"],
	["4b1230","f0647c","b93a5c"], ["6b2f12","ffb070","d9793f"],
	["5a1f3c","ff9d8f","cf5f6b"], ["6a3b0a","ffc766","dd9a34"],
	["174a4c","8fdcc0","4d9d8c"], ["1d1650","8d7bff","5a49b8"]
]
# [distance, opening] with jumps, left/right openings or a moving centre wall.
const MOVING := 2
# Paired heart valve leaflets that open with the beat and seal behind the runner.
const VALVE := 3
const FIRST_VESSEL := 6
const LUNG := 7
const TISSUE := 9
const FIRST_KIDNEY := 10
const CAPSULE := 10
const TUBULE := 11
const URETER := 12
const BLADDER := 13
const FIRST_COORDINATION := 14
const IMMUNE := 14
const NERVE := 15
const TRACKS = [
	[[14,0],[28,1],[42,0],[56,-1],[70,1],[84,0]],
	[[14,-1],[27,0],[42,1],[56,MOVING],[70,0],[85,-1],[98,0]],
	[[14,0],[28,1],[41,-1],[56,0],[70,MOVING],[83,1],[98,0],[112,MOVING]],
	[[14,-1],[28,0],[42,MOVING],[55,1],[70,-1],[83,0],[98,MOVING],[112,-1],[126,0]],
	[[14,0],[28,MOVING],[41,0],[56,-1],[69,1],[84,MOVING],[98,0],[112,1],[126,MOVING],[140,0]],
	[[14,-1],[27,1],[42,MOVING],[55,0],[70,-1],[84,0],[97,MOVING],[112,1],[125,-1],[140,MOVING],[154,0]],
	[[14,0],[28,1],[42,VALVE],[56,0],[70,MOVING],[84,-1],[98,VALVE]],
	[[14,-1],[28,MOVING],[42,0],[56,1],[70,0],[84,MOVING],[98,-1]],
	[[14,1],[28,VALVE],[42,0],[56,MOVING],[70,VALVE],[84,-1],[98,0],[112,1]],
	[[14,0],[28,-1],[42,MOVING],[56,0],[70,1],[84,VALVE],[98,MOVING],[112,0]],
	[[14,0],[28,VALVE],[42,-1],[56,0],[70,VALVE],[84,1],[98,MOVING]],
	[[14,1],[28,0],[42,-1],[56,MOVING],[70,0],[84,1],[98,-1]],
	[[14,VALVE],[28,0],[42,1],[56,VALVE],[70,MOVING],[84,0],[98,VALVE],[112,-1]],
	[[14,-1],[28,MOVING],[42,0],[56,1],[70,MOVING],[84,0],[98,-1],[112,VALVE]],
	[[14,0],[28,MOVING],[42,1],[56,VALVE],[70,0],[84,MOVING],[98,-1],[112,0]],
	[[14,0],[28,1],[42,0],[56,VALVE],[70,0],[84,MOVING],[98,0],[112,-1],[126,0]]
]
# Microbes on the road at the same time, per course.
const SWARM = {0:1,1:1,2:2,3:2,4:2,5:2,FIRST_VESSEL:2,LUNG:2,8:3,TISSUE:3,IMMUNE:3}
const HORIZON := 34.0
const GUT_ENEMIES = ["Çürük bakterisi","Boğaz virüsü","Zararlı mikrop","Mide bakterisi","Zararlı bakteri","Zararlı bakteri"]
var calm_until := 1.0
var swarm_delay := 0.0
var last_lane := 0
const ENCOUNTERS = [1,1,1,2,2,2,0,0,0,0,0,0,0,0,0,0]
var stops: Array[float] = []
var moving_walls: Array[AnimatableBody3D] = []
var clots: Array[PhysicsBody3D] = []
var hazards: Array[Node3D] = []
var valves: Array[Dictionary] = []
# Difficulty restarts at a medium level when the runner enters the bloodstream.
var level: int
# The layout in use. Vessel courses are reshuffled on every visit.
var track := []
var art := Parts.new()
var stage: int
var finish: float
var barriers: Array[PhysicsBody3D] = []
var pickups: Array[Node3D] = []
var door: StaticBody3D
var halo: MeshInstance3D
var portal := MeshInstance3D.new()
var rng := RandomNumberGenerator.new()

func center(d: float) -> float:
	return (1.1+level*0.18)*sin(d*0.12)

func point(x: float, y: float, d: float) -> Vector3:
	return Vector3(center(d)+x,y,-d)

func build(index: int):
	stage = index
	level = stage if stage<FIRST_VESSEL else (stage-4 if stage<FIRST_KIDNEY else (stage-8 if stage<FIRST_COORDINATION else stage-10))
	rng.seed = stage + 577
	track = TRACKS[stage] if stage<FIRST_VESSEL else shuffled(TRACKS[stage])
	finish = track.back()[0] + 14.0
	plan_encounters(track)
	lighting()
	surface(true)
	surface(false)
	# Continuous floor supports the entire ribbon. The player follows its side limits.
	solid(self,Vector3(0,-0.5,-finish/2),Vector3(17,1,finish+20))
	scenery()
	for spec in track:
		if spec[1] == VALVE:
			valve(spec[0])
			pickup(point(0,0.94,spec[0]+2.0))
			continue
		barrier(spec[0], spec[1])
		if spec[1] == 0:
			pickup(point(0,2.30,spec[0]))
		elif spec[1] == MOVING:
			for side in [-1,1]:
				pickup(point(side*2.92,0.94,spec[0]-1.5))
		else:
			pickup(point(2.79*spec[1],0.94,spec[0]-1.0))
	if stage in [LUNG,TISSUE]:
		# Gas exchange happens all along the capillaries.
		for i in track.size():
			pickup(point([-1.9,1.9][i%2],0.89,track[i][0]+7.0))
	elif stage >= TUBULE:
		for i in track.size():
			var side: float = [-1.9,1.9][i%2]
			if stage == TUBULE:
				# Reabsorption: one useful molecule, one waste molecule to leave alone.
				pickup(point(side,0.89,track[i][0]+6.0))
				pickup(point(-side,0.89,track[i][0]+6.0),UREA)
			else:
				pickup(point(side,0.89,track[i][0]+7.0))
	pickup(point(0,0.89,4))
	pickup(point(0,0.89,finish-6))
	gate()
	if SWARM.has(stage):
		oncoming()

func shuffled(plan: Array) -> Array:
	var kinds := plan.map(func(spec): return spec[1])
	while true:
		kinds.shuffle()
		var fair := true
		for i in range(1,kinds.size()):
			# Two valves or two microbes in a row would mean standing still too long.
			if kinds[i]==kinds[i-1] and kinds[i] in [VALVE,MOVING]:
				fair = false
		if fair:
			break
	var result := []
	for i in plan.size():
		var shift := 0 if i in [0,plan.size()-1] else randi_range(-1,1)
		result.append([plan[i][0]+shift,kinds[i]])
	return result

func oncoming():
	for i in SWARM[stage]:
		var hazard := preload("res://run/hazard.gd").new()
		add_child(hazard)
		# Throat microbes are viruses, the rest of the gut has bacteria.
		hazard.build(self,(i+stage)%2==0 if stage>=FIRST_VESSEL else stage==1)
		hazards.append(hazard)

func calm(distance: float):
	# Nothing attacks until the runner sets off again.
	for hazard in hazards:
		hazard.rest()
	calm_until = distance+1.0
	swarm_delay = 0.0

func move_hazards(dt: float, runner: float):
	for hazard in hazards:
		hazard.advance(dt,runner)
	swarm_delay -= dt
	if runner < calm_until or swarm_delay > 0:
		return
	# Enter at the far end of the visible road, always on the ground.
	var start := minf(runner+HORIZON,finish-5.0)
	if start-runner < 15.0:
		return
	for hazard in hazards:
		if hazard.active and absf(hazard.distance-start) < 5.0:
			return
	for hazard in hazards:
		if not hazard.active:
			last_lane = (last_lane+randi_range(1,2))%3
			hazard.launch(start,last_lane)
			swarm_delay = randf_range(1.2,2.8)
			return

func microbes() -> Array:
	var found: Array = hazards.filter(func(h): return h.active)
	if stage >= FIRST_VESSEL:
		found.append_array(moving_walls)
	return found

func destroy(microbe: Node3D):
	if microbe is AnimatableBody3D:
		moving_walls.erase(microbe)
		barriers.erase(microbe)
		microbe.queue_free()
	else:
		microbe.rest()

func stops_shot(x: float, d: float) -> bool:
	# Plaque and closed valves are solid. Shots fly over low clots.
	for spec in track:
		if absf(spec[0]-d) < 0.5 and spec[1] in [-1,1]:
			if x*spec[1] < 5.05+level*0.16-HALF_WIDTH:
				return true
	if stage < FIRST_VESSEL:
		# Sliding walls of the gut are solid, not microbes.
		for wall in moving_walls:
			if absf(-wall.position.z-d) < 0.5 and absf(wall.position.x-center(d)-x) < 1.91:
				return true
	for v in valves:
		if absf(v.d-d) < 0.5 and v.open < 0.35:
			return true
	return false

func attacker(at: Vector3) -> Node3D:
	for hazard in hazards:
		if hazard.touches(at):
			return hazard
	if stage >= FIRST_VESSEL:
		for germ in moving_walls:
			if absf(germ.position.z-at.z)<0.93 and absf(germ.position.x-at.x)<2.2:
				return germ
	return null

func deadly(at: Vector3) -> bool:
	return attacker(at) != null

func respawn_point(d: float) -> float:
	# Just past the last obstacle that was fully cleared.
	var safe := 0.0
	for spec in track:
		if spec[0] < d-1.2:
			safe = spec[0]+1.9
	return safe

func plan_encounters(track: Array):
	if ENCOUNTERS[stage] == 0:
		return
	# Pick midpoints of open stretches, keeping a full obstacle between stops.
	var gaps := [randi_range(1,track.size()-3)]
	if ENCOUNTERS[stage] == 2:
		var split := track.size()/2
		gaps = [randi_range(1,split-2), randi_range(split,track.size()-3)]
	for gap in gaps:
		stops.append((track[gap][0]+track[gap+1][0])*0.5)

func move_walls(time: float, distance: float):
	for wall in moving_walls:
		var d := -wall.position.z
		# Do not squeeze the player against the edge while crossing the opening.
		if absf(d-distance)>0.79:
			var pace: float = wall.get_meta("pace",1.0)
			var phase: float = wall.get_meta("phase",d)
			wall.position.x = center(d)+1.68*sin(time*(1.55+level*0.12)*pace+phase)
	for clot in clots:
		# Clots swell out of the vessel floor early enough to react.
		var ahead := -clot.position.z-distance
		var h: float = clot.get_meta("height")
		clot.position.y = lerpf(h*0.5,-h*0.62,smoothstep(9.5,13.5,ahead))
	for v in valves:
		if distance > v.d+0.95:
			v.passed = true
		var target := 0.0 if v.passed else smoothstep(-0.3,0.3,sin(time*2.3+v.d))
		if not v.passed and hazards.any(func(h): return h.active and absf(h.distance-v.d)<2.4):
			# A microbe pushes the leaflets apart.
			target = 1.0
		if absf(v.d-distance)<1.0 and not v.passed:
			# Never close on a runner who is already between the leaflets.
			target = maxf(target,v.open)
		v.open = target
		for i in 2:
			v.leaves[i].position.x = center(v.d)+(2*i-1)*(2.15+2.1*target)

func lighting():
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(PALETTES[stage][0])
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("fff1ec")
	env.ambient_light_energy = 0.62
	env.fog_enabled = true
	env.fog_light_color = Color(PALETTES[stage][0]).lerp(Color("ffa59d"),0.33)
	env.fog_density = 0.022
	env.fog_height_density = 0
	world.environment = env
	add_child(world)
	for i in 2:
		var sun := DirectionalLight3D.new()
		sun.rotation_degrees = [Vector3(-44,-38,0),Vector3(-20,154,0)][i]
		sun.light_color = [Color("fff1dd"),Color("ffbbbc")][i]
		sun.light_energy = [1.38,0.91][i]
		add_child(sun)

func surface(tunnel: bool):
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segments := 56 if tunnel else 2
	var radius: float = [7.6,6.5,6.1,10.0,7.7,7.1,8.4,6.6,7.6,6.6,8.0,6.6,6.3,10.0,7.4,7.2][stage]
	for row in range(-18,int(finish+20)*2):
		var d := row/2.0
		for j in segments+1:
			var t := float(j)/segments
			if tunnel:
				var a := t*TAU
				var r := radius + 0.35*cos(d*1.4+sin(a*3.0)) + 0.22*sin(5.0*a+d*0.75)
				if stage == 3:
					r += 1.8*sin(0.14*d)
				st.set_uv(Vector2(a,d))
				st.add_vertex(point(cos(a)*r,2.35+sin(a)*r*0.87,d))
			else:
				st.set_uv(Vector2(t*2-1,d))
				st.add_vertex(point((2*t-1)*HALF_WIDTH,0,d))
			if row > -18 and j>0:
				var k := (row+18)*(segments+1)+j
				for idx in [k-segments-2,k-segments-1,k,k,k-1,k-segments-2]:
					st.add_index(idx)
	var mat := ShaderMaterial.new()
	if tunnel:
		mat.shader = preload("res://run/tissue.gdshader")
		mat.set_shader_parameter("shadow_color",Color(PALETTES[stage][0]))
		mat.set_shader_parameter("lit_color",Color(PALETTES[stage][1]))
		mat.set_shader_parameter("folds",[0.5,1.6,2.1,0.75,1.15,1.8,0.8,1.3,1.0,1.4,1.2,1.7,2.1,0.7,1.1,0.6][stage])
		mat.set_shader_parameter("drift",2.6 if stage==2 else (1.7 if stage>=FIRST_VESSEL else 0.0))
	else:
		mat.shader = preload("res://run/road.gdshader")
		mat.set_shader_parameter("ground",Color(PALETTES[stage][2]))
	st.set_material(mat)
	var body := MeshInstance3D.new()
	body.mesh = st.commit()
	add_child(body)

func scenery():
	for d in range(-6,int(finish)+10,2):
		for side in [-1,1]:
			var height := rng.randf_range(1.8,3.1)
			var pink := ["f7798a","ef596e","cc426e"][rng.randi_range(0,2)] as String
			var base := point(side*5.2,-0.55,d)
			art.ball(self,base,Vector3(2.6,height,3.7),pink)
			match stage:
				0:
					# Teeth grow from two rows of rounded gums.
					var tooth := base + Vector3(0,1.55,0)
					art.ball(self,tooth,Vector3(1.62,height+0.55,1.86),"fff6dc")
					art.ball(self,tooth+Vector3(0,0.85,0),Vector3(1.59,1.53,1.73),"fff6dc")
					art.ball(self,point(side*5.05,6.27,d),Vector3(1.98,3.94,1.97),"fff6dc")
				1:
					art.ball(self,point(side*5.82,2.2,d),Vector3(2.45,height*1.45,3.5),pink)
					if d % 8 == 0:
						art.ball(self,point(side*4.74,3.0,d),Vector3(1.24,2.35,1.82),"f48494")
				2:
					if side==1:
						var muscle := art.ring(self,point(0,2.35,d),Vector3(6.27,8.1,5.44),pink)
						muscle.rotation.x = PI/2
				3:
					for j in 3:
						var r := rng.randf_range(0.16,0.85)
						art.ball(self,point(side*rng.randf_range(4.7,7.5),rng.randf_range(0.25,4.0),d+j*0.54),Vector3.ONE*r,"ffb627")
				4:
					for j in 5:
						var high := rng.randf_range(2.4,6.2)
						var villus := art.ball(self,point(side*rng.randf_range(4.82,6.7),high*0.33,d+j*0.43),Vector3(0.8,high,0.87),pink if j%2 else "ffa178")
						villus.rotation.z = side*rng.randf_range(-0.12,0.23)
				5:
					art.ball(self,point(side*6.18,1.8,d),Vector3(3.44,6.6,3.82),pink)
					art.ball(self,point(side*4.72,1.76,d),Vector3(0.55,0.81,0.58),"4fdce8")
				6,8:
					# Muscle columns and tendon-like cords line the heart chambers.
					var column := art.ball(self,point(side*5.9,2.4,d),Vector3(1.7,6.8,1.9),["8d2b52","d8343f"][stage/8])
					column.rotation.z = side*0.2
					if d%6 == 0:
						art.disk(self,point(side*5.1,3.4,d),Vector3(0.12,5.6,0.12),"ffd9c4").rotation.z = side*0.42
						drifting_cell(side,d)
				7:
					# Alveoli cluster like grapes around the capillary.
					for j in 5:
						var r := rng.randf_range(1.1,2.0)
						art.ball(self,point(side*rng.randf_range(5.3,6.6),rng.randf_range(0.8,5.2),d+j*0.4),Vector3.ONE*r,["ffc2cc","f79fb4","bfe6f7"][j%3])
				9:
					# Tissue cells with a visible nucleus wait for oxygen.
					art.ball(self,point(side*5.6,1.9,d),Vector3(2.0,2.7,2.3),"f6a68f" if d%4 else "f2c08d")
					art.ball(self,point(side*4.72,2.0,d),Vector3(0.6,0.85,0.8),"7446a6")
					if d%8 == 0:
						drifting_cell(side,d)
				CAPSULE:
					# Looping capillaries of the glomerulus surround the capsule.
					for j in 2:
						var loop := art.ring(self,point(side*rng.randf_range(5.2,6.4),rng.randf_range(1.2,4.6),d+j),Vector3(1.5,3.4,1.5),["d8283f","a81a35"][j])
						loop.rotation = Vector3(rng.randf_range(0.6,1.7),rng.randf_range(-0.7,0.7),0)
					art.ball(self,point(side*4.8,2.1,d),Vector3(0.9,0.75,0.9),"c79be8")
				TUBULE:
					# Cuboidal cells with a nucleus and a brush border.
					art.ball(self,point(side*5.6,2.0,d),Vector3(2.2,3.0,2.1),"ffb37d" if d%4 else "f79a63")
					art.ball(self,point(side*4.75,2.2,d),Vector3(0.5,0.8,0.8),"8a4a9e")
					for j in 4:
						art.ball(self,point(side*4.5,0.7+j*0.95,d+0.8),Vector3(0.85,0.16,0.16),"ffe0b8")
					if d%8 == 0 and side == 1:
						# A capillary wraps the tubule and takes the useful molecules back.
						art.ring(self,point(0,2.35,d),Vector3(5.9,3.0,5.2),"d8283f").rotation.x = PI/2
				URETER:
					if side == 1:
						art.ring(self,point(0,2.35,d),Vector3(6.1,8.1,5.3),["e8758a","f79a92"][(d/2)%2]).rotation.x = PI/2
				BLADDER:
					for j in 2:
						art.ball(self,point(side*rng.randf_range(5.6,8.0),rng.randf_range(0.6,5.5),d+j),Vector3(2.6,1.3,3.2),["ff9f8a","ffb98f"][j])
				IMMUNE:
					# Lymph nodes and Y-shaped antibodies.
					art.ball(self,point(side*5.9,1.9,d),Vector3(2.5,3.0,2.6),"9fe3c4" if d%4 else "74c7ae")
					for j in 3:
						art.ball(self,point(side*rng.randf_range(4.6,5.2),rng.randf_range(1.0,3.6),d+j*0.6),Vector3.ONE*0.5,"efe6ff")
					if d%6 == 0:
						var body := Node3D.new()
						body.position = point(side*3.9,4.4,d)
						body.rotation.z = side*0.35
						add_child(body)
						art.disk(body,Vector3(0,-0.3,0),Vector3(0.16,0.7,0.16),"+ffd76b")
						for k in [-1,1]:
							art.disk(body,Vector3(k*0.24,0.24,0),Vector3(0.16,0.62,0.16),"+ffd76b").rotation.z = -k*0.75
				NERVE:
					# Neuron bodies with branching dendrites and glowing tips.
					if d%4 == 0:
						var cell := point(side*5.9,2.6,d)
						art.ball(self,cell,Vector3(1.9,1.9,1.9),"b59bff")
						art.ball(self,cell+Vector3(-side*0.75,0.1,0.3),Vector3.ONE*0.7,"5b3fc4")
						for j in 6:
							var a := j*TAU/6+rng.randf_range(-0.2,0.2)
							var tip := Vector3(cos(a),sin(a),0)
							art.disk(self,cell+tip*1.35,Vector3(0.2,1.5,0.2),"b59bff").rotation.z = a-PI/2
							art.ball(self,cell+tip*2.1,Vector3.ONE*0.3,"+ffe66b")
			if d%4 == 0:
				art.ball(self,point(side*4.74,rng.randf_range(2.4,5.66),d),Vector3.ONE*0.12,"+ffe1b0")
	if stage == 0 or stage == 1:
		art.ball(self,point(0,7.7,finish),Vector3(1.5,4.3,1.52),"ee476b")
	if stage == 3:
		art.block(self,Vector3(0,-0.13,-finish/2),Vector3(24,0.12,finish+18),"ffaf1d")

	if stage == BLADDER:
		art.block(self,Vector3(0,-0.13,-finish/2),Vector3(24,0.12,finish+18),"f6cf3a")

func solid(parent: Node3D, at: Vector3, dimensions: Vector3, moving := false) -> PhysicsBody3D:
	var body: PhysicsBody3D
	if moving:
		var wall := AnimatableBody3D.new()
		wall.sync_to_physics = false
		moving_walls.append(wall)
		body = wall
	else:
		body = StaticBody3D.new()
	body.position = at
	parent.add_child(body)
	var box := BoxShape3D.new()
	box.size = dimensions
	var collider := CollisionShape3D.new()
	collider.shape = box
	body.add_child(collider)
	return body

func drifting_cell(side: int, d: float):
	var at := point(side*rng.randf_range(3.6,4.4),rng.randf_range(3.9,5.0),d)
	var tint := "ef3346" if stage==8 else "a3264a"
	var cell := art.ring(self,at,Vector3(0.44,0.8,0.44),tint)
	cell.rotation = Vector3(rng.randf_range(0.5,1.4),0,side*0.5)
	art.ball(cell,Vector3.ZERO,Vector3(1.75,0.14,1.75),tint)

func arrows(obstacle: Node3D, width: float, turn: float, depth: float, tint := "+fff8d4"):
	for i in [-1,0,1]:
		var arrow := Node3D.new()
		arrow.position = Vector3(i*width*0.3,0,depth)
		arrow.rotation.z = turn
		obstacle.add_child(arrow)
		for sign_x in [-1,1]:
			art.block(arrow,Vector3(sign_x*0.18,0,0),Vector3(0.55,0.15,0.05),tint).rotation.z = -sign_x*0.69

func kidney_barrier(obstacle: PhysicsBody3D, lane: int, width: float, h: float):
	if lane == 0:
		# Kidney stones: jagged brown crystals across the floor.
		art.block(obstacle,Vector3.ZERO,Vector3(width,h*0.8,0.6),"6b4a22")
		for i in 13:
			var stone := art.block(obstacle,Vector3((i-6)*width/13.5,0.06*sin(i*2.7),0.05),Vector3(0.72,h*0.78,0.72),["b98a45","d9ad5f","96692f"][i%3])
			stone.rotation = Vector3(0.5*sin(i*1.9),i*0.9,0.45*cos(i*2.3))
		arrows(obstacle,width,0,0.62)
	else:
		# Salt crystals narrow one side of the tube.
		art.block(obstacle,Vector3.ZERO,Vector3(width*0.97,h*0.94,0.5),"5f93b8")
		for i in 7:
			for j in 4:
				var crystal := art.block(obstacle,Vector3((i-3)*width/7.2,(j-1.5)*h/4.1,0.05),Vector3.ONE*0.62,["e9f7ff","bfe3f5","d6eefb"][(i+2*j)%3])
				crystal.rotation = Vector3(i*0.7,j*0.9,(i+j)*0.5)
		arrows(obstacle,width,-lane*PI/2,0.66,"+12385a")

func coordination_barrier(obstacle: PhysicsBody3D, lane: int, width: float, h: float):
	if lane == 0 and stage == NERVE:
		# Myelin sheath: the impulse leaps over it to the next node.
		for i in 5:
			var sheath := art.disk(obstacle,Vector3((i-2)*width/5.0,0,0),Vector3(h*1.02,width/5.4,h*0.95),["fff3d6","ffe4b0"][i%2])
			sheath.rotation.z = PI/2
		arrows(obstacle,width,0,0.56,"+3b1436")
	elif lane == 0:
		# Cell debris left over from the fight.
		art.block(obstacle,Vector3.ZERO,Vector3(width,h*0.8,0.6),"4c5a3a")
		for i in 14:
			art.ball(obstacle,Vector3((i-6.5)*width/14.0,0.08*sin(i*2.7),0.08),Vector3(0.84,h*0.92,0.84),["8d9c62","a9b57a","74834e"][i%3])
		arrows(obstacle,width,0,0.58)
	else:
		# Swollen tissue in the lymph vessel, torn fibres in the nerve.
		var tints: Array = ["f2546b","ff7f86","d93c58"] if stage == IMMUNE else ["ff8f5c","ffb07a","e8703f"]
		art.block(obstacle,Vector3.ZERO,Vector3(width*0.97,h*0.94,0.5),tints[2])
		for i in 7:
			if stage == NERVE:
				art.disk(obstacle,Vector3((i-3)*width/7.0,0,0.05),Vector3(width/7.4,h*(0.98-0.05*(i%3)),0.8),tints[i%3])
				continue
			for j in 4:
				art.ball(obstacle,Vector3((i-3)*width/7.0,(j-1.5)*h/4.0,0.06),Vector3(width/5.6,h/3.1,0.85),tints[(i+2*j)%3])
		arrows(obstacle,width,-lane*PI/2,0.66,"+fff8d4" if stage == IMMUNE else "+3b1436")

func vessel_barrier(obstacle: PhysicsBody3D, lane: int, width: float, h: float):
	if lane == 0:
		# Clot: trapped cells held by pale fibrin threads.
		clots.append(obstacle)
		obstacle.set_meta("height",h)
		art.block(obstacle,Vector3.ZERO,Vector3(width,h*0.8,0.6),"6d1027")
		for i in 14:
			var x := (i-6.5)*width/14.0
			art.ball(obstacle,Vector3(x,0.07*sin(i*2.7),0.08),Vector3(0.82,h*0.94,0.86),["a81a35","c42a3c","8b1630"][i%3])
		for i in 9:
			art.block(obstacle,Vector3((i-4)*width/9.5,0,0.5),Vector3(0.05,h*1.05,0.04),"+ffe2b8").rotation.z = 0.75*(1 if i%2 else -1)
		arrows(obstacle,width,0,0.56)
	elif lane == MOVING:
		# A bacterium patrols the vessel.
		art.ball(obstacle,Vector3.ZERO,Vector3(width,2.75,1.0),"4f9d2f" if stage != NERVE else "5a1f8f")
		art.ball(obstacle,Vector3(0,0.1,0.1),Vector3(width*0.86,2.3,0.96),"86d13f" if stage != NERVE else "a24be0")
		for i in 14:
			var a := TAU*i/14
			var hair := art.disk(obstacle,Vector3(cos(a)*width*0.5,sin(a)*1.38,0),Vector3(0.11,0.5,0.11),"3a7a26" if stage != NERVE else "d99bff")
			hair.rotation.z = a-PI/2
		for side in [-1,1]:
			art.ball(obstacle,Vector3(side*0.55,0.3,0.52),Vector3(0.62,0.72,0.3),"fffbe6")
			art.ball(obstacle,Vector3(side*0.47,0.25,0.66),Vector3(0.26,0.34,0.14),"291632")
			art.block(obstacle,Vector3(side*0.55,0.78,0.6),Vector3(0.72,0.13,0.1),"2c5a1c" if stage != NERVE else "3a0f63").rotation.z = side*0.42
		art.ball(obstacle,Vector3(0,-0.48,0.55),Vector3(0.8,0.26,0.14),"291632")
	else:
		# Plaque: yellow fatty lumps narrow one side of the vessel.
		art.block(obstacle,Vector3.ZERO,Vector3(width*0.97,h*0.94,0.5),"c98a1c")
		var columns := 7
		for i in columns:
			for j in 4:
				var at := Vector3((i+0.5-columns/2.0)*width/columns,(j-1.5)*h/4.0,0.06+0.05*sin(i*3.1+j*1.7))
				art.ball(obstacle,at,Vector3(width/columns*1.25,h/4.0*1.3,0.8),["ffd34d","f4b52e","ffe28a"][(i+2*j)%3])
		arrows(obstacle,width,-lane*PI/2,0.6,"+3b1436")

func valve(distance: int):
	var leaves := []
	for side in [-1,1]:
		var leaf := solid(self,point(side*2.15,1.8,distance),Vector3(4.3,3.6,0.66),true) as AnimatableBody3D
		moving_walls.erase(leaf)
		leaf.set_meta("kind",VALVE)
		barriers.append(leaf)
		leaves.append(leaf)
		art.block(leaf,Vector3.ZERO,Vector3(4.28,3.5,0.36),"f3c9b4")
		for i in 5:
			art.ball(leaf,Vector3((i-2)*0.86,0,0.1),Vector3(0.98,3.6,0.62),["ffe9d8","ffd7c2"][i%2])
		art.disk(leaf,Vector3(-side*2.08,0,0.12),Vector3(0.24,3.62,0.6),"+5bffcb")
	# A fixed fibrous ring marks the valve even while it is wide open.
	art.ring(self,point(0,2.1,distance),Vector3(5.3,5.5,4.7),"ffe0c9").rotation.x = PI/2
	valves.append({d=float(distance),leaves=leaves,open=0.0,passed=false})

func barrier(distance: int, lane: int):
	var jump := lane == 0
	var moving := lane == MOVING
	var width := 8.5 if jump else 5.05+level*0.16
	var h := 1.0+level*0.064 if jump else 3.12
	if moving:
		width = 3.82
	var x := 0.0 if moving else -lane*(HALF_WIDTH-width/2)
	var obstacle := solid(self,point(x,h/2,distance),Vector3(width,h,0.84),moving)
	obstacle.set_meta("kind",lane)
	barriers.append(obstacle)
	if stage >= FIRST_VESSEL:
		if moving:
			obstacle.set_meta("phase",randf()*TAU)
			obstacle.set_meta("pace",randf_range(0.8,1.25)*[-1,1].pick_random())
		if stage >= FIRST_COORDINATION and not moving:
			coordination_barrier(obstacle,lane,width,h)
		elif stage >= FIRST_KIDNEY and not moving:
			kidney_barrier(obstacle,lane,width,h)
		else:
			vessel_barrier(obstacle,lane,width,h)
		return
	var paint := "ff8c26" if jump else "087ab1"
	var trim := "+ffdf61" if jump else "+46f6f8"
	if moving:
		paint = "8333cf"
		trim = "+ffc7ff"
	for side in [-1,1]:
		var edge := Vector3(side*(width/2-0.115),0,0)
		art.disk(obstacle,edge,Vector3(0.33,h+0.06,1.04),"113450")
		for y in [-1,1]:
			art.disk(obstacle,edge+Vector3(0,y*h*0.36,0),Vector3(0.35,0.088,1.07),trim)
	if not jump:
		for y in [-1,1]:
			for i in range(-3,4):
				var band := art.block(obstacle,Vector3(i*0.46,y*1.19,0.462),Vector3(0.17,0.32,0.05),trim)
				band.rotation.z = -0.52 if moving else -lane*0.52
	art.block(obstacle,Vector3.ZERO,Vector3(width,h,0.82),"142c46")
	art.block(obstacle,Vector3(0,0,0.05),Vector3(width-0.14,h-0.12,0.8),paint)
	art.block(obstacle,Vector3(0,h*0.5-0.03,0),Vector3(width,0.06,0.86),trim)
	for i in [-1,0,1]:
		if moving and i == 0:
			art.block(obstacle,Vector3(0,0,0.48),Vector3(2.3,0.13,0.04),trim)
			continue
		var arrow := Node3D.new()
		arrow.position = Vector3(i*width*0.3,0,0.48)
		arrow.rotation.z = -(i if moving else lane)*PI/2
		obstacle.add_child(arrow)
		for sign_x in [-1,1]:
			var mark := art.block(arrow,Vector3(sign_x*0.18,0,0),Vector3(0.55,0.15,0.04),"+fff8d4")
			mark.rotation.z = -sign_x*0.69

const UREA := "Üre"
const GERM := "Mikrop"
const SODIUM := "Na+"
const REABSORBED = ["Glikoz","Su","Amino asit"]

func molecule(token: Node3D, id: String):
	token.set_meta("id",id)
	match id:
		"Su":
			art.ball(token,Vector3(0,-0.04,0),Vector3.ONE*0.5,"37b6ff")
			art.ball(token,Vector3(0,0.2,0),Vector3(0.24,0.4,0.24),"37b6ff")
			art.ball(token,Vector3(-0.09,0.03,0.21),Vector3.ONE*0.1,"+e9fbff")
		"Glikoz":
			for i in 6:
				art.ball(token,Vector3(cos(i*TAU/6),sin(i*TAU/6),0)*0.21,Vector3.ONE*0.24,"ffc21c")
		"Amino asit":
			for i in 3:
				art.ball(token,Vector3((i-1)*0.24,0.09*(i%2),0),Vector3.ONE*[0.27,0.36,0.27][i],"ff7f6b")
		UREA:
			art.ball(token,Vector3.ZERO,Vector3.ONE*0.42,"8f4fd6")
			for i in 8:
				art.ball(token,Vector3(cos(i*TAU/8),sin(i*TAU/8),0)*0.24,Vector3.ONE*0.17,"c49bff")
		GERM:
			art.ball(token,Vector3.ZERO,Vector3(0.56,0.44,0.44),"7fd13f")
			for i in 8:
				art.ball(token,Vector3(cos(i*TAU/8)*0.3,sin(i*TAU/8)*0.24,0),Vector3.ONE*0.11,"4f9d2f")
			for side in [-1,1]:
				art.ball(token,Vector3(side*0.1,0.05,0.2),Vector3.ONE*0.1,"291632")
		SODIUM:
			art.ball(token,Vector3.ZERO,Vector3.ONE*0.46,"ffd21f")
			for i in 2:
				art.block(token,Vector3(0,0,0.23),Vector3([0.26,0.07][i],[0.07,0.26][i],0.05),"+ffffff")
	var tag := Label3D.new()
	tag.text = id
	tag.font_size = 44
	tag.outline_size = 14
	tag.pixel_size = 0.0062
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.outline_modulate = Color("2a1230")
	tag.modulate = Color("e0c8ff") if id == UREA else Color.WHITE
	tag.position.y = 0.58
	token.add_child(tag)

func is_waste(token: Node3D) -> bool:
	return stage == TUBULE and token.get_meta("id") == UREA

func useful_count() -> int:
	return pickups.filter(func(t): return not is_waste(t)).size()

func pickup(at: Vector3, id := ""):
	var token := Node3D.new()
	token.position = at
	add_child(token)
	pickups.append(token)
	if stage >= FIRST_KIDNEY:
		if id == "":
			id = "Su" if stage == CAPSULE else (REABSORBED[pickups.size()%3] if stage == TUBULE else (UREA if stage < FIRST_COORDINATION else (GERM if stage == IMMUNE else SODIUM)))
		molecule(token,id)
		return
	if stage == LUNG:
		# Two joined atoms make one oxygen molecule.
		for side in [-1,1]:
			art.ball(token,Vector3(side*0.16,0,0),Vector3.ONE*0.42,"37a8ff")
			art.ball(token,Vector3(side*0.16-0.06,0.09,0.17),Vector3.ONE*0.1,"+e9fbff")
		art.ring(token,Vector3.ZERO,Vector3(0.46,0.59,0.46),"+9be8ff").rotation.x = PI/2
		return
	if stage == TISSUE:
		art.ball(token,Vector3.ZERO,Vector3(0.72,0.66,0.6),"ffb38f")
		art.ball(token,Vector3(0,0,0.2),Vector3.ONE*0.3,"7446a6")
		art.ring(token,Vector3.ZERO,Vector3(0.52,0.59,0.52),"+9dffd9").rotation.x = PI/2
		return
	art.ball(token,Vector3.ZERO,Vector3.ONE*0.48,"ffbf19")
	art.ball(token,Vector3(-0.07,0.09,0.195),Vector3.ONE*0.11,"+fff7b5")
	art.ring(token,Vector3.ZERO,Vector3(0.398,0.59,0.398),"+ffed7b").rotation.x = PI/2

func gate():
	var at := point(0,2.1,finish)
	art.ring(self,at,Vector3(4.85,7.0,4.63),"092f4a").rotation.x = PI/2
	halo = art.ring(self,at,Vector3(4.18,4,3.97),"+ffb02e")
	halo.rotation.x = PI/2
	portal.mesh = QuadMesh.new()
	portal.position = at+Vector3(0,0,-0.35)
	portal.scale = Vector3(7.55,7.3,1)
	portal.material_override = ShaderMaterial.new()
	portal.material_override.shader = preload("res://run/portal.gdshader")
	portal.hide()
	add_child(portal)
	door = solid(self,at,Vector3(9.2,7.8,0.48))
	art.disk(door,Vector3.ZERO,Vector3(7.67,0.38,7.36),"193654").rotation.x = PI/2
	art.ring(door,Vector3(0,0.42,0.28),Vector3(0.63,0.95,0.7),"+ffdf86").rotation.x = PI/2
	art.block(door,Vector3(0,-0.27,0.28),Vector3(1.68,1.26,0.29),"+ffce50")
	art.ball(door,Vector3(0,-0.22,0.43),Vector3(0.39,0.39,0.09),"1d2544")
	art.block(door,Vector3(0,-0.42,0.43),Vector3(0.15,0.36,0.05),"1d2544")

func unlock():
	door.collision_layer = 0
	portal.show()
	halo.material_override = art.material("+5bffcb")
	door.create_tween().set_trans(Tween.TRANS_QUAD).tween_property(door,"position:y",-5.0,0.58)
