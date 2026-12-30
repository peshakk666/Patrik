extends SceneTree
var failed=0
func _initialize():run.call_deferred()
func shot(key):
	if DisplayServer.get_name()=="headless" or OS.get_environment("DEST")=="":return
	for i in 3:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_environment("DEST")+"/"+key+".png")
func run():
	if OS.get_environment("VI_ISOLATED")!="yes":quit(2);return
	var w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	await shot("MenuII")
	w.ui.controls()
	await shot("Ovladani")
	w.start("forest")
	w.ui.atlas()
	var m=w.ui.card.get_child(-1).get_child(0)
	for i in 3:await process_frame
	for i in 3:
		if i==1:m.locate(Vector2(2740,-4484),2.)
		if i==2:m.locate(Vector2(2514,-3646),6.2)
		for j in 35:m._process(.05)
		m.queue_redraw()
		await shot("Atlas"+str(i))
		for j in m.labels.size():
			for k in j:
				if m.labels[j].intersects(m.labels[k]):failed+=1
		print("Map level ",m.zoom," labels ",m.labels.size()," objects ",m.hits.size())
		if DisplayServer.get_name()!="headless" and m.labels.is_empty():failed+=1
	var before=w.tracker.focus
	var row=m.features.filter(func(r):return r.get("quest")=="spring")[0]
	m.choose(row)
	if w.tracker.focus!=before or w.rpg.phase("spring")!=0:failed+=1
	m.follow(row)
	if w.tracker.focus!="quest" or w.rpg.chosen!="spring":failed+=1
	m.follow(row)
	if not w.tracker.stopped:failed+=1
	for i in 4:
		m.toggle(false,i)
		if m.enabled(i):failed+=1
	m.reset_view()
	if not m.filters.all(func(sw):return sw.button_pressed):failed+=1
	w.play()
	print("FAILED ",failed)
	await w.drain_audio()
	w.queue_free()
	for j in 4:await process_frame
	quit(failed)
