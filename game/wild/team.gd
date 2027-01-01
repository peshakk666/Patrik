extends "res://vehicle.gd"
# One chassis for both maps. Validate the entire footprint before committing a step.
var app
var village=false
var foxes=[]
var rider
var wheel_pivots=[]
var flash
var life=0.
var footprint=BoxShape3D.new()
var query=PhysicsShapeQueryParameters3D.new()
var origin
var yaw=0.
var tracks=[]
var prints=[]
var paw_index=0
var paw_distance=0.
var timer=0.
var chime=AudioStreamPlayer.new()
var rng=RandomNumberGenerator.new()

func build(world):
	app=world
	village=world.in_village()
	var f=app.forge
	name="LisciSprezeni"
	kind="fox"
	label_text="Rezka a Slída"
	maximum=13.8
	acceleration=5.1
	length_m=4.36
	width_m=1.65
	height_m=1.64
	collision_layer=4
	collision_mask=1|4|8
	footprint.size=Vector3(1.61,1.21,4.28)
	query.shape=footprint
	query.collision_mask=collision_mask
	query.exclude=[get_rid()]
	body_shape=CollisionShape3D.new()
	body_shape.shape=footprint
	body_shape.position=Vector3.UP*.85
	add_child(body_shape)
	for unused in [engine,rev_engine,road_audio,gravel_audio,ignition_audio,horn_audio,brake_audio]:unused.free()
	add_child(visual)
	add_child(chime)
	chime.stream=preload("res://wild/string2.wav")
	var cedar=f.mat("80412b")
	var ebony=f.mat("422536")
	var brass=f.mat("d98c37",.24)
	var sun=f.mat("ffdb83",1.58)
	var teal=f.mat("116261")
	var mint=f.mat("6bead9",1.05)
	var cart=f.group(visual,Vector3(0,0,1.092))
	f.box(cart,Vector3(0,.448,0),Vector3(1.27,.14,1.85),ebony)
	f.box(cart,Vector3(0,.556,0),Vector3(1.2,.116,1.74),teal)
	f.box(cart,Vector3(0,.681,.18),Vector3(.89,.189,.84),cedar)
	f.box(cart,Vector3(0,.79,.18),Vector3(.92,.094,.81),f.mat("9a304d"))
	f.stem(cart,Vector3(-.84,.456,0),Vector3(.84,.456,0),.087,ebony)
	for side in [-1,1]:
		var wheel=f.group(cart,Vector3(side*.703,.455,0))
		wheel_pivots.append(wheel)
		f.ring(wheel,Vector3.ZERO,.407,.057,ebony).rotation.z=PI*.5
		f.ring(wheel,Vector3(side*.03,0,0),.371,.016,brass).rotation.z=PI*.5
		f.ball(wheel,Vector3(side*.119,0,0),Vector3(.087,.174,.174),brass)
		f.ball(wheel,Vector3(side*.155,0,0),Vector3.ONE*.083,mint)
		for j in 6:
			var v=Vector3.UP.rotated(Vector3.RIGHT,PI*j/6.)
			f.stem(wheel,-v*.39,v*.39,.024,brass if j%2==1 else cedar)
		for z in [-.81,.81]:
			var post=Vector3(.556*side,.56,z)
			f.stem(cart,post,post+Vector3.UP*.54,.043,brass)
			f.ball(cart,post+Vector3.UP*.58,Vector3.ONE*.094,sun)
		for j in 3:
			f.box(cart,Vector3(.581*side,.603+j*.118,0),Vector3(.061,.108,1.74),teal if j else cedar)
		f.box(cart,Vector3(.58*side,.941,0),Vector3(.091,.059,1.8),brass)
		var prow=Vector3(side*.581,.956,-.84)
		f.stem(cart,prow,prow+Vector3(0,.22,-.29),.045,brass)
		f.ring(cart,prow+Vector3(0,.26,-.32),.127,.03,brass).rotation.z=PI*.5
		f.ball(cart,prow+Vector3(0,.26,-.32),Vector3.ONE*.147,mint)
		var v=Vector3(side*.558,1.3,.741)
		f.stem(cart,v-Vector3.UP*.41,v+Vector3.UP*.23,.032,cedar)
		f.show_mesh(cart,f.unit_cone,v+Vector3.UP*.267,Vector3(.274,.17,.274),brass)
		f.cyl(cart,v+Vector3.UP*.061,.081,.224,sun)
		var animal=preload("res://wild/fox.gd").new()
		visual.add_child(animal)
		animal.position=Vector3(side*.438,0,-1.183)
		animal.build(f,foxes.size())
		foxes.append(animal)
		for z in [1.,-1.]:
			var to=Vector3(side*(.438+z*.194),.85,-1.435)
			f.stem(visual,Vector3(.31*side,1.026,.52),to,.017,brass if z>0 else ebony)
		f.stem(visual,Vector3(.37*side,.458,.27),Vector3(.669*side,.59,-1.36),.033,cedar)
		f.stem(visual,Vector3(.669*side,.59,-1.36),Vector3(.505*side,.79,-1.37),.026,brass)
	f.box(cart,Vector3(0,.78,.853),Vector3(1.16,.5,.122),teal)
	f.box(cart,Vector3(0,1.051,.862),Vector3(1.19,.07,.111),brass)
	preload("res://pilgrimage/gems.gd").knot(cart,f,Vector3(0,.78,.956),.212,sun)
	rider=preload("res://pilgrimage/bird.gd").new()
	cart.add_child(rider)
	rider.position=Vector3(0,1.657,.08)
	rider.rest=.55
	var lamp=f.light(cart,Vector3(0,1.65,.63),"ffb753",1.45,5.1)
	headlights.append(lamp)
	headlights.append(f.light(visual,Vector3(0,1.55,-1.74),"91fcda",1.29,5.1))
	set_lights(true)
	flash=f.ring(visual,Vector3.UP*.11,1.,.017,mint)
	for i in 24:
		var track=f.ball(visual,Vector3.ZERO,Vector3.ONE,f.mat("675548"))
		track.top_level=true
		track.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		track.hide()
		prints.append(track)
	rng.randomize()
	for j in 20:
		var dust=f.ball(visual,Vector3.ZERO,Vector3.ONE*.051,sun if j%3 else mint)
		dust.top_level=true
		dust.hide()
		tracks.append(dust)
	occupied=true

