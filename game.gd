extends Node2D

const FOOD = ["Elma","Tam buğday ekmeği","Muz","Yulaf","Makarna","Yumurta","Yoğurt","Mercimek","Balık","Badem","Zeytinyağı","Avokado","Ceviz","Tereyağı","Chia tohumu"]
const GROUPS = ["Karbonhidrat","Protein","Yağ"]
const TINT = ["Gold","Coral","Purple"]
const SYSTEMS = ["Sindirim","Dolaşım","Solunum","Boşaltım","Koordinasyon"]
# Durak, görev, doğru yanıt, diğer seçenekler, açıklama
const Q = [
 ["Ağız","Nişastalı ekmeğe uygun enzimi sürükle veya seç.","Amilaz","Lipaz","Pepsin","Dişler besini küçültür. Tükürük amilazı nişastayı parçalamaya başlar."],
 ["Yutak","Yutkunurken besinin soluk borusuna girmesini hangi yapı önler?","Gırtlak kapağı","Diyafram","Dil altı bezi","Gırtlak kapağı yutkunurken soluk yolunu korur. Lokma yemek borusuna geçer."],
 ["Yemek borusu","Lokmayı mideye taşıyan kas dalgalarına ne denir?","Peristaltizm","Difüzyon","Süzülme","Ardışık kasılmalar lokmayı yer çekimine karşı bile ilerletebilir."],
 ["Mide","Pepsinin iyi çalıştığı asidik ortamı ayarla.","2","","","Pepsin pH 2 civarında proteinleri daha küçük peptitlere ayırır."],
 ["İnce bağırsak","Safranın küçük damlalara ayırdığı yağı hangi enzim sindirir?","Lipaz","Amilaz","Pepsin","Safra enzim değildir. Lipaz yağları parçalar, villuslar emilim alanını artırır."],
 ["Kalın bağırsak","Kalan su ve minerallerin emildiği son bağırsak durağını işaretle.","Kalın bağırsak","Mide","Yemek borusu","Suyun çoğu ince bağırsakta emilir. Kalın bağırsak kalan suyun bir kısmını alır."],
 ["Sağ kalp","Sağ karıncık, oksijence fakir kanı hangi organa pompalar?","Akciğer","Beyin","Mide","Kan sağ kulakçıktan sağ karıncığa geçer. Akciğer atardamarı onu akciğerlere taşır. Kapakçıklar geri akışı önler."],
 ["Akciğer kılcalları","Oksijen alan kan kalbin hangi odacığına döner?","Sol kulakçık","Sağ kulakçık","Sağ karıncık","Akciğer toplardamarları oksijence zengin kanı sol kulakçığa getirir. Küçük dolaşım burada tamamlanır."],
 ["Sol kalp ve aort","Kalpten dokulara giden kan hangi damarla yola çıkar?","Atardamar","Toplardamar","Lenf damarı","Kalp kanı pompalar. Kılcallarda madde alışverişi olur, toplardamarlar kanı geri getirir."],
 ["Vücut kılcalları","Dokulardan dönen kan kalbin hangi odacığına gelir?","Sağ kulakçık","Sol kulakçık","Sol karıncık","Toplardamarlar kanı sağ kulakçığa getirir. Büyük dolaşım burada tamamlanır ve tur yeniden başlar."],
 ["Akciğer","Alveollerden kana geçen hangi gaz oksijenli solunumda kullanılır?","Oksijen","Karbondioksit","Azot","Hücreler oksijenle besinlerden ATP üretir. CO₂ kanla akciğerlere döner."],
 ["Böbrek","Sağlıklı bir nefronda süzüldükten sonra normalde tümü geri emilen madde nedir?","Glikoz","Üre","Kreatinin","Glikoz kana döner. Üre gibi atıkların önemli bir bölümü idrarla uzaklaşır."],
 ["Bağışıklık","Kanda dolaşarak mikroplara karşı savunmaya katılan hücre hangisi?","Akyuvar","Alyuvar","Kas hücresi","Akyuvarlar savunmada görev alır. Alyuvarlar oksijen taşır."],
 ["Sinir sistemi","Koşarken solunumu düzenleyen beyin sapı hangi sisteme aittir?","Sinir sistemi","Sindirim","Boşaltım","Sinir sistemi kalp ve solunumu düzenler. Kan, sindirimden gelen glikozu ve O₂’yi hücreye taşır."]
]
var deck = []
var count_groups = [0,0,0]
var stage = 0
var combo = 0
var best = 0
var energy = 0
var shield = 0
var reserve = 0.0
var mistakes = 0
var active = false
var feedback: Label
var stats: Label
var go: Button
var tube: HBoxContainer
var layers = []
const RUN_SCENE = preload("res://run/Run.tscn")
const FIRST_OTHER_SYSTEM = 6
const STOMACH = 3
const LUNGS = 10
# Digestion and circulation are both played as running courses.
const RUN_STAGES = 10
const RED_CELL = 15
const MIN_OXYGEN = 3
const LIVES := 5
var lives := LIVES
var course_start := {}
var oxygen := 0
var delivered := 0
var zapped := 0
# Foods still following the runner. Null until the first course of a tour starts.
var squad = null
const SQUAD_SIZE := 5 # Only for the automatic choice.
const MAX_FRIENDS := 14 # Two full rows still fit behind the runner.
var team_chosen := false
# Foods picked by the player. Their order is asked again before circulation starts.
var friends := []
var friend_buttons := {}
# Squad positions in the order they will protect the runner. The first one goes first.
var order := []
var ordered := false
var runner
var dashboard
var chosen := -1
var solved := false
var total_collected := 0
var science
var challenge
var cleared_guards := 0
var backdrop := Node2D.new()
var preview
var selection_title: Label
var roster_buttons := {}


