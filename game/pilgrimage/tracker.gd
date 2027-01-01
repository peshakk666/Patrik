extends Control
# Tracking is orthogonal to the two story state machines. Targets are local to
# one of the two maps. Only the compass converts them into the shared datum.
const Site=preload("res://pilgrimage/sites.gd")
const ORDER=[3,6,7]
const MINERALS=["olivín","křišťál","ametyst"]
var app
var ch
var j
var stopped=false
var focus="flames"
var selected=0
var stage=-1
var ending=-1
var resonance=AudioStreamPlayer.new()
var clock=0.
var marker
var goal_cache=[]
var info
var bearing=0.
var meters=0.
var via=""
var selected_voice=0
var last_title=""
var reveal=1.

func setup(owner):
	app=owner
	ch=app.chapter
	j=app.journey
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	app.ui.anchor(self,Vector2(1,0),Vector2(-395,22),Vector2(368,120))
	add_child(resonance)
	resonance.stream=load("res://pilgrimage/note.wav")
	hide()

func reset(data):
	var state=data.get("tracker",{})
	if not state is Dictionary:state={}
	focus=str(state.get("focus","flames" if ch.enabled else ""))
	if focus not in ["pin","mark","stone","guide","flames","feathers","echo","site","voice","field","quest","resident",""]:focus=""
	stopped=state.get("stopped",focus=="")==true
	goal_cache=[]
	selected_voice=clampi(int(state.get("voice",0)),0,9)
	selected=clampi(int(state.get("site",0)),0,9)
	stage=clampi(int(state.get("echo",-1)),-1,4)
	ending=clampi(int(state.get("ending",-1)),-1,1)
	clock=0.

func sync():
	app.memory.tracker={"stopped":stopped,"focus":focus,"voice":selected_voice,"site":selected,"echo":stage,"ending":ending}

func quest(key):
	match key:
		"guide":return ["Pouť peří","Strážce úsvitu",false,j.HEARTH,"E",-1]
		"stone":
			var i=int(app.byti.record.get("stone",-1))
			var stones=app.byti.ways.stones
			if i<0 or i>=stones.size():return []
			var stone=stones[i]
			return ["Kámen %02d"%(i+1),stone.name,stone.village,stone.p-(app.ORIGIN if stone.village else Vector2.ZERO),"E",-9]
		"mark":
			var st=app.wild.state
			var m=st.marks.get(st.get("selected_mark",""))
			if not m:return []
			var p=Vector2(m.at[0],m.at[1])
			var d=p-app.ORIGIN
			var village=absf(d.x)<900. and absf(d.y)<1350.
			return ["Vlastní značka",m.title,village,d if village else p,"",-9]
		"pin":
			var b=app.byti
			var id=b.record.get("pin","")
			var name_key="Na cestě"
			for q in b.s.db.side:
				if q.id==id and b.side_state(q)<=q.steps.size() and b.side_state(q)>=-1:
					id=b.side_key(q)
					name_key=q.name
					break
			if id not in b.s.db.objects:return []
			if b.s.db.objects[id].zone=="cave":id="coop.latch"
			return [name_key,b.s.db.objects[id].label,b.s.db.objects[id].zone=="obec",b.point(id),"E",-9]
		"resident":return app.rpg.resident_goal(app.rpg.data.get("resident",""))
		"quest":return app.rpg.goal(app.rpg.chosen)
		"flames":return app.byti.compass() if not app.byti.s.has("witness") else []
		"feathers":
			if j.phase==1 and j.feathers.size()<4:return location(j.feathers.size(),"Pouť peří")
			return ["Pouť peří","Strážce úsvitu   ·   Trosky",false,j.HEARTH,"E",-1]
		"voice":
			var i=selected_voice>>1
			var soul=ch.s.book.trials[i].voices[selected_voice%2]
			return ["Deset duší",soul.name+"   ·   "+ch.PLACES[i],i in [0,2,3],ch.voice_at(selected_voice),"C",-4]
		"field":
			var spot=app.wild.PLACES[app.wild.selected]
			return [spot[1],spot[0],spot[2],spot[3],app.keys.key("use"),-5]
		"site":return location(selected,"Místo obřadu")
	return []

