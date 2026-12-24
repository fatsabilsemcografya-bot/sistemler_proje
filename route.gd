extends Control
var stage = 0
func _draw():
	var c = size * 0.5
	var ink = Color("#467897")
	draw_circle(c+Vector2(0,-41),11,ink)
	for side in [-1,1]:
		draw_line(c+Vector2(0,-23),c+Vector2(side*26,7),ink,9)
		draw_line(c+Vector2(side*7,8),c+Vector2(side*12,50),ink,11)
	draw_line(c+Vector2(0,-26),c+Vector2(0,13),ink,30)
	var point = c + Vector2([0,0,0,8,0,-9,-4,-9,4,11,-6,9,9,6,0,0,0][stage],[-37,-31,-26,-4,6,10,-17,-15,-17,38,-14,1,3,8,13,-20,-45][stage])
	draw_circle(point,10,Color("06d6a080"))
	draw_circle(point,5,Color("67ffcf"))
