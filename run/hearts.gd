extends Control
## Drawn by hand so that hearts look the same without a symbol font.
const MAX := 5
var lives := MAX

func _init():
	custom_minimum_size = Vector2(170,30)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _draw():
	for i in MAX:
		var points := PackedVector2Array()
		for j in 28:
			var t := TAU*j/28
			points.append(Vector2(17+i*34+0.8*16*pow(sin(t),3),14-0.8*(13*cos(t)-5*cos(2*t)-2*cos(3*t)-cos(4*t))))
		draw_colored_polygon(points,Color("ff4d62") if i<lives else Color("34506c"))
