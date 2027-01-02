extends Node3D
## All time, weather and season effects run locally; no external assets required.
const SEASONS=["Jaro","Léto","Podzim","Zima"]
const WEATHER=["Jasno","Déšť","Bouřka","Údolní mlha"]
# Override the picture independently of the clock driving villagers and quests.
var override_mode:=-1
var target_wet:=-1.
var breeze:=-1.
var sky_bias:=0.
var veil_night:=-1.
var veil_hue:=Color.WHITE
var veil_weight:=0.
var dusk_weight:=0.
var grading_elevation:=32.
var grading_azimuth:=0.
var veil_sun:=Color.WHITE
func scenery(w,dt:float):
	var manual:int=6 if w.weather.forced() else w.options.weather
	override_mode=2 if manual==7 else 1 if manual in [5,6] else 3 if manual in [3,4] else 0 if manual else -1
	target_wet=w.weather.SKY[manual][0] if manual else -1.
	quiet=w.veil.reduced()
	season_override=w.options.season_choice-1
	breeze=w.veil.wind*(.25 if quiet else 1.)
	sky_bias=move_toward(sky_bias,w.weather.SKY[manual][4] if manual in [1,2,8] else 0.,dt*.12)
	var mode:int=w.weather.SKY[manual][3]
	var grading:=mode>=0
	veil_weight=move_toward(veil_weight,float(grading),dt*.27)
	if grading:
		var row=w.env.PALETTE[mode]
		veil_hue=veil_hue.lerp(Color(row[0]),minf(1.,dt*1.35))
		veil_night=move_toward(maxf(0.,veil_night),minf(row[6],1.),dt*.32)
		# The illustrated sky can be locked while village schedules continue.
		# Rotate the light over the horizon instead of rotating the game clock.
		var amount:=1.-exp(-dt*1.6)
		grading_elevation=lerpf(grading_elevation,[19.,49.,21.,17.,39.,26.,34.][mode],amount)
		grading_azimuth=lerp_angle(grading_azimuth,deg_to_rad([12.,58.,148.,137.,-68.,54.,-38.][mode]),amount)
		veil_sun=veil_sun.lerp(Color(row[3]),amount)
	dusk_weight=move_toward(dusk_weight,float(manual in [11,12]),dt*.43)

var season_override:=-1
var quiet:=false
var hours:=9.5
var day:=1
var season:=1
var weather:=0
var quality:=1
var auto_weather:=true
var wet:=0.0
var flash:=0.0
var daylight:=1.0
var weather_timer:=95.0
var lightning_timer:=9.0
var thunder_delay:=-1.0
var accumulator:=0.0
var rng:=RandomNumberGenerator.new()
var sun:DirectionalLight3D
var moon:=DirectionalLight3D.new()
var environment:Environment
var sky_material:ShaderMaterial
var cloud_offset:=0.0
var rain:=CPUParticles3D.new()
var rain_mesh:=BoxMesh.new()
var snow_mesh:=SphereMesh.new()
var audio:Dictionary={}
var muted:=false
var elohim_mix=1.0
var last_snow:=false

