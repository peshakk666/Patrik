extends "res://echo/tests/tisovka.gd"
# Capture the player's camera during actual keyboard-driven movement.
func frame(label):
	await RenderingServer.frame_post_draw
	var filename=OS.get_environment("DEST").path_join(label+".jpg")
	expect(root.get_texture().get_image().save_jpg(filename,.96)==OK,"write "+label)
	print(label," ",at()," wet=",v.river.wet," air=",not v.player.is_on_floor())

func run():
	if OS.get_environment("VI_ISOLATED")!="yes" or OS.get_environment("DEST").is_empty():
		quit(2)
		return
	w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	m=w.book
	b=w.byti
	w.preset(0)
	w.options.weather=1
	w.apply(false)
	w.start("chapter")
	w.old_world(w.ORIGIN+Vector2(-155,212))
	w.tracker.select_goal("")
	v=w.village
	var site=v.terrain.channel.flights[1]
	var dir=site[1]
	v.teleport_local(site[0]-dir*1.76)
	v.yaw=atan2(-dir.x,-dir.y)+PI*.5
	v.zoom=9.
	v.iso_pitch=.89
	v.weather.hours=15.
	v.weather.apply_environment()
	await wait(49)
	await frame("pred-odletem")
	key(KEY_D,true)
	key(w.keys.bindings.jump[0],true)
	await wait(27)
	expect(v.river.wet and not v.player.is_on_floor(),"airborne")
	await frame("prelet")
	await wait(40)
	key(KEY_D,false)
	key(w.keys.bindings.jump[0],false)
	await wait(19)
	await frame("pristani")
	expect(v.river.completed==1 and v.river.rescue_count==0 and v.player.is_on_floor(),"behind stream")
	await w.drain_audio()
	w.queue_free()
	await wait(3)
	print("FLIGHT PHOTOS ",checks," checks, ",errors," errors")
	quit(errors)
