extends Node3D
const DIRECTORY="res://generated/"
var terrain=preload("res://terrain.gd").new()
var objects=preload("res://objects.gd").new()
var grove=preload("res://lany/grove.gd").new()
var river=preload("res://lany/river.gd").new()
var avatar
var help:=false
var player:=CharacterBody3D.new()
var camera:=Camera3D.new()
var hud:=Label.new()
var target:=LineEdit.new()
var layers:={}
var cfg:Dictionary
var yaw:=PI/4
var free:=false
var focus:=Vector3.ZERO
var sun:=DirectionalLight3D.new()
var residents=preload("res://npc/village.gd").new()
var loaded:=false
var pilgrimage:=false
var hint:=""
var weather=preload("res://weather.gd").new()
var map_ui=preload("res://map_ui.gd").new()
var camera_mode:=0
var pitch:=.25
var iso_pitch:=.66
var camera_clearance:=0.0
var smoothed_distance:=0.0
var camera_orbit_delay:=0.0
var walk_camera_mode:=0
var walk_yaw:=0.0
var walk_pitch:=.25
var car_distance:=7.8
var zoom:=32.0
var third_distance:=6.0
var fauna=preload("res://fauna.gd").new()
const Vehicle=preload("res://vehicle.gd")
var cars:Array[Vehicle]=[]
var car:Vehicle
var nearby_car:Vehicle
var toggle_car_pending:=false
var reset_car_pending:=false
var player_shape:CollisionShape3D
var life=preload("res://ambient_life.gd").new()
var quality:=1
var auto_quality:=false
var quality_timer:=0.0
const QUALITY=["Nízká","Střední","Vysoká"]
const VIEWS=["Izometrie","Třetí osoba","První osoba"]

func data(file: String):
	return JSON.parse_string(FileAccess.get_file_as_string(DIRECTORY+file+".json"))

