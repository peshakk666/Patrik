extends Node3D
const ORIGIN=Vector2(2644,-3864)
const Forest=Vector2(-39.85,-80.57)
const Arch=Vector2(-11,-10)
const Exit=Vector2(1985.12,-2601.55)
var keys=preload("res://labyrinth/bindings.gd").new()
var book=preload("res://labyrinth/menu.gd").new()
var weather=preload("res://veil/weather_controller.gd").new()
var veil=preload("res://veil/rooster_abilities.gd").new()
const START_OPTIONS={"season_choice":0,"spirit_audio":.72,"toggle_sight":false,"sight_key":0,"slow":true,"sound_cues":true,"sight_quality":1,"jump_height":.71,"magic":.85,"grass":1.,"fauna":1,"leaf_quality":1,"water":1,"stone":1,"mist":1.,"shade":1,"weather":0,"atmosphere":3,"quality":1,"shadows":true,"glow":true,"fog":true,"radius":2,"density":1.,"music":.72,"effects":.87,"ambience":.73,"ui_volume":.54,"voice":1.,"master":1.,"policy":0,"duck":.15}
var forge=preload("res://echo/forge.gd").new()
var ruins=preload("res://echo/ruins.gd").new()
var geo=preload("res://echo/landscape.gd").new()
var env=preload("res://echo/ether.gd").new()
var byti=preload("res://byti/controller.gd").new()
var chapter=preload("res://flames/chapter.gd").new()
var ui=preload("res://echo/interface.gd").new()
var sound=preload("res://echo/soundscape.gd").new()
var cfg=JSON.parse_string(FileAccess.get_file_as_string("res://echo/config.json"))
var story=JSON.parse_string(FileAccess.get_file_as_string("res://echo/story.json"))
var realm=Node3D.new()
var village
var warming
var scenery
var paused_village
var camera=Camera3D.new()
var follow_height=preload("res://echo/follow_height.gd").new()
var hero=CharacterBody3D.new()
var avatar=preload("res://pilgrimage/bird.gd").new()
var voice=preload("res://rpg/voice.gd").new()
var music=preload("res://pilgrimage/music.gd").new()
var tracker=preload("res://pilgrimage/tracker.gd").new()
var rpg=preload("res://rpg/core.gd").new()
var wild=preload("res://wild/field.gd").new()
var journey=preload("res://pilgrimage/journey.gd").new()
var options=START_OPTIONS.duplicate()
var memory={}
var title=true
var yaw=-1.24
var elevation_angle=PI/4.0
var zoom=12.
var elapsed=0.
var walk=0.
var last_route=-1
var editing=false
var returning=Vector2.ZERO
var guide=true
var from_menu=false
const Saves=preload("res://echo/save_files.gd")
var recovered_slot=""
var save_timer=0.
var trail=[]
var travel=false
var latch=0.
var loading=false
var sight_clock=0.
var limit=0.
var title_position=Vector3(-5.3,1.52,-1.7)
var previous=Vector2.ZERO

