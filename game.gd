extends Node2D

const FOOD = ["Elma","Tam buğday ekmeği","Muz","Yulaf","Makarna","Yumurta","Yoğurt","Mercimek","Balık","Badem","Zeytinyağı","Avokado","Ceviz","Tereyağı","Chia tohumu"]
const GROUPS = ["Karbonhidrat","Protein","Yağ"]
const TINT = ["Gold","Coral","Purple"]
const SYSTEMS = ["Sindirim","Dolaşım","Solunum","Boşaltım","Koordinasyon"]
# Durak, görev, doğru yanıt, diğer seçenekler, açıklama
const Q = [
 ["Ağız","Nişastalı ekmeğe uygun enzimi sürükle veya seç.","Amilaz","Lipaz","Pepsin","Dişler besini küçültür. Tükürük amilazı nişastayı parçalamaya başlar."],
 ["Yemek borusu","Lokmayı mideye taşıyan kas dalgalarına ne denir?","Peristaltizm","Difüzyon","Süzülme","Ardışık kasılmalar lokmayı yer çekimine karşı bile ilerletebilir."],
 ["Mide","Pepsinin iyi çalıştığı asidik ortamı ayarla.","2","","","Pepsin pH 2 civarında proteinleri daha küçük peptitlere ayırır."],
 ["İnce bağırsak","Safranın küçük damlalara ayırdığı yağı hangi enzim sindirir?","Lipaz","Amilaz","Pepsin","Safra enzim değildir. Lipaz yağları parçalar, villuslar emilim alanını artırır."],
 ["Kalın bağırsak","Kalan su ve minerallerin emildiği son bağırsak durağını işaretle.","Kalın bağırsak","Mide","Yemek borusu","Suyun çoğu ince bağırsakta emilir. Kalın bağırsak kalan suyun bir kısmını alır."],
 ["Kalp","Kalpten dokulara giden kan hangi damarla yola çıkar?","Atardamar","Toplardamar","Lenf damarı","Kalp kanı pompalar. Kılcallarda madde alışverişi olur, toplardamarlar kanı geri getirir."],
 ["Akciğer","Alveollerden kana geçen hangi gaz oksijenli solunumda kullanılır?","Oksijen","Karbondioksit","Azot","Hücreler oksijenle besinlerden ATP üretir. CO₂ kanla akciğerlere döner."],
 ["Böbrek","Damlayı koştur! Yararlı maddeleri kana döndür, atıklardan kaç.","koşu","","","Glikozun normalde tümü, suyun çoğu kana döner. Üre gibi atıkların önemli bir bölümü idrarla böbrek → üreter → mesane → üretra yolunu izler."],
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

func _ready():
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
	label(box,"15 besin  •  5 sistem görevi  •  10 biyo-geçit")
	button(box,"Maceraya başla",lab)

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
		picture(tube,icon(i),40).tooltip_text = FOOD[i]
	stats.text = "%d / 15     Karbonhidrat %d  •  ATP +%d      Protein %d  •  Kalkan +%d      Yağ %d  •  Rezerv %d sn" % [deck.size(),count_groups[0],count_groups[0]*4,count_groups[1],count_groups[1],count_groups[2],count_groups[2]*5]
	go.disabled = deck.size()!=15 or count_groups.has(0)
	go.modulate.a = 0.45 if go.disabled else 1.0

func start():
	energy = count_groups[0]*4
	shield = count_groups[1]
	reserve = count_groups[2]*5.0
	route()

func system_id():
	return clampi(stage-4,0,4)

func route():
	clear()
	var box = screen("Map")
	label(box,"Vücut haritası",36)
	silhouette(box)
	for i in 5:
		var line = ["Ağız → Yemek borusu → Mide → İnce bağırsak → Kalın bağırsak","Kalp ve damarlar","Alveoller ve mitokondri","Nefron","Bağışıklık ve sinir sistemi"][i]
		var l = label(box,SYSTEMS[i]+"    •    "+line)
		l.modulate = Color("64ffcc") if i == system_id() else (Color.WHITE if i < system_id() else Color("a4b9ca"))
	button(box,Q[stage][0]+" geçidine gir",quiz)

func silhouette(box):
	var v = put(box,Control.new())
	v.set_script(preload("res://route.gd"))
	v.custom_minimum_size = Vector2(70,110)
	v.stage = stage
	return v

func _process(dt):
	if active:
		if stage != 7: # Koşu tek sorudan uzundur, rezerv burada azalmaz.
			reserve = maxf(0,reserve-dt)
		stats.text = "ATP %d     Kalkan %d     Rezerv %d sn     Kombo ×%d" % [energy,shield,ceil(reserve),combo]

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
			picture(tube,icon(i),47)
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
	var overlay = put(box.get_parent(),Control.new())
	box.get_parent().move_child(overlay,0) # Çerçeve yazıların arkasında kalsın.
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var frame = NinePatchRect.new()
	frame.texture = preload("res://ui.png")
	frame.region_rect = Rect2(49,54,1155,490)
	frame.patch_margin_left = 120
	frame.patch_margin_right = 120
	frame.patch_margin_top = 110
	frame.patch_margin_bottom = 110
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
	if stage >= 5 and stage != 7:
		label(box,["Glikoz ve amino asitler kana, uzun zincirli yağların çoğu önce lenfe geçer.","Alveol → kan → hücre → mitokondri   •   CO₂ ters yönde yol alır.","Nefron   •   Süzülme → geri emilim ve salgılama → idrar","Savunma hücreleri kan ve lenf yoluyla dolaşır.","Kaslar çalıştıkça oksijen ve enerji ihtiyacı artar."][stage-5],17)
	label(box,q[1],23)
	if stage == 2:
		var ph = label(box,"pH 7")
		var slider = put(box,HSlider.new())
		slider.max_value = 14
		slider.value = 7
		slider.tick_count = 15
		slider.value_changed.connect(func(v): ph.text = "pH %d" % v)
		button(box,"pH değerini dene",func(): answer(str(int(slider.value))))
	elif stage == 7:
		# Koşu alanına yer aç: envanteri gizle, kartı HUD'un altında ortala.
		inv.hide()
		box.get_parent().get_parent().offset_top = 150
		var run = put(box,preload("res://nephron.gd").new())
		# Amino asitler parçalanınca üre oluşur: protein kartı arttıkça üre artar.
		run.waste_rate = clampf(count_groups[1]/15.0,0.1,0.8)
		run.picked.connect(func(item):
			feedback.text = item+" kana geri döndü!"
			feedback.modulate = Color("68ffbd"))
		run.hit.connect(func(item):
			penalty()
			feedback.text = item+" bir atıktır, idrarla uzaklaşmalı. Koşmaya devam!"
			feedback.modulate = Color("ffd166"))
		run.finished.connect(answer.bind(q[2]))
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
	go = button(box,"Geçitten ilerle",advance)
	go.hide()
	active = true
	_process(0)

func penalty():
	mistakes += 1
	combo = 0
	energy = maxi(0,energy-1)
	if shield > 0:
		shield -= 1
	elif reserve <= 0:
		energy = maxi(0,energy-1)

func answer(value):
	if not active:
		return
	var q = Q[stage]
	if value != q[2]:
		penalty()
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
	label(box,"ATP %d   •   Kalan kalkan %d   •   Rezerv %d sn" % [energy,shield,ceil(reserve)])
	for i in 3:
		label(box,"%s   × %d" % [GROUPS[i],count_groups[i]])
	label(box,"Denge rozeti kazandın!" if count_groups == [5,5,5] else "Yeni turda her gruptan beş kart deneyebilirsin.")
	label(box,"Gerçek öğünlerde çeşitlilik önemlidir. Kart oranları porsiyon önerisi değildir.",17)
	button(box,"Yeni takım kur",lab)
	button(box,"Ana menü",menu,"Gold")