# Keep the surface goal intact. Cave objects store lateral offset and depth,
# while the cave player stores absolute X and depth along the winding tunnel.
func cave_leg(route,goal,pin=""):
	if not app.rpg.inside() or not goal:return {}
	var b=app.byti
	var cave=app.rpg.cave
	var id=""
	if route=="flames" and not b.s.has("witness"):id=b.target()
	if route=="pin":
		id=pin if pin!="" else b.record.get("pin","")
		for q in b.s.db.side:
			if q.id==id:
				id=b.side_key(q)
				break
	var outside=id not in b.s.db.objects or b.s.db.objects[id].zone!="cave"
	if outside:id="coop.exit"
	var pos=b.point(id)
	var marker=Vector2(cave.mid(pos.y)+pos.x,pos.y)
	var origin=cave.at(cave.pt.y,b.here().x)
	var diff=app.flat(cave.at(pos.y,pos.x)-origin)
	if absf(pos.y-cave.pt.y)>5.:
		diff=app.flat(cave.at(cave.pt.y+signf(pos.y-cave.pt.y)*3.)-origin)
	return {"id":id,"marker":marker,"direction":diff,"distance":marker.distance_to(cave.pt),
		"goal":[goal[0],b.s.db.objects[id].label,false,pos,"E",-8],"after":goal[1] if outside else ""}

func location(i,title):
	var s=Site.SITES[i]
	return [title,s[0],s[2],s[3],"E",i]

func suggest(key):
	if not stopped and focus in ["",key]:select_goal(key)

func select_goal(key):
	stopped=key==""
	focus=key
	goal_cache=[]
	clock=0.

func track(key,site=-1):
	if site>=0:selected=site
	select_goal(key)
	if focus in ["echo","flames","voice"]:ch.enabled=true
	clock=0.
	ch.close()

func travel():
	if not OS.get_cmdline_args().has("--script"):return
	var q=quest(focus)
	if q.is_empty():return
	if q[5]==-8:app.byti.travel()
	elif q[5]==-7:
		if not app.in_village():app.enter_village()
		else:app.ui.atlas(q[3]+app.ORIGIN)
	elif q[5]==-6:await app.rpg.travel()
	elif q[5]==-5:await app.wild.go_to_pin()
	elif q[5]==-4:await ch.travel(selected_voice)
	elif q[5]==-3:await ch.travel()
	elif q[5]==-2:
		app.arrive(ch.MARTIN+Vector2(1.62,-.52))
		ch.look_at_martin()
		ch._process(0.)
	else:await j.go(q[5])

func _process(dt):
	if app==null:return
	hide()
	if app.byti.navigation==2 or app.veil.meditation>0. or app.title or app.editing or app.loading or app.ui.section!="play":return
	if app.in_village():
		var v=app.village
		if v.map_ui.expanded or v.target.visible or (v.car and not app.wild.riding()) or v.help or v.residents.menu.panel.visible or (v.residents.editor and v.residents.editor.panel.visible):return
	show()
	if reveal<1.:
		reveal=minf(1.,reveal+dt*4.)
		modulate.a=.4+.6*reveal
	clock-=dt
	if clock>0.:return
	clock=.10
	goal_cache=quest(focus)
	if goal_cache and last_title!=goal_cache[0]+goal_cache[1]:
		last_title=goal_cache[0]+goal_cache[1]
		reveal=1. if app.byti.record.get("reduced",false) else 0.
		modulate.a=.4+.6*reveal
	var cam=app.get_viewport().get_camera_3d()
	if not cam:return
	via=""
	var diff
	if app.rpg.inside() and goal_cache:
		var leg=cave_leg(focus,goal_cache)
		goal_cache=leg.goal
		diff=leg.direction
		meters=leg.distance
	elif not goal_cache or app.rpg.inside():
		goal_cache=["Kompas","Sever",app.in_village(),Vector2.ZERO,"",0]
		diff=Vector2.UP
		meters=INF
	else:
		var p=goal_cache[3]+(app.ORIGIN if goal_cache[2] else Vector2.ZERO)
		var here=app.point()
		meters=p.distance_to(here)
		var direction=app.byti.ways.heading(here,p,goal_cache[2])
		diff=direction[0]-here
		via=direction[1]
	var v3=Vector3(diff.x,0,diff.y)
	bearing=Vector2(v3.dot(cam.global_basis.x),v3.dot(cam.global_basis.z)).angle()
	queue_redraw()

