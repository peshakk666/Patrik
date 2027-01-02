extends SceneTree
# Same game camera and settings for both revisions. Only use with a disposable profile.
var dest:=OS.get_environment("IX_SHOTS")
var quality:=1
var w
func _initialize():
	if OS.get_environment("VI_ISOLATED")!="yes" or DisplayServer.get_name()=="headless" or not DirAccess.dir_exists_absolute(dest):
		quit(2)
		return
	if OS.has_environment("IX_QUALITY"):quality=clampi(OS.get_environment("IX_QUALITY").to_int(),0,3)
	run.call_deferred()

func photo(id):
	for i in 3:await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	var draws=Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
	print("SHOT ",id," ",img.get_size()," draws ",draws," nodes ",get_node_count())
	if img.save_jpg(dest.path_join(id+".jpg"),.95)!=OK:quit(1)

func run():
	seed(963)
	w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	w.preset(quality)
	w.apply(false)
	w.start("chapter")
	w.zoom=8.5
	w.follow(1.)
	await photo("ohen")
	w.arrive(w.ruins.SHRINE)
	w.elevation_angle=.55
	w.yaw=-.73
	w.zoom=11.
	w.follow(1.)
	await photo("skaly")
	w.old_world(w.ORIGIN+Vector2(-154.314,212.097))
	var v=w.village
	v.yaw=-.48
	v.iso_pitch=.70
	v.zoom=15.
	for slot in [["obec",Vector2(-154.314,212.097),1,1],["sad",Vector2(310,-435),11,3],["noc",Vector2(-154.314,212.097),9,1]]:
		# Travel spawns above the terrain. Do not compare screenshots mid-fall.
		RenderingServer.render_loop_enabled=false
		v.teleport_local(slot[1])
		for j in 55:
			await physics_frame
		RenderingServer.render_loop_enabled=true
		if not v.player.is_on_floor():
			printerr("FAIL no ground at ",slot[0])
			quit(1)
			return
		v.weather.hours=14.
		w.options.weather=slot[2]
		w.options.season_choice=slot[3]
		for i in 60:
			v.weather.scenery(w,.15)
		v.weather.apply_environment()
		w.weather.sky_timer=0.
		w.weather.calendar(.1,true)
		v.move_camera(1.)
		await photo(slot[0])
	await w.drain_audio()
	w.queue_free()
	for i in 4:await process_frame
	quit()
