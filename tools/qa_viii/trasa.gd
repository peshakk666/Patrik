extends "res://echo/tests/approaches.gd"
# Start an independent walking trial on each village road. Keep the same capsule on return.
var track=[]
func step(dir,d):
	await super.step(dir,d)
	if track.is_empty() or here().distance_to(track.back())>=1.:
		track.append(here())
func run():
	if OS.get_environment("VI_ISOLATED")!="yes":quit(2);return
	w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	w.preset(0)
	w.apply(false)
	w.start("chapter")
	b=w.byti
	var trips=[
		[Vector2(114,-618),Vector2(110,-586),Vector2(157,-552),Vector2(224,-523),Vector2(259,-473),Vector2(310,-437)],
		[Vector2(-146,174),Vector2(-160,175),Vector2(-172,161),Vector2(-179,135),Vector2(-208,79),Vector2(-236,27),Vector2(-256,-9),Vector2(-301,-70)]]
	w.old_world(trips[0][0]+w.ORIGIN)
	village=true
	w.set_physics_process(false)
	var v=w.village
	for trip in trips:
		v.teleport_local(trip[0])
		v.set_physics_process(true)
		for j in 52:await physics_frame
		v.set_physics_process(false)
		track.clear()
		var prev=length
		var rescues=v.river.rescue_count
		var targets=trip.slice(1)
		trip.reverse()
		targets.append_array(trip.slice(1))
		for p in targets:
			if not await leg(p,2.1):
				printerr("FAIL ",here()," -> ",p)
				err+=1
				break
			print("reached ",here())
			if p==trip[0]:print("TRACK ",JSON.stringify(track.map(func(u):return [u.x,u.y])))
		if v.river.rescue_count!=rescues:err+=1
		print("metres ",length-prev)
	await w.drain_audio()
	w.queue_free()
	for j in 3:await process_frame
	print("WALK ",length,"m, ",err," errors")
	quit(err)
