extends CanvasLayer
## Mouse-independent HUD for a 1280 × 720 logical canvas.
signal pause_clicked
var hearts
var guard: Label
# Only players who built their own team see how many friends are left.
var with_team := false
var progress := ProgressBar.new()
var counter: Label
var hint: Label
var meters: Label

func panel(anchor: Vector2, offset: Vector2, dimensions: Vector2) -> PanelContainer:
	var p := PanelContainer.new()
	add_child(p)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.theme = preload("res://bio.tres")
	var style = p.theme.get_stylebox("panel","PanelContainer").duplicate()
	style.bg_color = Color("071d36ef")
	style.set_content_margin_all(13)
	style.set_corner_radius_all(20)
	p.add_theme_stylebox_override("panel",style)
	p.anchor_left = anchor.x
	p.anchor_top = anchor.y
	p.position = offset + anchor*Vector2(1280,720)
	p.size = dimensions
	return p

func text(parent: Node, value: String, font_size:=18, tint:="ffffff") -> Label:
	var l := Label.new()
	l.text = value
	l.add_theme_font_size_override("font_size",font_size)
	l.modulate = Color(tint)
	parent.add_child(l)
	return l

func setup(stage: int, name_of_stage: String, img: Texture2D, food: String):
	var identity = HBoxContainer.new()
	panel(Vector2.ZERO,Vector2(22,20),Vector2(278,82)).add_child(identity)
	var portrait := TextureRect.new()
	portrait.texture = img
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.custom_minimum_size = Vector2(55,55)
	identity.add_child(portrait)
	var left := VBoxContainer.new()
	left.add_theme_constant_override("separation",0)
	identity.add_child(left)
	text(left,"KOŞUCU  /  "+food,14,"97f5de")
	text(left,name_of_stage,24 if name_of_stage.length()<15 else 19)
	var middle := VBoxContainer.new()
	middle.add_theme_constant_override("separation",7)
	panel(Vector2(0.5,0),Vector2(-258,20),Vector2(516,82)).add_child(middle)
	var row := HBoxContainer.new()
	middle.add_child(row)
	text(row,"SİNDİRİM    %02d / 06" % (stage+1) if stage<6 else ("DOLAŞIM    %02d / 04" % (stage-5) if stage<10 else ("BOŞALTIM    %02d / 04" % (stage-9) if stage<14 else "KOORDİNASYON    %02d / 02" % (stage-13))),17,"8effe3")
	meters = text(row,"",17)
	meters.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	meters.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	middle.add_child(progress)
	progress.show_percentage = false
	for box in [identity,left,portrait,middle,row,progress]:
		box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	counter = text(panel(Vector2(1,0),Vector2(-280,20),Vector2(258,82)),"",20,"ffda74")
	counter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var pause := Button.new()
	add_child(pause)
	pause.theme = preload("res://bio.tres")
	pause.text = "Duraklat"
	pause.focus_mode = Control.FOCUS_NONE
	pause.add_theme_font_size_override("font_size",16)
	pause.position = Vector2(22,112)
	pause.pressed.connect(pause_clicked.emit)
	if stage >= 6:
		hearts = preload("res://run/hearts.gd").new()
		panel(Vector2(1,0),Vector2(-280,112),Vector2(258,56)).add_child(hearts)
		hearts.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		if with_team:
			guard = text(panel(Vector2(1,0),Vector2(-280,178),Vector2(258,48)),"",17)
			guard.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint = text(panel(Vector2(0.5,1),Vector2(-370,-78),Vector2(740,57)),"",18)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

