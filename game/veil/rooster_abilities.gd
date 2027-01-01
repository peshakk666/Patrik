extends Node3D
# Ground remains owned by Ruins, village KinematicBody or the cave profile.
const GRAVITY=18.
const TITLES=["Vnímání   ·   Duchovní zrak","Pochybnost   ·   rezonance","Soucit   ·   vzpomínky duší","Odpovědnost   ·   návrat do sadu","Přítomnost   ·   hluboká meditace"]
const BONUS=["Blíž k hlíně   ·   širší okruh nálezů","Ohlas   ·   silnější a delší volání","Letky   ·   delší plachtění a obratnější let","Ztišení   ·   dřívější vstup do meditace"]
const FINDS=[
	["hrad",Vector2(-39,-83),"old_coin","Pod borovicí"],
	["obec",Vector2(62,-755),"mud_note","U studny"],
	["obec",Vector2(-173,201),"wind_seed","Poblíž krmítka"],
	["hrad",Vector2(-47,-90),"glass_chip","Před soutěskou"]]
var w
var b
var memory={}
var zone=""
var launch=false
var held=false
var flying=false
var vertical=0.
var airtime=0.
var heading=Vector3.ZERO
var crow=0.
var cooldown=0.
var scratch=0.
var listening=false
var meditation=0.
var last_note=0.
var dirt
var scar
var scar_time=0.
var call_sound=AudioStreamPlayer3D.new()
var echo=AudioStreamPlayer3D.new()
var rake=AudioStreamPlayer3D.new()
var echo_delay=0.
var resonance=0.
var echo_gain=0.
var last_avatar
var visual=0.
var vision_requested=false
var wind=0.
var layers=preload("res://veil/spiritual_objects.gd").new()
var life=preload("res://veil/ambient_life.gd").new()
var spirit=preload("res://veil/spiritual_vision.gd").new()

func setup(app):
	w=app
	b=w.byti
	process_priority=80
	for p in [call_sound,echo,rake]:
		add_child(p)
		p.unit_size=4.
		p.max_distance=50.
		p.stream=preload("res://veil/scratch.wav") if p==rake else preload("res://veil/crow.wav")
	scar=w.forge.group(self)
	for i in 3:
		w.forge.box(scar,Vector3(.09*i,.01,0),Vector3(.035,.024,.33),w.forge.mat("684439")).rotation.y=i*.26
	scar.hide()
	dirt=CPUParticles3D.new()
	dirt.mesh=w.forge.unit_ball.duplicate()
	dirt.mesh.material=w.forge.mat("996342")
	dirt.emitting=false
	dirt.one_shot=true
	dirt.amount=27
	dirt.lifetime=.62
	dirt.scale_amount_min=.023
	dirt.scale_amount_max=.083
	dirt.initial_velocity_min=.69
	dirt.initial_velocity_max=2.2
	dirt.gravity=Vector3.DOWN*5.
	add_child(dirt)
	add_child(spirit)
	spirit.setup(self)
	add_child(layers)
	layers.setup(self)
	add_child(life)
	life.setup(self)

func reset():
	memory=b.record.get("veil",{})
	if not memory is Dictionary:memory={}
	for k in ["found","seen","souls","garden"]:
		if not memory.get(k) is Dictionary:memory[k]={}
	b.record.veil=memory
	zone=""
	cancel()
	spirit.reset()
	layers.clear()
func cancel():
	held=false
	cave_height=0.
	launch=false
	listening=false
	meditation=0.
	vision_requested=false
	flying=false
	vertical=0.
	airtime=0.
	crow=0.
	scratch=0.
	cooldown=0.
	resonance=0.
	echo_delay=0.
	scar.hide()
	scar_time=0.
	dirt.emitting=false
	for p in [call_sound,echo,rake,spirit.near_sound,spirit.bell]:p.stop()
	if is_instance_valid(last_avatar):
		last_avatar.crow=0.
		last_avatar.scratch=0.
		last_avatar.air=false
		last_avatar.glide=false
		last_avatar.listen=0.
		last_avatar.rest=0.
func bird():
	return w.rpg.cave.hero if w.rpg.inside() else w.village.avatar if w.in_village() else w.avatar