func _ready():
	add_child(hud)
	hud.position=Vector2(16,14)
	hud.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var plate:=StyleBoxFlat.new()
	plate.bg_color=Color("#101728e8")
	plate.border_width_left=3
	plate.border_color=Color("#f7d88a")
	plate.content_margin_left=12
	plate.content_margin_right=12
	plate.content_margin_top=7
	plate.content_margin_bottom=7
	hud.add_theme_stylebox_override("normal",plate)
	hud.add_theme_font_size_override("font_size",14)
	var credit:=Label.new()
	add_child(credit)
	credit.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	credit.offset_left=16
	credit.offset_top=-34
	credit.mouse_filter=Control.MOUSE_FILTER_IGNORE
	credit.text="© OpenStreetMap contributors · ODbL   /   ČÚZK, 2026 · CC BY 4.0"
	credit.add_theme_font_size_override("font_size",11)
	credit.add_theme_stylebox_override("normal",plate)
	hud.add_theme_color_override("font_shadow_color",Color.BLACK)
	hud.add_theme_constant_override("shadow_offset_x",1)
	hud.add_theme_constant_override("shadow_offset_y",2)
	if not FileAccess.file_exists(DIRECTORY+"world.json"):
		hud.text="Chybí mapa. Spusťte python -m tools.generate generate."
		return
	cfg=data("world")
	add_child(terrain)
	var t0=Time.get_ticks_usec()
	terrain.setup(cfg,DIRECTORY)
	var t1=Time.get_ticks_usec()
	add_child(objects)
	for key in ["Budovy","Vegetace","Silnice","Voda","Ploty"]:
		var layer:=Node3D.new()
		layer.name=key
		layers[key]=layer
		add_child(layer)
	var entrances:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://custom/residents.json")).get("doors",{})
	for row in data("buildings"):
		if entrances.has(row.id):
			for detail in row.details:
				if detail[0]=="door":
					detail[1]=entrances[row.id].get("position",detail[1])
					detail[2]=entrances[row.id].get("angle",detail[2])
		objects.building(row,layers.Budovy)
	objects.flush(layers.Budovy)
	var decor=JSON.parse_string(FileAccess.get_file_as_string("res://assets/v5/decor.json"))
	var v6=JSON.parse_string(FileAccess.get_file_as_string("res://assets/v6/world.json"))
	if not v6 is Dictionary or v6.get("source_grid_id","")!=cfg.grid_id:v6={}
	var v7=JSON.parse_string(FileAccess.get_file_as_string("res://assets/v7/world.json"))
	if not v7 is Dictionary or v7.get("source_grid_id","")!=cfg.grid_id:v7={}
	if decor is Dictionary and decor.get("source_grid_id","")==cfg.grid_id:
		var original:Array=decor.vegetation+decor.extra
		var skip:Dictionary={}
		for i in v6.get("suppress_v5",[]):skip[int(i)]=true
		var plants:Array=[]
		for i in original.size():
			if not skip.has(i):plants.append(original[i])
		objects.plants(plants+v6.get("extra",[])+v7.get("extra",[]),layers.Vegetace,terrain.channel.data.get("skip",[]))
	else:
		objects.plants(data("vegetation"),layers.Vegetace,terrain.channel.data.get("fallback",[]))
	objects.lines(data("fences"),data("bridges"),layers.Ploty,layers.Silnice)
	objects.drains(data("culverts"),layers.Voda)
	objects.garden_fences(v6.get("fences",[]),layers.Ploty)
	objects.village_lanterns(v7.get("props",[]),layers.Vegetace)
	var parking:=Node3D.new();parking.name="Vehicles";add_child(parking)
	for row in v7.get("cars",[]):
		var vehicle:=Vehicle.new();parking.add_child(vehicle);vehicle.setup(row);cars.append(vehicle)
	add_child(life)
	life.setup(v7.get("air",[]),terrain)
	life.setup_smoke(objects.chimney_positions)
	add_child(fauna)
	fauna.setup(v6.get("animals",[]),terrain)
	sun.rotation_degrees=Vector3(-50,-32,0)
	sun.light_color=Color("#fff0c9")
	sun.light_energy=1.15
	sun.shadow_enabled=cfg.quality!="low"
	sun.directional_shadow_max_distance=180
	add_child(sun)
	var env:=Environment.new()
	env.background_mode=Environment.BG_SKY
	var sky_material:=ShaderMaterial.new()
	sky_material.shader=preload("res://assets/sky_v8.gdshader")
	sky_material.set_shader_parameter("cloud_noise",preload("res://assets/materials/v8_cloud_noise.png"))
	var painted_sky:=Sky.new()
	painted_sky.sky_material=sky_material
	painted_sky.process_mode=Sky.PROCESS_MODE_INCREMENTAL
	painted_sky.radiance_size=Sky.RADIANCE_SIZE_64
	env.sky=painted_sky
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("#c5e7ff")
	env.ambient_light_energy=.65
	env.fog_enabled=true
	env.fog_light_color=Color("#c3e9e5")
	env.fog_density=.0012
	var sky:=WorldEnvironment.new()
	sky.environment=env
	add_child(sky)
	add_child(weather)
	weather.setup(sun,env,sky_material)
	add_child(player)
	var shape:=CollisionShape3D.new()
	var capsule:=CapsuleShape3D.new()
	capsule.radius=.34
	capsule.height=1.8
	shape.shape=capsule
	player.add_child(shape)
	player_shape=shape
	player.collision_layer=2
	player.collision_mask=1|4|8
	avatar=preload("res://pilgrimage/bird.gd").new() if pilgrimage else preload("res://avatar.gd").new()
	if pilgrimage:
		capsule.height=1.04
		capsule.radius=.265
		shape.position.y=-.38
	player.add_child(avatar)
	layers.Vegetace.add_child(grove)
	layers.Voda.add_child(river)
	var t2=Time.get_ticks_usec()
	if terrain.channel.data:grove.setup(self)
	var t3=Time.get_ticks_usec()
	if terrain.channel.data:river.setup(self)
	var t4=Time.get_ticks_usec()
	player.position=objects.vec(cfg.spawn)+Vector3.UP*1.1
	terrain.update_at(player.position,player.position)
	var t5=Time.get_ticks_usec()
	objects.update_tree_collisions(player.position)
	if OS.get_environment("VI_ISOLATED")=="yes":
		print("VILLAGE us terrain/decor/grove/river/tiles/collisions ",[t1-t0,t2-t1,t3-t2,t4-t3,t5-t4,Time.get_ticks_usec()-t5])
	add_child(camera)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=32
	camera.current=true
	camera.far=750
	camera.near=.08
	add_child(target)
	target.position=Vector2(16,108)
	target.custom_minimum_size.x=420
	target.placeholder_text="Zeměpisná šířka, délka • např. 50.5568, 15.26974"
	target.hide()
	target.text_submitted.connect(teleport)
	if ResourceLoader.exists("res://custom/additions.tscn"):
		add_child(load("res://custom/additions.tscn").instantiate())
	add_child(map_ui)
	map_ui.setup(cfg,Callable() if pilgrimage else teleport_local)
	map_ui.set_vehicles(cars)
	add_child(residents)
	residents.setup(self,8 if pilgrimage else -1)
	loaded=true
	set_quality(1)
	move_camera(1.0)
	objects.update_lod(1.0,player.position,camera.position)

