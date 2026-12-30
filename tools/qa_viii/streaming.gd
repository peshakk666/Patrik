extends SceneTree
# Paired headless probe for VIII PCKs. Feed 10 cm steps on both sides of Z=-96.
var failures=0
var w
func _initialize():
	if OS.get_environment("VI_ISOLATED")!="yes":quit(2);return
	run.call_deferred()

func run():
	w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	w.preset(0)
	w.apply(false)
	w.start("chapter")
	w.set_physics_process(false)
	var g=w.geo
	var start=Vector2(17.474,-95.8)
	w.arrive(start)
	g.update(w.hero.position,true)
	await physics_frame
	for i in 12:
		var times=[]
		var count=[]
		var step=-.1 if i%2==0 else .1
		for j in 6:
			w.move_to(Vector2(0,step))
			var p=w.hero.position
			var us=Time.get_ticks_usec()
			g.update(p)
			times.append((Time.get_ticks_usec()-us)*.001)
			count.append(g.tiles.size())
			# The capsule and a 24 m reserve must stay inside the streamed area.
			for dx in [-24,0,24]:
				for dz in [-24,0,24]:
					var key=g.tile(Vector2(p.x+dx,p.z+dz))
					if not g.tiles.has(key) or g.tiles[key].is_queued_for_deletion():failures+=1
			await physics_frame
		if g.tiles.size()!=9 or g.pending or g.center.y!=(-2 if i%2==0 else -1):failures+=1
		print("BOUNDARY ",i," max ",times.max()," total ",times.reduce(func(a,b):return a+b)," tiles ",count)
	print("SAFETY ",failures)
	await w.drain_audio()
	w.queue_free()
	for j in 4:await process_frame
	quit(failures)