func _ready():
	# Browsers offer no system fonts, so ship arrows and similar symbols (DejaVu Sans subset).
	ThemeDB.fallback_font.fallbacks = [preload("res://symbols.ttf")]
	add_child(backdrop)
	for i in 3:
		var p = Parallax2D.new()
		backdrop.add_child(p)
		p.autoscroll = Vector2(0,-[3,9,18][i])
		p.repeat_size = Vector2(0,720)
		if i == 0:
			p.autoscroll = Vector2.ZERO
			var bg = Sprite2D.new()
			bg.texture = preload("res://gut.png")
			bg.centered = false
			bg.scale = Vector2(1280,720)/bg.texture.get_size()
			p.add_child(bg)
		else:
			for j in 5:
				var s = Sprite2D.new()
				s.texture = icon((i*5+j+4)%15)
				s.position = Vector2(70+275*j+50*i,randf_range(0,720))
				s.scale = Vector2.ONE * i * 0.14
				s.modulate.a = 0.52
				p.add_child(s)
	menu()

func icon(i):
	var a = AtlasTexture.new()
	a.atlas = preload("res://foods.png")
	a.region = Rect2([0,318,642,956,1275][i%5],[0,315,632][i/5],315,314)
	return a

func clear():
	active = false
	for layer in layers:
		layer.hide()
		layer.queue_free()
	layers.clear()
	solved = false

func screen(id):
	var layer = load("res://"+id+".tscn").instantiate()
	add_child(layer)
	layers.append(layer)
	return layer.get_node("Root/Card/Stack")

func put(parent,node):
	parent.add_child(node)
	return node

func label(parent,t,n=20):
	var l = put(parent,Label.new())
	l.text = t
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size",n)
	return l

func bounce(b,f):
	b.pivot_offset = b.size/2
	b.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).tween_property(b,"scale",Vector2.ONE*f,0.19)

func button(parent,t,action,color="Button",drag=false):
	var b = put(parent,Button.new())
	if drag:
		b.set_script(preload("res://enzyme.gd"))
	b.text = t
	b.theme_type_variation = color
	b.pressed.connect(action)
	b.mouse_entered.connect(bounce.bind(b,1.06))
	b.mouse_exited.connect(bounce.bind(b,1.0))
	b.button_down.connect(bounce.bind(b,0.95))
	b.button_up.connect(bounce.bind(b,1.0))
	return b

func picture(parent,tex,n):
	var v = put(parent,TextureRect.new())
	v.texture = tex
	v.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	v.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	v.custom_minimum_size = Vector2.ONE*n
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return v

func menu():
	clear()
	var box = screen("Menu")
	label(box,"İnsan Vücudu Macerası",42)
	picture(box,preload("res://cover.png"),360)
	label(box,"10 parkur  •  9 sürpriz soru  •  14 biyo-geçit")
	button(box,"Hızlı başla   •   Koşucunu seç",quick_start)
	button(box,"Kendi takımımı kur",lab,"Gold")

func quick_start():
	deck = range(15)
	count_groups = [5,5,5]
	start()

