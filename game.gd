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
 ["Bowman kapsülü","Kanın süzüldüğü kılcal damar yumağına ne denir?","Glomerulus","Alveol","Villus","Su ve küçük moleküller kapsüle süzülür. Kan hücreleri ve büyük proteinler normalde kanda kalır."],
 ["Nefron kanalcığı","Sağlıklı bir nefronda süzüldükten sonra normalde tümü geri emilen madde nedir?","Glikoz","Üre","Kreatinin","Glikoz kana döner. Üre gibi atıkların önemli bir bölümü idrarla uzaklaşır."],
 ["Üreter","İdrarı mesaneye iten kas dalgalarına ne denir?","Peristaltizm","Süzülme","Geri emilim","Üreterin duvarındaki kaslar yemek borusundaki gibi dalga dalga kasılır ve idrarı böbrekten mesaneye iter."],
 ["Mesane ve üretra","Az su içersen idrarın genellikle nasıl olur?","Az ve koyu","Bol ve açık","Hiç değişmez","Böbrekler suyu korumak için daha çoğunu geri emer. İdrar mesanede birikir, üretradan dışarı atılır."],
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
const DROP = 16
# The kidney courses follow the respiration question.
const KIDNEY = 11
const KIDNEY_END = 15
const NERVE = 16
const COURSE_COUNT = 16
const WHITE_CELL = 17
const SIGNAL = 18
const MIN_OXYGEN = 3
const LIVES := 5
var lives := LIVES
var course_start := {}
var oxygen := 0
var delivered := 0
var removed := 0
var caught := 0
var zapped := 0
# Foods still following the runner. Null until the first course of a tour starts.
var squad = null
var custom_team := false
const TEAM_SIZE := 5
# Five team cards carry the energy of the fifteen foods in a quick start.
const CARD_VALUE := 3
var friend_buttons := {}
# Squad positions in the order they will protect the runner. The first one goes first.
var order := []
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
	label(box,"16 parkur  •  9 sürpriz soru  •  17 biyo-geçit")
	button(box,"Hızlı başla   •   Koşucunu seç",quick_start)
	button(box,"Kendi takımımı kur",lab,"Gold")

func quick_start():
	custom_team = false
	deck = range(15)
	count_groups = [5,5,5]
	start()

func lab():
	custom_team = true
	clear()
	deck.clear()
	count_groups = [0,0,0]
	stage = 0
	combo = 0
	best = 0
	mistakes = 0
	var box = screen("Lab")
	label(box,"Besin Seçim Laboratuvarı",32)
	label(box,"Arkandan gelecek 5 arkadaşını seç. Aynı besini birden çok kez ekleyebilirsin.")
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
	if deck.size() < TEAM_SIZE:
		deck.append(i)
		refresh()

func undo():
	deck.pop_back()
	refresh()

func balanced():
	deck = [0,2,7,9,12]
	refresh()

func refresh():
	for c in tube.get_children():
		tube.remove_child(c)
		c.queue_free()
	count_groups = [0,0,0]
	for i in deck:
		count_groups[i/5] += 1
		picture(tube,icon(i),40).tooltip_text = FOOD[i]
	stats.text = "%d / %d     Karbonhidrat %d  •  ATP +%d      Protein %d  •  Kalkan +%d      Yağ %d  •  Rezerv %d sn" % [deck.size(),TEAM_SIZE,count_groups[0],count_groups[0]*4*CARD_VALUE,count_groups[1],count_groups[1]*CARD_VALUE,count_groups[2],count_groups[2]*5*CARD_VALUE]
	go.disabled = deck.size()!=TEAM_SIZE
	go.modulate.a = 0.45 if go.disabled else 1.0