func teleport(value: String):
	var pair:=value.split(",",false)
	if pair.size()!=2 or not pair[0].strip_edges().is_valid_float() or not pair[1].strip_edges().is_valid_float():
		hint="Zadejte šířku, délku s desetinnými tečkami."
		return
	var lon:=float(pair[1])-float(cfg.lonlat[0])
	var lat:=float(pair[0])-float(cfg.lonlat[1])
	var p:=Vector3(lon*cfg.dx[0]+lat*cfg.dy[0],0,-lon*cfg.dx[1]-lat*cfg.dy[1])
	if not terrain.inside(p):
		hint="Souřadnice leží mimo mapu."
		return
	teleport_local(Vector2(p.x,p.z))

func teleport_local(point:Vector2):
	if is_instance_valid(car):
		hint="Před teleportem nejprve vystup z auta (G)."
		return
	river.reset()
	point=terrain.channel.restore(point)
	if not grove.clear_at(point):
		for i in 16:
			var candidate=point+Vector2.RIGHT.rotated(i*TAU/16.)*.94
			if grove.clear_at(candidate) and not terrain.channel.wet(candidate,.38):
				point=candidate
				break
	var p:=Vector3(point.x,0,point.y)
	if not terrain.inside(p): return
	p.y=terrain.elevation(p)+2
	terrain.update_at(p,p)
	objects.update_tree_collisions(p)
	# Include roofs and bridges in the landing surface.
	var ray:=PhysicsRayQueryParameters3D.create(p+Vector3.UP*100,p-Vector3.UP*4)
	ray.exclude=[player.get_rid()]
	var hit:=get_world_3d().direct_space_state.intersect_ray(ray)
	if hit: p.y=maxf(p.y,hit.position.y+1.1)
	player.position=p
	player.velocity=Vector3.ZERO
	free=false
	target.hide()
	hint=""
	if map_ui.expanded: toggle_map()

func set_quality(value:int):
	quality=clampi(value,0,2)
	objects.set_quality(quality)
	fauna.quality=quality
	terrain.set_quality(quality)
	weather.set_quality(quality)
	sun.shadow_enabled=quality>0
	sun.directional_shadow_max_distance=[65.0,165.0,260.0][quality]
	get_viewport().msaa_3d=[Viewport.MSAA_DISABLED,Viewport.MSAA_2X,Viewport.MSAA_4X][quality]
	update_view_depth()

