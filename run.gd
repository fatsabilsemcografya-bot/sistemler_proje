extends CanvasLayer
# Koşu motoru: 3 boyutlu tünelde üç şerit, zıplama, turbo ve organ sınırlarında bilgi kapıları.
# Uzaklıklar mantıkta piksel gibi tutulur; tunnel.gd sahnesine U ile çevrilir.
# Bölüm içerikleri runs.gd dosyasındadır; kind hangi bölümün oynanacağını seçer.

const RUNS = preload("res://runs.gd")
const TALL = ["kil","duman","dis","balon","villus","artik","kas","yag"] # Üstünden zıplanamaz, şerit değiştirmek gerekir
const U = 0.036     # Mantık birimi başına sahne birimi
const H = 0.0158    # Yükseklik ve boylar için
const AHEAD = 1900.0 # Engellerin belirdiği uzaklık
const SPEED = 420.0
const ART = {"hava":8,"mukus":9,"kil":10,"duman":11,"dis":12,"tukuruk":13,"asit":14,"balon":15,"villus":16,"artik":17,"dalga":18,"parca":19,"hucre":20,"karbon":21,"yag":22,"kas":23,"pulcuk":24}
const FLAT = ["mukus","tukuruk","asit"]
const SIZE = {"hava":52.0,"parca":54.0,"dalga":190.0,"mukus":150.0,"tukuruk":150.0,"asit":150.0,"kil":170.0,"duman":160.0,"dis":150.0,"balon":160.0,"villus":160.0,"artik":150.0,"hucre":118.0,"karbon":66.0,"yag":150.0,"kas":160.0,"pulcuk":112.0,"toz":112.0,"mikrop":118.0}

var game
var kind = "solunum"
var info: Dictionary
var STOPS: Array
var surf = 0.0 # Kasılma dalgasının ücretsiz hızı
var stop = 0
var lane = 1
var foot = 1.0 # Şeritler arasında kayan konum
var air_time = -1.0 # Negatifse yerde
var clock = 0.0     # Bu organda geçen süre
var travelled = 0.0
var next_row = 1100.0
var slow = 0.0
var safe = 0.0
var hits = 0
var wrong = 0
var wrong_here = 0 # Bu duraktaki yanlış kapı sayısı
var sugar = 0
var items = []
var gate = null
var over = false
var ending = -1.0
var paused = false
var turbo_button: Button
var press = null
var held = false # Sol fare tuşu koşu alanında basılı tutuluyor

var world
var hero: Sprite3D
var shadow: Sprite3D
var smile = 1.6 # Karakter bu süre boyunca oyuncuya bakar
var stats: Label
var path: Array = []
var banner: PanelContainer
var question: Label
var choices = [] # Kapı cevapları, soldan sağa şerit sırasıyla
var toast: Label
var toast_box: PanelContainer
var toast_time = 0.0
var menu: PanelContainer
var ride: Sprite3D
var pack: Sprite3D # Alyuvarın sırtında taşıdığı gaz

func _ready():
	info = RUNS.ALL[kind]
	STOPS = info.stops
	sugar = mini(game.count_groups[0],8)
	world = preload("res://tunnel.gd").new()
	add_child(world)
	world.setup(STOPS[0][1])
	var view = TextureRect.new()
	view.texture = world.get_texture()
	view.set_anchors_preset(Control.PRESET_FULL_RECT)
	view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(view)
	shadow = shade(1.5)
	hero = card(null,3.1)
	hero.render_priority = 1
	if info.has("load"):
		pack = card(null,1.0)
		pack.render_priority = 2
	hud()
	paint()
	say("Fareyi sağa sola oynat: şerit değiştir   •   Sağ tık: zıpla   •   Sol tuşu basılı tut: turbo\nKlavye: ◀ ▶, boşluk, Shift   •   Dokunmatik: kaydır ve dokun",5.0)
	place()

func art(i):
	var a = AtlasTexture.new()
	a.atlas = preload("res://run.png")
	a.region = Rect2(i%4*320,i/4*320,320,320)
	return a

