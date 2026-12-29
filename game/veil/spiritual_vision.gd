extends Node
var a
var w
var b
var canvas=CanvasLayer.new()
var screen=ColorRect.new()
var veil=ShaderMaterial.new()
var breathing=AudioStreamPlayer.new()
var bell=AudioStreamPlayer3D.new()
var near_sound=AudioStreamPlayer3D.new()
const TRACKS={"rock":preload("res://veil/knock.wav"),"steps":preload("res://veil/path.wav"),"water":preload("res://veil/brook.wav")}
var motes=CPUParticles3D.new()
var duck=1.
var effect=0.
var previous=-1.
func setup(abilities):
	a=abilities
	w=a.w
	b=w.byti
	canvas.layer=3
	add_child(canvas)
	canvas.add_child(screen)
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen.mouse_filter=Control.MOUSE_FILTER_IGNORE
	veil.shader=preload("res://veil/sight.gdshader")
	screen.material=veil
	screen.hide()
	add_child(breathing)
	var clip=preload("res://veil/breath.wav").duplicate()
	clip.loop_mode=AudioStreamWAV.LOOP_FORWARD
	clip.loop_end=int(clip.get_length()*clip.mix_rate)
	breathing.stream=clip
	add_child(bell)
	bell.stream=preload("res://veil/overtone.wav")
	bell.unit_size=8.
	bell.max_distance=50.
	# Dedicated wet path, never send a line of dialogue to it.
	var index=AudioServer.get_bus_index("Otisk")
	if index<0:
		AudioServer.add_bus()
		index=AudioServer.bus_count-1
		AudioServer.set_bus_name(index,"Otisk")
		var rev=AudioEffectReverb.new()
		rev.room_size=.82
		rev.wet=.29
		AudioServer.add_bus_effect(index,rev)
	bell.bus="Otisk"
	add_child(near_sound)
	near_sound.bus="Otisk"
	near_sound.unit_size=8.
	near_sound.max_distance=42.
	add_child(motes)
	motes.emitting=false
	motes.amount=38
	motes.lifetime=2.9
	motes.mesh=w.forge.unit_ball.duplicate()
	motes.mesh.material=w.forge.mat("b8f5db",2.)
	motes.emission_shape=CPUParticles3D.EMISSION_SHAPE_SPHERE
	motes.emission_sphere_radius=.84
	motes.gravity=Vector3.UP*.15
	motes.initial_velocity_max=.36
	motes.scale_amount_min=.011
	motes.scale_amount_max=.043
func reset():
	a.visual=0.
	duck=1.
	effect=0.
	screen.hide()
	previous=-1.
	motes.emitting=false
	breathing.stop()
	bell.stop()
	near_sound.stop()
func chime(p,pitch):
	bell.position=p+Vector3.UP
	bell.pitch_scale=pitch
	bell.volume_db=linear_to_db(maxf(.00001,w.options.spirit_audio*.62))
	bell.play()
func listen():
	var text="Vítr se opírá do peří."
	var point=a.floor_at()
	var pitch=.64
	var sample=""
	if w.rpg.inside() or b.near("coop.latch"):
		text="Kov o kámen    ·    ●   ·   ●   ·   ●   ◇"
		pitch=.55
		sample="rock"
	elif a.zone=="hrad" and w.ruins.maze.last in [5,7]:
		if w.options.sound_cues:w.ui.note("Od skály se vrací tři hlasy    ·    nízký   ↑   vysoký   ↓   střední")
		if w.ruins.maze.beats==0:w.ruins.maze.play_scale()
		return
	elif a.zone=="hrad" and b.here().distance_to(w.ruins.SHRINE)<29.:
		sample="rock"
		var nearest="rock.quartz"
		for id in ["rock.amethyst","rock.olivine"]:
			if b.here().distance_to(b.point(id))<b.here().distance_to(b.point(nearest)):nearest=id
		point=b.sites.pos(nearest)
		pitch={"rock.olivine":.75,"rock.quartz":1.,"rock.amethyst":1.5}[nearest]
		text=b.s.db.objects[nearest].label+"    ·    tři lehké údery, pod nimi dva těžké"
		if b.s.has("f2"):text+="    /    %d Hz"%roundi(432*pitch)
		if a.resonance>0.:a.memory.seen["quint"]=true
	elif a.zone=="obec":
		point=b.sites.pos("pond.water") if b.here().y<0 else b.sites.pos("garden.drain")
		if point.distance_to(a.floor_at())>28.:
			sample="steps"
			point=a.floor_at()+Vector3(3.,0.,-5.)
			text="Kroky se na chvíli zastavily."
		else:
			text="Voda přebíhá přes kameny."
			sample="water"
	if w.options.sound_cues:w.ui.note(text)
	if not b.pulse.mode.is_empty():return
	if sample!="":
		near_sound.stream=TRACKS[sample]
		near_sound.position=point+Vector3.UP*.29
		near_sound.volume_db=linear_to_db(maxf(.00001,w.options.spirit_audio*.47))
		near_sound.play()
	if sample=="" or (sample=="rock" and b.s.has("f2")):chime(point,pitch)
func _process(dt):
	if w==null:return
	var enabled=a.free_to_play()
	if not enabled and near_sound.playing:near_sound.stop()
	var awake=enabled and b.s.has("f1") and (a.vision_requested or a.meditation>=a.meditate_time())
	a.visual=move_toward(a.visual,1. if awake else 0.,dt/.72)
	var t=smoothstep(0.,1.,a.visual)
	if previous!=t:
		previous=t
		RenderingServer.global_shader_parameter_set("vi_breath",t*w.options.magic*(1. if b.s.has("f3") else .23))
	effect=move_toward(effect,maxf(t,.56 if enabled and (a.listening or a.meditation>0.) else 0.),dt*2.)
	duck=1.-.52*effect
	screen.visible=t>.001 and enabled
	if screen.visible:
		veil.set_shader_parameter("amount",t)
		veil.set_shader_parameter("power",w.options.magic*(.45 if a.reduced() else 1.))
		veil.set_shader_parameter("detail",int(w.options.sight_quality))
		veil.set_shader_parameter("motion",0. if a.reduced() else 1.)
		motes.position=a.floor_at()+Vector3.UP*.66
	motes.visible=screen.visible and not a.reduced() and w.options.glow and w.options.magic>0. and w.options.sight_quality>0
	motes.emitting=motes.visible
	if effect>.001:
		breathing.volume_db=linear_to_db(maxf(.00001,w.options.spirit_audio*effect*.29))
		if not breathing.playing:breathing.play()
	else:breathing.stop()
