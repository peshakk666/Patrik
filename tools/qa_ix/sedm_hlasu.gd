extends "res://echo/tests/codex.gd"
# Capture render frames only on a fresh isolated QA profile.
func shot(key):
	for j in 3:await RenderingServer.frame_post_draw
	var pic=root.get_texture().get_image()
	if pic.save_jpg(OS.get_environment("IX_SHOTS")+"/"+key+".jpg",.93)!=OK:quit(1)
	print("CAPTURE ",key," ",pic.get_size())

func run():
	if OS.get_environment("VI_ISOLATED")!="yes" or not DirAccess.dir_exists_absolute(OS.get_environment("IX_SHOTS")):quit(2);return
	w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	m=w.book
	b=w.byti
	w.preset(1)
	w.options.season_choice=2
	w.apply(false)
	w.start("chapter")
	w.tracker.select_goal("")
	var r=w.rpg
	for id in r.paths.ids:
		r.data.log[id]=3
		r.data.choices[id]="b" if id in ["path_garden","path_house","path_morning"] else "a"
	r.data.heard=["path_apple","path_garden","path_infinite"]
	w.old_world(w.ORIGIN+w.wild.PLACES[0][3]+Vector2(1.6,3.8))
	var v=w.village
	v.weather.hours=16.5
	v.weather.scenery(w,.16)
	v.weather.apply_environment()
	for i in [0,7,1]:
		v.teleport_local(w.wild.PLACES[i][3]+Vector2(1.4,3.1))
		v.player.position.y=v.terrain.elevation(v.player.position)+.91
		w.wild.stream()
		v.yaw=.32
		v.iso_pitch=.48
		v.zoom=6.
		v.move_camera(1.)
		await shot("place"+str(i))
	w.wild.interact(1)
	r.paths.visits.read("path_call")
	await shot("prosba")
	w.chapter.close()
	m.diary=true
	m.open(4)
	await shot("kniha")
	m.panel.find_child("Noty",true,false).slots[1].pressed.emit()
	await shot("ton")
	m.show_return(1)
	await shot("atlas")
	m.close()
	await w.drain_audio()
	w.queue_free()
	for j in 3:await process_frame
	quit(0)
