extends Control
# A paused map is a snapshot. Re-opening it recalculates both player and route.
const GOLD=Color("f6c577")
const MINT=Color("83ebd3")
const INK=Color("0c1220")
var leg={}
var cave
var exit_pos

func setup(w,preview):
	cave=w.rpg.cave
	var threshold=w.byti.point("coop.exit")
	exit_pos=Vector2(cave.mid(threshold.y)+threshold.x,threshold.y)
	name="CavePlan"
	custom_minimum_size=Vector2(490,576)
	var ui=w.ui
	var side=VBoxContainer.new()
	get_parent().add_child(side)
	side.custom_minimum_size.x=406
	side.add_theme_constant_override("separation",16)
	var tracker=w.tracker
	if preview is Dictionary:leg=preview
	elif not tracker.stopped and w.byti.navigation!=2:
		leg=tracker.cave_leg(tracker.focus,tracker.quest(tracker.focus))
	ui.label(side,"P O D Z E M Í",16,MINT)
	ui.label(side,"●   Patrik         ◇   Východ",20,ui.cream)
	if leg:
		var title=ui.label(side,leg.goal[0],25,GOLD,true)
		title.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		ui.label(side,"◇   "+leg.goal[1]+"   ·   %.0f m"%leg.distance,19,GOLD).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		if leg.after:
			ui.label(side,"Po návratu na povrch",17,MINT)
			ui.label(side,leg.after,19,ui.cream).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		if preview is Dictionary:ui.label(side,"Náhled    /    Sledování zůstává beze změny.",16,ui.silver)
	else:ui.label(side,"Bez vyznačeného cíle",18,ui.silver)
	if w.book.map_return:ui.btn(side,"Zpět k výpravě",w.book.back)
	ui.btn(side,"Zavřít plán",w.book.close)

func screen(p):
	return Vector2(231,531)+Vector2(p.x,-p.y)*12.4

func _draw():
	var poly=PackedVector2Array()
	for i in 79:
		var t=i*.5
		poly.append(screen(Vector2(cave.mid(t)-cave.width(t),t)))
	for i in range(78,-1,-1):
		var t=i*.5
		poly.append(screen(Vector2(cave.mid(t)+cave.width(t),t)))
	draw_colored_polygon(poly,Color("263f4c"))
	draw_polyline(poly,Color("5f8c94"),2,true)
	var exit=screen(exit_pos)
	draw_arc(exit,8.,0,TAU,5,Color.WHITE,2,true)
	draw_string(ThemeDB.fallback_font,exit+Vector2(55,7),"Východ",HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color.WHITE)
	if leg:
		var p=screen(leg.marker)
		var path=PackedVector2Array()
		for i in 41:
			var t=lerpf(cave.pt.y,leg.marker.y,i/40.)
			var offset=lerpf(cave.pt.x-cave.mid(cave.pt.y),leg.goal[3].x,i/40.)
			path.append(screen(Vector2(cave.mid(t)+clampf(offset,-cave.width(t),cave.width(t)),t)))
		draw_polyline(path,GOLD,2,true)
		draw_arc(p,14.,0,TAU,5,GOLD,3,true)
	draw_circle(screen(cave.pt),8,INK)
	draw_circle(screen(cave.pt),5.5,MINT)
