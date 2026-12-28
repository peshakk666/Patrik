extends CharacterBody3D
## Arcade driving on actual world collision meshes. -Z is forward, metres / seconds.
const NAMES={"hatchback":"Malý hatchback","sedan":"Sedan","wagon":"Kombi","pickup":"Pick-up","van":"Dodávka","offroad":"Terénní vůz"}
const SPECS={"hatchback":[3.55,1.66,1.48,18.,4.8],"sedan":[4.45,1.82,1.47,23.,5.4],"wagon":[4.56,1.83,1.58,21.,5.0],"pickup":[4.88,1.93,1.82,19.,4.4],"van":[4.75,1.98,2.25,17.,3.8],"offroad":[4.25,1.91,1.93,20.,5.5]}
var kind:="hatchback"
var label_text:=""
var speed:=0.0
var length_m:=3.55
var width_m:=1.66
var height_m:=1.48
var maximum:=18.0
var acceleration:=4.8
var occupied:=false
var visual:=Node3D.new()
var wheels:Array[Node3D]=[]
var wheel_hubs:Array[Node3D]=[]
var front_hubs:Array[Node3D]=[]
var wheel_radius:=.35
var materials:Dictionary={}
var last_safe:Vector3
var last_safe_yaw:=0.0
var last_safe_timer:=0.0
var body_shape:CollisionShape3D
var wheel_turn:=0.0
var brake_lamps:Array[MeshInstance3D]=[]
var headlights:Array[Light3D]=[]
var engine:=AudioStreamPlayer3D.new()
var headlights_on:=false
var rev_engine:=AudioStreamPlayer3D.new()
var road_audio:=AudioStreamPlayer3D.new()
var gravel_audio:=AudioStreamPlayer3D.new()
var ignition_audio:=AudioStreamPlayer3D.new()
var horn_audio:=AudioStreamPlayer3D.new()
var brake_audio:=AudioStreamPlayer3D.new()
var audio_muted:=false
var engine_load:=0.0
var was_braking:=false
var sound_pitch:=1.0
# Shared streams; avoid 36 copies of every PCM resource.
static var sound_cache:Dictionary={}


func material(c:Color,metallic:=0.0,emission:=0.0)->StandardMaterial3D:
	var key:=str(c)+str(metallic)+str(emission)
	if not materials.has(key):
		var m:=StandardMaterial3D.new()
		m.albedo_color=c;m.metallic=metallic;m.roughness=.38 if metallic>0.0 else .83
		if emission>0.0:
			m.emission_enabled=true;m.emission=c;m.emission_energy_multiplier=emission
		materials[key]=m
	return materials[key]

func box(parent:Node3D,p:Vector3,s:Vector3,c:Color,metallic:=0.0,glow:=0.0)->MeshInstance3D:
	var n:=MeshInstance3D.new();var mesh:=BoxMesh.new()
	mesh.size=s;n.mesh=mesh;n.material_override=material(c,metallic,glow);n.position=p
	parent.add_child(n);return n

# Bevelled box with painted facets; makes bodies read as authored low-poly shapes.
func shell(parent:Node3D,p:Vector3,s:Vector3,c:Color,bevel:=.15)->MeshInstance3D:
	var st:=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES);st.set_smooth_group(-1)
	var h:=s*.5;var cut:=minf(bevel,minf(h.x,h.z)*.65)
	var ring:=[Vector2(-h.x+cut,-h.z),Vector2(h.x-cut,-h.z),Vector2(h.x,-h.z+cut),Vector2(h.x,h.z-cut),Vector2(h.x-cut,h.z),Vector2(-h.x+cut,h.z),Vector2(-h.x,h.z-cut),Vector2(-h.x,-h.z+cut)]
	for i in 8:
		var a:Vector2=ring[i];var b:Vector2=ring[(i+1)%8]
		var low_a:=Vector3(a.x,-h.y,a.y);var low_b:=Vector3(b.x,-h.y,b.y)
		var hi_a:=Vector3(a.x*.94,h.y,a.y*.97);var hi_b:=Vector3(b.x*.94,h.y,b.y*.97)
		for v in [low_a,hi_a,low_b,hi_a,hi_b,low_b,Vector3(0,h.y,0),hi_b,hi_a,Vector3(0,-h.y,0),low_a,low_b]:st.add_vertex(v)
	st.generate_normals()
	var n:=MeshInstance3D.new();n.mesh=st.commit();n.position=p;n.material_override=material(c,.12)
	# Both faces are visible even on stylised triangulated panels.
	var paint:=n.material_override as StandardMaterial3D
	paint.cull_mode=BaseMaterial3D.CULL_DISABLED
	parent.add_child(n);return n