func refresh(run, energy: int, lives := 5):
	if hearts != null and hearts.lives != lives:
		hearts.lives = lives
		hearts.queue_redraw()
	var exit_open: bool = run.state == run.State.EXIT
	progress.value = 100.0*run.distance/run.course.finish
	meters.text = "KAPI AÇIK" if exit_open else "Geçide %d m" % ceil(run.course.finish-run.distance)
	counter.text = "ATP  %d    •    Küre  %d / %d" % [energy,run.collected_count,run.course.useful_count()]
	var fights: bool = run.course.stage >= run.course.FIRST_VESSEL
	var kidney: bool = run.course.stage >= run.course.FIRST_KIDNEY and run.course.stage < run.course.FIRST_COORDINATION
	var last: bool = run.course.stage >= run.course.FIRST_COORDINATION
	var immune: bool = run.course.stage == run.course.IMMUNE
	var vessel: bool = run.course.stage >= run.course.FIRST_VESSEL and not kidney and not last
	if vessel:
		counter.text = "ATP  %d    •    O₂  %d" % [energy,run.oxygen]
	elif kidney:
		counter.text = "ATP  %d    •    %s  %d / %d" % [energy,["Su","Kana","Üre","Üre"][run.course.stage-run.course.FIRST_KIDNEY],run.collected_count,run.course.useful_count()]
	elif last:
		counter.text = "ATP  %d    •    %s  %d" % [energy,"Mikrop" if immune else "Na+",run.collected_count]
	if guard != null and with_team:
		var friends: int = run.team.members.size() if run.team != null else 0
		guard.text = "Seni koruyan takım   %d" % friends if friends>0 else "Takım bitti, tek kaldın!"
		guard.modulate = Color("8effe3") if friends>0 else Color("ff9aa5")
	hint.modulate = Color.WHITE
	if exit_open:
		hint.text = "Doğru cevap!   •   Yeşil kapıdan koşarak geç."
		hint.modulate = Color("7bffcb")
		return
	hint.text = "Boşluk: Ateş   •   Tıkla veya E: Zıpla   •   İmleç en altta: Dur" if fights and run.mouse_run else "Fare: Tıkla, zıpla   •   İmleci en alta indir, dur" if run.mouse_run else "Koşmak için ekrana tıkla veya WASD tuşlarını kullan"
	var controls_first: bool = run.distance<3.0 or (run.player.velocity.length()<0.3 and not run.mouse_run)
	if controls_first:
		pass
	elif run.course.stage == run.course.LUNG:
		hint.text = "Mavi O₂ moleküllerini topla. Alveolden kana oksijen geçiyor."
	elif run.course.stage == run.course.TISSUE:
		hint.text = "Mor çekirdekli hücrelere O₂ ulaştır. Hücre onunla ATP üretir." if run.oxygen>0 else "Taşıdığın O₂ bitti. Kalbe dönmek için geçide koş."
	elif kidney:
		hint.text = ["Kandan süzülen su damlalarını topla. Alyuvarlar bu süzgeçten geçemez.","Glikoz, su ve amino asidi topla, kana dönsün. Mor üreye dokunma.","Şimdi üreyi topla. Kas dalgaları seni mesaneye taşıyor.","Üreyi topla ve üretraya götür. Vücut bu atıktan kurtulacak."][run.course.stage-run.course.FIRST_KIDNEY]
	elif last:
		hint.text = "Küçük mikropları yakala, akyuvar onları yutar. Büyükleri ateşle durdur!" if immune else "Na+ iyonlarını topla. Sinyal onlarla ilerler ve beyne ulaşır."
	for hazard in run.course.hazards:
		if hazard.active and hazard.distance>run.distance and hazard.distance<run.distance+15:
			hint.text = "Mikrop geliyor!   •   BOŞLUK ile ateş et veya yana kaç"
			hint.modulate = Color("ff9aa5")
			return
	for obstacle in run.course.barriers:
		var ahead: float = -obstacle.position.z-run.distance
		if ahead < -0.5 or ahead > 10.0:
			continue
		var kind: int = obstacle.get_meta("kind")
		if kind == run.course.VALVE:
			hint.text = "Kapakçık   •   Kalp atışıyla açılınca geç, ardından kapanır"
			if kidney:
				hint.text = {run.course.CAPSULE:"Süzme aralığı   •   Açılınca geç",run.course.URETER:"Kasılan duvar   •   Kas gevşeyip açılınca geç",run.course.BLADDER:"Büzgen kas   •   Gevşeyip açılınca üretraya geç"}[run.course.stage]
			if last:
				hint.text = "Lenf kapakçığı   •   Açılınca geç" if immune else "Sinaps   •   Haberci madde salınıp yol açılınca geç"
			hint.modulate = Color("9dffd9")
		elif kind == run.course.MOVING:
			hint.text = "Mikrop   •   Dokunma! BOŞLUK ile ateş et" if vessel or kidney or last else "Hareketli duvar   •   Genişleyen boşluktan geç"
			hint.modulate = Color("c9ff8f") if vessel or kidney or last else Color("ecbdff")
			if last:
				hint.text = "Büyük mikrop   •   Dokunma! BOŞLUK ile ateş et" if immune else "Toksin   •   Dokunma! BOŞLUK ile ateş et"
		elif kind == 0:
			hint.text = ("Pıhtı" if vessel else ("Böbrek taşı" if kidney else (("Hücre atığı" if immune else "Miyelin kılıf") if last else "Turuncu engel")))+("   •   Koşarken TIKLA veya E ile zıpla" if fights else "   •   Koşarken TIKLA veya BOŞLUK ile zıpla")
			hint.modulate = Color("ffdb75")
		else:
			var direction := "sağdan geç  (D / →)" if kind == 1 else "soldan geç  (A / ←)"
			hint.text = ("Kolesterol plağı" if vessel else ("Tuz kristalleri" if kidney else (("Şişmiş doku" if immune else "Hasarlı lif") if last else "Mavi duvar")))+"   •   "+direction
			hint.modulate = Color("ffe28a") if vessel else Color("7af5ff")
		break