func _draw():
	if goal_cache.is_empty():return
	var gold=Color("f1c783")
	var teal=Color("91e9d8")
	var font=ThemeDB.fallback_font
	var compact=app.byti.navigation==1
	if not compact:draw_rect(Rect2(0,0,368,115),Color("101522df"))
	else:draw_circle(Vector2(38,57),32,Color("101522dc"))
	if not compact:draw_line(Vector2.ZERO,Vector2(368,0),Color(gold,.68),1.3)
	var c=Vector2(38,57)
	draw_arc(c,23,0,TAU,48,Color(gold,.6),1.,true)
	for i in 8:
		var v=Vector2.RIGHT.rotated(i*TAU/8.)
		draw_line(c+v*20,c+v*24,gold)
	var d=Vector2.RIGHT.rotated(bearing)
	var n=d.orthogonal()
	if meters>3. or goal_cache[2]!=app.in_village():
		draw_colored_polygon(PackedVector2Array([c+d*17,c-d*10+n*7,c-d*5,c-d*10-n*7]),teal)
	else:draw_circle(c,7,teal)
	if compact:return
	draw_texture(preload("res://labyrinth/art.gd").icon("feather" if focus=="feathers" else "flame" if focus=="flames" else "target","e8c373",20),Vector2(72,10))
	draw_string(font,Vector2(100,27),goal_cache[0].to_upper(),HORIZONTAL_ALIGNMENT_LEFT,260,12 if goal_cache[0].length()>30 else 14,gold)
	draw_string(font,Vector2(77,56),goal_cache[1],HORIZONTAL_ALIGNMENT_LEFT,280,17,Color("fff3dc"))
	draw_string(font,Vector2(77,88),"S    /    bez cíle" if is_inf(meters) else "%d m    %s"%[roundi(meters),via],HORIZONTAL_ALIGNMENT_LEFT,286,14,teal)

func journal():
	app.byti.journal()

func roster():
	ch.say("Deset duší","Každé místo má dva svědky. Navštiv je i po své volbě, aby ti mohli říct, co se změnilo.","book")
	for k in 10:
		var s=ch.s.book.trials[k>>1].voices[k%2]
		ch.option(s.name+"    /    "+s.role+("    ✓" if ch.s.heard.has(s.id) else ""),visit_soul.bind(k))
	ch.option("Zpět do deníku",journal)

func visit_soul(k):
	selected_voice=k
	details("voice")

func details(key):
	var q=quest(key)
	var message=""
	var face="jan"
	match key:
		"feathers":
			face="rooster"
			message="Čtyři pera jsou tvoje." if j.feathers.size()==4 else ("Přijmi další úkol u ohně." if j.phase==0 else (j.route.quests[j.feathers.size()].start if j.phase==1 else "Řekni Strážci, jak ses rozhodl."))
		"flames":
			message="Vrať se k Janovi pro závěrečnou otázku." if ch.s.current().is_empty() else ("Jan čeká u ohně. Promluv s ním klávesou "+app.keys.key("use")+"." if not ch.s.active else ("Sdílej s Janem své rozhodnutí." if ch.s.chosen>=0 else ch.s.current().question))
		"voice":
			var s=ch.s.book.trials[selected_voice>>1].voices[selected_voice%2]
			message=s.role+"   /   "+s.life
			face="spirit"
		_:message=Site.SITES[q[5]][1]+"   ·   "+Site.SITES[q[5]][5];face="book"
	ch.say(q[0],message,face)
	app.ui.body_text(ch.ui,q[1]+"    /    "+app.keys.key("use")+"   jednat u cíle",app.ui.gold,18)
	ch.option("Sledovat na kompasu",track.bind(key))
	ch.option("Zpět do deníku",journal)
	ch.option("Zavřít",ch.close)

func choose(key):
	track(key)

func visit(i):
	selected=i
	details("site")

func leaves():
	ch.say("Pět podob pozornosti","Jan Lajner   •   ELOHIM, kapitola 16, s. 35–36\n\nKe každému plameni patří úryvek z knihy. Po návratu si přečti své volby v deníku.","book")
	for i in 5:
		var t=ch.s.book.trials[i]
		ch.option(str(i+1)+"    /    "+t.name+("    •    zapsáno" if i<app.byti.s.count() else ""),leaf.bind(i))
	ch.option("Zpět do deníku",journal)

func leaf(i):
	var t=ch.s.book.trials[i]
	var entry=t.reading
	ch.say("List "+str(i+1)+"   •   "+t.name,"„"+entry.excerpt+"“","jan")
	app.ui.body_text(ch.ui, "ELOHIM    /    literární rozvedení, s. "+str(int(entry.page)),app.ui.gold,17)
	if i<app.byti.s.count():
		app.ui.body_text(ch.ui,"✓    "+app.byti.NAMES[i+1],app.ui.gold,18)
	else:ch.option("Sledovat příběh pěti plamenů",track.bind("flames"))
	ch.option("Další list" if i<4 else "První list",leaf.bind((i+1)%5))
	ch.option("Obsah knihy",leaves)
	ch.option("Zpět do deníku",journal)