func level(p):
	if village:return app.village.terrain.elevation(p)
	return app.ruins.surface(Vector2(p.x,p.z))

func valid(p):
	if village:return app.village.terrain.vehicle_allowed(p)
	var geo=app.geo
	if not geo.inside(Vector2(p.x,p.z)):return false
	var m=geo.soil.get_pixelv(geo.pixel(p.x,p.z))
	return m.b<.73 or m.r>.28

func fit(at,angle,check_only=false):
	var b=Basis(Vector3.UP,angle)
	var nose=at-b.z*1.72
	var rear=at+b.z*1.72
	if not valid(at) or not valid(nose) or not valid(rear):return false
	var front_h=level(nose)
	var back_h=level(rear)
	var left=level(at-b.x*.74)
	var right=level(at+b.x*.74)
	var mid=level(at)
	if absf(front_h-back_h)>1.95 or absf(left-right)>.78 or absf((front_h+back_h)*.5-mid)>.31:return false
	b=b*Basis(Vector3.RIGHT,atan2(front_h-back_h,3.44))*Basis(Vector3.BACK,atan2(right-left,1.48))
	at.y=(mid+(front_h+back_h)*.5)*.5+.018
	query.transform=Transform3D(b,at+b.y*.85)
	if not get_world_3d().direct_space_state.intersect_shape(query,1).is_empty():return false
	if check_only:return true
	transform=Transform3D(b,at)
	yaw=angle
	for fox in foxes:
		var pt=transform*Vector3(fox.position.x,0,fox.position.z)
		fox.position.y=(level(pt)-pt.y)/maxf(.6,b.y.y)
	return true

