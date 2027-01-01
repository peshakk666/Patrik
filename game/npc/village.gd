extends Node3D
const Population=preload("res://npc/population.gd")
const Person=preload("res://npc/person.gd")
const Menu=preload("res://npc/menu.gd")
const SAVE="user://zernov-v9-1.save"
const Definitions=preload("res://npc/definitions.gd")
var definitions:=Definitions.new()
var editor
var editor_entry := preload("res://npc/editor_entry.gd").new()
var following:=""
var world
var options:Dictionary
var doors:Dictionary
var points:Array=[]
var graph:=AStar2D.new()
var exit_node:int
var people:Dictionary
var actors:Dictionary={}
var wallet:=0
var bag:Dictionary={}
var quests:Dictionary={}
var cooldown:Dictionary={}
var knocks:Dictionary={}
var speed:=1.0
var tick:=0.
var save_time:=0.
var minute:=-1
var menu
var speaker:=""
var notice_until:=0
var last_notice:=""
var message:=""
var blocked_save:=false
var save_path:=SAVE
var config_id:String
var work_doors:Array=[]
var public_door:String
var sound:=AudioStreamPlayer3D.new()

func json(path:String):
	return JSON.parse_string(FileAccess.get_file_as_string(path))

func setup(host,count:=-1,restore:=true):
	world=host
	options=json("res://npc/settings.json")
	var nav:Dictionary=json("res://npc/navigation.json")
	doors=nav.doors;exit_node=int(nav.exit)
	for p in nav.points:
		var v:=Vector2(p[0],p[1]);graph.add_point(points.size(),v);points.append(v)
	for e in nav.edges:graph.connect_points(int(e[0]),int(e[1]))
	# Append dry approach points after all legacy IDs. Do not renumber saved nodes.
	var changes:Dictionary=world.terrain.channel.data.get("nav",{})
	if changes.get("point_count",0)==points.size():
		for edge in changes.block:graph.disconnect_points(int(edge[0]),int(edge[1]))
		for link in changes.links:
			var start=int(link[0])
			for bend in link[2]:
				var id=points.size()
				points.append(Vector2(bend[0],bend[1]))
				graph.add_point(id,points[id])
				graph.connect_points(start,id)
				start=id
			graph.connect_points(start,int(link[1]))
			for door in doors.values():
				if door.node==link[0] or door.road==1391 and link[0]==3955 and door.node==3960:
					door.road=int(link[1])
	for d in doors:
		if doors[d].kind in ["commerceandservices","publicservices"]:work_doors.append(d)
	public_door=work_doors[0] if not work_doors.is_empty() else doors.keys()[0]
	var custom:Dictionary=json("res://custom/residents.json")
	for home in custom.get("households",{}):
		var household:Dictionary=custom.households[home]
		var members:Array=household.get("members",[]).duplicate()
		for i in range(members.size(),int(household.get("capacity",members.size()))):
			members.append("rodina-%s-%d"%[home,i+1])
		for id in members:
			if not custom.people.has(id):custom.people[id]={}
			if not custom.people[id].has("home"):custom.people[id].home=home
			custom.people[id].household_type=household.get("type","rodina")
	var n:int=int(options.count) if count<0 else count
	people=Population.generate(options,doors,custom.people,n,flat(world.player.position),points)
	if host.get("pilgrimage")==true:
		var roles=json("res://echo/story.json").villagers
		for i in roles.size():
			var id="obyv-%04d"%(i+1)
			if not people.has(id) or custom.people.has(id):continue
			people[id].nick=roles[i][0]
			people[id].description=roles[i][0]
			people[id].lines={"greeting":{"text":roles[i][1],"audio":""}}
			people[id].outfit=["4c6575","304c46","584467","8a6246","4e4256","655340","343345","807d99"][i]
		preload("res://npc/procession.gd").add(self,int(options.get("spirits",80)))
	config_id=str(options.seed)+"/"+str(n)+"/"+str(world.cfg.grid_id)+"/"+JSON.stringify(custom).sha256_text()
	decorate_entrances()
	save_path="user://village-"+config_id.sha256_text().left(16)+".save"
	add_child(sound)
	menu=Menu.new();add_child(menu);menu.setup(self)
	definitions.setup(self)
	apply_definitions({})
	if restore:load_game()
	add_child(editor_entry)
	editor_entry.setup(self)
	set_physics_process(true)

