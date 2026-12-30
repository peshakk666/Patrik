extends "res://echo/tests/bench_viii.gd"
func run():
	w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	w.preset(0)
	w.options.weather=1
	w.apply(false)
	w.start("chapter")
	var lights=w.ruins.find_children("*","Light3D",true,false).filter(func(n):return n.visible)
	var sparks=w.ruins.find_children("*","CPUParticles3D",true,false)+w.ruins.find_children("*","GPUParticles3D",true,false)
	sparks=sparks.filter(func(n):return n.visible)
	print("DISPLAY ",RenderingServer.get_video_adapter_name()," ",root.size," lights ",lights.size()," particles ",sparks.size())
	for mode in ["base","no_lights","hearth_only","shadows_on","no_particles","base_again"]:
		for n in lights:n.visible=mode!="no_lights" and (mode!="hearth_only" or n==w.ruins.glow)
		for n in sparks:n.visible=mode!="no_particles"
		w.env.sun.shadow_enabled=mode=="shadows_on"
		await sample(mode)
	for i in 2:
		w.ruins.castle.look(i)
		for j in 4:await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg(OS.get_environment("DEST")+"/vista%d.jpg"%i,.91)
		w.ruins.castle.resume()
	w.geo.profiling=true
	for i in 3:
		for p in [w.Forest,w.START]:
			w.geo.timings.clear()
			var t=Time.get_ticks_usec()
			w.arrive(p)
			w.geo.update(w.hero.position,true)
			print("BUILD ",i," ",p," ",Time.get_ticks_usec()-t," ",w.geo.timings)
			if p==w.Forest:await sample("forest"+str(i))
	w.set_physics_process(false)
	for i in 3:
		for fox in [false,true]:
			for back in [false,true]:await traverse(fox,back,i)
	await w.drain_audio()
	w.queue_free()
	for i in 3:await process_frame
	quit()

func sample(mode):
	for j in 6:await RenderingServer.frame_post_draw
	var last=Time.get_ticks_usec()
	var begin=last
	var frames=[]
	var count=maxi(32,int(OS.get_environment("SAMPLES")))
	for i in count:
		await RenderingServer.frame_post_draw
		var now=Time.get_ticks_usec()
		frames.append((now-last)*.001)
		last=now
	frames.sort()
	print("BENCH ",mode," ",[(last-begin)*.001/count,frames[ceili(.95*count)-1],frames[-1]])

# Follow the same forest bend in both directions. Fixed simulation increments
# ensure that a slow renderer cannot skip the tile boundary.
func traverse(fox,reverse,trial):
	var direction=Vector2(15.,-87.17).direction_to(Vector2(24.03,-119.4))
	if reverse:direction=-direction
	var midpoint=Vector2(17.474,-96.)
	var origin=midpoint-direction*3.
	w.arrive(origin)
	w.geo.update(w.hero.position,true)
	if fox:
		if not w.wild.summon(atan2(-direction.x,-direction.y)):
			printerr("FAIL summon")
			return
	var before=w.geo.center
	for j in 5:await RenderingServer.frame_post_draw
	var last=Time.get_ticks_usec()
	var begin=last
	var frames=[]
	var count=maxi(46,int(OS.get_environment("SAMPLES")))
	var dt=1.6/count
	for j in count:
		if fox:
			w.wild.team.drive(dt,1.,0.,false,null)
			w.hero.position=w.wild.team.position
		else:w.move_to(direction*dt*3.9)
		w.geo.update(w.hero.position)
		w.follow(dt)
		await RenderingServer.frame_post_draw
		var now=Time.get_ticks_usec()
		frames.append((now-last)*.001)
		last=now
	frames.sort()
	print("CROSS ",trial," fox=",fox," back=",reverse," ",[(last-begin)*.001/count,frames[ceili(.95*count)-1],frames[-1]]," ",before," -> ",w.geo.center)
	if before==w.geo.center:printerr("FAIL no crossing")
	if fox:w.wild.dismiss()
