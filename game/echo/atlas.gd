extends Control
# One UTM reference for both map scales. Only redraw when view changes.
const NORTH=Vector2(-1056,-6048)
const EXTENT=Vector2(5184,7104)
const GOLD=Color("f6c465")
const CYAN=Color("79fae3")
const IVORY=Color("f0e2d5")
var app
var chart=preload("res://lany/chart.gd").new()
var info
var center=NORTH+EXTENT*.5
var zoom=.081
var target=.081
var anchor=Vector2.ZERO
var labels=[]
var hits=[]
var features=[]
var roads=[]
var houses=[]
var start_mouse
var pressed=false
var picked={}
var active_title=""
var font=ThemeDB.fallback_font
func project(p):
	return (p-center)*zoom+size*.5
func to_world(q):
	return (q-size*.5)/zoom+center
func locate(p,level=1.6):
	center=p
	target=level
	anchor=size*.5
	queue_redraw()
func zoom_at(k,p):
	target=clampf(k,.081,14.)
	anchor=p
func _process(dt):
	if absf(zoom-target)<.000001:return
	var spot=to_world(anchor)
	zoom=lerpf(zoom,target,1.-exp(-dt*13.))
	if absf(zoom-target)<.00001:zoom=target
	center+=spot-to_world(anchor)
	queue_redraw()
func _gui_input(e):
	if e is InputEventMouseButton:
		if e.pressed and e.button_index==MOUSE_BUTTON_RIGHT:
			plant(to_world(e.position))
		elif e.button_index==MOUSE_BUTTON_LEFT:
			pressed=e.pressed
			if pressed:start_mouse=e.position
			elif start_mouse!=null and e.position.distance_to(start_mouse)<5:
				for h in hits:
					if h[0].has_point(e.position):
						choose(h[1])
						break
		elif e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			zoom_at(target*(1.46 if e.button_index==MOUSE_BUTTON_WHEEL_UP else .685),e.position)
		accept_event()
	elif e is InputEventMouseMotion and pressed:
		center=(center-e.relative/zoom).clamp(NORTH,NORTH+EXTENT)
		queue_redraw()
const LAYERS=["Úkoly","Průzkum","Obřady","Cestovní kameny"]
var details
var filters=[]
func visible_marker(row):
	if row.kind=="active":return enabled({"stone":3,"mark":1,"field":1,"site":2}.get(app.tracker.focus,0))
	if row.kind=="task":return enabled(0)
	if row.kind=="site":return enabled(2 if row.has("site") else 1)
	return true

func enabled(i):
	return app.byti.record.get("atlas_layers",{}).get(str(i),true)

func toggle(on,i):
	if not app.byti.record.has("atlas_layers"):app.byti.record.atlas_layers={}
	app.byti.record.atlas_layers[str(i)]=on
	if not picked or not visible_marker(picked):clear_detail()
	queue_redraw()

func reset_view():
	clear_detail()
	for i in filters.size():
		filters[i].set_pressed_no_signal(true)
		toggle(true,i)
	locate(NORTH+EXTENT*.5,.081)

func clear_detail():
	picked={}
	if not is_instance_valid(details):return
	for node in details.get_children():
		details.remove_child(node)
		node.queue_free()
	info.text="Vyber značku. Táhni pro posun, kolečkem přibliž."

func add_mark(id):
	var m=app.wild.state.marks[id]
	entry(m.title,Vector2(m.at[0],m.at[1]),"site",.01,{"track":"mark","mark_id":id,"info":"Vlastní značka   ·   průchodnost závisí na terénu."})
	return features.back()

func plant(pos):
	var st=app.wild.state
	if not app.geo.inside(pos):
		info.text="Značka musí ležet uvnitř krajiny."
		return
	if st.marks.size()>=16:
		info.text="V mapě je už 16 značek. Nejprve některou smaž."
		return
	if not enabled(1):
		info.text="Pro přidání značky zapni vrstvu Průzkum."
		return
	var n=1
	while st.marks.has(str(n)):n+=1
	var id=str(n)
	st.marks[id]={"at":[pos.x,pos.y],"title":"Moje značka "+id}
	choose(add_mark(id))
	queue_redraw()

func rename_mark(row,field):
	var title=field.text.strip_edges().left(36)
	if title.is_empty() or row.mark_id not in app.wild.state.marks:return
	app.wild.state.marks[row.mark_id].title=title
	row.name=title
	app.tracker.clock=0.
	choose(row)
	queue_redraw()

func erase_mark(row):
	if selected_route(row):app.tracker.select_goal("")
	app.wild.state.marks.erase(row.mark_id)
	features.erase(row)
	clear_detail()
	queue_redraw()

