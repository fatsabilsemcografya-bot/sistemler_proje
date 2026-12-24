extends Node2D

const FOOD = ["Elma","Tam buğday ekmeği","Muz","Yulaf","Makarna","Yumurta","Yoğurt","Mercimek","Balık","Badem","Zeytinyağı","Avokado","Ceviz","Tereyağı","Chia tohumu"]
# Atlas sırası: 0-14 FOOD (foods.png), 15-29 HERO (heroes.png)
const HERO = ["Tükürük enzimi","Mide enzimi","Pankreas enzimi","Su damlası","Alyuvar","Oksi","Karbo","Mitokondri","Glikoz","Üre","Akyuvar","Mikrop","Sinir sinyali","Nöron","Toz Canavarı"]
# Her geçitte [yardım isteyen, geçit açılınca katılan dost]
const CAST = [[1,15],[2,28],[5,16],[10,17],[14,18],[23,19],[21,20],[24,23],[26,25],[19,22]]
const GROUPS = ["Karbonhidrat","Protein","Yağ"]
const TINT = ["Gold","Coral","Purple"]
const SYSTEMS = ["Sindirim","Dolaşım","Solunum","Boşaltım","Kan ve dayanışma"]
# Durak, görev, doğru yanıt, diğer seçenekler, açıklama
# 7. sınıf Fen Bilimleri, 3. ünite: Vücudumuzdaki Sistemler (FB.7.3.1 - FB.7.3.9)
const Q = [
 ["Ağız","Ekmeğin kimyasal sindirimini ağızda başlatan enzimi sürükle veya seç.","Tükürük enzimi","Mide enzimi","Pankreas enzimi","Dişler ekmeği küçültür, bu fiziksel sindirimdir. Tükürükteki enzim kimyasal sindirimi başlatır."],
 ["Yemek borusu","Yemek borusu lokmayı mideye nasıl iletir?","Kasılıp gevşeyerek","Enzim salgılayarak","Besini emerek","Yemek borusunun kasları sırayla kasılıp gevşer ve lokmayı mideye doğru iter."],
 ["Mide","Besinin yolculuğunda ağız 1. duraksa mide kaçıncı duraktır?","4","","","Sıra ağız, yutak, yemek borusu ve midedir. Mide besini hem çalkalar hem de mide öz suyuyla sindirir."],
 ["İnce bağırsak","Yağların fiziksel sindirimini sağlayan safrayı hangi organ üretir?","Karaciğer","Pankreas","Mide","Safra yağları küçük damlalara ayırır. Pankreas enzimleri ince bağırsakta kimyasal sindirimi sürdürür."],
 ["Kalın bağırsak","Kalın bağırsakta besin artıklarından hangisi geri emilir?","Su ve mineraller","Oksijen","Safra","Kalın bağırsak kalan suyun ve minerallerin bir kısmını emer. Artıklar anüsten atılır."],
 ["Kalp","Kanı kalpten vücuda taşıyan damar hangisidir?","Atardamar","Toplardamar","Kılcal damar","Kalp kanı pompalar. Kılcal damarlarda madde alışverişi olur, toplardamarlar kanı kalbe getirir."],
 ["Akciğer","Nefes aldığımızda akciğerlerden kana hangi gaz geçer?","Oksijen","Karbondioksit","Azot","Akciğerlerde oksijen kana geçer, karbondioksit ise kandan akciğere geçip dışarı verilir."],
 ["Böbrek","Böbreklerde oluşan idrarı idrar kesesine hangi yapı taşır?","Üreter (idrar borusu)","Üretra (idrar kanalı)","Yemek borusu","İdrar üreterle mesaneye (idrar kesesi) taşınır, üretradan dışarı atılır."],
 ["Kan hücreleri","Mikroplara karşı vücudu savunan kan hücresi hangisidir?","Akyuvar","Alyuvar","Kan pulcuğu","Akyuvarlar vücudu savunur, alyuvarlar oksijen taşır, kan pulcukları kanın pıhtılaşmasını sağlar."],
 ["Kan bağışı","Gönüllü kan bağışı için hangi kuruma başvurulur?","Türk Kızılay","Yeşilay","AFAD","Türk Kızılay kan bağışlarını toplar. Yeşilay ise bağımlılıkla mücadele eder."]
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
var friend: Control
var loot = {"sindirim":0,"dolasim":0,"solunum":0} # Koşularda toplananlar
var runner = 1 # Sindirim koşusunda oynanan besin (FOOD sırası)
const RUN_AT = {0:"sindirim",5:"dolasim",6:"solunum"} # Bu geçitlerden önce koşu oynanır
var layers = []

func _ready():
	ThemeDB.fallback_font.fallbacks = [preload("res://symbols.ttf")] # Tarayıcıda ok işaretleri için (DejaVu Sans alt kümesi)
	for i in 3:
		var p = Parallax2D.new()
		add_child(p)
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
				s.texture = icon((i*7+j*4)%30)
				s.position = Vector2(70+275*j+50*i,randf_range(0,720))
				s.scale = Vector2.ONE * i * 0.13
				s.modulate.a = 0.52
				p.add_child(s)
	menu()

func icon(i):
	var a = AtlasTexture.new()
	a.atlas = preload("res://foods.png") if i < 15 else preload("res://heroes.png")
	a.region = Rect2(i%5*384,i%15/5*384,384,384)
	return a

func clear():
	active = false
	for layer in layers:
		layer.hide()
		layer.queue_free()
	layers.clear()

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

# Kartın yanında duran, hafifçe zıplayan büyük karakter
func actor(layer,i,left):
	var box = put(layer,VBoxContainer.new())
	box.theme = preload("res://bio.tres")
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.position = Vector2(4 if left else 1106,250)
	var pic = picture(box,icon(i),170)
	label(box,FOOD[i] if i < 15 else HERO[i-15],18)
	pic.pivot_offset = Vector2(85,170)
	var hop = pic.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	hop.tween_property(pic,"scale",Vector2(1.05,0.94),0.35)
	hop.tween_property(pic,"scale",Vector2(0.97,1.05),0.35)
	return box

func menu():
	clear()
	var box = screen("Menu")
	label(box,"İnsan Vücudu Macerası",42)
	picture(box,preload("res://team.png"),360).custom_minimum_size.x = 780
	label(box,"15 besin  •  5 sistem görevi  •  10 biyo-geçit  •  30 karakter")
	button(box,"Maceraya başla",lab)
	var row = put(box,HBoxContainer.new())
	for at in RUN_AT:
		var b = button(row,preload("res://runs.gd").ALL[RUN_AT[at]].title,try_run.bind(at),"Gold")
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL

# Menüden doğrudan koşu: dengeli takımla o koşunun geçidinden başlar
func try_run(at=6):
	lab()
	balanced()
	start()
	runner = randi_range(0,14)
	stage = at
	run(RUN_AT[at])

func lab():
	clear()
	deck.clear()
	count_groups = [0,0,0]
	stage = 0
	combo = 0
	best = 0
	mistakes = 0
	loot = {"sindirim":0,"dolasim":0,"solunum":0}
	var box = screen("Lab")
	label(box,"Besin Seçim Laboratuvarı",32)
	label(box,"Her gruptan en az bir seçim yap. Tekrar serbest. Öneri 5 + 5 + 5.")
	var grid = put(box,GridContainer.new())
	grid.columns = 5
	for i in 15:
		var b = button(grid,FOOD[i],choose.bind(i),TINT[i/5])
		b.icon = icon(i)
		b.add_theme_constant_override("icon_max_width",80)
		b.custom_minimum_size.x = 205
	stats = label(box,"")
	tube = put(put(box,PanelContainer.new()),HBoxContainer.new())
	tube.custom_minimum_size.y = 52
	var row = put(box,HBoxContainer.new())
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	button(row,"Geri al",undo)
	button(row,"Dengeli doldur",balanced,"Gold")
	button(row,"Temizle",lab,"Coral")
	go = button(row,"Haritaya geç",start)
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
		picture(tube,icon(i),52).tooltip_text = FOOD[i]
	stats.text = "%d / 15     Karbonhidrat %d  •  Enerji +%d      Protein %d  •  Kalkan +%d      Yağ %d  •  Rezerv %d sn" % [deck.size(),count_groups[0],count_groups[0]*4,count_groups[1],count_groups[1],count_groups[2],count_groups[2]*5]
	go.disabled = deck.size()!=15 or count_groups.has(0)
	go.modulate.a = 0.45 if go.disabled else 1.0

func start():
	energy = count_groups[0]*4
	shield = count_groups[1]
	reserve = count_groups[2]*5.0
	runner = deck[0]
	route()

func system_id():
	return clampi(stage-4,0,4)

func route():
	clear()
	var box = screen("Map")
	label(box,"Vücut haritası",36)
	var top = put(box,HBoxContainer.new())
	top.alignment = BoxContainer.ALIGNMENT_CENTER
	silhouette(top)
	picture(top,icon(CAST[stage][0]),110)
	for i in 5:
		var line = ["Ağız → Yutak → Yemek borusu → Mide → İnce bağırsak → Kalın bağırsak","Kalp ve damarlar","Burun → Yutak → Gırtlak → Soluk borusu → Akciğerler","Böbrekler ve idrar yolları","Kan hücreleri ve kan bağışı"][i]
		var l = label(box,SYSTEMS[i]+"    •    "+line)
		l.modulate = Color("64ffcc") if i == system_id() else (Color.WHITE if i < system_id() else Color("a4b9ca"))
	if stage == 0:
		pick_runner(box)
	if RUN_AT.has(stage):
		var kind = RUN_AT[stage]
		button(box,preload("res://runs.gd").ALL[kind].title+"  •  Başla",run.bind(kind))
	else:
		button(box,Q[stage][0]+" geçidine gir",quiz)

# Takımdaki besinlerden koşucu seçimi
func pick_runner(box):
	label(box,"Koşucunu seç",22)
	var row = put(box,HBoxContainer.new())
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	var team = []
	for i in deck:
		if not i in team:
			team.append(i)
	for i in team:
		var b = button(row,"",func():
			runner = i
			for c in row.get_child_count():
				row.get_child(c).theme_type_variation = "Gold" if team[c] == i else "Button","Gold" if i == runner else "Button")
		b.icon = icon(i)
		b.tooltip_text = FOOD[i]
		b.add_theme_constant_override("icon_max_width",50)

# Koşu karesi: 0-14 besinler, 15 Alyuvar, 16 Oksi. Arkadan görünüş back.webp dosyasındadır
func hero_frame(who,i,front):
	var a = AtlasTexture.new()
	a.atlas = preload("res://front.webp") if front else preload("res://back.webp")
	a.region = Rect2(i*224,who*224,224,224)
	return a

# Geçitten önceki koşu; bitince quiz() çağrılır
func run(kind="solunum"):
	clear()
	var r = preload("res://run.gd").new()
	r.game = self
	r.kind = kind
	layers.append(r)
	add_child(r)
	return r

func silhouette(box):
	var v = put(box,Control.new())
	v.set_script(preload("res://route.gd"))
	v.custom_minimum_size = Vector2(70,110)
	v.stage = stage
	return v

func _process(dt):
	if active:
		reserve = maxf(0,reserve-dt)
		stats.text = "Enerji %d     Kalkan %d     Rezerv %d sn     Kombo ×%d" % [energy,shield,ceil(reserve),combo]

func quiz():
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
	label(col,"%02d / 10    •    %s    /    %s" % [stage+1,SYSTEMS[system_id()],q[0]],24)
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
		if stage < 4:
			picture(tube,icon(i),56)
		else:
			var g = i/5
			var mol = label(tube,["Glikoz","Amino
asit","Yağ
asidi"][g],15)
			mol.modulate = [Color("ffd166"),Color("ff958b"),Color("c6afff")][g]
			bounce(mol,1.05)
	var box = screen("Quiz")
	if stage == 5:
		var pulse = top.get_child(0)
		pulse.pivot_offset = Vector2(35,55)
		var beat = pulse.create_tween().set_loops()
		beat.tween_property(pulse,"scale",Vector2.ONE*1.10,0.16)
		beat.tween_property(pulse,"scale",Vector2.ONE,0.65)
	actor(layers.back(),CAST[stage][0],true)
	friend = actor(layers.back(),CAST[stage][1],false)
	friend.hide()
	var overlay = put(box.get_parent(),Control.new())
	overlay.get_parent().move_child(overlay,0) # Çerçeve sorunun arkasında kalsın
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var frame = NinePatchRect.new()
	frame.texture = preload("res://ui.png")
	frame.region_rect = Rect2(49,54,1155,490)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(frame)
	frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	frame.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.offset_left = -20
	frame.offset_top = -20
	frame.offset_right = 20
	frame.offset_bottom = 20
	frame.show_behind_parent = true
	box.custom_minimum_size.x = 880
	if stage >= 5:
		label(box,["Sindirilen besinler kana karışır ve damarlarla hücrelere taşınır.","Burun → yutak → gırtlak → soluk borusu → akciğerler","Böbrekler kandaki atık maddeleri süzerek idrarı oluşturur.","Kanda farklı görevleri olan kan hücreleri bulunur.","Bağışlanan kan, ihtiyacı olan hastalara umut olur."][stage-5],17)
	label(box,q[1],23)
	if stage == 2:
		var ph = label(box,"1. durak")
		var slider = put(box,HSlider.new())
		slider.min_value = 1
		slider.max_value = 7
		slider.value = 1
		slider.tick_count = 7
		slider.value_changed.connect(func(v): ph.text = "%d. durak" % v)
		button(box,"Bu durağı dene",func(): answer(str(int(slider.value))))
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
			var b = button(row,opt,answer.bind(opt),"Gold",stage==0)
			b.custom_minimum_size.x = 225
			if HERO.find(opt) in [0,1,2]: # Enzimler; diğer şıklarda resim yanıtı belli ederdi
				b.icon = icon(15+HERO.find(opt))
				b.add_theme_constant_override("icon_max_width",64)
	feedback = label(box,"Biyo-geçit kapalı",18)
	feedback.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	go = button(box,"Geçitten ilerle",advance)
	go.hide()
	active = true
	_process(0)

func answer(value):
	if not active:
		return
	var q = Q[stage]
	if value != q[2]:
		mistakes += 1
		combo = 0
		energy = maxi(0,energy-1)
		if shield > 0:
			shield -= 1
		elif reserve <= 0:
			energy = maxi(0,energy-1)
		feedback.text = "İpucu mikroskobu  •  "+q[5]+" Tekrar dene."
		feedback.modulate = Color("ffd166")
		return
	combo += 1
	best = maxi(best,combo)
	if stage == 6:
		energy += 8
	_process(0)
	active = false
	feedback.text = "Geçit açıldı!  "+q[5]
	feedback.modulate = Color("68ffbd")
	friend.show()
	go.show()
	go.scale.y = 0
	bounce(go,1.0)
	go.grab_focus()

func advance():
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
	label(box,"10 / 10 geçit açıldı    •    %d tekrar    •    En iyi kombo ×%d" % [mistakes,best])
	label(box,"Enerji %d   •   Kalan kalkan %d   •   Rezerv %d sn   •   Besin parçacığı %d   •   Taşınan gaz %d   •   O₂ baloncuğu %d" % [energy,shield,ceil(reserve),loot.sindirim,loot.dolasim,loot.solunum])
	for i in 3:
		label(box,"%s   × %d" % [GROUPS[i],count_groups[i]])
	label(box,"Yeni dostların")
	var row = put(box,HBoxContainer.new())
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	for c in CAST:
		picture(row,icon(c[1]),76).tooltip_text = HERO[c[1]-15]
	label(box,"Denge rozeti kazandın!" if count_groups == [5,5,5] else "Yeni turda her gruptan beş kart deneyebilirsin.")
	label(box,"Gerçek öğünlerde çeşitlilik önemlidir. Kart oranları porsiyon önerisi değildir.",17)
	button(box,"Yeni takım kur",lab)
	button(box,"Ana menü",menu,"Gold")