func disc(parent:Node3D,p:Vector3,r:float,w:float,c:Color,sides:=14)->MeshInstance3D:
	var n:=MeshInstance3D.new();var mesh:=CylinderMesh.new()
	mesh.top_radius=r;mesh.bottom_radius=r;mesh.height=w;mesh.radial_segments=sides;mesh.rings=0
	n.mesh=mesh;n.material_override=material(c,.18);n.position=p;n.rotation.z=PI/2
	parent.add_child(n);return n

func setup(row:Dictionary):
	kind=row.kind;label_text=NAMES[kind]
	var spec:Array=SPECS[kind];length_m=spec[0];width_m=spec[1];height_m=spec[2];maximum=spec[3];acceleration=spec[4]
	wheel_radius=.40 if kind in ["offroad","pickup"] else .33
	collision_layer=4;collision_mask=1|4
	floor_snap_length=.65;floor_max_angle=deg_to_rad(38);floor_stop_on_slope=true
	var p:Array=row.position;position=Vector3(p[0],p[1]+.035,p[2]);rotation.y=float(row.yaw)
	last_safe=position;last_safe_yaw=rotation.y
	body_shape=CollisionShape3D.new();var shape:=BoxShape3D.new();shape.size=Vector3(width_m*.96,height_m-.04,length_m*.98)
	body_shape.shape=shape;body_shape.position=Vector3.UP*(height_m*.5+.02);add_child(body_shape)
	add_child(visual)
	var color:=Color(row.color);var black:=Color("303c3d");var trim:=Color("d4d8c8");var glass:=Color("527a85")
	var low:=wheel_radius+.20;var deck:=low+.38
	shell(visual,Vector3(0,low,0),Vector3(width_m,.68,length_m),color,.21)
	box(visual,Vector3(0,low-.28,0),Vector3(width_m*.91,.15,length_m*.90),black)
	var cabin_length:=length_m*(.46 if kind in ["sedan","pickup"] else (.72 if kind=="van" else .60))
	var cabin_z:=length_m*(-.12 if kind in ["pickup","van"] else .04)
	var cabin_h:=height_m-deck
	# Large glass panels, contrasting window pillars and roof cap.
	shell(visual,Vector3(0,deck+cabin_h*.45,cabin_z),Vector3(width_m*.87,cabin_h*.84,cabin_length),glass,.19)
	shell(visual,Vector3(0,height_m-.085,cabin_z),Vector3(width_m*.89,.14,cabin_length+.06),color.lightened(.10),.17)
	for x in [-1.,1.]:
		for z in [-.47,0.0,.47]:box(visual,Vector3(x*width_m*.438,deck+cabin_h*.44,cabin_z+z*cabin_length),Vector3(.065,cabin_h*.88,.09),color.darkened(.12))
		box(visual,Vector3(x*width_m*.506,deck-.12,cabin_z+.18),Vector3(.04,.055,.22),trim,.25)
		box(visual,Vector3(x*width_m*.57,deck+.11,cabin_z-cabin_length*.35),Vector3(.23,.12,.17),black)
		box(visual,Vector3(x*width_m*.50,low-.19,0),Vector3(.065,.13,length_m*.76),black)
		if kind in ["wagon","offroad","van"]:box(visual,Vector3(x*width_m*.29,height_m+.035,cabin_z),Vector3(.08,.08,cabin_length*.83),trim,.25)
	if kind=="pickup":
		var cargo_z:=length_m*.30;box(visual,Vector3(0,deck-.01,cargo_z),Vector3(width_m*.79,.09,length_m*.31),black)
		for x in [-1.,1.]:box(visual,Vector3(x*width_m*.45,deck+.16,cargo_z),Vector3(.13,.33,length_m*.34),color)
		box(visual,Vector3(0,deck+.15,length_m*.46),Vector3(width_m*.88,.32,.13),color)
	if kind=="offroad":disc(visual,Vector3(0,deck+.24,length_m*.50),.32,.19,black).rotation=Vector3(PI/2,0,0)
	for side in [-1.,1.]:
		var bumper_z:float=side*length_m*.49
		box(visual,Vector3(0,low-.15,bumper_z),Vector3(width_m*.98,.18,.17),black)
		box(visual,Vector3(0,low+.02,bumper_z+side*.04),Vector3(.44,.16,.03),trim)
		for x in [-1.,1.]:
			var light:=box(visual,Vector3(x*width_m*.34,low+.19,bumper_z),Vector3(width_m*.23,.18,.085),Color("fff2ca" if side<0 else "a63d30"),.05,.20)
			if side>0:brake_lamps.append(light)
			box(visual,Vector3(x*width_m*.43,low+.12,bumper_z-side*.03),Vector3(.12,.10,.10),Color("e9a445"))
			if side<0:
				var spot:=SpotLight3D.new();spot.position=Vector3(x*width_m*.34,low+.19,bumper_z-.08);spot.rotation.x=-.11;spot.light_color=Color("fff0ce");spot.light_energy=2.2;spot.spot_range=28;spot.spot_angle=31;spot.visible=false;visual.add_child(spot);headlights.append(spot)
	box(visual,Vector3(0,low+.14,-length_m*.50),Vector3(width_m*.43,.21,.045),black)
	for i in 4:box(visual,Vector3(0,low+.065+i*.045,-length_m*.525),Vector3(width_m*.39,.018,.02),trim,.3)
	for z in [-1.,1.]:
		for x in [-1.,1.]:
			var hub:=Node3D.new();hub.position=Vector3(x*width_m*.47,wheel_radius,z*length_m*.32);visual.add_child(hub);wheel_hubs.append(hub)
			if z<0:front_hubs.append(hub)
			var wheel:=Node3D.new();hub.add_child(wheel);wheels.append(wheel)
			disc(wheel,Vector3.ZERO,wheel_radius,.24,black,16)
			disc(wheel,Vector3(x*.127,0,0),wheel_radius*.64,.027,trim,12)
			for j in 5:
				var spoke:=box(wheel,Vector3(x*.147,0,0),Vector3(.025,.055,wheel_radius*.99),Color("647679"),.3);spoke.rotation.x=j*TAU/5.
	sound_pitch=float({"hatchback":1.06,"sedan":1.0,"wagon":.94,"pickup":.82,"van":.82,"offroad":.88}[kind])
	setup_audio(engine,"diesel" if kind in ["pickup","van","offroad"] else "idle",true,Vector3(0,.45,-length_m*.30))
	setup_audio(rev_engine,"rev",true,Vector3(0,.45,-length_m*.30))
	setup_audio(road_audio,"tires_asphalt",true,Vector3(0,.20,0))
	setup_audio(gravel_audio,"tires_gravel",true,Vector3(0,.20,0))
	setup_audio(ignition_audio,"ignition",false,Vector3(0,.45,-length_m*.30))
	setup_audio(horn_audio,"horn",false,Vector3(0,.55,-length_m*.46))
	setup_audio(brake_audio,"brake",false,Vector3(0,.22,0))

