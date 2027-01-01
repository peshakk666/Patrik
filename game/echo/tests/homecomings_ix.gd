extends "res://echo/tests/controls_ix.gd"
# Exercise both branches on synthetic completed quests. memory_ix walks to earn them.
const LocalScene=preload("res://rpg/return_scene.gd")
const ORDER=["path_morning","path_infinite","path_garden","path_house","path_call","path_last","path_apple"]
var visits
var field

func move_to(i):
	field.selected=i
	await field.go_to_pin()
	field.stream()
	for f in 4:await physics_frame
	for f in 90:
		if not w.veil.flying:break
		await physics_frame
	expect(field.within(i),"feet "+str(i))

func prepare(id,choice):
	var r=w.rpg
	var i=visits.origin(id)
	await move_to(i)
	r.data.log[id]=2
	expect(r.paths.finish(id,choice),"decision "+id)
	expect(visits.stage(id)==0,"start")
	var before=r.data.ripening[id]
	for j in 3:await physics_frame
	expect(r.data.ripening[id]==before,"no time in reading")
	w.chapter.close()
	expect(field.active[i].get_node("Navrat").step==0,"seed")
	visits.advance(31.)
	expect(visits.stage(id)==1 and field.active[i].get_node("Navrat").step==1,"first changes")
	if id=="path_apple":
		expect(w.save_path("cekat"),"save waiting")
		visits.advance(85.)
		w.load_path("cekat")
		field.stream()
		for f in 35:await physics_frame
		expect(visits.stage(id)==1 and absf(r.data.ripening[id]-59.)<1.6,"restore time")
		w.book.open(4)
		var t=r.data.ripening[id]
		for f in 3:await physics_frame
		expect(t==r.data.ripening[id],"no time in book")
		m.close()
	visits.advance(60.)
	expect(field.active[i].get_node("Navrat").step==2 and visits.stage(id)==2,"mature")
	visits.decorate(field.active[i])
	var scenes=field.active[i].get_children().filter(func(node):return node is LocalScene)
	expect(scenes.size()==1,"unique local scene")
	if id=="path_apple":
		m.diary=true
		m.open(4)
		if not w.rpg.data.heard.is_empty():
			var score=m.panel.find_child("Noty",true,false)
			expect(score and score.tones.size()==6,"six preview notes")
			if score:
				score.slots[2].pressed.emit()
				expect(score.player.playing and score.active==2,"preview")
				expect(score.slots[6].disabled,"no locked preview")
		m.show_return(i)
		var map=w.ui.card.get_child(-1).get_child(0)
		expect(map.picked.get("revisit")==id and map.center==w.ORIGIN+field.PLACES[i][3],"map")
		expect(map.features.filter(func(row):return row.get("field")==0).size()==1,"one field marker")
		expect(w.tracker.stopped,"no auto tracking")
		expect(click(map.details,"Sledovat") and w.tracker.focus=="field","track")
		expect(click(map.details,"Přestat") and w.tracker.stopped,"untrack")
		m.back()
		expect(m.active==4 and m.diary,"back to book")
		m.close()
	field.interact(i)
	expect(click(w.chapter.ui,"Návrat"),"revisit button")
	expect(click(w.chapter.ui,"Zkusím"),"armed button")
	expect(visits.armed==id,"armed")
	w.rpg.paths.sample(.11,visits.current(id).action!="crow")
	expect(visits.stage(id)==2,"not by mistake")
	var verb=visits.current(id).action
	if id=="path_apple" or id=="path_call":
		w.veil.cooldown=0.
		var code=w.keys.bindings[verb][0]
		await key_down(code,true)
		if verb!="crow":await create_timer(2.4).timeout
		await key_down(code,false)
		if verb=="sit":await press(code)
	else:
		if verb=="crow":w.veil.crow_now()
		else:
			w.veil.listening=verb=="listen"
			w.veil.meditation=1. if verb=="sit" else 0.
			for n in 21:w.rpg.paths.sample(.1)
	w.veil.cancel()
	expect(visits.stage(id)==3 and visits.armed=="","gesture "+id+" "+verb)
	expect(w.rpg.phase(id)==3 and w.rpg.data.choices[id]==choice and w.tracker.stopped,"unchanged")
	expect(field.active[i].get_node("Navrat").notes.size()==3,"short melody")
	visits.arm(id)
	w.rpg.paths.sample(0.,true)
	visits.clear()
	expect(w.rpg.data.heard.count(id)==1,"one note only")

func run():
	if OS.get_environment("VI_ISOLATED")!="yes":quit(2);return
	w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	m=w.book
	b=w.byti
	field=w.wild
	visits=w.rpg.paths.visits
	w.preset(0)
	w.apply(false)
	var songs=[]
	for choice in ["a","b"]:
		w.start("chapter")
		w.tracker.select_goal("")
		await physics_frame
		expect(w.rpg.data.heard.is_empty() and not visits.complete(),"clean start")
		for id in ORDER:
			await prepare(id,choice)
			if errors:break
		if errors:break
		expect(visits.complete() and w.rpg.data.heard==ORDER,"order")
		var bag=w.rpg.data.bag.duplicate()
		field.interact(0)
		expect(click(w.chapter.ui,"Sedm hlasů"),"concert")
		expect(click(w.chapter.ui,"Poslechnout"),"play")
		var scene=field.active[0].get_node("Navrat")
		songs.append(scene.notes.duplicate())
		for j in 80:scene._process(.1)
		for j in 7:
			expect(scene.voices[j].stream==scene.Score.STRINGS[scene.notes[j][0]] and is_equal_approx(scene.voices[j].pitch_scale,pow(2.,scene.notes[j][1]/12.)),"sample and tuning")
		expect(scene.beat==7 and scene.voices.size()==7,"seven sounds")
		expect(w.save_path("hudba"),"save chorus")
		w.load_path("hudba")
		field.stream()
		expect(w.rpg.data.heard==ORDER and w.rpg.data.get("chorus",false),"restore order")
		expect(w.rpg.data.bag==bag and w.tracker.stopped,"no duplicate loot")
		visits.play_song()
		expect(field.active[0].get_node("Navrat").notes==songs[-1],"restored chorus")
		visits.arm("path_apple")
		await move_to(1)
		w.rpg.paths.sample(.1)
		expect(not field.active.has(0) and visits.armed=="","leave sector")
		visits.play_song()
		expect(w.ui.section=="play","no remote activation")
		await move_to(0)
		expect(field.active[0].get_node("Navrat").step==3,"restore sector")
		w.rpg.data.heard=["path_apple","path_apple",null,"other"]
		w.rpg.data.ripening={"path_apple":90.,"path_house":"bad","ghost":13}
		visits.restore()
		expect(w.rpg.data.heard==["path_apple"] and w.rpg.data.ripening.is_empty() and not w.rpg.data.has("chorus"),"invalid optional data")
	expect(songs.size()==2 and songs[0]!=songs[1],"choices audible")
	print("NAVRATY IX ",checks," checks, ",errors," errors")
	await w.drain_audio()
	w.queue_free()
	for j in 4:await process_frame
	quit(1 if errors else 0)
