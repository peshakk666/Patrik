extends Node3D
const Grove=preload("res://lany/grove.gd")
const Art=preload("res://assets/v5_art.gd")
var f=preload("res://echo/forge.gd").new()
var rng=RandomNumberGenerator.new()
var paint=ShaderMaterial.new()
var host
var channel
var spray=CPUParticles3D.new()
var splash=CPUParticles3D.new()
var voices={}
var flow_near
var clock=0.
var wet=false
var launch_point=null
var last_bank=null
var guided=false
var active_hint=false
var campaign
var last_gain={}
var rescue_count=0
var completed=0
var lift=false
var flapping=0.
var input_time=0.
var wind_mix=0.
var guard=Vector2.ZERO
var ear=AudioListener3D.new()

func _enter_tree():
	if ear.is_inside_tree():ear.make_current()

func guard_bank(velocity):
	if guard==Vector2.ZERO:return velocity
	var horizontal=Vector2(velocity.x,velocity.z)
	if velocity.y>1. or horizontal.dot(guard)<=.01:
		guard=Vector2.ZERO
		return velocity
	var limited=horizontal.slide(guard)
	return Vector3(limited.x,velocity.y,limited.y)


func setup(world):
	host=world
	add_child(ear)
	ear.make_current()
	channel=host.terrain.channel
	if not channel.data:return
	campaign=host.pilgrimage and host.get_parent().has_method("in_village")
	rng.seed=195420741
	paint.shader=preload("res://lany/stream.gdshader")
	for stream in channel.data.streams:
		for i in range(0,stream.rows.size()-1,96):
			reach(stream,stream.rows.slice(i,i+97))
	for site in channel.flights:
		for side in [-1,1]:
			for offset in [-1.17,1.17]:
				var p=site[0]+site[1]*(side*1.86)+site[1].orthogonal()*offset
				var rock=Vector3(p.x,0,p.y)
				rock.y=host.terrain.bed(rock)+.135
				f.ball(self,rock,Vector3(.63,.53,.63),f.mat("cbad76"))
				f.ball(self,rock+Vector3.UP*.211,Vector3(.33,.145,.32),f.mat("ffe7aa",.22))
	var pool=channel.data.streams[2].rows[10]
	particles(spray,Vector3(pool[0],pool[2]+.12,pool[1]),false)
	particles(splash,Vector3.ZERO,true)
	for key in ["pad","proud","listi","splash"]:
		var player=AudioStreamPlayer3D.new() if key!="listi" else AudioStreamPlayer.new()
		add_child(player)
		var clip=load("res://lany/"+key+".wav").duplicate()
		if key!="splash":
			clip.loop_mode=AudioStreamWAV.LOOP_FORWARD
			clip.loop_end=roundi(clip.get_length()*clip.mix_rate)
		player.stream=clip
		player.volume_db=-80.
		if player is AudioStreamPlayer3D:
			player.position=spray.position if key=="pad" else Vector3.ZERO
			player.max_distance=50. if key=="pad" else 22.
			player.unit_size=8.
		voices[key]=player
		last_gain[key]=0.

func particles(node,pos,once):
	add_child(node)
	node.position=pos
	node.mesh=f.unit_ball.duplicate()
	node.mesh.material=f.mat("bdebf4",.41)
	node.color=Color("e5faff")
	node.emitting=false
	node.one_shot=once
	node.amount=27 if once else 51
	node.lifetime=.55
	node.direction=Vector3(.24,.91,.32)
	node.spread=50
	node.gravity=Vector3.DOWN*7.
	node.scale_amount_min=.021
	node.scale_amount_max=.115
	node.initial_velocity_min=.69
	node.initial_velocity_max=2.52

