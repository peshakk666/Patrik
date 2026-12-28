extends Control
var tone=Color("dfb46c")
var picture=true
func _ready():
	mouse_filter=MOUSE_FILTER_IGNORE
func _draw():
	var w=size.x
	var h=size.y
	var patina=Color(tone,.54)
	draw_rect(Rect2(1,1,w-2,h-2),patina,false,1.,true)
	for i in [0,w]:
		for j in [0,h]:
			var p=Vector2(i,j)
			var dx=Vector2.RIGHT*(1 if i==0 else -1)
			var dy=Vector2.DOWN*(1 if j==0 else -1)
			draw_polyline(PackedVector2Array([p+dy*54+dx*7,p+(dx+dy)*7,p+dx*54+dy*7]),tone,1.3,true)
			draw_colored_polygon(PackedVector2Array([p+dx*9,p+dx*18+dy*9,p+dy*18+dx*9,p+dy*9]),tone)
	if not picture:return
	draw_line(Vector2(400,1),Vector2(400,h-1),patina,1.,true)
	var c=Vector2(400,h*.5)
	draw_circle(c,16,Color("111422"))
	for r in [12,16]:draw_arc(c,r,0,TAU,48,tone,1.,true)
	draw_colored_polygon(PackedVector2Array([c-Vector2(0,10),c+Vector2(5,0),c+Vector2(0,10),c-Vector2(5,0)]),tone)