# Her zaman kameraya bakan resim; wide sahnedeki genişliğidir
func card(texture,wide):
	var n = Sprite3D.new()
	n.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	n.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if texture:
		n.texture = texture
		n.pixel_size = wide/texture.get_width()
	n.set_meta("wide",wide)
	world.add_child(n)
	return n

func shade(wide):
	var n = Sprite3D.new()
	n.axis = Vector3.AXIS_Y
	n.texture = world.spot(Color(0.3,0.0,0.1,0.6))
	n.pixel_size = wide*1.5/128
	n.render_priority = -1
	world.add_child(n)
	return n

func box_at(rect):
	var b = PanelContainer.new()
	b.theme = preload("res://bio.tres")
	b.position = rect.position
	b.custom_minimum_size = rect.size
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(b)
	return b

func key_button(text,pos,wide,color,action):
	var b = game.button(self,text,action,color)
	b.theme = preload("res://bio.tres")
	b.focus_mode = Control.FOCUS_NONE # Oklar ve boşluk koşuya kalsın
	b.position = pos
	b.custom_minimum_size = Vector2(wide,64)
	b.modulate.a = 0.92
	return b

func hud():
	var top = box_at(Rect2(120,6,1040,0))
	var col = game.put(top,VBoxContainer.new())
	col.add_theme_constant_override("separation",4)
	var row = game.put(col,HBoxContainer.new())
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	for i in STOPS.size():
		path.append(game.label(row,"",19))
	stats = game.label(col,"",19)
	banner = box_at(Rect2(190,112,900,0))
	var ask = game.put(banner,VBoxContainer.new())
	question = game.label(ask,"",25)
	var line = game.put(ask,HBoxContainer.new())
	for i in 3:
		var c = game.label(line,"",22)
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		choices.append(c)
	banner.hide()
	toast_box = box_at(Rect2(262,112,756,0))
	toast = game.label(toast_box,"",18)
	toast.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	key_button("◀",Vector2(12,644),92,"Button",move.bind(-1))
	key_button("▶",Vector2(112,644),92,"Button",move.bind(1))
	key_button("Zıpla",Vector2(1138,644),130,"Gold",jump)
	turbo_button = key_button("Turbo",Vector2(1138,572),130,"Purple",func(): pass)
	key_button("II",Vector2(1204,8),64,"Coral",pause.bind(true))
	menu = box_at(Rect2(440,250,400,0))
	var m = game.put(menu,VBoxContainer.new())
	game.label(m,"Koşu durdu",30)
	game.button(m,"Devam et",pause.bind(false)).focus_mode = Control.FOCUS_NONE
	game.button(m,"Koşuyu atla",finish,"Coral").focus_mode = Control.FOCUS_NONE
	menu.hide()

func pause(on):
	paused = on
	menu.visible = on

# Dünyayı ve organ yolunu çizer; henüz varılmayan organlar gizli kalır
func paint():
	var s = STOPS[mini(stop,STOPS.size()-1)]
	world.enter(s[1])
	for i in path.size():
		var known = i <= stop
		path[i].text = (STOPS[i][0] if known else "?") + ("" if i == path.size()-1 else "   →  ")
		path[i].modulate = Color("64ffcc") if i == stop else (Color.WHITE if known else Color("7f9bb0"))

func say(text,time,color=Color.WHITE):
	toast.text = text
	toast.modulate = color
	toast_time = time
	toast_box.visible = gate == null # Soru açıkken aynı yeri paylaşırlar

func move(d):
	if not paused and ending < 0:
		lane = clampi(lane+d,0,2)

func jump():
	if air_time < 0 and not paused and ending < 0:
		air_time = 0.0

func height():
	if air_time < 0:
		return 0.0
	var k = air_time/0.78
	return 4*150*k*(1-k)

func _unhandled_input(e):
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_LEFT, KEY_A: move(-1)
			KEY_RIGHT, KEY_D: move(1)
			KEY_SPACE, KEY_UP, KEY_W: jump()
			KEY_ESCAPE, KEY_P: pause(not paused)
	elif e is InputEventMouse and e.device != InputEvent.DEVICE_ID_EMULATION:
		if e is InputEventMouseMotion: # Karakter farenin bulunduğu şeride geçer
			move((0 if e.position.x < 520 else (1 if e.position.x < 760 else 2))-lane)
		elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_RIGHT:
			jump()
		elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			held = true
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT: # Dokunmatik: kaydır veya dokun
		if e.pressed:
			press = e.position
		elif press != null:
			var d = e.position-press
			press = null
			if absf(d.x) > 40 and absf(d.x) > absf(d.y):
				move(signi(int(d.x)))
			else:
				jump()

