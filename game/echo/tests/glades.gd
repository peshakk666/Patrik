extends SceneTree
func _initialize():run.call_deferred()
func run():
	var w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	w.start("forest")
	var a=w.wild
	var hits=0
	var max_loaded=0
	for i in range(14,52)+range(0,14):
		a.selected=i
		await a.go_to_pin()
		a.stream()
		await physics_frame
		if not a.active.has(i) or a.near!=i:
			printerr("missing ",i)
			continue
		if i!=28:
			a.interact(i)
			if i==0:w.rpg.echoes.accept_spring()
			if a.rolls[i]:a.resolve(i,a.rolls[i])
			a.resolve(i,0)
			w.play()
		else:a.interact(i);w.play()
		hits+=1
		max_loaded=maxi(max_loaded,a.active.size())
		if i%10==0:print("glade ",i)
	a.selected=0
	await a.go_to_pin()
	a.stream()
	w.rpg.spring()
	var ok=w.rpg.phase("spring")==3 and a.state.found.size()==52 and a.state.visits.size()==52 and w.rpg.count_item("seed")==1 and w.rpg.count_item("water")==6
	print("glades ",hits," max loaded ",max_loaded," saved ",a.state.found.size()," meetings ",a.state.meetings.size()," water ",w.rpg.count_item("water")," spring ",ok)
	await w.drain_audio()
	w.queue_free()
	for j in 4:await process_frame
	quit(0 if hits==52 and ok else 1)