func lab():
	clear()
	deck.clear()
	count_groups = [0,0,0]
	stage = 0
	combo = 0
	best = 0
	mistakes = 0
	var box = screen("Lab")
	label(box,"Besin Seçim Laboratuvarı",32)
	label(box,"Her gruptan en az bir seçim yap. Tekrar serbest. Öneri 5 + 5 + 5.")
	var grid = put(box,GridContainer.new())
	grid.columns = 5
	for i in 15:
		var b = button(grid,FOOD[i],choose.bind(i),TINT[i/5])
		b.icon = icon(i)
		b.add_theme_constant_override("icon_max_width",40)
		b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		b.custom_minimum_size.x = 205
	stats = label(box,"")
	tube = put(put(box,PanelContainer.new()),HBoxContainer.new())
	tube.custom_minimum_size.y = 40
	var row = put(box,HBoxContainer.new())
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	button(row,"Geri al",undo)
	button(row,"Dengeli doldur",balanced,"Gold")
	button(row,"Temizle",lab,"Coral")
	go = button(row,"Koşucunu seç",start)
	refresh()

func choose(i):
	if deck.size() < 15:
		deck.append(i)
		refresh()

func undo():
	deck.pop_back()
	refresh()

func balanced():
	deck = range(15)
	refresh()

func refresh():
	for c in tube.get_children():
		tube.remove_child(c)
		c.queue_free()
	count_groups = [0,0,0]
	for i in deck:
		count_groups[i/5] += 1
		picture(tube,icon(i),40).tooltip_text = FOOD[i]
	stats.text = "%d / 15     Karbonhidrat %d  •  ATP +%d      Protein %d  •  Kalkan +%d      Yağ %d  •  Rezerv %d sn" % [deck.size(),count_groups[0],count_groups[0]*4,count_groups[1],count_groups[1],count_groups[2],count_groups[2]*5]
	go.disabled = deck.size()!=15 or count_groups.has(0)
	go.modulate.a = 0.45 if go.disabled else 1.0

func start():
	if deck.size()!=15 or count_groups.has(0):
		return
	clear()
	energy = count_groups[0]*4
	shield = count_groups[1]
	reserve = count_groups[2]*5.0
	stage = 0
	combo = 0
	best = 0
	mistakes = 0
	total_collected = 0
	cleared_guards = 0
	oxygen = 0
	delivered = 0
	zapped = 0
	squad = null
	friends = []
	team_chosen = false
	ordered = false
	lives = LIVES
	science = preload("res://run/science.gd").new()
	var box = screen("Map")
	label(box,"Koşucunu seç",34)
	label(box,"Ağız   →   Yutak   →   Yemek borusu   →   Mide   →   İnce bağırsak   →   Kalın bağırsak",20)
	var row = put(box,HBoxContainer.new())
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	var preview_col = put(row,VBoxContainer.new())
	var container = put(preview_col,SubViewportContainer.new())
	var viewport = put(container,SubViewport.new())
	viewport.size = Vector2i(275,248)
	viewport.own_world_3d = true
	viewport.transparent_bg = true
	viewport.msaa_3d = Viewport.MSAA_2X
	var camera = put(viewport,Camera3D.new())
	camera.position = Vector3(0,1.25,3.45)
	camera.fov = 37
	camera.look_at(Vector3(0,0.92,0))
	var fill = put(viewport,DirectionalLight3D.new())
	fill.rotation_degrees = Vector3(10,58,0)
	fill.light_energy = 0.57
	var sun = put(viewport,DirectionalLight3D.new())
	sun.rotation_degrees = Vector3(-32,-28,0)
	sun.light_energy = 1.6
	preview = put(viewport,Node3D.new())
	selection_title = label(preview_col,"",22)
	var roster = put(row,GridContainer.new())
	roster.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	roster.columns = 5
	roster_buttons.clear()
	for i in deck:
		if roster_buttons.has(i):
			continue
		var b = button(roster,"",pick_runner.bind(i),TINT[i/5])
		b.icon = icon(i)
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.add_theme_constant_override("icon_max_width",69)
		b.custom_minimum_size = Vector2(100,88)
		b.tooltip_text = FOOD[i]
		roster_buttons[i] = b
	pick_runner(deck.front())
	label(box,"Klavye: WASD ve Boşluk    •    Fare: İlk tıkla koş, sonra tıkla zıpla    •    Takımın arkandan gelir",19)
	go = button(box,"Takım arkadaşlarını seç   →",choose_friends)
	var row_bottom = put(box,HBoxContainer.new())
	row_bottom.alignment = BoxContainer.ALIGNMENT_CENTER
	button(row_bottom,"Takımı değiştir",lab,"Gold")
	button(row_bottom,"Ana menü",menu,"Purple")

