extends SceneTree
var failed=0
func _initialize():run.call_deferred()
func check(ok,label):
	print("PASS " if ok else "FAIL ",label)
	if not ok:failed+=1
func press(k,shift=false,alt=false):
	for pressed in [true,false]:
		var e=InputEventKey.new()
		e.physical_keycode=k
		e.keycode=k
		e.shift_pressed=shift
		e.alt_pressed=alt
		e.pressed=pressed
		Input.parse_input_event(e)
		Input.flush_buffered_events()
		for j in 3:await physics_frame
func run():
	var w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	w.keys.layout(true)
	await w.start("patrik")
	for j in 5:await physics_frame
	var a=w.wild
	check(w.in_village() and a.opening and is_instance_valid(a.preview),"probuzení a dvojice lišek")
	await press(KEY_M)
	check(w.ui.section=="atlas","mapa obce")
	await press(KEY_M)
	check(w.ui.section=="play" and not w.village.map_ui.expanded,"zavření mapy obce")
	w.rpg.errands()
	var person=""
	for id in w.village.residents.people:
		if w.rpg.resident_offer(w.village.residents,id):
			person=id
			break
	check(person!="","obyvatel s nabídkou")
	if person!="":
		w.rpg.resident_detail(person)
		w.rpg.follow_resident(person)
		check(w.tracker.quest(w.tracker.focus).size()==6,"sledování obyvatele")
	w.play()
	w.keys.layout(false)
	await press(KEY_K,true)
	check(w.book.active==3,"Shift při běhu neblokuje schopnosti")
	await press(KEY_K)
	var mini=w.village.map_ui.minimap_visible
	await press(KEY_N,false,true)
	check(w.village.map_ui.minimap_visible!=mini,"Alt+N otevře minimapu")
	await press(KEY_N,false,true)
	check(w.village.map_ui.minimap_visible==mini,"Alt+N obnoví minimapu")
	w.keys.layout(true)
	await press(KEY_K,true)
	check(not a.riding(),"Shift+K")
	await press(KEY_K)
	check(a.riding() and a.team.foxes.size()==2 and not is_instance_valid(a.preview),"K")
	if a.riding():
		for i in [1,2,0]:
			await press(KEY_T)
			await process_frame
			check(w.byti.navigation==i and w.tracker.visible==(i!=2),"T na spřežení "+str(i))
		var p=a.team.position
		var yaw=a.team.yaw
		for i in 35:a.team.drive(1./60.,1.,.22,false,null)
		check(p.distance_to(a.team.position)>.35 and yaw!=a.team.yaw,"jízda a zatáčení")
		a.cooldown=0.
		await press(KEY_K)
		check(a.riding(),"nelze vystoupit za jízdy")
		if a.riding():
			for i in 32:a.team.drive(1./60.,0.,0.,true,null)
			check(a.team.speed==0.,"brzda")
			for i in 12:a.team.drive(1./60.,-1.,0.,false,null)
			check(a.team.speed<0,"couvání")
			for i in 20:a.team.drive(1./60.,0.,0.,true,null)
			a.cooldown=0.
			await press(KEY_K)
			check(not a.riding() and w.village.car==null and a.player().collision_mask!=0 and w.village.avatar.visible,"sesednutí v obci")
		a.cooldown=0.
		await press(KEY_K)
		await press(KEY_Y)
		check(w.in_village() and a.riding() and w.tracker.visible,"spřežení • kompas bez skoku Y")
		a.transfer(Vector2(1970,-2568),false)
		await physics_frame
		check(a.riding() and not w.in_village(),"přechod do lesa")
		w.tracker.clock=0.
		w.tracker._process(.11)
		check(w.tracker.visible and is_finite(w.tracker.bearing) and w.byti.ways.current()==-1,"kompas v sedle za vsí")
		if a.riding() and not w.in_village():
			p=a.team.position
			w.save_path("pout")
			w.load_path("pout")
			for i in 4:await physics_frame
			check(a.riding() and p.distance_to(a.team.position)<.2,"obnova v sedle")
			a.cooldown=0.
			await press(KEY_K)
			check(not a.riding() and w.avatar.visible and a.player().collision_mask!=0,"sesednutí v lese")
	await w.drain_audio()
	w.queue_free()
	for j in 4:await process_frame
	quit(failed)