func _ready():
	get_window().title="PATRIK, CESTA ZA ELOHIM IX    ·    PAMĚŤ KRAJINY"
	get_tree().auto_accept_quit=false
	options.radius=cfg.stream_radius
	options.density=cfg.density
	options.atmosphere=cfg.atmosphere
	if FileAccess.file_exists("user://ether.json"):
		var cache=JSON.parse_string(FileAccess.get_file_as_string("user://ether.json"))
		if cache is Dictionary:
			for k in options:
				if cache.has(k) and typeof(cache[k])==typeof(options[k]):options[k]=cache[k]
				elif cache.has(k) and cache[k] is float and options[k] is int:options[k]=int(cache[k])
	prefetch()
	add_child(realm)
	realm.add_child(env)
	env.setup()
	realm.add_child(geo)
	geo.setup(forge,cfg)
	realm.add_child(ruins)
	ruins.setup(forge,geo)
	ruins.add_child(ruins.maze)
	ruins.maze.setup(self,geo)
	ruins.add_child(ruins.castle)
	ruins.castle.setup(self,ruins)
	ruins.castle.install_cutaways(ruins)
	realm.add_child(sound)
	sound.setup(options)
	realm.add_child(hero)
	hero.add_child(avatar)
	var c=CollisionShape3D.new()
	c.shape=CapsuleShape3D.new()
	c.shape.height=1.04
	c.shape.radius=.31
	c.position.y=.52
	hero.add_child(c)
	hero.collision_mask=5
	hero.collision_layer=2
	avatar.position.y=.89

	realm.add_child(camera)
	camera.far=580
	camera.near=.075
	for i in 12:
		var mote=forge.ball(realm,Vector3.ZERO,Vector3(.074,.13,.074),forge.mat("abe7cf",1.3))
		trail.append(mote)
	add_child(ui)
	ui.setup(self)
	keys.setup(self)
	book.setup(self)
	add_child(chapter)
	chapter.setup(self)
	add_child(journey)
	journey.setup(self)
	ui.add_child(tracker)
	tracker.setup(self)
	music.process_mode=Node.PROCESS_MODE_ALWAYS
	add_child(music)
	music.setup(self)
	add_child(wild)
	wild.setup(self)
	add_child(rpg)
	rpg.setup(self)
	add_child(voice)
	voice.setup(self)
	voice.studio.process_mode=Node.PROCESS_MODE_ALWAYS
	rpg.workshop.process_mode=Node.PROCESS_MODE_ALWAYS
	add_child(byti)
	byti.setup(self)
	add_child(veil)
	veil.setup(self)
	add_child(weather)
	weather.setup(self)
	apply(false)
	home()
	if OS.get_cmdline_user_args().has("--open-npc-editor") or OS.get_cmdline_user_args().has("--npc-editor"):
		open_editor.call_deferred()

func preset(i):
	for key in ["sight_quality","fauna","leaf_quality","water","stone","shade"]:options[key]=i
	options.grass=[.38,.88,1.2,1.55][i]
	options.magic=[.46,.85,1.,1.24][i]
	options.quality=i
	options.radius=[1,2,3,4][i]
	options.density=[.43,.88,1.13,1.51][i]
	options.shadows=i>0
	options.glow=i>0

func apply(persist=true):
	for key in ["sight_quality","fauna","leaf_quality","water","stone","shade"]:options[key]=clampi(int(options[key]),0,3)
	options.sight_key=clampi(int(options.sight_key),0,2)
	options.jump_height=clampf(float(options.jump_height),.45,.85)
	options.season_choice=clampi(int(options.season_choice),0,4)
	options.weather=clampi(int(options.weather),0,12)
	for key in ["mist","magic","grass","spirit_audio"]:options[key]=clampf(float(options[key]),0.,1.65)
	options.atmosphere=clampi(int(options.atmosphere),0,6)
	options.quality=clampi(int(options.quality),0,3)
	options.radius=clampi(int(options.radius),1,4)
	options.density=clampf(float(options.density),.3,1.65)
	env.apply(options)
	ruins.maze.stone.material.set_shader_parameter("close_up",options.stone>0)
	env.sun.directional_shadow_max_distance=[28.,47.,69.,97.][options.shade]
	ruins.glow.shadow_enabled=options.shadows and options.shade>=2
	ruins.glow.shadow_bias=.046
	ruins.glow.shadow_normal_bias=.85
	ruins.glow.shadow_opacity=.68
	ruins.glow.shadow_blur=1.48
	env.sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL if options.shade<2 else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	get_viewport().positional_shadow_atlas_size=[512,1024,2048,4096][options.shade]
	if geo.radius!=options.radius or geo.density!=options.density or geo.woods.grass_density!=options.grass or geo.woods.detail!=options.leaf_quality:
		geo.clear_tiles()
	geo.woods.grass_density=options.grass
	geo.woods.detail=options.leaf_quality
	weather.shower.amount=[260,570,940,1400][options.quality]
	geo.density=options.density
	geo.radius=options.radius
	for n in ruins.embers:n.emitting=options.glow
	for n in ruins.candles:n.visible=options.glow
	if in_village():village_config()
	else:apply_samples()
	if persist:
		var out=FileAccess.open("user://ether.json",FileAccess.WRITE)
		if out:out.store_string(JSON.stringify(options))

func in_village():
	return is_instance_valid(village) and village.is_inside_tree()

func apply_samples():
	get_viewport().msaa_3d=[Viewport.MSAA_DISABLED,Viewport.MSAA_DISABLED,Viewport.MSAA_2X,Viewport.MSAA_4X][options.quality]

