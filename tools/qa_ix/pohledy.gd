extends SceneTree
func _initialize():
	if OS.get_environment("VI_ISOLATED")!="yes" or not DirAccess.dir_exists_absolute(OS.get_environment("IX_SHOTS")):
		quit(2)
		return
	run.call_deferred()
func run():
	var start=Time.get_ticks_msec()
	var w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	w.preset(1)
	w.apply(false)
	w.start("chapter")
	var begin=Time.get_ticks_msec()
	w.old_world(w.ORIGIN+Vector2(310,-435))
	print("TIMES ",begin-start," ",Time.get_ticks_msec()-begin," ",Time.get_ticks_msec()-start," ",OS.get_static_memory_usage())
	var v=w.village
	v.teleport_local(Vector2(310,-435))
	v.weather.hours=15.
	v.yaw=-.48
	v.iso_pitch=.73
	v.zoom=18
	v.move_camera(1.)
	for month in [1,2,3,4]:
		w.options.season_choice=month
		v.weather.scenery(w,.16)
		v.weather.apply_environment()
		w.weather.sky_timer=0.
		w.weather.calendar(.1,true)
		for j in 3:await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg(OS.get_environment("IX_SHOTS")+"/season"+str(month)+".jpg",.91)
	w.options.season_choice=1
	await frame_at(w,0,"jablon")
	w.wild.add_moment(0)
	w.wild.observe(0)
	w.wild.remember(0)
	w.play()
	w.rpg.paths.accept("path_apple")
	w.rpg.focus("path_apple",0)
	await frame_at(w,2,"vaha",Vector2(4,5))
	w.book.open(4)
	w.book.flip_diary()
	await snapshot("kniha")
	w.book.close()
	await w.drain_audio()
	w.queue_free()
	for f in 3:await process_frame
	quit()

func frame_at(w,i,what,by=Vector2(0,3.8)):
	var v=w.village
	v.teleport_local(w.wild.PLACES[i][3]+by)
	w.wild.stream()
	v.yaw=-.48
	v.iso_pitch=.59
	v.zoom=9
	v.move_camera(1.)
	await snapshot(what)
func snapshot(what):
	for j in 4:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(OS.get_environment("IX_SHOTS")+"/"+what+".jpg",.93)
