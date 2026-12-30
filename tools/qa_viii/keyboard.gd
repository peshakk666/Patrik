extends "res://echo/tests/codex.gd"

func shot(id):
	await process_frame
	await RenderingServer.frame_post_draw
	var z=root.gui_get_focus_owner()
	print(id," ",w.ui.section," ",m.active," pos ",w.point()," focus ",z.text if z is Button else str(z)," paused ",paused)
	var folder=OS.get_environment("DEST")
	if folder!="":root.get_texture().get_image().save_jpg(folder.path_join("check-"+id+".jpg"),.94)

func run():
	if OS.get_environment("VI_ISOLATED")!="yes" or DisplayServer.get_name()=="headless":quit(2);return
	w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	m=w.book
	b=w.byti
	w.preset(0)
	w.apply(false)
	await process_frame
	await press(KEY_ENTER)
	await press(KEY_ENTER)
	await shot("01")
	expect(w.ui.section=="play","start")
	await press(KEY_E)
	await press(KEY_UP)
	await shot("02")
	expect(root.gui_get_focus_owner() is Button and "později" in root.gui_get_focus_owner().text,"last option")
	await press(KEY_S)
	await press(KEY_E)
	for i in 4:await press(KEY_S)
	await press(KEY_E)
	await shot("03")
	await press(KEY_E)
	expect(not "Q1" in data() and b.s.node=="plamen.vnimani","read before confirmation")
	await shot("03a")
	for i in 6:
		if "Q1" in data():break
		await press(KEY_E)
	expect("Q1" in data(),"accepted")
	if w.ui.section=="chapter":await press(KEY_ESCAPE)
	await press(KEY_J)
	await shot("04")
	await press(KEY_M)
	await shot("05")
	var maps=w.ui.card.find_children("*","Control",true,false).filter(func(x):return x.has_method("to_world"))
	if not maps:printerr("FAIL atlas missing");quit(1);return
	var map=maps.front()
	var hits=map.hits.filter(func(h):return h[1].get("station")==2)
	if not hits:printerr("FAIL travel stone missing");quit(1);return
	var hit=hits.front()
	for down in [true,false]:
		var click=InputEventMouseButton.new()
		click.button_index=MOUSE_BUTTON_LEFT
		click.position=map.get_global_transform_with_canvas()*hit[0].get_center()
		click.pressed=down
		root.push_input(click,true)
		await process_frame
	await press(KEY_S)
	await shot("06")
	expect(w.ui.section=="chapter","stone click")
	await press(KEY_ESCAPE)
	if m.active==1:await press(KEY_M)
	await press(KEY_ESCAPE)
	await shot("07")
	expect(paused,"pause")
	await press(KEY_DOWN)
	await press(KEY_DOWN)
	await press(KEY_DOWN)
	await press(KEY_ENTER)
	await shot("08")
	await press(KEY_DOWN)
	await press(KEY_ENTER)
	await shot("09")
	expect(w.ui.section=="slots","slots")
	await press(KEY_ESCAPE)
	await press(KEY_ESCAPE)
	expect(w.ui.section=="play" and not paused,"back")
	await w.drain_audio()
	w.queue_free()
	for i in 4:await process_frame
	print("RENDERED QA ",checks," checks, ",errors," errors")
	quit(errors)
