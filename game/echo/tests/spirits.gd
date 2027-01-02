extends SceneTree
var w
var failed=0
func check(c,label):
	if not c:
		printerr("FAIL ",label)
		failed+=1
func _initialize():run.call_deferred()
func run():
	if OS.get_environment("VI_ISOLATED")!="yes":quit(2);return
	w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	w.start("forest")
	w.keys.layout(false)
	var m=InputEventMouseMotion.new()
	m.relative=Vector2(70,-40)
	var original=w.yaw
	var cam_start=w.camera.position
	Input.parse_input_event(m.duplicate())
	await process_frame
	await process_frame
	check(original==w.yaw,"no drag")
	for legacy in [false,true]:
		w.keys.layout(legacy)
		m.button_mask=MOUSE_BUTTON_MASK_MIDDLE if legacy else MOUSE_BUTTON_MASK_RIGHT
		Input.parse_input_event(m.duplicate())
		await process_frame
		await process_frame
		await physics_frame
		check(w.yaw<original and w.elevation_angle<PI/4,"drag, legacy="+str(legacy))
		check(w.camera.position.distance_to(cam_start)>1,"actual camera rotation")
		var reset
		if legacy:
			reset=InputEventKey.new()
			reset.keycode=KEY_Z
		else:
			reset=InputEventMouseButton.new()
			reset.button_index=MOUSE_BUTTON_MIDDLE
		reset.pressed=true
		Input.parse_input_event(reset)
		await process_frame
		await process_frame
		check(is_equal_approx(w.yaw,original),"reset, legacy="+str(legacy))
		var release=reset.duplicate()
		release.pressed=false
		Input.parse_input_event(release)
		await process_frame
	w.keys.layout(false)
	var steps=w.sound.steps
	for i in 120:steps.advance(1./60.,.061,"leaf",.8)
	check(steps.count in [4,5,6],"pace")
	var k=steps.count
	for i in 120:steps.advance(1./60.,0,"rock",.8)
	check(k==steps.count,"no steps at rest")
	w.old_world()
	var v=w.village
	var sim=v.residents
	print("people ",sim.people.size())
	check(sim.people.size()>=80,"population")
	for i in 2:
		if i:v.teleport_local(Vector2(-154.314,212.097))
		for j in 15:await physics_frame
		var amount=0
		var near=0
		var id=""
		for key in sim.actors:
			if key.begins_with("duch-"):
				amount+=1
				if sim.actors[key].position.distance_to(v.player.position)<15:near+=1;id=key
		print("area ",i," active spirits ",amount," nearby ",near)
		check(amount>=6 and near>=2,"nearby spirits")
		if id!="":
			sim.talk(id)
			check(sim.speaker==id,"talk")
			var p=sim.people[id]
			check(p.nodes.size()>0,"memory")
			sim.menu.custom_node(p,p.nodes[0])
			check(sim.menu.box.get_child(1).text==p.nodes[0].text,"answer")
			sim.finish()
		var old={}
		for key in sim.actors:
			if key.begins_with("duch-"):old[key]=sim.actors[key].position
		for j in 150:await physics_frame
		var moved=0
		for key in old:
			if sim.actors.has(key) and sim.actors[key].position.distance_to(old[key])>.35:moved+=1
		print("moved ",moved)
		check(moved>1,"wandering")
	print("spirits failures ",failed)
	await w.drain_audio()
	w.queue_free()
	for i in 4:await process_frame
	quit(failed)
