extends SceneTree
var w
var sim
var failures:=0
func check(ok:bool,label:String):
	if not ok:failures+=1;printerr("FAIL: ",label)
func _initialize():run.call_deferred()
func run():
	w=load("res://world.tscn").instantiate();root.add_child(w)
	for i in 12:await physics_frame
	sim=w.residents;sim.set_physics_process(false)
	var p:Dictionary=sim.people.values()[0]
	var gate:Vector2=sim.points[sim.target_node(p.home)]
	w.teleport_local(gate+Vector2(1.7,0))
	for i in 4:await physics_frame
	for n in sim.people.values():
		sim.remove_actor(n.id);n.state="AT_HOME";n.place=n.home;n.xy=sim.points[sim.target_node(n.home)];n.hold=0.;n.route=[]
	w.weather.hours=21.
	var repeat=sim.Population.generate(sim.options,sim.doors,{},sim.people.size(),Vector2(w.cfg.spawn[0],w.cfg.spawn[2]),sim.points)
	check(repeat[p.id].first==p.first and repeat[p.id].home==p.home and repeat[p.id].outfit==p.outfit,"deterministic identity")
	check(not sim.space_free(p,sim.flat(w.player.position)),"player blocks spawn capsule")
	var wall:=StaticBody3D.new();var blocker:=CollisionShape3D.new();var cube:=BoxShape3D.new()
	cube.size=Vector3(5,3,5);blocker.shape=cube;wall.add_child(blocker);w.add_child(wall)
	wall.position=sim.position_at(gate)+Vector3.UP;await physics_frame
	sim.answer(p);check(sim.speaker=="" and p.place==p.home,"blocked entrance defers answer")
	wall.queue_free();await physics_frame;await physics_frame
	w.teleport_local(gate+Vector2(1.7,0))
	for i in 4:await physics_frame
	sim.knock(p.home,false);check(p.state=="ANSWERING_DOOR","knock accepted")
	sim.knock(p.home,false);check(sim.knocks.get(p.home+"/"+str(w.weather.day))==1,"repeat cooldown")
	sim.answer(p);check(sim.speaker==p.id and sim.actors.size()==1,"resident appears at threshold")
	if sim.speaker!="":
		p.affinity=2
		for b in sim.menu.box.get_children():
			if b is Button and b.text=="Mohu vám pomoci?":b.pressed.emit();break
		check(sim.quests.has(p.id),"quest offered through UI")
		sim.finish()
		var q:Dictionary=sim.quests[p.id]
		var other:Dictionary=sim.people[q.target]
		other.place="";other.xy=gate+Vector2(-1,0);sim.materialize(other);sim.talk(other.id)
		if q.action=="visit":
			w.teleport_local(sim.points[sim.target_node(other.home)])
			sim.tick=1.;sim._physics_process(.02)
		check(q.stage=="return","quest target event")
		sim.finish();p.xy=gate;p.place="";sim.materialize(p);sim.talk(p.id)
		for b in sim.menu.box.get_children():
			if b is Button and b.text.begins_with("Předat"):
				b.pressed.emit();break
		check(q.stage=="done" and sim.wallet>0,"reward delivered")
		sim.finish();w.teleport_local(gate+Vector2(1.7,0))
	sim.save_path="user://npc-unit-%s.save"%Time.get_ticks_usec()
	sim.wallet=85;check(sim.save_game(),"save");sim.wallet=0
	check(sim.load_game() and sim.wallet==85,"restore")
	var remote:Dictionary=sim.people[p.id]
	remote.state="TALKING";remote.hold=10.;remote.place="";remote.route=[];sim.speaker=""
	sim.materialize(remote)
	var last:Vector2=remote.xy
	w.player.position.x+=sim.options.far+20;sim._physics_process(.02)
	check(not sim.actors.has(remote.id) and remote.xy==last,"remote LOD preserves position")
	w.player.position=sim.position_at(last+Vector2(1.7,0))+Vector3.UP
	sim._physics_process(.02)
	check(sim.actors.has(remote.id),"near LOD reactivates same resident")
	sim.remove_actor(remote.id)
	check(sim.schedule(remote,9,6)!=sim.schedule(remote,9,1) or remote.age>=67,"weekday and weekend")
	var f:=FileAccess.open(sim.save_path,FileAccess.WRITE);f.store_var({"version":999});f.close()
	check(not sim.load_game() and not sim.save_game(),"preserve unknown version")
	DirAccess.remove_absolute(sim.save_path)
	p=sim.people.values()[0]
	for n in sim.people.values():n.state="SLEEPING";n.place=n.home
	sim.cooldown.clear();sim.knock(p.home,false)
	check(sim.message=="Nikdo neodpovídá.","sleeping household")
	for n in sim.people.values():n.place="exit"
	sim.cooldown.clear();sim.knock(p.home,false)
	check(sim.message=="Nikdo neodpovídá.","empty home")
	print("NPC integration: ",failures," failures")
	quit(1 if failures else 0)
