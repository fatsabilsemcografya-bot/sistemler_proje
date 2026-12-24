extends CanvasLayer
# Koşu motoru: üç şerit, zıplama, turbo ve organ sınırlarında bilgi kapıları.
# Bölüm içerikleri runs.gd dosyasındadır; kind hangi bölümün oynanacağını seçer.

const RUNS = preload("res://runs.gd")
const TALL = ["kil","duman","dis","balon","villus","artik"] # Üstünden zıplanamaz, şerit değiştirmek gerekir
const LANES = [402.0,502.0,604.0]
const HERO_X = 250.0
const SPEED = 420.0
const ART = {"hava":8,"mukus":9,"kil":10,"duman":11,"dis":12,"tukuruk":13,"asit":14,"balon":15,"villus":16,"artik":17,"dalga":18,"parca":19}
const FLAT = ["mukus","tukuruk","asit"]
const SIZE = {"hava":52.0,"parca":54.0,"dalga":190.0,"mukus":150.0,"tukuruk":150.0,"asit":150.0,"kil":170.0,"duman":160.0,"dis":150.0,"balon":160.0,"villus":160.0,"artik":150.0,"toz":112.0,"mikrop":118.0}

var game
var kind = "solunum"
var info: Dictionary
var STOPS: Array
var surf = 0.0 # Kasılma dalgasının ücretsiz hızı
var stop = 0
var lane = 1
var foot = LANES[1]
var air_time = -1.0 # Negatifse yerde
var clock = 0.0     # Bu organda geçen süre
var travelled = 0.0
var next_row = 1100.0
var slow = 0.0
var safe = 0.0
var hits = 0
var wrong = 0
var sugar = 0
var items = []
var gate = null
var over = false
var ending = -1.0
var paused = false
var turbo_button: Button
var press = null
var held = false # Sol fare tuşu koşu alanında basılı tutuluyor

var worlds = []
var hero: Sprite2D
var shadow: Polygon2D
var field: Node2D
var stats: Label
var path: Array = []
var banner: PanelContainer
var question: Label
var toast: Label
var toast_box: PanelContainer
var toast_time = 0.0
var menu: PanelContainer
var ride: Sprite2D

func _ready():
	info = RUNS.ALL[kind]
	STOPS = info.stops
	sugar = mini(game.count_groups[0],8)
	for i in 2:
		var w = TextureRect.new()
		w.stretch_mode = TextureRect.STRETCH_TILE
		w.size = Vector2(2560,720)
		w.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(w)
		worlds.append(w)
	field = Node2D.new()
	add_child(field)
	shadow = blob(46)
	hero = Sprite2D.new()
	field.add_child(hero)
	hud()
	paint()
	say("Fareyi oynat: şerit değiştir   •   Sağ tık: zıpla   •   Sol tuşu basılı tut: turbo\nKlavye: ▲ ▼, boşluk, Shift   •   Dokunmatik: kaydır ve dokun",5.0)
	place()

func art(i):
	var a = AtlasTexture.new()
	a.atlas = preload("res://run.png")
	a.region = Rect2(i%4*320,i/4*320,320,320)
	return a

func blob(r):
	var p = Polygon2D.new()
	var pts = PackedVector2Array()
	for i in 24:
		pts.append(Vector2(cos(i*TAU/24)*r,sin(i*TAU/24)*r*0.26))
	p.polygon = pts
	p.color = Color(0.25,0.02,0.1,0.3)
	field.add_child(p)
	return p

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
	banner = box_at(Rect2(240,128,800,0))
	question = game.label(banner,"",25)
	banner.hide()
	toast_box = box_at(Rect2(262,628,756,0))
	toast = game.label(toast_box,"",18)
	toast.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	key_button("▲",Vector2(12,572),110,"Button",move.bind(-1))
	key_button("▼",Vector2(12,644),110,"Button",move.bind(1))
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
	var back = worlds.pop_front() # Yeni dünya eskisinin üstünde belirir
	worlds.append(back)
	back.texture = load("res://run_%s.webp" % s[1])
	move_child(back,1)
	back.modulate = Color(s[2],0)
	back.create_tween().tween_property(back,"modulate:a",1.0,0.6)
	for i in path.size():
		var known = i <= stop
		path[i].text = (STOPS[i][0] if known else "?") + ("" if i == path.size()-1 else "   →  ")
		path[i].modulate = Color("64ffcc") if i == stop else (Color.WHITE if known else Color("7f9bb0"))

