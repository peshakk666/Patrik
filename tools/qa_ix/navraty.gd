extends "res://echo/tests/codex.gd"
# Synthetic round-trip across the last published IX package and this update.
func run():
	var mode=OS.get_environment("MODE")
	if OS.get_environment("VI_ISOLATED")!="yes" or mode not in ["write90","read91","write91","read93","write93","read96"]:quit(2);return
	w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	m=w.book
	b=w.byti
	w.preset(0)
	w.apply(false)
	w.start("chapter")
	if mode in ["write93","read96"]:
		expect(ProjectSettings.get_setting("application/config/version")==("9.3.0" if mode=="write93" else "9.6.0"),"published source or new export")
	if mode in ["write90","write91","write93"]:
		w.tracker.select_goal("")
		w.rpg.gain("water",2)
		w.wild.selected=0
		await w.wild.go_to_pin()
		w.wild.stream()
		w.rpg.data.log.path_apple=2
		expect(w.rpg.paths.finish("path_apple","b"),"original choice")
		w.chapter.close()
		w.rpg.data.log.path_call=1
		w.wild.state.marks["1"]={"title":"Pod jabloní","at":[w.ORIGIN.x-185,w.ORIGIN.y+244]}
		if mode=="write90":expect(not w.rpg.data.has("heard"),"original build")
		else:
			w.rpg.paths.visits.advance(36.)
			expect(w.rpg.paths.visits.stage("path_apple")==1,"partly ripened")
			w.rpg.data.ripening.path_apple=54.
			w.byti.navigation=2
		expect(w.save_path("cekat"),"save")
	else:
		w.load_path("cekat")
		for i in 45:await physics_frame
		w.wild.stream()
		expect(w.tracker.stopped and w.rpg.phase("path_call")==1,"tracking and unfinished")
		expect(w.wild.within(0) and w.rpg.phase("path_apple")==3,"location and quest")
		expect(w.rpg.count_item("water")==2 and w.rpg.count_item("page_apple")==1,"items")
		expect(w.wild.state.marks["1"].title=="Pod jabloní","mark")
		var v=w.rpg.paths.visits
		if mode in ["read93","read96"]:
			expect(v.stage("path_apple")==1 and b.navigation==2,"timer and navigation")
			v.advance(54.)
		expect(v.stage("path_apple")==2 and v.stage("path_call")==-1,"old save eligibility")
		expect(v.current("path_apple").action=="sit","choice b")
		v.arm("path_apple")
		w.veil.meditation=1.
		for i in 20:v.sample(.1,false)
		expect(v.stage("path_apple")==3,"recorded")
		expect(w.save_path("druhy"),"write new slot")
		w.load_path("druhy")
		expect(w.rpg.data.heard==["path_apple"] and w.rpg.count_item("page_apple")==1,"restored")
		w.load_path("cekat")
		expect(v.stage("path_apple")== (1 if mode in ["read93","read96"] else 2),"original retained")
	await w.drain_audio()
	w.queue_free()
	for j in 3:await process_frame
	print("MIGRATION ",checks," checks, ",errors," errors")
	quit(errors)