func apply_definitions(before:Dictionary):
	for id in people.keys():
		if not definitions.records.has(id):
			if speaker==id:finish()
			remove_actor(id);people.erase(id)
			if following==id:following=""
	for id in definitions.records:
		var d:Dictionary=definitions.records[id]
		var is_new:=not people.has(id)
		var prev:Dictionary=before.get(id,{})
		if is_new:
			people[id]={"id":id,"inventory":{"pohlednice":2},"money":380,"reputation":0,"memory":[],"state":"AT_HOME","place":d.home,"dest":d.home,"goal":"AT_HOME","route":[],"node":target_node(d.home),"xy":points[target_node(d.home)],"hold":0.0,"paid_day":-1,"stuck":0.0,"household_type":"domácnost","friend":id}
		var person:Dictionary=people[id]
		var moved:bool=person.get("home",d.home)!=d.home
		for k in d:
			if not prev.has(k) or prev[k]!=d[k]:
				person[k]=d[k].duplicate(true) if d[k] is Array or d[k] is Dictionary else d[k]
		if not prev.is_empty() and prev!=d:
			var visual:=false
			for k in ["sex","height","width","hair","outfit","style","clothing","footwear","skin","pants","shoes","face","hairstyle","beard","accessory","fabric"]:
				if prev.get(k)!=d[k]:visual=true;break
			if visual:remove_actor(id)
			var replan:=moved
			for k in ["work","locations","week","schedule_week","schedule_rest","offset","age","traits","relations"]:
				if prev.get(k)!=d[k]:replan=true;break
			if replan:
				if speaker==id:finish()
				if moved and person.place==prev.home:
					person.place=d.home;person.node=target_node(d.home);person.xy=points[person.node]
				person.goal="";person.route=[];person.hold=0.;person.state="WAITING";person.erase("called")
				plan(person)
	for p in people.values():
		p.household="dom-"+p.home;p.members=[]
		for other in people.values():
			if other.home==p.home:p.members.append(other.id)
		if not people.has(p.get("friend","")):p.friend=p.id
		for id in p.relations.keys():
			if not people.has(id):p.relations.erase(id)
			elif p.relations[id] in ["přátelství","partnerství","rodina"] and id!=p.id:p.friend=id
	for id in quests.keys():
		if not people.has(id) or not people.has(quests[id].target):quests.erase(id)
	minute=-1

func custom_slot(p:Dictionary,hour:float,day:int)->Dictionary:
	var key:=str(posmod(day-1,7))
	if not p.get("week",{}).has(key):return {}
	var minute_of_day:=posmod(floori(hour*60),1440)
	for slot in p.week[key]:
		var seed_value:=posmod(hash("%s/%s/%s"%[p.id,day,slot.start]),1000000)
		var delay:=seed_value%(int(slot.jitter)+1)
		if minute_of_day>=int(slot.start)+delay and minute_of_day<int(slot.end):
			var result:Dictionary=slot.duplicate()
			if (seed_value/127)%100>=int(slot.chance):result.action=slot.fallback;result.target=""
			return result
	return {"action":"AT_HOME","target":""}

