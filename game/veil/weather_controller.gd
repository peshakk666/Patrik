extends Node3D
const LABELS=["Plynulé změny","Jasno","Zataženo","Ranní mlha","Hustá údolní mlha","Drobný déšť","Průtrž","Bouřka","Vítr","Měsíční noc","Mystická noc","Zlatý soumrak","Fialový soumrak"]
# rainfall, fog coefficient, wind, palette override, cloud cover
const SKY=[[0.,1.,.51,-1,0.],[0.,.78,.44,-1,-.25],[0.,1.4,.63,1,.48],[0.,2.2,.26,0,.2],[0.,1.12,.15,5,.36],[.36,1.75,.7,-1,.37],[.87,2.1,1.1,1,.53],[1.,2.35,1.54,4,.63],[0.,1.23,1.84,-1,.1],[0.,.8,.22,4,-.23],[0.,1.2,.28,6,-.13],[0.,1.,.47,2,.14],[0.,1.,.48,3,.03]]
var w
var a
var clock=0.
var delay=95.
var forecast=0
var rain=0.
var fog=1.
var clouds=0.
var flash=0.
var storm=8.
var sky=[]
var shower=CPUParticles3D.new()
var wash=AudioStreamPlayer.new()
var thunder=AudioStreamPlayer.new()
var foot=Vector3.ZERO
var step_age=2.
var tick=0.
var key=0
var haze=Node3D.new()
var wisps=ShaderMaterial.new()
var rock_view=false
func setup(owner):
	w=owner
	a=w.veil
	sky=palette(w.options.atmosphere)
	add_child(wash)
	add_child(thunder)
	thunder.stream=preload("res://assets/audio/thunder.wav")
	var clip=preload("res://veil/rain.wav").duplicate()
	clip.loop_mode=AudioStreamWAV.LOOP_FORWARD
	clip.loop_end=int(clip.get_length()*clip.mix_rate)
	wash.stream=clip
	var mesh=BoxMesh.new()
	mesh.size=Vector3(.013,.29,.013)
	var mat=StandardMaterial3D.new()
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color=Color(.62,.85,.98,.46)
	mesh.material=mat
	add_child(haze)
	wisps.shader=preload("res://veil/drift.gdshader")
	for i in 4:
		var plane=PlaneMesh.new()
		plane.size=Vector2(12.,7.)
		var n=w.forge.show_mesh(haze,plane,Vector3(-3.+1.8*i,.2+.39*i,1.3*sin(i*1.8)),Vector3.ONE,wisps)
		n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shower.mesh=mesh
	shower.emitting=false
	shower.amount=650
	shower.lifetime=1.55
	shower.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	shower.emission_box_extents=Vector3(14,1.2,14)
	shower.gravity=Vector3(1,-19,0)
	shower.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(shower)
func palette(i):
	var r=w.env.PALETTE[i]
	return [Color(r[0]),Color(r[1]),Color(r[2]),Color(r[3]),r[4],r[5],r[6]]
func forced():
	return w.memory.get("rain",false) or w.byti.s.node=="sad.desti"
