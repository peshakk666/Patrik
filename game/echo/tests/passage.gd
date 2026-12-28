extends SceneTree
var w
var failed=0
var length=0.
func _initialize():
	verify.call_deferred()

func verify():
	w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	w.preset(0)
	w.options.density=1.
	w.apply(false)
	w.start("forest")
	w.set_physics_process(false)
	var r=w.geo.route
	var first=0 if OS.get_cmdline_user_args().has("--full") else r.size()-11
	if first==0:w.arrive(r[0])
	var start=Time.get_ticks_msec()
	for k in range(first,r.size()):
		var end=r[k]
		var count=0
		while w.point().distance_to(end)>.08:
			var p=w.point()
			if count%44==0:
				w.geo.update(w.hero.position)
				await physics_frame
			length+=w.move_to(p.direction_to(end)*minf(.17,p.distance_to(end)))
			count+=1
			if w.point().distance_to(end)>p.distance_to(end)-.01 or count>3000:
				print("BLOCK ",k," ",w.hero.position," => ",end)
				failed+=1
				w.arrive(end)
				break
		if k%40==0:print("via ",k," ",w.point())
	print("Reached ",w.hero.position," distance ",length," blocks ",failed," in ",Time.get_ticks_msec()-start,"ms")
	w.arrive(Vector2(-2,0))
	await physics_frame
	for i in 12:
		w.move_to(Vector2(.11,0))
		print("fire ",w.hero.position)
	if w.hero.position.x> -1.3:failed+=1
	await w.drain_audio()
	w.queue_free()
	await create_timer(.16).timeout
	quit(1 if failed>0 else 0)
