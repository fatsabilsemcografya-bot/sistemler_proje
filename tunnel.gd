extends SubViewport
# Koşunun 3 boyutlu dünyası: soldan sağa koşu yolu, akarsu, arkadaki kıvrımlı duvar, süsler ve yandan bakan kamera.
# Koşu yönü -z, derinlik -x yönündedir.
# Her organın görünüşü LOOK sözlüğündedir. Birimler: 1 birim yaklaşık yarım karakter.

const PART = 40.0   # Bir tünel parçasının boyu
const PARTS = 3
const LANE = 3.1    # Şeritler arası mesafe
# wall/deep: duvar renkleri, river: sıvı, path: koşu yolu, glow: tünelin ucundaki ışık, deco: süsler
const LOOK = {
 "agiz":{"wall":"f0506e","deep":"7d1034","river":"18c4c8","path":"ff9aa2","glow":"ffdca8","deco":["dis"]},
 "yemek":{"wall":"ec5f62","deep":"7a1636","river":"18c4c8","path":"ffa49a","glow":"ffd39a","deco":["halka"]},
 "mide":{"wall":"f2603a","deep":"821a22","river":"a6dc1e","path":"ffb27a","glow":"ffe08a","deco":["kivrim","damla"]},
 "ince":{"wall":"f56a5e","deep":"8c1f4a","river":"18c4c8","path":"ffab8c","glow":"ffe19a","deco":["villus"]},
 "kalin":{"wall":"d9744f","deep":"6e2430","river":"2cb0b8","path":"f3b088","glow":"ffd59a","deco":["bogum"]},
 "burun":{"wall":"f0626e","deep":"7d1a3a","river":"8ed65a","path":"ffa8a4","glow":"dff2ff","deco":["kil"]},
 "soluk":{"wall":"f07a72","deep":"8c2444","river":"5cc8e8","path":"ffb9a8","glow":"dff2ff","deco":["halka","tuy"]},
 "akciger":{"wall":"f56a92","deep":"7c1c56","river":"4cb4f0","path":"ffadc0","glow":"ffe3ee","deco":["alveol"]},
 "kalp":{"wall":"d8283f","deep":"5c0a20","river":"e8203c","path":"f77c80","glow":"ffc08a","deco":["kas"]},
 "atar":{"wall":"ea3a48","deep":"74101f","river":"f0243c","path":"ff8d88","glow":"ffc79a","deco":["halka","kan"]},
 "kilcal":{"wall":"f08cae","deep":"7a2f78","river":"f04a5c","path":"ffc0b4","glow":"ffe6c8","deco":["hucre"]},
 "toplar":{"wall":"a82844","deep":"430a22","river":"98162e","path":"d0687a","glow":"f0a08a","deco":["bogum","kan"]}
}

var look = "agiz"
var glow = Color("ffdca8")
var parts = []
var shades = [] # Bütün malzemeler; bükülme ve ışık rengi her karede güncellenir
var kit = {}    # Organ adına göre hazır malzemeler
var mesh = {}
var noise: ImageTexture
var grain: ImageTexture
var camera: Camera3D
var sky: Environment
var rng = RandomNumberGenerator.new()

func setup(first):
	size = Vector2i(1280,720)
	own_world_3d = true
	msaa_3d = Viewport.MSAA_2X
	render_target_update_mode = SubViewport.UPDATE_ALWAYS
	look = first
	glow = Color(LOOK[look].glow)
	rng.seed = 7
	var f = FastNoiseLite.new()
	f.frequency = 0.035
	f.fractal_octaves = 3
	var im = f.get_seamless_image(192,192)
	im.convert(Image.FORMAT_RGB8)
	var nm = im.duplicate()
	nm.bump_map_to_normal_map(5.0)
	nm.generate_mipmaps()
	grain = ImageTexture.create_from_image(nm)
	im.generate_mipmaps()
	noise = ImageTexture.create_from_image(im)
	models()
	camera = Camera3D.new()
	camera.fov = 44
	camera.far = 120
	camera.position = Vector3(14.5,9.2,-5.4)
	sky = Environment.new()
	sky.background_mode = Environment.BG_COLOR
	camera.environment = sky
	add_child(camera)
	for i in PARTS:
		var p = Node3D.new()
		p.position.z = -PART*i+PART*1.4
		add_child(p)
		parts.append(p)
		dress(p)
	camera.look_at(Vector3(-2.2,1.9,-6.7))
	roll(0)