func village_config():
	village.set_quality(clampi(options.quality,0,2))
	apply_samples()
	village.weather.elohim_mix=options.ambience
	village.sun.shadow_enabled=options.shadows
	village.sun.shadow_bias=env.sun.shadow_bias
	village.sun.shadow_normal_bias=env.sun.shadow_normal_bias
	village.sun.shadow_blur=env.sun.shadow_blur
	village.sun.directional_shadow_mode=env.sun.directional_shadow_mode
	village.sun.directional_shadow_max_distance=env.sun.directional_shadow_max_distance
	village.weather.environment.fog_enabled=options.fog
	village.weather.environment.glow_enabled=options.glow
	preload("res://echo/ether.gd").grade(village.weather.environment)
	village.weather.apply_environment()

func prefetch():
	if warming!=null or paused_village!=null or in_village():return
	var path="res://generated/"
	if not FileAccess.file_exists(path+"world.json"):return
	var info=JSON.parse_string(FileAccess.get_file_as_string(path+"world.json"))
	if not info is Dictionary or not info.has("grid_id"):return
	warming=preload("res://terrain.gd").new()
	warming.begin(info,path)
	scenery=preload("res://lany/scenery.gd").new()
	scenery.begin(info,warming.channel.data)

func old_world(point=null):
	if in_village():return
	wild.leave_map()
	remove_child(realm)
	if is_instance_valid(paused_village):
		village=paused_village
		paused_village=null
		add_child(village)
		village.camera.current=true
		village_config()
		village.get_node("Atmosfera").resume_audio()
	else:
		village=preload("res://world.tscn").instantiate()
		if point!=null:village.entry=point-ORIGIN
		if warming!=null:
			scenery.advance(0)
			village.scenery=scenery
			scenery=null
			warming.commit_budget(0)
			village.terrain.free()
			village.terrain=warming
			warming=null
		village.pilgrimage=true
		add_child(village)
		village_config()
		var ambience=preload("res://echo/village_magic.gd").new()
		ambience.name="Atmosfera"
		village.add_child(ambience)
		ambience.setup(village,forge,options)
		if village.weather.day==1 and absf(village.weather.hours-9.5)<.2:
			village.weather.hours=18.26
			village.weather.apply_environment()
	if point!=null:village.teleport_local(point-ORIGIN)
	village.map_ui.minimap_visible=false
	title=false
	play()

func enter_village(south=false):
	if loading:return
	loading=true
	ui.panel("loading","Žernov a Sýkořice",660,142)
	ui.label(ui.card,"Obec se probouzí. Načítám původní mapu a obyvatele…",18,ui.silver)
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		await get_tree().process_frame
	loading=false
	old_world(Vector2(-154.314,212.097)+ORIGIN if south else null)

func new_world():
	veil.cancel()
	voice.stop()
	rpg.leave_cave()
	wild.leave_map()
	if in_village():
		village.residents.save_game()
		remove_child(village)
		paused_village=village
		village=null
		add_child(realm)
		camera.current=true
		sound.ear.make_current()
		Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
		for a in sound.voices.values():
			if not a.playing and DisplayServer.get_name()!="headless":a.play()
	RenderingServer.global_shader_parameter_set("v4_dark",0.)

func release_cached_village():
	if is_instance_valid(paused_village):paused_village.free()
	paused_village=null

func home():
	byti.sites.invalidate()
	byti.ready_to_play=false
	new_world()
	release_cached_village()
	prefetch()
	title=true
	editing=false
	hero.hide()
	hero.position=Vector3(0,-800,0)
	follow_height.contact(hero.position,false)
	geo.update(Vector3.ZERO)
	ruins.castle.focus(hero.position)
	geo.woods.foliage.set_shader_parameter("observer",hero.position)
	ruins.maze.stone.material.set_shader_parameter("observer",hero.position)
	camera.projection=Camera3D.PROJECTION_PERSPECTIVE
	camera.near=.075
	camera.fov=65
	camera.current=true
	title_camera()
	ruins.witness.speaking=false
	for m in trail:m.hide()
	ui.menu()

