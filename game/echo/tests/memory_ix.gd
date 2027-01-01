extends "res://echo/tests/approaches.gd"
# Synthetic isolated save. Warp to each start only. Walk each route both ways.
var tested=0

func expect(ok,what):
	tested+=1
	if not ok:
		err+=1
		printerr("FAIL ",what)

func go(site):
	var a=w.wild
	var pos=a.PLACES[site][3]+Vector2(0,3.8)
	village=a.PLACES[site][2]
	if village:
		if not w.in_village():
			w.old_world(pos+w.ORIGIN)
			w.village.set_physics_process(false)
		w.village.teleport_local(pos)
		w.village.player.position.y=w.village.terrain.elevation(w.village.player.position)+.91
		w.village.objects.update_tree_collisions(w.village.player.position)
	else:w.arrive(pos)
	a.stream()
	for j in 3:await physics_frame

func hike(dest,radius):
	if not village or here().distance_to(dest)<60.:return await leg(dest,radius)
	var nav=w.village.residents.graph
	var route=nav.get_point_path(nav.get_closest_point(here()),nav.get_closest_point(dest))
	print("ROAD ",here()," -> ",dest," ",route.size()," junctions")
	var start=here()
	var rescue=w.village.river.rescue_count
	if route.size()<1:return false
	for p in route:
		if start.distance_to(p)<9.:continue
		if not await leg(p,2.4):
			printerr("DETOUR FAILED ",here()," -> ",p)
			return false
		start=p
	if not await leg(dest,radius):return false
	return w.village.river.rescue_count==rescue

func run():
	if OS.get_environment("VI_ISOLATED")!="yes":quit(2);return
	w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	w.preset(0)
	w.apply(false)
	w.start("chapter")
	b=w.byti
	var a=w.wild
	var r=w.rpg
	var paths=r.paths
	w.set_physics_process(false)
	expect(paths.ids.size()==7,"definitions")
	expect(a.moments.size()==51 and not a.moments.has("28"),"vignettes")
	w.tracker.select_goal("")
	for id in ["path_infinite","path_morning","path_apple","path_call","path_house","path_last","path_garden"]:
		var d=r.defs[id]
		var site=int(d.steps[0][2])
		var target=int(d.steps[1][2])
		var action=d.steps[1][0]
		await go(site)
		expect(a.within(site),id+" origin")
		a.interact(site)
		paths.open(id)
		expect(paths.accept(id),id+" accept")
		expect(not paths.accept(id),id+" duplicate")
		w.play()
		expect(w.tracker.focus=="" and w.tracker.stopped,id+" no tracking")
		expect(not r.event(id,action),id+" wrong place")
		expect(not paths.finish(id,"a"),id+" no shortcut")
		var pos=paths.destination(id)
		expect(r.goal(id)[3]==pos,id+" goal")
		if not await hike(pos,2.7):
			expect(false,id+" walk toward "+str(pos)+" from "+str(here()))
			continue
		a.stream()
		expect(paths.near(id) and a.active[target].has_node("Pamatka"),id+" landmark")
		expect(not r.event(id,action),id+" no gesture")
		if action=="crow":
			w.veil.crow_now()
		else:
			w.veil.listening=action=="listen"
			w.veil.meditation=1. if action=="sit" else 0.
			for j in 20:paths.sample(.1)
			w.veil.release()
		expect(r.phase(id)==2,id+" discovery")
		expect(not paths.finish(id,"b"),id+" return required")
		if not await hike(a.PLACES[site][3],4.6):
			expect(false,id+" return "+str(here()))
			continue
		a.stream()
		expect(w.save_path("pokus"),id+" checkpoint")
		for choice in ["a","b"]:
			if choice=="b":
				w.load_path("pokus")
				w.set_physics_process(false)
				if w.in_village():w.village.set_physics_process(false)
				a.stream()
				await physics_frame
				expect(r.phase(id)==2,id+" restore")
			paths.open(id)
			expect(paths.finish(id,choice),id+" ending "+choice)
			expect(not paths.finish(id,"b"),id+" no doubling")
			expect(a.active[site].has_node("Zmena_"+d.motif),id+" change")
			expect(r.count_item(d.reward.keys()[0])==1,id+" letter")
			expect(r.data.choices.get(id)==choice,id+" decision")
			w.play()
		print("TRAIL ",id," ",snapped(length,.1)," m, errors ",err)
	await go(0)
	a.add_moment(0)
	a.observe(0)
	a.remember(0)
	expect("0" in a.state.recollections and not a.active[0].has_node("Okamzik"),"written")
	w.book.open(4)
	w.book.flip_diary()
	expect(w.book.diary,"book")
	w.book.open(2)
	r.bag.filter_by(1)
	expect(r.bag.accepts("page_last") and not r.bag.accepts("whistle"),"letters")
	w.book.open(1)
	var map=preload("res://echo/atlas.gd").new()
	root.add_child(map)
	map.app=w
	map.info=Label.new()
	map.add_child(map.info)
	var pos=w.ORIGIN+Vector2(210,-321)
	map.plant(pos)
	var marker=map.picked
	var field=LineEdit.new()
	field.text="Moje tůň"
	map.rename_mark(marker,field)
	field.free()
	map.follow(marker)
	expect(w.tracker.focus=="mark" and w.tracker.quest("mark")[1]=="Moje tůň","name")
	w.book.close()
	expect(w.save_path("pokus"),"save")
	w.load_path("pokus")
	a.stream()
	expect("0" in a.state.recollections and not a.active[0].has_node("Okamzik"),"one time")
	expect(w.tracker.focus=="mark" and w.tracker.quest("mark")[3]==pos-w.ORIGIN,"compass")
	for id in paths.ids:expect(r.phase(id)==3 and r.data.choices.get(id)=="b",id+" persistence")
	expect(a.active[0].has_node("Zmena_scale"),"restored change")
	map.erase_mark(marker)
	expect(w.tracker.stopped and not a.state.marks,"deleted")
	map.free()
	print("PAMET IX ",tested," checks, ",length," m, ",err," errors")
	await w.drain_audio()
	w.queue_free()
	for j in 4:await process_frame
	quit(1 if err else 0)