func spot(c):
	var g = Gradient.new()
	g.colors = PackedColorArray([c,Color(c,c.a*0.45),Color(c,0)])
	g.offsets = PackedFloat32Array([0,0.45,1])
	var t = GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5,0.5)
	t.fill_to = Vector2(1,0.5)
	t.width = 128
	t.height = 128
	return t

func enter(id):
	look = id
	for p in parts:
		dress(p)

func roll(dx):
	for p in parts:
		p.position.z += dx
		if p.position.z > PART*1.65: # Soldan çıkan parça sağdan yeniden girer
			p.position.z -= PART*PARTS
			dress(p)
	glow = glow.lerp(Color(LOOK[look].glow),0.05)
	sky.background_color = glow
	for m in shades:
		m.set_shader_parameter("glow",glow)

# Yavaş cihazlarda çözünürlüğü düşürür
func lighter():
	size = Vector2i(960,540) if size.x > 960 else Vector2i(640,360)
	msaa_3d = Viewport.MSAA_DISABLED

# --- Malzemeler ---
func flesh(base,deep,tiles,bump=1.0,gloss=0.35,rim=Color("ff9a5a"),fuzz=0.7):
	var m = ShaderMaterial.new()
	m.shader = preload("res://flesh.gdshader")
	var set = {"base":base,"deep":deep,"tiles":tiles,"bump":bump,"gloss":gloss,"rim":rim,"noise":noise,"grain":grain,"fuzz":fuzz}
	for k in set:
		m.set_shader_parameter(k,set[k])
	shades.append(m)
	return m

func paints(id):
	if kit.has(id):
		return kit[id]
	var l = LOOK[id]
	var w = Color(l.wall)
	var d = Color(l.deep)
	var river = ShaderMaterial.new()
	river.shader = preload("res://river.gdshader")
	river.set_shader_parameter("base",Color(l.river))
	river.set_shader_parameter("light",Color(l.river).lightened(0.75))
	river.set_shader_parameter("noise",noise)
	shades.append(river)
	kit[id] = {
		"wall":flesh(w,d,Vector2(10,8),1.3,0.2),
		"path":flesh(Color(l.path),w.darkened(0.15),Vector2(2,10),0.5,0.2,w.lightened(0.3),0.12),
		"lump":flesh(w.lightened(0.18),d.lerp(w,0.35),Vector2(2,1),0.8,0.5),
		"river":river
	}
	return kit[id]

func paint(name): # Bütün organlarda ortak süs renkleri
	if not kit.has(name):
		var c = {"mor":["b45af0","4a1488"],"turkuaz":["2cc8bc","0a5a6e"],"dis":["fffaf0","c89a98"],"kemik":["ffe6d8","c8706e"],"kil":["8a5230","3a1a10"],
			"tuy":["ffc4d6","b04a78"],"alveol":["ff9ab8","b02c66"],"kan":["f02840","6a0818"],"hucre":["ffc0d8","b8508e"],"villus":["ff9a80","b8305c"],"damla":["d0f040","5a8a08"],"cizgi":["fff2dc","ffb890"]}[name]
		kit[name] = flesh(Color(c[0]),Color(c[1]),Vector2(2,1),0.25 if name in ["dis","damla","kan","cizgi"] else 0.7,0.9 if name in ["dis","damla","kan","mor"] else 0.4)
	return kit[name]

