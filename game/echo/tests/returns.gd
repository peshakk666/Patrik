extends "res://echo/tests/playability.gd"
var a
var r

func pin(i):
	w.play()
	a.selected=i
	await a.go_to_pin()
	await process_frame
	a.stream()
	await press(KEY_E)
	expect(w.ui.section=="chapter","use place "+str(i))

func reload_at(name):
	w.play()
	expect(w.save_path(name),"save "+name)
	w.load_path(name)
	await process_frame
	a.stream()

func has_line(id):
	var text=w.voice.lines["kraj."+id].text
	return w.ui.card.find_children("*","Label",true,false).any(func(z):return text in z.text)

func meet(id):
	await pin(32)
	await choose_button("Oslovit Necacha")
	expect(has_line(id),"line "+id)

func visit(way,early):
	w.start("chapter")
	if early:await meet("necach.cloud")
	await pin(0)
	if early:
		await choose_button("Zavěsit přání")
		await pin(0)
	await choose_button("Přijmout úkol")
	expect(r.phase("spring")==1,"accepted")
	await pin(2)
	await choose_button("kapku")
	await pin(0)
	if way=="stream":
		await choose_button("Odhrnout")
		await choose_button("Zpět k jabloni")
	await choose_button("Zalít" if way=="roots" else "Uvolnit")
	expect(r.phase("spring")==3,"water "+way)
	await reload_at("water")
	await pin(0)
	await choose_button("Znovu prozkoumat" if early else "Zavěsit přání")
	await pin(0)
	await choose_button("Znovu prozkoumat")
	expect(r.count_item("apple")==1 and a.state.found.size()==2,"one apple, two places")
	var id="necach.tree" if way=="roots" else "necach.rain"
	await meet(id)
	await reload_at("circle")
	await meet(id)
	expect(a.state.meetings.size()==1 and r.count_item("echo")==1,"one encounter, one echo")
	await choose_button("Cestou zpátky")
	await choose_button("Sledovat výpravu")
	expect(w.tracker.focus=="quest" and r.chosen=="returnflow","track side quest")
	var end=r.echoes.destination()
	if way=="roots":
		expect(not r.event("returnflow","find"),"must escort")
		var motif=a.active[32].motif
		for i in 80:
			var p=a.active[32].spirits[0].global_position
			w.hero.position=p+Vector3(.88,0,.81)
			motif.guide(.1)
		expect(r.data.choices.get("escort",0)==1,"escort reached orchard")
	w.arrive(end+Vector2(0,1.3))
	await reload_at("slope")
	await press(KEY_E)
	expect(r.phase("returnflow")==2 and not r.event("returnflow","tell"),"only Jan can close")
	w.play()
	w.arrive(w.START)
	await process_frame
	for i in 12:
		if b.actions() and "Cestou zpátky" in b.actions()[0][0]:break
		await press(KEY_N)
	await press(KEY_E)
	expect(has_line("jan.back"),"Jan asks")
	await press(KEY_E)
	expect(has_line("jan.shoot" if way=="roots" else "jan.boot"),"Jan responds")
	await reload_at("returned")
	await meet(id)
	expect(r.phase("returnflow")==3 and r.count_item("echo")==2 and not r.event("returnflow","accept"),"no duplicate")

func music_first(early):
	w.start("chapter")
	if early:
		await pin(31)
		await choose_button("Rozezvučet")
	w.play()
	w.arrive(w.chapter.MARTIN+Vector2.RIGHT)
	await process_frame
	b.record.cadence=true
	r.echoes.invite()
	await choose_button("Přijmout úkol")
	await pin(31)
	w.play()
	await press(KEY_F)
	expect(r.phase("lastbeat")==2,"crow via keyboard")
	r.echoes.demo()
	await choose_button("Šestou dobu")
	await reload_at("played")
	for i in 2:
		await pin(31)
		await choose_button("Znovu prozkoumat" if early or i else "Rozezvučet")
	expect(r.phase("lastbeat")==3 and r.count_item("echo")==2 and a.state.found.size()==1,"both rewards once")

func cave():
	w.start("chapter")
	progress(42)
	r.enter(true)
	r.cave.pt=Vector2(r.cave.mid(18.)+.33,18.)
	w.tracker.select_goal("flames")
	await press(KEY_M)
	var map=w.ui.card.find_child("CavePlan",true,false)
	expect(map!=null and map.leg.id==b.target() and map.leg.after=="","local objective")
	await press(KEY_M)
	a.selected=0
	w.tracker.select_goal("field")
	await reload_at("below")
	await press(KEY_M)
	map=w.ui.card.find_child("CavePlan",true,false)
	expect(map!=null and map.leg.id=="coop.exit" and map.leg.after==a.PLACES[0][0],"exit then apple")
	await press(KEY_M)
	b.navigation=2
	await press(KEY_M)
	map=w.ui.card.find_child("CavePlan",true,false)
	expect(map!=null and not map.leg,"no HUD markers")
	await press(KEY_M)
	await press(KEY_J)
	var q=m.ledger.collect(w).filter(func(z):return z.route=="flames" and z.state!="done")
	if q:
		m.show_destination(q[0])
		map=w.ui.card.find_child("CavePlan",true,false)
		expect(map and map.leg.id==b.target() and b.navigation==2 and w.tracker.focus=="field","preview leaves field intact")
	else:expect(false,"active chapter in journal")
	m.close()
	r.exit_cave()
	await press(KEY_M)
	expect(not w.ui.card.find_child("CavePlan",true,false) and w.tracker.quest("field")[3]==a.PLACES[0][3],"surface restored")
	await press(KEY_M)

func run():
	if OS.get_environment("VI_ISOLATED")!="yes":quit(2);return
	w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	m=w.book
	b=w.byti
	a=w.wild
	r=w.rpg
	w.preset(0)
	w.apply(false)
	w.start("chapter")
	a.reset({"wilderness":{"found":{"0":true,"31":true}}})
	expect(a.state.claimed.size()==2 and not r.count_item("apple"),"conservative migration")
	for early in [true,false]:
		for way in ["roots","stream"]:
			await visit(way,early)
			if errors:break
		if errors:break
		await music_first(early)
	await cave()
	print("RETURNS ",checks," checks, ",errors," errors")
	await w.drain_audio()
	w.queue_free()
	for i in 5:await process_frame
	quit(errors)