func set_camera_mode(mode:int):
	camera_mode=posmod(mode,3)
	camera.far=[850.0,1250.0,1700.0][quality]
	free=false
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL if camera_mode==0 else Camera3D.PROJECTION_PERSPECTIVE
	camera.fov=75.0 if camera_mode==2 else 68.0
	camera.near=.08
	camera_clearance=0.0
	smoothed_distance=0.0
	if camera_mode==1:pitch=clampf(pitch,-.24,1.34)
	avatar.visible=camera_mode!=2 and not is_instance_valid(car)
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if camera_mode==0 or map_ui.expanded or target.visible else Input.MOUSE_MODE_CAPTURED

func cycle_camera():
	set_camera_mode(camera_mode+1)

func orbit_camera(delta:Vector2):
	yaw=wrapf(yaw-delta.x*.003,-PI,PI)
	if camera_mode==0:
		iso_pitch=clampf(iso_pitch+delta.y*.003,.12,1.43)
	else:
		pitch=clampf(pitch+delta.y*.003,-.24 if camera_mode==1 else -1.30,1.34)
	if is_instance_valid(car):camera_orbit_delay=2.2

func toggle_map():
	map_ui.toggle()
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if map_ui.expanded or camera_mode==0 else Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event):
	if loaded and residents.following!="":return
	if loaded and residents.editor and (residents.editor.panel.visible or is_instance_valid(residents.editor.picker)):return
	if loaded and residents.menu.panel.visible:
		if event is InputEventKey and event.pressed and event.keycode==KEY_ESCAPE:residents.finish()
		return
	if not pilgrimage and loaded and not free and car==null and not target.visible and not map_ui.expanded and event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_RIGHT:
		if residents.menu.interact():return
	if not loaded: return
	if event is InputEventMouseMotion and not target.visible and not map_ui.expanded:
		var middle_drag:bool=(event.button_mask & MOUSE_BUTTON_MASK_MIDDLE)!=0
		if middle_drag or (camera_mode!=0 and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED):
			orbit_camera(event.relative)
	if event is InputEventMouseButton and event.pressed and not map_ui.expanded:
		if event.button_index==MOUSE_BUTTON_WHEEL_UP:
			zoom=maxf(6.,zoom/1.15)
			third_distance=maxf(2.2,third_distance/1.13)
			car_distance=maxf(5.5,car_distance/1.13)
		if event.button_index==MOUSE_BUTTON_WHEEL_DOWN:
			zoom=minf(135.,zoom*1.15)
			third_distance=minf(15.,third_distance*1.13)
			car_distance=minf(21.,car_distance*1.13)
		if event.button_index==MOUSE_BUTTON_LEFT and camera_mode!=0 and not target.visible: Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_ESCAPE:
			if map_ui.expanded: toggle_map(); return
			target.hide()
			get_viewport().gui_release_focus()
			Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
		if target.visible: return
		if map_ui.expanded:
			if event.physical_keycode==KEY_M: toggle_map()
			return
		match event.physical_keycode:
			KEY_H: help=not help
			KEY_T:
				if pilgrimage:return
				Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
				target.show()
				target.grab_focus()
			KEY_F:
				if pilgrimage and not (event.alt_pressed or event.shift_pressed):return
				if is_instance_valid(car):return
				if camera_mode!=0:
					camera_mode=2
					cycle_camera()
				free=not free
				focus=player.position
			KEY_V: cycle_camera()
			KEY_Z:
				if is_instance_valid(car):
					yaw=car.rotation.y;pitch=.26;camera_orbit_delay=0.0
				else:
					pitch=.25;iso_pitch=.66
			KEY_O:
				if is_instance_valid(car) and not weather.muted:car.honk()
			KEY_G: toggle_car_pending=true
			KEY_U:
				if is_instance_valid(car):car.set_lights(not car.headlights_on)
			KEY_X:
				if not pilgrimage or car!=null:reset_car_pending=true
			KEY_M: toggle_map()
			KEY_N:
				if not pilgrimage or event.alt_pressed or event.shift_pressed:map_ui.minimap_visible=not map_ui.minimap_visible
			KEY_J: weather.next_season()
			KEY_K:
				if not pilgrimage:weather.next_weather()
			KEY_L: weather.skip_time()
			KEY_P: weather.auto_weather=not weather.auto_weather
			KEY_B: weather.muted=not weather.muted
			KEY_F6:
				auto_quality=false
				set_quality((quality+1)%3)
			KEY_F7:
				auto_quality=not auto_quality
				quality_timer=0.0
			KEY_1,KEY_2,KEY_3,KEY_4,KEY_5:
				var key=layers.keys()[event.physical_keycode-KEY_1]
				layers[key].visible=not layers[key].visible
				if key=="Vegetace":objects.set_tree_collision_enabled(layers.Vegetace.visible)
				if key=="Ploty":
					for body in layers.Ploty.get_children():
						if body is StaticBody3D and body.has_meta("fence_collision"):body.collision_layer=1 if layers.Ploty.visible else 0
				if key=="Silnice": terrain.material.set_shader_parameter("show_roads",layers[key].visible)
				if key=="Voda": terrain.material.set_shader_parameter("show_water",layers[key].visible)