func take_place(p,heading):
	# Vary heading first. A whistle never teleports through a wall.
	for offset in [0.,1.7,3.1,4.8]:
		for i in 12:
			var angle=heading+PI*ceilf(i*.5)/6.*(-1 if i%2 else 1)
			var pos=p-Vector3.BACK.rotated(Vector3.UP,angle)*offset
			if offset>0:
				if village and app.village.terrain.channel.covered(Vector2(p.x,p.z),Vector2(pos.x,pos.z)):continue
				var ray=PhysicsRayQueryParameters3D.create(Vector3(p.x,level(p)+.81,p.z),Vector3(pos.x,level(pos)+.81,pos.z),1|4|8)
				ray.exclude=[get_rid()]
				if get_world_3d().direct_space_state.intersect_ray(ray):continue
			if fit(pos,angle):
				last_safe=position
				last_safe_yaw=angle
				return true
	return false

func pawprints(dt,dist):
	for print_node in prints:
		if print_node.visible:
			print_node.scale*=exp(-dt*.82)
			if print_node.scale.x<.025:print_node.hide()
	if not (app.weather.season==3 or app.weather.rain>.3):return
	paw_distance+=absf(dist)
	if paw_distance<.54:return
	paw_distance=fmod(paw_distance,.54)
	for animal in foxes:
		var node=prints[paw_index]
		var offset=.09 if paw_index%4<2 else -.09
		var point=transform*(animal.position+Vector3(offset,0,.24))
		point.y=level(point)+.012
		node.global_position=point
		node.rotation=rotation
		node.scale=Vector3(.126,.017,.19)
		node.show()
		paw_index=(paw_index+1)%prints.size()

func drive(dt:float,throttle:float,steer:float,brake:bool,_terrain):
	if not occupied:return
	life+=dt
	var wanted=throttle*(maximum if throttle>=0 else 4.7)
	var force=acceleration if absf(throttle)>.01 else 3.2
	if brake:wanted=0.;force=19.
	elif throttle*speed<0:force=11.5
	speed=move_toward(speed,wanted,force*dt)
	var step=speed*dt
	var count=maxi(1,ceili(absf(step)/.17))
	var turn=steer*signf(speed)*clampf(absf(speed)/1.8,0.,1.)*lerpf(1.71,.69,absf(speed)/maximum)*dt
	var dist=0.
	for i in count:
		if absf(speed)<.001:break
		var angle=wrapf(yaw+turn/count,-PI,PI)
		var p=position-Vector3.BACK.rotated(Vector3.UP,angle)*(step/count)
		if not fit(p,angle):
			speed=0.
			break
		dist+=step/count
	for wheel in wheel_pivots:wheel.rotation.x-=dist/.46
	for animal in foxes:animal.gait(dt,dist)
	pawprints(dt,dist)
	rider.animate(Vector3.ZERO,0.,dt)
	rider.rotation.z=lerpf(rider.rotation.z,steer*.12*absf(speed)/maximum,.12)
	flash.visible=life<.86
	if flash.visible:flash.scale=Vector3.ONE*(.2+life*3.1)
	timer+=absf(dist)
	if timer>.37:
		timer=0.
		var spark=tracks.pop_front()
		spark.global_position=global_transform*Vector3(rng.randf_range(-.78,.78),.17,1.52)
		spark.scale=Vector3.ONE*rng.randf_range(.032,.066)
		spark.visible=app.options.glow
		tracks.append(spark)
	for spark in tracks:
		if not spark.visible:continue
		spark.global_position.y+=dt*.32
		spark.scale*=exp(-dt*2.35)
		if spark.scale.x<.006:spark.hide()
	if not audio_muted and absf(speed)>1. and fmod(life,.48)<dt:
		chime.pitch_scale=.41+absf(speed)*.016
		chime.volume_db=linear_to_db(maxf(.0001,.086*app.options.effects))
		chime.play()
	last_safe_timer+=dt
	if last_safe_timer>1.3 and absf(speed)>2.:
		last_safe=position
		last_safe_yaw=yaw
		last_safe_timer=0.

func honk():
	if not audio_muted:app.wild.whistle()

func reset_car():
	speed=0.
	fit(last_safe,last_safe_yaw)

func set_occupied(value:bool):
	occupied=value
	if not value:speed=0.