func say(text,time,color=Color.WHITE):
	toast.text = text
	toast.modulate = color
	toast_time = time
	toast_box.show()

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
			KEY_UP, KEY_W: move(-1)
			KEY_DOWN, KEY_S: move(1)
			KEY_SPACE: jump()
			KEY_ESCAPE, KEY_P: pause(not paused)
	elif e is InputEventMouse and e.device != InputEvent.DEVICE_ID_EMULATION:
		if e is InputEventMouseMotion: # Oksi farenin bulunduğu şeride geçer
			move((0 if e.position.y < 432 else (1 if e.position.y < 531 else 2))-lane)
		elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_RIGHT:
			jump()
		elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			held = true
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT: # Dokunmatik: kaydır veya dokun
		if e.pressed:
			press = e.position
		elif press != null:
			var dy = e.position.y-press.y
			press = null
			if absf(dy) > 40:
				move(signi(int(dy)))
			else:
				jump()

func _process(dt):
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
	for w in worlds:
		w.position.x = -fposmod(travelled,1280.0)
	if air_time >= 0:
		air_time += dt
		if air_time > 0.78:
			air_time = -1.0
	foot = move_toward(foot,LANES[lane],820*dt)
	if ending >= 0:
		board(dt)
	else:
		if clock < STOPS[stop][7]:
			spawn(v*dt)
		elif gate == null and items.is_empty():
			open_gate()
		advance(v*dt)
	if not over:
		place()

func place():
	var h = height()
	var step_frame = 2 if h > 0 else int(travelled/36)%8
	if kind == "solunum":
		hero.texture = art(step_frame)
		hero.scale = Vector2.ONE*0.55
	else:
		hero.texture = game.runner_frame(game.runner,step_frame)
		# Besin sindirildikçe küçülür
		var size = 0.74-0.05*mini(stop,STOPS.size()-1) if info.shrink else 0.74
		hero.scale = Vector2.ONE*(size if stop == 0 else lerpf(hero.scale.x,size,0.06))
	var tall = hero.texture.get_height()*hero.scale.y*0.455
	var bob = 0.0 if h > 0 else absf(sin(travelled/72.0*PI/2))*6
	if ending < 1.0:
		hero.position = Vector2(HERO_X,foot-tall-h-bob)
	hero.z_index = roundi((foot-LANES[0])/50)+1
	hero.modulate.a = 0.45 if safe > 0 and slow > 0 and int(clock*12)%2 else 1.0
	shadow.position = Vector2(HERO_X,foot+2)
	shadow.scale = Vector2.ONE*(1-h/320)
	stats.text = "%s %d     Enerji %d     Kalkan %d     Turbo %d sn     Kombo ×%d" % [info.loot_name,game.loot[kind],game.energy,game.shield,ceil(game.reserve),game.combo]

func add(what,l,x,lift=0.0):
	var n = Sprite2D.new()
	var block = RUNS.HIT.has(what)
	if ART.has(what):
		n.texture = art(ART[what])
	else: # Karakterler: engel ya da toplanan dost
		n.texture = game.icon(15+game.HERO.find({"toz":"Toz Canavarı","mikrop":"Mikrop"}.get(what,what)))
		n.flip_h = block
	var size = SIZE.get(what,82.0)
	n.scale = Vector2.ONE*size/n.texture.get_width()
	n.position = Vector2(x,LANES[l]-lift-(12.0 if what in FLAT else (size*0.44 if block or what == "dalga" else 48.0)))
	n.z_index = l*2 if block else l*2+1
	field.add_child(n)
	items.append({"kind":what,"lane":l,"node":n,"block":block,"lift":lift})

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
		add(what,order[i],1380)
		if not what in TALL and randf() < 0.5: # Engelin üstünde zıplama yayı
			for j in 3:
				add(info.loot,order[i],1310+70*j,[70,110,70][j])
	var gift = STOPS[stop][8]
	if gift == "dalga" and randf() < 0.6:
		add(gift,order[2],1400)
	elif gift != "" and gift != "dalga" and sugar > 0 and randf() < 0.35:
		sugar -= 1
		add(gift,order[2],1400)
	else:
		for j in 4:
			add(info.loot,order[2],1290+70*j)

