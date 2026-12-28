extends Control
var gold=Color("dfbd7c")
func _ready():
	mouse_filter=MOUSE_FILTER_IGNORE
func _draw():
	var c=Vector2(185,58)
	var ink=Color("dfbd7ca0")
	for r in [23.,31.,46.]:
		draw_arc(c,r,0,TAU,104,ink,1.,true)
	for i in 12:
		var v=Vector2.RIGHT.rotated(i*TAU/12)
		draw_line(c+v*34,c+v*(53 if i%3==0 else 41),gold,.85,true)
		draw_circle(c+v*46,1.67,gold)
	for sign_i in [-1,1]:
		var pts=PackedVector2Array([c+Vector2(0,-38*sign_i),c+Vector2(32,18*sign_i),c+Vector2(-32,18*sign_i),c+Vector2(0,-38*sign_i)])
		draw_polyline(pts,ink,1.,true)
		draw_line(c+Vector2(65*sign_i,0),c+Vector2(172*sign_i,0),ink,1.,true)
		draw_circle(c+Vector2(65*sign_i,0),2,gold)
	draw_colored_polygon(PackedVector2Array([c-Vector2(0,14),c+Vector2(4,0),c+Vector2(0,14),c-Vector2(4,0)]),gold)
	draw_line(Vector2(17,250),Vector2(353,250),ink,1,true)
	for x in [9,361]:draw_circle(Vector2(x,250),1.9,gold)