func selected_route(row):
	if row.kind=="active":return true
	if not row.has("track") or app.tracker.focus!=row.track:return false
	if row.has("mark_id"):return app.wild.state.get("selected_mark")==row.mark_id
	if row.has("field"):return app.wild.selected==row.field
	if row.has("quest"):return app.rpg.chosen==row.quest
	if row.has("resident"):return app.rpg.data.get("resident","")==row.resident
	if row.has("site"):return app.tracker.selected==row.site
	return true

func follow(row):
	if selected_route(row):app.tracker.select_goal("")
	else:
		if row.has("resident"):app.rpg.data.resident=row.resident
		if row.has("mark_id"):app.wild.state.selected_mark=row.mark_id
		if row.has("field"):app.wild.selected=row.field
		if row.has("site"):app.tracker.selected=row.site
		if row.has("quest"):app.rpg.chosen=row.quest
		app.tracker.select_goal(row.track)
	if row.kind=="active":clear_detail()
	else:choose(row)
	queue_redraw()

func browse():
	clear_detail()
	info.text="Značky v zapnutých vrstvách. Vyber místo pro podrobnosti."
	for row in features:
		if row.kind=="town" or not visible_marker(row):continue
		var b=app.ui.btn(details,row.name,choose.bind(row))
		b.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	if enabled(3):
		for i in app.byti.ways.stones.size():
			var b=app.ui.btn(details,app.byti.ways.stones[i].name,app.byti.ways.select.bind(i))
			b.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	if details.get_child_count():details.get_child(0).grab_focus()

func point(row):
	return Vector2(row.at[0],row.at[1])

func choose(row):
	if row.has("station"):
		app.byti.ways.select(row.station)
		return
	clear_detail()
	picked=row
	var pos=point(row)
	var stage=""
	if row.kind=="task":
		stage="Dokončeno" if row.get("done") else "Nabídka" if row.get("available") else "K odevzdání" if row.get("turnin") else "Na cestě"
	if row.has("revisit"):
		stage=app.rpg.paths.visits.label(row.revisit)
		if app.rpg.paths.visits.stage(row.revisit)==2:stage=app.rpg.paths.visits.current(row.revisit).title
	elif row.has("field"):stage=["Dosud neobjeveno","Objeveno","Navštíveno","Dokončeno"][app.wild.progress(row.field)]
	if selected_route(row):stage+="   ·   Sleduješ"
	info.text=row.name+"    ·    %d m"%roundi(pos.distance_to(app.point()))+"\n"+stage+"\n"+str(row.get("info",""))
	if not is_instance_valid(details):return
	details.get_parent().get_parent().set_deferred("scroll_vertical",0)
	if not row.get("done") and (row.has("track") or row.kind=="active"):
		app.ui.btn(details,"Přestat sledovat" if selected_route(row) else "Sledovat",follow.bind(row))
	app.ui.btn(details,"Přiblížit místo",locate.bind(pos,4.))
	if row.has("mark_id"):
		var field=LineEdit.new()
		field.max_length=36
		field.text=row.name
		field.text_submitted.connect(func(_value):rename_mark(row,field))
		details.add_child(field)
		app.ui.btn(details,"Přejmenovat",rename_mark.bind(row,field))
		app.ui.btn(details,"Smazat značku",erase_mark.bind(row))
	details.get_child(0).grab_focus()
	var header=false
	for other in features:
		if other==row or not visible_marker(other) or other.zoom>zoom or pos.distance_to(point(other))*zoom>19.:continue
		if not header:
			app.ui.label(details,"NA STEJNÉM MÍSTĚ",14,CYAN)
			header=true
		var b=app.ui.btn(details,other.name,choose.bind(other))
		b.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	queue_redraw()

func entry(name_key,pt,kind,scale_at,extra={}):
	var d={"name":name_key,"at":[pt.x,pt.y],"kind":kind,"zoom":scale_at,"source":"fiction"}
	d.merge(extra,true)
	features.append(d)
func add_place(i):
	var s=app.wild.PLACES[i]
	var visits=app.rpg.paths.visits
	var id=visits.sites.get(i,"")
	var info=s[1]+("   ·   "+app.wild.stories[i][0] if app.wild.progress(i)>0 else "")
	var extra={"track":"field","field":i,"info":info}
	var title=s[0]
	if visits.stage(id)>=0:
		extra.revisit=id
		extra.info=s[1]+"   ·   "+app.keys.key("use")+"   ·   "+app.rpg.defs[id].name
		if visits.stage(id)==2:title="Návrat   ·   "+title
	entry(title,s[3]+(app.ORIGIN if s[2] else Vector2.ZERO),"site",.1 if extra.has("revisit") else .41,extra)