func pressed(key: Key) -> int:
	return int(residents.following=="" and (get_parent().keys.held(key) if pilgrimage and get_parent().has_method("in_village") else Input.is_physical_key_pressed(key)) and not target.visible and not map_ui.expanded and not residents.menu.panel.visible and not (residents.editor and (residents.editor.panel.visible or is_instance_valid(residents.editor.picker))))

# Sweep a small sphere rather than allowing the orbit camera through roofs/fences.
func chase_position(center:Vector3,desired:Vector3,dt:float)->Vector3:
	var motion:=desired-center
	var distance:=motion.length()
	if distance<.1:return desired
	var excluded:Array[RID]=[player.get_rid()]
	if is_instance_valid(car):excluded.append(car.get_rid())
	var space:=get_world_3d().direct_space_state
	var sphere:=SphereShape3D.new();sphere.radius=.22
	var query:=PhysicsShapeQueryParameters3D.new()
	query.shape=sphere;query.transform=Transform3D(Basis.IDENTITY,center)
	query.motion=motion;query.collision_mask=1|4;query.exclude=excluded
	var fractions:=space.cast_motion(query)
	var allowed:=distance
	if fractions.size()>0:allowed=maxf(.12,distance*fractions[0]-.12)
	# A ray is a fallback for thin collision triangles or an initially overlapping sphere.
	var ray:=PhysicsRayQueryParameters3D.create(center,desired,1|4,excluded)
	var hit:=space.intersect_ray(ray)
	if not hit.is_empty():allowed=minf(allowed,maxf(.12,center.distance_to(hit.position)-.25))
	if camera_clearance<=0.0 or allowed<camera_clearance:camera_clearance=allowed
	else:camera_clearance=lerpf(camera_clearance,allowed,1.0-exp(-dt*7.0))
	return center+motion.normalized()*minf(distance,camera_clearance)

# Orthographic directional shadows cover the camera depth in Compatibility.
# Beyond the highest ray meeting the lowest ground nothing can be visible.
# Round away from the scene to keep the shadow projection stable when walking.
func update_view_depth():
	var limit:float=[850.,1250.,1700.][quality]
	var down:=camera.basis.z.y
	if camera.projection==Camera3D.PROJECTION_ORTHOGONAL and down>.05 and is_finite(terrain.lowest):
		var top:=camera.position.y+camera.size*.5*absf(camera.basis.y.y)
		var below:float=(top-terrain.lowest+12.)/down
		limit=clampf(ceilf(below/32.)*32.,64.,limit)
	if camera.far!=limit:camera.far=limit