func title_camera():
	camera.position=title_position+Vector3(.16*sin(elapsed*.13),.04*cos(elapsed*.25),.23*sin(elapsed*.18))
	camera.look_at(camera.position+Vector3(1,.217,.14-.032*sin(elapsed*.18)))

func reset_memory():
	memory={"seen":false,"rain":false,"fragments":{},"decisions":[],"awareness":0,"time":0.}

const START=Vector2(.02,2.38)
func start(place):
	if not OS.get_cmdline_args().has("--script"):place="chapter"
	new_world()
	save_timer=0.
	recovered_slot=""
	keys.running=false
	reset_view()
	reset_memory()
	wild.reset(memory)
	rpg.reset(memory)
	chapter.reset(memory)
	journey.reset(memory)
	tracker.reset(memory)
	byti.reset(memory)
	tracker.select_goal("flames")
	title=false
	if place=="patrik":
		chapter.enabled=true
		await wild.wake()
		return
	if place=="hearth":
		tracker.select_goal("feathers")
		chapter.enabled=true
		chapter.sync()
		journey.go(-1)
		return
	if place=="chapter":
		chapter.enabled=true
		chapter.sync()
		arrive(START)
		ui.note(keys.key("map")+"   mapa cestovních kamenů")
		return
	if place=="road":
		arrive(geo.route[0])
		ui.note("Žernov   ·   "+keys.key("trail")+" následuje pěšinu k hradu. "+keys.key("map")+" otevře mapu.")
		return
	if place in ["village","south"]:
		enter_village(place=="south")
		return
	arrive(Vector2(cfg.forest_start[0],cfg.forest_start[1]) if place=="forest" else ruins.SHRINE)
	ui.note("Mezi dvěma věžemi hoří oheň.  ·  "+keys.key("map")+" otevře mapu.")

func arrive(p):
	new_world()
	title=false
	hero.show()
	sound.steps.reset()
	hero.position=Vector3(p.x,ruins.surface(p),p.y)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=zoom
	geo.update(hero.position)
	previous=p
	sight_clock=0.
	limit=.08
	last_route=-1
	latch=3.
	play()
	follow(1.)

func play():
	byti.journal_open=false
	byti.pulse.stop()
	voice.stop()
	rpg.inventory_open=false
	if in_village():village.process_mode=Node.PROCESS_MODE_INHERIT
	ruins.witness.speaking=false
	avatar.position.y=.89
	avatar.rest=0.
	travel=false
	ui.clear("play")
	ui.hint.text=""
	ui.prompt.text=""
	ui.signpost.text=""

func open_editor():
	if editing or loading:return
	if rpg.inside():
		ui.note("Editor obyvatel lze otevřít po návratu z jeskyně.")
		return
	if ui.section not in ["menu","play","pause"]:return
	if not in_village() and DisplayServer.get_name()!="headless":
		loading=true
		ui.panel("loading","Otevírám editor obyvatel…",656,140)
		ui.label(ui.card,"Načítám domy, pěší síť a vztahy v obci.",18,ui.silver)
		await RenderingServer.frame_post_draw
		await get_tree().process_frame
		loading=false
	if not in_village():
		returning=flat(hero.position)
		from_menu=title
		editing=true
		old_world()
	else:play()
	var entry=village.residents.editor_entry
	entry.create_editor()
	if not village.residents.editor.panel.visible:entry.toggle()

func flat(p):
	return Vector2(p.x,p.z)

func point():
	return flat(village.player.position)+ORIGIN if in_village() else flat(hero.position)

func meditation_close():
	return flat(hero.position).length()<3.35

func approach():
	return flat(hero.position).distance_to(flat(ruins.witness.position))<3.6

func meditate():
	ruins.witness.speaking=false
	ui.resting()
	avatar.rotation.y=atan2(hero.position.x,hero.position.z)

func reflect():
	memory.awareness+=1
	memory.fragments.ember="Za zavřenými víčky padá do trávy první sníh."
	options.atmosphere=6 if int(memory.awareness)%2==1 else 3
	env.apply(options)
	ruins.maze.stone.material.set_shader_parameter("close_up",options.stone>0)
	ui.note("Vzpomínka   ·   "+memory.fragments.ember)

func at_fire():
	if save_path("ohen"):ui.note("Vzpomínka se otiskla do kamene.")

