extends SceneTree
func _initialize():
	verify.call_deferred()
func verify():
	var w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	w.set_physics_process(false)
	var failures=0
	for place in ["forest","shrine","road"]:
		if place=="road" and not OS.get_cmdline_user_args().has("--full"):break
		w.start(place)
		w.travel=true
		var distance=0.
		var step=0
		while step<81000 and w.point().length()>2.34:
			step+=1
			if step%70==1:
				w.geo.update(w.hero.position)
				await physics_frame
			var p=w.point()
			var q=w.direction_to(p)
			var moved=w.move_to(p.direction_to(q)*.11)
			distance+=moved
			if moved<.001:
				print("STUCK at ",p," to ",q," i=",w.last_route)
				break
		print(place," ",w.point()," length ",distance," route ",w.last_route)
		if w.point().length()>2.35:failures+=1
	w.queue_free()
	await process_frame
	await process_frame
	quit(failures)