func open_gate():
	var s = STOPS[stop]
	var names = s[3].duplicate()
	names.shuffle()
	gate = {"names":names,"signs":[]}
	question.text = s[4]
	banner.show()
	toast_box.hide()
	for l in 3:
		var p = PanelContainer.new()
		p.theme = preload("res://bio.tres")
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p.custom_minimum_size = Vector2(230,0)
		game.label(p,names[l],24)
		p.position = Vector2(HERO_X+SPEED*5.0,LANES[l]-66)
		p.z_index = l*2
		field.add_child(p)
		gate.signs.append(p)

func advance(dx):
	for item in items.duplicate():
		var n = item.node
		n.position.x -= dx
		var near = absf(n.position.x-HERO_X)
		var same = absf(foot-LANES[item.lane]) < 52
		if item.block:
			if near < 46 and same and safe <= 0 and (item.kind in TALL or height() < 42):
				hit(item)
		elif near < 52 and same and (absf(height()-item.lift) < 72 or item.kind == "dalga"):
			collect(item)
		if is_instance_valid(n) and n.position.x < -120:
			drop(item)
	if gate:
		for p in gate.signs:
			p.position.x -= dx
		if gate.signs[0].position.x <= HERO_X+30:
			judge()

func drop(item):
	items.erase(item)
	item.node.queue_free()

func collect(item):
	items.erase(item)
	if item.kind == info.loot:
		game.loot[kind] += 1
	elif item.kind == "dalga":
		surf = 1.1
		say("Kasılma dalgası seni ileri itti!",1.4,Color("ffd166"))
	else:
		game.energy += 1
	var t = item.node.create_tween().set_parallel()
	t.tween_property(item.node,"scale",item.node.scale*1.7,0.18)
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
		p.modulate = Color("68ffbd") if right and l == lane else Color(1,1,1,0.6)
		var t = p.create_tween()
		t.tween_property(p,"modulate:a",0.0,0.5)
		t.tween_callback(p.queue_free)
	gate = null
	banner.hide()
	if not right: # Kısa bir tur daha koşup aynı soruya döner
		wrong += 1
		game.combo = 0
		clock = s[7]-2.5
		next_row = 300
		say("İpucu: "+s[5]+" Kapı birazdan tekrar geliyor.",6.0,Color("ffd166"))
		return
	game.combo += 1
	game.best = maxi(game.best,game.combo)
	say("Doğru! "+s[5],5.0,Color("68ffbd"))
	stop += 1
	clock = 0.0
	next_row = 500
	if stop < STOPS.size():
		paint()
	else:
		ending = 0.0
		lane = 1
		air_time = -1.0
		if kind != "solunum":
			say(info.end,9.0,Color("68ffbd"))
			return
		ride = Sprite2D.new()
		ride.texture = game.icon(15+game.HERO.find("Alyuvar"))
		ride.position = Vector2(1420,LANES[1]-70)
		ride.scale = Vector2.ONE*0.5
		ride.z_index = 2
		field.add_child(ride)

# Final: Oksi alyuvara binip kana karışır, besinler ise koşarak uzaklaşır
func board(dt):
	ending += dt
	if kind != "solunum":
		if ending >= 1.0:
			hero.position.x += 620*dt
			shadow.hide()
		if ending > 3.2:
			finish()
		return
	if ending < 1.0:
		ride.position.x = lerpf(1420,HERO_X+190,ease(ending,0.4))
		return
	var seat = ride.position+Vector2(0,-120)
	if ending < 1.6:
		var k = (ending-1.0)/0.6
		hero.position = Vector2(HERO_X,LANES[1]-80).lerp(seat,k)-Vector2(0,sin(k*PI)*90)
		say(info.end,9.0,Color("68ffbd"))
	else:
		ride.position.x += dt*(200+(ending-1.6)*500)
		hero.position = seat
	shadow.hide()
	if ending > 3.8:
		finish()

func finish():
	if not over:
		over = true
		game.quiz()