func select_field(i):
	for row in features:
		if row.get("field",-1)==i:
			choose(row)
			if not enabled(1):info.text+="\nPro značku zapni vrstvu Průzkum."
			return

func prepare():
	for id in app.wild.state.marks:add_mark(id)
	for mark in chart.points:
		entry(mark[0],mark[1]+app.ORIGIN,"site",mark[3],{"info":mark[2].capitalize(),"source":"osm" if mark[2] in ["sad","lávka","most"] and mark[0]!="Lávka v zahradě" else "fiction","landmark":mark[2]})
	clip_contents=true
	mouse_default_cursor_shape=Control.CURSOR_DRAG
	var r=app.rpg
	var visits=r.paths.visits
	for i in visits.sites:
		if visits.stage(visits.sites[i])==2:add_place(i)
	for key in r.defs:
		if r.phase(key)<0 or (r.phase(key)==0 and not r.eligible(key)):continue
		var goal=r.goal(key)
		var p=goal[3]+(app.ORIGIN if goal[2] else Vector2.ZERO)
		entry(goal[0],p,"task",.06,{"track":"quest","quest":key,"info":goal[1],"done":r.phase(key)==r.defs[key].steps.size(),"available":r.phase(key)==0,"turnin":r.phase(key)==r.defs[key].steps.size()-1})
	for key in ["flames","feathers"]:
		if key=="flames" and app.byti.s.has("witness"):
			entry("Pět plamenů bytí",app.byti.point(app.byti.CAMP),"task",.15,{"done":true,"info":"Jan u věčného ohně"})
			continue
		if key=="feathers" and app.journey.feathers.size()>=4:
			entry("Pouť peří",app.journey.HEARTH,"task",.15,{"done":true,"info":"Svatý kohout"})
			continue
		var g=app.tracker.quest(key)
		var offer={"flames":app.byti.s.node.begins_with("plamen.") or app.byti.s.node=="ohen.intro","feathers":app.journey.phase==0 and app.journey.feathers.size()<4}
		entry(g[0],g[3]+(app.ORIGIN if g[2] else Vector2.ZERO),"task",.06,{"track":key,"available":offer[key],"info":g[1],"turnin":app.journey.phase==2 if key=="feathers" else app.byti.s.status(app.byti.s.scene().chapter)=="turnin"})
	if app.in_village():
		var sim=app.village.residents
		for id in sim.people:
			var task=r.resident_offer(sim,id)
			if not task:continue
			var goal=r.resident_goal(id)
			var offer=not task.has("stage")
			entry(sim.full(sim.people[id]),goal[3]+app.ORIGIN,"task",1.56 if offer else .29,{"resident":id,"track":"resident","info":goal[0],"available":offer})
	var lab=app.ruins.maze
	for i in lab.P.size():
		if i==0 or app.byti.record.get("stone_"+str(i),false):
			entry(lab.NAMES[i],lab.P[i],"site",.8,{"info":"Martinovy stuhy"})
	for i in lab.SPURS.size():
		if app.byti.record.get("spur_"+str(i),false):entry(lab.SPURS[i],lab.TRACKS[i+12][-1],"site",1.,{"info":"Zastavení ve skalách"})
	for index in 2:
		entry(["Baba","Aehrenthálská vyhlídka"][index],app.flat(app.ruins.castle.viewpoints[index]),"site",1.3,{"info":"Ochoz nad hradem"})
	entry("Trosky",Vector2.ZERO,"town",.045,{"source":"osm"})
	for i in app.journey.SITES.size():
		var s=app.journey.SITES[i]
		entry(s[0],s[3]+(app.ORIGIN if s[2] else Vector2.ZERO),"site",.23,{"track":"site","site":i,"info":s[1]})
	for i in app.wild.PLACES.size():
		if not app.wild.revealed(i):continue
		if visits.stage(visits.sites.get(i,""))!=2:add_place(i)
	for id in r.workshop.markers:
		var s=r.workshop.markers[id]
		entry(s.name,Vector2(s.at[0],s.at[1]),"site",.1,s)
	for row in r.atlas.roads:cache_shape(roads,row,false)
	for h in r.atlas.buildings:cache_shape(houses,h[1],true)
	for h in app.geo.data.houses:
		if h[1].size()==0:continue
		var loc=Vector2(h[1][0][0],h[1][0][1])-app.ORIGIN
		if absf(loc.x)>900 or absf(loc.y)>1350:cache_shape(houses,h[1],true)