func pick_runner(food: int):
	if not deck.has(food):
		return
	chosen = food
	for key in roster_buttons:
		roster_buttons[key].modulate = Color.WHITE if key == chosen else Color("b4c0cf")
	selection_title.text = FOOD[food]
	for child in preview.get_children():
		preview.remove_child(child)
		child.queue_free()
	var model = put(preview,preload("res://run/mascot.gd").new())
	model.build(chosen)
	model.rotation.y = -0.34
	var spin = model.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	spin.tween_property(model,"rotation:y",0.34,1.4)
	spin.tween_property(model,"rotation:y",-0.34,1.4)

func choose_friends():
	clear()
	team_chosen = true
	var box = screen("Map")
	label(box,"Takım arkadaşlarını seç",34)
	label(box,"Koşucun "+FOOD[chosen]+". İstediğin besinden istediğin kadar ekle, her tık bir arkadaş ekler.",19)
	var grid = put(box,GridContainer.new())
	grid.columns = 5
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	friend_buttons.clear()
	for i in 15:
		var b = button(grid,FOOD[i],add_friend.bind(i),TINT[i/5])
		b.icon = icon(i)
		b.add_theme_constant_override("icon_max_width",42)
		b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.custom_minimum_size = Vector2(200,76)
		friend_buttons[i] = b
	stats = label(box,"",19)
	tube = put(put(box,PanelContainer.new()),HBoxContainer.new())
	tube.alignment = BoxContainer.ALIGNMENT_CENTER
	tube.custom_minimum_size.y = 50
	var row = put(box,HBoxContainer.new())
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	button(row,"Benim için seç",auto_friends,"Gold")
	button(row,"Temizle",clear_friends,"Coral")
	go = button(row,"",choose_order if stage >= FIRST_OTHER_SYSTEM else begin_course)
	refresh_friends()

func ready_squad():
	if squad == null:
		if not team_chosen:
			friends = pick_squad()
		squad = friends.duplicate()

func choose_order():
	ready_squad()
	if squad.size() < 2:
		# Nothing to put in order.
		ordered = true
		begin_course()
		return
	clear()
	order = []
	var many: bool = squad.size() > 5
	var box = screen("Map")
	label(box,"Seni kim, hangi sırayla korusun?",34)
	label(box,"Mikrop sana çarpacakken bu sıradaki arkadaşın kendini feda eder. Önce 1. olacak arkadaşına tıkla.",19)
	var row = put(box,GridContainer.new())
	row.columns = mini(5,squad.size())
	row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	friend_buttons.clear()
	for i in squad.size():
		var b = button(row,"",toggle_order.bind(i),TINT[squad[i]/5])
		b.icon = icon(squad[i])
		b.add_theme_constant_override("icon_max_width",38 if many else 110)
		b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.custom_minimum_size = Vector2(205,104 if many else 190)
		friend_buttons[i] = b
	stats = label(box,"",19)
	var controls = put(box,HBoxContainer.new())
	controls.alignment = BoxContainer.ALIGNMENT_CENTER
	button(controls,"Benim için sırala",auto_order,"Gold")
	button(controls,"Baştan sırala",clear_order,"Coral")
	go = button(controls,Q[stage][0]+" parkuruna başla",confirm_order)
	refresh_order()

func toggle_order(i: int):
	if order.has(i):
		order.erase(i)
	else:
		order.append(i)
	refresh_order()

func auto_order():
	for i in squad.size():
		if not order.has(i):
			order.append(i)
	refresh_order()

func clear_order():
	order = []
	refresh_order()

func refresh_order():
	for i in friend_buttons:
		var place: int = order.find(i)
		friend_buttons[i].text = FOOD[squad[i]]+("\n%d. sırada" % (place+1) if place>=0 else "\nSıra seç")
		friend_buttons[i].modulate = Color.WHITE if place>=0 else Color("9aa7b8")
	var done: bool = order.size() == squad.size()
	stats.text = "Sıra hazır! Değiştirmek için bir arkadaşına yeniden tıkla." if done else "Şimdi %d. sıradaki arkadaşını seç" % (order.size()+1)
	go.disabled = not done
	go.modulate.a = 1.0 if done else 0.45