func _input(e):
	if e is InputEventKey and book.active==1 and get_viewport().gui_get_focus_owner() is LineEdit and e.keycode!=KEY_ESCAPE:return
	if e is InputEventKey and not e.pressed:keys.release_key(e)
	if loading or rpg.workshop.visible or (voice.studio and voice.studio.visible):return
	if keys.dispatch(e):
		get_viewport().set_input_as_handled()
		return
	if book.active>=0:return
	if ui.section=="chapter" and e is InputEventMouseButton and byti.key_input(e):
		get_viewport().set_input_as_handled()
		return
	if not e is InputEventKey or not e.pressed or e.echo:return
	if e.keycode==KEY_F8 or e.physical_keycode==KEY_F8 or (e.ctrl_pressed and e.shift_pressed and e.keycode==KEY_I):
		if wild.riding():ui.note("Před úpravou obyvatel sesedni klávesou "+keys.key("fox")+".")
		elif not in_village() or ui.section=="pause":open_editor.call_deferred()
		else:return
		get_viewport().set_input_as_handled()
func reset_view():
	if rpg.inside():rpg.cave.face=0.;rpg.cave.cam.size=10.
	elif in_village():
		village.yaw=-.48
		village.iso_pitch=.82
		village.zoom=16.
		village.pitch=.25
	else:elevation_angle=PI/4.;yaw=-1.24;zoom=12.;sight_clock=0.
func zoom_step(closer):
	var factor=.88 if closer else 1.14
	if rpg.inside():rpg.cave.cam.size=clampf(rpg.cave.cam.size*factor,6.,14.)
	elif in_village():village.zoom=clampf(village.zoom*factor,5.,65.)
	else:zoom=clampf(zoom*factor,5.,54.)
func turn_view(diff):
	if rpg.inside():rpg.cave.face-=diff.x
	elif in_village():village.orbit_camera(diff/.003)
	else:
		yaw=wrapf(yaw-diff.x,-PI,PI)
		elevation_angle=clampf(elevation_angle+diff.y,.29,1.4)
		sight_clock=0.
func back_screen():
	match ui.section:
		"play":
			if in_village():village.process_mode=Node.PROCESS_MODE_DISABLED
			Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
			ui.pause_screen()
		"pause","dialog","rest","atlas","tones","save_failed":play()
		"vista":ruins.castle.resume()
		"chapter":chapter.close()
		"settings":apply();ui.back()
		"paths","slots","music","controls":ui.back()
		"sound","veil_settings":ui.settings()
		"codex":book.back()

func follow(dt):
	var head=hero.position+Vector3.UP*.63
	var above=follow_height.frame(head,dt,veil.reduced())
	follow_height.contact(hero.position,avatar.visible and options.shadows)
	camera.size=lerpf(camera.size,zoom,1. if dt>=.25 else 1.-exp(-dt*9.))
	camera.position=above+Vector3(0,sin(elevation_angle),cos(elevation_angle)).rotated(Vector3.UP,yaw)*34.
	camera.look_at(above)
	ruins.castle.focus(above)
	camera.near=.08
	if above.length_squared()>135.*135.:
		sight_clock-=dt
		if sight_clock<=0:
			sight_clock=.07
			var ray=PhysicsRayQueryParameters3D.create(above,camera.position,1)
			var hit=get_world_3d().direct_space_state.intersect_ray(ray)
			limit=clampf(camera.position.distance_to(hit.position)+.28,.08,32.45) if hit else .08
		camera.near=limit
	geo.woods.foliage.set_shader_parameter("observer",head)
	ruins.maze.stone.material.set_shader_parameter("observer",head)
	for mat in geo.woods.bark:mat.set_shader_parameter("observer",head)

func direction_to(p):
	if p.x< -64. and p.distance_to(ruins.SHRINE)<10.:return Vector2(-62.,-97.65)
	if p.x< -53. and p.distance_to(ruins.SHRINE)<25.:return Vector2(-52.,-94.)
	if p.x< -41. and p.distance_to(ruins.SHRINE)<41.:return Forest
	var dest=Vector2.ZERO
	var nearest=INF
	var idx=0
	for i in range(geo.route.size()-1):
		var a=geo.route[i]
		var b=geo.route[i+1]
		var q=Geometry2D.get_closest_point_to_segment(p,a,b)
		if p.distance_squared_to(q)<nearest:
			idx=i
			nearest=p.distance_squared_to(q)
			dest=q
	if nearest<1.6:
		dest=geo.route[idx+1]
		if p.distance_to(dest)<1. and idx+2<geo.route.size():dest=geo.route[idx+2]
	last_route=idx
	return dest