func setup(light:DirectionalLight3D,env:Environment,sky:ShaderMaterial):
	sun=light
	environment=env
	sky_material=sky
	rng.seed=180927
	moon.rotation_degrees=Vector3(-42,138,0)
	moon.light_color=Color("#a6c5ff")
	moon.light_energy=.07
	add_child(moon)
	rain.emitting=false
	rain.amount=650
	rain.lifetime=1.6
	rain.local_coords=false
	rain.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	rain.emission_box_extents=Vector3(32,5,32)
	rain.direction=Vector3(.15,-1,.1)
	rain.spread=5.0
	rain.gravity=Vector3(0,-12,0)
	rain.initial_velocity_min=10
	rain.initial_velocity_max=15
	rain_mesh.size=Vector3(.023,.40,.023)
	var rain_mat:=StandardMaterial3D.new()
	rain_mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	rain_mat.albedo_color=Color(.62,.79,.87,.55)
	rain_mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	rain_mesh.material=rain_mat
	snow_mesh.radius=.055
	snow_mesh.height=.11
	snow_mesh.radial_segments=5
	snow_mesh.rings=2
	var snow_mat:=StandardMaterial3D.new()
	snow_mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	snow_mat.albedo_color=Color("#ecf8ff")
	snow_mesh.material=snow_mat
	rain.mesh=rain_mesh
	rain.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(rain)
	for key in ["wind","birds","night","rain","thunder"]:
		var stream:=load("res://assets/audio/"+key+".wav") as AudioStreamWAV
		if stream==null: continue
		stream=stream.duplicate() as AudioStreamWAV
		if key!="thunder":
			stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
			stream.loop_end=int(stream.get_length()*stream.mix_rate)
		var player:=AudioStreamPlayer.new()
		player.stream=stream
		player.volume_db=-65
		add_child(player)
		audio[key]=player
		if key!="thunder": player.play()
	set_quality(quality)
	apply_environment()

func set_quality(value:int):
	quality=clampi(value,0,2)
	rain.amount=[180,650,1600][quality]
	if sky_material!=null:sky_material.set_shader_parameter("detail_level",float(quality))

func next_season():
	season=(season+1)%4
	apply_environment()

func next_weather():
	weather=(weather+1)%4
	weather_timer=120.
	lightning_timer=3.0
	apply_environment()

func skip_time():
	hours+=3.0
	roll_day()
	apply_environment()

func roll_day():
	while hours>=24.:
		hours-=24.
		day+=1
		if (day-1)%3==0: season=(season+1)%4

func display_season()->int:
	return season if season_override<0 else season_override

func status()->String:
	var minutes:=floori(hours*60.)
	var weather_name:String=WEATHER[weather]
	if display_season()==3 and weather==1: weather_name="Sněžení"
	return "%02d:%02d  ·  Den %d  ·  %s  ·  %s"%[minutes/60,minutes%60,day,SEASONS[display_season()],weather_name]

func set_audio(key:String,volume:float):
	if audio.has(key):
		var player:AudioStreamPlayer=audio[key]
		player.volume_db=linear_to_db(maxf(.0001,0.0 if muted else volume*elohim_mix))

func tick(dt:float,center:Vector3):
	hours+=dt*24./1080.
	cloud_offset=fposmod(cloud_offset+dt*(.0011+wet*.0024),100.0)
	roll_day()
	if override_mode>=0:weather=override_mode
	elif auto_weather:
		weather_timer-=dt
		if weather_timer<=0.:
			var roll:=rng.randf()
			weather=0 if roll<.43 else (1 if roll<.73 else (2 if roll<.85 else 3))
			weather_timer=rng.randf_range(75.,145.)
			lightning_timer=rng.randf_range(3.,11.)
	wet=move_toward(wet,target_wet if target_wet>=0. else (1.0 if weather in [1,2] else 0.0),dt*.10)
	flash=move_toward(flash,0.,dt*5.)
	if weather==2:
		lightning_timer-=dt
		if lightning_timer<=0:
			flash=0.0 if quiet else 2.9
			thunder_delay=rng.randf_range(.35,2.4)
			lightning_timer=rng.randf_range(7.,19.)
	if thunder_delay>=0.:
		thunder_delay-=dt
		if thunder_delay<0. and audio.has("thunder") and not muted:
			audio.thunder.volume_db=-8+linear_to_db(maxf(.0001,elohim_mix))
			audio.thunder.play()
	rain.position=center+Vector3.UP*18.
	accumulator+=dt
	if accumulator>=.10:
		accumulator=0.
		apply_environment()
		set_audio("wind",.30 if weather==0 else .60)
		set_audio("birds",daylight*.64*(1.-wet)*(.20 if display_season()==3 else 1.))
		set_audio("night",(1.-daylight)*.44*(1.-wet)*(.10 if display_season()==3 else 1.))
		set_audio("rain",wet*(.18 if display_season()==3 and weather!=2 else .75))

