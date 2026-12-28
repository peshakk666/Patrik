extends SceneTree
# Fixed 60 Hz simulation. Measure only Village._physics_process on actual physics frames.
func _initialize():run.call_deferred()
func run():
	var w=load("res://world.tscn").instantiate();root.add_child(w)
	var sim=w.residents;sim.set_physics_process(false)
	var manual=sim.json("res://custom/residents.json")
	for n in [30,100,250,500]:
		for id in sim.actors.keys():sim.remove_actor(id)
		sim.people=sim.Population.generate(sim.options,sim.doors,manual.people,n,sim.flat(w.player.position),sim.points)
		sim.minute=-1;sim.save_time=0.;w.weather.hours=9.5
		var samples:Array=[];var peak:=0
		for i in 120:
			await physics_frame
			var start:=Time.get_ticks_usec()
			sim._physics_process(1./60)
			samples.append(Time.get_ticks_usec()-start);peak=maxi(peak,sim.actors.size())
		samples.sort()
		print("ACTIVE ",n," osob, maximum modelů ",peak,", medián ",samples[60]," us, p95 ",samples[114]," us")
	quit()