func move_to(delta):
	if delta.is_zero_approx():return 0.
	var p=flat(hero.position)
	var desired=p+delta
	if not geo.inside(desired):return 0.
	var next=ruins.surface(desired)
	if next-hero.position.y>.36 or (not veil.flying and absf(next-hero.position.y)>.36):return 0.
	var motion=Vector3(delta.x,0,delta.y)
	var hit=hero.move_and_collide(motion)
	if hit:hero.move_and_collide(hit.get_remainder().slide(hit.get_normal()))
	var actual=flat(hero.position)
	var y=ruins.surface(actual)
	if y-hero.position.y>.39 or (not veil.flying and absf(y-hero.position.y)>.39) or not geo.inside(actual):
		hero.position=Vector3(p.x,hero.position.y,p.y)
		return 0.
	hero.position.y=maxf(y,hero.position.y) if veil.flying else y
	return actual.distance_to(p)

func pilot(dt,p):
	var turn=int(keys.held(KEY_RIGHT))-int(keys.held(KEY_Q))
	yaw+=turn*dt*(.52 if veil.meditation>0. else 1.61)
	var x=int(keys.held(KEY_D))-int(keys.held(KEY_A))
	var z=int(keys.held(KEY_S))-int(keys.held(KEY_W))
	var dir=Vector2(x,z).normalized().rotated(-yaw)
	if dir!=Vector2.ZERO:travel=false
	var target=direction_to(p)
	if travel:
		dir=p.direction_to(target)
		if p.length()<2.4:travel=false;dir=Vector2.ZERO
	var speed=6.9 if keys.held(KEY_SHIFT) else 3.65
	var direction=Vector3(dir.x,0,dir.y)
	veil.castle_air(direction,dt)
	var velocity=veil.motion(direction,speed,dt)
	var distance=move_to(flat(velocity)*dt)
	if distance<.001 and travel:
		travel=false
		ui.note("Cestu něco blokuje. Obejdi překážku a znovu stiskni "+keys.key("trail")+".")
	avatar.animate(velocity.normalized() if distance>.001 else Vector3.ZERO,distance/dt,dt)
	follow(dt)
	show_guide(p,target)
	return distance

func show_guide(p,target):
	for i in trail.size():
		var n=trail[i]
		n.visible=guide and not byti.hidden and p.length()>4.2 and travel
		if not n.visible:continue
		var d=fmod(.6*i+elapsed*.49,7.2)
		var at=p.move_toward(target,d)
		n.visible=d>.59 and d<p.distance_to(target)
		n.position=geo.ground(at.x,at.y)+Vector3.UP*(.24+.06*sin(d+elapsed))
	ui.signpost.text=""
	if guide and travel and not byti.hidden:
		var where="T R O S K Y" if p.length()<49 else ("K R U H   T I C H A" if p.distance_to(ruins.SHRINE)<24 else "Č E S K Ý   R Á J")
		ui.signpost.text=where+("    ·    k ohni %.0f m"%p.length() if p.length()>32 else "")