func decorate_entrances():
	var brass:=StandardMaterial3D.new();brass.albedo_color=Color("#b3975e");brass.metallic=.55
	var plate:=BoxMesh.new();plate.size=Vector3(.09,.16,.045);plate.material=brass
	for id in doors:
		var d:Dictionary=doors[id]
		if not d.bell:continue
		var xy:=Vector2(d.door[0],d.door[1])
		var normal:Vector2=xy.direction_to(points[int(d.node)])
		var pos:=position_at(xy+normal*.235+Vector2(normal.y,-normal.x)*.71)
		pos.y=float(d.get("door_y",pos.y+1))+.12
		var button:=MeshInstance3D.new();button.mesh=plate;button.position=pos;button.rotation.y=atan2(normal.x,normal.y)
		button.visibility_range_end=155.;var house=world.layers.Budovy.get_node_or_null(str(id).replace(".","_"))
		if house:house.add_child(button)
		else:button.free()

func flat(p:Vector3)->Vector2:return Vector2(p.x,p.z)
func position_at(p:Vector2)->Vector3:
	var v:=Vector3(p.x,0,p.y);v.y=world.terrain.elevation(v);return v
func target_node(place:String)->int:return definitions.loc_node(place)
func full(p:Dictionary)->String:return p.first+" "+p.last
func schedule(p:Dictionary,hour:float,day:int)->String:
	var custom:=custom_slot(p,hour,day)
	if not custom.is_empty():return custom.action
	var at:=floori(hour*60)-int(p.offset)
	var slots:Array=p.schedule_rest if (day-1)%7>=5 or p.age>=67 else p.schedule_week
	var state:String=slots[-1][1]
	for slot in slots:
		if slot[0]<=posmod(at,1440):state=slot[1]
	return state
func plan(p:Dictionary):
	if p.hold>0 or speaker==p.id or p.get("called",false):return
	var goal:=schedule(p,world.weather.hours,world.weather.day)
	var dest:String=p.home
	match goal:
		"WORKING":dest=p.work
		"SHOPPING":dest=public_door
		"SOCIALIZING":dest=people[p.friend].home if p.traits["společenskost"]>.25 else p.home
		"WANDERING","PHOTO","EXERCISE","READ","GARDEN":dest=p.get("locations",{}).get("leisure",p.get("locations",{}).get("favorite",p.home))
	if goal=="WANDERING" and not p.id.begins_with("duch-") and not p.get("week",{}).has(str(posmod(world.weather.day-1,7))):
		var hobbies:=["WANDERING","GARDEN","READ","EXERCISE"]
		if p.traits["zvědavost"]>.35:hobbies.append("PHOTO")
		goal=hobbies[posmod(hash(p.id)+world.weather.day,hobbies.size())]
	if goal=="SOCIALIZING":dest=p.get("locations",{}).get("visit",p.get("locations",{}).get("meeting",dest))
	var slot:=custom_slot(p,world.weather.hours,world.weather.day)
	if slot.get("target","")!="":dest=slot.target
	if dest=="exit":dest=p.get("locations",{}).get("exit_point","exit")
	if p.state=="OFF_MAP" and p.place!=dest and p.get("locations",{}).has("entry_point"):
		p.node=target_node(p.locations.entry_point);p.xy=points[p.node]
		p.place=""
	if p.id.begins_with("duch-") and goal=="WANDERING" and slot.get("target","")=="" and not p.get("locations",{}).has("leisure") and not p.get("locations",{}).has("favorite") and p.place=="":
		dest=p.dest if p.goal=="WANDERING" and str(p.dest).begins_with("@") else "@"+str(p.node)
	if p.goal==goal and p.dest==dest and p.state!="WAITING":return
	p.goal=goal;p.dest=dest
	var end:=target_node(dest)
	if goal=="WANDERING" and slot.get("target","")=="" and doors.has(dest):end=int(doors[dest].road)
	if p.place==dest and goal not in ["WANDERING","PHOTO","EXERCISE","READ","GARDEN"]:
		arrive(p);return
	var route:=graph.get_id_path(p.node,end)
	var avoid:int=p.get("blocked_edge",-1)
	if avoid>=0 and graph.are_points_connected(p.node,avoid) and avoid!=end:
		graph.disconnect_points(p.node,avoid)
		var alternate:=graph.get_id_path(p.node,end,true)
		graph.connect_points(p.node,avoid)
		if not alternate.is_empty() and alternate[-1]==end:route=alternate
	p.blocked_edge=-1
	if route.is_empty():
		p.nav_error="Cíl je nedosažitelný.";p.state="WAITING";p.hold=12.;return
	p.route=Array(route);p.place="";p.state="GOING_TO_WORK" if goal=="WORKING" else ("GOING_HOME" if goal in ["AT_HOME","SLEEPING"] else ("RUNNING" if p.traits["pracovitost"]>.9 else "WALKING"))
	p.hold=.55

