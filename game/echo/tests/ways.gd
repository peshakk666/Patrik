extends SceneTree
var w
var err=0
var checks=0
func _initialize():run.call_deferred()
func expect(ok,msg):
	checks+=1
	if not ok:
		err+=1
		printerr("FAIL ",msg)
func press(k):
	var e=InputEventKey.new()
	e.keycode=k
	e.physical_keycode=k
	e.pressed=true
	w._input(e)
func snap(id):
	if OS.get_environment("PHOTOS")!="yes":return
	for i in 5:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/workspace/IV-"+id+".png")
func run():
	w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	w.keys.layout(true)
	w.ui.paths()
	var buttons=w.ui.card.get_children().filter(func(x):return x is Button)
	expect(buttons.size()==2,"single start and back")
	buttons[0].pressed.emit()
	w.preset(0);w.apply(false)
	for i in 4:await physics_frame
	var b=w.byti
	var ways=b.ways
	var r=w.rpg
	# Four fixed ticks may all precede the first rendered frame on a slow GPU.
	for j in 2:await process_frame
	var start=w.point()
	expect(start.distance_to(w.START)<.01,"exact start")
	expect(ways.stones.size()==14 and ways.current()==0 and b.near(b.CAMP),"start")
	expect(absf(ways.lengths[-1]-6552.38)<.1,"length")
	for i in ways.stones.size():
		var pair=ways.stones[i]
		expect(absf(ways.chain(pair.p)-500*i)<.05,"spacing "+str(i))
	expect(w.tracker.visible and w.tracker.goal_cache[1]==b.s.db.objects[b.CAMP].label,"foot compass")
	await snap("Ohen")
	press(KEY_N)
	expect(w.point()==start and not w.in_village(),"N shortcut")
	press(KEY_TAB)
	expect(w.ui.section=="atlas" and w.point()==start,"TAB map")
	press(KEY_M)
	press(KEY_M)
	await process_frame
	await snap("Kameny")
	var map=w.ui.card.find_children("*","Control",true,false).filter(func(x):return x.has_method("to_world"))[0]
	if DisplayServer.get_name()!="headless":expect(map.hits.filter(func(h):return h[1].has("station")).size()>=13,"clickable numbers")
	if DisplayServer.get_name()=="headless":map.choose({"station":2})
	else:
		var row=map.hits.filter(func(h):return h[1].get("station")==2)[0]
		for down in [true,false]:
			var click=InputEventMouseButton.new()
			click.button_index=MOUSE_BUTTON_LEFT
			click.position=row[0].get_center()
			click.pressed=down
			map._gui_input(click)
	expect(w.ui.section=="chapter" and w.point()==start,"confirm")
	w.play()
	press(KEY_I)
	var bag=r.bag
	expect(r.inventory_open and r.count_item("whistle")==1,"initial item")
	expect(r.gain("apple",3) and r.gain("apple",1) and r.count_item("apple")==4,"stack")
	expect(not r.gain("pip",1) and not r.take("whistle",1),"protected")
	for i in ["dust","acorn","water","ember","star","echo"]:r.gain(i,1)
	r.show_bag()
	expect(bag.move_item(0,19) and bag.move_item(19,1) and r.data.slots[1]=="whistle" and r.data.slots[19]=="apple","move and swap")
	await snap("Brasna")
	var grid=w.ui.card.get_children().filter(func(x):return x is GridContainer)[0]
	var item=grid.get_child(1)
	var dest=grid.get_child(8)
	var data={"panel":bag,"slot":1,"id":"whistle"}
	expect(dest._can_drop_data(Vector2.ZERO,data),"can drop")
	dest._drop_data(Vector2.ZERO,data)
	expect(r.data.slots[8]=="whistle" and not item._can_drop_data(Vector2.ZERO,data),"drop stale check")
	press(KEY_I)
	expect(not r.inventory_open and w.ui.section=="play","close I")
	expect(w.save_path("pout"),"save")
	w.load_path("pout")
	await physics_frame
	expect(r.data.slots[8]=="whistle" and r.data.slots[19]=="apple" and r.count_item("apple")==4,"reload slots")
	r.inventory()
	for id in r.items:
		var prop=preload("res://byti/relic.gd").make(w.forge,w,id,Vector3.ZERO,1.,2)
		expect(prop.get_child_count()>0,id)
		prop.free()
	r.inventory()
	w.tracker.track("flames")
	if OS.get_environment("SHORT")!="yes":
		for i in range(1,ways.stones.size()):
			expect(not (await ways.depart(i,i-1)),"wrong source")
			var ok
			if i==1:
				ways.menu()
				w.ui.card.get_children().filter(func(x):return x is Button)[0].pressed.emit()
				var confirm=w.ui.card.get_children().filter(func(x):return x is Button)[0]
				expect("Cestovat" in confirm.text,"stone button")
				confirm.pressed.emit()
				while w.loading:await process_frame
				ok=ways.current()==1
			else:ok=await ways.depart(i-1,i)
			for k in 5:await physics_frame
			print("STONE ",i," ",w.point()," ",ways.current())
			expect(ok and ways.current()==i and w.point().distance_to(ways.stones[i].p)<.5,"actual landing "+str(i))
			if i==2:
				w.hero.position.x+=8.
				expect(not (await ways.depart(i,1)) and ways.current()==-1,"range")
				w.hero.position.x-=8.
			if i==9:
				press(KEY_Y)
				expect(w.in_village() and not w.village.map_ui.teleport_callback.is_valid(),"Y & map forbidden")
				expect(ways.heading(w.point(),start,false)[0].y>w.point().y,"to gate")
			if not ok:break
		expect(await ways.depart(13,0),"return")
		for j in 4:await physics_frame
		expect(w.point().distance_to(start)<.03,["single spawn",start,w.point()])
	await w.drain_audio()
	w.queue_free()
	for i in 6:await process_frame
	print("WAYS ",checks," checks, ",err," errors")
	quit(err)