func setup_audio(player:AudioStreamPlayer3D,key:String,looped:bool,at:Vector3):
	if not sound_cache.has(key):
		var stream:=load("res://assets/v8/"+key+".wav") as AudioStreamWAV
		if stream!=null:
			stream=stream.duplicate() as AudioStreamWAV
			stream.loop_mode=AudioStreamWAV.LOOP_FORWARD if looped else AudioStreamWAV.LOOP_DISABLED
			if looped:stream.loop_end=int(stream.get_length()*stream.mix_rate)
			sound_cache[key]=stream
	if AudioServer.get_bus_index("Vůz")>=0:player.bus="Vůz"
	player.stream=sound_cache.get(key)
	player.position=at;player.unit_size=8.0;player.max_distance=70.0
	player.volume_db=-65.0
	add_child(player)

func set_occupied(value:bool):
	occupied=value
	if value:
		engine_load=0.0;was_braking=false
		for layer in [engine,rev_engine,road_audio,gravel_audio]:layer.play()
		engine.pitch_scale=sound_pitch
		engine.volume_db=-65.0 if audio_muted else -10.0
		if not audio_muted:
			ignition_audio.volume_db=-7.0;ignition_audio.pitch_scale=sound_pitch;ignition_audio.play()
	else:
		for layer in [engine,rev_engine,road_audio,gravel_audio,ignition_audio,horn_audio,brake_audio]:layer.stop()
		speed=0.0;velocity=Vector3.ZERO;set_lights(false)

func honk():
	if occupied and not audio_muted:
		horn_audio.pitch_scale=clampf(sound_pitch,.85,1.1)
		horn_audio.volume_db=-3.0;horn_audio.play()