func arrive(p:Dictionary):
	p.route=[]
	if p.get("called",false):
		p.erase("called");p.goal="";p.place="";p.hold=0.
		if flat(world.player.position).distance_to(p.xy)<4.5 and actors.has(p.id) and speaker=="":
			talk(p.id)
		else:p.state="WAITING";plan(p)
		return
	p.state="OFF_MAP" if (p.dest=="exit" or (p.goal=="WORKING" and p.work=="exit" and p.dest==p.get("locations",{}).get("exit_point","exit"))) else p.goal
	p.place="" if p.state!="OFF_MAP" and (p.goal in ["WANDERING","READ","GARDEN","PHOTO","EXERCISE"] or str(p.dest).begins_with("@")) else p.dest
	if p.goal=="WORKING" and p.paid_day!=world.weather.day:
		p.money+=140;p.paid_day=world.weather.day
	if p.place!="":remove_actor(p.id)
	elif p.state=="WANDERING":p.state="IDLE";p.hold=5.+float(p.offset+24)*.16

func remove_actor(id:String):
	if actors.has(id):
		var body=actors[id];actors.erase(id);body.collision_layer=0;body.hide();body.queue_free()

func space_free(p:Dictionary,xy:Vector2)->bool:
	var test:=PhysicsShapeQueryParameters3D.new()
	var shape:=CapsuleShape3D.new();shape.radius=.27;shape.height=p.height-.16
	test.shape=shape;test.transform=Transform3D(Basis.IDENTITY,position_at(xy)+Vector3.UP*(p.height*.5+.14))
	test.collision_mask=1|2|4|8
	return get_world_3d().direct_space_state.intersect_shape(test,1).is_empty()

func materialize(p:Dictionary):
	if actors.has(p.id):return
	var body:=CharacterBody3D.new()
	body.collision_layer=8;body.collision_mask=1|2|4|8
	if p.id.begins_with("duch-"):
		body.collision_layer=32;body.collision_mask=1|4
	body.floor_snap_length=.45
	var shape:=CollisionShape3D.new();var cap:=CapsuleShape3D.new()
	cap.height=p.height;cap.radius=.27;shape.shape=cap;body.add_child(shape)
	var model=preload("res://echo/spirit.gd").new() if p.id.begins_with("duch-") else Person.new();model.name="Model";model.profile=p;body.add_child(model)
	add_child(body);actors[p.id]=body
	body.position=position_at(p.xy)+Vector3.UP*(p.height*.5+.04)