func apply_environment():
	var displayed:=display_season()
	if sun==null: return
	var arc:=sin((hours-6.)*TAU/24.)
	daylight=lerpf(smoothstep(-.15,.22,arc),1.-maxf(0.,veil_night),veil_weight)
	var twilight:=lerpf(maxf(0.,1.-absf(arc)*3.2)*daylight,.72,dusk_weight)
	var village=get_parent()
	var campaign:bool=village.get("pilgrimage")==true and village.get_parent().has_method("in_village")
	var overcast:float=clampf([0.,.55,.82,.38][weather]+sky_bias,0.,1.)
	var sun_tint:=Color("#fff0ce").lerp(Color("#ffad6e"),twilight)
	var elevation:=maxf(arc*70.,.5)
	var azimuth:=deg_to_rad(hours*15.-105.)
	if campaign:
		elevation=lerpf(maxf(14.,absf(arc)*54.),grading_elevation,veil_weight)
		azimuth=lerp_angle(azimuth,grading_azimuth,veil_weight)
	sun.rotation=Vector3(-deg_to_rad(elevation),azimuth,0.)
	sun.light_color=sun_tint.lerp(Color("#c7d5e0"),overcast*.6)
	sun.light_energy=maxf(0.,arc)*1.3*(1.-overcast*.78)+flash
	moon.light_energy=(1.-daylight)*.18
	var sky_day:=Color("#72afd9").lerp(Color("#889fa6"),overcast)
	var sky_horizon:=Color("#dbe9c5").lerp(Color("#ffc08b"),twilight).lerp(Color("#afb9bb"),overcast)
	var cloud_light:=Color("#a4b9d1").lerp(Color("#fff1d9"),daylight).lerp(Color("#d6dbe0"),overcast*.64)
	var cloud_shadow:=Color("#192b4d").lerp(Color("#91abc1"),daylight).lerp(Color("#596875"),overcast)
	sky_material.set_shader_parameter("sky_top",Color("#111e3d").lerp(sky_day,daylight))
	sky_material.set_shader_parameter("sky_horizon",Color("#37445f").lerp(sky_horizon,daylight))
	sky_material.set_shader_parameter("ground_color",Color("#25364a").lerp(Color("#7d9c67"),daylight))
	sky_material.set_shader_parameter("cloud_light",cloud_light)
	sky_material.set_shader_parameter("cloud_shadow",cloud_shadow)
	sky_material.set_shader_parameter("cloud_cover",clampf([.40,.76,.92,.60][weather]+sky_bias,.12,.98))
	sky_material.set_shader_parameter("cloud_offset",cloud_offset)
	sky_material.set_shader_parameter("daylight",daylight)
	sky_material.set_shader_parameter("sun_direction",sun.global_transform.basis.z.normalized())
	var moon_direction:=Vector3(-sin(hours*TAU/24.),maxf(.12,-arc),cos(hours*TAU/24.)).normalized()
	if campaign:moon_direction=moon_direction.lerp(sun.global_transform.basis.z,1.-daylight).normalized()
	sky_material.set_shader_parameter("moon_direction",moon_direction)
	environment.ambient_light_color=Color("#8ca7db").lerp(Color("#e2edda"),daylight)
	environment.ambient_light_energy=lerpf(.29,.80,daylight)*(1.-overcast*.21)+flash*.24
	environment.fog_light_color=Color("#344962").lerp(sky_horizon,daylight)
	environment.fog_density=[.00065,.0025,.0045,.0031][weather]+(1.-daylight)*.0004
	# Height fog is strongest below the approximate valley elevation (Bpv metres).
	environment.fog_height=345.0
	environment.fog_height_density=.018 if weather==3 else (.006 if weather in [1,2] or twilight>.55 else .0012)
	environment.fog_sky_affect=.26
	environment.fog_sun_scatter=.12
	if campaign:
		village_light(village,twilight,overcast,sky_day,sky_horizon)
	RenderingServer.global_shader_parameter_set("v4_season",float(displayed))
	RenderingServer.global_shader_parameter_set("v4_wind",breeze if breeze>=0. else [.55,.95,1.65,.32][weather])
	RenderingServer.global_shader_parameter_set("v4_wet",wet)
	RenderingServer.global_shader_parameter_set("v4_dark",1.-daylight)
	var snowy:=displayed==3 and weather==1
	if snowy!=last_snow:
		last_snow=snowy
		rain.mesh=snow_mesh if snowy else rain_mesh
		rain.gravity=Vector3(0,-.8,0) if snowy else Vector3(0,-12,0)
		rain.initial_velocity_min=1.2 if snowy else 10.
		rain.initial_velocity_max=2.8 if snowy else 15.
		rain.lifetime=5. if snowy else 1.6
	if not snowy:rain_mesh.material.albedo_color=Color(.62,.79,.87,wet*(.27 if quiet else .55))
	rain.emitting=wet>.04


