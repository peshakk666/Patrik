extends "res://echo/tests/codex.gd"
# Exercise 10 village days (10,800 s). Accelerate simulation clocks, never
# the global physics time scale. Sample distant NPCs from the map edge. Separate route tests cover real movement.
func run():
	if OS.get_environment("VI_ISOLATED")!="yes":quit(2);return
	w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	m=w.book
	b=w.byti
	w.preset(0)
	w.apply(false)
	w.start("chapter")
	progress(5)
	var original=b.s.snapshot()
	w.tracker.select_goal("")
	w.old_world(w.ORIGIN+Vector2(-740.,-1070.))
	var v=w.village
	var sim=v.residents
	var grove_nodes=v.grove.get_child_count()
	var population=sim.people.keys()
	var day=v.weather.day
	var slots=[]
	var used=[]
	var saves=0
	var last_serial=0
	var states={}
	var start=Time.get_ticks_msec()
	w.set_process(false)
	v.set_physics_process(false)
	sim.set_physics_process(false)
	for i in 10:
		for j in 2160:
			v.weather.tick(.5,v.player.position)
			sim._physics_process(.5)
			w._process(.5)
			if w.save_timer==0.:
				var disk=w.read_save("pout")
				expect(disk.get("serial",0)>last_serial,"new autosave")
				last_serial=disk.get("serial",0)
				saves+=1
			if j%120==0:
				if i==0:print("warmup tick ",j," elapsed ",Time.get_ticks_msec()-start," actors ",sim.actors.size())
				for p in sim.people.values():
					states[p.state]=true
					if not p.xy.is_finite():expect(false,"invalid position "+p.id)
				await physics_frame
		expect(v.weather.day==day+i+1,"calendar")
		expect(sim.people.keys()==population and sim.actors.size()<=population.size(),"stable population")
		expect(w.save_path("turn"),"daily checkpoint")
		w.load_path("turn")
		for t in 4:await process_frame
		expect(w.in_village() and w.village==v and v.grove.get_child_count()==grove_nodes,"no duplicate scene")
		expect(b.s.snapshot()==original and w.tracker.stopped,"epilogue and tracker")
		expect(v.terrain.sectors.size()<=9 and v.objects.tree_bodies.size()<=9,"bounded physics")
		slots.append(get_node_count())
		used.append(OS.get_static_memory_usage())
		print("DAY ",i+1," active ",sim.actors.size()," nodes ",slots.back()," bytes ",used.back())
	expect(saves==110 and states.size()>=3,"autosave count and village life")
	expect(used.back()<=used[2]+32*1024*1024,"bounded memory")
	print("ENDURANCE IX 10800 simulated seconds, ",saves," autosaves, ",population.size()," residents, ",states.size()," states, ",Time.get_ticks_msec()-start," ms, ",checks," checks, ",errors," errors")
	await w.drain_audio()
	w.queue_free()
	for i in 4:await process_frame
	quit(1 if errors else 0)