func confirm_order():
	if order.size() != squad.size():
		return
	squad = order.map(func(i): return squad[i])
	friends = squad.duplicate()
	ordered = true
	begin_course()

func add_friend(food: int):
	if friends.size() < MAX_FRIENDS:
		friends.append(food)
	refresh_friends()

func remove_friend(place: int):
	friends.remove_at(place)
	refresh_friends()

func auto_friends():
	friends = pick_squad()
	refresh_friends()

func clear_friends():
	friends = []
	refresh_friends()

func refresh_friends():
	for c in tube.get_children():
		tube.remove_child(c)
		c.queue_free()
	for i in friends.size():
		var b = put(tube,TextureButton.new())
		b.texture_normal = icon(friends[i])
		b.ignore_texture_size = true
		b.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		b.custom_minimum_size = Vector2(52,48)
		b.tooltip_text = FOOD[friends[i]]+" takımdan çıksın"
		b.pressed.connect(remove_friend.bind(i))
	var full: bool = friends.size() >= MAX_FRIENDS
	for food in friend_buttons:
		var n: int = friends.count(food)
		friend_buttons[food].text = FOOD[food]+("  ×%d" % n if n>0 else "")
		friend_buttons[food].modulate = Color("7f8b9a") if full and n==0 else Color.WHITE
	if friends.is_empty():
		stats.text = "Henüz kimseyi seçmedin. Böyle başlarsan tek başına koşarsın."
	else:
		stats.text = "Takımında %d arkadaş var%s. Çıkarmak için aşağıdaki resmine tıkla." % [friends.size()," (en fazla %d)" % MAX_FRIENDS if full else ""]
	if stage >= FIRST_OTHER_SYSTEM and friends.size() > 1:
		go.text = "Koruma sırasını seç   →"
	else:
		go.text = Q[stage][0]+" parkuruna başla"

func pick_squad() -> Array:
	# Spread the few places over the whole deck, so every food group can join.
	var rest = deck.duplicate()
	rest.erase(chosen)
	rest.sort()
	var picked := []
	for i in mini(SQUAD_SIZE,rest.size()):
		picked.append(rest[i*rest.size()/SQUAD_SIZE])
	return picked

func begin_course():
	clear()
	ready_squad()
	course_start = {squad=squad.duplicate(),energy=energy,oxygen=oxygen,delivered=delivered,zapped=zapped,total_collected=total_collected}
	backdrop.hide()
	runner = put(self,RUN_SCENE.instantiate())
	if stage < FIRST_OTHER_SYSTEM:
		runner.start(stage,chosen,0,squad)
	else:
		runner.start(stage,RED_CELL,oxygen,squad)
	runner.encounter.connect(meet_guard)
	runner.reached_gate.connect(quiz)
	runner.crossed_gate.connect(finish_course)
	runner.collected.connect(collect)
	runner.pause_requested.connect(toggle_pause)
	runner.hurt.connect(lose_life)
	runner.fell.connect(after_fall)
	runner.friend_lost.connect(func(food): squad.erase(food))
	runner.zapped.connect(func(): zapped += 1)
	show_dashboard()

func lose_life():
	lives -= 1
	dashboard.refresh(runner,energy,lives)

func after_fall():
	if lives > 0:
		runner.respawn()
		return
	clear()
	var box = screen("Menu")
	label(box,"Canların bitti",40)
	label(box,"Alyuvar "+Q[stage][0]+" parkurunda kaldı.",22)
	label(box,"Mikroplara Boşluk tuşuyla ateş et veya yanlarından geç.",18)
	go = button(box,"Parkuru 5 canla yeniden dene",retry_course)
	button(box,"Turu bitir ve menüye dön",abandon,"Coral")

func retry_course():
	remove_course()
	for key in course_start:
		set(key,course_start[key])
	lives = LIVES
	begin_course()

func meet_guard():
	clear()
	var card = science.draw()
	runner.summon(card.host)
	challenge = put(self,preload("res://run/challenge.gd").new())
	layers.append(challenge)
	challenge.hide()
	runner.host_ready.connect(challenge.present,CONNECT_ONE_SHOT)
	challenge.setup(card,Q[stage][0])
	challenge.attempted.connect(guard_answer)
	challenge.continued.connect(resume_course)