var frames = 0
var spent = 0.0

func _process(dt):
	if not paused: # İki saniyede 30 karenin altında kalırsa görüntü hafifletilir
		frames += 1
		spent += dt
		if dt > 0.5: # Sekme arka plandaydı
			frames = 0
			spent = 0.0
		if spent > 2.0:
			if frames < 60 and world.size.x > 640:
				world.lighter()
			frames = 0
			spent = 0.0
	step(minf(dt,0.05))

func step(dt):
	if over or paused:
		return
	clock += dt
	slow = maxf(0,slow-dt)
	safe = maxf(0,safe-dt)
	surf = maxf(0,surf-dt)
	if toast_time > 0:
		toast_time -= dt
		if toast_time <= 0:
			toast_box.hide()
	held = held and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	var turbo = game.reserve > 0 and ending < 0 and (turbo_button.button_pressed or Input.is_key_pressed(KEY_SHIFT) or held)
	if turbo:
		game.reserve = maxf(0,game.reserve-dt)
	if turbo or surf > 0:
		safe = maxf(safe,0.15) # Hızlanırken engeller zarar vermez
	var v = SPEED*(0.45 if slow > 0 else (1.6 if (turbo or surf > 0) and not gate else 1.0))
	if ending >= 0:
		v = SPEED*0.5
	travelled += v*dt
	world.roll(v*dt*U,travelled*U)
	smile = maxf(0,smile-dt)
	if air_time >= 0:
		air_time += dt
		if air_time > 0.78:
			air_time = -1.0
	foot = move_toward(foot,lane,7.5*dt)
	if ending >= 0:
		board(dt)
	else:
		if clock < STOPS[stop][7]-1.5: # Yoldaki son engeller bu payda geçilir
			spawn(v*dt)
		elif gate == null and items.is_empty():
			open_gate()
		advance(v*dt)
	if not over:
		place()

func side(l):
	return (l-1)*world.LANE

func place():
	var h = height()
	var f = 2 if h > 0 else int(travelled/40)%8
	var front = smile > 0 or (ending >= 0 and ending < 1.6)
	hero.texture = game.hero_frame(game.runner if info.shrink else (15 if kind == "dolasim" else 16),f,front)
	# Besin sindirildikçe küçülür
	var wide = 3.1-0.2*mini(stop,STOPS.size()-1) if info.shrink else 3.1
	wide = lerpf(hero.get_meta("wide"),wide,0.06)
	hero.set_meta("wide",wide)
	hero.pixel_size = wide/hero.texture.get_width()
	var up = wide*0.43+h*H+(0.0 if h > 0 else absf(sin(travelled/80.0*PI/2))*0.1)
	if ending < 1.6:
		hero.position = world.at(side(foot),up,0)
	hero.rotation.z = (lane-foot)*-0.14
	hero.modulate.a = 0.45 if safe > 0 and slow > 0 and int(clock*12)%2 else 1.0
	if pack: # Oksijeni azalan kan koyulaşır; kılcal damarın ortasında yük değişir
		var gas = info.load[mini(stop,STOPS.size()-1)]
		if gas == "hucre":
			gas = "hava" if clock < STOPS[stop][7]*0.5 and wrong_here == 0 else "karbon"
		pack.texture = art(ART[gas])
		pack.pixel_size = (1.35+0.08*sin(travelled/60))/320
		pack.position = hero.position+Vector3(0,0.75 if front else 0.25,-0.3 if front else 0.35)
		var blood = Color.WHITE if gas == "hava" else Color(0.62,0.42,0.52)
		hero.modulate = Color(hero.modulate.lerp(blood,0.05),hero.modulate.a)
	shadow.position = world.at(side(foot),0.07,-0.1)
	shadow.scale = Vector3.ONE*(1-h/320)
	for item in items:
		var far = item.x*U
		item.node.position = world.at(side(item.lane),item.y,far)
		item.node.modulate.a = clampf((AHEAD*U-far)/9.0,0,1)
		if item.shade:
			item.shade.position = world.at(side(item.lane),0.06,far)
			item.shade.modulate.a = clampf((40-far)/20.0,0,1)
	if gate:
		for l in 3:
			var g = gate.signs[l]
			g.position = world.at(side(l),1.5,gate.x*U)
			g.modulate = Color("ffe28a") if l == lane else Color(1,1,1,0.8)
			choices[l].modulate = Color("ffe28a") if l == lane else Color("cfe3ee")
	world.aim(side(foot))
	stats.text = "%s %d     Enerji %d     Kalkan %d     Turbo %d sn     Kombo ×%d" % [info.loot_name,game.loot[kind],game.energy,game.shield,ceil(game.reserve),game.combo]