func reach(stream,rows):
	var verts=PackedVector3Array()
	var uv=PackedVector2Array()
	var flags=PackedVector2Array()
	var ix=PackedInt32Array()
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var end=rows.size()-1
	for j in rows.size():
		var a=rows[j]
		var normal=Vector3(a[4],0,a[5])
		var center=Vector3(a[0],a[2],a[1])
		var cascade=stream.id=="w195420739" and a[6]<10.
		var crest=smoothstep(.18,1.,a[7]) if cascade else 0.
		var pool=0.
		if cascade:
			for d in [3.,4.9,7.3]:pool=maxf(pool,1.-smoothstep(.2,1.05,absf(a[6]-d)))
		for i in 7:
			var u=(i-3)/3.
			var p=center+normal*(u*(a[3]+.16))
			verts.append(p+Vector3.UP*(.023*cos(2.4*i+a[6])*crest))
			uv.append(Vector2(u,a[6]))
			flags.append(Vector2(crest,pool*.83))
			if i==6 or j==end:continue
			var k=j*7+i
			ix.append_array(PackedInt32Array([k,k+1,k+7,k+1,k+8,k+7]))
		if j==end:continue
		if cascade:
			for s in [-1,1]:
				var b=center+normal*s*(a[3]+.19)
				b.y=minf(host.terrain.bed(b)+.03,center.y+.31)
				var tint=Color("556965") if j%3 else Color("424c50")
				Art.blob(st,b,Vector3(.74,.67,.67),tint,j,4,8)
				Art.blob(st,b+Vector3.UP*.49,Vector3(.54,.18,.51),Color("728143"),j,3,7)
				if j%4==0:
					Art.blob(st,center+normal*.38,Vector3(.25,.36,.33),tint,j,4,7)
					Grove.twig(st,b+Vector3.UP*.45,b-normal*s*.98,.085,.025,Color("524432"))
		if j%3!=0 and not cascade:continue
		var side=rng.randf_range(-1.,1.)
		var b=center+normal*signf(side)*(a[3]+.72*absf(side))
		b.y=host.terrain.bed(b)
		var scale_factor=.085+.25*absf(side)
		Art.blob(st,b,Vector3(scale_factor,scale_factor*.54,scale_factor*.94),Color("859384"),j,2,5)
		for k in 6:
			var from=b+Vector3(rng.randf_range(-.42,.42),-.08,rng.randf_range(-.33,.33))
			var tip=from+Vector3(.09*cos(k*4.),rng.randf_range(.27,.88),.17*sin(k))
			Art.leaf(st,from,tip,.06,Color("98ad51") if k%2 else Color("629052"))
		if j%9==0:
			var q=center+normal*(side*1.25)
			q.y=host.terrain.bed(q)
			Art.blob(st,q,Vector3(.21,.17,.27),Color("424f47"),j,3,5)
	st.generate_normals()
	var grass=f.show_mesh(self,st.commit(),Vector3.ZERO,Vector3.ONE,host.grove.paint)
	grass.visibility_range_end=203.
	var arrays=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=verts
	arrays[Mesh.ARRAY_TEX_UV]=uv
	arrays[Mesh.ARRAY_TEX_UV2]=flags
	arrays[Mesh.ARRAY_INDEX]=ix
	var mesh=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	var body=f.show_mesh(self,mesh,Vector3.ZERO,Vector3.ONE,paint)
	body.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body.visibility_range_end=290.

func _exit_tree():
	for p in voices.values():p.stop()
	for key in last_gain:last_gain[key]=0.

func gain():
	if host.weather.muted:return 0.
	if not campaign:return 1.
	var app=host.get_parent()
	if app.ui.section!="play":return 0.
	return app.options.effects*app.veil.spirit.duck