# --- Modeller ---
# f(u,v) yüzeyinden yumuşak ağ; u ve v 0-1 arasındadır
func skin(tool,nu,nv,f,tint=Color.WHITE):
	var e = 0.002
	var start = tool.get_meta("n",0)
	for j in nv+1:
		for i in nu+1:
			var u = float(i)/nu
			var v = float(j)/nv
			var p = f.call(u,v)
			var n = (f.call(u+e,v)-f.call(u-e,v)).cross(f.call(u,v+e)-f.call(u,v-e))
			if n.length() < 1e-7: # Kutuplarda komşu noktanın yönü kullanılır
				var q = clampf(v,0.02,0.98)
				n = (f.call(u+e,q)-f.call(u-e,q)).cross(f.call(u,q+e)-f.call(u,q-e))
			tool.set_color(tint)
			tool.set_uv(Vector2(u,v))
			tool.set_normal(n.normalized())
			tool.add_vertex(p)
	for j in nv:
		for i in nu:
			var a = start+j*(nu+1)+i
			for k in [a,a+nu+1,a+1,a+1,a+nu+1,a+nu+2]:
				tool.add_index(k)
	tool.set_meta("n",start+(nu+1)*(nv+1))

func build(fill):
	var t = SurfaceTool.new()
	t.begin(Mesh.PRIMITIVE_TRIANGLES)
	fill.call(t)
	return t.commit()

func ball(t,c,r,nu=16,nv=10,tint=Color.WHITE):
	skin(t,nu,nv,func(u,v): return c+Vector3(sin(v*PI)*cos(u*TAU),cos(v*PI),-sin(v*PI)*sin(u*TAU))*r,tint)

func pipe(t,line,r,nu=8,nv=20,tint=Color.WHITE): # line(v) eğrisi boyunca yuvarlak uçlu boru
	skin(t,nu,nv,func(u,v):
		var q = clampf(v,0.001,0.999)
		var d = (line.call(q+0.001)-line.call(q-0.001)).normalized()
		var s = d.cross(Vector3(0.3,0.2,0.93)).normalized()
		var w = r*sqrt(maxf(0.0,1-pow(absf(q*2-1),10)))
		return line.call(q)+(s*cos(u*TAU)+d.cross(s)*sin(u*TAU))*w,tint)

func wall_r(a,z): # Kıvrımlı tünel duvarı; z yönünde PART boyunca tekrarlar
	var k = TAU/PART
	return 13.0+0.7*sin(a*7+2.2*sin(z*k*2))+0.6*sin(a*4-z*k*3)+0.5*sin(z*k*7+a*2)

func wall_at(a,z,inset=0.0):
	var r = wall_r(a,z)-inset
	return Vector3(-1.0+cos(a)*r,2.4+sin(a)*r*0.8,z)

