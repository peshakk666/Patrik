extends "res://echo/tests/codex.gd"

func key_down(key,value):
	var e=InputEventKey.new()
	e.pressed=value
	e.physical_keycode=key
	e.keycode=key
	e.unicode=key+32 if key in [KEY_M,KEY_E] and value else 0
	Input.parse_input_event(e)
	Input.flush_buffered_events()
	await process_frame

func right(point):
	var motion=InputEventMouseMotion.new()
	motion.position=point
	root.push_input(motion,true)
	await process_frame
	for down in [true,false]:
		var e=InputEventMouseButton.new()
		e.pressed=down
		e.position=point
		e.button_index=MOUSE_BUTTON_RIGHT
		root.push_input(e,true)
		await process_frame

func click(box,word):
	for node in box.get_children():
		if node is Button and word in node.text:
			node.pressed.emit()
			return true
	return false

func run():
	if OS.get_environment("VI_ISOLATED")!="yes":quit(2);return
	w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	m=w.book
	b=w.byti
	var a=w.wild
	var r=w.rpg
	w.preset(0)
	w.apply(false)
	w.start("chapter")
	await physics_frame
	w.tracker.select_goal("")
	await press(KEY_M)
	for j in 3:await process_frame
	var map=w.ui.card.get_child(-1).get_child(0)
	await right(map.get_global_rect().get_center()+Vector2(12,13))
	expect(a.state.marks.size()==1,"right click")
	if a.state.marks:
		var field=map.details.get_child(2)
		field.grab_focus()
		field.clear()
		await key_down(KEY_M,true)
		await key_down(KEY_M,false)
		await key_down(KEY_E,true)
		await key_down(KEY_E,false)
		expect(field.text=="me" and m.active==1,"typing in atlas")
		field.text="Žlutá lávka"
		expect(click(map.details,"Přejmenovat"),"rename button")
		expect(click(map.details,"Sledovat"),"track button")
		expect(w.tracker.focus=="mark" and w.tracker.quest("mark")[1]=="Žlutá lávka","tracker")
		expect(click(map.details,"Smazat"),"delete button")
		expect(w.tracker.stopped and not a.state.marks,"no tracker")
	m.close()
	for name_key in ["path_morning","path_infinite","path_apple"]:
		var d=r.defs[name_key]
		var first=d.steps[0][2]
		a.selected=int(first)
		await a.go_to_pin()
		a.stream()
		await physics_frame
		a.interact(int(first))
		expect(click(w.chapter.ui,d.name),"quest button "+name_key)
		expect(click(w.chapter.ui,"Vydat se"),"accept button")
		expect(click(w.chapter.ui,"Najdu cestu"),"decline tracking")
		expect(w.tracker.stopped,"opt out")
		var pos=r.paths.destination(name_key)+Vector2(0,2.4)
		if w.in_village():w.village.teleport_local(pos)
		else:w.arrive(pos)
		a.stream()
		for j in 3:await physics_frame
		# teleport_local intentionally starts two metres above ground.
		for frame in 100:
			if not w.veil.flying:break
			await physics_frame
		expect(not w.veil.flying and r.paths.near(name_key),"grounded "+name_key)
		var verb=d.steps[1][0]
		var code=w.keys.bindings[verb][0]
		await key_down(code,true)
		if verb!="crow":
			await create_timer(2.4).timeout
		await key_down(code,false)
		expect(r.phase(name_key)==2,"keyboard "+verb)
		if verb=="sit":await press(code)
		w.veil.cancel()
	await w.drain_audio()
	w.queue_free()
	for j in 4:await process_frame
	print("CONTROLS IX ",checks," checks, ",errors," errors")
	quit(1 if errors else 0)