func _process(dt):
	if w==null:return
	var inside=w.rpg.inside()
	var village=w.in_village()
	var playing=not (w.title or inside or w.editing or w.loading)
	shower.visible=playing and not village
	haze.visible=false
	if not playing:
		wash.stop()
		thunder.stop()
		shower.emitting=false
		return
	if w.ui.section!="play":return
	dt*=a.scale_time()
	delay-=dt
	clock+=dt
	if delay<=0.:
		delay=randf_range(89.,174.)
		forecast=[1,2,3,4,5,6,7,8,1,1,0].pick_random()
	key=6 if forced() else w.options.weather if w.options.weather else forecast
	var row=SKY[key]
	var local_rain=w.village.weather.wet if village and not forced() and w.options.weather==0 else row[0]
	rain=move_toward(rain,local_rain,dt*(.6 if forced() else .11))
	a.wind=move_toward(a.wind,row[2],dt*.23)
	fog=move_toward(fog,row[1],dt*.18)
	clouds=move_toward(clouds,row[4],dt*.096)
	step_age+=dt
	var focal=w.byti.point("pond.water") if village else w.ruins.SHRINE
	if w.options.fog and w.options.mist>0. and w.byti.here().distance_to(focal)<22.:
		haze.visible=true
		haze.position=w.chapter.ground(focal)
		wisps.set_shader_parameter("strength",minf(.59,w.options.mist*(.23+fog*.042)))
		wisps.set_shader_parameter("motion",0. if a.reduced() else 1.)
	if village:
		wash.stop()
		w.village.weather.elohim_mix=w.options.ambience*a.spirit.duck
		var m=w.forge.mats.get("tarn")
		if m:
			var p=w.village.player.position
			if w.village.player.is_on_floor() and p.distance_to(foot)>.41:
				foot=p
				step_age=0.
				m.set_shader_parameter("foot",foot)
			m.set_shader_parameter("step_time",minf(step_age,2.))
			m.set_shader_parameter("rain",rain)
			m.set_shader_parameter("sight",a.visual)
			m.set_shader_parameter("quality",w.options.water)
		return
	flash=move_toward(flash,0.,dt*3.)
	if key==7:
		storm-=dt
		if storm<=0.:
			storm=randf_range(8.,18.)
			if not a.reduced():flash=.68
			thunder.volume_db=linear_to_db(maxf(.0001,w.options.ambience*.5))
			thunder.play()
	shower.emitting=rain>.03
	if shower.emitting:
		shower.position=w.hero.position+Vector3.UP*10.
		shower.mesh.material.albedo_color=Color(.62,.85,.98,rain*(.26 if a.reduced() else .57))
		shower.gravity=Vector3(1.7*a.wind,-17.,.2)
		if not wash.playing:wash.play()
	else:wash.stop()
	wash.volume_db=linear_to_db(maxf(.00001,rain*.34*w.options.ambience*a.spirit.duck))
	tick+=dt
	if tick<.07:return
	var target=palette(row[3] if row[3]>=0 else w.options.atmosphere)
	for i in 7:sky[i]=lerp(sky[i],target[i],minf(tick*.57,1.))
	tick=0.
	var env=w.env.environment
	var sight=a.visual
	var near_rocks=1.-smoothstep(8.,41.,w.point().distance_to(w.ruins.SHRINE))
	var h=sky[0].lerp(Color("58bdb9"),sight*.49)
	var z=sky[1].lerp(Color("30215c"),sight*.65)
	env.fog_density=sky[5]*fog*w.options.mist*(1.+.45*sight+.48*near_rocks)
	var sunset=(1.-smoothstep(28.,80.,w.point().length()))*float(w.options.atmosphere in [2,3])
	var hollow=clampf(-w.hero.position.y/106.,0.,1.)*float(w.options.atmosphere==0)
	env.fog_density*=1.+hollow*.33
	env.fog_light_color=h.lerp(z,.49).lerp(Color("daad8a"),.24*sunset).lerp(Color("7aa8c3"),.19*near_rocks)
	env.ambient_light_color=sky[2].lerp(Color("a0bce2"),sight*.6)
	w.env.sun.light_color=sky[3].lerp(Color("ffb578"),sunset*.39).lerp(Color("8ebdf5"),near_rocks*.25)
	w.env.sun.light_energy=sky[4]*(1.-rain*.38)+flash
	var mat=w.env.sky_mat
	mat.set_shader_parameter("night",sky[6]+.15*sight)
	mat.set_shader_parameter("horizon",h)
	mat.set_shader_parameter("zenith",z)
	mat.set_shader_parameter("clouds_bias",clouds)
	mat.set_shader_parameter("moon_age",clock*.002)
	mat.set_shader_parameter("quiet",a.reduced())
	mat.set_shader_parameter("reveal",float(w.byti.s.has("f5"))*w.options.magic)
	w.geo.woods.foliage.set_shader_parameter("force",a.wind*(.044 if a.reduced() else .24))
	w.geo.ground_mat.set_shader_parameter("rain",rain)
	w.geo.ground_mat.set_shader_parameter("detail",w.options.water)
	var stone=w.forge.mats.cliff
	stone.set_shader_parameter("detail",w.options.stone)
	stone.set_shader_parameter("rain",rain)
	for mat_bark in w.geo.woods.bark:mat_bark.set_shader_parameter("wet",rain)
	for id in ["rock","wall","bark","stone","dirt"]:
		w.forge.pbr(id).roughness=1.-rain*.54
