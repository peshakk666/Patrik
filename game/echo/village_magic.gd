extends Node3D
# Roadside lights are intangible apparitions. All positions are village-local.
const CENTRES=[Vector2(69.824,-727.054),Vector2(-154.314,212.097)]
var suppress=false
var w
var f
var options
var lights=[]
var wisps=[]
var gates=[]
var clock=0.
var previous
var steps=preload("res://echo/footfalls.gd").new()
var music=AudioStreamPlayer.new()
var mist=AudioStreamPlayer.new()

# Bound each draw to a neighbourhood. A single village-wide MultiMesh
# intersects the frustum even when every lantern is behind the camera.
func roadside(mesh:Mesh, transforms:Array, material:Material, shadow:bool, halo:=false):
	var groups:={}
	for tr:Transform3D in transforms:
		var cell:=Vector2i(floori(tr.origin.x/64.),floori(tr.origin.z/64.))
		if not groups.has(cell):groups[cell]=[]
		groups[cell].append(tr)
	for rows in groups.values():
		var node:MultiMeshInstance3D=f.batch(self,mesh,rows,material)
		if not shadow:node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if halo:
			node.extra_cull_margin=2.3 # The billboard may turn outside the original XY plane.
			node.visible=options.glow
			wisps.append(node)

func setup(world,factory,settings):
	w=world
	f=factory
	options=settings
	# Keep the edge shading below the HUD and attribution.
	var shade=ColorRect.new()
	w.add_child(shade)
	shade.z_index=-10
	shade.mouse_filter=Control.MOUSE_FILTER_IGNORE
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.material=ShaderMaterial.new()
	shade.material.shader=preload("res://echo/veil.gdshader")
	shade.material.set_shader_parameter("title",.05)
	var ember=f.mat("f9cb75",1.58)
	f.ring(w.avatar,Vector3(0,-.806,0),.44,.012,ember)
	f.light(w.avatar,Vector3(0,1.18,.15),"ffce93",1.32,3.8)
	add_child(steps)
	previous=w.player.position
	for row in [[music,"veil"],[mist,"bell"]]:
		var a=row[0]
		a.stream=load("res://echo/sound/"+row[1]+".wav").duplicate()
		a.stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
		a.stream.loop_end=int(a.stream.get_length()*a.stream.mix_rate)
		add_child(a)
		if DisplayServer.get_name()!="headless":a.play()
	var sim=w.residents
	var rng=RandomNumberGenerator.new()
	rng.seed=2104
	var posts=[]
	var caps=[]
	var gems=[[],[]]
	var flowers=[[],[]]
	var colours=["ffbb67","64e3d4"]
	for i in 2:
		var centre=CENTRES[i]
		var at=sim.position_at(centre)
		var gold=f.mat(colours[i],1.65)
		var node=f.group(self,at)
		node.rotation.y=-.48
		for j in 3:
			var r=f.ring(node,Vector3.UP*(.16+.037*j),2.25+.13*j,.012 if j!=1 else .024,gold)
			r.visibility_range_end=110
		# Halo suspended over the processional path, clear of the street.
		var seal=f.group(node,Vector3(6.,4.55,-4.7) if i==0 else Vector3(-5.4,4.55,-4.8))
		gates.append(seal)
		for y in [-1,1]:
			for j in 4:
				f.box(seal,Vector3(0,y*(2.+.27*j),0),Vector3(.1,.1,.1)*(1.-j*.16),gold).rotation.z=PI*.25
		var disc=f.ball(seal,Vector3(0,0,-.077),Vector3(2.56,2.56,.1),f.mat("15162b"))
		disc.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for j in 2:
			f.ring(seal,Vector3.ZERO,1.34+.16*j,.022,gold).rotation.x=PI/2
		for j in 16:
			var a=TAU*j/16
			var h=.49 if j%4==0 else .19
			f.box(seal,Vector3(cos(a)*1.59,sin(a)*1.59,0),Vector3(h,.036,.034),gold).rotation.z=a
		for sign_i in [-1,1]:
			for side in [-1,1]:
				f.stem(seal,Vector3(sign_i*.64,0,0),Vector3(0,side*1.03,0),.026,gold)
		f.ball(seal,Vector3.ZERO,Vector3(.19,.62,.19),gold)
		lights.append(f.light(self,at+Vector3.UP*2.7,colours[i],2.65,7.))
		var seeds=[]
		for j in 330:
			var v=Vector2.RIGHT.rotated(rng.randf()*TAU)*rng.randf_range(2.,39.)+centre
			var pt=sim.position_at(v)
			seeds.append(Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*rng.randf_range(.017,.062)),pt+Vector3.UP*rng.randf_range(.18,3.)))
		var sparks=f.batch(self,f.unit_ball,seeds,gold,160)
		sparks.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		wisps.append(sparks)
	# Lantern glows face the camera without adding lights to distant roads.
	var halos=[[],[]]
	var used=[]
	for k in range(0,sim.points.size(),2):
		var xy=sim.points[k]
		var links=sim.graph.get_point_connections(k)
		if links.size()!=2:continue
		if not world.terrain.is_road(sim.position_at(xy)):continue
		var dist=minf(xy.distance_to(CENTRES[0]),xy.distance_to(CENTRES[1]))
		if dist>92. and k%10!=0:continue
		var ok=true
		for t in used:
			if t.distance_squared_to(xy)<86:ok=false;break
		if not ok:continue
		used.append(xy)
		var side=xy.direction_to(sim.points[links[0]]).orthogonal()
		var tone=0 if xy.y< -140 else 1
		for sign_i in [-1,1]:
			var edge=xy+sign_i*side*3.65
			var p=sim.position_at(edge)
			if not world.terrain.inside(p):continue
			var up=Vector3.UP
			posts.append(Transform3D(Basis.IDENTITY.scaled(Vector3(.155,1.65,.155)),p+up*.78))
			for y in [1.32,1.64,2.25]:
				caps.append(Transform3D(Basis.IDENTITY.scaled(Vector3(.48,.068,.48)),p+up*y))
			gems[tone].append(Transform3D(Basis.IDENTITY.scaled(Vector3(.23,.52,.23)),p+up*1.94))
			halos[tone].append(Transform3D(Basis.IDENTITY,p+up*1.94))
			if dist<38.:
				lights.append(f.light(self,p+up*1.94,colours[tone],2.65,7.3))
			for j in 12:
				var u=edge+Vector2.RIGHT.rotated(j*2.4)*rng.randf_range(.34,2.35)
				var h=rng.randf_range(.11,.42)
				flowers[tone].append(Transform3D(Basis.IDENTITY.scaled(Vector3(.067,h,.067)),sim.position_at(u)+up*h*.49))
	roadside(f.unit_cyl,posts,f.mat("403751"),true)
	roadside(f.unit_cyl,caps,f.mat("ac854f",.21),true)
	for i in 2:
		var m=f.mat(colours[i],1.62)
		var plane=QuadMesh.new()
		plane.size=Vector2.ONE*3.14
		var bloom=ShaderMaterial.new()
		bloom.shader=preload("res://echo/lantern_glow.gdshader")
		bloom.set_shader_parameter("tint",Color(colours[i]))
		roadside(plane,halos[i],bloom,false,true)
		roadside(f.unit_ball,gems[i],m,false)
		roadside(f.unit_cone,flowers[i],m,false)
	var site_script=preload("res://pilgrimage/sites.gd")
	for j in site_script.SITES.size():
		if site_script.SITES[j][2]:
			var shrine=site_script.new()
			add_child(shrine)
			shrine.setup(w,true,j,f)
	w.zoom=16.
	w.camera.size=w.zoom
	w.iso_pitch=.82
	w.yaw=-.48
	w.move_camera(1.)

