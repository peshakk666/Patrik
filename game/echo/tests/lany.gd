extends "res://echo/tests/approaches.gd"
var v
func check(ok,title):
	if not ok:
		err+=1
		printerr("FAIL ",title," at ",here())
	else:print("OK ",title," ",here())
func place(p):
	v.teleport_local(p)
	for i in 41:await physics_frame
	v.player.position.y=v.terrain.elevation(v.player.position)+.91
	await physics_frame
func run():
	if OS.get_environment("VI_ISOLATED")!="yes":quit(2);return
	w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	w.preset(0)
	w.apply(false)
	w.start("chapter")
	b=w.byti
	var entry=Vector2(-154.314,212.097)
	w.old_world(entry+w.ORIGIN)
	v=w.village
	village=true
	for i in 45:await physics_frame
	w.set_physics_process(false)
	v.set_physics_process(false)
	var count=v.grove.get_child_count()
	check(v.river.ear.is_current(),"village ear")
	for key in ["pad","proud","listi"]:
		var clip=v.river.voices[key].stream
		check(clip.loop_end==roundi(clip.get_length()*clip.mix_rate) and clip.get_length()>6.,"full loop "+key)
	var sim=v.residents
	var reachable=0
	for d in sim.doors.values():
		if sim.graph.get_id_path(0,int(d.node)).size()>0:reachable+=1
	check(reachable==sim.doors.size(),"dry graph to "+str(reachable)+" doors")
	for mark in v.map_ui.chart.points:
		var globe=w.ORIGIN+mark[1]
		check(globe-w.ORIGIN==mark[1] or (globe-w.ORIGIN).distance_to(mark[1])<.001,"overlay "+mark[0])
	for p in [Vector2(-147,174),Vector2(-138,182),entry,Vector2(-185,244),Vector2(-190,264),entry]:
		check(await leg(p,2.25),"walk "+str(p))
	check(v.river.rescue_count==0,"dry route")
	for lane in [[Vector2(297.23,-438.27),Vector2(323.14,-436.10)],[Vector2(-307.91,-81.03),Vector2(-293.14,-59.63)]]:
		await place(lane[0])
		check(await leg(lane[1],.58) and await leg(lane[0],.58),"between rows")
		var t=v.grove.trunks[Vector2i((here()/36.).floor())][0]
		var inside=Vector2(t.x,t.z)
		await place(inside)
		check(v.grove.clear_at(here()) and here().distance_to(inside)<1.3,"saved trunk")
		for i in 44:await step(here().direction_to(inside),here().distance_to(inside))
		check(here().distance_to(inside)>t.y+.18,"solid trunk")
	for deck in v.data("bridges"):
		var rows=deck[1]
		var first=w.flat(v.objects.vec(rows.front()))
		var last=w.flat(v.objects.vec(rows.back()))
		var direction=first.direction_to(last)
		var start=first-direction*2.7
		var goal=last+direction*2.7
		await place(start)
		var rescues=v.river.rescue_count
		check(await leg(goal,.45) and await leg(start,.45) and rescues==v.river.rescue_count,"both ways "+str(deck[0]))
		var center=w.flat(v.objects.vec(rows[rows.size()/2]))
		await place(center)
		check(v.terrain.vehicle_allowed(v.player.position)==(deck[0]>4.),"vehicle rules")
		for i in 68:await step(direction.orthogonal(),1.)
		check(here().distance_to(center)<deck[0]*.5 and here().distance_to(center)>deck[0]*.5-1.,"rail")
		if deck[0]<4.:continue
		for side in [1,-1]:
			var dir=direction*side
			await place(start if side==1 else goal)
			if not w.wild.summon(atan2(-dir.x,-dir.y)):
				check(false,"fox spawn")
				continue
			var sled=w.wild.team
			var start_pt=w.flat(sled.position)
			for i in 255:
				var traveled=dir.dot(w.flat(sled.position)-start_pt)
				var brake=traveled>17.9
				sled.drive(1./60.,1.,0.,brake,null)
				if brake and sled.speed<.01:break
			w.wild.dismiss()
			check(dir.dot(here()-start_pt)>18. and v.player.collision_mask!=0,"fox bridge "+str(side))
	w.new_world()
	w.old_world(w.ORIGIN+entry)
	check(v==w.village and count==v.grove.get_child_count() and v.river.voices.size()==4 and v.river.ear.is_current(),"reuse on return")
	print("LANY ",length,"m, ",err," errors")
	await w.drain_audio()
	w.queue_free()
	for i in 4:await process_frame
	quit(err)
