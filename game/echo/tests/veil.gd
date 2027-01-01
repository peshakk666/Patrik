extends SceneTree
# History produced by the isolated, scripted branch 1 regression of release V.
const PATH=["talk", "who", "back", "life", "back", "word", "back", "go", "accept1", "take", "now", "back", "past", "back", "light", "back", "lay", "watch", "return", "show", "accept2", "sit", "matter", "act", "act", "act", "done", "silence", "pause", "done", "free", "two", "done", "secret", "done", "after", "back", "mind", "tell", "accept3", "wait", "look", "dark", "restore", "next", "guide", "ok", "return", "yes", "next", "accept4", "out", "go", "look", "back", "ear", "back", "speak", "back", "choose", "open", "open", "fix", "seed", "accept5", "name", "back", "bird", "back", "deed", "back", "mind", "back", "dont", "back", "sit", "quiet", "real", "next", "gift", "next", "say", "sit", "welcome"]
static func progress(n):
	var partial=[]
	var state=preload("res://byti/state.gd").new()
	for id in PATH:
		if state.count()>=n and n!=5:break
		if not state._step(id,state.place(),state.revision):return {}
		partial.append(id)
	return {"version":2,"history":partial,"visiting":false,"steps":{},"signatures":{}}

var w
var b
var a
var checks=0
var bad=0
func _initialize():run.call_deferred()
func check(truth,label):
	checks+=1
	if not truth:
		bad+=1
		printerr("FAIL ",label)
func key(code,down=true,shift=false):
	var e=InputEventKey.new()
	e.pressed=down
	e.keycode=code
	e.physical_keycode=code
	e.shift_pressed=shift
	w._input(e)
func frames(n):
	for i in n:await physics_frame
	await process_frame
func step_sight(value):
	a.vision_requested=value
	for i in 12:a.spirit._process(.08)
func unearth(k):
	var item=a.FINDS[k]
	a.scratch=0.
	print("SOIL ",item[2]," ",b.here()," ",a.soft())
	key(KEY_X)
	check(a.memory.found.has(item[2]) and w.rpg.count_item(item[2])==1,"dig "+item[2])
	await frames(2)
