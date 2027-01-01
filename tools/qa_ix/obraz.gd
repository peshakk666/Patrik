extends SceneTree
# Diagnostic only. Two offscreen renders, not a graphics benchmark.
func _initialize():
	if OS.get_environment("VI_ISOLATED")!="yes" or DisplayServer.get_name()=="headless" or not DirAccess.dir_exists_absolute(OS.get_environment("DEST")):
		quit(2)
		return
	run.call_deferred()

func run():
	var w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	w.preset(0)
	w.apply(false)
	w.start("chapter")
	w.old_world(w.ORIGIN+Vector2(-154.314,212.097))
	var v=w.village
	var paths={"obec":Vector2(-154.314,212.097),"sad":Vector2(310,-435)}
	for k in paths:
		v.teleport_local(paths[k])
		v.zoom=29.
		v.move_camera(1.)
		for i in 4:await RenderingServer.frame_post_draw
		var img=root.get_texture().get_image()
		print("RENDER ",k," ",RenderingServer.get_video_adapter_name()," ",img.get_size()," draws ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		if img.save_jpg(OS.get_environment("DEST").path_join(k+".jpg"),.93)!=OK:quit(1);return
	await w.drain_audio()
	w.queue_free()
	for i in 3:await process_frame
	quit()
