extends "res://echo/tests/footpaths.gd"
# Each leg starts on a sampled road. No position correction between start and return.
func nearest(p):
	var best=INF
	var found=null
	var dx=.9 if village else 1.5
	var uv=w.geo.pixel(p.x,p.y)
	for n in 180:
		if (n-1)*dx>best:break
		for i in range(-n,n+1):
			for side in [-1,1]:
				for offset in [Vector2(i,side*n),Vector2(side*n,i)]:
					var v=p+offset*dx
					if not village:v=Vector2(uv+Vector2i(offset))*1.5-Vector2(1056,6048)
					var distance=p.distance_to(v)
					if distance>=best:continue
					if village:
						if not w.village.terrain.is_road(Vector3(v.x,0,v.y)):continue
					elif w.geo.soil.get_pixelv(w.geo.pixel(v.x,v.y)).r<.24:continue
					best=distance
					found=v
	return found

func leg(dest,limit):
	# Prefer a direct line. Reuse the collision-aware footpath solver for detours.
	for i in 12:
		var old=here()
		for j in 1600:
			var d=here().distance_to(dest)
			if d<limit:return true
			var start=here()
			await step(start.direction_to(dest),d)
			if here().distance_to(dest)>d-.012:break
		if await check_goal(dest,limit):return true
		if here().distance_to(old)<.3:break
	return false

func run():
	if OS.get_environment("VI_ISOLATED")!="yes":quit(2);return
	w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	w.preset(0)
	w.options.density=1.
	w.apply(false)
	w.start("chapter")
	b=w.byti
	var a=w.wild
	w.set_physics_process(false)
	var rides=0
	var priority=[19,24,27,29,30,32]
	for i in priority+range(14,52).filter(func(k):return k not in priority)+range(14):
		var spot=a.PLACES[i]
		village=spot[2]
		if village and not w.in_village():
			w.old_world(spot[3]+w.ORIGIN)
			w.village.set_physics_process(false)
			for j in 5:await physics_frame
		var road=nearest(spot[3])
		if road==null:err+=1;printerr("NO ROAD ",i);continue
		if village:
			w.village.teleport_local(road)
			w.village.player.position.y=w.village.terrain.elevation(w.village.player.position)+.91
			w.village.objects.update_tree_collisions(w.village.player.position)
		else:w.arrive(road)
		a.stream()
		for j in 2:await physics_frame
		var first=here()
		var ok=await leg(spot[3],4.7)
		a.stream()
		await physics_frame
		ok=ok and a.within(i) and a.active.has(i)
		if i==32:
			for choice in ["roots","stream"]:
				w.rpg.data.choices.spring=choice
				w.rpg.data.log.returnflow=1
				a.active[32].refresh()
				if not await leg(w.rpg.echoes.destination(),2.7) or not await leg(spot[3],4.7):ok=false
			w.rpg.data.choices.erase("spring")
			w.rpg.data.log.erase("returnflow")
			a.active[32].refresh()
		if not ok or not await leg(first,1.35):
			err+=1
			printerr("BLOCKED ",i," ",first," -> ",spot[3]," at ",here())
			continue
		reached[i]=true
		if not a.summon(first.angle_to_point(spot[3])):
			err+=1;printerr("NO TEAM ",i);continue
		var start=a.team.position
		for j in 32:a.team.drive(1./60.,1.,0.,false,null)
		for j in 35:a.team.drive(1./60.,0.,0.,true,null)
		var dist=start.distance_to(a.team.position)
		var stopped=absf(a.team.speed)<.01
		a.dismiss()
		if not a.riding() and stopped and dist>.16 and a.player().collision_mask:rides+=1
		else:err+=1;printerr("RIDE ",i," ",dist)
		print("APPROACH ",i," ",first," ",snapped(first.distance_to(spot[3]),.1)," m")
	print("ACCESS ",reached.size()," sites, ",rides," rides, ",length," m, ",err," errors")
	await w.drain_audio()
	w.queue_free()
	for j in 4:await process_frame
	quit(err)
