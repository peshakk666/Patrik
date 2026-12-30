extends SceneTree
# Teleport only for isolated trigger tests. The movement suites run separately.
var w
var b
var a
var r
var x
var errors=0
var checks=0
func _initialize():run.call_deferred()
func check(ok,msg):
	checks+=1
	if not ok:
		errors+=1
		printerr("FAIL ",msg," ",w.ui.section," ",r.data.log)
func pin(i):
	w.play()
	a.selected=i
	await a.go_to_pin()
	await process_frame
	a.stream()
	check(a.near==i and a.within(i),"reach "+str(i))
func press(code,repeat=false):
	var e=InputEventKey.new()
	e.physical_keycode=code
	e.keycode=code
	e.pressed=true
	e.echo=repeat
	Input.parse_input_event(e)
	await process_frame
	e=e.duplicate()
	e.pressed=false
	Input.parse_input_event(e)
	await process_frame
func restore(id):
	w.play()
	check(w.save_path(id),"save "+id)
	w.load_path(id)
	await process_frame
	a.stream()
func run():
	if OS.get_environment("VI_ISOLATED")!="yes":quit(2);return
	w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	w.preset(0)
	w.apply(false)
	w.start("chapter")
	b=w.byti
	a=w.wild
	r=w.rpg
	x=r.echoes
	await physics_frame
	var old={"wilderness":{"found":{"2":true}},"rpg":{"bag":{"water":2},"log":{"spring":1}}}
	r.reset(old)
	check(r.phase("spring")==2 and r.count_item("fox_drop")==1 and r.count_item("water")==2,"legacy water")
	r.reset(old)
	check(r.count_item("water")==2,"idempotence")
	r.reset({"rpg":{"bag":{"water":1},"log":{"spring":1}}})
	check(r.phase("spring")==1 and r.count_item("water")==1 and not r.count_item("fox_drop"),"unrelated water preserved")
	r.reset({"rpg":{"log":{"spring":2},"bag":{"seed":1}}})
	check(r.phase("spring")==3 and r.count_item("seed")==1 and r.data.choices.spring=="roots","legacy finish")
	r.reset({"rpg":{"log":{"spring":1}}})
	check(r.phase("spring")==1,"legacy missing")
	r.reset({})
	await pin(28)
	check(not b.s.has("gate") and a.progress(28)==1,"locked")
	a.interact(28)
	check(a.progress(28)==3 and not r.inside(),"real latch")
	await pin(14)
	a.interact(14)
	check(a.progress(14)==2,"visited")
	a.resolve(14,2)
	a.resolve(14,2)
	check(a.progress(14)==2 and a.state.meetings.size()==1,"independent meeting")
	await pin(2)
	a.resolve(2,0)
	check(r.phase("spring")==0 and r.count_item("water")==1,"early visit")
	await pin(0)
	w.tracker.select_goal("")
	b.navigation=2
	w.book.open(1)
	await process_frame
	var map=w.ui.card.get_child(-1).get_child(0)
	var row=map.features.filter(func(it):return it.get("quest")=="spring")[0]
	map.choose(row)
	map.toggle(false,1)
	check(w.tracker.stopped and not r.phase("spring") and map.details.get_child_count()>1,"map preview")
	map.follow(row)
	check(w.tracker.focus=="quest" and b.navigation==2,"explicit tracking")
	map.follow(row)
	check(w.tracker.stopped,"stop")
	w.book.close()
	await process_frame
	a.stream()
	await press(KEY_E)
	check(w.ui.section=="chapter" and not r.phase("spring"),"first press")
	await press(KEY_E,true)
	check(not r.phase("spring"),"keyboard repeat")
	w.chapter.close()
	check(r.phase("spring")==0,"refuse")
	a.interact(0)
	await press(KEY_E)
	check(r.phase("spring")==1,"accept via input")
	x.accept_spring()
	check(r.phase("spring")==1,"accept twice")
	await pin(12)
	a.resolve(12,0)
	check(r.phase("spring")==1 and not r.count_item("fox_drop"),"wrong well")
	await pin(2)
	a.resolve(2,0)
	check(r.phase("spring")==2 and r.count_item("fox_drop")==1,"draw")
	r.take("fox_drop",1,true)
	a.resolve(2,0)
	a.resolve(2,0)
	check(r.count_item("fox_drop")==1 and r.count_item("water")==2,"recovery")
	await pin(0)
	await restore("fork")
	check(not a.opening,"no false introduction")
	check(b.navigation==2 and w.tracker.stopped and not b.record.atlas_layers["1"],"filters")
	check(x.dig(),"ditch")
	x.water("stream")
	x.water("roots")
	await restore("creek")
	check(r.phase("spring")==3 and r.count_item("seed")==1 and r.data.choices.spring=="stream","creek reload")
	w.load_path("fork")
	await process_frame
	a.stream()
	x.water("roots")
	check(r.data.choices.get("spring")=="roots" and r.count_item("seed")==1 and not r.count_item("fox_drop"),"roots")
	w.arrive(w.START)
	await process_frame
	x.jan()
	check(w.ui.section=="chapter","Jan")
	w.play()
	w.arrive(w.chapter.MARTIN+Vector2.RIGHT)
	await process_frame
	check(not r.event("lastbeat","accept"),"locked quest")
	b.record.cadence=true
	x.invite()
	w.chapter.close()
	check(not r.phase("lastbeat"),"refuse Martin")
	x.invite()
	await press(KEY_E)
	check(r.phase("lastbeat")==1,"accept Martin")
	await pin(31)
	check(x.away() and w.flat(w.chapter.active_nodes.martin.position).distance_to(a.at())<5.,"one musician")
	w.options.effects=0.
	w.veil.crow_now()
	x.demo(true)
	check(r.phase("lastbeat")==2 and b.pulse.mode=="lute","silent retry")
	var strings=a.active[31].motif
	b.pulse.last=1
	strings._process(.01)
	check(w.ui.section=="chapter" and strings.lights[1].scale.x>.3,"drum in dialogue")
	b.pulse.last=5
	strings._process(.01)
	check(strings.lights.all(func(s):return s.scale.x<.2),"sixth beat silent")
	await restore("lute")
	check(x.away() and r.phase("lastbeat")==2,"reload beat")
	w.arrive(w.chapter.MARTIN+Vector2.RIGHT)
	a.stream()
	check(not x.away() and b.near("npc.martin"),"main story accessible")
	await pin(31)
	var count=r.count_item("echo")
	x.demo()
	x.finish()
	x.finish()
	await restore("played")
	check(r.phase("lastbeat")==3 and not x.away() and r.count_item("echo")==count+1,"one reward")
	await w.drain_audio()
	w.queue_free()
	for j in 6:await process_frame
	print("RIPPLES ",checks," checks, ",errors," errors")
	quit(errors)
