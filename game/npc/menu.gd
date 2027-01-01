extends CanvasLayer
var sim
var panel:=PanelContainer.new()
var box:=VBoxContainer.new()
var prompt:=Label.new()
var body:Label
var dialog:Dictionary
var selected:=""
var debug_menu:=false
var roster:ItemList
var summary:Label
var mode_before:=Input.MOUSE_MODE_VISIBLE
var overlay:MeshInstance3D
func setup(v):
	sim=v;dialog=v.json("res://npc/dialogs.json")
	layer=10;add_child(prompt);prompt.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	prompt.offset_top=-62;prompt.offset_left=-160
	prompt.add_theme_color_override("font_shadow_color",Color.BLACK)
	prompt.add_theme_constant_override("shadow_offset_x",2)
	add_child(panel);panel.position=Vector2(24,130);panel.add_child(box);panel.hide()
	if v.world.pilgrimage:
		var frame:=StyleBoxFlat.new()
		frame.bg_color=Color("101728f5")
		frame.border_color=Color("e8b967")
		frame.border_width_left=3
		frame.set_content_margin_all(15)
		panel.add_theme_stylebox_override("panel",frame)
func begin(title:String):
	if not panel.visible:mode_before=Input.mouse_mode
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	panel.show()
	for n in box.get_children():box.remove_child(n);n.queue_free()
	body=Label.new();body.text=title;box.add_child(body)
	if sim.world.pilgrimage:
		body.add_theme_color_override("font_color",Color("edc989"))
		body.add_theme_font_size_override("font_size",19)
func button(label:String,action:Callable,parent:Control=box):
	var b:=Button.new();b.text=label;parent.add_child(b);b.pressed.connect(action)
func close():
	if sim.world.pilgrimage:sim.world.get_parent().voice.stop()
	panel.hide();debug_menu=false;Input.mouse_mode=mode_before
	if is_instance_valid(overlay):overlay.queue_free();overlay=null
func refresh():
	if sim.editor and (sim.editor.panel.visible or is_instance_valid(sim.editor.picker)):
		prompt.text="";return
	if sim.world.car!=null or sim.world.free or sim.world.map_ui.expanded or sim.world.target.visible:prompt.text="";return
	if debug_menu:
		if is_instance_valid(summary):summary.text="%d venku v okolí / %d obyvatel  ·  %d FPS"%[sim.actors.size(),sim.people.size(),Engine.get_frames_per_second()]
		return
	prompt.text=sim.message if sim.message!="" else ("E · Oslovit" if sim.neighbor_near()!="" else ("E · Vchod" if sim.entrance_near()!="" else ""))
func interact():
	var id:String=sim.neighbor_near()
	var home:String=sim.entrance_near()
	if id=="" and home=="":return false
	begin("U vchodu" if home!="" else "Na návsi")
	if id!="":button("Oslovit · "+sim.full(sim.people[id]),func():sim.talk(id,"meeting" if sim.people[id].lines.has("meeting") else "greeting"))
	if home!="":
		button("Zaklepat",func():close();sim.knock(home,false))
		if sim.doors[home].bell:button("Zazvonit",func():close();sim.knock(home,true))
	button("Zpět",close)
	return true