# Single final light pass shared by clock changes, entering a sector and the
# graphical settings preview. No per-frame writes from village props.
func village_light(village,twilight:float,overcast:float,sky_day:Color,horizon:Color):
	var game=village.get_parent()
	var p:Vector3=village.player.position
	var north:=clampf((-p.z+170.)/700.,0.,1.)
	var dawn:float=(1.-smoothstep(.15,2.,absf(hours-6.75)))*(1.-veil_weight)
	var sight:float=game.veil.visual
	var moisture:=maxf(wet,.42*overcast)
	var obscured:float=game.weather.fog
	var air:=Color("445e82").lerp(Color("877698"),north)
	air=air.lerp(Color("c5cecb"),dawn*.57+moisture*.28)
	air=air.lerp(veil_hue,.41*veil_weight).lerp(Color("655589"),twilight*.30)
	environment.fog_enabled=game.options.fog and game.options.mist>0.
	environment.fog_height=p.y-3.+dawn*2.7
	environment.fog_height_density=(.012+.022*dawn+.006*wet)*game.options.mist
	environment.fog_light_color=air.lerp(Color("60b6af"),.29*sight)
	var base:=.00122 if village.camera_mode==0 else .0062
	environment.fog_density=base*(1.55 if weather==3 else 1.)*game.options.mist*obscured*(1.+.45*sight)
	environment.fog_sky_affect=.13
	environment.fog_sun_scatter=.07+.14*twilight
	var cool:=Color("90a5d9").lerp(Color("bbc8e2"),daylight)
	environment.ambient_light_color=cool.lerp(Color("a999c9"),north*.32).lerp(veil_hue,veil_weight*.10).lerp(Color("9486bc"),twilight*.33)
	environment.ambient_light_energy=lerpf(.30,.53,daylight)+moisture*.075+flash*.18
	# Keep directional relief in moonlight and lose hard highlights in rain.
	moon.light_energy=.105+.065*(1.-daylight)
	sun.light_energy=lerpf(.33,.86,daylight)*(1.-moisture*.64)+flash
	var key:=Color("94b5ff").lerp(Color("ffe7bf"),daylight)
	key=key.lerp(Color("ffc485"),twilight*.66).lerp(veil_sun,veil_weight*.63)
	sun.light_color=key.lerp(Color("c4d0e5"),moisture*.62)
	sky_material.set_shader_parameter("sky_top",Color("181834").lerp(sky_day,daylight*.74))
	var edge:=Color("574974").lerp(horizon,daylight*.84)
	sky_material.set_shader_parameter("sky_horizon",edge.lerp(veil_hue,veil_weight*.82))