func models():
	mesh.wall = build(func(t): skin(t,72,44,func(u,v):
		var a = lerpf(1.1,PI+0.35,u) # Yalnızca arka duvar ve tavan; önü açık
		return wall_at(a,-v*PART)))
	mesh.path = build(func(t): skin(t,24,40,func(u,v):
		var x = (u*2-1)
		var z = -v*PART
		return Vector3(x*(5.0+0.14*sin(v*TAU*5)),0.02-1.1*pow(absf(x),14)+0.03*sin(v*TAU*8+x*3),z)))
	mesh.river = build(func(t): skin(t,2,30,func(u,v): return Vector3((u*2-1)*14.0,-0.42,-v*PART)))
	mesh.top = build(func(t): ball(t,Vector3.ZERO,1.0))
	mesh.villus = build(func(t): skin(t,14,14,func(u,v):
		var q = minf(v*2,1)*PI/2
		var y = 1.78+0.42*cos(q) if v < 0.5 else 1.78*(2-v*2)
		var r = 0.42*sin(q)*(1+0.04*sin(y*9))
		return Vector3(cos(u*TAU)*r,y,-sin(u*TAU)*r)))
	mesh.uzum = build(func(t):
		for i in 17:
			var y = 1-2*(i+0.5)/17
			var a = i*2.39996
			var r = sqrt(1-y*y)
			ball(t,Vector3(r*cos(a),y,r*sin(a))*0.62,0.36,10,7))
	mesh.mercan = build(func(t):
		for k in 5: # Kıvrılarak yükselen kısa kollar
			var d = Vector3(cos(k*2.4),0,sin(k*2.4))
			var tall = [1.9,1.1,1.5,0.8,1.3][k]
			var arm = func(v): return d*(0.25+0.75*v+0.22*sin(v*8))+Vector3(0.2*sin(v*7+k),v*tall+0.25*sin(v*PI),0.2*cos(v*7+k))
			pipe(t,arm,0.24,9,20)
			ball(t,arm.call(1.0),0.33,10,8))
	mesh.dis = build(func(t): skin(t,20,12,func(u,v):
		var b = Vector3(sin(v*PI)*cos(u*TAU),cos(v*PI),-sin(v*PI)*sin(u*TAU))
		return Vector3(signf(b.x)*pow(absf(b.x),0.6)*0.62,signf(b.y)*pow(absf(b.y),0.7)*1.1,signf(b.z)*pow(absf(b.z),0.6)*0.82)))
	mesh.halka = build(func(t): skin(t,60,12,func(u,v): # Arka duvarı saran yay
		var a = lerpf(1.75,PI+0.35,u) # Kameranın önünü kapatmaz
		var r = 12.0+cos(v*TAU)*0.8
		return Vector3(-1.0+cos(a)*r,2.4+sin(a)*r*0.8,sin(v*TAU)*0.95)))
	mesh.agiz = build(func(t): skin(t,48,12,func(u,v): # Yan tünellerin ağzı; x eksenine bakar
		var r = 1.0+cos(v*TAU)*0.13
		return Vector3(sin(v*TAU)*0.2,sin(u*TAU)*r,cos(u*TAU)*r)))
	mesh.kivrim = build(func(t): pipe(t,func(v):
		var a = lerpf(1.75,PI+0.35,v)
		return Vector3(-1.0+cos(a)*11.9,2.4+sin(a)*9.5,1.7*sin(v*9)),1.25,14,46))
	mesh.kil = build(func(t):
		for k in 5:
			var s = k-2.0
			pipe(t,func(v): return Vector3(s*0.3+s*0.25*v*v+0.3*sin(v*3+k),v*(2.7+0.5*sin(k*2.0)),0.9*v*v),0.075,6,10))
	mesh.kan = build(func(t): skin(t,22,14,func(u,v):
		var r = sin(v*PI)
		return Vector3(r*cos(u*TAU),cos(v*PI)*(0.16+0.3*r*r),-r*sin(u*TAU))))
	mesh.hucre = build(func(t):
		skin(t,22,14,func(u,v):
			var b = Vector3(sin(v*PI)*cos(u*TAU),cos(v*PI),-sin(v*PI)*sin(u*TAU))
			return b*(1.0+0.07*sin(b.x*5+b.y*4))*Vector3(1.0,0.86,1.0)))

# --- Tünel parçasını giydirme ---
func piece(parent,m,material):
	var n = MeshInstance3D.new()
	n.mesh = m
	n.material_override = material
	n.extra_cull_margin = 60 # Bükülme gölgelendiricide yapılır
	parent.add_child(n)
	return n

func many(parent,m,material,spots):
	var mm = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = m
	mm.instance_count = spots.size()
	for i in spots.size():
		mm.set_instance_transform(i,spots[i])
		var s = rng.randf_range(0.82,1.12)
		mm.set_instance_color(i,Color(s,s*rng.randf_range(0.9,1.05),s*rng.randf_range(0.92,1.08)))
	var n = MultiMeshInstance3D.new()
	n.multimesh = mm
	n.material_override = material
	n.extra_cull_margin = 60
	parent.add_child(n)

func pose(pos,s,turn=0.0,tilt=0.0):
	return Transform3D(Basis(Vector3.FORWARD,tilt)*Basis(Vector3.UP,turn)*Basis.from_scale(s if s is Vector3 else Vector3.ONE*s),pos)

# Duvarda a açısındaki nokta; parça içe doğru yatar
func on_wall(a,z,s,inset=0.3):
	var up = Vector3(-cos(a),-sin(a)*0.8,0).normalized()
	var side = Vector3(0,0,-1).cross(up).normalized()
	return Transform3D(Basis(side,up,side.cross(up)).rotated(up,rng.randf()*TAU)*Basis.from_scale(s if s is Vector3 else Vector3.ONE*s),wall_at(a,z,inset))

