extends SceneTree
var w
func _initialize():run.call_deferred()
func shot(place):
	var started=Time.get_ticks_msec()
	for j in 4:await RenderingServer.frame_post_draw
	print("GPU ",RenderingServer.get_video_adapter_name()," ",place," / ",root.size," ms/4 ",Time.get_ticks_msec()-started," calls ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	root.get_texture().get_image().save_png("/workspace/"+place+".png")
func run():
	w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	w.reset_memory()
	w.old_world()
	var v=w.village
	await shot("ZernovIII")
	v.teleport_local(Vector2(-154.314,212.097))
	await shot("SykoriceIII")
	v.zoom=8.
	v.camera.size=8.
	await shot("KapuceIII")
	w.queue_free()
	for j in 3:await process_frame
	quit()