func walk(p:Dictionary,dt:float,active:bool):
	var current:Vector2=p.xy
	var distance:=3.1 if p.state=="RUNNING" else 1.38
	var moving:bool=p.hold<=0 and not p.route.is_empty()
	var target:Vector2=points[p.route[0]] if moving else current
	if active and p.get("called",false) and current.distance_to(points[target_node(p.home)])<2.1 and current.distance_to(flat(world.player.position))<2.8:
		var ray:=PhysicsRayQueryParameters3D.create(actors[p.id].position,world.player.position,1)
		if get_world_3d().direct_space_state.intersect_ray(ray).is_empty():
			p.route=[];arrive(p);return
	if moving and current.distance_to(target)<.24:
		p.node=int(p.route.pop_front())
		if p.route.is_empty():
			p.state="RETURNING_HOME";p.hold=.65
			return
		target=points[p.route[0]]
	var dir:=current.direction_to(target) if moving else Vector2.ZERO
	if active:
		var body:CharacterBody3D=actors[p.id]
		var desired:=Vector3(dir.x,0,dir.y)*minf(distance,current.distance_to(target)/maxf(dt,.001))
		if p.stuck>1.0:desired=desired.rotated(Vector3.UP,.7 if hash(p.id)%2==0 else -.7)
		var actual:=Vector3.ZERO
		# A stationary spirit does not collide with actors. Keep its capsule
		# registered, pose and schedule live. Recheck support in staggered
		# intervals, or immediately when its route resumes.
		var resting:bool=not moving and p.id.begins_with("duch-") and body.is_on_floor() and body.get_platform_velocity().is_zero_approx()
		if resting and (Engine.get_physics_frames()+body.get_instance_id())%12!=0:
			body.velocity=Vector3.ZERO
		else:
			body.velocity.x=desired.x
			body.velocity.z=desired.z
			body.velocity.y=maxf(-15,body.velocity.y-18*dt)
			body.move_and_slide()
			p.xy=flat(body.position)
			var floor_y:float=world.terrain.elevation(body.position)+p.height*.5
			if body.position.y<floor_y-.35:body.position.y=floor_y
			actual=body.get_real_velocity()
			actual.y=0
		var model=body.get_node("Model")
		if p.id.begins_with("duch-"):
			# Yield on the path while the player passes. Keep the route unchanged.
			var separation:=current-flat(world.player.position)
			var space:=separation.length()
			var away:=separation.normalized() if space>.09 else Vector2.RIGHT
			var shift:=away*maxf(0.,1.24-space)
			model.position=model.position.lerp(Vector3(shift.x,0.,shift.y),1.-exp(-dt*13.))
			if not moving and space<6.:actual=Vector3(-away.x,0,-away.y)*.19
		model.pose(actual.normalized(),actual.length(),p.state,dt)
		if p.state=="TALKING":
			var facing:Vector3=body.position.direction_to(world.player.position)
			model.rotation.y=lerp_angle(model.rotation.y,atan2(-facing.x,-facing.z),minf(1,dt*10))
		elif p.state=="RETURNING_HOME" and doors.has(p.dest):
			var door:Array=doors[p.dest].door
			model.rotation.y=atan2(p.xy.x-door[0],p.xy.y-door[1])
		if p.state=="IDLE" and body.position.distance_to(world.player.position)<1.25 and world.player.velocity.length()>2:
			p.state="REACTING";p.hold=1.2
		p.stuck=p.stuck+dt if moving and actual.length()<.22 else maxf(0,p.stuck-dt*.3)
		if p.stuck>4:
			p.erase("called")
			p.nav_error="Překážka na trase, hledá se obchůzka."
			p.blocked_edge=int(p.route[0]) if not p.route.is_empty() else -1
			p.stuck=0.;p.state="WAITING";p.hold=2.;p.route=[]
	elif moving:
		var budget:=distance*dt
		if flat(world.player.position).distance_to(current)>options.far+25:
			budget*=float(options.get("remote_pace",9))*speed
		while budget>0 and not p.route.is_empty():
			var to:Vector2=points[p.route[0]]
			var length:float=p.xy.distance_to(to)
			if length>budget:
				p.xy=p.xy.move_toward(to,budget)
				break
			p.xy=to;budget-=length;p.node=int(p.route.pop_front())
		if p.route.is_empty():p.state="RETURNING_HOME";p.hold=.65