func floor_at():
	if w.rpg.inside():return w.rpg.cave.at(w.rpg.cave.pt.y,b.here().x)
	return w.village.player.position if w.in_village() else w.hero.position
func free_to_play():
	if w.title or w.editing or w.loading or not b.ready_to_play or w.ui.section!="play" or w.wild.riding():return false
	if w.rpg.workshop.visible or (w.voice.studio and w.voice.studio.visible) or (w.music.picker and w.music.picker.visible):return false
	return not w.in_village() or (not b.blocked() and not w.village.free and w.village.car==null and w.village.residents.following=="")
func release():
	listening=false
	held=false
	vision_requested=false
	meditation=0.
	launch=false
func level():
	return w.journey.feathers.size()
func reduced():
	return b.record.get("reduced",false)==true
func scale_time():
	return lerpf(1.,.75,visual) if w.options.slow else 1.
func meditate_time():
	return (1.45 if level()>=4 else 3.2) * (.7 if b.s.has("f5") else 1.)
func binding():
	return w.keys.key("vision")
func transform_key():
	return KEY_SPACE
func key(e):
	if not e is InputEventKey or e.echo:return false
	var k=e.keycode if e.keycode!=0 else e.physical_keycode
	if not e.pressed:
		if k==KEY_F:held=false
		if k==KEY_N:listening=false
		if k==transform_key() and not w.options.toggle_sight:vision_requested=false
		return false
	if not free_to_play() or e.ctrl_pressed or e.alt_pressed:return false
	if k in [KEY_W,KEY_A,KEY_S,KEY_D,KEY_ESCAPE] and meditation>0.:
		meditation=0.
		if k==KEY_ESCAPE:return true
	if e.shift_pressed and k in [KEY_F,KEY_N] and w.in_village():return false
	if k==transform_key():
		if b.s.has("f1"):vision_requested=not vision_requested if w.options.toggle_sight else true
		else:w.ui.note("Duchovní zrak se probudí s prvním plamenem.")
		return true
	if k==KEY_K and flying:return true
	if k not in [KEY_C,KEY_X,KEY_N,KEY_F,KEY_PAGEDOWN]:return false
	if crow>0. or scratch>0.:return true
	if k==KEY_F:
		w.travel=false
		held=true
		launch=not flying
		meditation=0.
		return true
	if flying:return true
	if k==KEY_PAGEDOWN:
		w.travel=false
		meditation=.001 if meditation==0. else 0.
		listening=false
		return true
	meditation=0.
	if k==KEY_C:
		if cooldown<=0.:crow_now()
	elif k==KEY_X:dig()
	else:
		listening=true
		last_note=0.
	return true

func crow_now():
	w.rpg.echoes.call_lute()
	w.rpg.paths.sample(0.,true)
	crow=1.82
	cooldown=4.2
	w.travel=false
	var p=floor_at()
	var rock_area=b.zone()=="hrad" and w.ruins.maze.last in [5,7]
	if rock_area:
		resonance=7. if level()>=2 else 4.
		w.ruins.maze.play_scale()
	var stone=rock_area or w.rpg.inside() or (not w.in_village() and b.here().distance_to(w.ruins.SHRINE)<34.)
	var forest=not w.in_village() and w.sound.zone=="les"
	call_sound.position=p+Vector3.UP
	call_sound.volume_db=linear_to_db(maxf(.00001,w.options.effects*(.76 if level()>=2 else .57)))
	call_sound.play()
	echo_delay=.43 if stone else .23 if forest else .67
	echo_gain=.42 if stone else .16 if forest else .085
	echo.position=p+Vector3(3,2,-3)
	echo.pitch_scale=.957 if stone else .99
	if b.s.has("f2") and b.zone()=="hrad" and b.here().distance_to(w.ruins.SHRINE)<(31. if level()>=2 else 16.):
		resonance=7. if level()>=2 else 4.
		spirit.chime(b.sites.pos("rock.quartz"),1.25)
		w.ui.note("Křemen odpovídá o kvintu výš. Zkus se zaposlouchat.")