func tick(dt):
	if not voices:return
	var hero=host.player.position
	ear.transform=Transform3D(host.camera.basis,hero)
	var p=Vector2(hero.x,hero.z)
	var volume=gain()
	clock-=dt
	if clock<=0.:
		clock=.14
		flow_near=channel.near(p,22.)
		var reduced=host.weather.quiet
		paint.set_shader_parameter("flow",.14 if reduced else 1.)
		var water=host.get_parent().options.water if campaign else host.quality
		paint.set_shader_parameter("detail",float(water))
		spray.emitting=not reduced and hero.distance_to(spray.position)<(25. if water<1 else 52.)
		wind_mix=0.
		for tree in host.grove.trunks.get(Vector2i((p/Grove.CELL).floor()),[]):
			if p.distance_to(Vector2(tree.x,tree.z))<12.:
				wind_mix=1.
				break
		if flow_near:
			var q=flow_near[0]
			voices.proud.position=Vector3(q.x,flow_near[3],q.y)
	var gains={"pad":.46*(1.-smoothstep(8.,49.,hero.distance_to(spray.position))),"proud":.24*(1.-smoothstep(1.,21.,flow_near[4])) if flow_near else 0.,"listi":.13*wind_mix}
	for key in gains:
		var player=voices[key]
		var amount=move_toward(last_gain[key],gains[key]*volume,dt*.35) if volume>.0 else 0.
		last_gain[key]=amount
		player.volume_db=linear_to_db(maxf(.0001,amount))
		if amount<.001:player.stop()
		elif not player.playing and DisplayServer.get_name()!="headless":player.play()
	if volume==0.:voices.splash.stop()
	if not campaign:return
	var app=host.get_parent()
	var close=false
	for site in channel.flights:
		if p.distance_to(site[0])<6.2:close=true
	if close and not guided and app.byti.navigation!=2 and not host.car:
		host.hint="Podrž "+app.keys.key("jump")+" a přeleť na druhý břeh."
		active_hint=true
	elif active_hint:
		if host.hint.begins_with("Podrž "):host.hint=""
		active_hint=false

func reset():
	guard=Vector2.ZERO
	launch_point=null
	last_bank=null
	wet=false
	lift=false
	flapping=0.
	input_time=0.

func safe_save(p):
	if wet and launch_point!=null:return launch_point
	return channel.restore(p)

func recover(row):
	var body=host.player
	var p=body.position
	splash.position=Vector3(p.x,row[3]+.05,p.z)
	if not host.weather.quiet:
		splash.restart()
		splash.emitting=true
	if gain()>0.:
		voices.splash.position=splash.position
		voices.splash.volume_db=linear_to_db(.43*gain())
		voices.splash.play()
	var bank=last_bank if last_bank!=null else launch_point
	if bank==null:bank=channel.restore(Vector2(p.x,p.z))
	p=Vector3(bank.x,0,bank.y)
	p.y=host.terrain.elevation(p)+.96
	body.position=p
	body.velocity=Vector3.ZERO
	if campaign:host.get_parent().veil.land()
	reset()
	guard=bank.direction_to(row[0])
	flapping=.32
	rescue_count+=1

func move(previous,dt):
	var actor=host.player
	var p=Vector2(actor.position.x,actor.position.z)
	var start=Vector2(previous.x,previous.z)
	var app=host.get_parent()
	var air=app.veil if campaign else null
	var held=air.held if campaign else Input.is_physical_key_pressed(KEY_SPACE)
	var row=channel.near(p,4.)
	if not row or channel.deck(p):
		reset()
		return
	if actor.velocity.y>1. and not lift and not wet:
		lift=true
		launch_point=start
		input_time=0.
	if lift and held:input_time+=dt
	var in_water=row[4]<row[2]
	if not in_water and wet:
		var opposite=(launch_point-row[0]).dot(row[1])*(p-row[0]).dot(row[1])<0.
		if opposite:
			if not lift or input_time<.41 or actor.position.y-.9<row[3]-.04:
				recover(row)
				return
			completed+=1
			for site in channel.flights:
				if p.distance_to(site[0])<5.:guided=true
		wet=false
		last_bank=null
		launch_point=null
		lift=false
	if in_water:
		if launch_point==null:launch_point=start
		wet=true
		if actor.is_on_floor() or actor.position.y-.9<=row[3]+.012 or not lift:recover(row)
	elif actor.is_on_floor():
		if row[4]>=row[2]+.30:last_bank=p
		launch_point=p
		lift=false
		input_time=0.
