extends RefCounted
# Map overlays are in village coordinates. Neither changes quest or exploration IDs.
const MARKS=[
	["Jabloňové lány · Žernov",Vector2(310,-435),"sad",.42],
	["Starý sad · Sýkořice",Vector2(-301,-70),"sad",.42],
	["Kaskáda pod rozcestím",Vector2(-135.33,180.88),"vodopád",.49],
	["Mělký brod",Vector2(80,-757),"brod",1.3],
	["Lávka v zahradě",Vector2(-162,184.5),"lávka",2.],
	["Betonová lávka",Vector2(-520.45,1288.77),"lávka",.6],
	["Most na silnici 282",Vector2(-674.32,973.76),"most",.53],
]
var rings=[]
var lines=[]
var points=[]
func _init():
	if not FileAccess.file_exists("res://lany/map.json"):return
	var data=JSON.parse_string(FileAccess.get_file_as_string("res://lany/map.json"))
	points=MARKS.duplicate()
	for g in data.gardens:
		for r in g.rings:
			rings.append(PackedVector2Array(r.map(func(p):return Vector2(p[0],p[1]))))
	for s in data.streams:
		lines.append(PackedVector2Array(s.rows.map(func(p):return Vector2(p[0],p[1]))))
		if s.flight>=0:
			var r=s.rows[int(s.flight)]
			points.append(["Přelet přes Tisovku",Vector2(r[0],r[1]),"přelet",1.2])
func draw(c,origin,scale,local):
	c.draw_set_transform(origin,0,Vector2.ONE*scale)
	c.draw_texture_rect(preload("res://lany/parcely.png"),Rect2(-900,-1350,1800,2700),false)
	for r in rings:
		c.draw_polyline(r,Color("d9e787ca"),1.26/scale,true)
	for r in lines:
		c.draw_polyline(r,Color("79dcf8"),maxf(1.4/scale,2.4),true)
	c.draw_set_transform(Vector2.ZERO)
	if local:
		for item in points:
			var center=origin+item[1]*scale
			c.draw_circle(center,4.6,Color("19322f"))
			c.draw_circle(center,3.,Color({"přelet":"ffe187","sad":"c9ea77","vodopád":"6ceaff"}.get(item[2],"fff6e6")))