func run():
	if OS.get_environment("VI_ISOLATED")!="yes":
		printerr("Set VI_ISOLATED only for an isolated test profile.")
		quit(2)
		return
	w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	w.keys.layout(true)
	b=w.byti
	a=w.veil
	w.preset(0)
	w.apply(false)
	w.start("chapter")
	await frames(5)
	if FileAccess.file_exists("user://byti2-pout.json"):
		w.load_path("pout")
		check(b.s.has("witness") and b.s.count()==5,"actual V test profile")
		check(w.save_path("pout") and FileAccess.file_exists("user://byti2-pout.json.v5"),"V retained")
		w.start("chapter")
		await frames(4)
	key(KEY_SPACE)
	check(not a.vision_requested,"locked")
	key(KEY_SPACE,false)
	for n in [1,2,0]:
		key(KEY_T)
		await frames(4)
		check(b.navigation==n and w.tracker.visible==(n!=2),"T "+str(n))
		check(b.sites.halo.visible==(n==0),"halo "+str(n))
	key(KEY_E,true,true)
	check(w.ui.section=="chapter" and w.ui.card.get_child_count()>3,"alternate actions")
	w.play()
	b.toggle()
	check(w.tracker.stopped and w.tracker.focus=="","off")
	for id in PATH.slice(0,8):
		var event=b.s.event(id)
		check(b.advance(id,b.s.revision,event.target,event.type),id)
	b.journal()
	var entries=""
	for control in w.ui.card.find_children("*","Control",true,false):
		if control is Label or control is Button:entries+=control.text+"\n"
	check(b.s.status("Q1")=="available" and not entries.contains(b.title()) and not entries.contains("K přijetí"),"no unaccepted Q1")
	w.play()
	var accept=b.s.event("accept1")
	check(b.advance("accept1",b.s.revision,accept.target,accept.type),"accepted")
	check(w.tracker.focus=="","no silent track on accept")
	w.play()
	key(KEY_T)
	key(KEY_T)
	check(w.save_path("testvi"),"save nav")
	w.load_path("testvi")
	await frames(4)
	check(w.tracker.stopped and b.navigation==2 and not w.tracker.visible,"restore nav")
	var y=w.hero.position.y
	var peak=0.
	key(KEY_F)
	for i in 90:
		await physics_frame
		peak=maxf(peak,w.hero.position.y-y)
	print("PEAK ",peak)
	check(peak>.63 and peak<.78 and not a.flying and absf(w.hero.position.y-y)<.015,"finite jump")
	key(KEY_F,false)
	# Exercise the real swept body with a constant horizontal command.
	w.set_physics_process(false)
	var x0=w.hero.position
	var command=Vector3.RIGHT
	a.held=true
	a.launch=true
	for i in 100:
		a.castle_air(command,1./60.)
		if not a.flying:break
		w.move_to(w.flat(a.motion(command,6.,1./60.))/60.)
	var span=w.flat(w.hero.position-x0).length()
	print("GLIDE ",span)
	check(not a.flying and span>=2. and span<=4.2,"short flight")
	a.held=false
	w.set_physics_process(true)
	w.arrive(w.START)
	key(KEY_X)
	check(a.scratch==0.,"courtyard hard")
	key(KEY_C)
	check(a.crow>1.,"crow")
	a.cooldown=2.
	a.crow=0.
	key(KEY_C)
	check(a.crow==0.,"cooldown")
	for i in range(1,6):
		w.start("chapter")
		check(b.s.restore(progress(i)) and b.s.count()==i,"valid replay "+str(i))
		b.project()
		b.sites.refresh()
		await frames(4)
		key(KEY_SPACE)
		check(a.vision_requested,"hold")
		step_sight(true)
		check(a.visual>.99 and a.scale_time()==.75,"slow")
		check(a.layers.allowed("return")== (i==5),"return")
		check(a.layers.allowed("rift")== (i>=2),"passage")
		key(KEY_SPACE,false)
		check(not a.vision_requested,"release")
		step_sight(false)
		check(a.visual==0. and is_equal_approx(a.spirit.duck,1.),"audio reset")
	for i in 40:
		step_sight(true)
		a.layers._process(.25)
		step_sight(false)
	check(a.layers.pool.size()==3 and a.layers.light_trails.size()==5,"pool no duplicates")
	w.options.toggle_sight=true
	w.keys.bindings.vision=[KEY_Y,0]
	w.keys.register()
	key(KEY_Y)
	key(KEY_Y,false)
	check(a.vision_requested,"toggle binding")
	key(KEY_Y)
	check(not a.vision_requested,"toggle release")
	w.keys.layout(true)
	key(KEY_PAGEDOWN)
	check(a.meditation>0.,"meditation")
	a.meditation=5.
	a.spirit._process(1.)
	key(KEY_E)
	check(a.memory.seen.has("still") and w.ui.section=="chapter","return to first step")
	w.play()
	key(KEY_I)
	check(w.rpg.inventory_open,"bag")
	key(KEY_SPACE)
	check(not a.vision_requested,"ignore inventory")
	key(KEY_I)
	w.arrive(Vector2(-39,-83))
	await frames(4)
	key(KEY_X)
	print("DIG ",a.soft()," ",a.memory.found)
	check(w.rpg.count_item("old_coin")==1,"coin")
	a.scratch=0.
	key(KEY_X)
	check(w.rpg.count_item("old_coin")==1 and a.memory.found.size()==1,"no farming")
	w.arrive(a.FINDS[3][1])
	await frames(4)
	await unearth(3)
	w.byti.travel("npc.martin")
	await frames(3)
	key(KEY_C)
	check(a.resonance>0.,"resonance")
	a.crow=0.
	key(KEY_N)
	await frames(3)
	check(a.memory.seen.has("quint"),"crystal listening")
	check(a.spirit.near_sound.stream==a.spirit.TRACKS.rock,"stone ambience")
	key(KEY_N,false)
	w.options.weather=1
	w.memory.rain=true
	w.weather._process(.2)
	check(w.weather.key==6,"forced rain")
	w.memory.rain=false
	for i in range(1,13):
		w.options.weather=i
		w.weather._process(.22)
		check(w.weather.key==i,"weather "+str(i))
	await b.travel("garden.drain")
	await frames(8)
	step_sight(true)
	a.layers.examine("garden")
	check(w.ui.section=="chapter","drain")
	a.layers.restore_bed()
	check(b.sites.sprouts.size()==9,"bed")
	check(w.save_path("vi"),"save")
	w.load_path("vi")
	await frames(4)
	check(b.sites.sprouts.size()==9 and a.memory.seen.has("still") and w.rpg.count_item("old_coin")==1,"save detail")
	await frames(45)
	check(w.village.player.is_on_floor(),"ground before jump")
	var pos=w.village.player.position
	key(KEY_F)
	await frames(11)
	check(w.village.player.position.y>pos.y+.25 and not w.village.free,"village F")
	key(KEY_F,false)
	await frames(65)
	check(w.village.player.is_on_floor(),"village landing")
	key(KEY_N)
	await frames(2)
	check(a.spirit.near_sound.stream==a.spirit.TRACKS.water,"water ambience")
	key(KEY_N,false)
	var sky=w.village.weather
	w.options.weather=9
	for i in 12:sky.scenery(w,.35)
	sky.apply_environment()
	check(sky.daylight<.06,"night palette")
	w.options.weather=7
	w.memory.rain=true
	sky.scenery(w,.2)
	check(sky.override_mode==1,"story before storm")
	w.memory.rain=false
	w.options.weather=5
	sky.scenery(w,.2)
	check(is_equal_approx(sky.target_wet,.36),"light rain")
	w.options.weather=0
	for i in 12:sky.scenery(w,.35)
	check(sky.override_mode==-1 and sky.veil_weight==0.,"native clock")

	for k in [2,1]:
		w.village.teleport_local(a.FINDS[k][1])
		await frames(48)
		await unearth(k)
	var soul=w.chapter.s.book.trials[2].voices[0]
	w.village.teleport_local(w.chapter.voice_at(4)+Vector2(.6,0))
	await frames(4)
	a.layers.share(4,soul)
	check(a.memory.souls.get(soul.id)=="space","refusal")
	w.play()
	step_sight(true)
	a.layers.examine("bench")
	w.play()
	a.layers.share(4,soul)
	check(a.memory.souls.get(soul.id)=="shared","consent")
	w.play()
	w.arrive(w.START)
	await frames(4)
	check(a.layers.pool.size()<=3,"travel")
	print("VEIL ",checks," checks, ",bad," failures")
	w.home()
	# End the vision loop before draining sound, even during the last fade.
	a.spirit.set_process(false)
	w.set_process(false)
	w.set_physics_process(false)
	w.music.active=false
	await w.drain_audio()
	w.queue_free()
	for i in 4:await process_frame
	quit(bad)