func dress(p):
	for c in p.get_children():
		c.free()
	var l = LOOK[look]
	var m = paints(look)
	piece(p,mesh.wall,m.wall)
	piece(p,mesh.path,m.path)
	piece(p,mesh.river,m.river)
	var s = []
	for i in 40: # Yolun boncuklu kenarı
		for side in [-1,1]:
			s.append(pose(Vector3(side*(5.1+0.14*sin(i*TAU/8)),-0.16,-i-0.5),Vector3(0.42,0.42,0.6)*rng.randf_range(0.9,1.12)))
	for i in 34: # Arka kıyının kabartıları
		var q = rng.randf_range(0.9,1.7)
		s.append(pose(Vector3(rng.randf_range(-12.6,-10.2),-0.3+rng.randf()*0.7,-PART*(i+rng.randf())/34),Vector3(q,q*0.8,q*1.15)))
	for i in 4: # Akarsudaki adacıklar
		var c = Vector3(rng.randf_range(-8.4,-7.4),-0.35,-PART*(i+rng.randf()*0.6)/4)
		for j in 7:
			var q = rng.randf_range(0.45,0.9)
			s.append(pose(c+Vector3(rng.randf_range(-0.7,0.7),0,rng.randf_range(-1.8,1.8)),Vector3(q,q*0.75,q*1.2)))
	for i in 24: # Ön kıyı
		var q = rng.randf_range(0.7,1.1)
		s.append(pose(Vector3(rng.randf_range(7.4,8.2),-0.5,-PART*(i+rng.randf()*0.6)/24),Vector3(q,q*0.8,q*1.2)))
	many(p,mesh.top,m.lump,s)
	s = []
	for i in 14: # Şerit çizgileri
		for x in [-0.5,0.5]:
			s.append(pose(Vector3(x*LANE,0.03,-PART*(i+0.5)/14),Vector3(0.11,0.03,0.8)))
	many(p,mesh.top,paint("cizgi"),s)
	var vessel = look in ["atar","toplar","kalp","kilcal"]
	for g in [["mor",mesh.uzum,3 if vessel else 6],["turkuaz",mesh.mercan,2 if vessel else 4]]:
		s = []
		for i in g[2]:
			var q = rng.randf_range(0.9,1.4)
			s.append(pose(Vector3(rng.randf_range(-10.4,-7.2),0.2,-PART*(i+rng.randf()*0.8)/g[2]),q,rng.randf()*TAU))
		s.append(pose(Vector3(7.3,-0.2,-PART*rng.randf()),0.8,rng.randf()*TAU))
		many(p,g[1],paint(g[0]),s)
	# Işıklı yan tünel: iç içe küçülen halkalar derinlik verir
	var mouth = Vector3(-10.6,4.3,-PART*0.5)
	var light = Sprite3D.new()
	light.axis = Vector3.AXIS_X
	light.texture = spot(Color(LOOK[look].glow).lightened(0.35))
	light.pixel_size = 9.0/128
	light.position = mouth+Vector3(0.05,0,0)
	light.render_priority = -2
	p.add_child(light)
	s = []
	for i in 6:
		var q = 3.7*pow(0.76,i)
		s.append(Transform3D(Basis.from_scale(Vector3(2.0,q,q*1.15)),mouth+Vector3(0.9-i*0.16,-i*0.12,-i*0.3)))
	many(p,mesh.agiz,paint("kemik") if look == "soluk" else m.lump,s)
	for d in l.deco:
		decorate(p,d,m)
	s = []
	for i in 9:
		s.append(pose(Vector3(rng.randf_range(-9,2),rng.randf_range(3.2,8),-rng.randf()*PART),rng.randf_range(0.14,0.5)))
	var b = ShaderMaterial.new()
	if not kit.has("balon"):
		b.shader = preload("res://bubble.gdshader")
		kit.balon = b
		shades.append(b)
	many(p,mesh.top,kit.balon,s)