func add(what,l,x,lift=0.0):
	var block = RUNS.HIT.has(what)
	var texture = art(ART[what]) if ART.has(what) else game.icon(15+game.HERO.find({"toz":"Toz Canavarı","mikrop":"Mikrop"}.get(what,what)))
	var size = SIZE.get(what,82.0)*H*1.05
	var n = card(texture,size)
	var y = lift*H+(0.16 if what in FLAT else (size*0.44 if block or what in ["dalga","hucre"] else 0.8))
	items.append({"kind":what,"lane":l,"x":x,"y":y,"node":n,"block":block,"lift":lift,"shade":shade(size*0.8) if block and not what in FLAT else null})

# Bu durakta yoldan toplanan
func loot():
	return info.load[mini(stop,STOPS.size()-1)] if info.has("load") else info.loot

func spawn(dx):
	next_row -= dx
	if next_row > 0:
		return
	next_row = randf_range(480,600)
	var order = [0,1,2]
	order.shuffle()
	var kinds = STOPS[stop][6]
	var blocked = 2 if stop > 0 and randf() < 0.4 else 1
	for i in blocked:
		var what = kinds.pick_random()
		add(what,order[i],AHEAD)
		if not what in TALL and randf() < 0.5: # Engelin üstünde zıplama yayı
			for j in 3:
				add("hava" if loot() == "hucre" else loot(),order[i],AHEAD-70+70*j,[70,110,70][j])
	var gift = STOPS[stop][8]
	if gift == "dalga" and randf() < 0.6:
		add(gift,order[2],AHEAD)
	elif gift != "" and gift != "dalga" and sugar > 0 and randf() < 0.35:
		sugar -= 1
		add(gift,order[2],AHEAD)
	else:
		var wide = loot() == "hucre"
		for j in (2 if wide else 4):
			add(loot(),order[2],AHEAD-90+(170 if wide else 70)*j)

func open_gate():
	var s = STOPS[stop]
	var names = s[3].duplicate()
	names.shuffle()
	gate = {"names":names,"signs":[],"x":SPEED*5.0}
	question.text = s[4]
	banner.show()
	toast_box.hide()
	for l in 3: # Işıklı halkalar; cevaplar üstlerinde ve soru kutusunda şerit sırasıyla yazar
		choices[l].text = ["◀  ","▲  ","▶  "][l]+names[l]
		var g = card(ring(),2.3)
		var t = Label3D.new()
		t.text = names[l]
		t.font_size = 72
		t.outline_size = 26
		t.outline_modulate = Color("0e2f4d")
		t.pixel_size = 0.0042
		t.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		t.autowrap_mode = TextServer.AUTOWRAP_WORD
		t.width = 480
		t.render_priority = 4
		t.outline_render_priority = 3
		g.add_child(t)
		gate.signs.append(g)

func ring():
	var g = Gradient.new()
	g.offsets = PackedFloat32Array([0.0,0.72,0.8,0.86,0.93,1.0])
	g.colors = PackedColorArray([Color(0.1,0.5,0.6,0.25),Color(0.2,0.8,0.8,0.35),Color("5cf0d8"),Color.WHITE,Color("5cf0d8"),Color(0.3,1,0.9,0)])
	var t = GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5,0.5)
	t.fill_to = Vector2(1,0.5)
	t.width = 256
	t.height = 256
	return t