func conversation(event:="greeting"):
	var p:Dictionary=sim.people[sim.speaker]
	begin(sim.full(p)+"  ·  "+str(p.job))
	var line:=Label.new();box.add_child(line)
	if sim.world.pilgrimage:
		line.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		line.custom_minimum_size.x=442
	var welcome:String=dialog.familiar if p.memory.size()>1 else dialog.greeting
	if p.traits["humor"]>.8 and p.memory.size()>1:welcome="Zase vy! Takhle často tu nejezdí ani autobus."
	line.text=sim.say(p,event,welcome)
	for node in p.get("nodes",[]):
		if p.affinity>=node.affinity:
			button(node.title,func():custom_node(p,node))
	for topic in dialog.topics:
		button(topic,func():
			var source:String=dialog.topics[topic]
			if sim.world.pilgrimage:source=sim.world.get_parent().voice.subtitle(source)
			line.text=source.format({"first":p.first,"last":p.last,"nick":p.nick,"friend":sim.full(sim.people[p.friend]),"weather":sim.world.weather.status()})
			p.affinity=mini(20,p.affinity+1))
	for branch in dialog.get("branches",[]):
		var c:Dictionary=branch.get("conditions",{})
		if p.affinity>=c.get("min_affinity",-100) and p.reputation>=c.get("min_reputation",-100) and sim.world.weather.hours>=c.get("after",0) and sim.world.weather.hours<c.get("before",24) and p.state==c.get("state",p.state):
			button(branch.label,func():branch_page(p,branch))
	for member in p.members:
		var other:Dictionary=sim.people[member]
		if member!=p.id and sim.entrance_near()==p.home and other.place==p.home and other.state=="AT_HOME":
			button("Zavolat · "+sim.full(other),func():sim.finish();other.state="ANSWERING_DOOR";other.hold=1.5)
	var q:Dictionary=sim.quests.get(p.id,{})
	if not p.get("tasks",[]).is_empty() and (q.is_empty() or q.stage=="done"):
		for task in p.tasks:
			if task.key in p.get("completed_tasks",[]) or task.min_affinity>p.affinity:continue
			if task.requires!="" and task.requires not in p.get("completed_tasks",[]):continue
			if task.reward>p.money or (task.action=="delivery" and p.inventory.get(task.item,0)<1):continue
			button(task.name,func():take_task(p,task))
	if q.is_empty() and p.get("tasks",[]).is_empty() and (p.traits["ochota"]>.15 or p.affinity>=2):
		button("Mohu vám pomoci?",func():
			var task:Dictionary=dialog.tasks[posmod(hash(p.id),dialog.tasks.size())].duplicate(true)
			task.target=p.friend;take_task(p,task))
	elif not q.is_empty():
		var quest:=Label.new();box.add_child(quest);quest.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;quest.custom_minimum_size.x=300
		quest.text=q.request.format({"friend":sim.full(sim.people[q.target])}) if q.stage=="active" else ("Hotovo." if q.stage=="done" else "Úkol splněn. Můžete převzít odměnu.")
		if q.stage=="return":
			button("Předat a převzít %d Kč"%q.reward,func():
				if q.stage!="return":return
				if q.action=="pickup":
					if sim.bag.get(q.item,0)<1:line.text=sim.say(p,"failure","Chybí vám požadovaný předmět.");return
					sim.bag[q.item]-=1;p.inventory[q.item]=p.inventory.get(q.item,0)+1
				var pay:int=q.get("reserved_reward",mini(p.money,q.reward))
				if not q.has("reserved_reward"):p.money-=pay
				sim.wallet+=pay;q.stage="done";p.reputation+=1;p.affinity+=2
				if q.has("key"):
					if not p.has("completed_tasks"):p.completed_tasks=[]
					p.completed_tasks.append(q.key)
				conversation("success"))
		elif q.stage=="active":button("Zatím se mi to nepodařilo",func():line.text=sim.say(p,"failure","Zkuste to zase později."))
	button("Na shledanou",func():sim.message=sim.say(p,"goodbye","Na shledanou.");sim.finish())

func take_task(p:Dictionary,source:Dictionary):
	var q:Dictionary=source.duplicate(true)
	if q.has("key") and q.reward>p.money:return
	if q.action=="delivery":
		if p.inventory.get(q.item,0)<1:return
		p.inventory[q.item]-=1;sim.bag[q.item]=sim.bag.get(q.item,0)+1
	if q.has("key"):q.reserved_reward=q.reward;p.money-=q.reward
	if q.action=="return":q.target=p.id
	q.stage="active";sim.quests[p.id]=q;conversation("offer")

func spoken(line:String,p:Dictionary)->String:
	if sim.world.pilgrimage:line=sim.world.get_parent().voice.subtitle(line)
	return line.format(p)

func custom_node(p:Dictionary,node:Dictionary):
	begin(sim.full(p))
	var speech:=Label.new();speech.text=spoken(node.text,p);speech.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;speech.custom_minimum_size.x=320;box.add_child(speech)
	for answer in node.answers:
		if answer.next=="":
			button(answer.label,func():sim.message=sim.say(p,"goodbye","Na shledanou.");sim.finish())
		else:
			for next in p.nodes:
				if next.key==answer.next and p.affinity>=next.affinity:
					button(answer.label,func():custom_node(p,next));break
	button("Jiné téma",conversation)

