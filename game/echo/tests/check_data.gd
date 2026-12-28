extends SceneTree
func _initialize():run.call_deferred()
func run():
	var w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	w.start("forest")
	for j in 4:
		w.preset(j)
		w.ui.settings()
	for j in 7:
		w.options.atmosphere=j
		w.env.apply(w.options)
		assert(w.env.mode==j)
	w.preset(1)
	w.apply(false)
	w.ui.atlas()
	w.play()
	w.ui.pause_screen()
	w.manual_save()
	w.manual_save()
	w.ui.slots()
	assert(w.has_save() and not w.read_save("pout.bak").is_empty())
	for bad in ["?","{}","[]","null","{\"version\":9}","{\"version\":1}"]:
		var fl=FileAccess.open("user://byti2-test_invalid.json",FileAccess.WRITE)
		fl.store_string(bad)
		fl.close()
		assert(w.read_save("test_invalid").is_empty())
	w.load_path("pout.bak")
	assert(w.ui.section=="play")
	w.ui.menu()
	w.ui.paths()
	await w.drain_audio()
	w.queue_free()
	for i in 3:await process_frame
	print("DATA OK")
	quit()
