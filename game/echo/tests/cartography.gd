extends SceneTree
var failed=0
func _initialize():run.call_deferred()
func shot(key):
	if DisplayServer.get_name()=="headless":return
	for i in 3:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/workspace/"+key+".png")
func run():
	var w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	await shot("MenuII")
	w.ui.controls()
	await shot("Ovladani")
	w.start("forest")
	w.ui.atlas()
	var m=w.ui.card.get_child(1).get_child(0)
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
	m.choose(m.features[0])
	if w.tracker.focus!="quest":failed+=1
	w.play()
	print("FAILED ",failed)
	await w.drain_audio()
	w.queue_free()
	for j in 4:await process_frame
	quit(failed)