func _physics_process(dt:float):
	if world==null:return
	var here:=flat(world.player.position)
	tick+=dt;save_time+=dt
	var slow:=tick>=.5
	var now:int=floori(world.weather.hours*60)+world.weather.day*1440
	if speed>1:world.weather.hours+=dt*(speed-1)*24./1080.;world.weather.roll_day()
	for p in people.values():
		if p.state=="TALKING" and speaker==p.id and (not actors.has(p.id) or here.distance_to(p.xy)>4.5):finish()
		var old:float=p.hold
		p.hold=maxf(0,p.hold-dt)
		if p.state=="ANSWERING_DOOR" and p.hold==0 and not p.get("called",false):
			answer(p)
		if p.state=="RETURNING_HOME" and p.hold==0 and p.route.is_empty():arrive(p)
		if p.state=="REACTING" and p.hold==0:p.state="IDLE";p.hold=.5
		if p.state=="IDLE" and old>0 and p.hold==0 and p.goal=="WANDERING":
			var road:int=doors[p.dest].road if doors.has(p.dest) else target_node(p.dest)
			var next:int=road
			if p.node==road:
				var links:=graph.get_point_connections(road)
				if not links.is_empty():
					next=links[posmod(hash(p.id)+now,links.size())]
					if p.id.begins_with("duch-"):
						var path=[road]
						for j in 3:
							var candidates=graph.get_point_connections(path[-1])
							if candidates.is_empty():break
							var index=posmod(hash(p.id)+now+j,candidates.size())
							var n=candidates[index]
							if n in path:n=candidates[(index+1)%candidates.size()]
							if n in path or points[n].distance_to(points[road])>15:break
							path.append(n)
						next=path[-1]
			p.route=Array(graph.get_id_path(p.node,next));p.state="WANDERING"
		if minute!=now or (old>0 and p.hold==0 and p.state=="WAITING"):plan(p)
		if p.place!="":continue
		var dist:=here.distance_squared_to(p.xy)
		if following!="" and people.has(following):dist=minf(dist,people[following].xy.distance_squared_to(p.xy))
		if actors.has(p.id) and dist>options.far**2:remove_actor(p.id)
		elif not actors.has(p.id) and dist<options.near**2:
			if p.get("spawn_retry",0.)>0:
				p.spawn_retry-=dt
				continue
			if not space_free(p,p.xy):
				p.spawn_retry=.75
				continue
			materialize(p)
		if actors.has(p.id):walk(p,dt,true)
		elif slow:walk(p,tick,false)
	if slow:
		if last_notice!=message:
			notice_until=Time.get_ticks_msec()+3600;last_notice=message
		elif Time.get_ticks_msec()>notice_until:message="";last_notice=""
		tick=0.;menu.refresh()
		for q in quests.values():
			if q.stage=="active" and q.action=="visit" and here.distance_to(points[target_node(q.get("location",people[q.target].home))])<4:q.stage="return"
	if save_time>=45:save_time=0.;save_game()
	minute=now

func entrance_near()->String:
	var here:=flat(world.player.position)
	var best:=3.25;var result:=""
	for id in doors:
		var d:=here.distance_to(points[target_node(id)])
		if d<best:result=id;best=d
	return result
func neighbor_near()->String:
	var result=""
	var best=3.1
	for id in actors:
		var d=actors[id].position.distance_to(world.player.position)
		if d<best:
			result=id
			best=d
	return result