func _physics_process(dt):
	if loading or rpg.inside() or ui.section=="":return
	latch=maxf(0,latch-dt)
	if in_village():
		if editing:
			var e=village.residents.editor
			if e and not e.panel.visible and not is_instance_valid(e.picker) and village.residents.following=="":
				editing=false
				if from_menu:home()
				else:arrive(returning)
			return
		if ui.section=="play" and (wild.riding() or not is_instance_valid(village.car)) and point().y> -2570. and absf(point().x-1970.)<80:
			if wild.riding():wild.transfer(point(),false)
			else:arrive(point())
			ui.note("Za vsí    ·    "+keys.key("trail")+"   následovat pěšinu    ·    "+keys.key("map")+"   atlas")
		return
	elapsed+=dt
	var distance=0.
	var p=flat(hero.position)
	if title:
		title_camera()
		geo.update(Vector3.ZERO)
	elif ui.section=="play":
		if latch<=0. and p.y< -2599 and p.y> -2620 and absf(p.x-1985)<76 and previous.y>p.y and not travel:
			if wild.riding():wild.transfer(p,true)
			else:old_world(p)
			return
		previous=p
		geo.update(hero.position)
		if wild.riding():wild.steer(dt)
		else:distance=pilot(dt,p)
		ruins.maze.tick(flat(hero.position),dt)
		var slow=p.distance_to(ruins.SHRINE)<13.
		memory.time+=dt*(.19 if slow else 1.)
		if slow and not memory.fragments.has("circle"):
			memory.fragments.circle="Na devět úderů srdce připadl jediný krok."
			ui.note(memory.fragments.circle)

	elif ui.section=="rest":
		avatar.rest=lerpf(avatar.rest,1.,minf(1.,dt*4.))
		avatar.animate(Vector3.ZERO,0.,dt)
	var eye=camera.position if title else hero.position
	ruins.castle.tick(dt)
	ruins.tick(dt*veil.scale_time(),eye,veil.reduced())
	var panorama=ui.section=="vista" or title
	env.environment.fog_height=eye.y-5. if not panorama else -65.
	env.environment.fog_height_density=.002 if panorama else .018
	if panorama:env.environment.fog_density=.0022*options.mist
	sound.duck=veil.spirit.duck
	sound.tick(dt,eye,0. if veil.flying else distance,geo.soil.get_pixelv(geo.pixel(eye.x,eye.z)),camera.basis,weather.rain,weather.sky[6])

func _process(dt):
	if warming!=null:
		var deadline=Time.get_ticks_usec()+1700
		if warming.baking.is_started() or not warming.prepared.is_empty():warming.commit_budget(1700)
		var left=deadline-Time.get_ticks_usec()
		if left>0:scenery.advance(left)
	if ui.section=="play" and not editing:
		save_timer+=dt
		if save_timer>95.:
			save_timer=0.
			save_path("pout")

func manual_save():
	ui.note("Cesta uložena." if save_path("pout") else "Uložení selhalo.")

func save_path(slot):
	if not byti.ready_to_play:return false
	byti.sync()
	if title or editing:return false
	if in_village():village.residents.save_game()
	var p=point()
	if in_village():p=village.river.safe_save(p-ORIGIN)+ORIGIN
	chapter.sync()
	journey.sync()
	tracker.sync()
	wild.sync()
	rpg.sync()
	var record={"version":1,"when":Time.get_datetime_string_from_system(false,true),"point":[p.x,p.y],"village":in_village(),"memory":memory,"yaw":yaw,"pitch":elevation_angle,"zoom":zoom,"sky":options.atmosphere}
	record.serial=int(Time.get_unix_time_from_system()*1000000.)
	if in_village():
		record.village_view={"yaw":village.yaw,"iso_pitch":village.iso_pitch,"pitch":village.pitch,"zoom":village.zoom,"mode":village.camera_mode}
	var prior=read_save(slot) if FileAccess.file_exists(Saves.filename(slot)) else {}
	if not Saves.write(slot,record,prior,recovered_slot==slot):return false
	if recovered_slot==slot:recovered_slot=""
	save_timer=0.
	return true

func read_save(slot):
	var path=Saves.source(slot)
	if not FileAccess.file_exists(path):return {}
	var parser=JSON.new()
	if parser.parse(FileAccess.get_file_as_string(path))!=OK:return {}
	var s=parser.data
	if not s is Dictionary or s.get("version")!=1:return {}
	for k in ["point","village","memory","sky","when","zoom","yaw"]:
		if not s.has(k):return {}
	if not s.point is Array or s.point.size()!=2 or not s.memory is Dictionary:return {}
	if not s.point[0] is float or not s.point[1] is float:return {}
	if not geo.inside(Vector2(s.point[0],s.point[1])):return {}
	if not s.when is String or not s.village is bool:return {}
	for k in ["zoom","yaw","sky"]:
		if not s[k] is float or not is_finite(s[k]):return {}
	if s.sky<0 or s.sky>6 or s.zoom<5 or s.zoom>54:return {}
	if s.village and (Vector2(s.point[0],s.point[1])-ORIGIN).abs().x>900:return {}
	if s.village and (Vector2(s.point[0],s.point[1])-ORIGIN).abs().y>1350:return {}
	for k in ["seen","time","fragments","decisions","rain","awareness"]:
		if not s.memory.has(k):return {}
	if not s.memory.decisions is Array or not s.memory.fragments is Dictionary or not s.memory.awareness is float or not s.memory.time is float:return {}
	var story=byti.State.new()
	if not story.restore(s.memory.get(byti.KEY)):return {}
	if not Saves.valid_extensions(s,story,rpg.defs):return {}
	return s

