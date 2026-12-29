extends Control
# The two rings show received gifts without duplicating campaign progress.
var flames=0
var feathers=0
func _draw():
	var c=size*.5
	var ink=Color("111626d8")
	var gold=Color("edc989")
	var teal=Color("80d9c8")
	draw_circle(c,136,ink)
	for r in [48,78,109,128,134]:
		draw_arc(c,r,0.,TAU,128,Color(gold,.35),1.2,true)
	for j in 60:
		var v=Vector2.UP.rotated(TAU*j/60.)
		draw_line(c+v*116.,c+v*(126. if j%3==0 else 120.),gold,1.1,true)
	for j in 5:
		var v=Vector2.UP.rotated(TAU*j/5.)
		var p=c+v*89.
		var col=gold if j<flames else Color("787173")
		draw_line(c+v*44.,c+v*67.,col,1.1,true)
		draw_circle(p,14.,Color(col,.15))
		draw_colored_polygon(PackedVector2Array([p+v*17,p+v.orthogonal()*7,p-v*10,p-v.orthogonal()*7]),col)
	for j in 4:
		var v=Vector2.UP.rotated(.7854+TAU*j/4.)
		var p=c+v*53.
		var col=teal if j<feathers else Color("645e72")
		draw_line(p-v*17.,p+v*24.,col,1.6,true)
		for i in 6:
			for side in [-1,1]:
				var q=p+v*(-8.+i*4.4)
				draw_line(q,q+v*8.+v.orthogonal()*side*(7.-i*.63),col,1.7,true)
	draw_circle(c,18.,Color(gold,.12))
	draw_circle(c,6.,gold)