func knock(home:String,bell:bool):
	if home=="" or entrance_near()!=home:return
	if bell and not doors[home].bell:return
	var now:=Time.get_ticks_msec()
	if now<int(cooldown.get(home,0)):message="Chvíli počkejte.";return
	var history_key:=home+"/"+str(world.weather.day)
	cooldown[home]=now+4000;knocks[history_key]=int(knocks.get(history_key,0))+1
	if not world.weather.muted:
		sound.position=position_at(points[target_node(home)])+Vector3.UP
		sound.stream=load("res://npc/bell.wav" if bell else "res://npc/knock.wav");sound.play()
	message="Nikdo neodpovídá."
	for p in people.values():
		if p.place!=home or p.home!=home:continue
		if p.state=="SLEEPING":
			if p.get("lines",{}).has("night"):message=say(p,"night","Nikdo neodpovídá.")
			continue
		if p.state not in ["AT_HOME","SOCIALIZING"]:continue
		if knocks[history_key]>2+p.traits["trpělivost"]*4+p.affinity*.15+p.reputation*.2+float(p.traits["přátelskost"]):message=say(p,"repeat","Dnes už si nepřeje být rušen.");return
		p.state="ANSWERING_DOOR";p.hold=1.35;message=say(p,"night" if world.weather.hours<6 or world.weather.hours>=22 else "knock","Za dveřmi jsou slyšet kroky.");return
	var nearest={}
	var limit:=float(options.get("hearing_radius",38))
	for p in people.values():
		if p.home!=home or p.place!="" or p.state in ["TALKING","ANSWERING_DOOR"] or p.get("called",false):continue
		if custom_slot(p,world.weather.hours,world.weather.day).get("priority",0)>=80:continue
		var distance:float=p.xy.distance_to(points[target_node(home)])
		if distance<limit and not graph.get_id_path(p.node,target_node(home)).is_empty():
			nearest=p;limit=distance
	if not nearest.is_empty():
		var p:Dictionary=nearest
		if knocks[history_key]>2+p.traits["trpělivost"]*4:
			message=say(p,"repeat","Obyvatel už na další klepání nereaguje.");return
		var route:=route_from_current(p,target_node(home))
		if route.is_empty():return
		p.called=true;p.goal="ANSWERING_DOOR";p.dest=home
		p.route=route;p.state="WALKING";p.hold=0.
		message=say(p,"knock","Někdo zvenku volá: „Už jdu!“")

func route_from_current(p:Dictionary,end:int)->Array:
	var starts:=[p.node]
	if not p.route.is_empty() and graph.are_points_connected(p.node,int(p.route[0])):starts.append(p.route[0])
	var best:=[];var shortest:=INF
	for start in starts:
		var candidate:=graph.get_id_path(start,end)
		if candidate.is_empty():continue
		var cost:float=p.xy.distance_to(points[start])
		for i in range(1,candidate.size()):cost+=points[candidate[i-1]].distance_to(points[candidate[i]])
		if cost<shortest:best=Array(candidate);shortest=cost
	return best

func say(p:Dictionary,event:String,fallback:String)->String:
	var line:Dictionary=p.get("lines",{}).get(event,{})
	var path:String=line.get("audio","")
	if world.pilgrimage and not world.weather.muted:
		var message:String=str(line.get("text",fallback)) if line.get("text","")!="" else fallback
		return str(world.get_parent().voice.subtitle(message,path)).format(p)
	if path!="" and not world.weather.muted:
		var stream:AudioStream
		if path.begins_with("res://") and ResourceLoader.exists(path):stream=load(path) as AudioStream
		elif FileAccess.file_exists(path):
			match path.get_extension().to_lower():
				"wav":stream=AudioStreamWAV.load_from_file(path)
				"ogg":stream=AudioStreamOggVorbis.load_from_file(path)
				"mp3":stream=AudioStreamMP3.load_from_file(path)
		if stream:sound.position=position_at(p.xy);sound.stream=stream;sound.play()
	return str(line.get("text",fallback)).format(p) if line.get("text","")!="" else fallback

func answer(p:Dictionary):
	var front:Vector2=points[target_node(p.home)]
	if flat(world.player.position).distance_to(front)>4:p.state="AT_HOME";return
	var route:=graph.get_point_connections(target_node(p.home))
	var safe:=false
	for next in route:
		for distance in [.0,.65,1.25,1.8]:
			var xy:=front.move_toward(points[next],distance)
			var pos:Vector3=position_at(xy)+Vector3.UP*(p.height*.5+.1)
			var test:=PhysicsShapeQueryParameters3D.new()
			var shape:=CapsuleShape3D.new();shape.radius=.29;shape.height=p.height-.12
			test.shape=shape;test.transform=Transform3D(Basis.IDENTITY,pos);test.collision_mask=1|2|4|8
			if get_world_3d().direct_space_state.intersect_shape(test,1).is_empty():
				p.xy=xy;safe=true;break
		if safe:break
	if not safe:p.state="AT_HOME";message="Ustupte prosím ode dveří.";return
	p.place="";materialize(p);talk(p.id)