func move_camera(dt:float):
	var center:=focus if free else player.position
	var driving:=is_instance_valid(car)
	if driving:center=car.position+Vector3.UP*.85
	if residents.following!="" and residents.people.has(residents.following):
		var pos:=residents.position_at(residents.people[residents.following].xy)+Vector3.UP
		camera.position=pos+Vector3(10,8,10);camera.look_at(pos)
		if camera.projection==Camera3D.PROJECTION_ORTHOGONAL:camera.size=12
		update_view_depth()
		return
	if camera_mode==0:
		camera.size=lerpf(camera.size,zoom,1.0-exp(-dt*9.0))
		var iso_offset:=Vector3(sin(yaw)*cos(iso_pitch),sin(iso_pitch),cos(yaw)*cos(iso_pitch))*135.0
		camera.position=center+iso_offset
		camera.position.y=maxf(camera.position.y,terrain.elevation(camera.position)+1.2) if terrain.inside(camera.position) else camera.position.y
		camera.look_at(center)
		update_view_depth()
	elif camera_mode==1:
		center=car.position+Vector3.UP*(car.height_m*.67) if driving else player.position+Vector3.UP*.42
		var cam_distance:=maxf(car_distance,car.length_m*1.35+1.6) if driving else third_distance
		if smoothed_distance<=0.0:smoothed_distance=cam_distance
		else:smoothed_distance=lerpf(smoothed_distance,cam_distance,1.0-exp(-dt*8.0))
		var offset:=Vector3(sin(yaw)*cos(pitch),sin(pitch),cos(yaw)*cos(pitch))*smoothed_distance
		var desired:=center+offset
		camera.position=chase_position(center,desired,dt)
		camera.look_at(center)
	else:
		if driving:
			# A hood/bonnet viewpoint with free look; these opaque cars have no cabin interior.
			var view_yaw:=car.rotation.y+clampf(wrapf(yaw-car.rotation.y,-PI,PI),-1.45,1.45)
			camera.position=car.global_transform*Vector3(0,car.height_m+.12,-car.length_m*.22)
			camera.look_at(camera.position+Vector3(-sin(view_yaw)*cos(pitch),-sin(pitch),-cos(view_yaw)*cos(pitch)))
		else:
			camera.position=player.position+Vector3.UP*.67
			camera.look_at(camera.position+Vector3(-sin(yaw)*cos(pitch),-sin(pitch),-cos(yaw)*cos(pitch)))

