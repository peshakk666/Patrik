extends Control
# Original glyphs, in the same 32 unit square for UI and the compass.
const PATHS={
"flame":"M16 3C18 10 5 11 8 22Q11 29 17 28C28 27 28 16 21 10Q22 17 18 17Q21 9 16 3ZM16 19Q10 26 17 28Q21 26 16 19",
"feather":"M3 29L22 10M8 24Q7 6 27 4L25 13L20 16H24Q20 24 8 24",
"map":"M3 8L12 4L20 8L29 4V24L20 28L12 24L3 28ZM12 4V24M20 8V28",
"book":"M4 5H12Q16 5 16 9Q16 5 20 5H28V25H20L16 28L12 25H4ZM16 9V27M8 10H12M8 15H12M20 10H24",
"bag":"M12 9V6Q16 2 20 6V9M6 9H26L28 26H4ZM6 10L10 17H22L26 10M16 15V20",
"soul":"M5 26Q8 23 8 13Q16 -3 24 13Q24 23 27 26L21 23L16 28L11 23ZM13 15L14 17M19 15L18 17",
"gear":"M4 9H11M17 9H28M4 22H18M24 22H28M11 6H17V12H11ZM18 19H24V25H18Z",
"star":"M16 2L19 13L29 16L19 19L16 30L13 19L3 16L13 13ZM6 6L9 9M23 23L26 26M6 26L9 23M23 9L26 6",
"eye":"M2 16Q16 -2 30 16Q16 34 2 16ZM11 16A5 5 0 1 1 21 16A5 5 0 1 1 11 16",
"new":"M10 10Q10 5 16 5C25 5 24 14 19 16Q16 17 16 21M16 26V27",
"return":"M16 5V20M16 25V27M10 11L16 4L22 11",
"target":"M16 3L27 16L16 29L5 16ZM16 12L19 16L16 20L13 16Z",
"done":"M4 16L13 25L28 7",
"talk":"M4 6H28V22H16L9 28V22H4ZM10 12H22M10 16H18",
"move":"M6 21L10 17L9 10L11 16L15 10L13 17L19 15M16 27L23 22L20 15L23 20L26 13L25 21L29 20",
"run":"M3 10H15L11 6M3 17H27L22 12M4 24H16L12 20",
"jump":"M4 24Q13 -10 28 24L28 17M28 24L21 22",
"wing":"M3 7Q20 7 28 24Q16 28 10 19L18 20L8 16L4 12L15 14L3 7",
"glide":"M2 9Q9 9 16 16Q23 9 30 9L23 17L19 18L16 24L13 18L9 17Z",
"crow":"M6 25L9 18Q4 7 15 9L20 13L14 15L15 25M9 10L7 5L12 7L15 4L17 9M22 9L25 6M23 14H29M22 18L26 21",
"dig":"M4 24L9 21L17 24L27 21M12 4L16 14L23 10M6 13L16 14L10 20",
"peck":"M5 6L15 11L21 23L9 17ZM4 26H20M24 15L28 12M25 21L29 20",
"sound":"M4 14V19M10 9V23M16 4V28M22 9V23M28 14V19",
"rest":"M16 12A4 4 0 1 1 16.1 12M5 22L12 15H20L27 22M3 25Q13 19 16 25Q20 19 29 25Q16 30 3 25",
"lock":"M10 14V10A6 6 0 0 1 22 10V14M6 14H26V28H6ZM16 19V23"}
static var cache={}
static func icon(id,hue="d8b66a",pixels=22):
	var code=id+hue+str(pixels)
	if not cache.has(code):
		var im=Image.new()
		im.load_svg_from_string('<svg width="32" height="32" viewBox="0 0 32 32" xmlns="http://www.w3.org/2000/svg"><path stroke="#'+hue+'" fill="none" stroke-linejoin="round" stroke-linecap="round" stroke-width="1.85" d="'+PATHS.get(id,PATHS.star)+'"/></svg>',pixels/32.)
		cache[code]=ImageTexture.create_from_image(im)
	return cache[code]
static func box(color,border="00000000",pad=10):
	var b=StyleBoxFlat.new()
	b.bg_color=Color(color)
	b.border_color=Color(border)
	b.set_border_width_all(1)
	b.set_corner_radius_all(7)
	b.set_content_margin_all(pad)
	return b
static func theme_for_game():
	var t=Theme.new()
	t.default_font_size=17
	for state in ["normal","pressed","disabled","focus","hover"]:
		t.set_stylebox(state,"Button",box("243346" if state=="hover" else "554377" if state=="pressed" else "00000000" if state=="focus" else "171e2b","d8b66a" if state=="focus" else "384150",9))
	t.set_color("font_color","Button",Color("ede7d8"))
	t.set_color("font_hover_color","Button",Color("f1d99b"))
	t.set_constant("h_separation","Button",10)
	t.set_stylebox("panel","TooltipPanel",box("101522","998052"))
	t.set_stylebox("slider","HSlider",box("34384c","00000000",3))
	t.set_stylebox("grabber_area","HSlider",box("72cdb9","00000000",3))
	t.set_color("font_color","TooltipLabel",Color("ede7d8"))
	return t
var flames=0
var feathers=0
var still=false
var clock=0.
var ring=true
func _process(dt):
	if still or not ring or not flames:return
	clock+=dt
	queue_redraw()
func _draw():
	var c=size*.5
	var radius=minf(c.x,c.y)*.71
	var gold=Color("d8b66a")
	if not ring:
		for i in 4:
			var p=c+Vector2((i-1.5)*size.x*.23,0)
			draw_texture(icon("feather","72cdb9" if i<feathers else "50586a",39),p-Vector2(20,20))
		return
	for k in [1.32,1.22,1.,.68,.37]:draw_arc(c,k*radius,0,TAU,90,Color(gold,.28 if k!=1. else .66),1.2,true)
	for j in 60:
		var v=Vector2.RIGHT.rotated(TAU*j/60.)
		draw_line(c+v*radius*1.22,c+v*radius*(1.3 if j%3==0 else 1.25),Color(gold,.41))
	for i in 5:
		var p=c+Vector2.UP.rotated(TAU*i/5.)*radius
		draw_line(p,c+Vector2.UP.rotated(TAU*(i+2)/5.)*radius,Color(gold,.26),1.3,true)
		var hue=["f8c56d","8dd9e6","e3a9d8","98d297","f1d99b"][i] if i<flames else "525d72"
		draw_circle(p,21,Color("101522"))
		draw_arc(p,21,0,TAU,42,Color(hue),1.2,true)
		if i<flames:draw_circle(p,19.,Color(Color(hue),.11+.06*sin(clock*2.+i)))
		draw_texture(icon("flame",hue,29),p-Vector2(14,14+sin(clock*3+i)*float(i<flames)))
	draw_texture(icon("flame","f1d99b",42),c-Vector2(21,21))
