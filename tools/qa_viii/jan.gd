extends "res://echo/tests/codex.gd"
# Keep input dispatch, UI focus, prompt ranking and the regular save/load path.
func open_jan():
	for j in b.actions().size():
		if b.actions()[0][0].begins_with("◆"):break
		await press(KEY_N)
	await press(KEY_E)
	expect(w.ui.section=="chapter","Jan")

func choose_text(fragment):
	for node in w.ui.card.get_children():
		if node is Button and fragment in node.text:
			node.grab_focus()
			await press(KEY_E)
			return
	expect(false,"absent button "+fragment)

func run():
	if OS.get_environment("VI_ISOLATED")!="yes":quit(2);return
	w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	m=w.book
	b=w.byti
	w.preset(0)
	w.apply(false)
	w.start("chapter")
	await physics_frame
	var targets={}
	var count=b.actions().size()
	for i in count:
		targets[b.actions()[0][0]]=true
		await press(KEY_N)
	expect(count==targets.size(),"cycle all")
	await open_jan()
	expect(b.s.node=="ohen.intro","single press")
	await choose_text("Přisednout k ohni")
	await choose_text("Podívat se na plameny")
	expect(b.s.node=="plamen.vnimani" and "Q1" not in data(),"offer")
	await choose_text("Pokračovat později")
	expect(w.ui.section=="play" and "Q1" not in data(),"postpone")
	await open_jan()
	await choose_text("Přijmout úkol")
	expect("Q1" in data(),"accept")
	w.play()
	w.tracker.select_goal("")
	await press(KEY_J)
	var q=m.ledger.collect(w).filter(func(row):return row.id=="Q1")
	if q:
		m.choose("Q1")
		m.show_destination(q[0])
		expect(w.ui.section=="atlas" and w.tracker.stopped,"preview")
		await press(KEY_ESCAPE)
		expect(m.active==0 and m.detail,"back")
		m.track(q[0])
		expect(w.tracker.focus=="flames","follow")
	w.play()
	expect(w.save_path("input"),"save")
	w.load_path("input")
	await physics_frame
	expect(w.tracker.focus=="flames" and "Q1" in data(),"load")
	await w.drain_audio()
	w.queue_free()
	for i in 4:await process_frame
	print("JAN ",checks," checks, ",errors," errors")
	quit(errors)