func _physics_process(dt: float):
	if not loaded: return
	if toggle_car_pending:
		toggle_car_pending=false
		toggle_vehicle()
	if reset_car_pending:
		reset_car_pending=false
		if is_instance_valid(car):car.reset_car()
	var campaign=pilgrimage and get_parent().has_method("in_village")
	if campaign:
		weather.scenery(get_parent(),dt)
	weather.tick(dt*get_parent().veil.scale_time() if campaign else dt,focus if free else player.position)
	life.update_flight(dt,weather.daylight,weather.display_season())
	life.update_smoke(1.0+weather.wet*.9)
	fauna.tick(dt*get_parent().veil.scale_time() if campaign else dt,focus if free else player.position,player.position)
	if auto_quality:
		quality_timer+=dt
		if quality_timer>12.0:
			quality_timer=0.0
			var fps:=Engine.get_frames_per_second()
			if fps<32 and quality>0: set_quality(quality-1)
			elif fps>58 and quality<2: set_quality(quality+1)
	var turn:=pressed(KEY_RIGHT if pilgrimage else KEY_E)-pressed(KEY_Q)
	yaw=wrapf(yaw+turn*dt*1.6,-PI,PI)
	camera_orbit_delay=maxf(0.0,camera_orbit_delay-dt)
	if turn!=0:camera_orbit_delay=2.2
	var watched:bool=residents.people.has(residents.following)
	var view_center:Vector3=residents.position_at(residents.people[residents.following].xy) if watched else (focus if free else player.position)
	objects.update_tree_collisions(view_center if watched else (car.position if is_instance_valid(car) else player.position))
	if is_instance_valid(car):
		terrain.update_at(car.position,car.position)
		car.audio_muted=weather.muted
		car.drive(dt,float(pressed(KEY_W)-pressed(KEY_S)),float(pressed(KEY_A)-pressed(KEY_D)),pressed(KEY_SPACE)>0,terrain)
		player.position=car.position+Vector3.UP*1.1
		if camera_mode==1 and camera_orbit_delay<=0.0 and absf(car.speed)>1.0 and not target.visible and not map_ui.expanded:
			yaw=lerp_angle(yaw,car.rotation.y,1.0-exp(-dt*2.5))
			pitch=lerpf(pitch,.26,1.0-exp(-dt*1.6))
	else:
		var dir:=Vector3(pressed(KEY_D)-pressed(KEY_A),0,pressed(KEY_S)-pressed(KEY_W)).normalized().rotated(Vector3.UP,yaw)
		var speed: float = 7.0 if pressed(KEY_SHIFT) else 3.8
		if free:
			var next: Vector3 =focus+dir*speed*6*dt
			if terrain.inside(next): focus=next
			focus.y+=float(pressed(KEY_R)-pressed(KEY_C))*dt*20
			dir=Vector3.ZERO
		player.velocity.x=dir.x*speed
		player.velocity.z=dir.z*speed
		if pilgrimage and not free and get_parent().has_method("in_village"):
			var motion:Vector3=get_parent().veil.village_motion(player,dir,speed,dt)
			player.velocity.x=motion.x
			player.velocity.z=motion.z
		elif player.is_on_floor():
			player.velocity.y=-.1
			if pressed(KEY_SPACE) and not free: player.velocity.y=5.4
		else: player.velocity.y-=18*dt
		var previous:=player.position
		player.velocity=river.guard_bank(player.velocity)
		player.move_and_slide()
		if terrain.channel.data and not free:
			river.move(previous,dt)
		if pilgrimage:avatar.air=not player.is_on_floor()
		if pilgrimage:
			var actual:Vector3=player.position-previous
			actual.y=0.
			if river.flapping>0.:
				river.flapping-=dt
				avatar.air=true
				avatar.glide=false
			avatar.animate(actual.normalized(),actual.length()/dt,dt)
		else:avatar.animate(dir,speed,dt)
		if not terrain.inside(player.position): player.position=previous
		if player.position.y<terrain.elevation(player.position)-4:
			player.position.y=terrain.elevation(player.position)+1.4
			player.velocity=Vector3.ZERO
	terrain.update_at(view_center if watched else (focus if free else player.position),player.position,watched)
	move_camera(dt)
	objects.update_lod(dt,view_center if watched else (focus if free else player.position),camera.position)
	if terrain.channel.data:
		grove.refresh(view_center)
		river.tick(dt)
	map_ui.update_marker(player.position,car.rotation.y if is_instance_valid(car) else yaw)
	hud.text="ŽERNOV  /  ČESKÝ RÁJ     ·     %.0f m Bpv\nUTM 33N   %.0f E   %.0f N     ·     %d FPS     ·     H  ovládání" % [terrain.elevation(player.position),cfg.origin[0]+player.position.x,cfg.origin[1]-player.position.z,Engine.get_frames_per_second()]
	hud.text+="\n"+weather.status()+"  ·  "+("Kapota auta" if is_instance_valid(car) and camera_mode==2 else ("Kamera za autem" if is_instance_valid(car) and camera_mode==1 else VIEWS[camera_mode]))+"  ·  "+QUALITY[quality]+(" (auto)" if auto_quality else "")
	nearby_car=find_nearby_vehicle()
	if is_instance_valid(car):
		hud.text+="\n%s · %d km/h · G vystoupit (v klidu) · U světla · O klakson · X obnovit pozici" % [car.label_text,absf(car.speed)*3.6]
	elif is_instance_valid(nearby_car):hud.text+="\nG nastoupit · "+nearby_car.label_text
	if help:
		hud.text+="\nWASD pohyb · Shift běh · mezerník skok · Q/E rotace · prostřední tlačítko + pohyb myši otáčí/naklání · kolečko zoom · F volná kamera · R/C výška · T teleport\nV pohled · Z srovnat kameru · M mapa · N minimapa · J období · K počasí · L +3 h · P automatické počasí · B zvuk · F6 grafika · F7 auto\n1 budovy · 2 vegetace · 3 silnice · 4 voda · 5 ploty · Esc kurzor\nG nastoupit/vystoupit · WASD řízení · mezerník brzda · U světla · O klakson · Z srovnat kameru · X obnovit pozici auta"
	if pilgrimage:
		hud.text=""
		if is_instance_valid(car):hud.text=car.label_text+"     /     %d km/h" % roundi(absf(car.speed)*3.6)
	if not hint.is_empty(): hud.text+="\n"+hint
	if pilgrimage:hud.visible=not hud.text.strip_edges().is_empty()

