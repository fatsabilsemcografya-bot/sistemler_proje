extends CanvasLayer
## A separate, in-world interruption. Only a correct response enables the return button.
signal attempted(correct: bool)
signal continued

const Science = preload("res://run/science.gd")
var question: Dictionary
var choices: Array[Button] = []
var feedback: Label
var resume_button: Button
var card := PanelContainer.new()
var status: Label
var solved := false
var accent: Color

func style(color: Color, border: Color, radius: int, padding: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.border_color = border
	box.set_border_width_all(2)
	box.set_corner_radius_all(radius)
	box.set_content_margin_all(padding)
	return box

func line(parent: Control, value: String, size: int, tint: Color) -> Label:
	var text := Label.new()
	text.text = value
	text.add_theme_font_size_override("font_size",size)
	text.add_theme_color_override("font_color",tint)
	parent.add_child(text)
	return text

func setup(data: Dictionary, organ: String):
	question = data
	accent = Color(Science.COLORS[data.host])
	var root := Control.new()
	root.theme = preload("res://bio.tres")
	add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var shade := ColorRect.new()
	root.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color("0a0d2a24")
	var center := CenterContainer.new()
	root.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.anchor_left = 0.455
	center.anchor_right = 0.99
	center.add_child(card)
	var panel := style(Color("071c35fa"),accent,29,30)
	panel.shadow_color = Color("020b2866")
	panel.shadow_size = 14
	card.add_theme_stylebox_override("panel",panel)
	card.custom_minimum_size.x = 615
	var stack := VBoxContainer.new()
	card.add_child(stack)
	stack.add_theme_constant_override("separation",14)
	var heading := HBoxContainer.new()
	stack.add_child(heading)
	line(heading,"FEN NÖBETÇİSİ   /   "+organ,17,accent)
	status = line(heading,"YOL KAPALI",16,Color("ffdb75"))
	status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var name_row := HBoxContainer.new()
	stack.add_child(name_row)
	line(name_row,Science.NAMES[data.host],36,Color.WHITE)
	line(name_row," •  "+Science.SUBJECTS[data.host],19,accent)
	var prompt := line(stack,data.prompt,23,Color.WHITE)
	prompt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	prompt.custom_minimum_size = Vector2(550,66)
	prompt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	for i in 3:
		var b := Button.new()
		stack.add_child(b)
		b.text = "  %d     %s" % [i+1,data.options[i]]
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size.y = 53
		b.add_theme_stylebox_override("normal",style(Color("123657"),Color("2e5475"),14,10))
		b.add_theme_stylebox_override("hover",style(Color("1b4c70"),accent,14,10))
		b.add_theme_stylebox_override("pressed",style(Color("205c78"),accent,14,10))
		b.add_theme_stylebox_override("disabled",style(Color("112840"),Color("1a3c56"),14,10))
		for state in ["font_color","font_focus_color","font_hover_color","font_pressed_color"]:
			b.add_theme_color_override(state,Color.WHITE)
		b.add_theme_color_override("font_disabled_color",Color("879eb6"))
		b.pressed.connect(choose.bind(i))
		choices.append(b)
	feedback = line(stack,"Yolu açmak için cevabı seç veya 1, 2, 3 tuşlarını kullan.",18,Color("b3d9ef"))
	feedback.custom_minimum_size = Vector2(550,77)
	feedback.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	feedback.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	resume_button = Button.new()
	resume_button.text = "Koşuya dön   →"
	resume_button.pressed.connect(proceed)
	resume_button.hide()
	stack.add_child(resume_button)

func present():
	show()
	card.modulate.a = 0
	card.create_tween().tween_property(card,"modulate:a",1.0,0.29)

func _unhandled_key_input(event: InputEvent):
	if not visible or solved or not event.pressed or event.echo:
		return
	if event.keycode >= KEY_1 and event.keycode <= KEY_3:
		get_viewport().set_input_as_handled()
		choose(event.keycode-KEY_1)

func choose(index: int):
	if not visible or solved or choices[index].disabled:
		return
	var b := choices[index]
	solved = question.options[index] == question.answer
	b.disabled = true
	if solved:
		status.text = "YOL AÇIK"
		status.add_theme_color_override("font_color",Color("73ffbf"))
		for option in choices:
			option.disabled = true
		b.add_theme_stylebox_override("disabled",style(Color("105246"),Color("76ffd0"),14,10))
		b.add_theme_color_override("font_disabled_color",Color.WHITE)
		feedback.text = "Doğru!  "+question.fact
		feedback.add_theme_color_override("font_color",Color("94ffd8"))
		resume_button.show()
		resume_button.grab_focus()
	else:
		b.add_theme_stylebox_override("disabled",style(Color("59283e"),Color("ed7c95"),14,10))
		b.add_theme_color_override("font_disabled_color",Color("ffc5ce"))
		feedback.text = "İpucu   •   "+question.hint+" Tekrar dene."
		feedback.add_theme_color_override("font_color",Color("ffdc7a"))
	attempted.emit(solved)

func proceed():
	if solved and visible:
		continued.emit()
