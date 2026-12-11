extends Node3D
## Course coordinates use positive distance down the track, negative world Z.
const Parts = preload("res://run/parts.gd")
const HALF_WIDTH := 4.2
const PALETTES = [
	["641634","ff8e92","e75570"], ["471640","f681ab","d24f7a"],
	["391747","c6669e","a94e89"], ["801438","ff9461","dc5355"],
	["6c2042","ffac7f","d96469"], ["3f1d57","ed81a2","b65586"]
]
# Each entry is [distance, free lane]. Zero marks a full-width hurdle.
const TRACKS = [
	[[10,0],[21,1],[32,0]],
	[[9,-1],[18,0],[27,1],[36,0]],
	[[10,0],[19,1],[28,-1],[37,0],[46,0]],
	[[9,-1],[17,0],[25,1],[34,0],[42,-1],[50,0]],
	[[10,0],[18,1],[26,0],[34,-1],[42,1],[50,0],[58,0]],
	[[9,-1],[17,1],[25,0],[33,-1],[41,0],[49,1],[57,-1],[65,0]]
]
var art := Parts.new()
var stage: int
var finish: float
var barriers: Array[Node3D] = []
var pickups: Array[Node3D] = []
var door: StaticBody3D
var halo: MeshInstance3D
var portal := MeshInstance3D.new()
var rng := RandomNumberGenerator.new()

func center(d: float) -> float:
	return (1.1+stage*0.18)*sin(d*0.12)

func point(x: float, y: float, d: float) -> Vector3:
	return Vector3(center(d)+x,y,-d)

func build(index: int):
	stage = index
	rng.seed = stage + 577
	var track = TRACKS[stage]
	finish = track.back()[0] + 12.0
	lighting()
	surface(true)
	surface(false)
	# Continuous floor supports the entire ribbon. The player follows its side limits.
	solid(self,Vector3(0,-0.5,-finish/2),Vector3(17,1,finish+20))
	scenery()
	for spec in track:
		barrier(spec[0], spec[1])
		if spec[1] == 0:
			pickup(point(0,2.17,spec[0]))
		else:
			pickup(point(2.54*spec[1],0.94,spec[0]-1.0))
	pickup(point(0,0.89,4))
	pickup(point(0,0.89,finish-6))
	gate()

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
	var radius: float = [7.6,6.5,6.1,10.0,7.7,7.1][stage]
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
		mat.set_shader_parameter("folds",[0.5,1.6,2.1,0.75,1.15,1.8][stage])
		mat.set_shader_parameter("drift",2.6 if stage==2 else 0.0)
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
			if d%4 == 0:
				art.ball(self,point(side*4.74,rng.randf_range(2.4,5.66),d),Vector3.ONE*0.12,"+ffe1b0")
	if stage == 0 or stage == 1:
		art.ball(self,point(0,7.7,finish),Vector3(1.5,4.3,1.52),"ee476b")
	if stage == 3:
		art.block(self,Vector3(0,-0.13,-finish/2),Vector3(24,0.12,finish+18),"ffaf1d")

func solid(parent: Node3D, at: Vector3, dimensions: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.position = at
	parent.add_child(body)
	var box := BoxShape3D.new()
	box.size = dimensions
	var collider := CollisionShape3D.new()
	collider.shape = box
	body.add_child(collider)
	return body

func barrier(distance: int, lane: int):
	var jump := lane == 0
	var width := 8.5 if jump else 4.86
	var h := 0.89 if jump else 3.12
	var obstacle := solid(self,point(-lane*1.74,h/2,distance),Vector3(width,h,0.84))
	barriers.append(obstacle)
	var paint := "ff8c26" if jump else "087ab1"
	for side in [-1,1]:
		var edge := Vector3(side*(width/2-0.115),0,0)
		art.disk(obstacle,edge,Vector3(0.33,h+0.06,1.04),"113450")
		for y in [-1,1]:
			art.disk(obstacle,edge+Vector3(0,y*h*0.36,0),Vector3(0.35,0.088,1.07),"+fff19d" if jump else "+71fcff")
	if not jump:
		for y in [-1,1]:
			for i in range(-4,5):
				var band := art.block(obstacle,Vector3(i*0.46,y*1.19,0.462),Vector3(0.17,0.32,0.05),"+52d8ec")
				band.rotation.z = -lane*0.52
	art.block(obstacle,Vector3.ZERO,Vector3(width,h,0.82),"142c46")
	art.block(obstacle,Vector3(0,0,0.05),Vector3(width-0.14,h-0.12,0.8),paint)
	art.block(obstacle,Vector3(0,h*0.5-0.03,0),Vector3(width,0.06,0.86),"+ffdf61" if jump else "+46f6f8")
	for i in [-1,0,1]:
		var arrow := Node3D.new()
		arrow.position = Vector3(i*width*0.3,0,0.48)
		arrow.rotation.z = -lane*PI/2
		obstacle.add_child(arrow)
		for sign_x in [-1,1]:
			var mark := art.block(arrow,Vector3(sign_x*0.18,0,0),Vector3(0.55,0.15,0.04),"+fff8d4")
			mark.rotation.z = -sign_x*0.69

func pickup(at: Vector3):
	var token := Node3D.new()
	token.position = at
	add_child(token)
	pickups.append(token)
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