func start():
	if deck.size() != (TEAM_SIZE if custom_team else 15):
		return
	clear()
	var value := CARD_VALUE if custom_team else 1
	energy = count_groups[0]*4*value
	shield = count_groups[1]*value
	reserve = count_groups[2]*5.0*value
	stage = 0
	combo = 0
	best = 0
	mistakes = 0
	total_collected = 0
	cleared_guards = 0
	oxygen = 0
	delivered = 0
	removed = 0
	caught = 0
	zapped = 0
	squad = null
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
	for i in 15:
		var b = button(roster,"",pick_runner.bind(i),TINT[i/5])
		b.icon = icon(i)
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.add_theme_constant_override("icon_max_width",69)
		b.custom_minimum_size = Vector2(100,88)
		b.tooltip_text = FOOD[i]
		roster_buttons[i] = b
	# Start with a food that is not already one of the friends.
	pick_runner(range(15).filter(func(i): return not custom_team or not deck.has(i)).front())
	label(box,"Klavye: WASD ve Boşluk    •    Fare: İlk tıkla koş, sonra tıkla zıpla"+("    •    5 arkadaşın arkandan gelir" if custom_team else ""),19)
	go = button(box,"Ağız parkuruna başla",begin_course)
	var row_bottom = put(box,HBoxContainer.new())
	row_bottom.alignment = BoxContainer.ALIGNMENT_CENTER
	button(row_bottom,"Takımı değiştir",lab,"Gold")
	button(row_bottom,"Ana menü",menu,"Purple")

func pick_runner(food: int):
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

func is_course(index: int) -> bool:
	# Respiration is the only stop without a course.
	return index != LUNGS and index < Q.size()

func course_index() -> int:
	return stage if stage < RUN_STAGES else stage-KIDNEY+RUN_STAGES

func danger_text() -> String:
	if custom_team:
		return "Boşluk: düşmana ateş   •   Düşman değerse önce takım arkadaşların, onlar bitince 5 canın gider."
	return "Boşluk: düşmana ateş   •   5 canın var! Düşmana değersen bir can kaybedersin."

func runner_kind() -> int:
	if stage < FIRST_OTHER_SYSTEM:
		return chosen
	if stage < KIDNEY:
		return RED_CELL
	if stage < KIDNEY_END:
		return DROP
	return SIGNAL if stage == NERVE else WHITE_CELL

func runner_name() -> String:
	return FOOD[chosen] if stage < FIRST_OTHER_SYSTEM else ["Alyuvar","Su damlası","Akyuvar","Sinyal"][runner_kind()-RED_CELL]

func choose_order():
	ready_squad()
	clear()
	order = []
	var box = screen("Map")
	label(box,"Seni kim, hangi sırayla korusun?",34)
	label(box,"Mikrop sana çarpacakken bu sıradaki arkadaşın kendini feda eder. Önce 1. olacak arkadaşına tıkla.",19)
	var row = put(box,HBoxContainer.new())
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	friend_buttons.clear()
	for i in squad.size():
		var b = button(row,"",toggle_order.bind(i),TINT[squad[i]/5])
		b.icon = icon(squad[i])
		b.add_theme_constant_override("icon_max_width",110)
		b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.custom_minimum_size = Vector2(205,190)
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
	begin_course()

func ready_squad():
	if squad == null:
		# Only a team built in the lab follows. Quick start runs alone.
		squad = deck.duplicate() if custom_team else []

func begin_course():
	clear()
	ready_squad()
	course_start = {squad=squad.duplicate(),energy=energy,oxygen=oxygen,delivered=delivered,removed=removed,caught=caught,zapped=zapped,total_collected=total_collected}
	backdrop.hide()
	runner = put(self,RUN_SCENE.instantiate())
	runner.start(course_index(),runner_kind(),oxygen,squad)
	runner.encounter.connect(meet_guard)
	runner.reached_gate.connect(quiz)
	runner.crossed_gate.connect(finish_course)
	runner.collected.connect(collect)
	runner.polluted.connect(func(): energy = maxi(0,energy-1))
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
	label(box,runner_name()+" "+Q[stage][0]+" parkurunda kaldı.",22)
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
	dashboard.with_team = custom_team
	layers.append(dashboard)
	if stage < FIRST_OTHER_SYSTEM:
		dashboard.setup(stage,Q[stage][0],icon(chosen),FOOD[chosen])
	elif stage < KIDNEY:
		dashboard.setup(stage,Q[stage][0],cell_icon(),runner_name())
	else:
		var tint := Color({DROP:"35b4f7",WHITE_CELL:"cdb8f5",SIGNAL:"ffd21f"}[runner_kind()])
		dashboard.setup(course_index(),Q[stage][0],cell_icon([tint.lightened(0.5),tint.lightened(0.25),tint,tint.darkened(0.2),Color(tint,0)]),runner_name())
	dashboard.pause_clicked.connect(toggle_pause)
	dashboard.refresh(runner,energy,lives)