func find_nearby_vehicle()->Vehicle:
	if is_instance_valid(car) or free:return null
	var best:Vehicle=null
	var distance:=4.3
	for candidate in cars:
		var d:=player.position.distance_to(candidate.position+Vector3.UP*.85)
		if d<distance:
			best=candidate;distance=d
	return best

func toggle_vehicle():
	if is_instance_valid(car):
		if absf(car.speed)>1.0:
			hint="Nejdříve zabrzdi mezerníkem.";return
		var exit=vehicle_exit(car)
		if exit==null:
			hint="Kolem auta není bezpečné místo k vystoupení.";return
		car.set_occupied(false)
		car=null
		player.position=exit
		player.velocity=Vector3.ZERO
		player.collision_layer=2;player.collision_mask=1|4|8
		player_shape.set_deferred("disabled",false)
		yaw=walk_yaw;pitch=walk_pitch
		set_camera_mode(walk_camera_mode)
		hint=""
	else:
		var nearest:=find_nearby_vehicle()
		if nearest==null:
			hint="Přijdi blíže k automobilu (značka na mapě).";return
		# Refuse entry through a building or a fence.
		var ray:=PhysicsRayQueryParameters3D.create(player.position,nearest.position+Vector3.UP*.85,1)
		ray.exclude=[player.get_rid()]
		if not get_world_3d().direct_space_state.intersect_ray(ray).is_empty():
			hint="Přijdi k autu z volné strany.";return
		walk_camera_mode=camera_mode;walk_yaw=yaw;walk_pitch=pitch
		car=nearest;car.audio_muted=weather.muted;car.set_occupied(true)
		free=false;player.velocity=Vector3.ZERO
		player.collision_layer=0;player.collision_mask=0;player_shape.set_deferred("disabled",true)
		avatar.hide()
		yaw=car.rotation.y;pitch=.26;camera_orbit_delay=0.0
		set_camera_mode(1)
		player.position=car.position+Vector3.UP*1.1
		hint=""

func vehicle_exit(vehicle:Vehicle):
	var space:=get_world_3d().direct_space_state
	for local in [Vector3(vehicle.width_m*.5+.85,0,0),Vector3(-vehicle.width_m*.5-.85,0,0),Vector3(0,0,vehicle.length_m*.5+.9),Vector3(0,0,-vehicle.length_m*.5-.9)]:
		var point:Vector3=vehicle.global_transform*local
		if not terrain.inside(point) or terrain.channel.wet(Vector2(point.x,point.z),.38):continue
		var ray:=PhysicsRayQueryParameters3D.create(point+Vector3.UP*2.4,point-Vector3.UP*2.4,1)
		ray.exclude=[player.get_rid(),vehicle.get_rid()]
		var hit:=space.intersect_ray(ray)
		if hit.is_empty() or hit.normal.y<.72 or absf(hit.position.y-vehicle.position.y)>1.3:continue
		var p:Vector3=hit.position+Vector3.UP*1.02
		var q:=PhysicsShapeQueryParameters3D.new();q.shape=player_shape.shape;q.transform=Transform3D(Basis.IDENTITY,p);q.collision_mask=1|4;q.exclude=[player.get_rid()]
		if space.intersect_shape(q,1).is_empty():return p
	return null

func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST and loaded:residents.save_game()
