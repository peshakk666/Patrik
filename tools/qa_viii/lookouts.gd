extends "res://echo/tests/codex.gd"
func shot(id):
	for j in 4:await RenderingServer.frame_post_draw
	var path=OS.get_environment("DEST").path_join(id+".jpg")
	expect(root.get_texture().get_image().save_jpg(path,.94)==OK,id)
func run():
	if OS.get_environment("VI_ISOLATED")!="yes" or not DirAccess.dir_exists_absolute(OS.get_environment("DEST")):quit(2);return
	w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	m=w.book
	b=w.byti
	w.preset(0)
	w.options.weather=1
	w.apply(false)
	w.start("chapter")
	for i in 2:
		w.ruins.castle.look(i)
		await shot("vista%d"%i)
		expect(w.geo.ground_mat.get_shader_parameter("lookout")==true,"blend on")
		w.ruins.castle.resume()
	w.wild.selected=32
	await w.wild.go_to_pin()
	w.wild.stream()
	var r=w.rpg
	r.data.log.spring=3
	r.data.choices.spring="roots"
	w.wild.resolve(32,2)
	await shot("Necach")
	r.echoes.depart()
	w.play()
	var end=r.echoes.destination()
	w.arrive(end+Vector2(1,1))
	w.wild.stream()
	r.data.choices.escort=1.
	r.echoes.find()
	w.play()
	await shot("Sad")
	expect(not w.geo.ground_mat.get_shader_parameter("lookout"),"blend off")
	progress(42)
	r.enter(true)
	r.cave.pt=Vector2(0,17)
	w.tracker.select_goal("flames")
	await press(KEY_M)
	await shot("Plan")
	await press(KEY_M)
	w.wild.selected=0
	w.tracker.select_goal("field")
	await press(KEY_M)
	await shot("Ven")
	m.close()
	await w.drain_audio()
	w.queue_free()
	for i in 3:await process_frame
	print("VIEWS ",checks," checks, ",errors," errors")
	quit(errors)
