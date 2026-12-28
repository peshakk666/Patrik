extends SceneTree
# Offline logical travel benchmark; excludes renderer and rigid bodies.
func _initialize():run.call_deferred()
func run():
	var w=load("res://world.tscn").instantiate();root.add_child(w)
	var sim=w.residents;sim.set_physics_process(false)
	var custom:Dictionary=sim.json("res://custom/residents.json")
	var failures:=0
	for n in [30,100,250,500]:
		var begin:=Time.get_ticks_usec()
		var population=sim.Population.generate(sim.options,sim.doors,custom.people,n,sim.flat(w.player.position),sim.points)
		var init:=Time.get_ticks_usec()-begin
		sim.people=population
		begin=Time.get_ticks_usec()
		var steps:=0
		var indoor:=0
		var outside:=0
		for day in range(1,5):
			w.weather.day=day
			for hour in 24:
				w.weather.hours=hour
				for p in population.values():
					p.hold=0;sim.plan(p)
					if not p.route.is_empty():
						outside+=1
						for segment in 120:
							if p.route.is_empty():break
							p.hold=0.;sim.walk(p,45.,false);steps+=1
						if p.route.is_empty():sim.arrive(p);indoor+=int(p.place!="")
					if not sim.graph.has_point(p.node) or not p.xy.is_finite():failures+=1
		print("BENCH ",n," osob, generování ",init/1000.," ms, 96 hodin ",(Time.get_ticks_usec()-begin)/1000.," ms, úseků ",steps,", příchodů ",indoor,", cest ",outside)
		if population.size()!=n or indoor==0:failures+=1
	quit(1 if failures else 0)
