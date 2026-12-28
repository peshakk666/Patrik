extends SceneTree
var w
func _initialize():
	run.call_deferred()
func run():
	w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	w.preset(1)
	w.apply(false)
	w.start("forest")
	for place in ["forest","fire"]:
		if place=="fire":w.arrive(Vector2(-2,1.3))
		for j in 3:await RenderingServer.frame_post_draw
		var t=Time.get_ticks_msec()
		for j in 10:await RenderingServer.frame_post_draw
		print("BENCH ",place," renderer ",RenderingServer.get_video_adapter_name()," ",root.size," ms/10 ",Time.get_ticks_msec()-t," calls ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," primitives ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
		root.get_texture().get_image().save_png("/workspace/"+place+".png")
	w.queue_free()
	for i in 4:await process_frame
	quit()