func advance(dx):
	for item in items.duplicate():
		item.x -= dx
		var near = absf(item.x)
		var same = absf(foot-item.lane) < 0.52
		if item.block:
			if near < 46 and same and safe <= 0 and (item.kind in TALL or height() < 42):
				hit(item)
		elif near < 52 and same and (absf(height()-item.lift) < 72 or item.kind == "dalga"):
			collect(item)
		if item in items and item.x < -190:
			drop(item)
	if gate:
		gate.x -= dx
		if gate.x <= 20:
			judge()

func drop(item):
	items.erase(item)
	item.node.queue_free()
	if item.shade:
		item.shade.queue_free()

func collect(item):
	items.erase(item)
	if item.kind in [info.loot,"hucre","karbon"]:
		game.loot[kind] += 1
		if item.kind == "hucre":
			say("Hücreye oksijen verdin, karbondioksiti aldın!",1.6,Color("68ffbd"))
	elif item.kind == "Akyuvar":
		game.shield += 1
		say("Akyuvar sana bir kalkan verdi!",1.6,Color("68ffbd"))
	elif item.kind == "dalga":
		surf = 1.1
		say(info.wave,1.4,Color("ffd166"))
	else:
		game.energy += 1
	var t = item.node.create_tween().set_parallel()
	t.tween_property(item.node,"scale",Vector3.ONE*1.7,0.18)
	t.tween_property(item.node,"modulate:a",0.0,0.18)
	t.chain().tween_callback(item.node.queue_free)

func hit(item):
	hits += 1
	safe = 1.4
	if game.shield > 0:
		game.shield -= 1
		say("Kalkan seni korudu!",1.6,Color("ffd166"))
	else:
		slow = 1.0
		say(RUNS.HIT[item.kind],1.6,Color("ffd166"))

func judge():
	var s = STOPS[stop]
	var right = gate.names[lane] == s[3][0]
	for l in 3:
		var p = gate.signs[l]
		if l != lane:
			p.queue_free()
			continue
		p.get_child(0).free()
		p.modulate = Color("68ffbd") if right else Color("ff7a7a")
		var t = p.create_tween().set_parallel()
		t.tween_property(p,"scale",Vector3.ONE*1.5,0.3)
		t.tween_property(p,"modulate:a",0.0,0.3)
		t.chain().tween_callback(p.queue_free)
	gate = null
	banner.hide()
	if not right: # Kısa bir tur daha koşup aynı soruya döner
		wrong += 1
		wrong_here += 1
		game.combo = 0
		clock = s[7]-4.0
		next_row = 300
		say("İpucu: "+s[5]+" Kapı birazdan tekrar geliyor.",6.0,Color("ffd166"))
		return
	game.combo += 1
	game.best = maxi(game.best,game.combo)
	say("Doğru! "+s[5],5.0,Color("68ffbd"))
	smile = 0.9
	stop += 1
	wrong_here = 0
	clock = 0.0
	next_row = 500
	if stop < STOPS.size():
		paint()
	else:
		ending = 0.0
		lane = 1
		air_time = -1.0
		say(info.end,9.0,Color("68ffbd"))
		if kind == "solunum": # Oksi alyuvara binip kana karışır
			ride = card(game.hero_frame(15,0,true),3.1)
			ride.position = world.at(9,1.3,2)

# Final: karakter oyuncuya gülümser, sonra ışığa doğru koşar
func board(dt):
	ending += dt
	var go = maxf(0,ending-1.6)
	var far = go*go*9
	if ride:
		ride.texture = game.hero_frame(15,int(travelled/40)%8,ending < 1.6)
		ride.pixel_size = 3.1/ride.texture.get_width()
		ride.position = world.at(lerpf(9,2.0,ease(minf(ending,1.0),0.4))*(1-minf(go*2,1)),1.35,far)
	if go > 0:
		var hop = sin(minf(go*2,1)*PI)*1.2
		hero.position = world.at(side(foot),1.35+hop+(1.9*minf(go*2,1) if ride else 0.0),far-0.1)
		shadow.hide()
	if ending > 4.2:
		finish()

func finish():
	if not over:
		over = true
		game.quiz()