func cache_shape(store,row,closed):
	var points=PackedVector2Array()
	for p in row:points.append(Vector2(p[0],p[1]))
	if not points:return
	if closed:points.append(points[0])
	var bounds=Rect2(points[0],Vector2.ZERO)
	for p in points:bounds=bounds.expand(p)
	store.append([bounds.grow(1.),points])
func geometry(group,col,thick,view):
	for item in group:
		if item[0].intersects(view):
			draw_polyline(item[1],col,thick/zoom,true)
func label_point(row,occupied,box):
	if not visible_marker(row):return
	var limit=row.zoom
	if zoom<limit:return
	var x=project(Vector2(row.at[0],row.at[1]))
	if not box.has_point(x):return
	var kind=row.kind
	var alpha=smoothstep(limit*.98,limit*1.17,zoom)
	var fs={"active":16,"task":15,"town":17,"address":13}.get(kind,14)
	var col=Color({"active":Color("79c9ff"),"town":IVORY,"task":CYAN,"site":Color("d9b2fe"),"address":Color("f2cb9a")}.get(kind,Color("d4d8de")),alpha)
	var sign="new" if row.get("available",false) else "return" if row.get("turnin",false) else "target"
	if row.has("landmark"):col=Color(Color({"sad":"d6ef95","vodopád":"8fdcf0","přelet":"ffe2ab"}.get(row.landmark,"eee7cf")),alpha)
	if kind=="task" and sign!="target":col=Color(GOLD,alpha)
	if row.get("done"):
		sign="done"
		col=Color("89ad85")
	var text=row.name
	if kind=="task" and zoom>.54 and (not row.has("resident") or zoom>=6.):
		var place=row.info.split("   ·   ")[0]
		text+="   /   "+(place.left(21)+"…" if place.length()>22 else place)
	var ready=row.has("revisit") and app.rpg.paths.visits.stage(row.revisit)==2
	if ready:
		col=Color(GOLD,alpha)
		if occupied[0].get_center().distance_to(x)<23.:
			var start=x
			x+=Vector2(-24,-22)
			draw_line(start,x,GOLD,1.,true)
	var extent=font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).ceil()+Vector2(9,4)
	var dot=Rect2(x-Vector2(9,9),Vector2(18,18))
	var draw_mark=true
	for b in occupied:
		if dot.intersects(b):draw_mark=false;break
	if draw_mark:
		if kind in ["task","active"]:
			draw_circle(x,9,Color("102638"))
			draw_circle(x,9,col,false,1.35,true)
			draw_texture(preload("res://labyrinth/art.gd").icon(sign,col.to_html(false),17),x-Vector2(8.5,8.5))
		elif row.has("mark_id"):
			draw_circle(x,8,Color("14142a"))
			draw_texture(preload("res://labyrinth/art.gd").icon("feather","ffc776",16),x-Vector2(8,8))
		elif row.has("landmark"):
			var hue=Color({"přelet":"ffe187","sad":"c9ea77","vodopád":"6ceaff"}.get(row.landmark,"fff6e6"))
			draw_circle(x,6,Color("192936"))
			if row.landmark=="přelet":
				draw_arc(x,4,PI,TAU,12,hue,2.,true)
			else:draw_circle(x,3.8,hue)
		elif ready:
			draw_circle(x,9,Color("14142a"))
			draw_texture(preload("res://labyrinth/art.gd").icon("sound","ffc776",17),x-Vector2(8.5,8.5))
		elif row.has("field"):
			var n=app.wild.progress(row.field)
			var hue=Color(["9286a6","e9b574","d59bfb","87dab7"][n])
			var shape=PackedVector2Array([x+Vector2.UP*7,x+Vector2.RIGHT*6,x+Vector2.DOWN*7,x+Vector2.LEFT*6,x+Vector2.UP*7])
			if n==3:draw_colored_polygon(shape.slice(0,4),hue)
			else:
				draw_polyline(shape,hue,1.6,true)
				if n==2:draw_circle(x,2,hue)
				if n==1:draw_line(x+Vector2.LEFT*5,x+Vector2.RIGHT*5,hue)
		else:draw_circle(x,3 if kind!="address" else 1.9,col)
		occupied.append(dot)
		hits.append([dot,row])
	# Keep the village roads readable. Hidden neighbours remain in the marker list.
	if row.has("resident") and row.get("available",false) and (not draw_mark or zoom<3.6):return
	var jumps=[Vector2(11,-extent.y*.5),-extent-Vector2(11,-extent.y*.5),Vector2(-extent.x*.5,12),Vector2(-extent.x*.5,-extent.y-12)]
	if kind in ["active","town","task"]:jumps.append_array([Vector2(14,26),Vector2(14,-48),Vector2(-extent.x-4,38),Vector2(-extent.x-4,-67),Vector2(3,64)])
	for shift in jumps:
		var b=Rect2((x+shift).floor(),extent)
		if not box.encloses(b):continue
		var free=true
		for rect in occupied:
			if rect.intersects(b):free=false;break
		if not free:continue
		occupied.append(b)
		labels.append(b)
		hits.append([b,row])
		if kind in ["active","task"] or not draw_mark:draw_line(x,b.get_center(),Color(col,.68),1.2,true)
		draw_rect(b,Color(.032,.065,.132,.9*alpha))
		draw_string(font,b.position+Vector2(4,fs+1),text,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,col)
		return