func soft():
	if w.rpg.inside():return false
	var p=b.here()
	if w.in_village():
		var t=w.village.terrain
		return not t.is_road(floor_at()) and t.vehicle_allowed(floor_at()) and p.distance_to(b.point("pond.water"))>2.6
	if p.length()<31. or p.distance_to(w.ruins.SHRINE)<13.:return false
	var pixel=w.geo.pixel(p.x,p.y)
	var mask=w.geo.soil.get_pixelv(pixel)
	if mask.r>.46 or mask.b>.7:return false
	for house in w.geo.houses.get(w.geo.tile(p),[]):
		var outline=PackedVector2Array()
		for q in house[1]:outline.append(Vector2(q[0],q[1]))
		if Geometry2D.is_point_in_polygon(p,outline):return false
	return true
func dig():
	if not soft():
		w.ui.note("Tady pařátky nestačí. Zkus měkkou zem vedle cesty.")
		return
	w.travel=false
	scratch=.96
	var p=floor_at()+Vector3.UP*.052
	if w.in_village():p.y=w.village.terrain.elevation(p)+.052
	rake.position=p
	rake.volume_db=linear_to_db(maxf(.00001,w.options.effects*.53))
	rake.play()
	scar.position=p
	scar.show()
	scar_time=6.
	dirt.position=p
	if not reduced():dirt.restart()
	if w.rpg.echoes.dig():return
	for item in FINDS:
		if item[0]!=b.zone() or memory.found.has(item[2]):continue
		if b.here().distance_to(item[1])< (5. if level()>0 else 3.):
			if w.rpg.gain(item[2],1):
				memory.found[item[2]]=true
				w.ui.note("Pod kořeny    ·    "+w.rpg.items[item[2]].name)
			return
	w.ui.note("Je tu jen hlína. A její obyvatelé.")
func peck():
	if free_to_play():bird().peck=.6

func motion(direction:Vector3,speed:float,dt:float):
	if meditation>0. or scratch>0. or crow>0.:return Vector3.ZERO
	if not flying:return direction*speed*(.22 if listening else 1.)
	heading=heading.move_toward(direction,dt*(5.6 if level()>=3 else 3.))
	return heading*minf(4.15,speed)
func fall(v,dt):
	airtime+=dt
	var glide=held and v<0. and airtime<(1.58 if level()>=3 else .99)
	bird().glide=glide
	if glide:return maxf(-1.26,v-dt*3.)
	return v-GRAVITY*dt
func jump_speed():
	return sqrt(2.*GRAVITY*w.options.jump_height)
func takeoff(dir):
	flying=true
	heading=dir
	vertical=jump_speed()
	launch=false
	airtime=0.
func land():
	if flying:bird().landing=1.
	bird().glide=false
	bird().air=false
	flying=false
	vertical=0.
	airtime=0.
func village_motion(player,dir,speed,dt):
	if player.is_on_floor():
		if flying:land()
		if launch:takeoff(dir)
		player.velocity.y=vertical if flying else -.1
	else:
		if not flying:
			flying=true
			heading=dir
		player.velocity.y=fall(player.velocity.y,dt)
	launch=false
	return motion(dir,speed,dt)
func castle_air(dir,dt):
	if launch:takeoff(dir)
	if not flying:return
	var hero=w.hero
	var ground=w.ruins.surface(w.flat(hero.position))
	vertical=fall(vertical,dt)
	var step=maxf(ground-hero.position.y,vertical*dt)
	if hero.move_and_collide(Vector3.UP*step):vertical=0.
	bird().air=true
	if hero.position.y<=ground+.003 and vertical<=0.:
		hero.position.y=ground
		land()
var cave_height=0.
func cave_motion(dir,dt,speed):
	if launch:takeoff(dir)
	if flying:
		vertical=fall(vertical,dt)
		cave_height=maxf(0.,cave_height+vertical*dt)
		bird().air=true
		if cave_height<=0.:land()
	return motion(dir,speed,dt)
