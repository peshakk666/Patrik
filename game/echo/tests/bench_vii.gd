extends SceneTree
var w
func _initialize():
	if OS.get_environment("VI_ISOLATED")!="yes" or not DirAccess.dir_exists_absolute(OS.get_environment("DEST")):
		quit(2)
		return
	run.call_deferred()
func run():
	var t=Time.get_ticks_msec()
	w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	w.preset(0)
	w.apply(false)
	w.start("chapter")
	print("BOOT ",Time.get_ticks_msec()-t)
	for pair in [["ohen",w.START],["les",w.Forest],["martin",w.ruins.SHRINE+Vector2(1.42,-.45)],["krajina",Vector2(-126,-142)]]:
		t=Time.get_ticks_msec()
		w.arrive(pair[1])
		w.geo.update(w.hero.position,true)
		print("SECTOR ",pair[0]," ",Time.get_ticks_msec()-t)
		for j in 3:await RenderingServer.frame_post_draw
		var worst=0
		var begin=Time.get_ticks_usec()
		var former=begin
		for i in 8:
			await RenderingServer.frame_post_draw
			var now=Time.get_ticks_usec()
			worst=maxi(worst,now-former)
			former=now
		var ms=(former-begin)/8000.
		print("BENCH ",pair[0]," ",[1000./ms,ms,worst*.001,OS.get_static_memory_usage(),Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)])
		root.get_texture().get_image().save_png(OS.get_environment("DEST")+"/"+pair[0]+".png")
	await w.drain_audio()
	w.queue_free()
	for i in 3:await process_frame
	quit()
