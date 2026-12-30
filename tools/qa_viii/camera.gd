extends SceneTree
var w
var out=OS.get_environment("DEST")
var b
var ms=0
func _initialize():
	if not DirAccess.dir_exists_absolute(out) or OS.get_environment("VI_ISOLATED")!="yes":quit(2);return
	run.call_deferred()
func shot(id):
	for j in 3:await RenderingServer.frame_post_draw
	var frames=[]
	var t=Time.get_ticks_usec()
	for i in (12 if id in ["ohen","krajina","martin","les"] else 1):
		await RenderingServer.frame_post_draw
		var now=Time.get_ticks_usec()
		frames.append((now-t)*.001)
		t=now
	frames.sort()
	print("VIEW ",id," ",[frames.reduce(func(x,y):return x+y)/frames.size(),frames[ceili(.95*frames.size())-1],OS.get_static_memory_usage(),ms,Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)])
	root.get_texture().get_image().save_png(out+"/"+id+".png")
func point(p,yaw=0.,size=12.,pitch=.66,sky=0):
	w.options.atmosphere=sky
	w.env.apply(w.options)
	w.weather.sky=w.weather.palette(sky)
	w.yaw=yaw
	w.elevation_angle=pitch
	w.zoom=size
	var t=Time.get_ticks_msec()
	w.arrive(p)
	w.geo.update(w.hero.position,true)
	ms=Time.get_ticks_msec()-t
	w.ui.toast.text=""
	w.follow(1.)
func run():
	var t=Time.get_ticks_msec()
	w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	w.preset(0)
	w.apply(false)
	b=w.byti
	await shot("menu")
	w.start("chapter")
	print("BOOT ",Time.get_ticks_msec()-t)
	point(w.START,-1.15,10.,.65,3)
	await shot("ohen")
	point(Vector2(-11,-15),2.85,24.,.75,3)
	await shot("prvni")
	point(Vector2(-11,-7),-2.02,19.,.78,3)
	await shot("druhe")
	point(w.START,-1.15,10.,.6,4)
	await shot("noc")
	for i in 2:
		point(w.flat(w.ruins.castle.viewpoints[i]),0.,14.)
		w.ruins.castle.look(i)
		await shot(["baba","panna"][i])
		w.ruins.castle.resume()
	point(Vector2(-18,-105),0.,14.)
	w.ui.clear("vista")
	w.camera.projection=Camera3D.PROJECTION_PERSPECTIVE
	w.camera.fov=43
	w.camera.near=.1
	for signum in [-1,1]:
		w.camera.position=Vector3(signum*44,49,12+signum*135)
		w.camera.look_at(Vector3(1,19,14))
		await shot("trosky"+str(signum))
	w.ruins.castle.resume()
	for v in [["les",0,.45,24.,.54],["mys",2,.06,8.,.57],["katedrala",5,-.51,24.,.52],["kapka",7,-.12,10.,.57]]:
		point(w.ruins.maze.P[v[1]],v[2],v[3],v[4],3)
		await shot(v[0])
	point(Vector2(-70.3,-95.6),.28,6.9,.69,3)
	await shot("martin")
	point(Vector2(-126,-142),-.8,21.,.59,3)
	await shot("krajina")
	var d=preload("res://echo/tests/veil.gd").progress(5)
	w.memory[b.KEY]=d
	b.reset(w.memory)
	for i in [31,28,2,0,4]:
		w.wild.selected=i
		await w.wild.go_to_pin()
		w.wild.stream()
		await shot("misto"+str(i))
		if i==28:
			w.rpg.enter()
			await shot("kurnik")
			w.rpg.exit_cave()
	w.home()
	await w.drain_audio()
	w.queue_free()
	for i in 4:await process_frame
	quit()
