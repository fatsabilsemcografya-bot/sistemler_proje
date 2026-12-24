extends Control
# Nefron koşusu: üç şerit, yararlıları topla, atıklardan kaç.
signal picked(item)
signal hit(item)
signal finished

const WIDTH = 880.0
const GOAL = 12
const LANES = [102.0,177.0,252.0]
const RUNNER_X = 150.0
const USEFUL = ["Glikoz","Amino asit","Su"]
const WASTE = ["Üre","Kreatinin"]
const COLORS = {"Glikoz":Color("ffd166"),"Amino asit":Color("ff958b"),"Su":Color("7fd8ff"),"Üre":Color("c6afff"),"Kreatinin":Color("b9c77a")}

var waste_rate = 0.3
var lane = 1
var y = LANES[1]
var items = []
var flying = []
var collected = 0
var running = false
var over = false
var time = 0.0
var distance = 0.0
var next_wave = 0.0
var stun = 0.0

func _ready():
	custom_minimum_size = Vector2(WIDTH,300)
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP

func move(to):
	if over:
		return
	running = true
	lane = clampi(to,0,2)

func _input(event):
	if over or not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_UP, KEY_W: move(lane-1)
		KEY_DOWN, KEY_S: move(lane+1)
		KEY_SPACE, KEY_ENTER: move(lane)
		_: return
	get_viewport().set_input_as_handled()

func _gui_input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		move(0 if event.position.y < 140 else (1 if event.position.y < 215 else 2))
		accept_event()

func _process(dt):
	step(dt)
	queue_redraw()

func step(dt):
	time += dt
	for f in flying:
		f.pos.y -= 330*dt
	flying = flying.filter(func(f): return f.pos.y > 20)
	if not running or over:
		return
	stun = maxf(0,stun-dt)
	y = lerpf(y,LANES[lane],1.0-exp(-14*dt))
	var speed = (280.0+10*collected)*(0.55 if stun > 0 else 1.0)
	distance += speed*dt
	next_wave -= speed*dt
	if next_wave <= 0:
		wave()
		next_wave = 350.0
	for item in items.duplicate():
		item.x -= speed*dt
		if item.x < -60:
			items.erase(item)
		elif absf(item.x-RUNNER_X) < (28 if item.id in WASTE else 42) and absf(LANES[item.lane]-y) < 38:
			touch(item)
			if over:
				return

# Her dalgada bir yararlı madde vardır. Üç şerit birden atıkla kapanmaz.
func wave():
	var order = [0,1,2]
	order.shuffle()
	add(USEFUL.pick_random(),order[0])
	add(WASTE.pick_random(),order[1])
	if randf() < waste_rate:
		add("Üre",order[2])

func add(id,at):
	items.append({"id":id,"lane":at,"x":WIDTH+60.0})

func touch(item):
	if item.id in WASTE:
		if stun > 0:
			return
		items.erase(item)
		stun = 0.9
		hit.emit(item.id)
		return
	items.erase(item)
	collected += 1
	flying.append({"id":item.id,"pos":Vector2(item.x,LANES[item.lane])})
	picked.emit(item.id)
	if collected == GOAL:
		over = true
		items.clear()
		finished.emit()

func text(at,t,n,color,width=160.0):
	draw_string(get_theme_default_font(),at-Vector2(width/2,0),t,HORIZONTAL_ALIGNMENT_CENTER,width,n,color)

func _draw():
	draw_rect(Rect2(Vector2.ZERO,size),Color("0c4a63"))
	# Kılcal damar
	draw_rect(Rect2(0,0,size.x,42),Color("a93345"))
	for i in 12:
		var x = fposmod(i*84.0+time*40,size.x+80)-40
		draw_circle(Vector2(x,21),11,Color("d9525f"))
		draw_circle(Vector2(x,21),5,Color("bd3f4e"))
	text(Vector2(size.x/2,28),"Kılcal damar   •   Kana dönen %d / %d" % [collected,GOAL],18,Color.WHITE,520)
	# Nefron tüpünün hücre duvarı
	for i in 25:
		var x = fposmod(i*40.0-distance,1000.0)-50
		draw_circle(Vector2(x,50),19,Color("ff9f7a"))
		draw_circle(Vector2(x,49),6,Color("d96f63"))
		draw_circle(Vector2(x,301),19,Color("ff9f7a"))
		draw_circle(Vector2(x,302),6,Color("d96f63"))
	for line in [139.0,214.0]:
		for i in 17:
			var x = fposmod(i*60.0-distance,1020.0)-70
			draw_line(Vector2(x,line),Vector2(x+28,line),Color(1,1,1,0.16),3)
	for item in items:
		molecule(item.id,Vector2(item.x,LANES[item.lane]))
	for f in flying:
		molecule(f.id,f.pos)
	runner()
	if not running:
		draw_rect(Rect2(230,112,620,130),Color(0.02,0.16,0.23,0.88))
		text(Vector2(540,150),"Topla: Glikoz, Amino asit, Su",22,Color("68ffbd"),600)
		text(Vector2(540,184),"Kaç: dikenli Üre ve Kreatinin",22,Color("ffd166"),600)
		text(Vector2(540,220),"Başlamak için bir şeride dokun veya ↑ ↓ tuşlarına bas",18,Color.WHITE,600)

func molecule(id,at):
	var c = COLORS[id]
	if id in WASTE:
		var points = PackedVector2Array()
		for i in 20:
			points.append(at+Vector2.from_angle(i*PI/10+time)*(33 if i%2 == 0 else 24))
		draw_colored_polygon(points,c)
	else:
		draw_circle(at,30,c)
		draw_circle(at+Vector2(-11,-14),6,Color(1,1,1,0.6))
	var words = id.split(" ")
	for i in words.size():
		text(at+Vector2(0,5+(i-(words.size()-1)*0.5)*14),words[i],14 if id != "Kreatinin" else 11,Color("052b3b"),70)

func runner():
	var moving = running and not over
	var phase = distance*0.055
	var at = Vector2(RUNNER_X,y-(absf(sin(phase))*5 if moving else 0.0))
	var body = Color("4cc3f5")
	if stun > 0 and int(time*14)%2 == 0:
		body = Color("ffb0a8")
	for side in [0.0,PI]:
		var swing = sin(phase+side)*13 if moving else (6.0 if side == 0.0 else -6.0)
		var foot = at+Vector2(swing,33-maxf(0,cos(phase+side))*(7 if moving else 0))
		draw_line(at+Vector2(swing*0.3,17),foot,Color("1f7fb0"),6)
		draw_circle(foot+Vector2(3,0),5,Color("ff6f5e"))
	draw_colored_polygon(PackedVector2Array([at+Vector2(-20,-7),at+Vector2(-4,-37),at+Vector2(20,-7)]),body)
	draw_circle(at,22,body)
	for ex in [-3,12]:
		draw_circle(at+Vector2(ex,-4),4,Color("102a38"))
		draw_circle(at+Vector2(ex+1,-5),1.5,Color.WHITE)
	if stun > 0:
		draw_circle(at+Vector2(5,8),4,Color("102a38"))
	else:
		draw_arc(at+Vector2(5,4),6,0.2,PI-0.2,10,Color("102a38"),2.5)