func update_audio(dt:float,throttle:float,brake:bool,on_road:bool):
	var moving:=clampf(absf(speed)/maximum,0.0,1.0)
	var load_amount:=clampf(absf(throttle)*.56+moving*.65,0.0,1.0)
	engine_load=lerpf(engine_load,load_amount,1.0-exp(-dt*5.0))
	# Separate idle and high-RPM timbres with a smooth synthetic gear cycle.
	var gear_ratio:=fposmod(moving*3.0,.95)
	var rpm:=.78+engine_load*.50+gear_ratio*.24
	engine.pitch_scale=sound_pitch*rpm
	rev_engine.pitch_scale=sound_pitch*(.77+engine_load*.65+gear_ratio*.21)
	engine.volume_db=-65.0 if audio_muted else linear_to_db(maxf(.0005,.50*(1.0-engine_load*.68)))
	rev_engine.volume_db=-65.0 if audio_muted else linear_to_db(maxf(.0005,.46*engine_load*engine_load))
	road_audio.pitch_scale=.72+moving*.58;gravel_audio.pitch_scale=.70+moving*.47
	var tire_gain:=moving*.40
	road_audio.volume_db=-65.0 if audio_muted else linear_to_db(maxf(.0005,tire_gain if on_road else tire_gain*.09))
	gravel_audio.volume_db=-65.0 if audio_muted else linear_to_db(maxf(.0005,tire_gain*.05 if on_road else tire_gain*.82))
	if audio_muted:
		ignition_audio.stop();horn_audio.stop();brake_audio.stop()
	elif brake and not was_braking and absf(speed)>3.5:
		brake_audio.volume_db=-12.0;brake_audio.play()
	was_braking=brake

func set_lights(value:bool):
	headlights_on=value
	for lamp in headlights:lamp.visible=value

func drive(dt:float,throttle:float,steer:float,brake:bool,terrain):
	if not occupied:return
	var on_road:bool=terrain.is_road(position)
	var surface_factor:float=1.0 if on_road else (.84 if kind in ["offroad","pickup"] else .57)
	var target:=throttle*(maximum*surface_factor if throttle>=0.0 else 6.0)
	var rate:=acceleration if absf(throttle)>.01 else 3.0
	if brake:target=0.0;rate=18.0
	elif throttle*speed<0.0:rate=10.0
	speed=move_toward(speed,target,rate*dt)
	wheel_turn=lerpf(wheel_turn,steer*.48,minf(1.,dt*8.))
	if absf(speed)>.12:
		var delta_yaw:=steer*signf(speed)*minf(absf(speed)/2.5,1.0)*lerpf(1.15,.42,clampf(absf(speed)/maximum,0,1))*dt
		var before:=rotation.y
		rotation.y+=delta_yaw
		# Do not rotate into a nearby fence or building.
		if test_move(global_transform,Vector3.ZERO):rotation.y=before
	var forward:=-global_transform.basis.z
	velocity.x=forward.x*speed;velocity.z=forward.z*speed
	velocity.y=-.4 if is_on_floor() else velocity.y-18.0*dt
	var previous:=position
	var next_position:=position+Vector3(velocity.x,0,velocity.z)*dt
	if not terrain.vehicle_allowed(next_position):
		speed=0.;velocity.x=0.;velocity.z=0.
	move_and_slide()
	if not terrain.inside(position) or position.y<terrain.elevation(position)-4:
		position=previous if terrain.inside(previous) else last_safe;speed=0.;velocity=Vector3.ZERO
	var blocked:=false
	for i in get_slide_collision_count():
		var hit:=get_slide_collision(i)
		if absf(hit.get_normal().y)<.65 and absf(hit.get_normal().dot(forward))>.35:blocked=true
	if blocked:
		var actual:=Vector2(position.x-previous.x,position.z-previous.z).length()/maxf(dt,.001)
		speed=signf(speed)*minf(absf(speed),actual)
	for hub in front_hubs:hub.rotation.y=wheel_turn
	for wheel in wheels:wheel.rotation.x-=speed*dt/wheel_radius
	update_audio(dt,throttle,brake,on_road)
	for lamp in brake_lamps:lamp.material_override=material(Color("e9513c" if brake else "a63d30"),.05,1.4 if brake else .20)
	last_safe_timer+=dt
	if last_safe_timer>1.0 and is_on_floor() and not blocked and absf(speed)>.5 and terrain.vehicle_allowed(position):
		last_safe=position;last_safe_yaw=rotation.y;last_safe_timer=0.

func reset_car():
	position=last_safe+Vector3.UP*.15;rotation.y=last_safe_yaw;speed=0.;velocity=Vector3.ZERO
