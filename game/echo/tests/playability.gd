extends "res://echo/tests/codex.gd"
# Run only through the isolated test runner. Inject keyboard events through Godot.
func modified_release(code):
	var e=InputEventKey.new()
	e.keycode=code
	e.physical_keycode=code
	e.pressed=true
	Input.parse_input_event(e)
	await process_frame
	var started=w.veil.listening
	e=e.duplicate()
	e.ctrl_pressed=true
	e.pressed=false
	Input.parse_input_event(e)
	await process_frame
	expect(started and not w.veil.listening,"release C while holding Ctrl")

func write_slot(id,text):
	var f=FileAccess.open("user://byti2-"+id+".json",FileAccess.WRITE)
	f.store_string(text)
	f.close()

func choose_button(fragment):
	for node in w.ui.card.get_children():
		if node is Button and fragment in node.text:
			node.grab_focus()
			await press(KEY_ENTER)
			return
	expect(false,"button missing "+fragment)

func run():
	if OS.get_environment("VI_ISOLATED")!="yes":quit(2);return
	w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	m=w.book
	b=w.byti
	w.preset(0)
	w.apply(false)
	await process_frame
	await press(KEY_ENTER)
	await press(KEY_ENTER)
	expect(w.ui.section=="play" and w.point().distance_to(w.START)<.1,"new game")
	expect(w.tracker.focus=="flames" and not w.tracker.stopped,"coherent first target")
	await modified_release(KEY_C)
	w.veil.release()
	await press(KEY_E)
	expect(w.ui.section=="chapter","first conversation")
	var choices=w.ui.card.get_children().filter(func(z):return z is Button and not z.disabled)
	await press(KEY_UP)
	expect(not choices.is_empty() and choices.back().has_focus(),"wrap to last answer")
	await press(KEY_S)
	expect(choices.front().has_focus(),"wrap to first answer")
	await press(KEY_ESCAPE)
	await press(KEY_ESCAPE)
	expect(w.ui.section=="pause" and paused,"Esc suspends the world")
	var t=w.elapsed
	for i in 4:await physics_frame
	expect(w.elapsed==t,"simulation clock frozen")
	await press(KEY_ESCAPE)
	expect(w.ui.section=="play" and not paused,"resume")
	await press(KEY_H)
	expect(paused,"controls pause")
	await press(KEY_H)
	expect(not paused and w.ui.section=="play","controls return")
	await press(KEY_M)
	b.ways.select(2)
	await press(KEY_S)
	var picked=root.gui_get_focus_owner()
	expect(picked is Button and "Cestovat od kamene" in picked.text,"keyboard stone choices")
	await press(KEY_ESCAPE)
	expect(w.ui.section=="atlas" and paused,"cancel stone selection")
	await press(KEY_M)
	expect(not paused and b.ways.current()==0,"no accidental travel")
	progress(8)
	b.show_scene()
	for i in 4:await process_frame
	var scroll=w.ui.card.get_parent()
	expect(scroll is ScrollContainer and b.s.node=="plamen.vnimani","long first offer")
	await press(KEY_E)
	expect(not "Q1" in data() and b.s.node=="plamen.vnimani","never accept an invisible answer")
	if b.s.node=="plamen.vnimani":
		expect(scroll.scroll_vertical>0,"read further")
		for i in 5:
			if "Q1" in data():break
			await press(KEY_E)
		expect("Q1" in data(),"confirm the visible answer")
	w.play()
	progress(23)
	await press(KEY_J)
	var q=m.ledger.collect(w).filter(func(it):return it.id=="Q2")[0]
	m.choose("Q2")
	m.show_destination(q)
	await press(KEY_I)
	await press(KEY_M)
	await press(KEY_ESCAPE)
	expect(not paused and m.active==-1,"atlas did not keep stale journal return")
	w.play()
	w.save_timer=94.9
	await press(KEY_F5)
	expect(w.save_timer<5.,"manual save starts a fresh interval")
	w.save_timer=94.9
	w.load_path("pout")
	expect(w.save_timer<5.,"load starts a fresh interval")
	w.save_timer=94.9
	w.start("chapter")
	expect(w.save_timer<5.,"new game starts a fresh interval")
	w.save_timer=0.
	expect(w.save_path("ohen") and w.save_path("ohen"),"rotate fire")
	var backup=w.read_save("ohen")
	var other=backup.duplicate(true)
	backup.serial=230.
	other.serial=240.
	write_slot("pout",JSON.stringify(backup))
	write_slot("ohen",JSON.stringify(other))
	expect(w.latest()=="ohen","same second, different order")
	var old=w.read_save("pout")
	var recent=w.read_save("ohen.bak")
	old.when="2024-01-01 10:30:00"
	recent.when="2024-01-02 10:30:00"
	write_slot("pout",JSON.stringify(old))
	write_slot("pout.bak",JSON.stringify(old))
	write_slot("ohen.bak",JSON.stringify(recent))
	write_slot("ohen","{truncated")
	expect(w.latest()=="ohen.bak","recover newest fire backup")
	w.ui.slots()
	expect(w.ui.card.get_children().filter(func(z):return z is Button and not z.disabled and recent.when in z.text).size()==1,"selectable fire backup")
	w.resume_path()
	expect(b.s.node=="ohen.intro","continued from backup")
	expect(w.save_path("ohen"),"save after restoring a truncated file")
	expect(w.read_save("ohen.bak").get("when")==recent.when,"good backup retained")
	expect(Array(DirAccess.get_files_at("user://")).filter(func(n):return n.begins_with("byti2-ohen.json.invalid-") and FileAccess.get_file_as_string("user://"+n)=="{truncated").size()==1,"retain unreadable bytes")
	write_slot("pout",'{"version":99}')
	w.load_path("pout.bak")
	expect(not w.save_path("pout") and FileAccess.get_file_as_string("user://byti2-pout.json")=='{"version":99}',"future save untouched")
	for k in ["rpg","tracker","pilgrimage","wilderness"]:
		var corrupt=old.duplicate(true)
		corrupt.memory[k]=[]
		write_slot("bad",JSON.stringify(corrupt))
		expect(w.read_save("bad").is_empty(),"malformed "+k)
	write_slot("pout",JSON.stringify(old))
	progress(42)
	expect(b.s.db.objects[b.target()].zone=="cave","underground objective fixture")
	w.rpg.enter(true)
	expect(w.rpg.inside(),"enter cave")
	if w.rpg.inside():
		expect(w.tracker.quest("flames")[3].distance_to(b.point("coop.latch"))<.1,"outdoor atlas points to entrance")
		await press(KEY_M)
		expect(w.ui.card.find_children("*","Button",true,false).all(func(z):return "Následovat světlo" not in z.text),"no surface autopilot in cave")
		await press(KEY_M)
		w.zoom_step(true)
		var size_before=w.rpg.cave.cam.size
		expect(w.save_path("cave"),"save underground")
		w.load_path("cave")
		expect(w.rpg.inside() and is_equal_approx(w.rpg.cave.cam.size,size_before),"restore cave zoom")
		await press(KEY_F8)
		expect(w.rpg.inside() and not w.in_village() and not w.editing,"editor cannot detach cave")
	if not w.in_village():
		w.new_world()
		w.old_world()
		w.turn_view(Vector2(.5,.2))
		expect(w.tracker.quest("flames")[3].distance_to(b.point("coop.latch"))<.1,"outdoor atlas points to entrance")
		await press(KEY_M)
		expect(w.ui.card.find_children("*","Button",true,false).all(func(z):return "Následovat světlo" not in z.text),"no surface autopilot in cave")
		await press(KEY_M)
		w.zoom_step(true)
		var angles=Vector3(w.village.yaw,w.village.iso_pitch,w.village.zoom)
		expect(w.save_path("village_view"),"save local view")
		w.reset_view()
		w.load_path("village_view")
		expect(angles.is_equal_approx(Vector3(w.village.yaw,w.village.iso_pitch,w.village.zoom)),"restore village view")
		w.arrive(w.START)
		w.memory.fragments["test"]="na nádvoří"
		await press(KEY_ESCAPE)
		await choose_button("hlavní nabídky")
		expect(w.title and not paused and w.read_save("pout").memory.fragments.has("test"),"saved before menu")
		if w.title:
			expect(root.gui_get_focus_owner().text=="Pokračovat","safe default for returning players")
			await press(KEY_ENTER)
			expect(w.ui.section=="play" and w.memory.fragments.has("test"),"continue from title")
	print("PLAYABILITY ",checks," checks, ",errors," errors")
	await w.drain_audio()
	w.queue_free()
	for i in 4:await process_frame
	quit(errors)
