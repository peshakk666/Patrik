extends SceneTree
# Time just the active resident update at normal physics cadence. No
# acceleration, no simulated rendering, no gameplay writes outside QA.
func _initialize():
	if OS.get_environment("VI_ISOLATED")!="yes":quit(2);return
	run.call_deferred()

func run():
	var w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	w.preset(1)
	w.apply(false)
	w.start("chapter")
	w.old_world(w.ORIGIN+Vector2(-154.314,212.097))
	var v=w.village
	var sim=v.residents
	var errors=0
	sim.set_physics_process(false)
	for p in [Vector2(-154.314,212.097),Vector2(69.824,-727.054),Vector2(310,-435)]:
		v.teleport_local(p)
		var timings=[]
		var peak=0
		for i in 200:
			await physics_frame
			var start=Time.get_ticks_usec()
			sim._physics_process(1./60.)
			var t=Time.get_ticks_usec()-start
			if i>=20:timings.append(t)
			peak=maxi(peak,sim.actors.size())
		for actor in sim.actors.values():
			if not actor.position.is_finite():errors+=1
		timings.sort()
		print("RESIDENTS ",p," peak ",peak," us n/median/p95/max ",[timings.size(),timings[90],timings[170],timings.back()])
		sim.menu.draw_collisions()
		if not is_instance_valid(sim.menu.overlay) or sim.menu.overlay.get_child_count()==0:errors+=1
		sim.menu.draw_collisions()
	print("VILLAGE ACTIVE ",errors," errors")
	await w.drain_audio()
	w.queue_free()
	for i in 4:await process_frame
	quit(errors)
