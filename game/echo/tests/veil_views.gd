extends SceneTree
# Only run in an isolated profile, against a synthetic V run.
var w
var out=OS.get_environment("VI_OUT")
func _initialize():run.call_deferred()
func photo(id,frames=4):
	for i in frames:await RenderingServer.frame_post_draw
	var frame=root.get_texture().get_image()
	var err=frame.save_png(out+"/VI-"+id+".png")
	print("PHOTO ",id," ",err," ",frame.get_size()," memory ",OS.get_static_memory_usage())
func run():
	if out.is_empty() or DisplayServer.get_name()=="headless":quit(2);return
	var t=Time.get_ticks_msec()
	w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	await photo("menu")
	print("first four frames ",Time.get_ticks_msec()-t)
	w.start("chapter")
	await photo("start",9)
	w.ui.controls()
	await photo("controls")
	w.ui.veil_settings()
	await photo("options")
	w.play()
	var test=preload("res://echo/tests/veil.gd")
	if not w.byti.s.restore(test.progress(5)):quit(2);return
	w.byti.project()
	w.byti.sites.refresh()
	w.tracker.select_goal("")
	w.byti.navigation=2
	w.veil.vision_requested=true
	w.yaw=-.82
	w.zoom=10.
	w.follow(1.)
	await photo("ohen",12)
	w.veil.meditation=5.
	await photo("vratim",6)
	w.veil.knowledge()
	await photo("poznani",5)
	w.play()
	w.byti.travel("npc.martin")
	await photo("martin",8)
	w.veil.vision_requested=true
	w.zoom=12.
	w.yaw=1.09
	w.follow(1.)
	await photo("kremen",10)
	w.veil.release()
	w.arrive(w.Forest)
	w.options.weather=5
	w.zoom=15.
	w.follow(1.)
	await photo("les",10)
	for q in 4:
		w.preset(q)
		w.apply(false)
		await photo("preset"+str(q))
		t=Time.get_ticks_msec()
		for j in 8:await RenderingServer.frame_post_draw
		print("Q ",q," FPS/8 ",8000./(Time.get_ticks_msec()-t)," mem ",OS.get_static_memory_usage())
	w.preset(1)
	w.apply(false)
	await w.byti.travel("pond.willow")
	await photo("tun",9)
	w.veil.vision_requested=true
	await photo("vrba",9)
	await w.drain_audio()
	w.queue_free()
	for i in 4:await process_frame
	quit()