func guard_answer(correct: bool):
	runner.guardian.react(correct)
	if correct:
		cleared_guards += 1
		reward_correct()
		runner.chirp(540,980,0.28)
	else:
		record_mistake()
		runner.chirp(310,166,0.17)

func resume_course():
	if runner.state != runner.State.BLOCKED or not challenge.solved or not runner.guardian.approved:
		return
	clear()
	challenge = null
	runner.clear_encounter()
	show_dashboard()

func show_dashboard():
	dashboard = put(self,preload("res://run/dashboard.gd").new())
	layers.append(dashboard)
	if stage < FIRST_OTHER_SYSTEM:
		dashboard.setup(stage,Q[stage][0],icon(chosen),FOOD[chosen])
	else:
		dashboard.setup(stage,Q[stage][0],cell_icon(),"Alyuvar")
	dashboard.pause_clicked.connect(toggle_pause)
	dashboard.refresh(runner,energy,lives)

func cell_icon() -> Texture2D:
	var disc := GradientTexture2D.new()
	disc.fill = GradientTexture2D.FILL_RADIAL
	disc.fill_from = Vector2(0.5,0.5)
	disc.fill_to = Vector2(1,0.5)
	disc.gradient = Gradient.new()
	disc.gradient.offsets = [0.0,0.4,0.72,0.93,0.98]
	disc.gradient.colors = [Color("a81a35"),Color("c42a3c"),Color("ff5563"),Color("e0263a"),Color("e0263a00")]
	return disc

func collect():
	oxygen = runner.oxygen
	total_collected += 1
	if stage == runner.course.TISSUE:
		# Cells use the delivered oxygen to make ATP.
		delivered += 1
		energy += 2
	elif stage != runner.course.LUNG:
		energy += 1

func toggle_pause():
	if runner.state not in [runner.State.RUNNING,runner.State.EXIT]:
		return
	if runner.paused:
		clear()
		runner.paused = false
		show_dashboard()
	else:
		runner.paused = true
		clear()
		var box = screen("Menu")
		label(box,"Mola  •  "+Q[stage][0],32)
		label(box,"Klavye:  WASD / Yön tuşları ile koş, "+("Boşluk ile zıpla" if stage<FIRST_OTHER_SYSTEM else "E ile zıpla, Boşluk ile ateş et"))
		label(box,"Fare:  İlk tıkla koş, sonra tıkla zıpla. İmleç yön verir, en alta indirince durur")
		if stage < FIRST_OTHER_SYSTEM:
			label(box,"Turuncu engelden atla. Mavi duvarı dolaş. Mor duvarın hareketini izle.",18)
			label(box,"Bir fen nöbetçisi yolunu keserse sorusunu yanıtla.",18)
		else:
			label(box,"Pıhtıdan atla. Kolesterol plağını dolaş. Mikroplara değme, ateş et.",18)
			label(box,"Kapakçık kalp atışıyla açılınca geç.",18)
		button(box,"Devam et   (Esc)",toggle_pause)
		button(box,"Turu bitir ve menüye dön",abandon,"Coral")

func remove_course():
	runner.hide()
	runner.set_physics_process(false)
	remove_child(runner)
	runner.queue_free()
	runner = null
	backdrop.show()

func abandon():
	remove_course()
	menu()

func finish_course():
	if runner.state != runner.State.FINISHED:
		return
	if stage == runner.course.LUNG:
		# Blood always leaves the lungs with some oxygen.
		oxygen = maxi(oxygen,MIN_OXYGEN)
	remove_course()
	stage += 1
	if stage in [FIRST_OTHER_SYSTEM,RUN_STAGES]:
		route()
	else:
		begin_course()

func system_id():
	return 0 if stage<FIRST_OTHER_SYSTEM else clampi(stage-RUN_STAGES+2,1,4)