func talk(id:String,event:="greeting"):
	if not people.has(id) or not actors.has(id):return
	var p:Dictionary=people[id]
	if p.affinity < -15-15*p.traits["důvěra"]-10*p.traits["přátelskost"]+10*p.traits["agresivita"]:
		message=say(p,"refusal","Dnes si nepřeji mluvit.");menu.close();p.state="WAITING";p.hold=1.;return
	speaker=id;p.state="TALKING";p.hold=99999.
	p.memory.append({"day":world.weather.day,"event":"rozhovor"});if p.memory.size()>24:p.memory.pop_front()
	for q in quests.values():
		if q.target==id and q.stage=="active":
			if q.action in ["message","talk","return"]:q.stage="return"
			if q.action=="delivery" and bag.get(q.item,0)>0:
				bag[q.item]-=1;p.inventory[q.item]=p.inventory.get(q.item,0)+1;q.stage="return"
			if q.action=="pickup" and p.inventory.get(q.item,0)>0:
				p.inventory[q.item]-=1;bag[q.item]=int(bag.get(q.item,0))+1;q.stage="return"
	menu.conversation(event)
func finish():
	if speaker!="":
		var p:Dictionary=people[speaker];speaker="";p.hold=0.;p.state="WAITING";plan(p)
	menu.close()
func save_game():
	if blocked_save or definitions.read_only:return false
	var f:=FileAccess.open(save_path+".tmp",FileAccess.WRITE)
	if not f:return false
	f.store_var({"version":2,"definitions":definitions.records,"config":config_id,"people":people,"hour":world.weather.hours,"day":world.weather.day,"season":world.weather.season,"weather":world.weather.weather,"money":wallet,"bag":bag,"quests":quests,"knocks":knocks})
	f.flush();f.close()
	return DirAccess.rename_absolute(save_path+".tmp",save_path)==OK
func load_game():
	if not FileAccess.file_exists(save_path):return false
	var f:=FileAccess.open(save_path,FileAccess.READ)
	var data=f.get_var(false) if f else null
	if not data is Dictionary or not data.has_all(["version","config","people","hour","day","money","bag","quests","knocks"]) or data.get("version") not in [1,2] or data.get("config")!=config_id or not data.get("people") is Dictionary:
		blocked_save=true;message="Uložení patří jiné verzi či konfiguraci.";return false
	if not data.bag is Dictionary or not data.quests is Dictionary or (data.version==2 and not data.get("definitions") is Dictionary):
		blocked_save=true;return false
	for p in data.people.values():
		if not p is Dictionary or not p.has_all(["id","home","xy","node","state","place","hold","dest","goal","route","money","inventory","affinity","reputation","memory","paid_day","stuck","members","friend"]) or not doors.has(p.home) or not p.xy is Vector2 or not graph.has_point(p.node):
			blocked_save=true;return false
	for id in actors.keys():remove_actor(id)
	var previous:Dictionary=data.get("definitions",definitions.base).duplicate(true)
	for id in definitions.records:
		if data.people.has(id):
			var merged:Dictionary=people[id].duplicate(true)
			merged.merge(data.people[id],true)
			people[id]=merged
		else:previous.erase(id)
	wallet=data.money;bag=data.bag;quests=data.quests;knocks=data.knocks
	world.weather.hours=data.hour;world.weather.day=data.day
	world.weather.season=int(data.get("season",world.weather.season));world.weather.weather=int(data.get("weather",world.weather.weather));world.weather.apply_environment()
	apply_definitions(previous)
	for p in people.values():
		if p.state=="TALKING":p.state="WAITING";p.hold=.1
		var prev=int(p.node)
		for next in p.route:
			if int(next)!=prev and (not graph.has_point(int(next)) or not graph.are_points_connected(prev,int(next))):
				p.route=[]
				p.state="WAITING"
				p.hold=.1
				break
			prev=int(next)
		p.xy=world.terrain.channel.restore(p.xy)
	return true