func _draw():
	if app==null:return
	labels.clear()
	hits.clear()
	var box=Rect2(Vector2.ZERO,size)
	draw_rect(box,Color("080f1c"))
	var tex=Rect2(project(NORTH),EXTENT*zoom)
	draw_texture_rect(preload("res://echo/map/atlas.png"),tex,false,Color("abbbce"))
	if enabled(1) and zoom>.19:chart.draw(self,project(app.ORIGIN),zoom,false)
	var view=Rect2(to_world(Vector2.ZERO),size/zoom)
	draw_set_transform(project(Vector2.ZERO),0,Vector2.ONE*zoom)
	if zoom>.34:geometry(roads,Color("d6c6a575"),clampf(zoom*1.2,.9,6.),view)
	if zoom>.68:geometry(houses,Color("e2d4c180"),clampf(zoom*.37,1.,2.8),view)
	draw_polyline(app.geo.route,GOLD,1.7/zoom,true)
	draw_set_transform(Vector2.ZERO)
	var p=project(app.byti.point("coop.latch") if app.rpg.inside() else app.point())
	var busy=[Rect2(p-Vector2(10,10),Vector2(20,20)),Rect2(0,0,50,42),Rect2(0,size.y-52,166,52)]
	var ways=app.byti.ways
	for i in (ways.stones.size() if enabled(3) else 0):
		var pt=project(ways.stones[i].p)
		if not box.has_point(pt):continue
		if pt.distance_to(p)<14:
			var start=pt
			pt+=Vector2(-19,-18)
			draw_line(start,pt,GOLD,1.3,true)
		var dot=Rect2(pt-Vector2(11,11),Vector2(22,22))
		busy.append(dot)
		hits.append([dot,{"station":i}])
		draw_circle(pt,10.,Color("16142d"))
		draw_circle(pt,10.,GOLD,false,1.5,true)
		draw_string(font,pt+Vector2(-10,4),str(i+1),HORIZONTAL_ALIGNMENT_CENTER,20,12,GOLD)
	var current=app.tracker.quest(app.tracker.focus)
	var pin=Vector2.INF
	if current and (enabled(3) if app.tracker.focus=="stone" else enabled(1) if app.tracker.focus in ["mark","field"] else enabled(2) if app.tracker.focus=="site" else enabled(0)):
		pin=current[3]+(app.ORIGIN if current[2] else Vector2.ZERO)
		label_point({"name":current[1].left(33),"at":[pin.x,pin.y],"zoom":0.01,"kind":"active"},busy,box)
		draw_circle(project(pin),13,Color("79c9ff"),false,1.85,true)
	for row in app.rpg.atlas.points:
		if row.priority<90:break
		label_point(row,busy,box)
	for row in features:
		if (row.kind=="task" or row.has("field")) and selected_route(row) and point(row)==pin:continue
		if row.get("done",false) and enabled(1) and app.rpg.paths.visits.stage(row.get("quest",""))==2:continue
		label_point(row,busy,box)
	for row in app.rpg.atlas.points:
		if row.priority<90:label_point(row,busy,box)
	draw_circle(p,8,CYAN,false,2.,true)
	draw_circle(p,4,Color.WHITE)
	var m=10.**floorf(log(128./zoom)/log(10.))
	if m*zoom<56:m*=2.
	draw_line(Vector2(17,size.y-13),Vector2(17+m*zoom,size.y-13),IVORY,2.)
	draw_string(font,Vector2(16,size.y-21),str(roundi(m))+" m",HORIZONTAL_ALIGNMENT_LEFT,-1,14,IVORY)
	draw_string(font,Vector2(16,28),"↑ S",HORIZONTAL_ALIGNMENT_LEFT,-1,16,IVORY)