func decorate(p,d,m):
	var s = []
	match d:
		"dis": # İki yanda alt ve üst diş sıraları
			for i in 20:
				var z = -PART*(i+0.5)/20
				s.append(pose(Vector3(-9.6,1.4,z),Vector3(1.5,1.5,1.45)*rng.randf_range(0.95,1.05)))
				s.append(pose(Vector3(-9.4,7.4,z+0.6),Vector3(1.5,1.4,1.45)))
			many(p,mesh.dis,paint("dis"),s)
		"halka":
			for i in 10:
				s.append(Transform3D(Basis.IDENTITY,Vector3(0,0,-PART*(i+0.5)/10)))
			many(p,mesh.halka,paint("kemik") if look == "soluk" else m.lump,s)
		"kivrim", "kas":
			var n = 7 if d == "kivrim" else 13
			for i in n:
				s.append(Transform3D(Basis.from_scale(Vector3(1,1,(1.0 if d == "kivrim" else 0.75)*(1 if i%2 else -1))),Vector3(0,0,-PART*(i+0.5)/n)))
			many(p,mesh.kivrim,m.lump,s)
		"bogum":
			for i in 8:
				for a in [1.5,2.05,2.6,3.1]:
					s.append(on_wall(a,-PART*(i+0.5)/8,Vector3(3.1,2.0,2.8),-0.2))
			many(p,mesh.top,m.lump,s)
		"villus": # Resimdeki gibi tavandan sarkan ve kıyıda yükselen kıvrımlar
			for i in 130:
				var a = rng.randf_range(1.3,PI+0.2)
				var q = rng.randf_range(0.7,1.35)
				s.append(on_wall(a,-rng.randf()*PART,Vector3(q*1.6,q*rng.randf_range(1.0,1.5),q*1.6)))
			many(p,mesh.villus,paint("villus"),s)
		"kil":
			for i in 40:
				s.append(on_wall(rng.randf_range(1.4,PI-0.1),-rng.randf()*PART,rng.randf_range(1.1,1.7)))
			many(p,mesh.kil,paint("kil"),s)
		"tuy":
			for i in 80:
				s.append(pose(Vector3(rng.randf_range(-10.6,-9.2),0.3,-PART*(i+rng.randf()*0.5)/80),Vector3(0.32,rng.randf_range(0.6,0.9),0.32),0,0.12))
			many(p,mesh.villus,paint("tuy"),s)
		"alveol":
			for i in 34:
				s.append(on_wall(rng.randf_range(1.4,PI),-PART*(i+rng.randf())/34,rng.randf_range(1.7,2.7),0.2))
			many(p,mesh.uzum,paint("alveol"),s)
		"kan": # Duvar boyunca süzülen kan hücreleri
			for i in 20:
				var a = rng.randf_range(1.4,PI-0.15)
				s.append(Transform3D(Basis.from_euler(Vector3(rng.randf()*TAU,rng.randf()*TAU,0))*Basis.from_scale(Vector3.ONE*rng.randf_range(0.5,0.95)),Vector3(cos(a)*8.5,2.6+sin(a)*5.5,-rng.randf()*PART)))
			many(p,mesh.kan,paint("kan"),s)
		"hucre":
			var n = []
			for i in 11:
				for j in 7:
					var a = 1.35+1.8*(j+(0.5 if i%2 else 0.0))/6.5
					var t = on_wall(a,-PART*(i+0.5)/11,Vector3(1.8,1.4,1.8),0.1)
					s.append(t)
					n.append(Transform3D(Basis.from_scale(Vector3.ONE*0.5),t.origin+t.basis.y.normalized()*1.05))
			many(p,mesh.hucre,paint("hucre"),s)
			many(p,mesh.top,paint("mor"),n)
		"damla":
			for i in 14:
				s.append(pose(Vector3(rng.randf_range(-9.0,-5.8),-0.3,-rng.randf()*PART),rng.randf_range(0.2,0.55)))
			many(p,mesh.top,paint("damla"),s)
