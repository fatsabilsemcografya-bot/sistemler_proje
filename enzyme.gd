extends Button

func _get_drag_data(_pos):
	var preview = Label.new()
	preview.text = text
	set_drag_preview(preview)
	return text