func _physics_process(dt):
	clock+=dt
	var p=w.player.position
	var moving=p.distance_to(previous)
	previous=p
	var muted=w.weather.muted
	var duck=w.get_parent().veil.spirit.duck
	if w.car!=null or not w.player.is_on_floor():moving=0.
	var xy=Vector2(p.x,p.z)
	var step_kind="rock" if w.terrain.is_road(p) or w.terrain.channel.deck(xy) else "leaf"
	if xy.distance_to(Vector2(-162,184.5))<1.02:step_kind="wood"
	elif step_kind=="leaf" and w.terrain.channel.near(xy,3.):step_kind="trail"
	steps.advance(dt,moving,step_kind,0. if muted else options.effects)
	var north=clampf((-p.z+170.)/700.,0.,1.)
	music.volume_db=linear_to_db(.0001 if muted or suppress else .205*options.music*sqrt(duck))
	mist.volume_db=linear_to_db(.0001 if muted else .051*options.ambience*duck)
	var env=w.weather.environment
	var mist=1.-smoothstep(.15,2.,absf(w.weather.hours-6.75))
	var amber=1.-smoothstep(.39,2.1,absf(w.weather.hours-17.35))
	env.fog_height=p.y-3.+mist*2.7
	env.fog_height_density=.014+.023*mist
	env.fog_light_color=Color("466d83").lerp(Color("776994"),north).lerp(Color("b2c9c2"),mist*.47)
	env.fog_density=(.00167 if w.camera_mode==0 else .008)*(1.55 if w.weather.weather==3 else 1.)
	env.fog_density*=options.mist*w.get_parent().weather.fog*(1.+.45*w.get_parent().veil.visual)
	env.fog_enabled=options.fog
	env.fog_sky_affect=.1
	env.ambient_light_color=Color("83c2c3").lerp(Color("b3a5db"),north)
	env.ambient_light_energy=.55+.1*w.weather.daylight
	w.weather.moon.light_energy=.33
	w.sun.light_energy=.12+.59*w.weather.daylight+w.weather.flash
	w.sun.light_color=Color("ffe0b9").lerp(Color("ffb564"),amber*.68).lerp(w.weather.veil_hue,w.weather.dusk_weight)
	env.ambient_light_color=env.ambient_light_color.lerp(w.weather.veil_hue,.38*w.weather.veil_weight)
	env.fog_light_color=env.fog_light_color.lerp(w.weather.veil_hue,.58*w.weather.veil_weight)
	RenderingServer.global_shader_parameter_set("v4_dark",.83-.22*w.weather.daylight)
	if not wisps.is_empty() and wisps[0].visible!=bool(options.glow):
		for glow in wisps:glow.visible=options.glow
	for j in gates.size():
		wisps[j].position=Vector3(.5*sin(clock*.32),.19*sin(clock*.6),.42*cos(clock*.5))
		gates[j].rotation.y=.24*sin(clock*.31)
		gates[j].position.y=4.5+.2*sin(clock*.87)
	for i in lights.size():
		var lamp=lights[i]
		lamp.visible=options.glow and p.distance_squared_to(lamp.position)<1300.
		if lamp.visible:lamp.light_energy=3.12+.26*sin(clock*3.15+i)