func latest():
	var newest={}
	var result="pout"
	for slot in ["pout","ohen"]:
		var candidate=read_save(slot)
		if candidate.is_empty():
			slot+=".bak"
			candidate=read_save(slot)
		if candidate.is_empty():continue
		if newest.is_empty() or candidate.when>newest.when or (candidate.when==newest.when and candidate.get("serial",0)>newest.get("serial",0)):
			newest=candidate
			result=slot
	return result

func has_save():
	return not read_save(latest()).is_empty()

func resume_path():
	load_path(latest())

func load_path(slot):
	var s=read_save(slot)
	if s.is_empty():ui.note("Tuto cestu se nepodařilo načíst.");return
	save_timer=0.
	keys.running=false
	recovered_slot=""
	if slot.ends_with(".bak") and Saves.unreadable(slot.trim_suffix(".bak")):
		recovered_slot=slot.trim_suffix(".bak")
	rpg.reset(s.memory)
	wild.reset(s.memory)
	memory=s.memory
	chapter.reset(memory)
	journey.reset(memory)
	tracker.reset(memory)
	byti.reset(memory)
	yaw=s.yaw
	elevation_angle=clampf(s.pitch,.29,1.4) if s.get("pitch") is float else PI/4.
	zoom=s.zoom
	options.atmosphere=int(s.sky)
	env.apply(options)
	ruins.maze.stone.material.set_shader_parameter("close_up",options.stone>0)
	var p=Vector2(s.point[0],s.point[1])
	if s.village:
		new_world()
		old_world(p)
		var view=s.get("village_view",{})
		if view:
			village.yaw=view.get("yaw",village.yaw)
			village.iso_pitch=clampf(view.get("iso_pitch",village.iso_pitch),.12,1.43)
			village.pitch=clampf(view.get("pitch",village.pitch),-1.30,1.34)
			village.zoom=clampf(view.get("zoom",village.zoom),5.,135.)
			village.set_camera_mode(clampi(int(view.get("mode",0)),0,2))
			village.move_camera(1.)
	else:
		arrive(p)
		if not rpg.data.get("underground",false) and (p.length()<95 or ruins.maze.reserved(p,400.)):
			geo.update(hero.position,true)
			ruins.castle.secure(p)
	if rpg.data.get("underground",false) and not in_village():rpg.enter(true)
	elif wild.state.get("hitched",false)==true:
		wild.pending=1
		wild.pending_angle=float(wild.state.get("angle",0.))
	elif wild.state.get("intro",false) and not wild.state.get("called",false) and in_village() and wild.at().distance_to(wild.PLACES[0][3])<10.:
		wild.opening=true

	if slot.ends_with(".bak"):ui.note("Načtena záložní cesta    ·    "+s.when)

var closing=false
func leave():
	if closing:return
	closing=true
	loading=true
	if not title and not editing:save_path("pout")
	set_process(false)
	set_physics_process(false)
	music.active=false
	await drain_audio()
	get_tree().quit()

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT:veil.release();keys.running=false
	if what==NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready():leave()

func _exit_tree():
	if scenery!=null:
		scenery.discard()
		scenery=null
	if warming!=null:
		warming.stop_baking()
		warming.free()
		warming=null
	release_cached_village()
	music.stop()
	if not realm.is_inside_tree() and realm.get_parent()==null:realm.free()

# Give the audio thread time to retire stream playbacks before freeing the scene.
func drain_audio():
	for type in ["AudioStreamPlayer","AudioStreamPlayer3D","AudioStreamPlayer2D"]:
		for node in find_children("*",type,true,false):
			node.stop()
	var end=Time.get_ticks_msec()+260
	while Time.get_ticks_msec()<end:await get_tree().process_frame