func dev():
	debug_menu=true;begin("Obyvatelé · vývojářský režim")
	summary=Label.new();box.add_child(summary)
	var search:=LineEdit.new();search.placeholder_text="Hledat podle jména nebo domu";box.add_child(search)
	roster=ItemList.new();roster.custom_minimum_size=Vector2(490,140);box.add_child(roster)
	var fill:=func(query:String):
		roster.clear()
		for p in sim.people.values():
			var text:String="%s  ·  %s  ·  %s"%[sim.full(p),p.home,p.state]
			if text.to_lower().contains(query.to_lower()):
				var i:=roster.add_item(text);roster.set_item_metadata(i,p.id)
	fill.call("");search.text_changed.connect(fill)
	var info:=Label.new();box.add_child(info)
	roster.item_selected.connect(func(i):
		selected=roster.get_item_metadata(i)
		var p:Dictionary=sim.people[selected]
		info.text="%s · %.1f, %.1f m · %d bodů trasy"%[p.id,p.xy.x,p.xy.y,p.route.size()])
	var row:=HBoxContainer.new();box.add_child(row)
	if not sim.world.pilgrimage:
		button("K obyvateli",func():
			if selected!="":
				var p:Dictionary=sim.people[selected]
				sim.world.teleport_local(p.xy+Vector2(1.6,0));close(),row)
	button("Trasa / síť",draw_routes,row)
	button("Čas +3 h",func():sim.world.weather.skip_time(),row)
	button("Rychlost ×1/×30",func():sim.speed=30 if sim.speed==1 else 1,row)
	button("Uložit",func():info.text="Uloženo." if sim.save_game() else "Soubor nelze zapsat.",row)
	var tests:=HBoxContainer.new();box.add_child(tests)
	button("Kolizní tvary",draw_collisions,tests)
	button("Zaklepat u vchodu",func():close();sim.knock(sim.entrance_near(),false),tests)
	button("Oslovit v dosahu",func():
		var id:String=sim.neighbor_near()
		if id!="":close();sim.talk(id),tests)
	button("Zavřít",close,row)
	refresh()

func draw_routes():
	if is_instance_valid(overlay):overlay.queue_free();overlay=null;return
	var mesh:=ImmediateMesh.new()
	var mat:=StandardMaterial3D.new();mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED;mat.vertex_color_use_as_albedo=true
	mesh.surface_begin(Mesh.PRIMITIVE_LINES,mat)
	var origin:Vector2=sim.flat(sim.world.player.position)
	for i in sim.points.size():
		if origin.distance_squared_to(sim.points[i])>180*180:continue
		for j in sim.graph.get_point_connections(i):
			if j<=i:continue
			for k in [i,j]:
				mesh.surface_set_color(Color.SKY_BLUE);mesh.surface_add_vertex(sim.position_at(sim.points[k])+Vector3.UP*.28)
	if selected!="":
		var p:Dictionary=sim.people[selected];var prev:Vector2=p.xy
		for k in p.route:
			for xy in [prev,sim.points[k]]:
				mesh.surface_set_color(Color.GOLD);mesh.surface_add_vertex(sim.position_at(xy)+Vector3.UP*.35)
			prev=sim.points[k]
	mesh.surface_end();overlay=MeshInstance3D.new();overlay.mesh=mesh;sim.add_child(overlay)

func draw_collisions():
	if is_instance_valid(overlay):overlay.queue_free();overlay=null;return
	overlay=MeshInstance3D.new();sim.add_child(overlay)
	var mat:=StandardMaterial3D.new();mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED;mat.albedo_color=Color.CORAL
	var center:Vector3=sim.world.player.position
	var area:=PhysicsShapeQueryParameters3D.new()
	var bubble:=SphereShape3D.new();bubble.radius=14;area.shape=bubble;area.transform=Transform3D(Basis.IDENTITY,center)
	for hit in sim.get_world_3d().direct_space_state.intersect_shape(area,100):
		var object:CollisionObject3D=hit.collider
		var owner_id:=object.shape_find_owner(hit.shape)
		# Trunks use shape owners directly. Only draw the intersected shape.
		for index in object.shape_owner_get_shape_count(owner_id):
			if object.shape_owner_get_shape_index(owner_id,index)!=hit.shape:continue
			var shape:=object.shape_owner_get_shape(owner_id,index)
			if not shape:continue
			var line:=MeshInstance3D.new()
			line.mesh=shape.get_debug_mesh()
			line.material_override=mat
			overlay.add_child(line)
			line.global_transform=object.global_transform*object.shape_owner_get_transform(owner_id)

func branch_page(p:Dictionary,branch:Dictionary):
	begin(sim.full(p))
	var speech:=Label.new();speech.text=spoken(branch.text,p);box.add_child(speech)
	for response in branch.answers:
		button(response.label,func():
			if response.get("exit",false):sim.finish()
			else:speech.text=spoken(response.text,p))
	button("Jiné téma",conversation)