func _physics_process(dt):
	if w==null:return
	if b.zone()!=zone:
		cancel()
		cave_height=0.
		zone=b.zone()
	if not free_to_play():
		release()
		return
	last_avatar=bird()
	cooldown=maxf(0.,cooldown-dt)
	resonance=maxf(0.,resonance-dt)
	crow=maxf(0.,crow-dt)
	scratch=maxf(0.,scratch-dt)
	if echo_delay>0.:
		echo_delay-=dt
		if echo_delay<=0.:
			echo.volume_db=call_sound.volume_db+linear_to_db(echo_gain)
			echo.play()
	if scar_time>0.:
		scar_time-=dt
		if scar_time<=0.:scar.hide()
	if meditation>0.:meditation+=dt
	last_avatar.rest=move_toward(last_avatar.rest,1. if meditation>0. else 0.,dt*3.)
	last_avatar.crow=crow
	last_avatar.scratch=scratch
	last_avatar.wind=wind
	last_avatar.listen=move_toward(last_avatar.listen,1. if listening else 0.,dt*5.)
	if listening:
		last_note-=dt
		if last_note<=0.:
			last_note=4.
			spirit.listen()

func knowledge():
	var c=w.chapter
	c.say("Patrikovo poznání","","knowledge")
	var ui=w.ui
	var text=ui.body_text
	text.call(c.ui,"PLAMENY    %d / 5      ·      PERA    %d / 4"%[b.s.count(),level()],ui.gold,17)
	text.call(c.ui,"%s    skok a krátký přelet při podržení     ·     %s    zakokrhat\n%s    hrabat v měkké půdě     ·     %s    zkoumat a klovnout\n%s    naslouchat     ·     %s    usednout, pohybem vstát" % ["jump","crow","dig","use","listen","sit"].map(func(id):return w.keys.key(id)),ui.cream,18)
	if b.s.has("f1"):
		var key=binding()
		text.call(c.ui,key+"    Duchovní zrak    /    "+("přepnout" if w.options.toggle_sight else "podržet")+"    ·    "+w.keys.key("use")+"    vnímat otisk",Color("95e9dd"),18)
	else:text.call(c.ui,"První plamen ti dovolí spatřit otisky míst.",ui.silver,17)
	for i in b.s.count():text.call(c.ui,"✧    "+TITLES[i],ui.gold,18)
	for i in level():text.call(c.ui,"◇    "+BONUS[i],Color("95e9dd"),18)
	if b.s.has("f1"):text.call(c.ui,"U severní brány zůstaly stopy. U studny v Žernově něco zní. Když tě něco zaujme, zkus se chvíli nehýbat.",ui.cream,17)
	if b.s.has("f2"):text.call(c.ui,"Zavolej u Martinových krystalů a potom podrž N.",ui.silver,17)
	if b.s.has("f3"):text.call(c.ui,"Zeptej se duší na jejich vzpomínku. Ne každá je připravená.",ui.silver,17)
	if b.s.has("f4"):text.call(c.ui,"Zkus znovu najít náhon v Sýkořicích.",ui.silver,17)
	if b.s.has("f5"):text.call(c.ui,"Sedni si tam, kde tvá pouť začala. Chvíli počkej a stiskni "+w.keys.key("use")+".",ui.silver,17)
	text.call(c.ui,"OTISKY MÍST    /    "+str(memory.seen.size()),ui.gold,16)
	for id in memory.seen:
		var extra={"quint":"Kvinta v křemeni","still":"Nádech u ohně","air":"Průvan","ear":"Tep ve kameni"}
		if id in layers.PLACES:text.call(c.ui,"✓    "+layers.PLACES[id][3],ui.cream,17)
		elif id in extra:text.call(c.ui,"✓    "+extra[id],ui.cream,17)
	for trial in c.s.book.trials:
		for soul in trial.voices:
			if memory.souls.get(soul.id) in ["quiet","shared"]:text.call(c.ui,"◇    "+soul.name+"    ·    "+("ztišení" if memory.souls[soul.id]=="quiet" else "sdílená vzpomínka"),ui.silver,17)
	if memory.garden.has("bed"):text.call(c.ui,"Voda v sadu se vrací k záhonu. První lístky už vyrašily.",ui.cream,17)
	c.option("Zpět do deníku",b.journal)
