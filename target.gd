extends Label
signal received(answer)

func _can_drop_data(_pos, data):
	return data is String

func _drop_data(_pos, data):
	received.emit(data)