func cell_icon(colors := [Color("a81a35"),Color("c42a3c"),Color("ff5563"),Color("e0263a"),Color("e0263a00")]) -> Texture2D:
	var disc := GradientTexture2D.new()
	disc.fill = GradientTexture2D.FILL_RADIAL
	disc.fill_from = Vector2(0.5,0.5)
	disc.fill_to = Vector2(1,0.5)
	disc.gradient = Gradient.new()
	disc.gradient.offsets = [0.0,0.4,0.72,0.93,0.98]
	disc.gradient.colors = PackedColorArray(colors)
	return disc

func collect():
	oxygen = runner.oxygen
	total_collected += 1
	if runner.course.stage == runner.course.IMMUNE:
		caught += 1
	elif runner.course.stage in [runner.course.URETER,runner.course.BLADDER]:
		# Urea carried through the ureter and bladder leaves the body.
		removed += 1
	elif runner.course.stage == runner.course.TISSUE:
		# Cells use the delivered oxygen to make ATP.
		delivered += 1
		energy += 2
	elif runner.course.stage != runner.course.LUNG:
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
		elif stage == NERVE:
			label(box,"Miyelin kılıftan atla. Hasarlı lifi dolaş. Toksine değme, ateş et.",18)
			label(box,"Na+ iyonlarını topla. Sinaps açılınca geç.",18)
		elif stage >= KIDNEY_END:
			label(box,"Hücre atığından atla. Şişmiş dokuyu dolaş. Büyük mikroba ve virüse ateş et.",18)
			label(box,"Küçük mikropları yakala. Lenf kapakçığı açılınca geç.",18)
		elif stage >= KIDNEY:
			label(box,"Böbrek taşından atla. Tuz kristallerini dolaş. Mikroba değme, ateş et.",18)
			label(box,"Kanalcıkta yararlı maddeleri topla, üreye dokunma. Sonraki parkurlarda üreyi dışarı taşı.",18)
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
	if runner.course.stage == runner.course.LUNG:
		# Blood always leaves the lungs with some oxygen.
		oxygen = maxi(oxygen,MIN_OXYGEN)
	remove_course()
	stage += 1
	if stage == Q.size():
		report()
	elif stage in [FIRST_OTHER_SYSTEM,RUN_STAGES,KIDNEY_END]:
		route()
	else:
		begin_course()

func system_id():
	if stage < FIRST_OTHER_SYSTEM:
		return 0
	if stage < RUN_STAGES:
		return 1
	if stage < KIDNEY:
		return 2
	return 3 if stage < KIDNEY_END else 4