func route():
	clear()
	var box = screen("Map")
	label(box,"Vücut haritası",36)
	silhouette(box)
	for i in 5:
		var line = ["Ağız → Yutak → Yemek borusu → Mide → İnce bağırsak → Kalın bağırsak","Sağ kalp → Akciğer kılcalları → Sol kalp ve aort → Vücut kılcalları","Alveoller ve mitokondri","Nefron","Bağışıklık ve sinir sistemi"][i]
		var l = label(box,SYSTEMS[i]+"    •    "+line)
		l.modulate = Color("64ffcc") if i == system_id() else (Color.WHITE if i < system_id() else Color("a4b9ca"))
	if stage < RUN_STAGES:
		label(box,"Besinin sindirildi. Şimdi bir alyuvarsın!   Akciğerde O₂ topla, vücut hücrelerine ulaştır.",20).modulate = Color("ffda74")
		label(box,"Pıhtıdan atla   •   Kolesterol plağını dolaş   •   Kapakçık açılınca geç   •   Boşluk: antikor at   •   Tıkla veya E: zıpla",18)
		label(box,"Takımın seni mikroplardan korur. Herkes feda olunca tek kalırsın ve 5 canın azalmaya başlar.",18).modulate = Color("ff9aa5")
		if stage == FIRST_OTHER_SYSTEM and (squad == null or squad.size() > 1):
			go = button(box,"Koruma sırasını seç   →",choose_order)
		else:
			go = button(box,Q[stage][0]+" parkuruna başla",begin_course)
	else:
		go = button(box,Q[stage][0]+" geçidine gir",quiz)

func silhouette(box):
	var v = put(box,Control.new())
	v.set_script(preload("res://route.gd"))
	v.custom_minimum_size = Vector2(70,110)
	v.stage = stage
	return v

func _process(dt):
	if runner != null and not runner.paused and runner.state in [runner.State.RUNNING,runner.State.EXIT]:
		dashboard.refresh(runner,energy,lives)
	if active:
		reserve = maxf(0,reserve-dt)
		stats.text = "ATP %d     Kalkan %d     Rezerv %d sn     Kombo ×%d" % [energy,shield,ceil(reserve),combo]

func quiz():
	if stage < RUN_STAGES and (runner == null or runner.state != runner.State.QUESTION):
		return
	clear()
	var hud = screen("HUD")
	hud.get_parent().get_parent().set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	var blur = ColorRect.new()
	var layer = layers.back()
	layer.add_child(blur)
	layer.move_child(blur,0)
	blur.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	blur.material = ShaderMaterial.new()
	blur.material.shader = preload("res://blur.gdshader")
	var top = put(hud,HBoxContainer.new())
	silhouette(top)
	var col = put(top,VBoxContainer.new())
	var q = Q[stage]
	label(col,"%02d / %d    •    %s    /    %s" % [stage+1,Q.size(),SYSTEMS[system_id()],q[0]],24)
	stats = label(col,"")
	var bar = put(col,ProgressBar.new())
	bar.max_value = Q.size()
	bar.value = stage
	bar.show_percentage = false
	bar.custom_minimum_size.x = 600
	var inv = put(layer,CenterContainer.new())
	inv.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	inv.anchor_top = 0.81
	inv.theme = preload("res://bio.tres")
	tube = put(put(inv,PanelContainer.new()),HBoxContainer.new())
	for i in deck:
		if stage < 5:
			picture(tube,icon(i),47)
		else:
			var g = i/5
			var mol = label(tube,["Glikoz","Amino\nasit","Yağ\nasidi"][g],15)
			mol.modulate = [Color("ffd166"),Color("ff958b"),Color("c6afff")][g]
			bounce(mol,1.05)
	var box = screen("Quiz")
	if system_id() == 1:
		var pulse = top.get_child(0)
		pulse.pivot_offset = Vector2(35,55)
		var beat = pulse.create_tween().set_loops()
		beat.tween_property(pulse,"scale",Vector2.ONE*1.10,0.16)
		beat.tween_property(pulse,"scale",Vector2.ONE,0.65)
	# The frame sits underneath the controls, with a dark inset behind the question.
	var frame = NinePatchRect.new()
	frame.texture = preload("res://ui.png")
	frame.region_rect = Rect2(56,58,1143,480)
	frame.patch_margin_left = 90
	frame.patch_margin_right = 90
	frame.patch_margin_top = 70
	frame.patch_margin_bottom = 70
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var card = box.get_parent()
	var overlay = put(card,Control.new())
	card.move_child(overlay,0)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(frame)
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.offset_left = -20
	frame.offset_top = -20
	frame.offset_right = 20
	frame.offset_bottom = 20
	frame.modulate.a = 0.48
	box.custom_minimum_size.x = 880
	if stage >= FIRST_OTHER_SYSTEM:
		label(box,["Vücuttan gelen kan   →   sağ kulakçık   →   sağ karıncık","Alveoldeki O₂ kana, kandaki CO₂ alveole geçer.","Sol kulakçık   →   sol karıncık   →   aort","Kılcallarda O₂ ve besin hücreye, CO₂ ve atıklar kana geçer.","Alveol → kan → hücre → mitokondri   •   CO₂ ters yönde yol alır.","Nefron   •   Süzülme → geri emilim ve salgılama → idrar","Savunma hücreleri kan ve lenf yoluyla dolaşır.","Kaslar çalıştıkça oksijen ve enerji ihtiyacı artar."][stage-FIRST_OTHER_SYSTEM],17)
	label(box,q[1],23)
	if stage == STOMACH:
		var ph = label(box,"pH 7")
		var slider = put(box,HSlider.new())
		slider.max_value = 14
		slider.value = 7
		slider.tick_count = 15
		slider.value_changed.connect(func(v): ph.text = "pH %d" % v)
		button(box,"pH değerini dene",func(): answer(str(int(slider.value))))
	else:
		if stage == 0:
			var drop = label(box,"▼   EKMEK   •   Enzimi buraya bırak   ▼")
			drop.set_script(preload("res://target.gd"))
			drop.mouse_filter = Control.MOUSE_FILTER_STOP
			drop.received.connect(answer)
		var row = put(box,HBoxContainer.new())
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		var options = q.slice(2,5)
		options.shuffle()
		for opt in options:
			button(row,opt,answer.bind(opt),"Gold",stage==0).custom_minimum_size.x = 225
	feedback = label(box,"Biyo-geçit kapalı",18)
	feedback.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var next_text = "Geçitten ilerle"
	if runner != null:
		next_text = "Kapıyı aç   →   " + (Q[stage+1][0] if stage+1 not in [FIRST_OTHER_SYSTEM,RUN_STAGES] else "Sistemler haritası")
	elif stage==Q.size()-1:
		next_text = "Karnemi gör"
	go = button(box,next_text,advance)
	go.hide()
	active = true
	_process(0)

