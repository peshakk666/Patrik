extends SceneTree
# Synthetic player. Drive the real input path, including the paused SceneTree.
var w
var b
var m
var errors=0
var checks=0
const History=preload("res://echo/tests/veil.gd")
func _initialize():run.call_deferred()
func expect(ok,text):
	checks+=1
	if not ok:
		printerr("FAIL ",text," ",w.ui.section," ",m.active," paused ",paused)
		errors+=1
func press(k):
	for value in [true,false]:
		var event=InputEventKey.new()
		event.keycode=k
		event.physical_keycode=k
		event.pressed=value
		Input.parse_input_event(event)
		await process_frame
	await process_frame
func progress(n):
	var d=History.progress(5)
	d.history=d.history.slice(0,n)
	w.memory[b.KEY]=d
	expect(b.reset(w.memory),"state "+str(n))
func data():
	return m.ledger.collect(w).map(func(entry):return entry.id)
func run():
	if OS.get_environment("VI_ISOLATED")!="yes":quit(2);return
	w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	m=w.book
	b=w.byti
	w.preset(0)
	w.apply(false)
	w.start("chapter")
	await physics_frame
	expect(w.keys.key("fox")=="V" and w.keys.key("vision")=="Q","layout")
	expect(data().is_empty(),"empty journal")
	await press(KEY_TAB)
	expect(paused and m.active==0,"Tab open")
	var t=w.memory.time
	await press(KEY_K)
	expect(paused and m.active==3 and t==w.memory.time,"K paused")
	await press(KEY_I)
	expect(w.rpg.inventory_open and m.active==2,"I open")
	await press(KEY_I)
	expect(not paused and m.active==-1 and not w.rpg.inventory_open,"I close")
	await press(KEY_M)
	expect(w.ui.section=="atlas" and paused,"atlas")
	await press(KEY_ESCAPE)
	expect(w.ui.section=="play" and not paused,"back")
	await press(KEY_H)
	expect(w.ui.section=="codex","help")
	await press(KEY_H)
	expect(w.ui.section=="play","help close")
	progress(1)
	expect(data().is_empty(),"greeting")
	progress(8)
	expect(not "Q1" in data(),"unaccepted")
	progress(9)
	expect("Q1" in data(),"accepted")
	progress(23)
	expect("Q2" in data(),"Martin")
	var snapshot=b.s.snapshot()
	await press(KEY_J)
	m.choose("Q2")
	m.recall()
	await press(KEY_ESCAPE)
	expect(paused and not m.recalling and m.detail and b.s.snapshot()==snapshot,"history")
	var current=m.ledger.collect(w).filter(func(q):return q.id=="Q2")[0]
	m.show_destination(current)
	expect(w.ui.section=="atlas" and m.active==1,"route")
	await press(KEY_ESCAPE)
	expect(paused and m.active==0 and m.detail,"return to detail")
	await press(KEY_J)
	expect(not paused,"close J")
	m.open(6)
	m.controls()
	m.begin_capture("listen",1)
	await press(KEY_Q)
	expect(w.keys.bindings.listen[1]==0 and "Obsazeno" in m.note,"conflict")
	m.begin_capture("listen",1)
	await press(KEY_Y)
	expect(w.keys.bindings.listen[1]==KEY_Y,"rebind")
	w.keys.setup(w)
	expect(w.keys.bindings.listen[1]==KEY_Y,"persist")
	await press(KEY_ESCAPE)
	expect(w.ui.section=="settings","back to settings")
	await press(KEY_ESCAPE)
	expect(not paused,"end settings")
	w.keys.layout(false)
	for i in 3:
		await press(KEY_T)
		expect(b.navigation==(i+1)%3,"nav")
	await press(KEY_F)
	expect(w.veil.cooldown>0,"crow")
	w.veil.crow=0.
	m.open(3)
	for j in 19:m.pick_skill(j)
	m.open(4)
	w.ruins.maze.notes()
	w.ruins.maze.read_stone(0)
	await press(KEY_ESCAPE)
	expect(w.ui.section=="stones","notes back")
	m.open(5)
	m.open(0)
	for j in 8:m.choose_group(j)
	w.play()
	for size in [Vector2i(1280,720),Vector2i(1366,768),Vector2i(1600,900),Vector2i(1920,1080),Vector2i(2560,1440)]:
		root.size=size
		await process_frame
		for tab in 7:
			m.open(tab)
			await process_frame
			await process_frame
			expect(m.tabbar.get_child_count()==8 and m.tabbar.size.x<=root.get_visible_rect().size.x and m.active==tab,"tabs "+str(size))
			if tab==0:m.choose_group(0);m.choose("Q2")
		print("RES ",root.size," canvas ",root.get_visible_rect()," compact ",m.compact)
		w.play()
	for i in 36:
		m.open(i%7)
		await process_frame
		w.play()
		await process_frame
		if i%12==11:print("CYCLE ",i+1," nodes ",get_node_count()," memory ",OS.get_static_memory_usage())
	expect(not paused and w.ui.section=="play","not stuck")
	progress(85)
	w.ruins.castle.tick(.1)
	expect(w.ruins.castle.signals.all(func(x):return x.visible),"all lights")
	expect(m.ledger.collect(w).filter(func(q):return q.group==2 and q.state=="done").size()==7,"completed journal")
	var spot=Vector2(-19,-16.5)
	w.arrive(spot)
	await physics_frame
	w.ruins.castle.secure(spot)
	expect(w.point().distance_to(spot)>.1 and w.point().distance_to(spot)<4.,"legacy recovery")
	print("CODEX ",checks," checks, ",errors," errors")
	await w.drain_audio()
	w.queue_free()
	for i in 3:await process_frame
	quit(errors)