func route():
	clear()
	var box = screen("Map")
	label(box,"Vücut haritası",36)
	silhouette(box)
	for i in 5:
		var line = ["Ağız → Yutak → Yemek borusu → Mide → İnce bağırsak → Kalın bağırsak","Sağ kalp → Akciğer kılcalları → Sol kalp ve aort → Vücut kılcalları","Alveoller ve mitokondri","Bowman kapsülü → Nefron kanalcığı → Üreter → Mesane ve üretra","Bağışıklık → Sinir sistemi"][i]
		var l = label(box,SYSTEMS[i]+"    •    "+line)
		l.modulate = Color("64ffcc") if i == system_id() else (Color.WHITE if i < system_id() else Color("a4b9ca"))
	if stage < RUN_STAGES:
		label(box,"Besinin sindirildi. Şimdi bir alyuvarsın!   Akciğerde O₂ topla, vücut hücrelerine ulaştır.",20).modulate = Color("ffda74")
		label(box,"Pıhtıdan atla   •   Kolesterol plağını dolaş   •   Kapakçık açılınca geç   •   Boşluk: antikor at   •   Tıkla veya E: zıpla",18)
		label(box,danger_text(),18).modulate = Color("ff9aa5")
		if custom_team and stage == FIRST_OTHER_SYSTEM:
			go = button(box,"Koruma sırasını seç   →",choose_order)
		else:
			go = button(box,Q[stage][0]+" parkuruna başla",begin_course)
	elif stage >= KIDNEY_END:
		label(box,"Son bölüm!   Önce akyuvar olup mikropları yakala, sonra sinyal olup beyne ulaş.",20).modulate = Color("ffda74")
		label(box,"Atıktan ve miyelinden atla   •   Dar geçidi dolaş   •   Kapakçık ve sinaps açılınca geç",18)
		label(box,danger_text(),18).modulate = Color("ff9aa5")
		lives = LIVES
		go = button(box,Q[stage][0]+" parkuruna başla",begin_course)
	elif is_course(stage):
		label(box,"Şimdi bir su damlasısın!   Kandan süzül, yararlı maddeleri geri kazandır, atıkları dışarı taşı.",20).modulate = Color("ffda74")
		label(box,"Böbrek taşından atla   •   Tuz kristallerini dolaş   •   Kaslar gevşeyince geç",18)
		label(box,danger_text(),18).modulate = Color("ff9aa5")
		lives = LIVES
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
	if is_course(stage) and (runner == null or runner.state != runner.State.QUESTION):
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
		label(box,["Vücuttan gelen kan   →   sağ kulakçık   →   sağ karıncık","Alveoldeki O₂ kana, kandaki CO₂ alveole geçer.","Sol kulakçık   →   sol karıncık   →   aort","Kılcallarda O₂ ve besin hücreye, CO₂ ve atıklar kana geçer.","Alveol → kan → hücre → mitokondri   •   CO₂ ters yönde yol alır.","Glomerulus kılcalları   →   Bowman kapsülü   •   Süzülme","Geri emilim   •   Yararlı maddeler kanalcıktan kana döner.","Böbrek   →   üreter   →   mesane","Mesane   →   üretra   →   vücut dışı","Savunma hücreleri kan ve lenf yoluyla dolaşır.","Kaslar çalıştıkça oksijen ve enerji ihtiyacı artar."][stage-FIRST_OTHER_SYSTEM],17)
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
		if stage == NERVE:
			next_text = "Son kapıyı aç   →   Karnem"
		else:
			next_text = "Kapıyı aç   →   " + (Q[stage+1][0] if stage+1 not in [FIRST_OTHER_SYSTEM,RUN_STAGES,KIDNEY_END] else "Sistemler haritası")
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
	label(box,FOOD[chosen]+"   •   %d parkur tamamlandı   •   %d küre toplandı" % [COURSE_COUNT,total_collected])
	label(box,"Fen nöbetçileri   •   %d / 9 soru çözüldü   •   Hücrelere ulaşan O₂   %d   •   Atılan üre   %d   •   Yakalanan mikrop   %d" % [cleared_guards,delivered,removed,caught])
	label(box,"%d / %d geçit açıldı    •    %d tekrar    •    En iyi kombo ×%d" % [Q.size(),Q.size(),mistakes,best])
	label(box,"ATP %d   •   Kalan kalkan %d   •   Rezerv %d sn" % [energy,shield,ceil(reserve)])
	label(box,"Antikorla durdurulan mikrop   •   %d      (Antikorları akyuvarlar üretir.)" % zapped)
	for i in 3:
		label(box,"%s   × %d" % [GROUPS[i],count_groups[i]])
	label(box,"Denge rozeti kazandın!" if not count_groups.has(0) else "Yeni turda her gruptan en az bir besin deneyebilirsin.")
	label(box,"Gerçek öğünlerde çeşitlilik önemlidir. Kart oranları porsiyon önerisi değildir.",17)
	button(box,"Yeni takım kur",lab)
	button(box,"Ana menü",menu,"Gold")