func record_mistake():
	mistakes += 1
	combo = 0
	energy = maxi(0,energy-1)
	if shield > 0:
		shield -= 1
	elif reserve <= 0:
		energy = maxi(0,energy-1)

func reward_correct():
	combo += 1
	best = maxi(best,combo)

func answer(value):
	if not active:
		return
	var q = Q[stage]
	if value != q[2]:
		record_mistake()
		feedback.text = "Yanlış cevap. Bir daha düşün ve tekrar dene."
		feedback.modulate = Color("ffd166")
		return
	reward_correct()
	if stage == LUNGS:
		energy += 8
	_process(0)
	active = false
	solved = true
	feedback.text = "Doğru!  "+q[5]
	feedback.modulate = Color("68ffbd")
	go.show()
	go.scale.y = 0
	bounce(go,1.0)
	go.grab_focus()

func advance():
	if not solved:
		return
	solved = false
	if runner != null:
		clear()
		runner.unlock()
		show_dashboard()
		return
	var prev = system_id()
	stage += 1
	if stage == Q.size():
		report()
	elif system_id()!=prev:
		route()
	else:
		quiz()

func report():
	clear()
	var box = screen("Report")
	label(box,"Sistemler karnesi",36)
	label(box,FOOD[chosen]+"   •   %d parkur tamamlandı   •   %d küre toplandı" % [RUN_STAGES,total_collected])
	label(box,"Fen nöbetçileri   •   %d / 9 soru çözüldü   •   Hücrelere ulaşan O₂   %d" % [cleared_guards,delivered])
	label(box,"%d / %d geçit açıldı    •    %d tekrar    •    En iyi kombo ×%d" % [Q.size(),Q.size(),mistakes,best])
	label(box,"ATP %d   •   Kalan kalkan %d   •   Rezerv %d sn" % [energy,shield,ceil(reserve)])
	label(box,"Antikorla durdurulan mikrop   •   %d      (Antikorları akyuvarlar üretir.)" % zapped)
	for i in 3:
		label(box,"%s   × %d" % [GROUPS[i],count_groups[i]])
	label(box,"Denge rozeti kazandın!" if count_groups == [5,5,5] else "Yeni turda her gruptan beş kart deneyebilirsin.")
	label(box,"Gerçek öğünlerde çeşitlilik önemlidir. Kart oranları porsiyon önerisi değildir.",17)
	button(box,"Yeni takım kur",lab)
	button(box,"Ana menü",menu,"Gold")
